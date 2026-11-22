// 03-trace-lib.mjs : 14-3〜14-6 のスクリプトが使う下回り。soft-fpga の PDP-11 の Wasm のモデル
// (examples/09-pdp11/tests/sim-test.mjs。login まで起きる RK05 のディスクを埋め込んだ試験用のビルド) を Node で開き、
// ring (1 サンプル 11 語、4096 サンプル) を取りこぼさずに読む。
//
//   import { openSim } from './03-trace-lib.mjs';
//   const t = await openSim(process.argv[2], process.argv[3]);   // soft-fpga の場所と、差し替えるディスク (無くてもよい)
//
// ディスクを渡すと、埋め込みのディスクの代わりにそれで起こす。公開ページと同じディスクは
//   curl -O https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
//   t.run(100000, (s) => { ... });               // 1 クロックに 1 サンプルを古い順に渡す
import { pathToFileURL } from 'url';
import { join, resolve } from 'path';
import { existsSync, readFileSync } from 'fs';
import { createHash } from 'crypto';
import { createContext, runInContext } from 'vm';

// istate (cpus-pdp11 の rtl/pdp11.v の parameter) の名前
export const ISTATE = ['h1', 'f1', 'c1', 's1', 's2', 's3', 's4', 'd1', 'd2', 'd3', 'd4', 'e1', 'w1',
  'o1', 'o2', 'o3', '16', 'p1', 't0', 't1', 't2', 't3', 't4', 'i1'];
export const oct = (v, n = 6) => v.toString(8).padStart(n, '0');

