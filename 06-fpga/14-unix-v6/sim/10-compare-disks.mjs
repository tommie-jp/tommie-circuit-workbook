// 10-compare-disks.mjs : ヘッドレスのモデル (sim-test.wasm) が埋め込んだディスクと、公開ページのディスクを比べる。
// カーネルとコマンドが同じなら、14-10・14-11 の番地は公開ページでもそのまま使える
//
//   curl -LO https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
//   node 10-compare-disks.mjs <soft-fpga の場所> unix_v6_rk05.dsk
import { readFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const [root, diskPath] = process.argv.slice(2);
if (!root || !diskPath) {
  console.error('使い方: node 10-compare-disks.mjs <soft-fpga の場所> <公開ページのディスク>');
  process.exit(1);
}
const tests = join(resolve(root), 'examples', '09-pdp11', 'tests');
const load = (rel) => import(pathToFileURL(join(tests, rel)).href);
const v6fs = await load('v6fs/helpers/load-v6fs.mjs');
const { loadSim } = await load('helpers/sim.mjs');

const embedded = (await loadSim()).M.FS.readFile('/disk0.rk');
const page = new Uint8Array(readFileSync(diskPath));
const md5 = (bytes) => createHash('md5').update(bytes).digest('hex').slice(0, 8);
const read = (disk, path) => {
  try { return v6fs.v6ReadFile(disk, v6fs.v6ReadInode(disk, v6fs.v6FindPath(disk, path))); } catch { return null; }
};

console.log(`disk      embedded ${md5(embedded)}  page ${md5(page)}  ${md5(embedded) === md5(page) ? 'same' : 'different'}`);
for (const path of ['/rkunix', '/bin/ls', '/bin/sh', '/bin/cc', '/lib/c0', '/usr/bin/units']) {
  const a = read(embedded, path), b = read(page, path);
  const same = a && b && md5(a) === md5(b);
  console.log(`${path.padEnd(15)} ${a ? `${a.length} bytes ${md5(a)}` : 'none'}  ${b ? `${b.length} bytes ${md5(b)}` : 'none'}  ${same ? 'same' : 'DIFFERENT'}`);
}
