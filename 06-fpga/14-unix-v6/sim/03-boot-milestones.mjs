// 03-boot-milestones.mjs : 14-3 の数を取る。リセットから login: までの区切りを、リセットからのクロック数で並べる
//
//   node 03-boot-milestones.mjs <soft-fpga の場所> [ディスク]
//
// ring を毎クロック 1 サンプルにして全部読み、バスの番地 (RK11・DL11・MMU・KW11 のレジスタ) への書き込みと
// PC・PSW から区切りを拾う。キーは @ が出た後、リセットから 100 万クロックめに "rkunix\r" をまとめて入れる。
// 同じ Wasm のモデルなら毎回同じ数になる。
import { openSim, oct } from './03-trace-lib.mjs';

const SEND_AT = 1_000_000;
const RKCS = 0o777404, RKWC = 0o777406, RKBA = 0o777410, RKDA = 0o777412;
const XBUF = 0o777566, RCSR = 0o777560, RBUF = 0o777562, SR0 = 0o777572, LKS = 0o777546;

const t = await openSim(process.argv[2], process.argv[3]);
t.init();
console.log(`disk md5 ${t.diskMd5}`);

const note = (s, what) => console.log(`T=${String(s.t).padStart(9)}  ${what}`);
const where = (s) => (s.psw >> 14) === 3 ? 'user'
  : (s.pc >= 0o173000 && s.pc < 0o174000) ? 'rom'
  : (s.pc >= 0o137000 && s.pc < 0o140000) ? 'boot-hi' : 'low';
const blockOf = (da) => ((da >> 5) * 2 + ((da >> 4) & 1)) * 12 + (da & 0o17);   // RKDA → ブロック番号

let prev = null, region = '', regionCount = 0, tx = '', kernelAt = null;
let rk = { n: 0, da: 0, wc: 0, ba: 0, busy: 0, blocks: [] };
const once = {};
const phase = { name: 'ブート ROM', fetch: 0, rk: 0, from: 0 };
const closePhase = (s, next) => {
  console.log(`      (${phase.name}: ${s.t - phase.from} クロック、命令 ${phase.fetch}、RK11 の読み書き ${phase.rk} 回)`);
  phase.name = next; phase.fetch = 0; phase.rk = 0; phase.from = s.t;
};
let userWrites = 0, userHigh = 0, sr0 = 0, intFirst = {};

