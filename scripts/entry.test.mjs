import { test } from 'node:test';
import assert from 'node:assert/strict';
import { duplicateIds, validateEntry } from './entry.mjs';

const LED = `---
book: circuits
chapter: 1
id: 1-1
title: LED を点ける — 抵抗で電流を決める
tier: 50
source: 自作
board: BB
---

# 1-1 LED を点ける — 抵抗で電流を決める

本文。
`;

const check = (path, text) => validateEntry({ path, text });

test('accepts a well-formed entry and returns its fields', () => {
  const { entry, errors } = check('01-circuits/01-basics/01-led.md', LED);

  assert.deepEqual(errors, []);
  assert.equal(entry.id, '1-1');
  assert.equal(entry.tier, 50);
  assert.equal(entry.chapter.title, '基本 — 直流と受動部品');
});

test('rejects a file outside the book and chapter layout', () => {
  assert.match(check('01-circuits/01-led.md', LED).errors[0], /置き場/);
  assert.match(check('novels/01-basics/01-led.md', LED).errors[0], /冊/);
  assert.match(check('01-circuits/99-nowhere/01-led.md', LED).errors[0], /章/);
  assert.match(check('01-circuits/01-basics/1-led.md', LED).errors[0], /ファイル名/);
});

test('numbers the book directories but keeps the bare name in the front matter', () => {
  // 冊のディレクトリは番号つき。番号の無い古い置き場は知らない冊として断る。
  assert.match(check('circuits/01-basics/01-led.md', LED).errors[0], /冊/);
  // front matter の book は番号を除いた名前 (chapter が番号だけなのと同じく、置き場の飾りを持ち込まない)。
  assert.ok(check('01-circuits/01-basics/01-led.md', LED.replace('book: circuits', 'book: 01-circuits')).errors
    .some((error) => /book/.test(error)));
});

test('rejects a missing or broken front matter', () => {
  assert.match(check('01-circuits/01-basics/01-led.md', '# 1-1 LED\n').errors[0], /front matter/);
  assert.match(check('01-circuits/01-basics/01-led.md', '---\n: [\n---\n# x\n').errors[0], /YAML/);
});

test('requires the book, chapter and id to agree with the path', () => {
  const moved = check('01-circuits/02-transistors/01-led.md', LED).errors;
  assert.ok(moved.some((error) => /chapter/.test(error)));
  assert.ok(moved.some((error) => /id/.test(error)));

  const renumbered = check('01-circuits/01-basics/02-led.md', LED).errors;
  assert.ok(renumbered.some((error) => /id/.test(error)));

  const wrongBook = check('03-nanovna/01-calibration/01-led.md', LED.replace('chapter: 1', 'chapter: 1\ndevice: H4')).errors;
  assert.ok(wrongBook.some((error) => /book/.test(error)));
});

test('rejects unknown keys and values outside the tables', () => {
  const errors = check('01-circuits/01-basics/01-led.md', LED
    .replace('tier: 50', 'tier: 75')
    .replace('board: BB', 'board: XX\ncolour: red')).errors;

  assert.ok(errors.some((error) => /tier/.test(error)));
  assert.ok(errors.some((error) => /board/.test(error)));
  assert.ok(errors.some((error) => /colour/.test(error)));
});

test('asks each book for the device it needs', () => {
  const vna = (extra) => check('03-nanovna/03-fixtures/01-series.md', `---
book: nanovna
chapter: 3
id: 3-1
title: 直列治具
tier: 50
source: 自作
${extra}---

# 3-1 直列治具
`).errors;

  assert.ok(vna('').some((error) => /device/.test(error)));
  assert.deepEqual(vna('device: V2\n'), []);
  assert.deepEqual(vna('device: LV64\n'), []); // LiteVNA64 (標準)
  assert.deepEqual(vna('device: SA\n'), []); // スペクトラムアナライザ (第 11 章。例は tinySA Ultra)
  assert.ok(vna('device: AD3\n').some((error) => /device/.test(error)));
  assert.ok(check('01-circuits/01-basics/01-led.md', LED.replace('board: BB', 'device: H4')).errors
    .some((error) => /device/.test(error)));
});

