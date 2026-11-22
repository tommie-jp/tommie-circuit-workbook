// 06-expr-trigger.mjs : 14-6 の数を取る。ページと同じ JS で式を Wasm にし、リセットから login: までの間で
// 式が最初に成り立つクロックを出す
//
//   node 06-expr-trigger.mjs <soft-fpga の場所> [ディスク]
//
// キーは 14-3 と同じく、リセットから 100 万クロックめに "rkunix\r" を入れる。式ごとに起こし直す。
import { openSim, oct, ISTATE } from './03-trace-lib.mjs';

const SEND_AT = 1_000_000, RESET = 128, LIMIT = 14_500_000;
const EXPRS = [
  'RK != 0',
  'VA == 0 && istate == "F1" && RD == 1',
  'WR.rising && ADDR == 0o777566',
  'WR.rising && ADDR == 0o777572',
  'Mode == "USER"',
  'PSW >= 0o140000',
  'TRAP == 1',
  'istate == "T0"',
  'INT.rising && VEC == 0o100',
  'KISA6.edge',
  'CTX == 1',
  'NXM == 1',
  'TBUS == 1',
  'PSW >= 0o140000 && INT.rising',
];
const BAD = ['Cycle == "FETCH"', 'ISN == "CLR R1"', 'PSW == "KK P7"', 'FOO == 1', 'PC = 6', 'VA == 06 &&'];

const boot = async () => { const t = await openSim(process.argv[2], process.argv[3]); t.init(); return t; };
// 式が最初に成り立つ所。mask = 0 は毎クロック
const first = async (src, mask = 0, all = false) => {
  const t = await boot(); const ev = t.compileExpr(src);
  let r = t.runExpr(ev, { max: SEND_AT - 1 - RESET, mask, all });
  let count = r.count, firstT = r.t;
  if (r.idx < 0) {
    t.send('rkunix\r');
    r = t.runExpr(ev, { max: LIMIT - SEND_AT, mask, all });
    count += r.count; if (firstT < 0) firstT = r.t;
  }
  return { t, ev, r, count, firstT };
};

console.log(`disk md5 ${(await boot()).diskMd5}`);
console.log('式 | Wasm のバイト数 | 最初に成り立つ T | 止まった T (差) | その時の PC・モード・istate・命令');
for (const src of EXPRS) {
  const { t, ev, r } = await first(src);
  if (r.idx < 0) { console.log(`${src} | ${ev.bytes} | 成り立たない`); continue; }
  const s = t.at(r.idx);
  console.log(`${src} | ${ev.bytes} | ${r.t} | ${r.stopped} (+${r.stopped - r.t}) | PC ${oct(s.pc)}、PSW ${oct(s.psw)} (${s.psw >> 14 === 3 ? 'User' : 'Kernel'})、バスのモード ${s.cm}、${ISTATE[s.istate]}、命令 ${oct(s.isn)}、VA ${oct(s.va)}`);
}

console.log('\n標本の間隔と取りこぼし (login: まで止めずに数える)');
for (const src of ['WR.rising && ADDR == 0o777566', 'WR == 1 && ADDR == 0o777566', 'istate == "T0"']) {
  const a = await first(src, 0, true), b = await first(src, 3, true);
  console.log(`${src} | 毎クロック ${a.count} 回 (最初 T=${a.firstT}) | 4 クロックに 1 つ ${b.count} 回 (最初 T=${b.firstT})`);
}

console.log('\n書けない式');
{
  const t = await boot();
  for (const src of BAD) {
    try { const ev = t.compileExpr(src); console.log(`${src} | 通った (${ev.bytes} バイト)`); }
    catch (e) { console.log(`${src} | ${String(e.message).split('\n')[0]}`); }
  }
}

// 14-5 のループ (a.out の 6 番地の add r0,r1) を式で捕まえる。式ごとに起こし直し、as の後で a.out を初めて打つ
console.log('\n14-5 の add r0,r1 (番地 6) を捕まえる式');
const SRC = ['start:', ' mov $1000,r0', ' clr r1', 'loop:', ' add r0,r1', ' sob r0,loop', ' sys 1'];
for (const src of ['VA == 06 && Mode == "USER"', 'VA == 06 && PSW >= 0o140000',
  'VA == 06 && Data == 0o060001 && istate == "F1" && PSW >= 0o140000', 'R0 == 0o400 && VA == 06 && PSW >= 0o140000']) {
  const t = await openSim(process.argv[2], process.argv[3]);
  t.init({ every1: false }); t.bootToShell();
  t.line('cat >loop.s\r', null);
  for (const l of SRC) t.line(l + '\r', null);
  t.run(200_000); t.line('\x04', '# '); t.line('as loop.s\r', '# '); t.take();
  const ev = t.compileExpr(src);
  t.M._sim_set_ring_tick_mask(0);
  t.line('a.out\r', null);
  const r = t.runExpr(ev, { max: 30_000_000 });
  if (r.idx < 0) { console.log(`${src} | 成り立たない`); continue; }
  const s = t.at(r.idx);
  console.log(`${src} | T=${r.t} | PC ${oct(s.pc)}、PSW ${oct(s.psw)} (${s.psw >> 14 === 3 ? 'User' : 'Kernel'})、バスのモード ${s.cm}、${ISTATE[s.istate]}、命令 ${oct(s.isn)}、データ ${oct(s.data)}、物理番地 ${oct(s.addr_p)}、R0 ${oct(s.r0)}、止まるのは +${r.stopped - r.t}`);
}
