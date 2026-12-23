// Breaks you can do right here.
import { $, $$, plural, ring, slide, steps } from './dom.js';

const guide = $('.guide');
const drawGuide = ring($('.guide .arc'), 160, 152);
const guideCount = $('[data-guide-count]');
const guideGo = $('[data-guide-go]');
const guideDetail = $('[data-guide-detail]');
const guideLive = $('[data-guide-live]');
const segButtons = $$('.seg button');
const segChip = $('.seg-chip');
const kinds = {
  breathe: { title: 'Box breathing', detail: 'In for 4, hold for 4, out for 4, hold for 4. Four rounds.', go: 'Start · 1 min', idle: '4·4·4·4', seconds: 64 },
  eyes: { title: '20-20-20 for your eyes', detail: 'Look at something about 20 feet (6 m) away for 20 seconds, then blink slowly a few times. A soft sound tells you when.', go: 'Start · 20 sec', idle: '20', seconds: 20 },
  water: { title: 'Drink some water', detail: 'Refill your glass before you sit back down.', go: 'Refilled', idle: '' },
};
let kind = 'breathe';
let guideTimer;
let glasses = 0;
let audio;

function chime() {
  if (!audio) return;
  [[523.25, 0], [783.99, .16]].forEach(([frequency, wait]) => {
    const tone = audio.createOscillator();
    const level = audio.createGain();
    const when = audio.currentTime + wait;
    tone.frequency.value = frequency;
    level.gain.setValueAtTime(0, when);
    level.gain.linearRampToValueAtTime(.09, when + .02);
    level.gain.exponentialRampToValueAtTime(.0001, when + 1.6);
    tone.connect(level).connect(audio.destination);
    tone.start(when);
    tone.stop(when + 1.7);
  });
}

function resetGuide() {
  clearInterval(guideTimer);
  guideTimer = null;
  guide.classList.remove('going', 'full');
  delete guide.dataset.lung;
  drawGuide(0, 0);
  guideCount.textContent = kinds[kind].idle;
  guideDetail.textContent = kinds[kind].detail;
  guideGo.textContent = kinds[kind].go;
}

function choose(next) {
  kind = next;
  guide.dataset.guide = next;
  $('[data-guide-title]').textContent = kinds[next].title;
  segButtons.forEach((button) => {
    const on = button.dataset.kind === next;
    button.setAttribute('aria-checked', on);
    button.tabIndex = on ? 0 : -1;
    if (on) slide(segChip, button);
  });
  resetGuide();
}
segButtons.forEach((button, i) => {
  button.addEventListener('click', () => choose(button.dataset.kind));
  button.addEventListener('keydown', (event) => {
    const step = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[event.key];
    if (!step) return;
    event.preventDefault();
    const next = segButtons[(i + step + segButtons.length) % segButtons.length];
    next.focus();
    choose(next.dataset.kind);
  });
});

guideGo.addEventListener('click', () => {
  if (kind === 'water') {
    glasses += 1;
    guide.classList.remove('full');
    void guide.offsetWidth;
    guide.classList.add('full');
    guideDetail.textContent = `${plural(glasses, 'glass', 'glasses')} today.`;
    guideLive.textContent = guideDetail.textContent;
    return;
  }
  if (guideTimer) return resetGuide();

  audio ??= window.AudioContext ? new AudioContext() : null;
  const { seconds } = kinds[kind];
  const began = Date.now();
  let step = -1;
  guide.classList.add('going');
  guideGo.textContent = 'Stop';
  const beat = () => {
    const elapsed = (Date.now() - began) / 1000;
    if (elapsed >= seconds) {
      const wasEyes = kind === 'eyes';
      resetGuide();
      if (wasEyes) chime();
      guideCount.innerHTML = '<small>Nicely done.</small>';
      guideLive.textContent = 'Nicely done.';
      return;
    }
    drawGuide(Math.min(100, (elapsed + .2) / seconds * 100), 200, (k) => k);
    if (kind === 'eyes') {
      guideCount.textContent = Math.ceil(seconds - elapsed);
      return;
    }
    const now = Math.floor(elapsed / 4) % 4;
    if (now !== step) {
      step = now;
      guideLive.textContent = steps[step];
      if (step === 0) guide.dataset.lung = 'in';
      if (step === 2) delete guide.dataset.lung;
    }
    guideCount.innerHTML = `${4 - Math.floor(elapsed % 4)}<small>${steps[step]}</small>`;
  };
  beat();
  guideTimer = setInterval(beat, 200);
});

addEventListener('resize', () => slide(segChip, $('.seg [aria-checked="true"]')));
// Sizes are known once the font is in.
document.fonts.ready.then(() => choose(kind));
