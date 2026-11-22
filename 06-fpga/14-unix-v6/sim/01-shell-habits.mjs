// 01-shell-habits.mjs : 14-1 の「1975 年の端末の癖」を確かめる。# は 1 字消し、@ は行の取り消し、cd は無く chdir。
//
//   node 01-shell-habits.mjs <soft-fpga の場所> [ディスクイメージ]
import { openSim } from './01-v6-lib.mjs';

const v6 = await openSim(process.argv[2], process.argv[3]);
console.log('disk:', v6.disk);
v6.waitFor('@');
v6.type('rkunix\r');
v6.waitFor('login: ');
v6.line('root');
for (const cmd of ['echo abx#c', 'echo wrong@echo right', 'cd /usr', 'chdir /usr', 'pwd', 'ls', 'ls /usr/sys', 'ls /usr/sys/ken', 'wc /usr/sys/ken/slp.c', 'chdir /', 'ps']) {
  const r = v6.line(cmd);
  console.log(r.out.replace(/\r/g, '').replace(/\n# $/, '').replace(/^/gm, '  | '));
}

// 大文字で login すると、V6 は大文字しか出せない端末だと見て、出す字を全部大文字にする
const up = await openSim(process.argv[2], process.argv[3]);
up.waitFor('@');
up.type('rkunix\r');
up.waitFor('login: ');
up.line('ROOT');
for (const cmd of ['LS /ETC', 'STTY -LCASE', 'ls /etc']) {
  const r = up.line(cmd);
  console.log(r.out.replace(/\r/g, '').replace(/\n# $/, '').replace(/\n/g, ' ').replace(/^/, '  | '));
}