export async function openSim(root, disk) {
  if (!root) { console.error('使い方: node <この .mjs> <soft-fpga の場所>'); process.exit(2); }
  const mjs = resolve(join(root, 'examples/09-pdp11/tests/sim-test.mjs'));
  if (!existsSync(mjs)) { console.error(`${mjs} が無い`); process.exit(2); }
  const M = await (await import(pathToFileURL(mjs).href)).default();
  if (disk && !disk.startsWith('--')) M.FS.writeFile('/disk0.rk', readFileSync(disk));
  const diskMd5 = createHash('md5').update(M.FS.readFile('/disk0.rk')).digest('hex');
  const SIZE = M._get_ring_size(), WORDS = M._get_ring_words();
  const NOOP = () => {};
  let seen = 0;                       // 読み終えた ring_head

  // ring の 1 サンプルを信号に割る (harness.cpp の語の並び)
  const decode = (h, p) => {
    const w0 = h[p], w1 = h[p + 1], w2 = h[p + 2], w3 = h[p + 3], w4 = h[p + 4];
    return {
      t: h[p + 10] >>> 0,             // リセットからのクロック数 (sim_time)
      addr_p: w0 & 0x3FFFF, wr: (w0 >>> 18) & 1, rd: (w0 >>> 19) & 1, cm: (w0 >>> 20) & 3,
      byte: (w0 >>> 22) & 1, trapped: (w0 >>> 23) & 1, halted: (w0 >>> 24) & 1, int: (w0 >>> 25) & 1,
      rk: (w0 >>> 26) & 0x1F,
      data: w1 & 0xFFFF, psw: (w1 >>> 16) & 0xFFFF,
      pc: w2 & 0xFFFF, va: (w2 >>> 16) & 0xFFFF,
      vec: w3 & 0xFF, ipl: (w3 >>> 8) & 0xFF, extra: (w3 >>> 16) & 0xFFFF,
      istate: w4 & 0x1F, isn: (w4 >>> 5) & 0xFFFF,
      r0: h[p + 5] & 0xFFFF, r1: h[p + 5] >>> 16, r2: h[p + 6] & 0xFFFF, r3: h[p + 6] >>> 16,
      r4: h[p + 7] & 0xFFFF, r5: h[p + 7] >>> 16, sp: h[p + 8] & 0xFFFF,
      uipar0: h[p + 9] & 0xFFF, kisa6: (h[p + 9] >>> 13) & 0xFFF,
    };
  };
  const drainRing = (fn) => {
    const head = M._get_ring_head() >>> 0;
    if (fn === NOOP) { seen = head; return; }           // 見ない区間は読み飛ばす
    if (head - seen > SIZE) throw new Error('ring を取りこぼした');
    const h = M.HEAPU32, base = M._get_ring_ptr() >>> 2;
    for (; seen < head; seen++) fn(decode(h, base + (seen % SIZE) * WORDS));
  };
  let out = '', exprCtx = null;
  const drainCon = () => { let c; while ((c = M._get_display_char()) >= 0) out += String.fromCharCode(c & 0x7f); };

  const api = {
    M, diskMd5,
    // UNIX を起こす初期化。every1 = true で毎クロック 1 サンプル (既定は 4 クロックに 1 サンプル)
    init({ every1 = true } = {}) { M._sim_init(); M._sim_set_ring_tick_mask(every1 ? 0 : 3); seen = 0; out = ''; },
    // n クロック進め、新しいサンプルを fn に渡す。step は bare = sim_step_bare、ほかは step_n
    run(n, fn = NOOP, { bare = false, chunk = 2000 } = {}) {
      if (fn === NOOP) chunk = 100_000;
      for (let done = 0; done < n;) {
        const k = Math.min(chunk, n - done);
        if (bare) M._sim_step_bare(k); else M._step_n(k);
        done += k; drainRing(fn); drainCon();
        if (!bare && M._sim_trigger_hit()) break;
      }
    },
    // コンソールに substr が出るまで進める。進めたクロック数を返す
    runTo(substr, fn = NOOP, { max = 600_000_000, chunk = 2000 } = {}) {
      let c = 0;
      if (fn === NOOP) chunk = 100_000;
      while (c < max && out.indexOf(substr) < 0) { api.run(chunk, fn, { chunk }); c += chunk; }
      if (out.indexOf(substr) < 0) throw new Error(`"${substr}" が出ない`);
      return c;
    },
    send(s) { for (const ch of s) M._send_key(ch.charCodeAt(0)); },
    // 1 行を 1 字ずつ送り (入力の待ち行列は 256 字)、wait が出るまで進める
    line(s, wait = '# ', fn = NOOP) {
      api.take();
      for (const ch of s) { M._send_key(ch.charCodeAt(0)); api.run(30_000, fn); }
      return wait === null ? 0 : api.runTo(wait, fn);
    },
    take() { const s = out; out = ''; return s; },
    // ring の絶対番号 idx のサンプル (直近 4096 個のうち)
    at(idx) { return decode(M.HEAPU32, (M._get_ring_ptr() >>> 2) + ((idx >>> 0) % SIZE) * WORDS); },
    head() { return M._get_ring_head() >>> 0; },
    // 式トリガー: ページと同じ JS (js/trigger-expr.js と trigger-expr-compiler.js) で式を Wasm にする
    compileExpr(src) {
      if (!exprCtx) {
        exprCtx = createContext({});
        for (const f of ['sft-pdp11-la-defs.js', 'trigger-expr.js', 'trigger-expr-compiler.js']) {
          runInContext(readFileSync(join(root, 'js', f), 'utf8'), exprCtx, { filename: f });
        }
      }
      const bytes = exprCtx.trigCompileToWasm(exprCtx._trigParse(src));
      const inst = new WebAssembly.Instance(new WebAssembly.Module(new Uint8Array(bytes)), {});
      return Object.assign(inst.exports.eval, { bytes: bytes.length });
    },
    // 式が成り立つ最初のサンプルまで進める。ページの Worker と同じく、frame クロックずつ回しては
    // 新しいサンプルを前のサンプルと組にして式に渡す。mask は標本の間隔 (0 = 毎クロック、3 = 4 クロックに 1 つ)。
    // 返す値: idx = 成り立ったサンプルの番号 (無ければ -1)、t = そのクロック、stopped = 回し終えた時のクロック。
    // all = true なら止めずに max まで回し、成り立った数 count と最初の t を返す
    runExpr(ev, { max = 100_000_000, frame = SIZE - 1, mask = 0, all = false } = {}) {
      M._sim_set_ring_tick_mask(mask);
      let last = M._get_ring_head() >>> 0, count = 0, first = -1;
      for (let c = 0; c < max;) {
        const k = Math.min(frame, max - c);
        M._step_n(k); c += k; drainCon();
        const head = M._get_ring_head() >>> 0, h = M.HEAPU32, base = M._get_ring_ptr() >>> 2;
        for (let i = last; i < head; i++) {
          const b = base + (i % SIZE) * WORDS, p = base + ((i - 1 + SIZE) % SIZE) * WORDS;
          if (ev(h[b], h[b + 1], h[b + 2], h[b + 3], h[b + 4], h[b + 5], h[b + 6], h[b + 7], h[b + 8], h[b + 9],
            h[p], h[p + 1], h[p + 2], h[p + 3], h[p + 4], h[p + 5], h[p + 6], h[p + 7], h[p + 8], h[p + 9])) {
            count++; if (first < 0) first = h[b + 10] >>> 0;
            if (!all) { seen = head; return { idx: i, t: first, stopped: h[base + ((head - 1) % SIZE) * WORDS + 10] >>> 0, count }; }
          }
        }
        last = head;
      }
      seen = M._get_ring_head() >>> 0; return { idx: -1, t: first, count };
    },
    peek(mode, va) { const v = M._sim_peek_virt(mode, va) >>> 0; return v === 0xFFFFFFFF ? -1 : v & 0xFFFF; },
    // ブート ROM の @ → rkunix → login: → root → # まで
    bootToShell(fn = NOOP) {
      api.runTo('@', fn); api.send('rkunix\r'); api.runTo('login: ', fn);
      api.line('root\r', '# ', fn);
    },
  };
  return api;
}
