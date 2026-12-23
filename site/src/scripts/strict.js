// Strict: the emergency exit.
import { $, clock } from './dom.js';

const sentence = 'I am ending this focus block early on purpose';
const exit = $('.exit');
const typed = $('#phrase');
const exitNote = $('[data-exit-note]');
const exitCancel = $('[data-exit-cancel]');
const exitLive = $('[data-exit-live]');
const exitHint = exitNote.textContent;
let exitTimer;

const letters = [];
sentence.split(' ').forEach((word, i, words) => {
  const holder = document.createElement('span');
  holder.className = 'word';
  for (const letter of word) {
    const span = document.createElement('span');
    span.textContent = letter;
    holder.append(span);
    letters.push(span);
  }
  $('[data-phrase]').append(holder);
  if (i < words.length - 1) {
    $('[data-phrase]').append(' ');
    letters.push(null); // The space counts, but there's nothing to colour.
  }
});

function spell() {
  const text = typed.value.toLowerCase().replace(/\s+/g, ' ').replace(/^ /, '');
  const target = sentence.toLowerCase();
  letters.forEach((span, i) => {
    if (!span) return;
    const missedSpace = target[i - 1] === ' ' && i <= text.length && text[i - 1] !== ' ';
    span.classList.toggle('ok', i < text.length && text[i] === target[i] && !missedSpace);
    span.classList.toggle('bad', (i < text.length && text[i] !== target[i]) || missedSpace);
    span.classList.toggle('at', i === text.length || (i === text.length + 1 && !letters[text.length]));
  });
  if (text.trim().replace(/\.$/, '') === target) waitItOut();
}

function waitItOut() {
  exit.dataset.exit = 'waiting';
  typed.disabled = true;
  exitCancel.hidden = false;
  exitCancel.textContent = 'Stay in the block';
  exitCancel.focus({ preventScroll: true });
  exitLive.textContent = 'Sentence accepted. Now wait two minutes, or stay in the block.';
  const until = Date.now() + 120e3;
  const count = () => {
    const left = until - Date.now();
    if (left <= 0) {
      clearInterval(exitTimer);
      exitNote.textContent = 'The block has ended. Your history will say cancelled.';
      exitLive.textContent = exitNote.textContent;
      exitCancel.textContent = 'Start over';
      return;
    }
    exitNote.innerHTML = `Now you wait. <b class="num">${clock(left).replace(/^0/, '')}</b> to change your mind.`;
  };
  count();
  exitTimer = setInterval(count, 250);
}

exitCancel.addEventListener('click', () => {
  clearInterval(exitTimer);
  exit.dataset.exit = 'typing';
  typed.disabled = false;
  typed.value = '';
  exitCancel.hidden = true;
  exitNote.textContent = exitHint;
  spell();
});
typed.addEventListener('input', spell);
spell();
