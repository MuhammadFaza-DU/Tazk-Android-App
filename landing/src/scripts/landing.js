import { screens as live } from "./live.js";

const $ = (s, el = document) => el.querySelector(s);
const $$ = (s, el = document) => [...el.querySelectorAll(s)];
const root = document.documentElement;
const calm = matchMedia("(prefers-reduced-motion: reduce)");
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
const wait = (ms) => new Promise((done) => setTimeout(done, ms));

/* ---------- Mascot ---------- */

function hop(body, height = 15) {
  if (calm.matches) return;
  // Start from the visible pose, so rapid clicks never jump.
  const from = getComputedStyle(body).transform;
  body.getAnimations().forEach((a) => a.effect?.getKeyframes().some((k) => k.transform) && !(a instanceof CSSAnimation) && a.cancel());
  body.animate(
    [
      { transform: from === "none" ? "translateY(0) scale(1)" : from, easing: "ease-out" },
      { transform: "translateY(0) scale(1.06, .92)", offset: 0.16, easing: "cubic-bezier(.2,.7,.3,1)" },
      { transform: `translateY(${-height}%) scale(.97, 1.04)`, offset: 0.46, easing: "cubic-bezier(.6,0,.8,.4)" },
      { transform: "translateY(0) scale(1.05, .94)", offset: 0.74, easing: "ease-out" },
      { transform: "translateY(0) scale(1)" },
    ],
    { duration: 900 },
  );
}
const otter = $("button.otter");
otter.addEventListener("click", () => hop($(".otter__body", otter), 9));

const seen = new IntersectionObserver((entries) => {
  for (const e of entries) e.target.classList.toggle("is-seen", e.isIntersecting);
});
$$(".hero, .end, .data, .faq").forEach((el) => seen.observe(el));

/* ---------- Plant one thing ---------- */

const hero = $(".hero");
const duo = $(".duo");
const bed = $(".bed", duo);
const form = $(".plant");
const field = $("input", form);
const note = $(".hero__note");
const heroSign = $("[data-sign]", bed);
const endSign = $(".end [data-sign]");
const submit = $("button[type=submit]", form);

// The status always carries the full text. The illustrated board has limited room.
function write(sign, text) {
  sign.dataset.full = text;
  const words = document.createElement("span");
  words.textContent = text;
  sign.replaceChildren(words);
  const board = sign.offsetWidth;
  if (!board) return;
  sign.classList.remove("is-broken");
  const minimum = 12;
  let size = Math.max(board * 0.128, minimum);
  const fits = () => {
    sign.style.fontSize = `${size}px`;
    return words.offsetHeight <= sign.clientHeight && words.scrollWidth <= board;
  };
  while (!fits() && size > minimum) size = Math.max(minimum, size * 0.95);
  if (!fits()) sign.classList.add("is-broken");
  const letters = Array.from(text);
  while (!fits() && letters.length) {
    letters.pop();
    words.textContent = letters.join("").trimEnd() + "…";
  }
}
const refit = () => [heroSign, endSign].forEach((s) => s.textContent && write(s, s.dataset.full || s.textContent));
document.fonts.ready.then(refit);

