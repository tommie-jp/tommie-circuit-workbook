/**
 * 1 題のファイル (`<NN-冊>/<NN-章>/<NN-題>.md`) を読み、front matter を検査する。
 *
 * **置き場と front matter と見出しが食い違わないこと**を見る。ファイルを別の章へ
 * 動かしたのに `chapter` を直し忘れる、番号を振り直したのに `id` が古い、
 * といったずれは目次を黙って狂わせるので、ここで止める。
 */

import { parse } from 'yaml';
import { TIERS, findBook, findChapter } from './books.mjs';

/** front matter に書ける鍵。ここに無い鍵は書き間違いとして断る。 */
const KEYS = new Set([
  'book', 'chapter', 'id', 'title', 'tier', 'source', 'board', 'tools', 'device', 'era', 'scale',
  'seen', 'reviewed', 'measured', 'hwtest',
]);

/**
 * 確認の印。`seen` は人が目で確認した日、`reviewed` は Claude (Fable) で確認した日、
 * `measured` は作者が実機で組んで測った日。どれも `YYYY-MM-DD`。
 * 進捗の表 (`progress.mjs`) がこれを読み、確認した後にファイルが変わっていれば △ で言う。
 * 冊の完成 (1.0) の条件 (CONTRIBUTING.md の「完成の基準」) もこの印で数える。
 */
export const REVIEW_MARKS = ['seen', 'reviewed', 'measured'];
/**
 * 日付の印の全部。`hwtest` は自動の実機テスト (`tests/fpga-hw/`) に合格した日。FPGA の中の数と波形だけを見るので
 * `measured` とは分け、進捗の表と 1.0 の条件には入れない。
 */
export const DATE_MARKS = [...REVIEW_MARKS, 'hwtest'];
const DATE = /^(\d{4})-(\d{2})-(\d{2})$/;

/** 板の印。BB = ブレッドボード、PF = perfboard、CB = 銅張り基板、— = 板を使わない。 */
const BOARDS = new Set(['BB', 'PF', 'CB', '—']);
const TOOLS = new Set(['AD', 'VNA']);
const ERAS = new Set(['古', '今', '古/今']);

/**
 * 冊ごとの機種 (`device`)。鍵は冊の slug。NanoVNA は必ず書く。標準は LV64 (LiteVNA64)。
 * H4 / V2 は歴史的で、第 3 冊の書き直しが済むまで残す。
 * NanoVNA の冊の第 11 章 (スペクトラムアナライザ) は `SA` (例の機種は tinySA Ultra)。
 * Analog Discovery は AD3 でしかできない題にだけ書く。回路と電験の冊には無い。
 */
const DEVICES = {
  circuits: { required: false, values: new Set() },
  'analog-discovery': { required: false, values: new Set(['AD2', 'AD3']) },
  nanovna: { required: true, values: new Set(['LV64', 'H4', 'V2', 'SA']) },
  denken: { required: false, values: new Set() },
  etc: { required: false, values: new Set() },
  // FPGA の冊は動かす所。SIM = PC の Verilator だけ / WEB = ブラウザの soft-fpga / PICO = Pico 2 の Soft-FPGA / FPGA = 実物。組まない題には書かない。
  fpga: { required: false, values: new Set(['SIM', 'WEB', 'PICO', 'FPGA']) },
};

const FILE_NAME = /^(\d{2})-[a-z0-9]+(?:-[a-z0-9]+)*\.md$/;
const ID = /^(\d+)-(\d+)$/;
const FRONT_MATTER = /^---\n([\s\S]*?)\n---\n/;

/**
 * @param {{ path: string, text: string }} file `path` はリポジトリ直下からの相対 (区切りは `/`)
 * @returns {{ entry: object | null, errors: string[] }}
 */
export function validateEntry({ path, text }) {
  const place = locate(path);
  if (typeof place === 'string') return { entry: null, errors: [place] };

  const matter = FRONT_MATTER.exec(text);
  if (matter === null) return { entry: null, errors: ['front matter (--- で囲んだ YAML) が先頭にありません'] };

  let data;
  try {
    data = parse(matter[1]);
  } catch (error) {
    return { entry: null, errors: [`front matter の YAML が読めません: ${error.message.split('\n')[0]}`] };
  }
  if (data === null || typeof data !== 'object' || Array.isArray(data)) {
    return { entry: null, errors: ['front matter は「鍵: 値」の並びで書きます'] };
  }

  const errors = [
    ...checkKeys(data),
    ...checkPlace(data, place),
    ...checkValues(data, place.book.slug),
    ...checkHeading(text.slice(matter[0].length), data),
  ];
  const entry = {
    path,
    book: place.book,
    chapter: place.chapter,
    number: place.number,
    id: data.id,
    title: data.title,
    tier: data.tier,
    source: data.source,
    board: data.board ?? null,
    tools: data.tools ?? null,
    device: data.device ?? null,
    era: data.era ?? null,
    scale: data.scale ?? null,
    seen: data.seen ?? null,
    reviewed: data.reviewed ?? null,
    measured: data.measured ?? null,
    hwtest: data.hwtest ?? null,
  };
  return { entry, errors };
}

/**
 * 冊の中で 2 つ以上のファイルが使っている id。1 つのファイルだけを見る
 * `validateEntry` では分からない (`03-led.md` と `03-ohm.md` はどちらも 1-3 として通る)。
 */
