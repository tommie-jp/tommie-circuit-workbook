// 05-as-loop.mjs : 14-5 の数を取る。UNIX V6 の as で小さいループを作り、PC とデータのトリガーで
// ループの中の add r0,r1 を捕まえる
//
//   node 05-as-loop.mjs <soft-fpga の場所> [ディスク]
//
// 1) loop.s を cat で作り、as・ls・od・nm・db を打って出力を出す
// 2) 「PC とデータの一致」(番地 6 かつ命令 060001) を仕掛けて a.out を初めて打ち、止まった所の前後を 1 クロックずつ出す
// 3) 同じトリガーを仕掛け直して a.out をもう 1 度打ち、どこで止まるかを見る
// 4) トリガーなしで a.out を回し、ループの回数と 1 回のクロック数を数える
// 5) 起こし直して、「PC の一致」(番地 6 だけ) で a.out を打ち、どこで止まるかを見る
import { openSim, oct, ISTATE } from './03-trace-lib.mjs';

const TRIG_PC = 1, TRIG_PC_DATA = 6;
const VA = 0o6, OPCODE = 0o060001;
const SRC = ['start:', ' mov $1000,r0', ' clr r1', 'loop:', ' add r0,r1', ' sob r0,loop', ' sys 1'];

const prep = async () => {
  const t = await openSim(process.argv[2], process.argv[3]);
  t.init({ every1: false });
  t.bootToShell();
  t.line('cat >loop.s\r', null);
  for (const l of SRC) t.line(l + '\r', null);
  t.run(200_000); t.line('\x04', '# '); t.take();
  return t;
};
const where = (s) => `T=${s.t}、モード ${s.psw >> 14 === 3 ? 'User' : 'Kernel'}、PC ${oct(s.pc)}、VA ${oct(s.va)}、物理番地 ${oct(s.addr_p)}、データ ${oct(s.data)}、istate ${ISTATE[s.istate]}、命令レジスタ ${oct(s.isn)}、UISA0 ${oct(s.uipar0, 4)}、R0 ${oct(s.r0)}`;
const arm = (t, type, val, post) => { t.M._sim_set_ring_tick_mask(0); t.M._sim_set_post_trig(post); t.M._sim_set_trigger(type, val >>> 0); };
const wait = (t) => { let c = 0; while (!t.M._sim_trigger_hit() && c < 30_000_000) { t.M._step_n(100_000); c += 100_000; } return t.M._sim_trigger_hit(); };
const dump = (t, from, to, fire) => {
  console.log('   T istate rd wr VA     addr_p data   PC     PSW    isn    R0     R1');
  for (let i = from; i <= to; i++) {
    const s = t.at(i);
    console.log(`${String(i - fire).padStart(4)} ${ISTATE[s.istate].padEnd(6)} ${s.rd}  ${s.wr}  ${oct(s.va)} ${oct(s.addr_p)} ${oct(s.data)} ${oct(s.pc)} ${oct(s.psw)} ${oct(s.isn)} ${oct(s.r0)} ${oct(s.r1)}`);
  }
};

// 1) 道具の出力
let t = await prep();
console.log(`disk md5 ${t.diskMd5}`);
const show = (cmd) => { const c = t.line(cmd + '\r', '# '); console.log(`--- ${cmd} (${c} クロック)\n${t.take().replace(/\r/g, '')}`); };
show('as loop.s'); show('ls -l a.out'); show('od a.out'); show('nm a.out');
t.line('db a.out\r', null); t.run(3_000_000); t.line('0,6?\r', '# ');
console.log(`--- db a.out、0,6?\n${t.take().replace(/\r/g, '')}`);

// 2) 番地と命令の両方。a.out を打つのはこれが初めて
arm(t, TRIG_PC_DATA, (OPCODE << 16) | VA, 30);
t.line('a.out\r', null);
console.log(`--- PC とデータの一致 (番地 6、命令 060001)、1 回め: 止まった=${wait(t)}`);
let fire = (t.M._get_trig_fire_head() >>> 0) - 1;
console.log(where(t.at(fire)));
dump(t, fire - 12, fire + 30, fire - 2);          // T = 0 は add の f1 の最初のクロック (発火の 2 つ前)
t.M._sim_clear_trigger(); t.runTo('# '); t.take();

// 3) 同じトリガーでもう 1 度
arm(t, TRIG_PC_DATA, (OPCODE << 16) | VA, 0);
t.line('a.out\r', null);
console.log(`--- PC とデータの一致、2 回め: 止まった=${wait(t)}`);
console.log(where(t.at(t.head() - 1)));
dump(t, t.head() - 24, t.head() - 1, t.head() - 1);   // 止まる前の 23 クロック。T = 0 は発火
t.M._sim_clear_trigger(); t.runTo('# '); t.take();

// 4) トリガーなしで回して数える
{
  let adds = 0, sobs = 0, firstAdd = null, lastSob = null, prev = null, par = null; const addStart = [], traps = [];
  const fn = (s) => {
    const user = (s.psw >> 14) === 3;
    if (prev && s.istate === 1 && prev.istate !== 1 && user) {         // ユーザーモードで f1 に入った
      if (s.pc === 0o6) { adds++; firstAdd ??= s.t; par = s.uipar0; if (addStart.length < 4) addStart.push(s.t); }
      if (s.pc === 0o10 && par === s.uipar0) { sobs++; lastSob = s.t; }
    }
    if (prev && s.istate === 18 && prev.istate !== 18) traps.push([s.t, s.vec]);   // t0 に入った = トラップか割り込み
    prev = s;
  };
  t.M._sim_set_ring_tick_mask(0);
  t.line('a.out\r', '# ', fn);
  const inLoop = traps.filter(([x]) => x > firstAdd && x < lastSob);
  console.log(`--- a.out をトリガーなしで: add の f1 ${adds} 回、sob の f1 ${sobs} 回、UISA0 ${oct(par ?? 0, 4)}`);
  console.log(`最初の add T=${firstAdd}、最後の sob T=${lastSob}、ループ全体 ${lastSob - firstAdd} クロック (512 × 14 = ${512 * 14})`);
  console.log(`add の間隔 (最初の 3 つ): ${addStart.slice(1).map((x, i) => x - addStart[i]).join(' ')} クロック`);
  console.log(`ループの間に t0 へ入った回数 ${inLoop.length}: ${inLoop.map(([x]) => `T=${x}`).join(' ')}`);
}

// 5) 起こし直して、番地だけのトリガー
t = await prep();
t.line('as loop.s\r', '# '); t.take();
for (let k = 1; k <= 3; k++) {
  arm(t, TRIG_PC, VA, 0);
  if (k === 1) t.line('a.out\r', null);
  console.log(`--- PC の一致 (番地 6) の ${k} 回め: 止まった=${wait(t)}`);
  console.log(where(t.at(t.head() - 1)));
}
