// 07-syscall.mjs : 14-7 の数を取る。シェルで 1 行打ち、その間のシステムコールを 1 つずつ数える
//
//   node 07-syscall.mjs <soft-fpga の場所> [打つ行 (既定は echo hi)]
//
// ユーザーモードで trap 命令 (1044xx) がトラップに入ったクロックから、rtt でユーザーモードへ
// 戻るクロックまでを 1 回のシステムコールとして、クロック・命令・バスの読み書きを数える。
// 最後に、端末への write を 1 つ選び、入口と出口を 1 クロックずつ出す。
import { openSim, oct, ISTATE } from './07-trace-lib.mjs';

const NAMES = { 0: 'indir', 1: 'exit', 2: 'fork', 3: 'read', 4: 'write', 5: 'open', 6: 'close', 7: 'wait', 8: 'creat',
  9: 'link', 10: 'unlink', 11: 'exec', 12: 'chdir', 13: 'time', 14: 'mknod', 15: 'chmod', 16: 'chown', 17: 'break',
  18: 'stat', 19: 'seek', 20: 'getpid', 21: 'mount', 22: 'umount', 23: 'setuid', 24: 'getuid', 25: 'stime',
  26: 'ptrace', 28: 'fstat', 30: 'smdate', 31: 'stty', 32: 'gtty', 34: 'nice', 35: 'sleep', 36: 'sync', 37: 'kill',
  38: 'switch', 41: 'dup', 42: 'pipe', 43: 'times', 44: 'profil', 46: 'setgid', 47: 'getgid', 48: 'signal' };
const RTT = 0o000006, RTI = 0o000002, F1 = 1, T1 = 19;
const USER = 3, KERNEL = 0;
const isTrapInsn = (isn) => (isn & 0o177400) === 0o104400;

const t = await openSim(process.argv[2]);
const line = process.argv[3] ?? 'echo hi';
t.login();
const sym = await t.kernelSymbols();
t.run(300_000);                                   // プロンプトの後を落ち着かせる
for (const ch of line) { t.sim.sendKey(ch.charCodeAt(0)); t.run(60_000); }
t.takeConsole();
t.sim.sendKey(13);                                // Enter。ここを T = 0 にする

const T0 = t.clockNow();
const calls = [];
const keep = [];                                  // 選んだ write の入口と出口のサンプル
let cur = null, prev = null;
const total = { user: 0, kernel: 0, userInsns: 0, kernelInsns: 0 };
let window = [];                                  // 直近 16 クロック (入口の前を残す)
const xbuf = 0o777566;

t.run(40_000_000, (s, Tabs) => {
  const T = Tabs - T0;
  s.T = T;
  window.push(s); if (window.length > 16) window.shift();
  if (prev) {
    if (s.cm === USER && (s.isn & 0o177000) !== 0o006000) { total.user++; if (s.istate === F1 && prev.istate !== F1) total.userInsns++; }
    else { total.kernel++; if (s.istate === F1 && prev.istate !== F1) total.kernelInsns++; }
    if (s.trapped && isTrapInsn(s.isn) && prev.cm === USER) {
      // word4 の上 8 ビットは ring の読み手 (ライブラリ) が落としているので、indir の中身は後で peek で読む
      const n = s.isn & 0o377;
      cur = { T, n, name: NAMES[n] ?? `sys ${n}`, pc: s.pc, clocks: 0, insns: 0, rd: 0, wr: 0, io: 0, xbuf: 0,
        prevMode: 0, vecs: [], chain: [], xbufT: [], vecT: [], kisa6: s.kisa6, uipar0: s.uipar0, r0: s.r0, pre: window.slice(), post: [], sp: s.sp };
      if (n === 0) {                              // indir: sys の次の語が、本当の sys 命令の番地
        const at = t.sim.peekVirt(USER, (s.pc) & 0xFFFF);
        const real = at >= 0 ? t.sim.peekVirt(USER, at) : -1;
        if (real >= 0 && isTrapInsn(real)) { cur.name = `${NAMES[real & 0o377] ?? '?'} (indir)`; cur.args = [1, 2].map((k) => t.sim.peekVirt(USER, at + 2 * k)); cur.real = real & 0o377; }
      }
    }
    if (cur) {
      cur.clocks++;
      if (cur.clocks <= 12000) cur.post.push(s);
      if (s.istate === F1 && prev.istate !== F1) cur.insns++;
      if (s.rd && !prev.rd) cur.rd++;
      if (s.wr && !prev.wr) { cur.wr++; if (s.addr_p === xbuf) { cur.xbuf++; cur.xbufT.push(`${T - cur.T}:${oct(s.data, 3)}`); } }
      if (s.istate === F1 && s.rd && !prev.rd && s.cm === KERNEL) {
        const name = sym.entry(s.addr_v);
        if (name) cur.chain.push(`${T - cur.T}:${name}`);
      }
      if ((s.rd && !prev.rd || s.wr && !prev.wr) && s.addr_p >= 0o760000) cur.io++;
      if (s.cm === USER && prev.cm === KERNEL && (s.isn & 0o177000) === 0o006000) cur.prevMode++;
      if (s.istate === T1 && s.rd && !prev.rd && cur.clocks > 12) { cur.vecs.push(s.addr_v); cur.vecT.push(`${T - cur.T}:${oct(s.addr_v, 3)}`); }
      const back = s.cm === USER && prev.cm === KERNEL && (s.isn === RTT || s.isn === RTI);
      if (back) {
        cur.end = T; cur.ret = s.pc; cur.r0out = s.r0; cur.carry = s.psw & 1;
        cur.switched = s.kisa6 !== cur.kisa6;
        cur.tail = window.slice();
        calls.push(cur); cur = null;
      }
    }
  }
  // 終わり: 次のプロンプトの後の read が端末を待って 10 万クロック
  if (cur && cur.real === 3 && calls.length > 10 && cur.clocks > 100_000) return false;
  prev = s;
  return undefined;
});

