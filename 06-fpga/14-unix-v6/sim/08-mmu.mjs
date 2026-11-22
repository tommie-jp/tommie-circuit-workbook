// 08-mmu.mjs : 14-8 の数を取る。MMU の PAR・PDR の表と、echo hi の間の書き換えを数える
//
//   node 08-mmu.mjs <soft-fpga の場所>
//
// 1. 起動の途中で MMU が入るクロック (SR0 のビット 0 への書き込み)
// 2. プロンプトで止まっている時の、カーネルとユーザーの 8 枚ずつの PAR・PDR
// 3. echo hi の間の、PAR・PDR のレジスタへの書き込みと、UISA0・KISA6 の移り変わり
import { openSim, oct } from './07-trace-lib.mjs';

const USER = 3, KERNEL = 0, F1 = 1, T1 = 19;
const SR0 = 0o777572;
const REGS = [
  ['KISD', 0o772300], ['KISA', 0o772340], ['UISD', 0o777600], ['UISA', 0o777640],
];
const regName = (pa) => {
  for (const [name, base] of REGS) if (pa >= base && pa < base + 16) return `${name}${(pa - base) >> 1}`;
  return null;
};
// PDR: ビット 14〜8 = PLF (ページの長さ)、ビット 3 = ED (下向き)、ビット 2〜1 = ACF (許し)
const pdr = (v) => {
  const acf = (v >> 1) & 3, ed = (v >> 3) & 1, plf = (v >> 8) & 0x7F;
  const bytes = ed ? (128 - plf) * 64 : (plf + 1) * 64;
  return { acf, ed, plf, bytes, text: acf === 0 ? '無し' : `${acf === 3 ? '読み書き' : acf === 1 ? '読むだけ' : `acf ${acf}`} ${ed ? '下向き' : '上向き'} ${bytes} B` };
};

const t = await openSim(process.argv[2]);
const { sim, M } = t;

// ── 1. 起動: MMU が入る所 ──
let con = '';
while (!con.includes('@')) { t.run(100_000); con += t.takeConsole(); }
const tPrompt = t.clockNow();
sim.sendStr('rkunix\r');
let prev = null, sr0 = null, first = {};
t.run(40_000_000, (s, T) => {
  if (prev && s.wr && !prev.wr) {
    if (s.addr_p === SR0 && (s.data & 1) && !sr0) sr0 = { T, pc: s.pc, data: s.data };
    const r = regName(s.addr_p);
    if (r && first[r] === undefined) first[r] = { T, data: s.data };
  }
  if (sr0 && T > sr0.T + 2000) return false;
  prev = s; return undefined;
});
console.log(`'@' までに ${tPrompt} クロック以内。SR0 に ${oct(sr0.data)} を書いて MMU が入る: リセットから ${sr0.T} クロック、pc ${oct(sr0.pc)}`);
console.log('MMU が入る前に書かれたレジスタ:', Object.entries(first).filter(([, v]) => v.T < sr0.T).map(([k, v]) => `${k}=${oct(v.data)}`).join(' '));

// ── 2. プロンプトでの表 ──
M._sim_set_ring_tick_mask(3);
let r = sim.runTo('login:');
if (r.timeout) throw new Error('login: まで起きなかった');
sim.sendLine('root\r');
t.run(300_000);
const table = (title) => {
  const m = sim.mmu();
  console.log(`\n${title}  (PSW ${oct(M._get_psw())})`);
  console.log('  #  K PAR  K PDR   物理の底   中身                         U PAR  U PDR   物理の底   中身');
  for (let i = 0; i < 8; i++) {
    const k = m.kernel[i], u = m.user[i];
    const uphys = M._sim_virt_to_phys(USER, i << 13) >>> 0;       // PAR を別の道 (public にした線) から読んだ値
    const viaWire = uphys === 0xFFFFFFFF ? '(RAM の外)' : oct(uphys >>> 6, 4);
    console.log(`  ${i}  ${oct(k.par, 4)}  ${oct(k.pdr)}  ${oct(k.par << 6, 7)}  ${pdr(k.pdr).text.padEnd(26)}  ${oct(u.par, 4)}  ${oct(u.pdr)}  ${oct(u.par << 6, 7)}  ${pdr(u.pdr).text.padEnd(22)} 線から読んだ PAR ${viaWire}`);
  }
  return m;
};
const m0 = table('プロンプトで止まっている時 (動いていたのは sh)');

// 計算の例: カーネルの 141776 と、ユーザーの 001144
const xlate = (mode, va, par) => {
  const page = va >> 13, off = va & 0o17777, pa = (par << 6) + off;
  console.log(`  ${mode} の仮想 ${oct(va)}: ページ ${page}、ページの中 ${oct(off, 5)}、PAR ${oct(par, 4)} × 0100 = ${oct(par << 6, 7)}、物理 ${oct(pa, 7)}`);
  return pa;
};
console.log('\n計算の例');
xlate('カーネル', 0o141776, m0.kernel[6].par);
xlate('カーネル', 0o177566, m0.kernel[7].par);
xlate('ユーザー', 0o001144, m0.user[0].par);
xlate('ユーザー', 0o177510, m0.user[7].par);

