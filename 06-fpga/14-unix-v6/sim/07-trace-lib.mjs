// 07-trace-lib.mjs : 14-7・14-8・14-9 の数を取るスクリプトの共通部分
//
// soft-fpga の試験用のモデル (examples/09-pdp11/tests/sim-test.wasm) を Node で回し、
// ring (4-8) を 1 クロックに 1 サンプルにして、全部のサンプルを順に関数へ渡す。
//
//   import { openSim, oct } from './07-trace-lib.mjs';
//   const t = await openSim(process.argv[2]);   // soft-fpga の場所
//   t.login();                                  // rkunix → login: → root → '# '
//   t.run(100000, (s) => { ... });              // s は 1 クロックぶんの信号
//
// ring は 4096 サンプルしか残らないので、2048 クロックずつ回しては新しい分を読む。
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

export const oct = (v, w = 6) => (v >>> 0).toString(8).padStart(w, '0');

// istate (CPU の中の状態機械) の名前。cpus-pdp11 の rtl/pdp11.v の parameter の並び
export const ISTATE = { 0: 'h1', 1: 'f1', 2: 'c1', 3: 's1', 4: 's2', 5: 's3', 6: 's4', 7: 'd1', 8: 'd2', 9: 'd3',
  10: 'd4', 11: 'e1', 12: 'w1', 13: 'o1', 14: 'o2', 15: 'o3', 17: 'p1', 18: 't0', 19: 't1', 20: 't2', 21: 't3',
  22: 't4', 23: 'i1' };

export async function openSim(root) {
  if (!root) {
    console.error('使い方: node <このスクリプト> <soft-fpga の場所>');
    process.exit(2);
  }
  const helper = join(resolve(root), 'examples/09-pdp11/tests/helpers/sim.mjs');
  const { loadSim } = await import(pathToFileURL(helper).href);
  const sim = await loadSim();
  const M = sim.M;
  const RS = sim.ringSize, RW = sim.ringWords;
  let seen = sim.ringHead();
  let clock = 0;            // openSim からのクロック数 (sim.step を直に呼んだ分は数えない)
  let console_ = '';

  const decode = (p) => {
    const h = M.HEAPU32;
    const w0 = h[p], w1 = h[p + 1], w2 = h[p + 2], w3 = h[p + 3], w4 = h[p + 4], w8 = h[p + 8], w9 = h[p + 9];
    return {
      addr_p: w0 & 0x3FFFF, wr: (w0 >>> 18) & 1, rd: (w0 >>> 19) & 1, cm: (w0 >>> 20) & 3,
      byte: (w0 >>> 22) & 1, trapped: (w0 >>> 23) & 1, halted: (w0 >>> 24) & 1, bus_int: (w0 >>> 25) & 1,
      rk: (w0 >>> 26) & 0x1F,
      data: w1 & 0xFFFF, psw: (w1 >>> 16) & 0xFFFF,
      pc: w2 & 0xFFFF, addr_v: (w2 >>> 16) & 0xFFFF,
      int_vec: w3 & 0xFF, int_ipl: (w3 >>> 8) & 0xFF, iopage: (w3 >>> 20) & 1, abort: (w3 >>> 22) & 1,
      istate: w4 & 0x1F, isn: (w4 >>> 5) & 0xFFFF,
      r0: h[p + 5] & 0xFFFF, r1: h[p + 5] >>> 16, r5: h[p + 7] >>> 16,
      sp: w8 & 0xFFFF, uipar0: w9 & 0xFFF, kisa6: (w9 >>> 13) & 0xFFF,
    };
  };

  /** n クロック回し、1 クロックごとに fn(s, T) を呼ぶ。T は run を呼び始めてからの通しのクロック数。 */
  const run = (n, fn) => {
    M._sim_set_ring_tick_mask(0);
    seen = sim.ringHead();
    const base = M._get_ring_ptr() >>> 2;
    let stop = false;
    for (let done = 0; done < n && !stop;) {
      const chunk = Math.min(2048, n - done);
      sim.step(chunk);
      done += chunk;
      const head = sim.ringHead();
      for (; seen < head && !stop; seen++) {
        clock++;
        if (fn && fn(decode(base + (seen % RS) * RW), clock) === false) stop = true;
      }
      console_ += sim.drain();
    }
    return clock;
  };

  /** 条件が成り立つまで回す (上限 max クロック)。 */
  const runUntil = (max, fn) => run(max, (s, T) => (fn(s, T) ? false : undefined));

  /** rkunix を起こし、root で入ってプロンプト '# ' まで進める (ring は 4 クロックに 1 サンプルのまま)。 */
  const login = () => {
    M._sim_set_ring_tick_mask(3);
    const b = sim.bootToLogin();
    if (b.timeout) throw new Error('login: まで起きなかった');
    const r = sim.sendLine('root\r', '# ');
    if (r.timeout) throw new Error('プロンプトまで進まなかった');
    return b.cycles + r.cycles;
  };

  /** 1 行送ってプロンプトまで (数えない)。 */
  const cmd = (line, wait = '# ') => { M._sim_set_ring_tick_mask(3); return sim.sendLine(line + '\r', wait); };

  /** 埋め込みディスクの /rkunix の名前表を読み、カーネルの番地を "trap+12" の形にする関数を返す。 */
  const kernelSymbols = async () => {
    const tests = join(resolve(root), 'examples/09-pdp11/tests');
    const ks = await import(pathToFileURL(join(tests, 'ksym/helpers/load-ksym.mjs')).href);
    const fs = await import(pathToFileURL(join(tests, 'v6fs/helpers/load-v6fs.mjs')).href);
    const disk = M.FS.readFile('/disk0.rk');
    const file = fs.v6ReadFile(disk, fs.v6ReadInode(disk, fs.v6FindPath(disk, '/rkunix')));
    const table = ks.v6TextSymbols(ks.v6ParseNamelist(file));
    const fmt = (addr) => ks.v6FmtSym(table, addr) || oct(addr);
    const entries = new Map(table.map((e) => [e.addr, e.name]));
    fmt.entry = (addr) => entries.get(addr) ?? null;     // 番地が関数の入口ならその名前
    return fmt;
  };

  const takeConsole = () => { const s = console_; console_ = ''; return s; };
  return { sim, M, run, runUntil, login, cmd, kernelSymbols, takeConsole, clockNow: () => clock };
}