console.log(`line ${JSON.stringify(line)}  console ${JSON.stringify(t.takeConsole())}`);
console.log('    T[clk]  call             user pc  clocks   insns     rd     wr  io  prevmode  other vectors          note');
for (const c of calls) {
  const vec = {};
  for (const v of c.vecs) vec[oct(v, 3)] = (vec[oct(v, 3)] ?? 0) + 1;
  console.log(`${String(c.T).padStart(10)}  ${c.name.padEnd(15)}  ${oct(c.pc)}  ${String(c.clocks).padStart(7)} ${String(c.insns).padStart(7)} ` +
    `${String(c.rd).padStart(6)} ${String(c.wr).padStart(6)} ${String(c.io).padStart(3)} ${String(c.prevMode).padStart(8)}  ${JSON.stringify(vec).padEnd(22)} ` +
    `${c.switched ? 'KISA6 changed ' : ''}${c.xbuf ? `XBUF x${c.xbuf} ` : ''}r0 ${oct(c.r0)}->${oct(c.r0out)} C=${c.carry}` +
    (c.args ? ` args ${c.args.map((a) => oct(a)).join(' ')}` : ''));
}

console.log(`Enter から次の read が待ちに入って 10 万クロックまで: ${JSON.stringify(total)}`);

// 端末への write のうち、途中にほかの割り込みが入らなかった最初の 1 つ
const w = calls.find((c) => (c.real ?? c.n) === 4 && c.xbuf > 0 && c.vecs.length === 0) ?? calls.find((c) => (c.real ?? c.n) === 4);
if (w) {
  const show = (s, T) => console.log(`${String(T).padStart(6)}  ${(ISTATE[s.istate] ?? s.istate).padEnd(3)} cm ${s.cm} psw ${oct(s.psw)} pc ${oct(s.pc)} isn ${oct(s.isn)} ` +
    `va ${oct(s.addr_v)} pa ${oct(s.addr_p, 7)} ${s.rd ? 'R' : s.wr ? 'W' : ' '} ${oct(s.data)} sp ${oct(s.sp)}${s.trapped ? ' TRAP' : ''}${s.cm === 0 ? '  ' + sym(s.pc) : ''}`);
  console.log(`\nwrite at T=${w.T}: entry (T is relative to the trap sample)`);
  for (const s of w.pre.slice(-9)) show(s, s.T - w.T);
  for (const s of w.post.slice(1, 20)) show(s, s.T - w.T);
  console.log('exit');
  for (const s of w.tail.slice(-14)) show(s, s.T - w.T);
  console.log('kernel function entries:', w.chain.join(' '));
  console.log('XBUF writes:', w.xbufT.join(' '), ' other vectors (T:vector):', w.vecT.join(' '));
  // mfpi / mtpi で cm が 3 になるクロック
  const blips = w.post.filter((s, i) => i > 4 && s.cm === USER && w.post[i - 1].cm === KERNEL).map((s) => `${s.T - w.T}:${oct(s.isn)}`);
  console.log('previous-mode accesses (T:insn):', blips.join(' '));
}
