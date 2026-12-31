// Landing quality gates. Reproducible: needs a static server serving dist/.
//
//   npm run build
//   npx http-server dist -p 4322      (or: python -m http.server 4322 --directory dist)
//   npm run check:gates
//
// Env: BASE (default http://localhost:4322), ART (default ../docs/artifacts),
//      CHROME (default the Windows Chrome path).
// Exit 0 = every gate passed. Exit 1 = at least one failed (details printed + JSON written).
import { chromium } from "playwright-core";
import { checkInteractions } from "./interactions.mjs";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const BASE = process.env.BASE ?? "http://localhost:4322";
const ART = process.env.ART ?? path.join(here, "..", "..", "docs", "artifacts");
const CHROME =
  process.env.CHROME ?? "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe";
const WIDTHS = [320, 390, 768, 1024, 1440];
const ROUTES = ["/", "/en/", "/privasi/", "/en/privacy/"];
const SHOT_WIDTHS = [390, 768, 980, 1440];

// ---- WCAG 2.x contrast ----
const lin = (c) => {
  c /= 255;
  return c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
};
const lum = (hex) => {
  const n = hex.replace("#", "");
  const r = parseInt(n.slice(0, 2), 16);
  const g = parseInt(n.slice(2, 4), 16);
  const b = parseInt(n.slice(4, 6), 16);
  return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
};
const ratio = (a, b) => {
  const A = lum(a);
  const B = lum(b);
  const hi = Math.max(A, B);
  const lo = Math.min(A, B);
  return Math.round(((hi + 0.05) / (lo + 0.05)) * 100) / 100;
};