const fn = (s) => {
  if (!prev) { prev = s; return; }
  const wr = s.wr && !(prev.wr && prev.addr_p === s.addr_p);
  const rd = s.rd && !(prev.rd && prev.addr_p === s.addr_p);
  if (s.istate === 1 && prev.istate !== 1) phase.fetch++;
  if (s.rk) rk.busy++;

  const r = where(s);
  if (r !== region) {
    if (regionCount < 5) note(s, `PC が ${r} へ (PC ${oct(s.pc)})`);
    if (r === 'low' && region === 'rom') closePhase(s, 'ブロック 0 のプログラム');
    if (r === 'low' && region === 'boot-hi') { kernelAt = s.t; closePhase(s, 'カーネル (ユーザーモードまで)'); }
    if (r === 'user' && !once.user) {
      once.user = 1; note(s, `最初のユーザーモード (PSW ${oct(s.psw)}、UISA0 ${oct(s.uipar0, 4)})`);
      closePhase(s, 'init から login: まで');
    }
    region = r; regionCount++;
  }
  if (wr) {
    if (s.addr_p === RKDA) rk.da = s.data;
    if (s.addr_p === RKWC) rk.wc = s.data;
    if (s.addr_p === RKBA) rk.ba = s.data;
    if (s.addr_p === RKCS && (s.data & 1)) {
      rk.n++; phase.rk++;
      const fn3 = (s.data >> 1) & 7, words = (0x10000 - rk.wc) & 0xFFFF;
      rk.blocks.push(blockOf(rk.da));
      if (rk.n <= 5 || rk.n === 117 || rk.n === 118) {
        note(s, `RK11 #${rk.n}: ${fn3 === 2 ? '読み' : fn3 === 1 ? '書き' : '機能 ' + fn3}、ブロック ${blockOf(rk.da)}、${words} 語 → 番地 ${oct(rk.ba)} (PC ${oct(s.pc)})`);
      }
    }
    if (s.addr_p === XBUF) {
      const ch = String.fromCharCode(s.data & 0x7f); tx += ch;
      if (!once['tx' + ch] && '@l '.includes(ch) || (ch === ' ' && tx.endsWith('login: '))) {
        once['tx' + ch] = 1; note(s, `コンソールへ ${JSON.stringify(ch)} (PC ${oct(s.pc)})`);
      }
    }
    if (s.addr_p === SR0 && sr0++ === 0) note(s, `MMU を入れる: SR0 ← ${oct(s.data)} (PC ${oct(s.pc)})`);
    if (s.addr_p === LKS && !once.lks) { once.lks = 1; note(s, `時計を許す: LKS ← ${oct(s.data, 3)} (PC ${oct(s.pc)})`); }
    if (s.addr_p === RCSR && !once.rcsr) { once.rcsr = 1; note(s, `キーの割り込みを許す: RCSR ← ${oct(s.data, 3)} (PC ${oct(s.pc)})`); }
    if (s.cm === 3 && (s.psw >> 14) === 0 && !once.user) { userWrites++; }
  }
  if (rd && s.addr_p === RBUF && !once.rbuf) { once.rbuf = 1; note(s, `最初のキーを読む (PC ${oct(s.pc)})`); }
  if (s.cm === 3 && (s.psw >> 14) === 0 && !once.buscm) {
    once.buscm = 1; note(s, `カーネルがユーザー空間を触る最初 (命令 ${oct(s.isn)}、PC ${oct(s.pc)})`);
  }
  if (s.int && !prev.int && !intFirst[s.vec]) { intFirst[s.vec] = 1; note(s, `最初の割り込みの要求: ベクタ ${oct(s.vec, 3)}`); }
  if (s.uipar0 > userHigh && !once.user) userHigh = s.uipar0;
  prev = s;
};

t.runTo('@', fn);
t.run(SEND_AT - prev.t - 1, fn, { chunk: 1000 });
note(prev, '"rkunix\\r" を入力の待ち行列へ');
t.send('rkunix\r');
t.runTo('login: ', fn);
closePhase(prev, '');

console.log(`console: ${JSON.stringify(tx)}`);
console.log(`RK11 の読み書き ${rk.n} 回 (ブロック 0 の 1 回、rkunix の読み込み ${rk.blocks.length && rk.blocks.filter((_, i) => i >= 1).length - (rk.n - 117)} 回、カーネルが動いてから ${rk.n - 117} 回)`);
console.log(`rk_state が 0 でないクロック ${rk.busy} (${(100 * rk.busy / prev.t).toFixed(1)}%)`);
console.log(`読んだブロック (最初の 12): ${rk.blocks.slice(0, 12).join(' ')}`);
const load = rk.blocks.slice(4, 117);          // 4 回めから: 間接ブロックと中身のブロックが交互
const indirect = load.filter((b) => b === rk.blocks[4]).length;
console.log(`rkunix の読み込み: 間接ブロック ${rk.blocks[4]} を ${indirect} 回、中身のブロック ${load.length - indirect} 個 (${(load.length - indirect) * 512} バイト)、最後 ${load.slice(-3).join(' ')}`);
console.log(`カーネルがユーザーモードの前にユーザー空間へ書いた回数 ${userWrites}、その間の UISA0 の最大 ${oct(userHigh, 4)}`);
console.log(`カーネルの入口 T=${kernelAt}、トラップで SR0 を書き直した回数 ${sr0 - 1}`);
