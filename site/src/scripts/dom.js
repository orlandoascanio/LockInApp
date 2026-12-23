// Small helpers shared by every part of the site.

export const $ = (selector, root = document) => root.querySelector(selector);
export const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];

export const root = document.documentElement;
export const calm = matchMedia('(prefers-reduced-motion: reduce)');
export const plural = (n, one, many = one + 's') => `${n} ${n === 1 ? one : many}`;
export const clock = (ms) => {
  const s = Math.max(0, Math.ceil(ms / 1000));
  return `${String(Math.floor(s / 60)).padStart(2, '0')}:${String(s % 60).padStart(2, '0')}`;
};
export const at = (ms) => new Date(ms).toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' });
export const pick = (list) => list[Math.floor(Math.random() * list.length)];

// A dashed circle comes out rough-edged in Chrome, so rings are real arcs and
// their length is eased here. Percent runs clockwise from twelve o'clock.
const outExpo = (k) => (1 - 2 ** (-10 * k)) / (1 - 2 ** -10);
export function ring(path, centre, radius, moved = () => {}) {
  let shown = 0;
  let frame;
  const draw = (percent) => {
    shown = percent;
    const angle = Math.min(99.99, Math.max(.01, percent)) / 50 * Math.PI;
    const x = centre + Math.cos(angle) * radius;
    const y = centre + Math.sin(angle) * radius;
    path.setAttribute('d', `M${centre + radius} ${centre}A${radius} ${radius} 0 ${percent > 50 ? 1 : 0} 1 ${x} ${y}`);
    moved(percent);
  };
  draw(0);
  return (percent, ms = 900, ease = outExpo) => {
    cancelAnimationFrame(frame);
    if (!ms || calm.matches) return draw(percent);
    const from = shown;
    const began = performance.now();
    const step = (now) => {
      const k = Math.min(1, Math.max(0, (now - began) / ms));
      draw(from + (percent - from) * ease(k));
      if (k < 1) frame = requestAnimationFrame(step);
    };
    frame = requestAnimationFrame(step);
  };
}


export function slide(chip, target) {
  chip.style.setProperty('--x', `${target.offsetLeft}px`);
  chip.style.setProperty('--w', `${target.offsetWidth}px`);
}

// Box breathing, in fours.
export const steps = ['Breathe in', 'Hold', 'Breathe out', 'Hold'];
