#!/usr/bin/env node
/**
 * 06-fpga の各題のテストベンチ (sim/*-tb.v・sim/*-tb.cpp) を回し、出力を期待値と比べる。
 * 使い方と足し方は tests/fpga-sim/README.md。
 *
 *   node scripts/fpga-sim.mjs [絞り込み…] [--update] [--jobs N] [--list]
 *
 * 絞り込みは題のキー (`07-serial/02-uart-rx-tb.v`) の一部。--update は、走った題の期待値を書き直す。
 */
import { spawn, execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync, symlinkSync, writeFileSync, globSync } from 'node:fs';
import { availableParallelism } from 'node:os';
import { dirname, join, resolve, relative } from 'node:path';
import { fileURLToPath } from 'node:url';
import YAML from 'yaml';
import {
  bodyTool, caseKey, cppTop, defaultSources, diffLines, expandVars, expectedPath, firstModule, isTestbench, normalize, validateCase,
} from './fpga-sim-lib.mjs';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
const BOOK = join(ROOT, '06-fpga');
const TESTS = join(ROOT, 'tests', 'fpga-sim');
const EXPECTED = join(TESTS, 'expected');
const WORK = join(ROOT, 'out', 'fpga-sim');
const DEPS = join(ROOT, 'out', 'fpga-deps');
const DEFAULT_TIMEOUT_S = 300; // CI は手元より数倍遅い (6-12 は手元 20 秒、CI で 120 秒を超えた)

/** 外部の物の置き場 (npm run fpga:deps が取る)。環境変数で別の場所を指してもよい。 */
const DEP_ENV = {
  SOFT_FPGA: process.env.SOFT_FPGA || join(DEPS, 'soft-fpga'),
  PICORV32: process.env.PICORV32 || join(DEPS, 'picorv32', 'picorv32.v'),
  Z80PACK_CPM: process.env.Z80PACK_CPM || join(DEPS, 'z80pack-cpm.bin'),
};

/** src・flags・env・script の `${NAME}` を展開する。外部の物が無ければ理由を返す。 */
function resolveVars(c) {
  const env = { ...process.env, ...DEP_ENV };
  const lost = new Set();
  const ex = (s) => {
    const r = expandVars(s, env);
    r.missing.forEach((m) => lost.add(m));
    return r.value;
  };
  const out = {
    ...c,
    src: c.src.map(ex),
    flags: c.flags.map(ex),
    script: c.script && ex(c.script),
    env: Object.fromEntries(Object.entries({ ...DEP_ENV, ...c.env }).map(([k, v]) => [k, ex(String(v))])),
  };
  for (const [name, path] of Object.entries(DEP_ENV)) {
    if (new RegExp(`\\$\\{?${name}\\b`).test(JSON.stringify(c)) && !existsSync(path)) lost.add(name);
  }
  return { c: out, lost: [...lost] };
}

function parseArgs(argv) {
  const opts = { update: false, list: false, jobs: Math.min(8, availableParallelism()), filters: [] };
  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (a === '--update') opts.update = true;
    else if (a === '--list') opts.list = true;
    else if (a === '--jobs') opts.jobs = Number(argv[(i += 1)]);
    else if (a.startsWith('--')) throw new Error(`知らない指定: ${a}`);
    else opts.filters.push(a);
  }
  if (!(opts.jobs >= 1)) throw new Error('--jobs は 1 以上');
  return opts;
}

function loadCases() {
  const text = readFileSync(join(TESTS, 'cases.yaml'), 'utf8');
  const cfg = YAML.parse(text) ?? {};
  const errs = Object.entries(cfg).flatMap(([k, v]) => validateCase(k, v));
  if (errs.length) throw new Error(`cases.yaml の誤り:\n${errs.join('\n')}`);
  return cfg;
}

