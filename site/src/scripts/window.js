// The window: point at a part of it.
import { $, $$ } from './dom.js';

const spot = $('.spot');
const spots = $('.spots');
const spotButtons = $$('button', spots);
let pinned = null;
function light(button) {
  spots.classList.toggle('on', Boolean(button));
  spot.classList.toggle('on', Boolean(button));
  spotButtons.forEach((other) => other.setAttribute('aria-pressed', other === button));
  if (!button) return;
  const [left, top, width, height] = button.dataset.spot.split(',');
  Object.entries({ '--l': left, '--tp': top, '--wd': width, '--h': height }).forEach(([name, value]) => spot.style.setProperty(name, `${value}%`));
}
spotButtons.forEach((button) => {
  button.setAttribute('aria-pressed', 'false');
  button.addEventListener('pointerenter', (event) => { if (event.pointerType === 'mouse') light(button); });
  button.addEventListener('click', () => { pinned = pinned === button ? null : button; light(pinned); });
});
spots.addEventListener('pointerleave', (event) => { if (event.pointerType === 'mouse') light(pinned); });
