// 10-lib.mjs : 14-10・14-11 の数を取るスクリプトが共に使う物
//
// soft-fpga (https://github.com/tommie-jp/soft-fpga) の examples/09-pdp11/tests にある
// ヘッドレスのモデル (sim-test.wasm) と補助関数を、渡された場所から読み込む。
// ディスクは sim-test.wasm が埋め込んだ物で、公開ページのディスクとは中身が違う。
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

export const KERNEL = 0;
export const USER = 3;
export const TRIG_PC_DATA = 6;       // 番地と命令語の両方が合ったクロックで発火するトリガー

export const oct = (v, w = 6) => (v >>> 0).toString(8).padStart(w, '0');

/** soft-fpga の場所を受け取り、login 済みのモデルとカーネルの名前表を返す。 */
export async function openV6(root) {
  if (!root) {
    console.error('使い方: node <このスクリプト> <soft-fpga の場所>');
    process.exit(1);
  }
  const tests = join(resolve(root), 'examples', '09-pdp11', 'tests');
  const load = (rel) => import(pathToFileURL(join(tests, rel)).href);
  const { loadSim } = await load('helpers/sim.mjs');
  const ksym = await load('ksym/helpers/load-ksym.mjs');
  const v6fs = await load('v6fs/helpers/load-v6fs.mjs');

  const sim = await loadSim();
  const boot = sim.bootToLogin();
  if (boot.timeout) throw new Error(`login まで起きない (${boot.stage})`);
  sim.sendLine('root\r');

  const disk = () => sim.M.FS.readFile('/disk0.rk');
  const readFile = (path, d = disk()) => v6fs.v6ReadFile(d, v6fs.v6ReadInode(d, v6fs.v6FindPath(d, path)));
  const symbols = ksym.v6TextSymbols(ksym.v6ParseNamelist(readFile('/rkunix')));
  const sym = (addr) => {
    const s = ksym.v6NearestSym(symbols, addr);
    return s ? (s.off === 0 ? s.name : `${s.name}+${s.off.toString(8)}`) : oct(addr);
  };
  const symName = (addr) => ksym.v6NearestSym(symbols, addr)?.name ?? '?';
  return { sim, boot, disk, readFile, v6fs, symbols, sym, symName };
}

/** 番地と命令語のトリガーを掛ける。post は発火の後に採るサンプル数。ring は 1 クロックに 1 サンプル。 */
export function arm(sim, pc, insn, post) {
  const M = sim.M;
  M._sim_set_ring_tick_mask(0);
  M._sim_set_post_trig(post);
  M._sim_clear_trigger();
  M._sim_set_trigger(TRIG_PC_DATA, ((insn << 16) | pc) >>> 0);
}

/** 命令のフェッチのサンプルか (istate 1 = フェッチ)。 */
export const isFetch = (x) => x.rd === 1 && x.istate === 1;

/** 同じ番地が続くバスサイクルの、最後のサンプル (データが決まったクロック) だけを残す。i は元の位置。 */
export function settled(rows) {
  const out = [];
  rows.forEach((x, i) => {
    const n = rows[i + 1];
    if (n && n.addr_v === x.addr_v && n.rd === x.rd && n.wr === x.wr && n.cpu_cm === x.cpu_cm) return;
    out.push({ ...x, i });
  });
  return out;
}
