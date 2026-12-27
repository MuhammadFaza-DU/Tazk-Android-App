const $ = (s, el = document) => el.querySelector(s);
const $$ = (s, el = document) => [...el.querySelectorAll(s)];
const calm = matchMedia("(prefers-reduced-motion: reduce)");
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));

/* ---------- Mascot ---------- */

const otter = $("button.otter");
function hop(body) {
  if (calm.matches) return;
  // Start from the visible pose, so rapid clicks never jump.
  const from = getComputedStyle(body).transform;
  body.getAnimations().forEach((a) => a.cancel());
  body.animate(
    [
      { transform: from === "none" ? "translateY(0) scale(1)" : from, easing: "ease-out" },
      { transform: "translateY(0) scale(1.06, .92)", offset: 0.16, easing: "cubic-bezier(.2,.7,.3,1)" },
      { transform: "translateY(-15%) scale(.97, 1.04)", offset: 0.46, easing: "cubic-bezier(.6,0,.8,.4)" },
      { transform: "translateY(0) scale(1.05, .94)", offset: 0.74, easing: "ease-out" },
      { transform: "translateY(0) scale(1)" },
    ],
    { duration: 900 },
  );
}
otter.addEventListener("click", () => hop($(".otter__body", otter)));

const seen = new IntersectionObserver((entries) => {
  for (const e of entries) e.target.classList.toggle("is-seen", e.isIntersecting);
});
$$(".hero, .end").forEach((el) => seen.observe(el));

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
const narrow = matchMedia("(max-width: 900px) and (min-height: 521px), (max-width: 639px)");
// Clock on the phone, one stop per screen.
const MINUTES = [430, 750, 960, 1110, 1275];
const last = layers.length - 1;

// Scroll only picks the screen. The change then plays to the end by itself, so it never rests halfway.
let screen = 0;
function pick(progress) {
  const pos = progress * layers.length;
  // A small margin keeps tiny scrolls at a border from flipping back and forth.
  if (pos > screen + 1.04 || pos < screen - 0.04) screen = clamp(Math.floor(pos), 0, last);
  return screen;
}

let ticked = 0;
function drawDay(at, fill, rise, now) {
  layers.forEach((layer, i) => {
    const d = at - i;
    layer.style.transform = `translate3d(0, ${clamp(-d * 100, 0, 100)}%, 0)`;
    layer.style.setProperty("--dim", clamp(d * 0.4, 0, 0.4));
  });
  captions.forEach((c, i) => {
    const d = at - i;
    c.style.opacity = clamp(1 - Math.abs(d) * 2.05);
    c.style.transform = `translate3d(0, ${clamp(-d, -1, 1) * 44}px, 0)`;
  });
  steps.forEach((b, i) => (i === screen ? b.setAttribute("aria-current", "step") : b.removeAttribute("aria-current")));
  rail.style.transform = `scale${narrow.matches ? "X" : "Y"}(${fill})`;
  const i = clamp(Math.floor(at), 0, last - 1);
  const m = Math.round(MINUTES[i] + (MINUTES[i + 1] - MINUTES[i]) * (at - i));
  const text = `${String(Math.floor(m / 60)).padStart(2, "0")}${clock.dataset.separator}${String(m % 60).padStart(2, "0")}`;
  // New digits cost a repaint, so the clock ticks a few times per change and always lands on the final minute.
  if (clock.textContent !== text && (at === screen || now - ticked > 70)) {
    clock.textContent = text;
    ticked = now;
  }
  const near = clamp(1.6 - Math.abs(at - 2) * 2.4);
  helper.style.opacity = clamp(near * 3);
  helper.style.transform = `translate3d(0, ${(1 - near) * 46}%, 0) scale(${0.8 + near * 0.2})`;
  phone.style.transform = calm.matches ? "" : `translate3d(0, ${(1 - rise) * 14}%, 0) scale(${0.93 + rise * 0.07})`;
}

steps.forEach((b, i) =>
  b.addEventListener("click", () => {
    scrollTo({ top: place.track + (place.run * (i + 0.5)) / layers.length, behavior: calm.matches ? "auto" : "smooth" });
  }),
);

/* ---------- Scroll ---------- */

const heroScene = $(".hero .scene");
const heroText = $(".hero__text");
const lines = $$(".data__lines span");

// Positions are measured when the layout changes, never while scrolling.
let place;
function measure() {
  const y = (el) => el.getBoundingClientRect().top + scrollY;
  place = {
    h: innerHeight,
    track: y(track),
    run: track.offsetHeight - stage.offsetHeight,
    scene: heroScene.offsetHeight,
    lines: lines.map(y),
  };
}

function goals() {
  const { h } = place;
  const fill = clamp((scrollY - place.track) / place.run);
  return {
    hero: clamp(scrollY / h),
    fill,
    day: pick(fill),
    rise: clamp((h - place.track + scrollY) / (h * 0.9)),
    ...Object.fromEntries(place.lines.map((top, i) => [`line${i}`, clamp((h * 0.88 - top + scrollY) / (h * 0.3))])),
  };
}

