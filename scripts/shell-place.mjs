/**
 * コマンドの枠 (```bash / ```sh / ```powershell) の 1 行目に、どこで打つかを書かせる。
 *
 * 読者の多くは Windows 11 で、WSL2 の bash と Windows の PowerShell を行き来する。
 * 枠ごとに打つ所が 1 行目で分かるようにする (書き方は workbook-writing skill の「コマンドの枠」)。
 * スクリプトのファイルの中身 (`#!` で始まる) と、名前を挙げたファイルの抜き書きは打つ物ではないので見ない。
 */

/** 打つ所の名前。1 行目は `# <名前>` か `# <名前> (注)` にする。 */
export const PLACES = [
  'WSL2 の bash',
  'Windows の PowerShell',
  'MSYS2 UCRT64 の端末 (Windows)',
  'コンテナの中の bash',
  'モデルの中の Linux のシェル',
  'Raspberry Pi の bash',
  'Linux の PC の bash',
];

const SHELL_LANGS = new Set(['bash', 'sh', 'shell', 'console', 'powershell', 'pwsh']);
const OPEN = /^( *)```(\w+)\s*$/;
const CLOSE = /^ *```\s*$/;
/** `# check-tools.sh (抜粋)`・`# verilate.sh の最後の行` のように、ファイルの名前で始まる 1 行目。 */
const FILE_EXCERPT = /^# [\w./-]+\.(sh|ys|py|mjs|tcl)\b/;

const startsWithPlace = (first) => PLACES.some((place) => first === `# ${place}` || first.startsWith(`# ${place} (`));

function isExempt(first) {
  return first.startsWith('#!') || FILE_EXCERPT.test(first);
}

/** 打つ所の 1 行目が無いコマンドの枠を、行番号 (1 から) と一緒に返す。 */
export function shellBlockProblems(text) {
  const lines = text.split('\n');
  const problems = [];
  for (let i = 0; i < lines.length; i += 1) {
    const open = OPEN.exec(lines[i]);
    if (open === null) continue;
    let end = i + 1;
    while (end < lines.length && !CLOSE.test(lines[end])) end += 1;
    if (SHELL_LANGS.has(open[2])) {
      const first = (lines[i + 1] ?? '').trim();
      if (!isExempt(first) && !startsWithPlace(first)) {
        problems.push({ line: i + 1, message: `コマンドの枠 (${open[2]}) の 1 行目に打つ所を書く (# ${PLACES[0]} など)` });
      }
    }
    i = end;
  }
  return problems;
}