let round = 0;
let slip;
async function plant(text) {
  const mine = ++round;
  slip?.remove();
  const done = () => {
    write(endSign, text);
    write(heroSign, text);
    duo.classList.add("is-grown");
    note.textContent = form.dataset.done.replace("{task}", () => text);
  };
  field.value = "";
  if (calm.matches) return done();

  // Any earlier sprout sinks back while the new seed is on its way.
  duo.classList.remove("is-grown");
  form.classList.add("is-sending");
  const stage = hero.getBoundingClientRect();
  const start = field.getBoundingClientRect();
  const soil = $(".bed__soil", bed).getBoundingClientRect();
  const y0 = start.top - stage.top + start.height / 2;
  const x1 = soil.left - stage.left + soil.width * 0.254;
  const y1 = soil.top - stage.top + soil.height * 0.74;

  slip = document.createElement("div");
  slip.className = "slip";
  slip.innerHTML = '<span><span><i class="slip__paper"></i><img src="/img/maskot/benih.webp" alt=""></span></span>';
  $(".slip__paper", slip).textContent = text;
  slip.setAttribute("aria-hidden", "true");
  hero.append(slip);
  const paper = $(".slip__paper", slip);
  // The paper appears right over the typed words, and the field is free for the next ones.
  const x0 = start.left - stage.left + Math.min(start.width, paper.offsetWidth - 36) / 2;
  slip.style.transform = `translate(${x0}px, ${y0}px)`;
  const seed = $("img", slip);
  const [across, down] = $$("span", slip);

  // Fold once downwards, once sideways, then roll into a seed.
  paper.animate(
    [
      { transform: "none", easing: "cubic-bezier(.5,0,.3,1)" },
      { transform: "translateY(-14px) scale(1.04)", offset: 0.24, easing: "cubic-bezier(.6,0,.3,1)" },
      { transform: "translateY(-14px) scale(1.02, .5)", offset: 0.46, easing: "cubic-bezier(.6,0,.3,1)" },
      { transform: "translateY(-14px) scale(.4, .5)", offset: 0.72, opacity: 1, easing: "ease-in" },
      { transform: "translateY(-14px) scale(.1, .3) rotate(40deg)", opacity: 0 },
    ],
    { duration: 780, fill: "both" },
  );
  seed.animate(
    [
      { transform: "translateY(-14px) scale(0) rotate(-60deg)", opacity: 0 },
      { transform: "translateY(-14px) scale(1.15) rotate(8deg)", opacity: 1, offset: 0.7 },
      { transform: "translateY(-14px) scale(1) rotate(0)", opacity: 1 },
    ],
    { duration: 340, delay: 560, fill: "both", easing: "ease-out" },
  );
  const FLY = { delay: 860, duration: 820, fill: "both" };
  across.animate([{ transform: "none" }, { transform: `translateX(${x1 - x0}px)` }], { ...FLY, easing: "cubic-bezier(.35,.1,.6,1)" });
  const fall = down.animate(
    [
      { transform: "none", easing: "cubic-bezier(.2,.6,.4,1)" },
      { transform: "translateY(-46px)", offset: 0.32, easing: "cubic-bezier(.55,0,.85,.5)" },
      { transform: `translateY(${y1 - y0}px)` },
    ],
    FLY,
  );
  seed.animate([{ rotate: "0deg" }, { rotate: "400deg" }], { ...FLY, easing: "ease-in" });

  await wait(1040);
  if (mine !== round) return;
  form.classList.remove("is-sending");
  await wait(140);
  if (mine !== round) return;
  duo.classList.add("is-digging");
  await fall.finished.catch(() => {});
  if (mine !== round) return;
  slip.remove();
  const body = $(".otter__body", otter);
  const pat = [{ transform: "none" }, { transform: "scale(1.05, .93)" }, { transform: "none" }];
  body.animate(pat, { duration: 260, iterations: 3, easing: "ease-in-out" });
  $(".bed__soil", bed).animate(
    [{ transform: "none" }, { transform: "scale(1.03, .9)" }, { transform: "scale(.99, 1.04)" }, { transform: "none" }],
    { duration: 380, iterations: 2, easing: "ease-out" },
  );
  await wait(760);
  if (mine !== round) return;
  done();
  await wait(420);
  if (mine !== round) return;
  duo.classList.remove("is-digging");
  hop(body, 5);
}

form.addEventListener("submit", (e) => {
  e.preventDefault();
  const text = field.value.trim().replace(/\s+/g, " ");
  if (!text) {
    round++;
    slip?.remove();
    slip = null;
    form.classList.remove("is-sending");
    duo.classList.remove("is-digging");
    if (heroSign.dataset.full) duo.classList.add("is-grown");
    field.setAttribute("aria-invalid", "true");
    note.textContent = form.dataset.empty;
    const box = $(".plant__field");
    box.classList.remove("is-asked");
    void box.offsetWidth;
    box.classList.add("is-asked");
    field.focus();
    return;
  }
  field.removeAttribute("aria-invalid");
  // Closes the keyboard on phones, so the valley is visible again.
  if (matchMedia("(pointer: coarse)").matches) field.blur();
  plant(text);
});
field.disabled = false;
submit.disabled = false;
form.removeAttribute("aria-busy");
form.classList.add("is-ready");

/* ---------- Closing: water the plant ---------- */