// Critically damped springs: speed changes gradually, there is no overshoot, and a new goal continues the current motion.
const FOLLOW = 20;
const SCREEN = 8.5;
const springs = {};
function step(spring, goal, rate, dt) {
  const gap = spring.x - goal;
  if (calm.matches || (Math.abs(gap) < 0.0005 && Math.abs(spring.v) < 0.005)) {
    spring.x = goal;
    spring.v = 0;
    return false;
  }
  const pull = (spring.v + rate * gap) * dt;
  const fade = Math.exp(-rate * dt);
  spring.x = goal + (gap + pull) * fade;
  spring.v = (spring.v - rate * pull) * fade;
  return true;
}

let frame = 0;
let before = 0;
function draw(now) {
  const dt = Math.max(0, now - before) / 1000;
  before = now;
  const goal = goals();
  let moving = false;
  for (const key in goal) {
    springs[key] ??= { x: goal[key], v: 0 };
    if (step(springs[key], goal[key], key === "day" ? SCREEN : FOLLOW, dt)) moving = true;
  }
  const hero = springs.hero.x;
  if (!calm.matches) {
    // The mascot sinks together with the ground it stands on.
    heroScene.style.transform = otter.style.transform = `translate3d(0, ${hero * place.scene * 0.16}px, 0)`;
    heroText.style.transform = `translate3d(0, ${hero * 90}px, 0)`;
    heroText.style.opacity = clamp(1.25 - hero * 1.9);
  } else {
    heroScene.style.transform = otter.style.transform = heroText.style.transform = heroText.style.opacity = "";
  }
  drawDay(springs.day.x, springs.fill.x, springs.rise.x, now);
  lines.forEach((line, i) => (line.style.opacity = calm.matches ? 1 : 0.22 + 0.78 * springs[`line${i}`].x));
  frame = moving ? requestAnimationFrame(draw) : 0;
}
function wake() {
  if (frame) return;
  before = performance.now() - 16;
  frame = requestAnimationFrame(draw);
}
const remeasure = () => {
  measure();
  wake();
};
measure();
draw(0);
addEventListener("scroll", wake, { passive: true });
addEventListener("resize", remeasure);
calm.addEventListener("change", wake);
new ResizeObserver(remeasure).observe(document.body);

// Decode images before they show, so their first appearance does not hold up a frame. Lazy ones follow once they load.
addEventListener("load", () => $$("main img").forEach((img) => img.decode().catch(() => {})));

// Older browsers do not open the guide by themselves when a link points inside it.
const guide = $("#pindah")?.closest("details");
if (guide && location.hash === "#pindah" && !guide.open) {
  guide.open = true;
  $("#pindah").scrollIntoView({ behavior: "instant" });
}

/* ---------- Sections rise in once ---------- */

if (!calm.matches) {
  const arrive = new IntersectionObserver(
    (entries) => {
      for (const e of entries) {
        if (!e.isIntersecting) continue;
        e.target.classList.remove("is-waiting");
        arrive.unobserve(e.target);
      }
    },
    { rootMargin: "0px 0px -12% 0px" },
  );
  for (const el of $$(".day > h2, .widget__text, .home, .data p, .get__main, .get__steps li, .faq > *, .end__text")) {
    // Anything already on screen stays put.
    if (el.getBoundingClientRect().top < innerHeight) continue;
    el.classList.add("rises", "is-waiting");
    arrive.observe(el);
  }
}
/* ---------- Widget ---------- */

const xpBox = $(".xp");
const xpText = $("[data-xp]");
const xpBar = $(".xp__bar i");
const xpStatus = $("[data-xp-status]");
const gain = $(".xp__gain");
let xp = 265;
$$(".w button").forEach((b) =>
  b.addEventListener("click", () => {
    const on = b.getAttribute("aria-checked") !== "true";
    b.setAttribute("aria-checked", String(on));
    const value = Number(b.dataset.xpValue);
    if (on) hop($(".w__otter"));
    xp += on ? value : -value;
    xpText.textContent = xp;
    xpBar.style.transform = `translateX(${(xp / 400 - 1) * 100}%)`;
    xpStatus.textContent = (on ? xpBox.dataset.up : xpBox.dataset.down).replace("{value}", value).replace("{xp}", xp);
    gain.textContent = `${on ? "+" : "−"}${value} XP`;
    gain.getAnimations().forEach((a) => a.cancel());
    const y = calm.matches ? 0 : on ? 10 : -10;
    gain.animate(
      [
        { opacity: 0, transform: `translateY(${y}px)`, easing: "cubic-bezier(.22,1,.36,1)" },
        { opacity: 1, transform: "none", offset: 0.25 },
        { opacity: 1, transform: "none", offset: 0.7 },
        { opacity: 0, transform: `translateY(${-y * 0.6}px)` },
      ],
      { duration: 1500 },
    );
  }),
);
