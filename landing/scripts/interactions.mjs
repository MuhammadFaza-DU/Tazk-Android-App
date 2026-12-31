export async function checkInteractions(browser, base) {
  const failures = [];
  const ctx = await browser.newContext({ locale: "id-ID", viewport: { width: 375, height: 812 } });
  try {
    const offline = await ctx.newPage();
    let blocked = false;
    await offline.route(/\/Landing\.astro[^/]*\.js$/, route => {
      blocked = true;
      return route.abort();
    });
    await offline.goto(base + "/");
    if (!blocked) failures.push("Landing module was not intercepted");
    const input = offline.locator(".plant input");
    if (await input.isVisible() && await input.isEnabled()) {
      failures.push("Plant accepts input before its module is ready");
    }
    if (await input.evaluate(el => !!el.name && !!el.form)) failures.push("Plant can send a named field");
    const requests = [];
    offline.on("request", req => requests.push(req.url(), req.postData() ?? ""));
    await input.evaluate(el => { el.value = "private-demo-marker"; el.focus(); });
    await offline.keyboard.press("Enter");
    if (new URL(offline.url()).search || requests.some(value => value.includes("private-demo-marker"))) {
      failures.push("Enter leaked the plant text while the module was unavailable");
    }
    await offline.close();

    const missing = await ctx.newPage();
    await missing.emulateMedia({ reducedMotion: "reduce" });
    await missing.route("**/img/layar/id/home-terang-*.webp", route => route.abort());
    await missing.goto(base + "/#fitur");
    if (!await missing.isVisible("[data-shot-error]") || !await missing.isEnabled(".plant input")) {
      failures.push("Missing app image has no fallback or prevents planting");
    }
    await missing.click(".day__nav button:nth-of-type(2)");
    await missing.waitForSelector(".day__nav button:nth-of-type(2)[aria-current]");
    if (await missing.isVisible("[data-shot-error]")) failures.push("Previous image error covers Habits");
    await missing.close();

    const page = await ctx.newPage();
    await page.goto(base + "/");
    await page.focus(".plant input");
    if (await page.locator(".plant").evaluate(el => +getComputedStyle(el).opacity < 0.95)) {
      failures.push("Plant is invisible on keyboard focus");
    }
    await page.fill(".plant input", "Rapat lokal");
    await page.press(".plant input", "Enter");
    await page.press(".plant input", "Enter");
    await page.waitForTimeout(2900);
    if (new URL(page.url()).search || !await page.evaluate(() =>
      document.querySelector(".hero__note").textContent === document.querySelector(".plant").dataset.empty
    )) failures.push("Plant changed URL or overwrote newer validation");

    const longTask = "W".repeat(40);
    await page.fill(".plant input", longTask);
    await page.press(".plant input", "Enter");
    await page.waitForSelector(".hero .is-grown", { timeout: 8000 });
    if (!(await page.textContent(".hero__note")).includes(longTask)) failures.push("Missing full planted task");
    const sign = await page.evaluate(() => [...document.querySelectorAll("[data-sign]")].map((el) => ({
      fontSize: parseFloat(getComputedStyle(el).fontSize),
      visible: el.getBoundingClientRect().height > 0,
      fits: el.firstChild.offsetHeight <= el.clientHeight && el.firstChild.scrollWidth <= el.clientWidth,
    })));
    if (sign.some(({ fontSize, visible, fits }) => visible && (fontSize < 12 || !fits))) {
      failures.push(`Long plant text became too small: ${JSON.stringify(sign)}`);
    }
    for (const fraction of [0.3, 0.7]) {
      const change = await page.evaluate(async fraction => {
        const card = document.querySelector(".faq details");
        const button = card.querySelector("summary");
        const answer = card.querySelector(".faq__answer");
        button.click();
        const opening = answer.getAnimations()[0];
        opening.currentTime = opening.effect.getTiming().duration * fraction;
        const height = () => answer.getBoundingClientRect().height;
        const before = height();
        button.click();
        const after = height();
        // The finished promise resolves before the component's finish event handler.
        const closing = answer.getAnimations()[0];
        if (closing) await new Promise(done => closing.addEventListener("finish", done, { once: true }));
        return { before, after, open: card.open };
      }, fraction);
      if (change.before <= 0 || Math.abs(change.before - change.after) > 1 || change.open) {
        failures.push(`FAQ jumped or stayed open at ${fraction}: ${JSON.stringify(change)}`);
      }
    }

    await page.setViewportSize({ width: 320, height: 640 });
    await page.goto(base + "/", { waitUntil: "networkidle" });
    await page.evaluate(() => {
      document.documentElement.style.fontSize = "32px";
      window.dispatchEvent(new Event("resize"));
      document.querySelector(".day__track").scrollIntoView();
    });
    await page.waitForTimeout(100);
    const short = await page.evaluate(() => ({
      headerBottom: document.querySelector(".bar").getBoundingClientRect().bottom,
      navBottom: document.querySelector(".day__nav").getBoundingClientRect().bottom,
      viewport: innerHeight,
    }));
    if (short.headerBottom > 100) failures.push(`Header wraps under large text: ${JSON.stringify(short)}`);
    if (short.navBottom > short.viewport) failures.push(`Demo navigation is below the short viewport: ${JSON.stringify(short)}`);

    await page.emulateMedia({ reducedMotion: "reduce" });
    for (const [width, height, text] of [[320, 640, 32], [740, 360, 16], [390, 844, 16], [1440, 900, 16]]) {
      await page.setViewportSize({ width, height });
      await page.evaluate(size => {
        document.documentElement.style.fontSize = `${size}px`;
        window.dispatchEvent(new Event("resize"));
      }, text);
      for (const index of [4, 2, 1, 3, 0]) {
        await page.locator(".day__nav button").nth(index).click();
        await page.evaluate(() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done))));
        const state = await page.evaluate(() => {
          const captions = [...document.querySelectorAll("[data-caption]")];
          const visible = captions.filter(c => c.getAttribute("aria-hidden") !== "true");
          const phone = document.querySelector(".phone");
          const nav = document.querySelector(".day__nav");
          return {
            current: visible.length === 1 ? captions.indexOf(visible[0]) : -1,
            phone: getComputedStyle(phone).visibility === "visible" && phone.offsetHeight > 150,
            fits: nav.scrollWidth <= nav.clientWidth + 1 && nav.getBoundingClientRect().right <= innerWidth + 1,
          };
        });
        if (state.current !== index || !state.phone || !state.fits) {
          failures.push(`Demo ${width}x${height} step ${index}: ${JSON.stringify(state)}`);
        }
      }
    }
    const row = page.locator(".w__list button").first();
    await row.click();
    await row.click();
    if (await page.textContent("[data-xp]") !== "265") failures.push("Undo did not restore XP");
    await row.click();
    await row.waitFor({ state: "hidden", timeout: 5000 });
    const undo = page.locator("[data-undo]");
    if (await undo.isVisible()) {
      await undo.click();
      if (await page.textContent("[data-xp]") !== "265" || !await row.isVisible() ||
          await row.getAttribute("aria-checked") !== "false" || !await row.evaluate(el => el === document.activeElement)) {
        failures.push("Undo after leaving did not restore the row, focus, and XP");
      }
      await row.click();
      await row.waitFor({ state: "hidden", timeout: 5000 });
    } else failures.push("A completed row cannot be restored after leaving");
    for (const button of (await page.locator(".w__list button").all()).slice(1)) await button.click();
    await page.waitForSelector(".w__empty:not([hidden])", { timeout: 5000 });
    if (await page.textContent("[data-xp]") !== "335") failures.push("Incorrect final XP");
    await page.click("[data-reset]");
    if (!(await page.textContent("[data-xp-status]")).includes("265") ||
        await undo.isVisible() || await page.locator(".w__list [aria-checked=true]").count()) failures.push("Stale XP or checked row after reset");
    if (!await page.locator("#unduh a[href='#pindah']").count() ||
        !/Android 10.*MB/s.test(await page.innerText("#unduh"))) failures.push("Missing APK requirements or update guide");

    await page.goto(base + "/en/#pindah");
    await page.click("[data-setlang]");
    await page.waitForURL(url => url.pathname === "/");
    if (new URL(page.url()).hash !== "#pindah" || !await page.locator("#pindah").isVisible()) {
      failures.push("Language switch lost the open update guide");
    }
    for (const [from, to] of [["/", "/en/"], ["/en/", "/"]]) {
      await page.goto(base + from);
      await page.click("details:has(#pindah) summary");
      await page.click("[data-setlang]");
      await page.waitForURL(url => url.pathname === to);
      if (new URL(page.url()).hash !== "#pindah" || !await page.locator("#pindah").isVisible()) {
        failures.push(`Language switch lost manually opened guide from ${from}`);
      }
    }
    for (const lang of ["id", "en"]) {
      const enlarged = await browser.newPage({ locale: lang, reducedMotion: "reduce", viewport: { width: 320, height: 640 } });
      try {
        await enlarged.goto(base + (lang === "id" ? "/" : "/en/"));
        await enlarged.evaluate(async () => {
          document.documentElement.style.fontSize = "200%";
          await document.fonts.ready;
          window.dispatchEvent(new Event("resize"));
        });
        await enlarged.waitForSelector(".day__track.is-flow");
        const hero = await enlarged.evaluate(() => ({
          title: document.querySelector(".hero h1").textContent.trim(),
          lead: document.querySelector(".hero__lead").textContent.trim(),
          aligned: getComputedStyle(document.querySelector(".hero__lead")).textAlign === "center",
          skipBottom: document.querySelector(".skip").getBoundingClientRect().bottom,
        }));
        if (hero.title !== (lang === "id" ? "Selesai Lebih Tenang." : "Done, Calmer.") ||
            hero.lead !== (lang === "id" ? "Atur Tugas, Habit, Sesi Fokus, dan Catatan Uang di Android. Gratis, tanpa Akun, dan tanpa Iklan."
              : "Manage Tasks, Habits, Focus Sessions, and Money on Android. Free, with No Account or Ads.") ||
            !hero.aligned || hero.skipBottom > 0) {
          failures.push(`Hero writing or alignment (${lang}): ${JSON.stringify(hero)}`);
        }
        const clipped = await enlarged.evaluate(() => {
          const content = document.querySelectorAll("h1, h2, h3, .hero__lead, .bar a, .day__nav button, .steps li, .end__links a, summary, .w__list button");
          return [...content].filter(el => {
            const rect = el.getBoundingClientRect();
            return rect.width && (rect.left < -1 || rect.right > innerWidth + 1 || el.scrollWidth > el.clientWidth + 1);
          }).map(el => el.textContent.trim().slice(0, 42));
        });
        if (clipped.length) failures.push(`Clipped text at 200% (${lang}): ${clipped.join(", ")}`);
        const shots = await enlarged.locator(".shot img").evaluateAll(imgs => imgs.map(img => img.getAttribute("src")));
        const release = await enlarged.evaluate(async () => (await fetch("/version.json")).json());
        const suffix = `-${release.version.replaceAll(".", "")}.webp`;
        if (new Set(shots).size !== 10 || shots.some(src => !src.endsWith(suffix))) {
          failures.push(`Demo does not show the ten ${release.version} screens (${lang})`);
        }
        const zoom = enlarged.locator("[data-zoom]");
        if (!await zoom.isVisible()) failures.push(`Cannot enlarge app screens (${lang})`);
        else {
          await enlarged.locator(".day__nav button").nth(1).click();
          await enlarged.waitForSelector(".day__nav button:nth-of-type(2)[aria-current]");
          await zoom.click();
          const enlargedShot = enlarged.locator("dialog[open] img");
          if (await enlarged.textContent("dialog[open] [data-k=count]") !== "3/4") {
            failures.push(`Enlarged Habits result does not match reduced motion (${lang})`);
          }
          if (!(await enlargedShot.getAttribute("src")).includes(`/${lang}/habits-terang-`) ||
              (await enlargedShot.boundingBox()).width <= (await enlarged.locator(".phone__screen").boundingBox()).width) {
            failures.push(`Enlargement shows wrong screen or size (${lang})`);
          }
          await enlarged.keyboard.press("Escape");
          if (await enlarged.isVisible("dialog") || !await zoom.evaluate(el => document.activeElement === el)) {
            failures.push(`Closing the preview lost keyboard focus (${lang})`);
          }
        }
        for (const theme of ["terang", "gelap"]) {
          const values = await enlarged.locator(`.phone__screen .shot--${theme} :is([data-k=left], [data-k=count], [data-k=percent])`).allTextContents();
          const expected = [lang === "id" ? "Tersisa 1 tugas" : "1 task left", "3/4",
            lang === "id" ? "Rp989.000" : "Rp989,000", "76%"];
          if (JSON.stringify(values) !== JSON.stringify(expected)) failures.push(`Wrong demo results (${lang}, ${theme}): ${values}`);
        }
        if (!await enlarged.locator("#unduh time[datetime]").count() ||
            !await enlarged.locator("#unduh [data-changes]").count()) failures.push(`Missing release date or changes (${lang})`);
        await enlarged.click("details:has(code) summary");
        const copy = enlarged.locator("[data-copy]");
        if (!await copy.isVisible()) failures.push(`No checksum copy button (${lang})`);
        else {
          await enlarged.evaluate(() => Object.defineProperty(navigator, "clipboard", {
            value: { writeText: async text => { window.copied = text; } },
          }));
          await copy.click();
          const feedback = enlarged.locator("[data-copy-status]");
          if (await enlarged.evaluate(() => window.copied) !== await enlarged.textContent("#tanya code") ||
              await feedback.textContent() !== await copy.getAttribute("data-success")) {
            failures.push(`Checksum not copied or confirmed (${lang})`);
          }
          await enlarged.evaluate(() => { navigator.clipboard.writeText = async () => { throw new Error("denied"); }; });
          await copy.click();
          if (await feedback.textContent() !== await copy.getAttribute("data-failure")) failures.push(`Missing copy fallback (${lang})`);
        }
        await enlarged.goto(base + (lang === "id" ? "/privasi/" : "/en/privacy/"));
        if (!await enlarged.getByText(lang === "id" ? "Periksa Pembaruan" : "Check for Updates", { exact: true }).count() ||
            !await enlarged.getByRole("heading", { name: lang === "id" ? "Cadangan dan Pemulihan" : "Backup and Restore" }).count()) {
          failures.push(`Privacy page does not match app labels (${lang})`);
        }
      } finally {
        await enlarged.close();
      }
    }
  } finally {
    await ctx.close();
  }
  return failures;
}
