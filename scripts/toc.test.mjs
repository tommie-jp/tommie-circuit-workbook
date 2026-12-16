import { test } from 'node:test';
import assert from 'node:assert/strict';
import { BOOKS } from './books.mjs';
import { BOOKS_EN } from './books-en.mjs';
import { CJK } from './en.mjs';
import { bookToc, englishRootToc, englishText, fillMarkers, rootToc } from './toc.mjs';

const circuits = BOOKS.find((book) => book.slug === 'circuits');
const nanovna = BOOKS.find((book) => book.slug === 'nanovna');

/** 目次の 1 行 (計画と題のファイルを合わせたもの)。`path` があれば書いた題。 */
const row = (book, chapterNumber, number, extra = {}) => {
  const chapter = book.chapters.find((candidate) => candidate.number === chapterNumber);
  return {
    book,
    chapter,
    number,
    id: `${chapterNumber}-${number}`,
    title: `題 ${chapterNumber}-${number}`,
    tier: 50,
    board: null,
    device: null,
    era: null,
    path: null,
    ...extra,
  };
};

const written = (book, chapterNumber, number, extra = {}) => {
  const chapter = book.chapters.find((candidate) => candidate.number === chapterNumber);
  const path = `${book.dir}/${chapter.dir}/${String(number).padStart(2, '0')}-x.md`;
  return row(book, chapterNumber, number, { path, ...extra });
};

test('counts the plan cumulatively, counts the written ones, and lists only chapters that have rows', () => {
  const toc = bookToc(circuits, [
    row(circuits, 1, 2, { tier: 200 }),
    written(circuits, 1, 1, { tier: 50, era: '古', board: ['BB', 'PF'] }),
    row(circuits, 3, 1, { tier: 100 }),
  ]);

  // 必須・入門・中級・発展は計画の数 (入れ子)。済 は書いた題の数。
  assert.match(toc, /\| 章 \| 題名 \| 必須 \| 入門 \| 中級 \| 発展 \| 済 \|/);
  assert.match(toc, /\| 1 \| 基本 — 直流と受動部品 \| 1 \| 1 \| 2 \| 2 \| 1 \|/);
  assert.match(toc, /\| 3 \| 発振とタイマー \| 0 \| 1 \| 1 \| 1 \| 0 \|/);
  assert.match(toc, /\| 0 \| 測定と道具 \| 0 \| 0 \| 0 \| 0 \| 0 \|/);
  assert.match(toc, /\| \*\*計\*\* \| \| \*\*1\*\* \| \*\*2\*\* \| \*\*3\*\* \| \*\*3\*\* \| \*\*1\*\* \|/);

  assert.ok(toc.includes('## 第 1 章 基本 — 直流と受動部品'));
  assert.ok(!toc.includes('## 第 0 章'));
  // 章の中は番号の順。渡した順ではない。
  assert.ok(toc.indexOf('題 1-1') < toc.indexOf('題 1-2'));
  // 書いた題は link、まだの題は字だけ。
  assert.match(toc, /\| 1-1 \| \[題 1-1\]\(01-basics\/01-x\.md\) \| 必須 \| 古 \| BB \/ PF \|/);
  assert.match(toc, /\| 1-2 \| 題 1-2 \| 中級 \| \| \|/);
});

