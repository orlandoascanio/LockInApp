// The stage: set a block, reach for an app, take a break.
import { $, $$, at, calm, clock, pick, ring, root, steps } from './dom.js';

setTimeout(() => root.classList.remove('intro'), 2200);

const stage = $('.stage');
const dial = $('.dial');
const knob = $('.knob');
const knobArm = $('.knob-arm');
const ghost = $('.ghost');
const live = $('[data-live]');
const status = $('.status');
const dockButtons = $$('.dock button');
const panels = Object.fromEntries($$('.panel').map((panel) => [panel.dataset.panel, panel]));

const block = {
  phase: 'rest',
  minutes: 25,
  startedAt: 0,
  endsAt: 0,
  done: 0,
  reaches: 0,
  app: 'Discord',
  opener: null,
  allowed: new Map(),
};
const breakMinutes = () => Math.max(3, Math.round(block.minutes / 5));
const running = () => ['focus', 'guard', 'break'].includes(block.phase);

// The knob rides the end of the arc.
const drawArc = ring($('.dial .arc'), 320, 312, (percent) => knobArm.style.setProperty('--turn', `${percent * 3.6}deg`));

function go(phase) {
  // If the control in use is about to disappear, hand focus to what replaces it.
  const leaving = document.activeElement?.closest('.panel, .knob-arm');
  const lost = leaving && !(leaving === knobArm && phase === 'set') && leaving !== panels[phase];
  block.phase = phase;
  stage.dataset.phase = phase;
  for (const [name, panel] of Object.entries(panels)) panel.inert = name !== phase;
  status.hidden = !running();
  status.dataset.phase = phase;
  $('.status-word').textContent = phase === 'break' ? 'Break' : 'Guarding';
  $('[data-call-word]').textContent = phase === 'guard' ? 'Still on the call' : 'On the call';
  if (!running()) document.title = pageTitle;
  if (phase !== 'break') stopBreathing();
  if (lost) $('.btn', panels[phase]).focus({ preventScroll: true });
}
const pageTitle = document.title;

function setMinutes(minutes, ms, shown = minutes) {
  block.minutes = minutes;
  drawArc(shown / 60 * 100, ms);
  knob.setAttribute('aria-valuenow', minutes);
  knob.setAttribute('aria-valuetext', `${minutes} minutes, then a ${breakMinutes()} minute break`);
  for (const el of $$('.pair')) el.textContent = `${minutes} / ${breakMinutes()}`;
  $('[data-set-time]').textContent = clock(minutes * 60e3);
  $('[data-set-note]').textContent = `Break at ${at(Date.now() + minutes * 60e3)}`;
  ticks.forEach((tick, i) => tick.classList.toggle('lit', (i || 12) * 5 <= minutes));
}

// Five-minute marks, there only while you are setting the length.
const ticks = Array.from({ length: 12 }, (_, i) => {
  const line = document.createElementNS('http://www.w3.org/2000/svg', 'line');
  const angle = i * Math.PI / 6;
  for (const [key, value] of Object.entries({
    x1: 320 + Math.cos(angle) * 282, y1: 320 + Math.sin(angle) * 282,
    x2: 320 + Math.cos(angle) * 291, y2: 320 + Math.sin(angle) * 291,
  })) line.setAttribute(key, value);
  $('.ticks').append(line);
  return line;
});

// Keep the ring as thick on a phone as on a desk.
new ResizeObserver(([entry]) => dial.style.setProperty('--px', entry.contentRect.width)).observe(dial);

function grab(event) {
  if (running() || event.button > 0) return;
  event.preventDefault();
  knob.focus({ preventScroll: true });
  stage.classList.add('dragging');
  go('set');
  // The arc stays under the pointer; the time moves in fives and the arc settles on drop.
  let last = event.currentTarget === knob ? block.minutes : null;
  const turn = (e) => {
    const box = dial.getBoundingClientRect();
    const x = e.clientX - box.left - box.width / 2;
    const y = e.clientY - box.top - box.height / 2;
    let minutes = Math.atan2(x, -y) / (Math.PI * 2) * 60;
    if (minutes < 0) minutes += 60;
    // Going past the top stops there instead of jumping round.
    if (last !== null && Math.abs(minutes - last) > 30) minutes = last > 30 ? 60 : 0;
    last = minutes;
    // Under five minutes it gives a little, then holds.
    const shown = minutes < 5 ? 5 - (5 - minutes) * .35 : minutes;
    setMinutes(Math.min(60, Math.max(5, Math.round(minutes / 5) * 5)), 0, shown);
  };
  const drop = () => {
    setMinutes(block.minutes, 320);
    stage.classList.remove('dragging');
    removeEventListener('pointermove', turn);
    removeEventListener('pointerup', drop);
    removeEventListener('pointercancel', drop);
  };
  addEventListener('pointermove', turn);
  addEventListener('pointerup', drop);
  addEventListener('pointercancel', drop);
  if (event.currentTarget !== knob) turn(event);
}
knob.addEventListener('pointerdown', grab);
$('.grab').addEventListener('pointerdown', grab);

