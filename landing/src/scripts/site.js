// Shared by every page: theme switch, button press, language choice, and the top bar.
const root = document.documentElement;
const toggle = document.querySelector(".theme");
const themeColor = document.querySelector('meta[name="theme-color"]');
const calm = matchMedia("(prefers-reduced-motion: reduce)");

function save(key, value) {
  try {
    localStorage.setItem(key, value);
  } catch {
    // Private browsing can refuse storage. The choice still applies to this page.
  }
}

/* ---------- Theme: dusk falls ---------- */

// One timeline from day (0) to night (1). Going back to day plays it in reverse, and a click midway turns it around on the spot.
const DUSK = 2000;
const at = (offset, frame) => ({ ...frame, offset });
const fade = (from, start, end, to) => [at(0, from), at(start, from), at(end, to), at(1, to)];
const opacity = (from, start, end, to) => fade({ opacity: from }, start, end, { opacity: to });
const sink = "cubic-bezier(0.45, 0, 0.75, 0.6)";
const lift = "cubic-bezier(0.2, 0.6, 0.35, 1)";

const PARTS = [
  [".time--senja", [at(0, { opacity: 0 }), at(0.42, { opacity: 1 }), at(0.92, { opacity: 1 }), at(1, { opacity: 0 })]],
  [".time--terang", opacity(1, 0.42, 0.6, 0)],
  [".time--gelap", opacity(0, 0.46, 0.92, 1)],
  [".shot--gelap", opacity(0, 0.5, 0.86, 1)],
  [".fly", (el, i) => opacity(0, 0.68 + (i % 8) * 0.02, 0.84 + (i % 8) * 0.02, 0.9)],
  // The sun drops in an arc to the middle of the horizon and hides behind the hills.
  [".orb--sun", [at(0, { transform: "none" }), at(0.62, { transform: "translateX(calc(47.5% - var(--x)))" }), at(1, { transform: "translateX(calc(47.5% - var(--x)))" })], "move"],
  [".orb--sun .orb__y", [at(0, { transform: "none", easing: sink }), at(0.62, { transform: "translateY(var(--set))" }), at(1, { transform: "translateY(var(--set))" })], "move"],
  [".orb--sun", opacity(1, 0.62, 0.7, 0)],
  [".orb--moon", fade({ transform: "translateX(calc(31% - var(--x)))" }, 0.5, 1, { transform: "none" }), "move"],
  [".orb--moon .orb__y", [at(0, { transform: "translateY(var(--set))" }), at(0.5, { transform: "translateY(var(--set))", easing: lift }), at(1, { transform: "none" })], "move"],
  [".orb--moon", opacity(0, 0.5, 0.58, 1)],
  // The mascot lies down to sleep. The new pose appears before the old one goes.
  [".otter__awake", opacity(1, 0.82, 0.84, 0)],
  [".otter__awake", [at(0, { scale: "1" }), at(0.74, { scale: "1", easing: "ease-in" }), at(0.84, { scale: "1.1 0.72" }), at(1, { scale: "1.1 0.72" })], "move"],
  [".otter__asleep", opacity(0, 0.79, 0.82, 1)],
  [".otter__asleep", [at(0, { scale: "0.94 1.3" }), at(0.8, { scale: "0.94 1.3", easing: "ease-out" }), at(1, { scale: "1" })], "move"],
  [".duo", fade({ filter: "brightness(1) saturate(1)" }, 0.45, 0.95, { filter: "brightness(0.76) saturate(0.9)" })],
];
// Backgrounds pass through dusk. Text changes in one short step, right when light text starts to read better than dark.
const DUSK_COLORS = { "--canvas": "#dcbf9f", "--surface": "#e8cfb2", "--alt": "#cfb08e" };
const COLORS = ["--canvas", "--surface", "--alt", "--line", "--ink", "--muted", "--primary", "--primary-deep", "--on-primary", "--honey", "--label"];

// Only what is on screen changes frame by frame, and the rest switches at once. Moving the colors of the whole page would hold up every frame.
const ROOMS = ".bar, .hero__text, .day__side, .day__arc, .phone__status, .widget, .data, .faq, .end__text, .foot, .prose";
const onScreen = (el) => {
  const box = el.getBoundingClientRect();
  return box.bottom > -innerHeight * 0.3 && box.top < innerHeight * 1.3;
};

