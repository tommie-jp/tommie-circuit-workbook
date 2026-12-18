/**
 * 06-fpga の各題のテストベンチ (sim/*-tb.v・sim/*-tb.cpp) を回すための、純粋な部品。
 * 走らせる側は scripts/fpga-sim.mjs。組み方の例外は tests/fpga-sim/cases.yaml、期待値は tests/fpga-sim/expected/。
 */
import { posix } from 'node:path';

/** 題のキー (`07-serial/02-uart-rx-tb.v`) を、sim の置き場からのパスに直す。 */
export function caseKey(chapter, file) {
  return `${chapter}/${file}`;
}

/** テストベンチのファイル名か。`NN-…-tb.v` / `NN-…-tb.cpp`。 */
export function isTestbench(name) {
  return /^\d\d-.*-tb\.(v|sv|cpp)$/.test(name);
}

/**
 * 既定の組み方で使う回路のファイル: 同じ番号 (`NN-`) の .v / .sv のうち、テストベンチと、
 * わざと間違えた例 (`-bad…`) を除いた物。名前の順。
 */
export function defaultSources(tbName, dirFiles) {
  const nn = tbName.slice(0, 3);
  return dirFiles
    .filter((f) => f.startsWith(nn) && /\.(v|sv)$/.test(f))
    .filter((f) => !/-tb\.(v|sv)$/.test(f) && !/-bad[^/]*\.(v|sv)$/.test(f))
    .sort();
}

/**
 * Verilog のテストベンチの top の名前: ファイルの中の module のうち、同じファイルの別の module から
 * 使われていない物 (いくつもあれば最後の物)。module が無ければ null。
 */
export function firstModule(text) {
  const src = stripComments(text);
  const mods = [...src.matchAll(/^\s*module\s+([A-Za-z_]\w*)/gm)].map((m) => ({ name: m[1], at: m.index }));
  if (mods.length === 0) return null;
  const bodies = mods.map((m, i) => src.slice(m.at, mods[i + 1]?.at ?? src.length));
  const used = (name, self) => bodies.some((b, i) => i !== self && new RegExp(`(^|[^\\w.])${name}\\s*(#|[A-Za-z_]\\w*\\s*[(\\[])`, 'm').test(b.replace(/^\s*module\s+\w+/, '')));
  const tops = mods.filter((m, i) => !used(m.name, i));
  return (tops.length ? tops[tops.length - 1] : mods[0]).name;
}

/** C++ のテストベンチが include する `V<top>.h` から、top の名前を取る。 */
export function cppTop(text) {
  const m = /#include\s+"V(\w+)\.h"/.exec(text);
  return m ? m[1] : null;
}