const endDuo = $(".duo--end");
let dry;
function water() {
  clearTimeout(dry);
  endDuo.classList.remove("is-watering");
  void endDuo.offsetWidth;
  endDuo.classList.add("is-watering", "is-grown");
  dry = setTimeout(() => endDuo.classList.remove("is-watering"), 3700);
}
new IntersectionObserver(
  (entries, self) => {
    if (!entries.some((e) => e.isIntersecting)) return;
    self.disconnect();
    water();
  },
  { threshold: 0.6 },
).observe(endDuo);
$(".otter--end").addEventListener("click", () => {
  water();
  if (calm.matches) return;
  $(".bed__plant").animate(
    [{ transform: "none" }, { transform: "rotate(-3deg) scale(.97, 1.03)" }, { transform: "rotate(2.4deg)" }, { transform: "rotate(-1.2deg)" }, { transform: "none" }],
    { duration: 1500, delay: 260, easing: "ease-in-out" },
  );
});

/* ---------- One day ---------- */

const layers = $$("[data-layer]");
const track = $(".day__track");
const stage = $(".day__stage");
const phone = $(".phone");
const helper = $(".phone__otter");
const captions = $$("[data-caption]");
const steps = $$(".day__nav button");
const rail = $(".day__rail i");
const clock = $("[data-clock]");
const sun = $("[data-sun]");
const moon = $("[data-moon]");
const arc = $(".day__arc");
const MINUTES = steps.map((b) => Number(b.dataset.minute));
const last = layers.length - 1;
const actors = layers.map((layer) => live[layer.dataset.layer]($$("[data-live]", layer)));

// Scroll only picks the screen. The change then plays to the end by itself, so it never rests halfway.
let screen = 0;
let since = Infinity;
const zoom = $("[data-zoom]");
const preview = $(".preview");
const previewScreen = $(".preview__screen", preview);
const unavailable = $("[data-shot-error]");
const currentShot = () => $(root.dataset.theme === "dark" ? ".shot--gelap" : ".shot--terang", layers[screen]);
function checkShot() {
  const image = $("img", currentShot());
  unavailable.hidden = !image.complete || image.naturalWidth > 0;
  zoom.hidden = !image.naturalWidth || !preview.showModal;
}
for (const image of $$(".shot img", phone)) {
  image.addEventListener("load", checkShot);
  image.addEventListener("error", checkShot);
}
new MutationObserver(checkShot).observe(root, { attributes: true, attributeFilter: ["data-theme"] });
checkShot();
zoom.addEventListener("click", () => {
  // Freeze the current frame so the enlarged numbers match the phone.
  const shot = currentShot().cloneNode(true);
  shot.className = "shot";
  previewScreen.replaceChildren(shot);
  $("#preview-title").textContent = $("span", steps[screen]).textContent;
  preview.showModal();
  preview.scrollTop = 0;
});
preview.addEventListener("close", () => previewScreen.replaceChildren());
preview.addEventListener("click", e => {
  if (e.target === preview) preview.close();
});
function pick(progress) {
  const pos = progress * layers.length;
  // A small margin keeps tiny scrolls at a border from flipping back and forth.
  if (pos > screen + 1.04 || pos < screen - 0.04) show(clamp(Math.floor(pos), 0, last));
  return screen;
}
function show(next) {
  if (next === screen) return;
  screen = next;
  checkShot();
  since = calm.matches ? -Infinity : performance.now() + 380;
  actors[next].draw(calm.matches ? 99 : 0);
}

// Height of the sun over the day: -1 below the horizon, 0 at its edges. u runs from 0 (left edge) to 1 (right edge).
const lerp = (stops, m) => {
  if (m <= stops[0][0]) return stops[0][1];
  for (let i = 1; i < stops.length; i++) {
    const [m1, u1] = stops[i];
    const [m0, u0] = stops[i - 1];
    if (m <= m1) return u0 + ((u1 - u0) * (m - m0)) / (m1 - m0);
  }
  return stops.at(-1)[1];
};
const SUN = [[430, 0.13], [750, 0.5], [960, 0.78], [1110, 0.95], [1170, 1.06]];
const MOON = [[1130, -0.06], [1275, 0.24]];
function placeOrb(el, u) {
  const { rx, ry, base } = place.arc;
  const a = Math.PI * u;
  el.style.transform = `translate3d(${-Math.cos(a) * rx}px, ${base - Math.sin(a) * ry}px, 0)`;
  el.style.opacity = clamp((u < 0.5 ? u + 0.05 : 1.05 - u) * 14);
}