// Read from the stylesheet, so the check always follows the colors in use.
const css = readFileSync(path.join(here, "..", "src", "styles", "tokens.css"), "utf8");
const tokens = (selector) => {
  const start = css.indexOf(selector + " {");
  const block = css.slice(start, css.indexOf("}", start));
  return Object.fromEntries([...block.matchAll(/--([\w-]+):\s*(#[0-9a-f]{6})/g)].map((m) => [m[1], m[2]]));
};
const T = { light: tokens(":root"), dark: tokens(':root[data-theme="dark"]') };
const PAIRS = [
  ["ink", "canvas"],
  ["ink", "surface"],
  ["ink", "alt"],
  ["muted", "canvas"],
  ["muted", "surface"],
  ["muted", "alt"],
  ["primary", "canvas"],
  ["primary", "surface"],
  ["on-primary", "primary"],
];

const failures = [];
const result = { base: BASE, contrast: {}, responsive: {}, reducedMotion: null, jsOff: null, weight: null, dark: null };

mkdirSync(ART, { recursive: true });

const browser = await chromium.launch({ executablePath: CHROME, headless: true });

const controls = await browser.newPage({ locale: "id-ID", reducedMotion: "reduce" });
await controls.goto(BASE + "/");
await controls.addStyleTag({ content: "* { transition: none !important; }" });
result.controls = {};
for (const theme of ["light", "dark"]) {
  const pairs = await controls.evaluate(theme => {
    document.documentElement.dataset.theme = theme;
    const style = selector => getComputedStyle(document.querySelector(selector));
    const hex = color => color.match(/\d+/g).slice(0, 3).map(n => Number(n).toString(16).padStart(2, "0")).join("");
    const field = style(".plant__field");
    return {
      xp: [style(".xp__bar i").backgroundColor, style(".xp__bar").backgroundColor].map(hex),
      input: [field.borderTopColor, field.backgroundColor].map(hex),
      focus: ["--focus", "--canvas"].map(token => hex(style("html").getPropertyValue(token))),
    };
  }, theme);
  result.controls[theme] = {};
  for (const [name, [fg, bg]] of Object.entries(pairs)) {
    const contrast = ratio(fg, bg);
    result.controls[theme][name] = contrast;
    if (!Number.isFinite(contrast) || contrast < 3) failures.push(`${theme} ${name} contrast: ${contrast}`);
  }
}
await controls.close();

// 1. Contrast (static token math)
for (const theme of ["light", "dark"]) {
  result.contrast[theme] = PAIRS.map(([a, b]) => {
    const name = `${a}/${b}`;
    const r = ratio(T[theme][a], T[theme][b]);
    if (r < 4.5) failures.push(`contrast ${theme} ${name} = ${r} (< 4.5)`);
    return { pair: name, ratio: r, bodyAA: r >= 4.5, largeAA: r >= 3 };
  });
}

// 2. No horizontal overflow, small targets, or broken images on any page
{
  // Reduced motion, so sections that have not arrived yet are measured at full size.
  const ctx = await browser.newContext({ locale: "id-ID", reducedMotion: "reduce" });
  for (const route of ROUTES) {
    for (const w of WIDTHS) {
      const page = await ctx.newPage();
      await page.setViewportSize({ width: w, height: 900 });
      await page.goto(BASE + route, { waitUntil: "networkidle" });
      const m = await page.evaluate(() => ({
        iw: innerWidth,
        sw: document.documentElement.scrollWidth,
        // Links inside a sentence are exempt from the 44 px target size.
        small: [...document.querySelectorAll("a, button, summary")]
          .filter((el) => !el.matches(".skip, p a, li a"))
          .map((el) => ({ el, box: el.getBoundingClientRect() }))
          .filter(({ box }) => box.width && (box.width < 43.5 || box.height < 43.5))
          .map(({ el }) => el.textContent.trim().slice(0, 30) || el.className),
        broken: [...document.images].filter((i) => i.complete && !i.naturalWidth).map((i) => i.src),
      }));
      const overflow = m.sw > m.iw + 1;
      if (overflow) failures.push(`${route} overflow at ${w}px: scrollWidth ${m.sw} > ${m.iw}`);
      if (m.small.length) failures.push(`${route} small targets at ${w}px: ${m.small.join(", ")}`);
      if (m.broken.length) failures.push(`${route} broken images: ${m.broken.join(", ")}`);
      result.responsive[`${route} ${w}`] = { ...m, overflow };
      await page.close();
    }
  }
  await ctx.close();
}

// 3. Page weight
{
  const ctx = await browser.newContext({ locale: "en-US" });
  const page = await ctx.newPage();
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(BASE + "/en/", { waitUntil: "networkidle" });
  const w = await page.evaluate(() => {
    const res = performance.getEntriesByType("resource");
    const by = {};
    let enc = 0;
    for (const r of res) {
      const e = r.encodedBodySize || 0;
      enc += e;
      const k = r.initiatorType || "other";
      by[k] = (by[k] || 0) + e;
    }
    return {
      count: res.length,
      encodedKB: Math.round((enc / 1024) * 10) / 10,
      byInitiatorKB: Object.fromEntries(Object.entries(by).map(([k, v]) => [k, Math.round((v / 1024) * 10) / 10])),
    };
  });
  if (w.encodedKB > 900) failures.push(`page weight ${w.encodedKB} KB (> 900)`);
  result.weight = w;
  await ctx.close();
}

// 4. Reduced motion
{
  const ctx = await browser.newContext({ locale: "en-US", reducedMotion: "reduce" });
  const page = await ctx.newPage();
  await page.setViewportSize({ width: 900, height: 900 });
  await page.goto(BASE + "/en/", { waitUntil: "networkidle" });
  const rm = await page.evaluate(() => ({
    runningAnimations: document.getAnimations().length,
    allLinesVisible: [...document.querySelectorAll(".hero__text > *, .data__lines span")].every(
      (e) => getComputedStyle(e).opacity === "1",
    ),
  }));
  if (rm.runningAnimations !== 0) failures.push(`reduced-motion still runs ${rm.runningAnimations} animations`);
  if (!rm.allLinesVisible) failures.push("reduced-motion hides some text");
  result.reducedMotion = rm;
  await ctx.close();
}

// 5. JS disabled: copy must be in the HTML
{
  const ctx = await browser.newContext({ javaScriptEnabled: false, locale: "id-ID" });
  const page = await ctx.newPage();
  await page.setViewportSize({ width: 390, height: 900 });
  await page.goto(BASE + "/", { waitUntil: "load" });
  // Plain text, because titles are split into words for the entrance.
  const text = (await page.locator("body").textContent()).replace(/\u00ad/g, "").replace(/\s+/g, " ");
  const jsOff = {
    containsHeadline: text.includes("Selesai Lebih Tenang.") &&
      text.includes("Atur Tugas, Habit, Sesi Fokus, dan Catatan Uang di Android. Gratis, tanpa Akun, dan tanpa Iklan."),
    containsAllSectionTitles: [
      "Satu Hari bersama Tazk",
      "Centang tanpa Membuka Aplikasi",
      "Tanpa Akun.",
      "Tanya Jawab",
      "Mulai dari Satu Tugas Dulu.",
    ].every((t) => text.includes(t)),
    // Captions share one spot when scripted, so they must be listed apart without JS.
    captionsApart: await page.locator("[data-caption]").evaluateAll((all) => {
      const boxes = all.map((el) => el.getBoundingClientRect());
      return boxes.every((b, i) => b.height > 0 && (!i || b.top >= boxes[i - 1].bottom));
    }),
  };
  if (!jsOff.captionsApart) failures.push("JS-off: captions overlap");
  jsOff.phoneVisible = await page.locator(".phone").isVisible();
  if (!jsOff.phoneVisible) failures.push("JS-off: the phone is hidden");
  if (!jsOff.containsHeadline) failures.push("JS-off: headline missing from HTML");
  if (!jsOff.containsAllSectionTitles) failures.push("JS-off: a section title is missing from HTML");
  result.jsOff = jsOff;
  await page.screenshot({ path: path.join(ART, "landing-js-off-390.png"), fullPage: true });
  await ctx.close();
}

// 6. Dark theme actually applies
{
  const ctx = await browser.newContext({ locale: "en-US" });
  const page = await ctx.newPage();
  await page.setViewportSize({ width: 900, height: 900 });
  await page.goto(BASE + "/en/", { waitUntil: "networkidle" });
  await page.click(".theme");
  // Dusk takes two seconds.
  await page.waitForTimeout(2600);
  const dark = await page.evaluate(() => ({
    base: getComputedStyle(document.documentElement).backgroundColor,
    nightLayer: getComputedStyle(document.body, "::after").opacity,
    color: getComputedStyle(document.body).color,
    switchOn: document.querySelector(".theme").getAttribute("aria-checked"),
  }));
  const expected = { base: "rgb(15, 26, 20)", nightLayer: "1", color: "rgb(232, 240, 231)", switchOn: "true" };
  for (const key in expected) {
    if (dark[key] !== expected[key]) failures.push(`dark ${key} is ${dark[key]}, expected ${expected[key]}`);
  }
  result.dark = dark;
  for (const scene of [".hero", ".end"]) {
    await page.locator(scene).evaluate(el => el.scrollIntoView({ behavior: "instant" }));
    await page.waitForSelector(`${scene}.is-seen`);
    const moving = await page.locator(`${scene} .fly`).evaluateAll(flies =>
      flies.length > 0 && flies.every(fly => {
        const drift = fly.getAnimations().find(a => a.animationName === "drift");
        if (drift?.playState !== "running" || getComputedStyle(fly).opacity === "0") return false;
        // Sample the return trip without waiting for a full cycle.
        const { duration, delay } = drift.effect.getTiming();
        drift.currentTime = delay + duration * 1.1;
        const from = getComputedStyle(fly).transform;
        drift.currentTime = delay + duration * 1.5;
        return getComputedStyle(fly).transform !== from;
      })
    );
    if (!moving) failures.push(`Night fireflies stop after one cycle in ${scene}`);
    await page.emulateMedia({ reducedMotion: "reduce" });
    if (await page.locator(`${scene} .fly`).evaluateAll(flies => flies.some(fly => fly.getAnimations().length))) {
      failures.push(`Night fireflies still move with reduced motion in ${scene}`);
    }
    await page.emulateMedia({ reducedMotion: "no-preference" });
  }
  await ctx.close();
}

// 7. Screenshots (reduced motion shows every section, explicit locale so "/" does not redirect)
const FORCE =
  "*,*::before,*::after{transition:none!important;animation:none!important}";
{
  const ctx = await browser.newContext({ locale: "id-ID", reducedMotion: "reduce" });
  for (const w of SHOT_WIDTHS) {
    const page = await ctx.newPage();
    await page.setViewportSize({ width: w, height: 900 });
    await page.goto(BASE + "/", { waitUntil: "networkidle" });
    await page.addStyleTag({ content: FORCE });
    await page.waitForTimeout(250);
    await page.screenshot({ path: path.join(ART, `landing-id-${w}.png`), fullPage: true });
    await page.close();
  }
  await ctx.close();
}
{
  const ctx = await browser.newContext({ locale: "en-US", reducedMotion: "reduce" });
  for (const w of [390, 1440]) {
    const page = await ctx.newPage();
    await page.setViewportSize({ width: w, height: 900 });
    await page.goto(BASE + "/en/", { waitUntil: "networkidle" });
    await page.evaluate(() => document.documentElement.setAttribute("data-theme", "dark"));
    await page.addStyleTag({ content: FORCE });
    await page.waitForTimeout(250);
    await page.screenshot({ path: path.join(ART, `landing-dark-${w}.png`), fullPage: true });
    await page.close();
  }
  await ctx.close();
}

// 8. Two download buttons (top bar and closing), and the checksum matches version.json in both languages
{
  const release = JSON.parse(
    readFileSync(path.join(here, "..", "public", "version.json"), "utf8"),
  );
  const ctx = await browser.newContext({ javaScriptEnabled: false });
  result.download = {};
  for (const route of ["/", "/en/"]) {
    const page = await ctx.newPage();
    await page.goto(BASE + route, { waitUntil: "load" });
    const count = (scope) => page.locator(`${scope} a[href="/downloads/tazk.apk"]`).count();
    const links = { bar: await count(".bar"), closing: await count("#unduh"), page: await count("body") };
    const hash = (await page.locator("#tanya code").allTextContents()).join("").trim();
    if (links.bar !== 1 || links.closing !== 1 || links.page !== 2) failures.push(`download buttons on ${route}: ${JSON.stringify(links)}`);
    if (hash !== release.sha256) failures.push(`checksum on ${route} differs from version.json`);
    result.download[route] = { links, checksumMatches: hash === release.sha256 };
    await page.close();
  }
  await ctx.close();
}

// 9. The app sends people to #pindah, so that link must open the update guide. A planted task must reach both signs.
{
  const ctx = await browser.newContext({ locale: "id-ID" });
  const page = await ctx.newPage();
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(BASE + "/#pindah", { waitUntil: "networkidle" });
  const guide = page.locator("#pindah");
  const box = (await guide.isVisible()) ? await guide.boundingBox() : null;
  const said = (await guide.textContent()).replace(/\u00ad/g, "");
  result.guide = { onScreen: Boolean(box && box.y >= 0 && box.y < 844), versions: ["2.5.1", "2.0.1"].every((v) => said.includes(v)) };
  if (!result.guide.onScreen) failures.push("/#pindah does not show the update guide");
  if (!result.guide.versions) failures.push("the update guide misses 2.5.1 or 2.0.1");
  await page.goto(BASE + "/", { waitUntil: "networkidle" });
  await page.fill(".plant input", "Beli sayur");
  await page.press(".plant input", "Enter");
  await page.waitForSelector(".hero .is-grown", { timeout: 8000 }).catch(() => {});
  result.signs = await page.locator("[data-sign]").allTextContents();
  if (result.signs.some((s) => s !== "Beli sayur")) failures.push(`signs show ${JSON.stringify(result.signs)}`);
  await ctx.close();
}

failures.push(...await checkInteractions(browser, BASE));
await browser.close();
result.failures = failures;
writeFileSync(path.join(ART, "landing-gates.json"), JSON.stringify(result, null, 2));

console.log(JSON.stringify({ ...result, failures }, null, 2));
if (failures.length) {
  console.error(`\nFAILED ${failures.length} gate(s):`);
  for (const f of failures) console.error(" - " + f);
  process.exit(1);
}
console.log("\nAll gates passed.");
