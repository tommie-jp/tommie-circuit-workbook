// 04-instr-clocks.mjs : 14-4 の数を取る。UNIX を起こさず、主記憶に命令を直に書いて 1 クロックずつ回し、
// 命令ごとの istate の並び・クロック数・バスサイクルを出す
//
//   node 04-instr-clocks.mjs <soft-fpga の場所> [ディスク] [--trace 名前]
//
// --trace を付けると、その名前の命令を 1 クロック 1 行で出す (図2・図3 の元)。
import { openSim, oct, ISTATE } from './03-trace-lib.mjs';

const START = 0o1000, DATA = 0o2000, DATA2 = 0o2100, SUB = 0o1400, VEC = 0o34, HANDLER = 0o1500;
// [名前, 語…]。上から順に実行する。R1 = 2000、R3 = 2100、SP = 1000 にしてから測る
const PROG = [
  ['(準備) MOV #1000,SP', 0o012706, 0o1000],
  ['(準備) MOV #2000,R1', 0o012701, DATA],
  ['(準備) MOV #2100,R3', 0o012703, DATA2],
  ['MOV R0,R2', 0o010002],
  ['MOV #1234,R2', 0o012702, 0o1234],
  ['MOV (R1),R2', 0o011102],
  ['MOV (R1)+,R2', 0o012102],
  ['MOV -(R1),R2', 0o014102],
  ['MOV @(R1)+,R2', 0o013102],
  ['(戻す) MOV #2000,R1', 0o012701, DATA],
  ['MOV 2(R1),R2', 0o016102, 2],
  ['MOV @2(R1),R2', 0o017102, 2],
  ['MOV R2,(R1)', 0o010211],
  ['MOV R2,2(R1)', 0o010261, 2],
  ['MOV (R1),(R3)', 0o011113],
  ['MOV 2(R1),4(R3)', 0o016163, 2, 4],
  ['MOV @2(R1),@4(R3)', 0o017173, 2, 4],
  ['MOVB (R1),R2', 0o111102],
  ['ADD R0,R2', 0o060002],
  ['ADD (R1),R2', 0o061102],
  ['ADD R2,(R1)', 0o060211],
  ['ADD R2,2(R1)', 0o060261, 2],
  ['INC R2', 0o005202],
  ['INC (R1)', 0o005211],
  ['CLR (R1)', 0o005011],
  ['TST (R1)', 0o005711],
  ['CMP (R1),(R3)', 0o021113],
  ['BR .+2 (飛ぶ)', 0o000400],
  ['BNE .+2 (飛ばない)', 0o001000],
  ['JMP @#次', 0o000137, null],
  ['JSR PC,@#1400', 0o004737, SUB],
  ['TRAP 0', 0o104400],
  ['NOP', 0o000240],
  ['HALT', 0o000000],
];

const t = await openSim(process.argv[2]);
const want = process.argv.indexOf('--trace') > 0 ? process.argv[process.argv.indexOf('--trace') + 1] : null;
const M = t.M;
M._sim_init_bare(START);
M._sim_set_ring_tick_mask(0);

// 命令を書く。番地 → 名前の表も作る
const nameAt = new Map();
let a = START;
for (const [name, ...words] of PROG) {
  nameAt.set(a, name);
  for (const w of words) { M._sim_write_word(a, w === null ? a + 2 : w); a += 2; }
}
// サブルーチン (RTS PC)、トラップの入口 (RTI)、ベクタ 034、データ
nameAt.set(SUB, 'RTS PC'); M._sim_write_word(SUB, 0o000207);
nameAt.set(HANDLER, 'RTI'); M._sim_write_word(HANDLER, 0o000002);
M._sim_write_word(VEC, HANDLER); M._sim_write_word(VEC + 2, 0o340);
M._sim_write_word(DATA, DATA + 0o20); M._sim_write_word(DATA + 2, DATA + 0o22);
M._sim_write_word(DATA + 0o20, 0o111); M._sim_write_word(DATA + 0o22, 0o222);
M._sim_write_word(DATA2, 0o333); M._sim_write_word(DATA2 + 4, DATA + 0o24);

// 命令の区切りは「f1 に入ったクロック」。トラップの並び (t0〜t4) は前の命令に付ける
const rows = [];
let cur = null, prev = null, halted = false;
t.run(4000, (s) => {
  if (halted) return;
  const enterF1 = s.istate === 1 && (!prev || prev.istate !== 1);
  if (enterF1) { cur = { name: nameAt.get(s.pc) ?? `? ${oct(s.pc)}`, pc: s.pc, ticks: [] }; rows.push(cur); }
  if (cur) cur.ticks.push(s);
  if (s.halted) halted = true;
  prev = s;
}, { bare: true, chunk: 1000 });