let ticked = 0;
function drawDay(now) {
  const y = layers.map((_, i) => springs[`y${i}`].x);
  layers.forEach((layer, i) => {
    layer.style.transform = `translate3d(0, ${y[i] * 100}%, 0)`;
    const cover = i < last ? 1 - Math.min(...y.slice(i + 1)) : 0;
    layer.style.setProperty("--dim", (cover * 0.4).toFixed(3));
  });
  captions.forEach((c, i) => {
    c.setAttribute("aria-hidden", String(i !== screen));
    const o = springs[`o${i}`].x;
    c.style.opacity = clamp(o * 2 - 1);
    c.style.transform = `translate3d(0, ${(1 - o) * (i < screen ? -34 : 34)}px, 0)`;
  });
  steps.forEach((b, i) => (i === screen ? b.setAttribute("aria-current", "step") : b.removeAttribute("aria-current")));
  rail.style.transform = `scaleX(${clamp((springs.fill.x * layers.length - 0.5) / last)})`;
  const minute = springs.time.x;
  const m = Math.round(minute);
  const text = `${String(Math.floor(m / 60)).padStart(2, "0")}${clock.dataset.separator}${String(m % 60).padStart(2, "0")}`;
  // New digits cost a repaint, so the clock ticks a few times per change and always lands on the final minute.
  if (clock.textContent !== text && (m === MINUTES[screen] || now - ticked > 70)) {
    clock.textContent = text;
    ticked = now;
  }
  placeOrb(sun, lerp(SUN, minute));
  placeOrb(moon, lerp(MOON, minute));
  const near = clamp(springs.o2.x);
  helper.style.opacity = clamp(near * 3 - 1);
  helper.style.transform = `translate3d(0, ${(1 - near) * 40}%, 0) scale(${0.8 + near * 0.2})`;
}

steps.forEach((b, i) =>
  b.addEventListener("click", () => {
    if (place.flow) {
      show(i);
      wake();
      return;
    }
    const top = place.track + (place.run * (i + 0.5)) / layers.length;
    // While the phone is pinned the page can move at once: only the chosen screen slides in, not the ones between.
    const pinned = scrollY >= place.track - 2 && scrollY <= place.track + place.run + 2;
    scrollTo({ top, behavior: calm.matches || pinned ? "instant" : "smooth" });
  }),
);

/* ---------- Scroll ---------- */

const heroSky = $(".hero .depth--sky");
const heroFar = $(".hero .depth--far");
const heroText = $(".hero__text");
const endFar = $(".end .depth--far");
const end = $(".end");

// Positions are measured when the layout changes, never while scrolling.
let place;
function measure() {
  const y = (el) => el.getBoundingClientRect().top + scrollY;
  const flow = innerHeight < 530 || innerHeight < parseFloat(getComputedStyle(root).fontSize) * 35 ||
    (innerWidth <= 900 && innerHeight < 690);
  track.classList.toggle("is-flow", flow);
  const box = arc.getBoundingClientRect();
  const frame = $(".day__phone").getBoundingClientRect();
  place = {
    flow,
    h: innerHeight,
    track: y(track),
    run: track.offsetHeight - stage.offsetHeight,
    end: y(end),
    arc: { rx: box.width / 2, ry: box.height, base: box.bottom - frame.top - frame.height / 2 },
  };
}

function goals() {
  const { h } = place;
  const fill = place.flow ? (screen + .5) / layers.length : clamp((scrollY - place.track) / place.run);
  if (!place.flow) pick(fill);
  const goal = { hero: clamp(scrollY / h), end: clamp((place.end - scrollY) / h), fill, time: MINUTES[screen] };
  const y = (i) => springs[`y${i}`]?.x ?? (i <= screen ? 0 : 1);
  const top = layers.findLastIndex((_, i) => y(i) < 0.999);
  layers.forEach((_, i) => {
    goal[`o${i}`] = i === screen ? 1 : 0;
    goal[`y${i}`] = i <= screen ? 0 : 1;
    const spring = springs[`y${i}`];
    if (!spring) return;
    // Screens skipped by a jump never cross the view: they wait below until covered, or leave while still covered.
    if (i < screen && spring.x === 1) goal[`y${i}`] = y(screen) < 0.002 ? 0 : 1;
    if (i > screen && i < top && spring.x === 0) spring.x = 1;
    if (i < screen && spring.x === 1 && goal[`y${i}`] === 0) spring.x = 0;
  });
  return goal;
}

