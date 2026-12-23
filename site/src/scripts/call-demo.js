// The same click on Discord, blocked three ways.
import { $, $$, slide } from './dom.js';

const demo = $('.demo');
const chip = $('.seg-chip', demo);
const choices = $$('.seg button', demo);
const notes = {
  close: 'The app closes, and the call closes with it. Your friends hear you leave.',
  hide: 'The call carries on, but nothing stops you. One click on the Dock and Discord is back.',
  guard: 'Quietwhile hides Discord again each time you open it. The call carries on behind it.',
};
let joined = Date.now() - (42 * 60 + 7) * 1000;
let hungUp = null;

function count() {
  const s = Math.floor(((hungUp ?? Date.now()) - joined) / 1000);
  $('[data-demo-time]').textContent = `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;
}

function choose(button) {
  const { method } = button.dataset;
  choices.forEach((other) => {
    other.setAttribute('aria-checked', other === button);
    other.tabIndex = other === button ? 0 : -1;
  });
  slide(chip, button);
  if (method === 'close') hungUp ??= Date.now();
  else if (hungUp) {
    joined += Date.now() - hungUp;
    hungUp = null;
  }
  $('[data-demo-note]').textContent = notes[method];
  $('[data-demo-word]').textContent = method === 'close' ? 'Call ended after' : 'On the call';
  demo.dataset.method = method;
  count();
}

choices.forEach((button, i) => {
  button.addEventListener('click', () => choose(button));
  button.addEventListener('keydown', (event) => {
    const step = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[event.key];
    if (!step) return;
    event.preventDefault();
    const next = choices[(i + step + choices.length) % choices.length];
    next.focus();
    choose(next);
  });
});

const place = () => slide(chip, $('[aria-checked="true"]', demo));
addEventListener('resize', place);
document.fonts.ready.then(place);
setInterval(count, 1000);