const rle = (list) => {
  const out = []; let last = null, n = 0;
  for (const x of [...list, null]) {
    if (x === last) { n++; continue; }
    if (last !== null) out.push(n > 1 ? `${last}×${n}` : last);
    last = x; n = 1;
  }
  return out.join(' ');
};
const cycles = (ticks) => {
  const out = []; let p = null;
  for (const s of ticks) {
    const k = s.rd ? 'R' : s.wr ? 'W' : null;
    if (k && !(p && p.k === k && p.a === s.addr_p)) out.push(`${k}${oct(s.va)}`);
    p = k ? { k, a: s.addr_p } : null;
  }
  return out.join(' ');
};
console.log('名前 | クロック | istate の並び | バスサイクル (R = 読み、W = 書き、仮想番地)');
for (const r of rows) {
  if (r.name === 'HALT') { console.log(`HALT | — | ${rle(r.ticks.slice(0, 6).map((s) => ISTATE[s.istate]))} … | 止まる`); break; }
  if (r.ticks.some((x) => x.istate === 18)) r.name = `(トラップの並び。取りかけた ${r.name} は捨てる)`;
  console.log(`${r.name} | ${r.ticks.length} | ${rle(r.ticks.map((s) => ISTATE[s.istate]))} | ${cycles(r.ticks)}`);
}
const last = rows.at(-1).ticks.at(-1);
console.log(`終わりのレジスタ: R1 ${oct(last.r1)} R2 ${oct(last.r2)} R3 ${oct(last.r3)} SP ${oct(last.sp)}、(2000) = ${oct(M._sim_peek_phys(DATA))}`);

if (want) {
  const r = rows.find((x) => x.name === want);
  if (!r) { console.error(`${want} が無い`); process.exit(1); }
  console.log(`\n${want} の 1 クロックごと (T = この命令の最初のクロックからの数)`);
  console.log(' T istate rd wr VA     addr_p data   PC     isn    R1     R2');
  r.ticks.forEach((s, i) => console.log(`${String(i).padStart(2)} ${ISTATE[s.istate].padEnd(6)} ${s.rd}  ${s.wr}  ${oct(s.va)} ${oct(s.addr_p)} ${oct(s.data)} ${oct(s.pc)} ${oct(s.isn)} ${oct(s.r1)} ${oct(s.r2)}`));
}

// UNIX の中でも同じ形かを見る。login: まで起こし、ページの「Fetch (istate=f1)」と同じトリガー (種類 2、値 1) で
// 次に f1 へ入った所で止め、そこからの命令を並べる。[ディスク] を渡すとそのディスクで起こす
{
  const u = await openSim(process.argv[2], process.argv[3]);
  u.init({ every1: false });
  u.runTo('@'); u.send('rkunix\r'); u.runTo('login: ');
  u.M._sim_set_ring_tick_mask(0); u.M._sim_set_post_trig(60); u.M._sim_set_trigger(2, 1);
  let c = 0; while (!u.M._sim_trigger_hit() && c < 2_000_000) { u.M._step_n(1000); c += 1000; }
  const fire = (u.M._get_trig_fire_head() >>> 0) - 1;
  console.log(`\nUNIX の中 (login: の後): Fetch のトリガーで止まった=${u.M._sim_trigger_hit()}、発火から ${u.head() - 1 - fire} サンプル後に停止`);
  const list = []; let row = null, p = u.at(fire - 1);
  for (let i = fire; i < u.head(); i++) {
    const s = u.at(i);
    if (s.istate === 1 && p.istate !== 1) { row = { pc: s.pc, mode: s.psw >> 14, ticks: [] }; list.push(row); }
    if (row) row.ticks.push(s);
    p = s;
  }
  for (const r of list.slice(0, -1)) {
    const isn = r.ticks.find((s) => s.istate === 2)?.isn ?? 0;
    console.log(`PC ${oct(r.pc)} 命令 ${oct(isn)} (${r.mode === 3 ? 'User' : 'Kernel'}) | ${r.ticks.length} | ${rle(r.ticks.map((s) => ISTATE[s.istate]))} | ${cycles(r.ticks)}`);
  }
}
