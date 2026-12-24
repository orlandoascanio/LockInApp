// Websites: the app's own matching rules.
import { $, $$ } from './dom.js';

const aliases = {
  'gmail.com': ['mail.google.com'],
  'outlook.com': ['outlook.live.com'],
  'hotmail.com': ['outlook.live.com'],
  'youtu.be': ['youtube.com'],
  'fb.com': ['facebook.com'],
  'discord.gg': ['discord.com'],
  'twitter.com': ['x.com'],
  'x.com': ['twitter.com'],
};
const covers = (pattern, host) => host === pattern || host.endsWith(`.${pattern}`);
const splitRule = (rule) => {
  const slash = rule.indexOf('/');
  return slash < 0 ? [rule, ''] : [rule.slice(0, slash), rule.slice(slash)];
};
function matches(rule, url) {
  const [ruleHost, rulePath] = splitRule(rule);
  const host = url.hostname.replace(/^www\./, '');
  if (!rulePath && aliases[ruleHost]?.some((alias) => covers(alias, host))) return true;
  if (!covers(ruleHost, host)) return false;
  if (!rulePath) return true;
  const path = url.pathname.toLowerCase();
  // /r/all covers /r/all/top but not /r/allergies.
  return path === rulePath || path.startsWith(`${rulePath}/`);
}

const address = $('#url');
const page = $('.page');
const rules = $$('[data-rule]');
const tries = $$('.tries button');
function visit() {
  const typed = address.value.trim().toLowerCase();
  tries.forEach((button) => button.setAttribute('aria-pressed', button.textContent.toLowerCase() === typed));
  const note = $('[data-open-note]');
  let url = null;
  try { url = new URL(typed.includes('://') ? typed : `https://${typed}`); } catch {}
  if (!url || !/^[^.]+(\.[^.]+)+$/.test(url.hostname)) {
    page.dataset.guarded = 'false';
    note.textContent = 'Type an address, like youtube.com.';
    return;
  }
  const hit = rules.filter((rule) => matches(rule.dataset.rule, url));
  const guarded = hit.some((rule) => rule.checked);
  page.dataset.guarded = guarded;
  if (guarded) {
    $('[data-host]').textContent = url.hostname.replace(/^www\./, '');
    return;
  }
  const near = rules.find((rule) => {
    const [host, path] = splitRule(rule.dataset.rule);
    return rule.checked && path && covers(host, url.hostname.replace(/^www\./, ''));
  });
  if (hit.length) note.textContent = `Opens as usual. You turned ${hit[0].dataset.rule} off.`;
  else if (near) note.textContent = `Opens as usual. Only ${near.dataset.rule} is guarded.`;
  else note.textContent = 'Opens as usual. It isn’t on your list.';
}
address.addEventListener('input', visit);
address.addEventListener('focus', () => address.select());
$('.address').addEventListener('submit', (event) => { event.preventDefault(); address.blur(); visit(); });
rules.forEach((rule) => rule.addEventListener('change', visit));
tries.forEach((button) => button.addEventListener('click', () => { address.value = button.textContent; visit(); }));
visit();
