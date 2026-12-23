// The feature grid: a breath you can take, and a schedule you can change.
import { $, $$ } from './dom.js';

// One breath in when it's first seen, then in and out as the pointer comes back.
const breath = $('[data-breath]');
const word = $('[data-breath-word]');
function breathe() {
  const out = breath.classList.toggle('full');
  word.textContent = out ? 'Breathe in' : 'Breathe out';
}
new IntersectionObserver(([entry], watch) => {
  if (!entry.isIntersecting) return;
  watch.disconnect();
  breathe();
}, { threshold: .6 }).observe(breath);
breath.addEventListener('pointerenter', (event) => { if (event.pointerType === 'mouse') breathe(); });
breath.addEventListener('click', breathe);

const days = $$('.days button');
const note = $('[data-plan]');
const list = new Intl.ListFormat('en-GB');
function plan() {
  const on = days.map((day) => day.getAttribute('aria-pressed') === 'true');
  const names = days.filter((_, i) => on[i]).map((day) => day.getAttribute('aria-label'));
  const is = (...want) => on.every((value, i) => value === want.includes(i));
  note.textContent = !names.length ? 'Doesn’t run on any day.'
    : names.length === 7 ? 'Starts by itself every day.'
    : is(0, 1, 2, 3, 4) ? 'Starts by itself on weekdays.'
    : is(5, 6) ? 'Starts by itself at weekends.'
    : `Starts by itself on ${list.format(names)}.`;
}
days.forEach((day) => day.addEventListener('click', () => {
  day.setAttribute('aria-pressed', day.getAttribute('aria-pressed') !== 'true');
  plan();
}));