// ── 3. echo hi の間 ──
for (const ch of 'echo hi') { sim.sendKey(ch.charCodeAt(0)); t.run(60_000); }
t.takeConsole();
sim.sendKey(13);
const T0 = t.clockNow();
const writes = {}, seq = [], aborts = [], examples = [];
let prevMode = { mfpi: 0, mtpi: 0 }, lastUserFetch = null, bursts = [], burst = null, done = false, outAt = null;
prev = null;
t.run(3_000_000, (s, Tabs) => {
  const T = Tabs - T0;
  if (prev) {
    if (s.wr && !prev.wr) {
      const name = regName(s.addr_p);
      if (name) {
        writes[name] = (writes[name] ?? 0) + 1;
        if (!burst || T - burst.end > 2000) { burst = { T, end: T, n: 0, regs: {} }; bursts.push(burst); }
        burst.end = T; burst.n++; burst.regs[name] = oct(s.data);
      }
    }
    if (s.uipar0 !== prev.uipar0 || s.kisa6 !== prev.kisa6) seq.push({ T, uipar0: s.uipar0, kisa6: s.kisa6, cm: s.cm });
    if (s.abort && !prev.abort) aborts.push({ T, pc: s.pc, cm: s.cm });
    if (s.cm === USER && prev.cm === KERNEL) {
      if ((s.isn & 0o177700) === 0o006500) prevMode.mfpi++;
      if ((s.isn & 0o177700) === 0o006600) prevMode.mtpi++;
    }
    // 同じ仮想番地 0 の命令の取り出しが、プロセスごとにどの物理番地になるか
    if (s.rd && !prev.rd && s.istate === F1 && s.cm === USER && s.addr_v < 0o20000) {
      const key = s.uipar0;
      if (!examples.find((e) => e.uipar0 === key)) examples.push({ T, uipar0: key, kisa6: s.kisa6, va: s.addr_v, pa: s.addr_p });
    }
    if (examples.length && !examples.find((e) => e.mfpiT) && s.cm === USER && prev.cm === KERNEL && (s.isn & 0o177700) === 0o006500) {
      examples[0].mfpiT = T;
    }
  }
  prev = s;
  return undefined;
});
console.log(`\necho hi (Enter から 300 万クロック。端末の出力 ${JSON.stringify(t.takeConsole())})`);
console.log('PAR・PDR のレジスタへの書き込みの回数:', JSON.stringify(writes));
console.log(`書き込みのまとまり (間が 2000 クロック以内) ${bursts.length} 個`);
const sizes = {};
for (const b of bursts) sizes[b.n] = (sizes[b.n] ?? 0) + 1;
console.log('  まとまりの大きさ (回数: 個数):', JSON.stringify(sizes));
const showBurst = (b) => console.log(`  T=${String(b.T).padStart(7)}〜${String(b.end).padStart(7)}  ${String(b.n).padStart(3)} 回  ` +
  ['UISA0', 'UISA1', 'UISA7', 'UISD0', 'UISD1', 'UISD7', 'KISA6'].filter((k) => b.regs[k] !== undefined).map((k) => `${k}=${b.regs[k]}`).join(' '));
for (const b of bursts.slice(0, 7)) showBurst(b);
console.log('  …');
for (const b of bursts.filter((x) => x.n > 100 || x.regs.UISA0 === '002003' || x.regs.KISA6 === '001270').slice(0, 6)) showBurst(b);
// KISA6 の値ごとに、最初に出たクロックと、その値でいたクロック数
const stay = new Map();
for (let i = 0; i < seq.length; i++) {
  const e = seq[i], next = seq[i + 1]?.T ?? 3_000_000;
  const k = oct(e.kisa6, 4);
  if (!stay.has(k)) stay.set(k, { first: e.T, clocks: 0 });
  stay.get(k).clocks += next - e.T;
}
console.log(`UISA0 か KISA6 が変わった回数: ${seq.length}`);
console.log('KISA6 の値ごと (最初のクロック・その値でいたクロック数):', [...stay].map(([k, v]) => `${k}: T=${v.first}, ${v.clocks}`).join(' / '));
const kChanges = seq.filter((e, i) => i === 0 || e.kisa6 !== seq[i - 1].kisa6);
console.log(`KISA6 が変わった回数: ${kChanges.length}`);
console.log('fork の間の UISA0 (最初の 8 つ):', seq.filter((e) => e.T > 107000 && e.T < 229000).slice(0, 8).map((e) => `${e.T}:${oct(e.uipar0, 4)}`).join(' '));
const win = seq.filter((e) => e.T > 107000 && e.T < 229000 && e.uipar0 !== 0o1343);
console.log(`fork の間に UISA0 が指した先: ${oct(win[0].uipar0, 4)}〜${oct(win[win.length - 1].uipar0, 4)} の ${win.length} 個`);
console.log('MMU の abort (ベクタ 250):', aborts.length, aborts.slice(0, 5).map((a) => `T=${a.T} pc ${oct(a.pc)} cm ${a.cm}`).join(' / '));
console.log('前のモードの番地で読み書きした回数:', JSON.stringify(prevMode));
console.log('ユーザーの命令の取り出しの例 (UISA0 ごとに最初の 1 つ):');
for (const e of examples) console.log(`  T=${String(e.T).padStart(7)}  UISA0 ${oct(e.uipar0, 4)}  KISA6 ${oct(e.kisa6, 4)}  仮想 ${oct(e.va)} → 物理 ${oct(e.pa, 7)}`);
table('echo hi の後、プロンプトで止まっている時');