/** 06-fpga/<章>/sim/ のテストベンチを全部拾い、cases.yaml の例外を重ねる。 */
function discover(cfg) {
  const cases = [];
  for (const chapter of readdirSync(BOOK).filter((d) => /^\d\d-/.test(d)).sort()) {
    const simDir = join(BOOK, chapter, 'sim');
    if (!existsSync(simDir)) continue;
    const files = readdirSync(simDir).sort();
    const mdOf = (nn) => readdirSync(join(BOOK, chapter)).filter((f) => f.startsWith(nn) && f.endsWith('.md'))
      .map((f) => readFileSync(join(BOOK, chapter, f), 'utf8')).join('\n');
    for (const name of files.filter(isTestbench)) {
      const key = caseKey(chapter, name);
      const c = cfg[key] ?? {};
      const isCpp = name.endsWith('.cpp');
      // 道具は cases.yaml に無ければ本文の打ち方に合わせる (本文に無ければ Verilator)
      const body = isCpp ? null : bodyTool(mdOf(name.slice(0, 3)));
      const tool = c.tool ?? (isCpp ? 'verilator' : body?.tool ?? 'verilator');
      const tbText = readFileSync(join(simDir, name), 'utf8');
      cases.push({
        key,
        simDir,
        tb: name,
        isCpp,
        tool,
        src: c.src ?? defaultSources(name, files),
        top: c.top ?? (isCpp ? cppTop(tbText) : firstModule(tbText)),
        flags: c.flags ?? (body && body.tool === tool ? body.flags : []),
        plusargs: c.plusargs ?? [],
        gowin: c.gowin === true,
        timeout: (c.timeout ?? DEFAULT_TIMEOUT_S) * 1000,
        skip: c.skip ?? null,
        ignore: c.ignore ?? [],
        script: c.script ?? null,
        env: c.env ?? {},
        exit: c.exit ?? 0,
        pre: c.pre ?? [],
        run: c.run ?? [],
        post: c.post ?? [],
        files: c.files ?? {},
      });
    }
  }
  const known = new Set(cases.map((c) => c.key));
  const stray = Object.keys(cfg).filter((k) => !known.has(k));
  if (stray.length) throw new Error(`cases.yaml に、テストベンチの無いキー: ${stray.join(', ')}`);
  return cases;
}

function run(cmd, args, { cwd, timeout, env }) {
  return new Promise((done) => {
    const p = spawn(cmd, args, { cwd, env: { ...process.env, ...env }, stdio: ['ignore', 'pipe', 'pipe'] });
    let out = '';
    let timedOut = false;
    p.stdout.on('data', (d) => { out += d; });
    p.stderr.on('data', (d) => { out += d; });
    const t = setTimeout(() => { timedOut = true; p.kill('SIGKILL'); }, timeout);
    p.on('error', (e) => { clearTimeout(t); done({ code: -1, out: `${out}${e.message}\n`, timedOut }); });
    p.on('close', (code) => { clearTimeout(t); done({ code: code ?? -1, out, timedOut }); });
  });
}

let gowinCells = null;
function gowinCellsPath() {
  if (gowinCells === null) {
    const dat = execFileSync('yosys-config', ['--datdir'], { encoding: 'utf8' }).trim();
    gowinCells = join(dat, 'gowin', 'cells_sim.v');
  }
  return gowinCells;
}

/** 作業場所を作り、sim の全ファイルを貼る ($readmemh や `include が sim と同じ場所で読めるように)。 */
function prepareWork(c) {
  const work = join(WORK, c.key.replace(/\./g, '_'));
  rmSync(work, { recursive: true, force: true });
  mkdirSync(work, { recursive: true });
  for (const f of readdirSync(c.simDir)) symlinkSync(join(c.simDir, f), join(work, f));
  // 本文の名前で読むファイル ($readmemh("rom.hex") など) を、sim の題の番号つきの名前から貼る
  for (const [name, from] of Object.entries(c.files)) symlinkSync(resolve(c.simDir, from), join(work, name));
  return work;
}

