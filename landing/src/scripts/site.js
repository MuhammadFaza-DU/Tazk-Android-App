// Shared by every page: theme switch, language choice, and the top bar.
const root = document.documentElement;
const toggle = document.querySelector(".theme");
const themeColor = document.querySelector('meta[name="theme-color"]');

function save(key, value) {
  try {
    localStorage.setItem(key, value);
  } catch {
    // Private browsing can refuse storage. The choice still applies to this page.
  }
}

function setTheme(theme) {
  root.dataset.theme = theme;
  toggle.setAttribute("aria-checked", String(theme === "dark"));
  themeColor.content = theme === "dark" ? "#0f1a14" : "#f4f1ea";
}
setTheme(root.dataset.theme);
toggle.addEventListener("click", () => {
  const next = root.dataset.theme === "dark" ? "light" : "dark";
  save("tazk-theme", next);
  setTheme(next);
});

for (const link of document.querySelectorAll("[data-setlang]")) {
  link.addEventListener("click", () => save("tazk-lang", link.dataset.setlang));
}

const bar = document.querySelector(".bar");
const hero = document.querySelector(".hero");
const paintBar = () => bar.classList.toggle("is-solid", scrollY > (hero ? innerHeight * 0.55 : 8));
addEventListener("scroll", paintBar, { passive: true });
addEventListener("resize", paintBar);
paintBar();
new ResizeObserver(() => root.style.setProperty("--bar", `${bar.offsetHeight}px`)).observe(bar);
