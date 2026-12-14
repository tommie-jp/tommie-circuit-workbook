/**
 * 題のファイルが使うフェンスと、それを描く道具の所在。
 *
 * **フェンス名の書き間違いはここで拾う。** `bread` や `perf` と書くと、
 * 道具はどれも黙って素通りし、検査が「通った」ことになるため。
 */

import { existsSync } from 'node:fs';
import { join } from 'node:path';

export const FENCES = ['circuit', 'breadboard', 'perfboard', 'copper', 'vna', 'scope', 'spectrum', 'graph', 'logic', 'plantuml'];

/**
 * 短い綴り。breadboard-fence 0.13.0・perfboard-fence 0.11.0 からこちらが正で、長い綴りは
 * 別名として動き続ける。検査では道具の名前 (長い綴り) に寄せて数える。
 */
const ALIASES = { bread: 'breadboard', perf: 'perfboard' };

/** フェンスの道具 (`dist/cli.cjs`)。依存に入れた tgz の中にある。 */
export function cliPath(root, fence) {
  const path = join(root, 'node_modules', `${fence}-fence`, 'dist', 'cli.cjs');
  if (!existsSync(path)) throw new Error(`${fence}-fence が入っていません (npm ci を回す)`);
  return path;
}

/** 2 つの綴りの編集距離 (1 文字の足し・消し・置き換えを 1 と数える)。 */
function distance(a, b) {
  let previous = Array.from({ length: b.length + 1 }, (_, index) => index);
  for (let i = 1; i <= a.length; i += 1) {
    const current = [i];
    for (let j = 1; j <= b.length; j += 1) {
      current[j] = Math.min(previous[j] + 1, current[j - 1] + 1, previous[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
    }
    previous = current;
  }
  return previous[b.length];
}

/**
 * どれかを書こうとした名前。**頭の 4 文字以上が合う** (`bread` `perf`) か、
 * **2 文字以内の違い** (`breadbord` `Circuit`)。`circuitikz` のような別の言語は外れる。
 *
 * **短いフェンス名では違いの許しを縮める** (名前の長さ − 2 まで)。3 字の `vna` に
 * 2 字違いを許すと、`ini` や `png` まで書き間違いに見える。
 */
const MIN_PREFIX = 4;
const MAX_DISTANCE = 2;
const allowedDistance = (fence) => Math.min(MAX_DISTANCE, fence.length - 2);
const looksLikeFence = (name) => {
  const lower = name.toLowerCase();
  return FENCES.some((fence) =>
    (lower.length >= MIN_PREFIX && fence.startsWith(lower)) || distance(lower, fence) <= allowedDistance(fence));
};

/**
 * フェンスの開き・閉じ。**道具と同じく CommonMark の規則で数える** — 行頭 3 字までの
 * 字下げ、3 本以上のバッククォートかチルダ、言語名の後ろの語。これより狭く拾うと、
 * 道具が図にするフェンスを検査に回し損ね、壊れた図が CI を通る。
 */
const FENCE_LINE = /^ {0,3}(`{3,}|~{3,})(.*)$/;

/**
 * `blocks` は図になるフェンスを出てくる順に並べたもの。`open` と `close` は 0 始まりの行番号
 * (閉じていないフェンスは `close` が null — CommonMark では文書の終わりまでがフェンス)。
 *
 * @returns {{
 *   found: Set<string>,
 *   misspelled: { name: string, line: number }[],
 *   blocks: { fence: string, open: number, close: number | null }[],
 * }}
 */
export function fencesIn(text) {
  const found = new Set();
  const misspelled = [];
  const blocks = [];
  /** 開いているフェンスの字と本数。閉じるのは同じ字で同じ本数以上、後ろに何も無い行。 */
  let open = null;

  text.split('\n').forEach((line, index) => {
    const match = FENCE_LINE.exec(line);
    if (open !== null) {
      if (match !== null && match[1][0] === open.char && match[1].length >= open.length && match[2].trim() === '') {
        if (open.block !== null) open.block.close = index;
        open = null;
      }
      return;
    }
    if (match === null) return;

    const info = match[2].trim();
    // バッククォートのフェンスは、言語名の欄にバッククォートを含めない (CommonMark)。
    if (match[1][0] === '`' && info.includes('`')) return;

    const name = info.split(/\s+/)[0];
    const fence = Object.hasOwn(ALIASES, name) ? ALIASES[name] : name;
    let block = null;
    if (FENCES.includes(fence)) {
      found.add(fence);
      block = { fence, open: index, close: null };
      blocks.push(block);
    } else if (name !== '' && looksLikeFence(name)) {
      misspelled.push({ name, line: index + 1 });
    }
    open = { char: match[1][0], length: match[1].length, block };
  });

  return { found, misspelled, blocks };
}

/**
 * フェンスの言うことを段ごとに数える。数えるのは `perf: 21 行目: …` のような頭の行だけで、
 * その下に字下げで添える行の中身は数えない。`[想定どおり: 理由]` は図の `expect:` で書き手が
 * 承知したもの、`[情報]` は計算した値の知らせ (トロイダルの L の目安など)。
 */
export function tallySaid(stderr, said) {
  for (const line of stderr.split('\n')) {
    const head = /^[a-z]+: (?:\d+ 行目: )?(.*)$/.exec(line);
    if (head === null) continue;
    if (head[1].startsWith('[想定どおり: ')) said.expected += 1;
    else if (head[1].startsWith('[情報] ')) said.info += 1;
    else said.notices += 1;
  }
  return said;
}

/**
 * フェンスの CLI の言うことから、想定どおりの塊 (頭の行と、その下の字下げの行) を抜く。
 * **書き手が `expect:` で承知したものは毎回読まなくてよい** — 消すのはログの表示だけで、
 * 数は `tallySaid` が「想定どおり N 件」として数え続ける。全文は `--verbose` で出す。
 */
export function withoutExpected(stderr) {
  const kept = [];
  let dropping = false;
  for (const line of stderr.split('\n')) {
    const head = /^[a-z]+: (?:\d+ 行目: )?(.*)$/.exec(line);
    if (head !== null) dropping = head[1].startsWith('[想定どおり: ');
    if (!dropping) kept.push(line);
  }
  return kept.join('\n');
}

/** 図のフェンスの `data:` の行が指すファイルの名前 (.md の隣に置く)。図の控えの hash に入れる。 */
export function dataFilesOf(text) {
  return [...text.matchAll(/^data:\s*(\S+)/gm)].map((match) => match[1]);
}
