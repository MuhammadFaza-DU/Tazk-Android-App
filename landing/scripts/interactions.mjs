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
    await offline.close();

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

    await page.goto(base + "/en/#pindah");
    await page.click("[data-setlang]");
    await page.waitForURL(url => url.pathname === "/");
    if (new URL(page.url()).hash !== "#pindah" || !await page.locator("#pindah").isVisible()) {
      failures.push("Language switch lost the open update guide");
    }
  } finally {
    await ctx.close();
  }
  return failures;
}
