// 01-v6-lib.mjs : 14-1・14-2・14-12 の数を取るための共通の部品。
// soft-fpga (tommie-jp/soft-fpga) の試験用の Wasm (examples/09-pdp11/tests/sim-test.mjs) を Node で回し、
// 回したクロックを数えながら、端末の字を待つ。待っていた字が出たら 40 万クロック空回ししてから次を打つ
// (端末版の --v6-script と同じ間の取り方)。
//
//   import { openSim } from './01-v6-lib.mjs';
//   const v6 = await openSim(<soft-fpga の場所>, <ディスクイメージ。省くと Wasm に埋め込みの物>);
//
// ディスクイメージを渡すと、Wasm の中の /disk0.rk をそれで置き換えてから起こす。
// 公開ページのディスクは
//   curl -O https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
// で取れる。Wasm の中の写しに書くので、渡したファイルは書き換わらない。
import { readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { createHash } from 'node:crypto';

const CHUNK = 10_000;          // 字を待つときの刻み (クロック)。区切りの数はこの刻みで切り上がる
const KEY_GAP = 30_000;        // 1 字ごとに回すクロック (試験の helpers/sim.mjs と同じ)
const SETTLE = 400_000;        // 待っていた字が出た後に空回しするクロック。プロンプトの直後は、まだ字を受け取れない

export async function openSim(root, diskPath) {
  if (!root) throw new Error('使い方: node <この題のスクリプト> <soft-fpga の場所> [ディスクイメージ]');
  const mjs = join(resolve(root), 'examples/09-pdp11/tests/sim-test.mjs');
  const factory = (await import(pathToFileURL(mjs).href)).default;
  const M = await factory();
  let disk = 'Wasm に埋め込みのディスク';
  if (diskPath) {
    const data = readFileSync(diskPath);
    M.FS.writeFile('/disk0.rk', data);
    disk = `${data.length} バイト、md5 ${createHash('md5').update(data).digest('hex')}`;
  }
  M._sim_init();

  let clock = 0;               // sim_init からのクロック
  let screen = '';             // 端末に出た字の全部
  const step = (n) => { M._step_n(n); clock += n; };
  const drain = () => {
    let s = '', c;
    while ((c = M._get_display_char()) >= 0) s += String.fromCharCode(c & 0x7f);
    screen += s;
    return s;
  };
  // 字 substr が出るまで回す。戻り値は、待ち始めてから出るまでのクロックと、その間に出た字
  const waitFor = (substr, maxClocks = 600_000_000) => {
    const from = clock;
    let out = drain();
    while (out.indexOf(substr) < 0) {
      if (clock - from >= maxClocks) throw new Error(`"${substr}" が ${maxClocks} クロック待っても出ない:\n${out.slice(-400)}`);
      step(CHUNK);
      out += drain();
    }
    const clocks = clock - from;
    const at = clock;                  // 字が出たクロック (空回しの前)
    step(SETTLE);
    return { clocks, at, out };
  };
  // 字を 1 つずつ送る (コンソールの入力バッファ 256 バイトをあふれさせない)
  const type = (s) => {
    for (const ch of s) {
      while (M._sim_con_in_space() < 4) step(20_000);
      M._send_key(ch.charCodeAt(0));
      step(KEY_GAP);
    }
  };
  // 1 行を打ち、wait が出るまで待つ。clocks は打ち始めから wait が出るまで
  const line = (s, wait = '# ') => {
    const from = clock;
    type(s + '\r');
    const r = waitFor(wait);
    return { clocks: r.at - from, at: r.at, out: r.out };
  };
  return { M, disk, step, drain, waitFor, type, line, clock: () => clock, screen: () => screen };
}

// 3 桁ごとに空白で区切る
export const sep = (n) => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
