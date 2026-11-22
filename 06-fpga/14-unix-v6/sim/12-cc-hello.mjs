// 12-cc-hello.mjs : 14-12 の数を取る。ed で hello.c を打ち、cc で通し、a.out を動かして、1 行ごとのクロックを数える。
//
//   node 12-cc-hello.mjs <soft-fpga の場所> [ディスクイメージ] [先に作る捨てファイルの数。既定は 2]
//
// 公開ページのディスクは空きリストに同じブロックが重なって入っていて、ファイルを作る順で結果が変わる。
// 捨てファイルの数を 0 にすると、cc の後で hello.c の中身が化ける所が見える (14-12 の「読めること」)。
// 最後に、hello.c が打ったとおりに残っているか、a.out が Hello を出したかを判定して出す。
import { openSim, sep } from './01-v6-lib.mjs';

const junk = Number(process.argv[4] ?? 2);
const v6 = await openSim(process.argv[2], process.argv[3]);
console.log('disk:', v6.disk, ' 捨てファイル:', junk);

const SOURCE = ['main()', '{', '\tprintf("Hello, World!\\n");', '}'];
const show = (cmd, r) => {
  const body = r.out.replace(/\r/g, '').split('\n').slice(1, -1).join('\n');   // エコーの行とプロンプトを除く
  console.log(`${sep(r.clocks).padStart(11)}  # ${cmd}${body ? '\n' + body.replace(/^/gm, '             | ') : ''}`);
  return body;
};
const run = (cmd) => show(cmd, v6.line(cmd));

v6.waitFor('@');
v6.type('rkunix\r');
v6.waitFor('login: ');
v6.line('root');
for (let i = 1; i <= junk; i++) run(`cp /etc/passwd junk${i}`);

// ed: a で足し始め、. で終わり、w で書く。w は書いたバイト数を答える
const edFrom = v6.clock();
v6.type('ed\r'); v6.step(400_000);
for (const s of ['a', ...SOURCE, '.']) { v6.type(s + '\r'); v6.step(100_000); }
v6.type('w hello.c\r');
const w = v6.waitFor('39');
const q = v6.line('q');
console.log(`${sep(q.at - edFrom).padStart(11)}  ed (打ち始めから q の後の # まで。打つ間の空回しを含む)`);

const src1 = run('cat hello.c');
run('cc hello.c');
const out1 = run('a.out');
const src2 = run('cat hello.c');
run('ls -l a.out hello.c');
run('size a.out');
const od = run('od a.out');
run('cc -S hello.c');
run('cat hello.s');
run('cc hello.c');
const out2 = run('a.out');
const src3 = run('cat hello.c');

const want = SOURCE.join('\n').replace('\t', '        ');   // 端末はタブを 8 桁に広げて出す
const ok = (b) => (b ? '合った' : '違う');
console.log('---- 判定 ----');
console.log('cc の前の hello.c      :', ok(src1 === want));
console.log('1 回目の a.out         :', ok(out1 === 'Hello, World!'));
console.log('cc の後の hello.c      :', ok(src2 === want));
console.log('a.out の先頭の語 000407:', ok(/^0000000 000407 /.test(od)));
console.log('a.out の最初の命令 170011 (SETD、14-11):', ok(/^0000020 170011 /m.test(od)));
console.log('2 回目の a.out         :', ok(out2 === 'Hello, World!'));
console.log('最後の hello.c         :', ok(src3 === want));
console.log('総クロック             :', sep(v6.clock()));