knob.addEventListener('keydown', (event) => {
  const step = { ArrowRight: 5, ArrowUp: 5, ArrowLeft: -5, ArrowDown: -5, PageUp: 15, PageDown: -15 }[event.key];
  const jump = { Home: 5, End: 60 }[event.key];
  if (event.metaKey || event.ctrlKey) return;
  if (event.key === 'Enter') return start();
  if (!step && !jump) return;
  event.preventDefault();
  go('set');
  setMinutes(jump ?? Math.min(60, Math.max(5, block.minutes + step)));
});

let linear;
function windBack() {
  // The arc unwinds quickly, then follows the clock.
  stage.classList.remove('running');
  drawArc(0);
  clearTimeout(linear);
  linear = setTimeout(() => stage.classList.add('running'), 950);
}

function start() {
  block.startedAt = Date.now();
  block.endsAt = block.startedAt + block.minutes * 60e3;
  block.reaches = 0;
  block.allowed.clear();
  dockButtons.forEach((button) => button.classList.remove('allowed'));
  $('[data-focus-note]').textContent = 'Now try to open Discord.';
  windBack();
  go('focus');
  tick();
  live.textContent = `Focus started, ${block.minutes} minutes.`;
}

function rest() {
  stage.classList.remove('running');
  clearTimeout(linear);
  block.done = 0;
  go('rest');
  setMinutes(block.minutes);
}

function takeBreak() {
  block.done += 1;
  block.startedAt = Date.now();
  block.endsAt = block.startedAt + breakMinutes() * 60e3;
  $('[data-break-label]').textContent = `Break · block ${block.done} done`;
  $('[data-break-note]').textContent = `Discord and 3 more are yours until ${at(block.endsAt)}.`;
  windBack();
  go('break');
  tick();
  breatheAlong();
  chat('break', 900);
  live.textContent = `Break, ${breakMinutes()} minutes. Breathe in.`;
}

function backToWork() {
  $('[data-focus-note]').textContent = block.reaches === 1
    ? 'You reached for it once. The block kept going.'
    : `You’ve reached ${block.reaches === 2 ? 'twice' : `${block.reaches} times`}. The block kept going.`;
  go('focus');
  block.opener?.focus({ preventScroll: true });
}

function allowFive() {
  const until = Date.now() + 5 * 60e3;
  block.allowed.set(block.app, until);
  dockButtons.find((button) => button.dataset.app === block.app)?.classList.add('allowed');
  go('focus');
  $('[data-focus-note]').textContent = `${block.app} is yours until ${at(until)}. Then it’s guarded again.`;
  fly(block.opener, true);
}

const actions = { start, rest, end: rest, skip: takeBreak, back: backToWork, allow: allowFive };
stage.addEventListener('click', (event) => {
  const act = event.target.closest('[data-act]')?.dataset.act;
  if (act) actions[act]();
});

/* An app opens from the Dock. If it's guarded, it doesn't get far. */
let flight;
function fly(button, stays) {
  if (!button || calm.matches) return;
  flight?.cancel();
  ghost.dataset.app = button.dataset.app;
  const from = button.getBoundingClientRect();
  const box = stage.getBoundingClientRect();
  const centre = $('.centre').getBoundingClientRect();
  const x = from.left + from.width / 2 - (box.left + box.width / 2);
  const y = from.top + from.height / 2 - (centre.top + centre.height / 2);
  const docked = { transform: `translate(${x}px, ${y}px) scale(.08)`, opacity: 0, filter: 'blur(0px)', visibility: 'visible' };
  const open = { transform: 'none', opacity: 1, filter: 'blur(0px)', visibility: 'visible' };
  flight = ghost.animate(stays
    ? [
        { ...docked, easing: 'cubic-bezier(.16, 1, .3, 1)' },
        { ...open, offset: .26 },
        { ...open, offset: .74, easing: 'cubic-bezier(.5, 0, .8, .4)' },
        docked,
      ]
    : [
        { ...docked, easing: 'cubic-bezier(.16, 1, .3, 1)' },
        { ...open, offset: .5, easing: 'ease-in' },
        { transform: 'scale(.94)', opacity: 0, filter: 'blur(18px)', visibility: 'visible' },
      ],
  { duration: stays ? 1900 : 760 });
}