/** 回路のファイル: sim と同じ場所の物は名前だけ (出力に出ても変わらない)、ほかの章の物は絶対パス。 */
function sourceArgs(c) {
  const srcs = c.src.map((s) => (s.includes('/') ? resolve(c.simDir, s) : s));
  if (c.gowin) srcs.push(gowinCellsPath());
  return srcs;
}

async function build(c, work, timeout) {
  const srcs = sourceArgs(c);
  if (c.tool === 'iverilog') {
    return run('iverilog', ['-g2012', '-I', c.simDir, '-s', c.top, '-o', 'sim.vvp', ...c.flags, ...srcs, c.tb], { cwd: work, timeout });
  }
  const common = ['-Wno-fatal', '-Wno-lint', '-Wno-style', '-Wno-TIMESCALEMOD', '--quiet-stats', '-j', '4', '-I' + c.simDir, '--top-module', c.top, '--Mdir', 'obj', '-o', 'Vsim'];
  const mode = c.isCpp ? ['--cc', '--exe', '--build'] : ['--binary', '--timing'];
  return run('verilator', [...mode, ...common, ...c.flags, ...srcs, c.tb], { cwd: work, timeout });
}

async function simulate(c, work, timeout) {
  if (c.tool === 'shell') {
    return run('bash', ['-o', 'pipefail', '-c', c.run.join('\n')], { cwd: work, timeout, env: { BOOK, ...c.env } });
  }
  if (c.tool === 'script') {
    return run('bash', [join(c.simDir, c.script)], { cwd: c.simDir, timeout, env: { TMPDIR: work, OUT: join(work, 'out'), ...c.env } });
  }
  if (c.tool === 'iverilog') return run('vvp', ['-n', 'sim.vvp', ...c.plusargs], { cwd: work, timeout, env: c.env });
  return run(join(work, 'obj', 'Vsim'), c.plusargs, { cwd: work, timeout, env: c.env });
}

async function runCase(raw, opts) {
  if (raw.skip) return { c: raw, status: 'skip', note: raw.skip };
  const { c, lost } = resolveVars(raw);
  if (lost.length) {
    const note = `外部の物が無い (${lost.join(', ')})。npm run fpga:deps で取る`;
    return { c, status: process.env.CI ? 'fail' : 'skip', note };
  }
  const builds = c.tool === 'iverilog' || c.tool === 'verilator';
  if (builds && !c.top) return { c, status: 'fail', note: 'top の module が分からない (cases.yaml に top: を書く)' };
  const work = prepareWork(c);
  const started = Date.now();
  for (const cmd of c.pre) {
    const p = await run('sh', ['-c', cmd], { cwd: work, timeout: c.timeout, env: c.env });
    if (p.timedOut || p.code !== 0) return { c, status: 'fail', note: `組む前のコマンドが落ちた: ${cmd}`, detail: p.out };
  }
  if (builds) {
    const b = await build(c, work, c.timeout);
    if (b.timedOut || b.code !== 0) return { c, status: 'fail', note: b.timedOut ? '組む途中で時間切れ' : '組めない', detail: b.out };
  }
  const r = await simulate(c, work, c.timeout - (Date.now() - started) + 1000);
  if (r.timedOut) return { c, status: 'fail', note: `時間切れ (${c.timeout / 1000} 秒)`, detail: r.out.slice(-2000) };
  for (const cmd of c.post) {
    const p = await run('sh', ['-c', cmd], { cwd: work, timeout: c.timeout, env: c.env });
    r.out += p.out;
    if (p.timedOut) r.out += `[時間切れ: ${cmd}]\n`;
    else if (p.code !== 0) r.out += `[終了コード ${p.code}: ${cmd}]\n`;
  }
  const exitLine = r.code === c.exit ? '' : `[終了コード ${r.code}]\n`;
  let actual = normalize(r.out, { tmp: work, ignore: c.ignore });
  for (const [name, path] of Object.entries(DEP_ENV)) actual = actual.replaceAll(path, `<${name}>`);
  actual = actual.replaceAll(ROOT, '<root>') + exitLine;
  const sec = ((Date.now() - started) / 1000).toFixed(1);
  const expFile = join(EXPECTED, expectedPath(c.key));
  if (exitLine) return { c, status: 'fail', note: exitLine.trim(), detail: actual.slice(-2000) };
  if (opts.update) {
    mkdirSync(dirname(expFile), { recursive: true });
    writeFileSync(expFile, actual);
    return { c, status: 'updated', note: `${sec} s` };
  }
  if (!existsSync(expFile)) return { c, status: 'fail', note: `期待値が無い (--update で作る): ${relative(ROOT, expFile)}` };
  const diff = diffLines(readFileSync(expFile, 'utf8'), actual);
  if (diff.length) return { c, status: 'fail', note: `期待値と違う (${relative(ROOT, expFile)})`, detail: diff.join('\n') };
  return { c, status: 'pass', note: `${sec} s` };
}

