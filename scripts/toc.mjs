/**
 * 目次を計画 (`plan.yaml`) と書いた題 (front matter) から組み、README の印
 * (`<!-- toc:start -->` 〜 `<!-- toc:end -->`) の間に書き込む。
 * **印の外は手で書いた前書きなので触らない。**
 *
 *   node scripts/toc.mjs          README を書き換える
 *   node scripts/toc.mjs --check  書き換えが要るなら 1 で終わる (CI)
 *
 * 必須・入門・中級・発展は計画の数で、**入れ子で数える** — 入門は必須を含み、中級は入門を含み、発展は全部。
 * 「済」は書いた題の数。書いた題は link になり、まだの題は字だけ。
 *
 * 英語版 (`en/<冊>/README.md` と `en/README.md`) の目次も同じ並びから書く。題名は英語の題の front matter、
 * まだ書いていない題は計画の `title_en`、冊と章の名前は `books-en.mjs`。
 */

import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { BOOKS, TIERS, TIER_NAMES } from './books.mjs';
import { BOOKS_EN } from './books-en.mjs';
import { ROOT, readEntries } from './collect.mjs';
import { listEnglish } from './en-check.mjs';
import { splitFrontMatter } from './en.mjs';
import { mergePlan, readPlan } from './plan.mjs';

const START = '<!-- toc:start -->';
const END = '<!-- toc:end -->';

const WRITTEN = '済';

/** 題の欄。書いた題はファイルへの link、まだの題は字だけ。 */
const titleCell = (book, entry) =>
  (entry.path === null ? cell(entry.title) : `[${cell(entry.title)}](${entry.path.slice(book.dir.length + 1)})`);

/**
 * 日本語の目次の字。英語は `englishText`。
 * `columns` は front matter の欄 → 表の見出し。`large` は `scale: large` の題 (知識はその段で、回路の規模が上限を超える)。
 */
const JAPANESE = {
  tiers: TIER_NAMES,
  large: '大規模',
  written: WRITTEN,
  columns: { era: '印', board: '基板', device: '機種' },
  overview: ['章', '題名'],
  total: '計',
  entries: ['#', '題', '段'],
  intro: `必須・入門・中級・発展は計画の数で、入れ子で数える (入門は必須を含み、中級は入門を含み、発展は全部)。
${WRITTEN} は書き終えた題の数。書き終えた題は link になっている。`,
  chapterTitle: (_book, chapter) => chapter.title,
  heading: (number, title) => `第 ${number} 章 ${title}`,
  titleCell,
  mark: (_column, value) => cell(value),
};

const ERA_EN = { 古: 'Classic', 今: 'Current' };

/** 英語の題の欄。訳した題は英語へ、書いたがまだ訳していない題は日本語へ link する。 */
const englishTitleCell = (titles) => (book, entry) => {
  if (entry.path === null) return cell(entry.titleEn ?? '(title not translated yet)');
  const title = titles.get(entry.path);
  return title === undefined
    ? `[${entry.id} (in Japanese)](../../${entry.path})`
    : `[${cell(title)}](${entry.path.slice(book.dir.length + 1)})`;
};

/** 英語の目次の字。`titles` は日本語の題のパス → 英語の題名。 */
export const englishText = (titles) => ({
  tiers: { 50: 'Essential', 100: 'Introductory', 200: 'Intermediate', 300: 'Advanced' },
  large: 'large',
  written: 'Written',
  columns: { era: 'Era', board: 'Board', device: 'Device' },
  overview: ['Chapter', 'Title'],
  total: 'Total',
  entries: ['#', 'Exercise', 'Tier'],
  intro: `Essential, Introductory, Intermediate and Advanced are the numbers of planned exercises, counted as nested sets (Introductory
includes Essential, Intermediate includes Introductory, and Advanced is everything). Written is the number of finished exercises.
A finished exercise is a link.`,
  chapterTitle: (book, chapter) => BOOKS_EN[book.dir].chapters[chapter.number],
  heading: (number, title) => `Chapter ${number} ${title}`,
  titleCell: englishTitleCell(titles),
  mark: (column, value) => (column === 'era' ? cell(value).replace(/[古今]/g, (mark) => ERA_EN[mark]) : cell(value)),
});

const tierName = (entry, text) => (entry.scale === 'large' ? `${text.tiers[entry.tier]} (${text.large})` : text.tiers[entry.tier]);

/** 段ごとの数 (入れ子) と書いた数。`[必須, 入門, 中級, 発展, 済]`。 */
function counts(rows) {
  return [
    ...TIERS.map((limit) => rows.filter((row) => row.tier <= limit).length),
    rows.filter((row) => row.path !== null).length,
  ];
}

export const cell = (value) => {
  if (value === null || value === undefined) return '';
  const text = Array.isArray(value) ? value.join(' / ') : String(value);
  return text.replaceAll('|', '\\|');
};

/** 表の 1 行。空の欄は `| |` (空白 1 つ) にする — 2 つだと markdownlint の MD060 に掛かる。 */
export const row = (cells) => `|${cells.map((text) => (text === '' ? ' ' : ` ${text} `)).join('|')}|`;

const byNumber = (a, b) => a.chapter.number - b.chapter.number || a.number - b.number;

const countNames = (text) => [...TIERS.map((tier) => text.tiers[tier]), text.written];

/**
 * 1 冊の目次。章の一覧 (数) と、題のある章ごとの表。
 *
 * @param {object} book `books.mjs` の冊
 * @param {object[]} rows `plan.mjs` の `mergePlan` が返す並び (書いた題は `path` を持つ)
 * @param {object} text 目次の字 (日本語か `englishText`)
 */
