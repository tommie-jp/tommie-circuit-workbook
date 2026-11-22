// 01-boot-and-commands.mjs : 14-1 の数を取る。起動から login、コマンド 1 つごとのクロックを数える。
//
//   node 01-boot-and-commands.mjs <soft-fpga の場所> [ディスクイメージ]
//
// クロックは sim_init から数える。区切りは 1 万クロックの刻みで切り上がる。
// date を 2 回打つので、その間に V6 の中の時計が何秒進んだかも出る (60 万クロックで 1 秒)。
import { openSim, sep } from './01-v6-lib.mjs';

const v6 = await openSim(process.argv[2], process.argv[3]);
console.log('disk:', v6.disk);

const t0 = Date.now();
const mark = (at, name, extra = '') => console.log(`${sep(at).padStart(11)}  ${name}${extra ? '  ' + extra : ''}`);

let r = v6.waitFor('@');               mark(r.at, 'ブート ROM の @');
v6.type('rkunix\r');
r = v6.waitFor('login: ');             mark(r.at, 'login:');
const bootMs = Date.now() - t0;
r = v6.line('root');                   mark(r.at, 'root を打って最初の #', `(${sep(r.clocks)} クロック)`);

const dates = [];
for (const cmd of ['ls /', 'date', 'who', 'cat /etc/passwd', 'ls -l /bin', 'date']) {
  const before = v6.clock();
  r = v6.line(cmd);
  mark(r.at, `# ${cmd}`, `(${sep(r.clocks)} クロック)`);
  if (cmd === 'date') dates.push({ clock: before, text: r.out.match(/\d\d:\d\d:\d\d/)?.[0] });
}
const sec = (s) => s.split(':').reduce((a, x) => a * 60 + Number(x), 0);
const dClock = dates[1].clock - dates[0].clock;
const dSec = sec(dates[1].text) - sec(dates[0].text);
console.log(`date ${dates[0].text} → ${dates[1].text}: V6 の時計で ${dSec} 秒、その間に ${sep(dClock)} クロック (1 秒あたり ${sep(Math.round(dClock / dSec))})`);
console.log(`Node で login: まで ${(bootMs / 1000).toFixed(1)} 秒`);
console.log('---- 端末の字 (先頭) ----');
console.log(v6.screen().replace(/\r/g, '').slice(0, 420));
