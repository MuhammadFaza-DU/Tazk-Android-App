// What happens on each app screen in the phone. Live.astro places the shapes. draw(t) sets the look t seconds after the screen arrived.

const clamp = (v) => Math.min(1, Math.max(0, v));
const ease = (v) => 1 - (1 - v) ** 3;
const span = (t, start, length) => ease(clamp((t - start) / length));
// Overshoots a little before it settles, for ticks and boxes.
const pop = (v) => (v <= 0 ? 0 : v >= 1 ? 1 : 1 + 2.4 * (v - 1) ** 3 + 1.4 * (v - 1) ** 2);
const mix = (a, b, v) => a + (b - a) * v;

// Every element exists once per theme, so each change goes to both.
function parts(roots) {
  const all = {};
  for (const root of roots) for (const el of root.querySelectorAll("[data-k]")) (all[el.dataset.k] ??= []).push(el);
  const memo = new Map();
  const changed = (key, value) => memo.get(key) !== value && memo.set(key, value);
  return {
    all,
    attr(k, name, value) {
      const v = typeof value === "number" ? +value.toFixed(2) : value;
      if (changed(k + name, v)) all[k].forEach((el) => el.setAttribute(name, v));
    },
    text(k, value) {
      if (changed(k, value)) all[k].forEach((el) => (el.textContent = value));
    },
  };
}

function check(p, t, start) {
  p.attr("box", "opacity", t < start ? 0 : 1);
  p.attr("box", "style", `transform: scale(${pop(clamp((t - start) / 0.42)).toFixed(3)})`);
  p.attr("tick", "stroke-dashoffset", 1 - span(t, start + 0.16, 0.3));
}

const pad = (n) => String(n).padStart(2, "0");

export const screens = {
  // A task gets checked: it is crossed out, one less is left, and XP goes up by 15.
  home(roots) {
    const p = parts(roots);
    const line = p.all.strike[0];
    const [x1, x2] = [Number(line.getAttribute("x1")), Number(line.getAttribute("x2"))];
    return {
      length: 2.6,
      draw(t) {
        check(p, t, 0.6);
        const strike = span(t, 0.85, 0.5);
        p.attr("strike", "opacity", strike > 0 ? 1 : 0);
        p.attr("strike", "x2", mix(x1, x2, strike));
        p.attr("dim", "opacity", strike * 0.5);
        p.text("left", t < 1.1 ? "2" : "1");
        const gain = span(t, 1.15, 0.8);
        p.text("points", String(Math.round(mix(265, 280, gain))));
        p.attr("xp", "opacity", gain > 0 ? 1 : 0);
        p.attr("xp", "width", mix(15, 37.5, gain));
      },
    };
  },
  // Minutes of reading add up to the target, and the habit completes itself.
  habits(roots) {
    const p = parts(roots);
    const unit = p.all.minutes[0].dataset.unit;
    return {
      length: 3,
      draw(t) {
        p.text("minutes", `${Math.round(mix(0, 25, span(t, 0.4, 1.4)))} / 25 ${unit}`);
        check(p, t, 1.75);
        p.text("count", t < 1.95 ? "2" : "3");
        p.text("ring", `${Math.round(mix(50, 75, span(t, 1.95, 0.7)))}%`);
      },
    };
  },
  // The timer winds to 18:18, then runs in real time.
  fokus(roots) {
    const p = parts(roots);
    return {
      length: Infinity,
      draw(t) {
        const left = t < 1.5 ? Math.round(mix(1500, 1098, span(t, 0, 1.4))) : Math.max(0, 1098 - Math.floor(t - 1.5));
        const text = `${pad(Math.floor(left / 60))}:${pad(left % 60)}`;
        for (let i = 0; i < 5; i++) p.text(`t${i}`, text[i]);
        p.attr("arc", "stroke-dashoffset", (1 - left / 1500).toFixed(4));
      },
    };
  },
  // Lunch is added, and what is left goes down by its price.
  uang(roots) {
    const p = parts(roots);
    const comma = p.all.left[0].textContent.includes(",") ? "," : ".";
    return {
      length: 2.6,
      draw(t) {
        p.attr("food", "opacity", 1 - span(t, 0.45, 0.5));
        const left = Math.round(mix(1007, 989, span(t, 0.95, 1.3)));
        const text = left >= 1000 ? `1${comma}${String(left - 1000).padStart(3, "0")}` : String(left);
        p.text("left", `Rp${text}${comma}000`);
      },
    };
  },
  // The week builds up: bars grow, the share of finished tasks counts, and the habit calendar fills in.
  statistik(roots) {
    const p = parts(roots);
    const bars = [0, 1, 2, 3, 4, 5, 6].map((i) => {
      const { top, bottom } = p.all[`b${i}`][0].dataset;
      return [Number(top), Number(bottom)];
    });
    return {
      length: 3,
      draw(t) {
        p.text("percent", `${Math.round(76 * span(t, 0.1, 1.3))}%`);
        bars.forEach(([top, bottom], i) => {
          const y = mix(bottom - 8, top, span(t, 0.15 + i * 0.08, 0.9));
          p.attr(`b${i}`, "y", y);
          p.attr(`b${i}`, "height", bottom - y);
        });
        for (let i = 0; i < 28; i++) p.attr(`c${i}`, "opacity", 1 - span(t, 0.9 + i * 0.045, 0.3));
      },
    };
  },
};