let landing;
function reach(button) {
  const app = button.dataset.app;
  const note = $('[data-focus-note]');
  clearTimeout(landing);

  if (block.phase === 'break') {
    if (app !== 'work') fly(button, true);
    $('[data-break-note]').textContent = app === 'work'
      ? 'It’ll keep. You’re on a break.'
      : `It’s your break. ${app} is all yours until ${at(block.endsAt)}.`;
    return;
  }
  if (app === 'work') {
    if (block.phase === 'guard') return backToWork();
    if (!running()) start();
    note.textContent = 'That one’s open. It’s what you’re here for.';
    return;
  }
  // Nothing is guarded until a block runs, so reaching for an app starts one.
  if (!running()) start();
  if ((block.allowed.get(app) ?? 0) > Date.now()) {
    note.textContent = `${app} is yours until ${at(block.allowed.get(app))}.`;
    return fly(button, true);
  }

  block.app = app;
  block.opener = button;
  block.reaches += 1;
  fly(button, false);
  landing = setTimeout(() => {
    $('[data-guard-note]').textContent = `${app} is guarded until this block ends. It’s still running. Nothing was closed, nothing was lost.`;
    go('guard');
    stage.classList.remove('pulse');
    void stage.offsetWidth;
    stage.classList.add('pulse');
    $('[data-act="back"]').focus({ preventScroll: true });
    live.textContent = `Not now. ${app} is guarded until this block ends. It is still running.`;
    chat('guard', 700);
  }, calm.matches ? 0 : 430);
}
dockButtons.forEach((button) => button.addEventListener('click', () => reach(button)));
stage.addEventListener('animationend', (event) => {
  if (event.animationName === 'pulse' && event.target.matches('.rings i:last-child')) stage.classList.remove('pulse');
});

/* The Dock swells under the pointer, as it does on a Mac. */
const dock = $('.dock');
let centres = [];
dock.addEventListener('pointerenter', (event) => {
  if (event.pointerType !== 'mouse' || calm.matches) return;
  centres = dockButtons.map((button) => {
    const box = button.getBoundingClientRect();
    return box.left + box.width / 2;
  });
});
dock.addEventListener('pointermove', (event) => {
  if (event.pointerType !== 'mouse' || calm.matches || !centres.length) return;
  dockButtons.forEach((button, i) => {
    const near = Math.max(0, 1 - Math.abs(event.clientX - centres[i]) / 120);
    button.style.setProperty('--s', (1 + .3 * near * near * (3 - 2 * near)).toFixed(3));
  });
});
dock.addEventListener('pointerleave', () => dockButtons.forEach((button) => button.style.removeProperty('--s')));

/* Box breathing: the whole call breathes with you, four rounds. */
let breathing;
function breatheAlong() {
  let step = 0;
  const word = $('[data-breathe]');
  const next = () => {
    if (step === 16) {
      word.textContent = 'Nicely done.';
      delete stage.dataset.lung;
      return;
    }
    word.textContent = steps[step % 4];
    if (step % 4 === 0) stage.dataset.lung = 'in';
    if (step % 4 === 2) delete stage.dataset.lung;
    step += 1;
    breathing = setTimeout(next, 4000);
  };
  clearTimeout(breathing);
  next();
}
function stopBreathing() {
  clearTimeout(breathing);
  delete stage.dataset.lung;
}

/* The call. It has been going for a while, and it doesn't stop. */
const callBegan = Date.now() - (1 * 3600 + 42 * 60 + 7) * 1000;
const lines = {
  Mara: ['anyone else still on chapter 5?', 'ok, ten more pages', 'my cat says hi'],
  Theo: ['putting the kettle on', 'who’s humming?', 'back'],
  'Inés': ['same time tomorrow?', 'almost done here', 'it’s raining so hard'],
  Kai: ['this essay is fighting back', 'one more problem set', 'brb, dinner'],
  Jun: ['good morning from here', 'found my charger', 'still here'],
  guard: ['take your time', 'we’ll be here', 'no rush', 'finish your thing', 'go on, you’ve got this'],
  break: ['hey, you’re back', 'how did it go?', 'tell us everything', 'finally'],
};
const friends = $$('.friend');
const caption = $('.caption');
let speaker;
let chatter;
function chat(mood, delay) {
  clearTimeout(chatter);
  chatter = setTimeout(() => {
    speaker?.classList.remove('speaking');
    caption.classList.remove('on');
    if (!document.hidden && stageInView) {
      const here = friends.filter((friend) => friend !== speaker && friend.offsetParent !== null);
      speaker = pick(here);
      $('p span', speaker).textContent = pick(lines[mood] ?? lines[speaker.dataset.name]);
      speaker.classList.add('speaking');
      $('b', caption).textContent = speaker.dataset.name;
      $('span', caption).textContent = $('p span', speaker).textContent;
      caption.classList.add('on');
    }
    chatter = setTimeout(() => {
      speaker?.classList.remove('speaking');
      caption.classList.remove('on');
      chat(null, 1400 + Math.random() * 1800);
    }, 2600 + Math.random() * 900);
  }, delay);
}

