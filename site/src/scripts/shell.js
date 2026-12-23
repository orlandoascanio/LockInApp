// On every page: light and dark, the bar's backdrop, and phones. Nothing is sent
// anywhere; the only thing kept is the light or dark choice, in this browser.
import { $, $$, calm, root } from './dom.js';

const themeButton = $('#theme');

function paintTheme(theme) {
  root.dataset.theme = theme;
  $('meta[name="theme-color"]').content = theme === 'dark' ? '#16121F' : '#F8F4FF';
  themeButton.setAttribute('aria-label', theme === 'dark' ? 'Switch to light' : 'Switch to dark');
}
paintTheme(root.dataset.theme);

themeButton.addEventListener('click', () => {
  const next = root.dataset.theme === 'dark' ? 'light' : 'dark';
  try { localStorage.setItem('theme', next); } catch {}
  if (document.startViewTransition && !calm.matches) document.startViewTransition(() => paintTheme(next));
  else paintTheme(next);
});

matchMedia('(prefers-color-scheme: dark)').addEventListener('change', (event) => {
  let chosen = null;
  try { chosen = localStorage.getItem('theme'); } catch {}
  if (!chosen) paintTheme(event.matches ? 'dark' : 'light');
});

const settle = () => root.classList.toggle('scrolled', scrollY > 24);
addEventListener('scroll', settle, { passive: true });
settle();

// On a phone, the useful thing is getting the link to a Mac.
const agent = navigator.userAgent;
const handheld = /iPhone|iPod|Android/.test(agent) || (/Macintosh|iPad/.test(agent) && navigator.maxTouchPoints > 1);
if (handheld) {
  $$('.get').forEach((link) => {
    link.textContent = link.closest('.bar') ? 'Get it' : 'Send to my Mac';
    link.addEventListener('click', async (event) => {
      event.preventDefault();
      const url = `${location.origin}/`;
      try {
        if (navigator.share) await navigator.share({ title: 'Quietwhile', url });
        else {
          await navigator.clipboard.writeText(url);
          link.textContent = 'Link copied';
        }
      } catch {}
    });
  });
}