function stripComments(text) {
  return text.replace(/\/\*[\s\S]*?\*\//g, '').replace(/\/\/.*$/gm, '');
}

/** 道具の版・実行の速さ・作業場所のように、走らせるたびに変わる行を消す決まり (全題に効く)。 */
export const VOLATILE = [
  /^- Verilator: /, // `$finish at 1ms; walltime 0.012 s; speed …`
  /^- V e r i l a t i o n {3}R e p o r t/,
  /^- S i m u l a t i o n {3}R e p o r t/,
  /^- Verilator: (Built|Walltime)/,
  /^VCD info: dumpfile /,
  /^FST info: dumpfile /,
  /^LXT2 info: dumpfile /,
];

/**
 * 出力を比べる形にそろえる: 改行を LF に、行末の空白を除き、作業場所のパスを `<tmp>` に、
 * VOLATILE と題ごとの ignore (正規表現の文字列) に当たる行を消す。
 */
export function normalize(text, { tmp = null, ignore = [] } = {}) {
  const extra = ignore.map((s) => new RegExp(s));
  let t = text.replace(/\r\n?/g, '\n');
  if (tmp) t = t.split(tmp).join('<tmp>');
  const lines = t
    .split('\n')
    .map((l) => l.replace(/\s+$/, ''))
    .filter((l) => !VOLATILE.some((re) => re.test(l)) && !extra.some((re) => re.test(l)));
  while (lines.length && lines[lines.length - 1] === '') lines.pop();
  return lines.join('\n') + '\n';
}

/** 期待値と違う所を、行番号つきで先頭から max 行ぶん返す。同じなら []。 */
export function diffLines(expected, actual, max = 8) {
  const a = expected.split('\n');
  const b = actual.split('\n');
  const out = [];
  for (let i = 0; i < Math.max(a.length, b.length) && out.length < max * 2; i += 1) {
    if (a[i] === b[i]) continue;
    out.push(`  ${i + 1}- ${a[i] ?? '(無い)'}`);
    out.push(`  ${i + 1}+ ${b[i] ?? '(無い)'}`);
  }
  return out;
}

const KEYS = new Set(['src', 'top', 'tool', 'flags', 'plusargs', 'gowin', 'timeout', 'skip', 'ignore', 'script', 'env', 'exit', 'pre', 'run', 'post', 'files']);
const TOOLS = new Set(['iverilog', 'verilator', 'script', 'shell']);

/** cases.yaml の 1 項目を確かめる。誤りの文の配列を返す (無ければ [])。 */
export function validateCase(key, c) {
  const errs = [];
  if (c === null || typeof c !== 'object') return [`${key}: 値が表 (map) でない`];
  for (const k of Object.keys(c)) if (!KEYS.has(k)) errs.push(`${key}: 知らない鍵 ${k}`);
  if (c.tool && !TOOLS.has(c.tool)) errs.push(`${key}: tool は ${[...TOOLS].join(' / ')} のどれか`);
  if (c.tool === 'script' && !c.script) errs.push(`${key}: tool: script には script: が要る`);
  if (c.tool === 'shell' && !(Array.isArray(c.run) && c.run.length)) errs.push(`${key}: tool: shell には run: (コマンドの並び) が要る`);
  for (const k of ['src', 'flags', 'plusargs', 'ignore', 'pre', 'run', 'post']) {
    if (c[k] !== undefined && !(Array.isArray(c[k]) && c[k].every((x) => typeof x === 'string'))) errs.push(`${key}: ${k} は文字列の並び`);
  }
  if (c.files !== undefined && !(c.files && typeof c.files === 'object' && !Array.isArray(c.files)
    && Object.values(c.files).every((x) => typeof x === 'string'))) errs.push(`${key}: files は「作業場所での名前: sim からのパス」の表`);
  if (c.skip !== undefined && (typeof c.skip !== 'string' || c.skip.trim() === '')) errs.push(`${key}: skip には理由を書く`);
  if (c.timeout !== undefined && !(Number.isFinite(c.timeout) && c.timeout > 0)) errs.push(`${key}: timeout は秒の正の数`);
  return errs;
}

/** 期待値のファイルの置き場 (tests/fpga-sim/expected からの相対)。 */
export function expectedPath(key) {
  return posix.join(posix.dirname(key), `${posix.basename(key)}.txt`);
}

/** `${NAME}` を env の値で置き換える。値の無い名前は missing に入れ、空にする。 */
export function expandVars(str, env) {
  const missing = [];
  const value = str.replace(/\$\{(\w+)\}/g, (_, name) => {
    if (env[name] === undefined || env[name] === '') {
      missing.push(name);
      return '';
    }
    return env[name];
  });
  return { value, missing };
}

/**
 * 題の本文の ```bash 枠から、テストベンチを回す道具を読む。
 * `verilator … --binary` があれば Verilator (同じ行の `--timescale` も)、無くて `iverilog` があれば iverilog。どちらも無ければ null。
 */
export function bodyTool(md) {
  const cmds = [];
  for (const m of md.matchAll(/^ {0,3}```bash[^\n]*\n([\s\S]*?)^ {0,3}```/gm)) {
    cmds.push(...m[1].replace(/\\\n/g, ' ').split('\n').map((l) => l.trim()));
  }
  const v = cmds.find((l) => /^verilator\b.*--binary/.test(l));
  if (v) {
    const ts = /--timescale\s+(\S+)/.exec(v);
    return { tool: 'verilator', flags: ts ? ['--timescale', ts[1]] : [] };
  }
  if (cmds.some((l) => /^iverilog\b/.test(l))) return { tool: 'iverilog', flags: [] };
  return null;
}
