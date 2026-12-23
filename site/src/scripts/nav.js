// The home page's tab bar follows what you're reading.
import { $, $$, slide } from './dom.js';

const tabs = $$('.tabs a');
const tabChip = $('.tabs-chip');
const sections = $$('main > section');
const tabFor = { top: '#top', strict: '#strict', rest: '#rest', private: '#rest', questions: '#questions' };
const bar = $('.bar');
const strict = $('#strict');
let here;
function follow() {
  // The bar goes dark while the dark section is behind it.
  const behind = strict.getBoundingClientRect();
  if (behind.top <= 32 && behind.bottom > 32) bar.dataset.theme = 'dark';
  else delete bar.dataset.theme;
  const line = innerHeight * .4;
  const current = sections.findLast((section) => section.getBoundingClientRect().top <= line) ?? sections[0];
  if (current === here) return;
  here = current;
  const tab = tabs.find((link) => link.getAttribute('href') === tabFor[current.id]);
  tabs.forEach((link) => link.toggleAttribute('aria-current', link === tab));
  tab?.setAttribute('aria-current', 'true');
  tabChip.style.opacity = tab ? 1 : 0;
  if (tab) slide(tabChip, tab);
}
addEventListener('scroll', follow, { passive: true });
addEventListener('resize', () => { here = null; follow(); });
document.fonts.ready.then(() => { here = null; follow(); });
follow();