test('shows the columns each book asks for', () => {
  const toc = bookToc(nanovna, [written(nanovna, 3, 1, { device: 'V2', board: 'PF' })]);

  assert.match(toc, /\| # \| 題 \| 段 \| 機種 \| 基板 \|/);
  assert.match(toc, /\| 3-1 \| .* \| 必須 \| V2 \| PF \|/);
});

test('writes an empty cell with a single space, as markdownlint expects', () => {
  const toc = bookToc(circuits, [written(circuits, 1, 1, { era: null, board: 'BB' })]);

  assert.match(toc, /\| 必須 \| \| BB \|/);
  assert.ok(!toc.includes('|  |'));
});

test('escapes a pipe in a title', () => {
  const toc = bookToc(circuits, [row(circuits, 1, 1, { title: '抵抗の |Z|' })]);

  assert.ok(toc.includes('抵抗の \\|Z\\|'));
});

test('summarises every book at the root', () => {
  const toc = rootToc(new Map([[circuits.dir, [written(circuits, 1, 1), row(circuits, 1, 2, { tier: 200 })]]]));

  assert.match(toc, /\| 冊 \| 内容 \| 必須 \| 入門 \| 中級 \| 発展 \| 済 \|/);
  assert.match(toc, /\| \[回路の教科書\]\(01-circuits\/README\.md\) \| .* \| 1 \| 1 \| 2 \| 2 \| 1 \|/);
  assert.match(toc, /\| \[NanoVNA と tinySA の教科書\]\(03-nanovna\/README\.md\) \| .* \| 0 \| 0 \| 0 \| 0 \| 0 \|/);
  assert.match(toc, /\| \[電験三種の教科書\]\(04-denken\/README\.md\) \| .* \| 0 \| 0 \| 0 \| 0 \| 0 \|/);
});

test('names each chapter of the fourth book after its exam subject', () => {
  const denken = BOOKS.find((book) => book.slug === 'denken');
  const toc = bookToc(denken, [written(denken, 3, 7, { board: 'BB' })]);

  assert.equal(denken.dir, '04-denken');
  assert.equal(denken.chapters.length, 14);
  assert.ok(denken.chapters.slice(1, 8).every((chapter) => chapter.title.startsWith('理論 — ')));
  assert.equal(denken.chapters.at(-1).title.split(' — ')[0], '法規');
  // 目次の欄は基板だけ (科目は章の名前で分かる)。
  assert.match(toc, /\| # \| 題 \| 段 \| 基板 \|/);
  assert.ok(toc.includes('## 第 3 章 理論 — 交流回路'));
});

test('replaces only the text between the markers', () => {
  const text = 'head\n<!-- toc:start -->\nold\n<!-- toc:end -->\ntail\n';

  assert.equal(fillMarkers(text, 'new'), 'head\n<!-- toc:start -->\n\nnew\n\n<!-- toc:end -->\ntail\n');
  assert.throws(() => fillMarkers('no markers', 'new'), /toc:start/);
});

test('marks a large intermediate entry next to its tier', () => {
  const toc = bookToc(circuits, [row(circuits, 1, 1, { tier: 200, scale: 'large' }), row(circuits, 1, 2, { tier: 200 })]);

  assert.match(toc, /\| 1-1 \| 題 1-1 \| 中級 \(大規模\) \|/);
  assert.match(toc, /\| 1-2 \| 題 1-2 \| 中級 \|/);
});

test('names the advanced tier and marks a large advanced entry', () => {
  const toc = bookToc(circuits, [row(circuits, 1, 1, { tier: 300, scale: 'large' }), row(circuits, 1, 2, { tier: 300 })]);

  assert.match(toc, /\| 1-1 \| 題 1-1 \| 発展 \(大規模\) \|/);
  assert.match(toc, /\| 1-2 \| 題 1-2 \| 発展 \|/);
  assert.match(toc, /\| 1 \| 基本 — 直流と受動部品 \| 0 \| 0 \| 0 \| 2 \| 0 \|/);
});

test('every chapter of a translated book has an English name', () => {
  for (const [dir, names] of Object.entries(BOOKS_EN)) {
    const book = BOOKS.find((candidate) => candidate.dir === dir);
    assert.deepEqual(Object.keys(names.chapters).map(Number), book.chapters.map((chapter) => chapter.number), dir);
  }
});

test('writes the English contents with English titles, marks and plan titles', () => {
  const first = written(circuits, 1, 1, { era: '古/今', board: 'BB' });
  const untranslated = written(circuits, 1, 2, { tier: 200, scale: 'large' });
  const planned = row(circuits, 1, 3, { tier: 300, titleEn: 'A planned one' });
  const toc = bookToc(circuits, [first, untranslated, planned], englishText(new Map([[first.path, 'An LED | lit']])));

  assert.ok(toc.includes('## Chapter 1 Basics — DC and passive parts'));
  assert.match(toc, /\| 1-1 \| \[An LED \\\| lit\]\(01-basics\/01-x\.md\) \| Essential \| Classic\/Current \| BB \|/);
  assert.match(toc, /\| 1-2 \| \[1-2 \(in Japanese\)\]\(\.\.\/\.\.\/01-circuits\/01-basics\/02-x\.md\) \| Intermediate \(large\) \|/);
  assert.match(toc, /\| 1-3 \| A planned one \| Advanced \|/);
  assert.ok(!CJK.test(toc));
});

test('summarises the translated books for the English front page', () => {
  const toc = englishRootToc(new Map([[circuits.dir, [written(circuits, 1, 1)]]]));

  assert.match(toc, /\| \[The circuits book\]\(01-circuits\/README\.md\) \| .* \| 1 \| 1 \| 1 \| 1 \| 1 \|/);
  assert.ok(!toc.includes('04-denken'));
  assert.ok(!CJK.test(toc));
});
