// How long you've been here, said at the end of the page.
import { $, plural } from './dom.js';

const arrived = Date.now();
const line = $('[data-here]');
setInterval(() => {
  const minutes = Math.floor((Date.now() - arrived) / 60e3);
  line.textContent = minutes < 1 ? 'You’ve been here less than a minute.' : `You’ve been here for ${plural(minutes, 'minute')}.`;
}, 1000);