export function bookToc(book, rows, text = JAPANESE) {
  const sorted = [...rows].sort(byNumber);

  const overview = [
    row([...text.overview, ...countNames(text)]),
    row(['---', '---', ...countNames(text).map(() => '---')]),
    ...book.chapters.map((chapter) => {
      const inChapter = sorted.filter((entry) => entry.chapter.number === chapter.number);
      return row([String(chapter.number), text.chapterTitle(book, chapter), ...counts(inChapter).map(String)]);
    }),
    row([`**${text.total}**`, '', ...counts(sorted).map((count) => `**${count}**`)]),
  ];

  const header = [...text.entries, ...book.columns.map((column) => text.columns[column])];
  const sections = book.chapters
    .map((chapter) => [chapter, sorted.filter((entry) => entry.chapter.number === chapter.number)])
    .filter(([, inChapter]) => inChapter.length > 0)
    .map(([chapter, inChapter]) => [
      `## ${text.heading(chapter.number, text.chapterTitle(book, chapter))}`,
      '',
      row(header),
      row(header.map(() => '---')),
      ...inChapter.map((entry) => row([
        entry.id,
        text.titleCell(book, entry),
        tierName(entry, text),
        ...book.columns.map((column) => text.mark(column, entry[column])),
      ])),
    ].join('\n'));

  return [
    text.intro,
    '',
    overview.join('\n'),
    ...sections.flatMap((section) => ['', section]),
  ].join('\n');
}

/** 直下の README に載せる冊の一覧。 */
export function rootToc(rowsByBook) {
  return [
    row(['冊', '内容', ...countNames(JAPANESE)]),
    row(['---', '---', ...countNames(JAPANESE).map(() => '---')]),
    ...BOOKS.map((book) => {
      const inBook = counts(rowsByBook.get(book.dir) ?? []);
      return row([`[${book.title}](${book.dir}/README.md)`, book.summary, ...inBook.map(String)]);
    }),
  ].join('\n');
}

/** `en/README.md` に載せる冊の一覧。訳した冊だけ。 */
export function englishRootToc(rowsByBook) {
  const names = countNames(englishText(new Map()));
  return [
    row(['Book', 'Contents', ...names]),
    row(['---', '---', ...names.map(() => '---')]),
    ...Object.entries(BOOKS_EN).map(([dir, { title, summary }]) =>
      row([`[${title}](${dir}/README.md)`, summary, ...counts(rowsByBook.get(dir) ?? []).map(String)])),
  ].join('\n');
}

/** 日本語の題のパス → 英語の題名。 */
function englishTitles(root) {
  return new Map(listEnglish(root).flatMap((path) => {
    const title = splitFrontMatter(readFileSync(join(root, path), 'utf8'))?.data?.title;
    return typeof title === 'string' ? [[path.slice('en/'.length), title]] : [];
  }));
}

/** 印の間を差し替える。印が無ければ投げる (前書きを消さないため、黙って足さない)。 */
export function fillMarkers(text, content) {
  const start = text.indexOf(START);
  const end = text.indexOf(END);
  if (start === -1 || end === -1 || end < start) {
    throw new Error(`${START} と ${END} の印がありません`);
  }
  return `${text.slice(0, start + START.length)}\n\n${content}\n\n${text.slice(end)}`;
}

/**
 * 冊ごとに計画と書いた題を合わせた並び。検査を通らなかった題は数えない。
 * 計画の側の問題 (読めない・計画に無い題・ずれ) は `check.mjs` が言うので、ここでは集めるだけ。
 */
export function mergedRows(root = ROOT) {
  const entries = readEntries(root).filter((read) => read.entry !== null && read.errors.length === 0);
  return new Map(BOOKS.map((book) => {
    const plan = readPlan(root, book);
    const inBook = entries.filter((read) => read.entry.book.dir === book.dir).map((read) => read.entry);
    const merged = mergePlan(plan.items, inBook);
    return [book.dir, { rows: merged.rows, errors: [...plan.errors, ...merged.errors] }];
  }));
}

/** 書き換えるべき README と中身の組。 */
export function plannedReadmes(root = ROOT) {
  const byBook = new Map([...mergedRows(root)].map(([dir, { rows }]) => [dir, rows]));

  const english = englishText(englishTitles(root));
  return [
    { path: 'en/README.md', content: englishRootToc(byBook) },
    ...BOOKS.filter((book) => BOOKS_EN[book.dir] !== undefined)
      .map((book) => ({ path: `en/${book.dir}/README.md`, content: bookToc(book, byBook.get(book.dir), english) })),
    { path: 'README.md', content: rootToc(byBook) },
    ...BOOKS.map((book) => ({ path: `${book.dir}/README.md`, content: bookToc(book, byBook.get(book.dir)) })),
  ].map(({ path, content }) => {
    const current = readFileSync(join(root, path), 'utf8');
    return { path, current, next: fillMarkers(current, content) };
  });
}

function main(args) {
  const checkOnly = args.includes('--check');
  const stale = [];
  for (const { path, current, next } of plannedReadmes()) {
    if (current === next) continue;
    stale.push(path);
    if (!checkOnly) writeFileSync(join(ROOT, path), next);
  }

  if (checkOnly && stale.length > 0) {
    console.error(`目次が古い: ${stale.join(', ')}\nnpm run toc で書き直してコミットする`);
    process.exit(1);
  }
  if (!checkOnly) console.log(stale.length === 0 ? '目次は最新' : `書き直した: ${stale.join(', ')}`);
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) main(process.argv.slice(2));