test('accepts an entry in the fourth book, which takes no device', () => {
  const power = (extra) => check('04-denken/03-ac-circuits/07-power-factor.md', `---
book: denken
chapter: 3
id: 3-7
title: 力率改善
tier: 50
source: 自作
board: BB
${extra}---

# 3-7 力率改善
`).errors;

  assert.deepEqual(power(''), []);
  assert.ok(power('device: AD3\n').some((error) => /device/.test(error)));
  assert.ok(power('era: 今\n').some((error) => /era/.test(error)));
});

test('requires the first heading to be the id and the title', () => {
  const errors = check('01-circuits/01-basics/01-led.md', LED.replace('# 1-1 LED を点ける', '# LED を点ける')).errors;

  assert.ok(errors.some((error) => /見出し/.test(error)));
});

test('finds ids used by more than one file in the same book', () => {
  const entries = [
    { path: '01-circuits/01-basics/03-led.md', book: { dir: '01-circuits' }, id: '1-3' },
    { path: '01-circuits/01-basics/03-ohm.md', book: { dir: '01-circuits' }, id: '1-3' },
    { path: '03-nanovna/01-calibration/03-solt.md', book: { dir: '03-nanovna' }, id: '1-3' },
  ];

  assert.deepEqual(duplicateIds(entries), [
    { book: '01-circuits', id: '1-3', paths: ['01-circuits/01-basics/03-led.md', '01-circuits/01-basics/03-ohm.md'] },
  ]);
});

test('accepts scale: large only on an intermediate or advanced entry', () => {
  const big = (tier, extra) => check('01-circuits/01-basics/01-led.md', LED.replace('tier: 50', `tier: ${tier}`).replace('board: BB', `board: BB\n${extra}`));

  assert.deepEqual(big(200, 'scale: large').errors, []);
  assert.equal(big(200, 'scale: large').entry.scale, 'large');
  assert.equal(check('01-circuits/01-basics/01-led.md', LED).entry.scale, null);
  assert.deepEqual(big(300, 'scale: large').errors, []);
  assert.ok(big(100, 'scale: large').errors.some((error) => /scale/.test(error)));
  assert.ok(big(200, 'scale: huge').errors.some((error) => /scale/.test(error)));
});

test('accepts the review marks (seen / reviewed / measured) as dates and returns them', () => {
  const marked = check('01-circuits/01-basics/01-led.md', LED.replace('board: BB', 'board: BB\nseen: 2026-11-01\nreviewed: 2026-10-30\nmeasured: 2026-11-02'));

  assert.deepEqual(marked.errors, []);
  assert.equal(marked.entry.seen, '2026-11-01');
  assert.equal(marked.entry.reviewed, '2026-10-30');
  assert.equal(marked.entry.measured, '2026-11-02');
  // 書かなければ null (まだ確認していない)。
  const plain = check('01-circuits/01-basics/01-led.md', LED).entry;
  assert.equal(plain.seen, null);
  assert.equal(plain.reviewed, null);
  assert.equal(plain.measured, null);
});

test('accepts hwtest (the day the automatic hardware test passed) as a date, apart from measured', () => {
  const marked = check('01-circuits/01-basics/01-led.md', LED.replace('board: BB', 'board: BB\nhwtest: 2026-12-16'));
  assert.deepEqual(marked.errors, []);
  assert.equal(marked.entry.hwtest, '2026-12-16');
  assert.equal(marked.entry.measured, null);
  const wrong = check('01-circuits/01-basics/01-led.md', LED.replace('board: BB', 'board: BB\nhwtest: ok'));
  assert.ok(wrong.errors.some((error) => /hwtest/.test(error)));
});

test('rejects a review mark that is not a real YYYY-MM-DD date', () => {
  const errorsOf = (line) => check('01-circuits/01-basics/01-led.md', LED.replace('board: BB', `board: BB\n${line}`)).errors;

  assert.ok(errorsOf('seen: ✓').some((error) => /seen/.test(error)));
  assert.ok(errorsOf('seen: 2026-13-01').some((error) => /seen/.test(error)));
  assert.ok(errorsOf('seen: 2026-11-31').some((error) => /seen/.test(error)));
  assert.ok(errorsOf('reviewed: 11/01').some((error) => /reviewed/.test(error)));
  assert.ok(errorsOf('reviewed: true').some((error) => /reviewed/.test(error)));
  assert.ok(errorsOf('measured: 2026-02-30').some((error) => /measured/.test(error)));
});