async function pool(items, n, fn) {
  const results = new Array(items.length);
  let next = 0;
  const worker = async () => {
    while (next < items.length) {
      const i = next;
      next += 1;
      results[i] = await fn(items[i]);
    }
  };
  await Promise.all(Array.from({ length: Math.min(n, items.length) }, worker));
  return results;
}

function toolsMissing() {
  return ['iverilog', 'vvp', 'verilator', 'yosys-config'].filter((t) => {
    try {
      execFileSync('sh', ['-c', `command -v ${t}`], { stdio: 'ignore' });
      return false;
    } catch {
      return true;
    }
  });
}

/** 期待値の置き場にあって、テストベンチの無いファイル (題を消した・名前を変えた残り)。 */
function strayExpected(cases) {
  const want = new Set(cases.map((c) => expectedPath(c.key)));
  return globSync('**/*.txt', { cwd: EXPECTED }).filter((f) => !want.has(f));
}

async function main() {
  const opts = parseArgs(process.argv.slice(2));
  const all = discover(loadCases());
  const cases = opts.filters.length ? all.filter((c) => opts.filters.some((f) => c.key.includes(f))) : all;
  if (opts.list) {
    for (const c of cases) console.log(`${c.key}\t${c.skip ? `skip: ${c.skip}` : `${c.tool} top=${c.top ?? '-'} ${c.src.join(' ')}`}`);
    return 0;
  }
  const missing = toolsMissing();
  if (missing.length) {
    const msg = `fpga:sim: 道具が無い (${missing.join(', ')})。oss-cad-suite を入れる (tests/fpga-sim/README.md)`;
    if (process.env.CI) { console.error(`FAIL ${msg}`); return 1; }
    console.log(`SKIP ${msg}`);
    return 0;
  }
  const results = await pool(cases, opts.jobs, (c) => runCase(c, opts));
  const count = {};
  for (const r of results) {
    count[r.status] = (count[r.status] ?? 0) + 1;
    if (r.status === 'pass' || r.status === 'updated') continue;
    console.log(`${r.status.toUpperCase()} ${r.c.key}: ${r.note}`);
    if (r.status === 'fail' && r.detail) console.log(r.detail.trimEnd().split('\n').slice(-20).map((l) => `    ${l}`).join('\n'));
  }
  const stray = opts.filters.length ? [] : strayExpected(all);
  for (const f of stray) console.log(`FAIL 題の無い期待値: tests/fpga-sim/expected/${f}`);
  console.log(`fpga:sim: ${Object.entries(count).map(([k, v]) => `${k} ${v}`).join('、')} (全 ${cases.length} 本)`);
  return (count.fail ?? 0) + stray.length > 0 ? 1 : 0;
}

main().then((code) => process.exit(code), (e) => { console.error(e.message); process.exit(1); });