// Read from the stylesheet itself, which costs no style work.
function readPalettes() {
  const found = {};
  for (const sheet of document.styleSheets) {
    for (const rule of sheet.cssRules) {
      const theme = /^:root(\[data-theme="?dark"?\])?$/.exec(rule.selectorText ?? "");
      if (theme) found[theme[1] ? "dark" : "light"] ??= Object.fromEntries(COLORS.map((name) => [name, rule.style.getPropertyValue(name).trim()]));
    }
  }
  return found;
}
let palettes;

// All colors share one list of keyframes, so each part needs a single animation.
function colorFrames({ light, dark }) {
  const frames = [];
  for (const name of COLORS) {
    const [from, to, mid] = [light[name], dark[name], DUSK_COLORS[name]];
    const stops = mid ? [[0, from], [0.42, mid], [0.5, mid], [name === "--canvas" ? 0.92 : 0.7, to], [1, to]] : [[0, from], [0.5, from], [0.6, to], [1, to]];
    for (const [offset, value] of stops) frames.push(at(offset, { [name]: value }));
  }
  return frames.sort((a, b) => a.offset - b.offset);
}

let run = null;
function startDusk(next) {
  const still = calm.matches;
  const duration = still ? 320 : DUSK;
  const animations = [];
  const play = (el, frames, options) => {
    const a = el.animate(frames, { duration, fill: "both", ...options });
    if (next === "light") {
      a.currentTime = duration;
      a.playbackRate = -1;
    }
    animations.push(a);
  };
  // The night layer fades in over the day color, so that color has to stay underneath until the end.
  root.classList.add("is-dusk");
  const frames = colorFrames(palettes);
  [...document.querySelectorAll(ROOMS)].filter(onScreen).forEach((el) => play(el, frames));
  play(document.body, PARTS[0][1], { pseudoElement: "::before" });
  play(document.body, PARTS[2][1], { pseudoElement: "::after" });
  for (const [selector, frames, kind] of PARTS) {
    if (still && kind === "move") continue;
    [...document.querySelectorAll(selector)].filter(onScreen).forEach((el, i) => play(el, typeof frames === "function" ? frames(el, i) : frames));
  }
  run = { animations };
  // The stylesheet already holds the final look, so the animations can go once they arrive.
  const current = run;
  animations[0].onfinish = () => {
    if (run !== current) return;
    animations.forEach((a) => a.cancel());
    root.classList.remove("is-dusk");
    run = null;
  };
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
  if (run) {
    run.animations.forEach((a) => a.reverse());
  } else {
    palettes ??= readPalettes();
    startDusk(next);
  }
  setTheme(next);
});

/* ---------- Press ---------- */

// A quick tap is over before the button has visibly moved, so the pressed look stays for a moment.
const HOLD = 140;
const pressed = new Map();
function press(el) {
  if (!el || pressed.has(el)) return;
  pressed.set(el, performance.now());
  el.classList.add("is-pressed");
}
function release() {
  for (const [el, since] of pressed) {
    pressed.delete(el);
    setTimeout(() => pressed.has(el) || el.classList.remove("is-pressed"), Math.max(0, HOLD - performance.now() + since));
  }
}
const control = (e) => e.target.closest?.(".btn, .tap");
addEventListener("pointerdown", (e) => e.button === 0 && press(control(e)));
addEventListener("keydown", (e) => {
  const el = control(e);
  if (el && !e.repeat && (e.key === "Enter" || (e.key === " " && el.tagName === "BUTTON"))) press(el);
});
for (const type of ["pointerup", "pointercancel", "keyup", "blur", "dragstart"]) addEventListener(type, release);

/* ---------- Language and top bar ---------- */

for (const link of document.querySelectorAll("[data-setlang]")) {
  link.addEventListener("click", () => {
    save("tazk-lang", link.dataset.setlang);
    const guide = document.querySelector("#pindah")?.closest("details");
    const readingGuide = guide?.open && !guide.classList.contains("is-closing");
    link.hash = readingGuide ? "#pindah" : location.hash === "#pindah" ? "" : location.hash;
  });
}

const bar = document.querySelector(".bar");
const hero = document.querySelector(".hero");
const paintBar = () => bar.classList.toggle("is-solid", scrollY > (hero ? innerHeight * 0.55 : 8));
addEventListener("scroll", paintBar, { passive: true });
addEventListener("resize", paintBar);
paintBar();
new ResizeObserver(() => root.style.setProperty("--bar", `${bar.offsetHeight}px`)).observe(bar);
