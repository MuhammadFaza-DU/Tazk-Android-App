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

// Each screen rests for a moment before the next one slides up.
const HOLD = 0.32;
const settle = (raw) => {
  const i = Math.min(last - 1, Math.floor(raw));
  const f = clamp((raw - i - HOLD) / (1 - HOLD * 2));
  return i + f * f * (3 - 2 * f);
};

function drawDay(raw, rise) {
  const at = calm.matches ? Math.round(raw) : settle(raw);
  layers.forEach((layer, i) => {
    const d = at - i;
    const y = clamp(-d * 100, 0, 100);
    layer.style.transform = `translate3d(0, ${y}%, 0)`;
    layer.style.setProperty("--dim", d > 0 ? Math.min(0.4, d * 0.4) : 0);
  });
  captions.forEach((c, i) => {
    const d = at - i;
    c.style.opacity = clamp(1 - Math.abs(d) * 2.05);
    c.style.transform = `translate3d(0, ${clamp(-d, -1, 1) * 44}px, 0)`;
  });
  const now = Math.round(at);
  steps.forEach((b, i) => (i === now ? b.setAttribute("aria-current", "step") : b.removeAttribute("aria-current")));
  rail.style.transform = `scale${narrow.matches ? "X" : "Y"}(${(at + 1) / (last + 1)})`;
  const i = Math.min(last - 1, Math.floor(at));
  const m = Math.round(MINUTES[i] + (MINUTES[i + 1] - MINUTES[i]) * (at - i));
  const text = `${String(Math.floor(m / 60)).padStart(2, "0")}${clock.dataset.separator}${String(m % 60).padStart(2, "0")}`;
  if (clock.textContent !== text) clock.textContent = text;
  const near = clamp(1.6 - Math.abs(at - 2) * 2.4);
  helper.style.opacity = clamp(near * 3);
  helper.style.transform = `translate3d(0, ${(1 - near) * 46}%, 0) scale(${0.8 + near * 0.2})`;
  phone.style.transform = calm.matches ? "" : `translate3d(0, ${(1 - rise) * 14}%, 0) scale(${0.93 + rise * 0.07})`;
}

steps.forEach((b, i) =>
  b.addEventListener("click", () => {
    const top = track.getBoundingClientRect().top + scrollY;
    scrollTo({ top: top + ((track.offsetHeight - stage.offsetHeight) * i) / last, behavior: calm.matches ? "auto" : "smooth" });
  }),
);

/* ---------- Scroll ---------- */

const heroScene = $(".hero .scene");
const heroText = $(".hero__text");
const lines = $$(".data__lines span");
const cur = { hero: 0, day: 0, rise: 0 };
let frame = 0;
let before = 0;

function goals() {
  const h = innerHeight;
  const box = track.getBoundingClientRect();
  return {
    hero: clamp(scrollY / h),
    day: clamp(-box.top / (box.height - stage.offsetHeight)) * last,
    rise: clamp((h - box.top) / (h * 0.9)),
  };
}

function draw(now) {
  const goal = goals();
  // Ease toward the scroll position. Time-based, so 60 Hz and 120 Hz feel the same.
  const k = calm.matches || !before ? 1 : 1 - Math.exp(-(now - before) / 85);
  before = now;
  let moving = false;
  for (const key in cur) {
    const gap = goal[key] - cur[key];
    if (Math.abs(gap) < 0.0006) cur[key] = goal[key];
    else {
      cur[key] += gap * k;
      moving = true;
    }
  }
  if (!calm.matches) {
    // The mascot sinks together with the ground it stands on.
    heroScene.style.transform = otter.style.transform = `translate3d(0, ${cur.hero * heroScene.offsetHeight * 0.16}px, 0)`;
    heroText.style.transform = `translate3d(0, ${cur.hero * 90}px, 0)`;
    heroText.style.opacity = clamp(1.25 - cur.hero * 1.9);
  } else {
    heroScene.style.transform = otter.style.transform = heroText.style.transform = heroText.style.opacity = "";
  }
  drawDay(cur.day, cur.rise);
  for (const line of lines) {
    const r = line.getBoundingClientRect();
    line.style.opacity = calm.matches ? 1 : 0.22 + 0.78 * clamp((innerHeight * 0.88 - r.top) / (innerHeight * 0.3));
  }
  frame = moving ? requestAnimationFrame(draw) : 0;
  if (!moving) before = 0;
}
function wake() {
  if (frame) return;
  before = performance.now() - 16;
  frame = requestAnimationFrame(draw);
}
addEventListener("scroll", wake, { passive: true });
addEventListener("resize", wake);
calm.addEventListener("change", wake);
Object.assign(cur, goals());
draw(0);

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