// Critically damped springs: speed changes gradually, there is no overshoot, and a new goal continues the current motion.
const RATE = { hero: 20, end: 20, fill: 14, time: 6 };
const SCREEN = 9;
const springs = {};
function step(spring, goal, rate, dt, unit) {
  const gap = spring.x - goal;
  if (calm.matches || (Math.abs(gap) < 0.0005 * unit && Math.abs(spring.v) < 0.005 * unit)) {
    spring.x = goal;
    spring.v = 0;
    return false;
  }
  const pull = (spring.v + rate * gap) * dt;
  const ease = Math.exp(-rate * dt);
  spring.x = goal + (gap + pull) * ease;
  spring.v = (spring.v - rate * pull) * ease;
  return true;
}

let frame = 0;
let before = 0;
let snap = false;
function draw(now) {
  const dt = Math.min(0.05, Math.max(0, now - before) / 1000);
  before = now;
  const goal = goals();
  let moving = false;
  for (const key in goal) {
    if (!springs[key] || snap) springs[key] = { x: goal[key], v: 0 };
    if (step(springs[key], goal[key], RATE[key] ?? SCREEN, dt, key === "time" ? 400 : 1)) moving = true;
  }
  snap = false;
  const p = calm.matches ? 0 : springs.hero.x;
  // The banks stay with the page. Hills and sky lag behind, so the valley gains depth.
  heroFar.style.transform = `translate3d(0, ${p * place.h * 0.1}px, 0)`;
  heroSky.style.transform = `translate3d(0, ${p * place.h * 0.3}px, 0)`;
  heroText.style.transform = `translate3d(0, ${p * place.h * 0.2}px, 0)`;
  heroText.style.opacity = calm.matches ? "" : clamp(1.3 - p * 2);
  endFar.style.transform = calm.matches ? "" : `translate3d(0, ${springs.end.x * place.h * 0.08}px, 0)`;
  drawDay(now);

  // The visible screen acts out its moment, then rests.
  const inView = scrollY > place.track - place.h * 0.6 && scrollY < place.track + place.run + place.h * 0.8;
  if (inView && !calm.matches) {
    if (since === Infinity && scrollY > place.track - place.h * 0.35) since = now + 300;
    const t = (now - since) / 1000;
    if (t >= 0 && t !== -Infinity) actors[screen].draw(t);
    // The running timer changes once a second, so it does not need every frame.
    if (actors[screen].tick && t > 1.6 && t < actors[screen].length) setTimeout(wake, 250);
    else if (since === Infinity || t < actors[screen].length) moving = true;
  }
  frame = moving ? requestAnimationFrame(draw) : 0;
}
function wake() {
  if (frame) return;
  before = performance.now() - 16;
  frame = requestAnimationFrame(draw);
}
const remeasure = () => {
  measure();
  refit();
  wake();
};
measure();
if (calm.matches) actors.forEach((a) => a.draw(99));
else actors[0].draw(0);
draw(0);
addEventListener("scroll", wake, { passive: true });
addEventListener("resize", remeasure);
calm.addEventListener("change", () => {
  if (calm.matches) {
    actors[screen].draw(99);
    since = -Infinity;
    $$("[data-in].is-waiting").forEach(el => el.classList.remove("is-waiting"));
  }
  wake();
});
new ResizeObserver(remeasure).observe(document.body);

// Decode images before they show, so their first appearance does not hold up a frame. Lazy ones follow once they load.
addEventListener("load", () => $$("main img").forEach((img) => img.decode().catch(() => {})));

/* ---------- Section links ---------- */