export function duplicateIds(entries) {
  const groups = new Map();
  for (const entry of entries) {
    const key = `${entry.book.dir} ${entry.id}`;
    groups.set(key, [...(groups.get(key) ?? []), entry]);
  }
  return [...groups.values()]
    .filter((group) => group.length > 1)
    .map((group) => ({ book: group[0].book.dir, id: group[0].id, paths: group.map((entry) => entry.path).sort() }));
}

/** 置き場から冊・章・番号を読む。読めなければ理由の文字列。 */
function locate(path) {
  const parts = path.split('/');
  if (parts.length !== 3) return `置き場は <NN-冊>/<NN-章>/<NN-題>.md です (${path})`;

  const [bookDir, chapterDir, fileName] = parts;
  const book = findBook(bookDir);
  if (book === null) return `知らない冊です: ${bookDir} (scripts/books.mjs の表を見る)`;
  const chapter = findChapter(book, chapterDir);
  if (chapter === null) return `${book.dir} に無い章です: ${chapterDir} (scripts/books.mjs の表を見る)`;
  const name = FILE_NAME.exec(fileName);
  if (name === null) return `ファイル名は NN-英小文字.md です (${fileName})`;

  return { book, chapter, number: Number(name[1]) };
}

function checkKeys(data) {
  return Object.keys(data).filter((key) => !KEYS.has(key)).map((key) => `知らない鍵です: ${key}`);
}

function checkPlace(data, place) {
  const errors = [];
  if (data.book !== place.book.slug) errors.push(`book は置き場の冊の番号を除いた名前 (${place.book.slug}) にします`);
  if (data.chapter !== place.chapter.number) {
    errors.push(`chapter は置き場の章 (${place.chapter.number}) と同じにします`);
  }

  const expected = `${place.chapter.number}-${place.number}`;
  if (typeof data.id !== 'string' || !ID.test(data.id)) {
    errors.push(`id は「章-番号」で書きます (この置き場なら ${expected})`);
  } else if (data.id !== expected) {
    errors.push(`id は置き場の章とファイル名の番号から ${expected} です (今は ${data.id})`);
  }
  return errors;
}

function checkValues(data, bookSlug) {
  const errors = [];
  if (!isText(data.title)) errors.push('title を書きます');
  if (!TIERS.includes(data.tier)) errors.push(`tier は ${TIERS.join(' / ')} のどれかです`);
  if (!isText(data.source)) errors.push('source (出典。自分で起こしたなら「自作」) を書きます');
  for (const mark of DATE_MARKS) {
    if (data[mark] !== undefined && !isDate(data[mark])) errors.push(`${mark} は確認した日を YYYY-MM-DD で書きます`);
  }
  return [...errors, ...checkMarks(data, bookSlug)];
}

/** `YYYY-MM-DD` で、暦にある日。yaml は日付を字のまま読むので、字として見る。 */
export function isDate(value) {
  const match = typeof value === 'string' ? DATE.exec(value) : null;
  if (match === null) return false;
  const date = new Date(`${value}T00:00:00Z`);
  return !Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === value;
}

/**
 * 印 (board / tools / era / device / scale) の値。計画 (`plan.mjs`) も同じ決まりで見る。
 * `scale: large` は中級・発展の題で、回路の規模が上限を超える物 (目次に「中級 (大規模)」「発展 (大規模)」と出る)。
 */
export function checkMarks(data, bookSlug) {
  const errors = [];
  if (data.board !== undefined && !listOf(data.board).every((board) => BOARDS.has(board))) {
    errors.push(`board は ${[...BOARDS].join(' / ')} (並べるなら [BB, PF]) です`);
  }
  if (data.tools !== undefined && !(Array.isArray(data.tools) && data.tools.every((tool) => TOOLS.has(tool)))) {
    errors.push(`tools は [${[...TOOLS].join(', ')}] から選んだ並びです`);
  }
  if (data.era !== undefined && (bookSlug !== 'circuits' || !ERAS.has(data.era))) {
    errors.push(`era は回路の冊だけに書き、${[...ERAS].join(' / ')} のどれかです`);
  }

  if (data.scale !== undefined && (data.scale !== 'large' || data.tier < 200)) {
    errors.push('scale は中級・発展 (tier: 200 / 300) の題だけに large と書きます');
  }

  const device = DEVICES[bookSlug];
  if (data.device === undefined) {
    if (device.required) errors.push(`device (${[...device.values].join(' / ')}) を書きます`);
  } else if (!device.values.has(data.device)) {
    errors.push(device.values.size === 0
      ? `device はこの冊には書きません`
      : `device は ${[...device.values].join(' / ')} のどれかです`);
  }
  return errors;
}

/** 本文の最初の行が `# <id> <title>`。GitHub で開いたときの題と目次の題を揃える。 */
function checkHeading(body, data) {
  const first = body.split('\n').find((line) => line.trim() !== '');
  const expected = `# ${data.id} ${data.title}`;
  return first === expected ? [] : [`本文の最初の見出しは「${expected}」にします`];
}

export const isText = (value) => typeof value === 'string' && value.trim() !== '';

const listOf = (value) => (Array.isArray(value) ? value : [value]);