let stageInView = true;
new IntersectionObserver(([entry]) => { stageInView = entry.isIntersecting; }).observe(stage);

let shown = '';
function tick() {
  const now = Date.now();
  const call = Math.floor((now - callBegan) / 1000);
  $('[data-call]').textContent = `${Math.floor(call / 3600)}:${String(Math.floor(call / 60) % 60).padStart(2, '0')}:${String(call % 60).padStart(2, '0')}`;

  for (const [app, until] of block.allowed) {
    if (until > now) continue;
    block.allowed.delete(app);
    dockButtons.find((button) => button.dataset.app === app)?.classList.remove('allowed');
  }

  if (!running()) return;
  const left = block.endsAt - now;
  if (left <= 0) {
    if (block.phase === 'break') { rest(); go('set'); return; }
    takeBreak();
    openNotch();
    return;
  }
  const text = clock(left);
  if (text === shown) return;
  shown = text;
  for (const el of $$('[data-clock]')) el.textContent = text;
  $('.status b').textContent = text;
  document.title = `${text} · Quietwhile`;
  if (stage.classList.contains('running')) drawArc((now - block.startedAt) / (block.endsAt - block.startedAt) * 100, 0);
}

setMinutes(25, 1500);
tick();
setInterval(tick, 250);
chat(null, 2400);

/* ---------- Shortcuts: the same ones the app uses ---------- */

const keycaps = $$('kbd');
const press = (key, down) => keycaps.forEach((cap) => cap.dataset.key === key && cap.classList.toggle('down', down));

addEventListener('keydown', (event) => {
  if (event.key === 'Escape') {
    if (notch.dataset.open === 'true') return closeNotch();
    if (block.phase === 'guard') return backToWork();
  }
  for (const key of ['Control', 'Alt', 'Meta']) press(key, event.getModifierState(key));
  if (!(event.ctrlKey && event.altKey && event.metaKey) || event.repeat) return;
  // While ⌘ is held, macOS never reports the letter coming back up.
  press(event.code, true);
  setTimeout(() => press(event.code, false), 240);
  const shortcut = {
    KeyS: () => { if (!running() || block.phase === 'break') start(); },
    KeyE: () => { if (running()) rest(); },
    KeyN: () => { if (block.phase === 'break') start(); else if (running()) takeBreak(); },
    Equal: () => { if (running()) { block.endsAt += 5 * 60e3; tick(); } },
  }[event.code];
  if (shortcut) { event.preventDefault(); shortcut(); }
});
addEventListener('keyup', (event) => {
  for (const key of ['Control', 'Alt', 'Meta']) press(key, event.getModifierState(key));
});
addEventListener('blur', () => keycaps.forEach((cap) => cap.classList.remove('down')));

/* ---------- The notch ---------- */

const notch = $('.notch');
let folding;
function openNotch() {
  $('.notch-eyebrow span').textContent = `Block ${Math.max(1, block.done)} done · ${block.minutes} min`;
  $('.notch-title').textContent = `Break · ${breakMinutes()} min`;
  notch.inert = false;
  notch.dataset.open = 'true';
  clearTimeout(folding);
  folding = setTimeout(closeNotch, 9000);
}
function closeNotch() {
  clearTimeout(folding);
  notch.dataset.open = 'false';
  notch.inert = true;
}
$('[data-notch-show]').addEventListener('click', openNotch);
$('[data-notch-close]').addEventListener('click', () => {
  closeNotch();
  if (block.phase === 'break') start();
});
notch.addEventListener('pointerenter', () => clearTimeout(folding));
notch.addEventListener('pointerleave', () => { folding = setTimeout(closeNotch, 3000); });