function go(target) {
  const top = target.id === "main" ? 0 : target.getBoundingClientRect().top + scrollY - (target.matches(".day, .end") ? 0 : $(".bar").offsetHeight + 24);
  const far = Math.abs(top - scrollY) > innerHeight * 1.6;
  const jump = () => {
    scrollTo({ top, behavior: "instant" });
    snap = true;
    since = -Infinity;
    goals();
    since = calm.matches ? -Infinity : performance.now() + 500;
    draw(performance.now());
  };
  if (calm.matches) jump();
  else if (!far || !document.startViewTransition) scrollTo({ top, behavior: "smooth" });
  else {
    root.style.setProperty("--jump", top > scrollY ? 1 : -1);
    document.startViewTransition(jump);
  }
}
document.addEventListener("click", (e) => {
  const link = e.target.closest('a[href^="#"]:not(.skip)');
  if (!link || e.metaKey || e.ctrlKey || e.shiftKey) return;
  const target = $(link.hash);
  if (!target) return;
  e.preventDefault();
  if (link.hash !== location.hash) history.pushState(null, "", link.hash === "#main" ? location.pathname : link.hash);
  if (link.hash === "#pindah") openGuide();
  else go(target);
  target.tabIndex = -1;
  target.focus({ preventScroll: true });
});

/* ---------- Questions ---------- */

const faq = $(".faq");
const copy = $("[data-copy]", faq);
if (copy) {
  copy.hidden = false;
  copy.addEventListener("click", async () => {
    const status = $("[data-copy-status]", faq);
    const code = $("code", faq);
    copy.disabled = true;
    status.textContent = "";
    try {
      await navigator.clipboard.writeText(code.textContent.trim());
      status.textContent = copy.dataset.success;
    } catch {
      const range = document.createRange();
      range.selectNodeContents(code);
      const selection = getSelection();
      selection?.removeAllRanges();
      selection?.addRange(range);
      status.textContent = copy.dataset.failure;
    } finally {
      copy.disabled = false;
    }
  });
}
const cards = $$("details", faq);
const isOpen = (card) => card.open && !card.classList.contains("is-closing");
function react() {
  const aha = cards.some(isOpen);
  if (aha !== faq.classList.contains("is-aha")) faq.classList.toggle("is-aha", aha);
}
for (const card of cards) {
  const answer = $(".faq__answer", card);
  let motion;
  $("summary", card).addEventListener("click", (e) => {
    e.preventDefault();
    const opening = !isOpen(card);
    // Continue from the height on screen, so a click midway turns around without a jump.
    const from = card.open ? answer.getBoundingClientRect().height : 0;
    const dim = card.open ? Number(getComputedStyle(answer).opacity) : 0;
    motion?.cancel();
    card.open = true;
    card.classList.toggle("is-closing", !opening);
    react();
    if (opening) hop($(".faq__otter .otter__body"), 7);
    const full = answer.scrollHeight;
    const to = opening ? full : 0;
    const settle = () => {
      card.classList.remove("is-closing");
      card.open = opening;
    };
    if (calm.matches) return settle();
    motion = answer.animate(
      [
        { height: `${from}px`, opacity: dim },
        { height: `${to}px`, opacity: opening ? 1 : 0 },
      ],
      { duration: 300 + 260 * (Math.abs(to - from) / Math.max(full, 1)), easing: "cubic-bezier(.22,1,.36,1)" },
    );
    motion.onfinish = settle;
  });
}

// Older browsers do not open the guide by themselves when a link points inside it.
function openGuide() {
  if (location.hash !== "#pindah") return;
  const guide = $("#pindah").closest("details");
  guide.open = true;
  react();
  const top = guide.getBoundingClientRect().top + scrollY - $(".bar").offsetHeight - 24;
  scrollTo({ top, behavior: "instant" });
}

/* ---------- Sections arrive once ---------- */

if (!calm.matches && location.hash !== "#pindah") {
  const arrive = new IntersectionObserver(
    (entries) => {
      for (const e of entries) {
        if (!e.isIntersecting) continue;
        e.target.classList.remove("is-waiting");
        e.target.classList.add("is-in");
        arrive.unobserve(e.target);
      }
    },
    { rootMargin: "0px 0px -14% 0px" },
  );
  for (const el of $$("[data-in]")) {
    // Anything already on screen stays put.
    if (el.getBoundingClientRect().top < innerHeight) continue;
    el.classList.add("is-waiting");
    arrive.observe(el);
  }
}
openGuide();
addEventListener("hashchange", openGuide);

/* ---------- Widget ---------- */

const xpBox = $(".xp");
const xpText = $("[data-xp]");
const xpBar = $(".xp__bar i");
const xpStatus = $("[data-xp-status]");
const gain = $(".xp__gain");
const list = $(".w__list");
const rows = $$("button", list);
const leftText = $("[data-left]");
const emptyText = $(".w__empty");
const reset = $("[data-reset]");
const undo = $("[data-undo]");
const completed = [];
const START = 265;
let xp = START;

function setXp(value) {
  xp = value;
  xpText.textContent = xp;
  xpBar.style.transform = `translateX(${(xp / 400 - 1) * 100}%)`;
}
function showGain(value) {
  gain.textContent = `${value > 0 ? "+" : "-"}${Math.abs(value)} XP`;
  gain.getAnimations().forEach((a) => a.cancel());
  const y = calm.matches ? 0 : value > 0 ? 10 : -10;
  gain.animate(
    [
      { opacity: 0, transform: `translateY(${y}px)`, easing: "cubic-bezier(.22,1,.36,1)" },
      { opacity: 1, transform: "none", offset: 0.25 },
      { opacity: 1, transform: "none", offset: 0.7 },
      { opacity: 0, transform: `translateY(${-y * 0.6}px)` },
    ],
    { duration: 1500 },
  );
}
function count() {
  const open = rows.filter((b) => !b.hidden).length;
  leftText.textContent = open ? leftText.dataset.left.replace("{count}", open) : "";
  emptyText.hidden = open > 0;
}

// As in the app, a finished row stays for a moment, so a slip can be taken back, and then leaves.
const leaving = new Map();
async function leave(b) {
  const mine = {};
  leaving.set(b, mine);
  await wait(1500);
  if (leaving.get(b) !== mine) return;
  // The widget keeps its size, like one on a home screen.
  if (!list.style.minHeight) list.style.minHeight = `${list.offsetHeight}px`;
  if (!calm.matches) {
    const going = b.animate(
      [
        { height: `${b.offsetHeight}px`, minHeight: 0, opacity: 1 },
        { height: 0, minHeight: 0, opacity: 0 },
      ],
      { duration: 300, easing: "cubic-bezier(.22,1,.36,1)" },
    );
    await going.finished.catch(() => {});
    if (leaving.get(b) !== mine) return;
  }
  leaving.delete(b);
  completed.push(b);
  undo.hidden = false;
  reset.hidden = false;
  if (document.activeElement === b) {
    const open = rows.filter((other) => !other.hidden && other !== b);
    const next = open.find((other) => rows.indexOf(other) > rows.indexOf(b)) ?? open.at(-1) ?? undo;
    next.focus();
  }
  b.hidden = true;
  count();
}

for (const b of rows) {
  b.addEventListener("click", () => {
    const on = b.getAttribute("aria-checked") !== "true";
    b.setAttribute("aria-checked", String(on));
    const value = Number(b.dataset.xpValue);
    if (on) hop($(".w__otter"));
    setXp(xp + (on ? value : -value));
    xpStatus.textContent = (on ? xpBox.dataset.up : xpBox.dataset.down).replace("{value}", value).replace("{xp}", xp);
    showGain(on ? value : -value);
    b.getAnimations().forEach((a) => a.effect?.getKeyframes().some((k) => k.height) && a.cancel());
    if (on) leave(b);
    else leaving.delete(b);
  });
}
undo.addEventListener("click", () => {
  const row = completed.pop();
  if (!row) return;
  row.hidden = false;
  row.click();
  count();
  row.focus();
  undo.hidden = completed.length === 0;
  reset.hidden = !completed.length && !leaving.size;
});
reset.addEventListener("click", () => {
  leaving.clear();
  completed.length = 0;
  undo.hidden = true;
  for (const b of rows) {
    b.getAnimations().forEach((a) => a.effect?.getKeyframes().some((k) => k.height) && a.cancel());
    b.hidden = false;
    b.setAttribute("aria-checked", "false");
  }
  setXp(START);
  xpStatus.textContent = reset.dataset.status.replace("{xp}", START);
  gain.getAnimations().forEach(a => a.cancel());
  gain.textContent = "";
  list.style.minHeight = "";
  count();
  rows[0].focus();
  reset.hidden = true;
});
let listWidth = list.offsetWidth;
new ResizeObserver(() => {
  if (list.offsetWidth === listWidth) return;
  listWidth = list.offsetWidth;
  list.style.minHeight = "";
}).observe(list);
