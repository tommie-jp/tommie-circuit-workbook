// 11-setd-trap.mjs : 14-11 の数を取る。C のプログラムの最初の命令 SETD (170011) のトラップを、
// ls (捕まえていない) と units (SIGINS を捕まえている) で追う
//
//   node 11-setd-trap.mjs <soft-fpga の場所>
//
// T は、SETD の命令語がバスに出たクロックを 0 として数えたクロック数。
import { openV6, arm, isFetch, settled, oct, KERNEL, USER } from './10-lib.mjs';

const OP_SETD = 0o170011;
const AOUT_HEADER = 16;
const VA_U_SIGNAL_INS = 0o140352;
const VA_FPTRAP = 0o7100;
const OP_FPTRAP = 0o005367;
const IDLE = 50_000;                     // units の前に空回しするクロック数

const { sim, readFile, v6fs, disk, sym, symName } = await openV6(process.argv[2]);
const mode = (x) => (x.cpu_cm === USER ? 'User  ' : 'Kernel');
const line = (T, x, what) =>
  console.log(`T=${String(T).padStart(6)}  ${oct(x.addr_v)}  ${mode(x)}  ${x.rd ? 'RD' : x.wr ? 'WR' : '  '}  ${oct(x.data)}  ${what}`);

// 1. 実行ファイルの最初の命令を数える -------------------------------------------------
const d = disk();
const word = (b, off) => b[off] | (b[off + 1] << 8);
const MAGIC = new Set([0o407, 0o410, 0o411]);
const tally = { crt0: [], fcrt0: [], other: [] };
for (const dir of ['/bin', '/usr/bin', '/etc']) {
  const dino = v6fs.v6ReadInode(d, v6fs.v6FindPath(d, dir));
  for (const e of v6fs.v6ListDir(d, dino)) {
    if (e.name === '.' || e.name === '..') continue;
    let b;
    try { b = readFile(`${dir}/${e.name}`, d); } catch { continue; }
    if (b.length < AOUT_HEADER + 8 || !MAGIC.has(word(b, 0))) continue;
    const at = (va) => word(b, AOUT_HEADER + va);
    if (at(0) === OP_SETD) tally.crt0.push(e.name);
    else if (at(0) === 0o104460 && at(2) === 4 && at(6) === OP_SETD) tally.fcrt0.push(e.name);
    else tally.other.push(e.name);
  }
}
const total = tally.crt0.length + tally.fcrt0.length + tally.other.length;
console.log(`a.out ${total} files in /bin /usr/bin /etc: setd at 0 = ${tally.crt0.length}, sys signal;4;fptrap + setd at 6 = ${tally.fcrt0.length}, other = ${tally.other.length}`);
console.log(`  fcrt0: ${tally.fcrt0.join(' ')}`);
console.log(`  other: ${tally.other.join(' ')}`);
const ls = readFile('/bin/ls', d);
const dump = (off) => Array.from({ length: 8 }, (_, k) => oct(word(ls, off + 2 * k))).join(' ');
console.log(`/bin/ls  0000000 ${dump(0)}`);
console.log(`/bin/ls  0000020 ${dump(16)}`);
console.log(`/bin/cat first insn ${oct(word(readFile('/bin/cat', d), AOUT_HEADER))}`);

// 2. ls : 捕まえていない ----------------------------------------------------------------
console.log('\n== ls /usr/sys (SIGINS を捕まえていない) ==');
arm(sim, 0, OP_SETD, 1600);
sim.sendLine('ls /usr/sys\r', null);
if (!sim.runUntilTrigger({ maxCycles: 300_000_000 })) throw new Error('SETD のフェッチで止まらない');
{
  const raw = sim.readRing(sim.ringSize);
  const i0 = raw.findIndex((x) => isFetch(x) && x.cpu_cm === USER && x.addr_v === 0 && x.data === OP_SETD);
  const iBack = raw.findIndex((x, i) => i > i0 + 100 && isFetch(x) && x.cpu_cm === USER);
  const rows = settled(raw.slice(i0));
  console.log(`ring ${raw.length} samples, post ${raw.length - i0}, user SP at T=0 ${oct(raw[i0].sp)} PS ${oct(raw[i0].psw)}`);
  const want = [
    [(x) => x.i === 0 || (x.addr_v === 0 && isFetch(x) && x.cpu_cm === USER), 'fetch SETD'],
    [(x) => x.rd && x.cpu_cm === KERNEL && x.addr_p === 0o10, 'vector PC'],
    [(x) => x.rd && x.cpu_cm === KERNEL && x.addr_p === 0o12, 'vector PS'],
    [(x) => x.wr && x.addr_v === 0o141776, 'push old PS'],
    [(x) => x.wr && x.addr_v === 0o141774, 'push old PC'],
    [(x) => isFetch(x) && x.cpu_cm === KERNEL, 'first kernel fetch'],
    [(x) => isFetch(x) && x.cpu_cm === KERNEL && symName(x.addr_v) === 'trap' && x.addr_v > 0o1000, 'enter trap() in C'],
    [(x) => x.rd && !isFetch(x) && x.cpu_cm === USER && x.addr_v === 0, 'fuiword re-reads user 0'],
    [(x) => isFetch(x) && x.cpu_cm === KERNEL && x.i > 638 && symName(x.addr_v) === 'trap' && x.addr_v > 0o1000, 'back in trap(): compare with 170011'],
    [(x) => isFetch(x) && x.cpu_cm === KERNEL && x.i > 738 && symName(x.addr_v) === 'trap' && x.addr_v > 0o1000, 'next fetch in trap() after the test'],
    [(x) => isFetch(x) && x.cpu_cm === KERNEL && symName(x.addr_v) === 'issig', 'enter issig'],
    [(x) => isFetch(x) && x.cpu_cm === KERNEL && symName(x.addr_v) === 'setpri', 'enter setpri'],
    [(x) => x.rd && x.cpu_cm === KERNEL && x.addr_v === VA_U_SIGNAL_INS, 'read u.u_signal[SIGINS]'],
    [(x) => isFetch(x) && x.cpu_cm === KERNEL && x.data === 0o000006, 'fetch rtt'],
    [(x) => x.rd && !isFetch(x) && x.addr_v === 0o141774 && x.i > 1000, 'pop PC'],
    [(x) => x.rd && !isFetch(x) && x.addr_v === 0o141776 && x.i > 1000, 'pop PS'],
  ];
  for (const [pred, what] of want) {
    const x = rows.find(pred);
    if (x) line(x.i, x, `${what}  (pc ${sym(x.pc)})`); else console.log(`  -- not found: ${what}`);
  }
  line(iBack - i0, raw[iBack], `back in user mode, SP ${oct(raw[iBack].sp)}`);
  const kf = settled(raw.slice(i0, iBack)).filter((x) => isFetch(x) && x.cpu_cm === KERNEL);
  const names = [...new Set(kf.map((x) => symName(x.addr_v)))];
  const intr = raw.slice(i0, iBack).some((x) => x.bus_int);
  console.log(`kernel: ${iBack - i0} clocks, ${kf.length} instructions, interrupt ${intr ? 'yes' : 'no'}`);
  console.log(`kernel routines: ${names.join(' ')}`);
  // 次の命令 (mov sp,r0) の長さ
  const iNext = raw.findIndex((x, i) => i > iBack + 1 && isFetch(x) && x.addr_v !== raw[iBack].addr_v);
  console.log(`next user insn ${oct(raw[iBack].data)} at ${oct(raw[iBack].addr_v)} takes ${iNext - iBack} clocks (next fetch at ${oct(raw[iNext].addr_v)})`);
  // 図のための Mode と TRAP の変わり目
  let prev = null; const edges = [];
  raw.slice(i0 - 20).forEach((x, k) => {
    const m = x.cpu_cm; if (prev !== null && m !== prev) edges.push(`${k - 20}:${m === USER ? 'U' : 'K'}`); prev = m;
  });
  console.log(`mode edges (T:mode): ${edges.join(' ')}`);
  const tr = []; prev = 0;
  raw.slice(i0 - 20).forEach((x, k) => { if (x.trapped !== prev) tr.push(`${k - 20}:${x.trapped}`); prev = x.trapped; });
  console.log(`trapped edges: ${tr.join(' ')}`);
}
sim.M._sim_clear_trigger();
{
  const r = sim.runTo('# ', { maxCycles: 300_000_000 });
  console.log(`ls finished: ${!r.timeout}, "Illegal instruction" ${r.out.includes('Illegal instruction') ? 'printed' : 'not printed'}`);
}

// 3. cat : SETD で始まらない --------------------------------------------------------------
arm(sim, 0, OP_SETD, 1600);
{
  const r = sim.sendLine('cat /etc/ttys\r');
  console.log(`\ncat /etc/ttys: finished ${!r.timeout}, trigger hit ${sim.M._sim_trigger_hit()}`);
}

// 4. units : SIGINS を捕まえている ----------------------------------------------------------
console.log('\n== units (fcrt0: SIGINS を fptrap で捕まえている) ==');
// 時計の割り込み (60 Hz) が間に入ると数が延びる。入ったら、前の空回し (第 2 引数) を変えてやり直す
{
  sim.step(Number(process.argv[3] ?? IDLE));
  arm(sim, VA_FPTRAP, OP_FPTRAP, 0);
  sim.sendLine('units\r', null);
  if (!sim.runUntilTrigger({ maxCycles: 300_000_000 })) throw new Error('fptrap の入口で止まらない');
  const sp = sim.gpr().sp;
  const top = [sim.peekVirt(USER, sp), sim.peekVirt(USER, sp + 2)];
  const before = sim.readRing(sim.ringSize);          // 発火まで
  sim.M._sim_clear_trigger();
  sim.step(600);                                      // 画面の Step 2 回ぶん
  const raw = before.concat(sim.readRing(600));
  const iT = raw.findIndex((x) => isFetch(x) && x.cpu_cm === USER && x.addr_v === VA_FPTRAP && x.data === OP_FPTRAP);
  let i0 = raw.findIndex((x) => isFetch(x) && x.cpu_cm === USER && x.addr_v === 6 && x.data === OP_SETD);
  if (i0 < 0) { console.log('SETD fetch is out of the ring (an interrupt stretched the trap)'); process.exit(2); }
  const intr = raw.slice(i0, iT).some((x) => x.bus_int);
  console.log(`SETD fetch -> fptrap entry ${iT - i0} clocks, interrupt ${intr ? 'yes' : 'no'}`);
  console.log(`stopped at fptrap: user SP ${oct(sp)}, (SP) ${oct(top[0])}, 2(SP) ${oct(top[1])}, user SP before the trap ${oct(raw[i0].sp)}`);
  const rows = settled(raw.slice(i0));
  const tT = iT - i0;
  const uSp = raw[iT].sp;
  const want = [
    [(x) => x.i === 0, 'fetch SETD at 6'],
    [(x) => x.rd && !isFetch(x) && x.cpu_cm === USER && x.addr_v === 6 && x.i < tT, 'fuiword re-reads user 6'],
    [(x) => x.rd && x.cpu_cm === KERNEL && x.addr_v === VA_U_SIGNAL_INS, 'read u.u_signal[SIGINS]'],
    [(x) => isFetch(x) && x.cpu_cm === KERNEL && symName(x.addr_v) === 'psignal', 'enter psignal'],
    [(x) => isFetch(x) && x.cpu_cm === KERNEL && symName(x.addr_v) === 'psig', 'enter psig'],
    [(x) => x.wr && x.cpu_cm === USER && x.addr_v === uSp + 2, 'suword old PS to user stack'],
    [(x) => x.wr && x.cpu_cm === USER && x.addr_v === uSp, 'suword old PC to user stack'],
    [(x) => x.wr && x.cpu_cm === KERNEL && x.addr_v === 0o141774 && x.data === VA_FPTRAP, 'rewrite saved PC to fptrap'],
    [(x) => isFetch(x) && x.cpu_cm === KERNEL && x.data === 0o000006 && x.i > 500, 'fetch rtt'],
    [(x) => isFetch(x) && x.cpu_cm === USER && x.addr_v === VA_FPTRAP, 'fetch fptrap (dec reenter)'],
    [(x) => x.rd && !isFetch(x) && x.cpu_cm === USER && x.addr_v === uSp && x.i > tT, 'fptrap reads the return address'],
    [(x) => x.rd && !isFetch(x) && x.cpu_cm === USER && x.addr_v === 6 && x.i > tT, 'fptrap re-reads 170011'],
    [(x) => isFetch(x) && x.cpu_cm === USER && x.data === 0o052767 && x.i > tT, 'fetch bis $m.ext,fpsr'],
    [(x) => isFetch(x) && x.cpu_cm === USER && x.data === 0o000002 && x.i > tT, 'fetch rti (user mode)'],
    [(x) => x.rd && !isFetch(x) && x.cpu_cm === USER && x.addr_v === uSp && x.i > tT + 400, 'rti pops PC'],
    [(x) => x.rd && !isFetch(x) && x.cpu_cm === USER && x.addr_v === uSp + 2 && x.i > tT + 400, 'rti pops PS'],
  ];
  for (const [pred, what] of want) {
    const x = rows.find(pred);
    if (x) console.log(`${String(x.i - tT).padStart(6)} |` + ' ' + `T=${String(x.i).padStart(6)}  ${oct(x.addr_v)}  ${mode(x)}  ${x.rd ? 'RD' : 'WR'}  ${oct(x.data)}  ${what}  (pc ${x.cpu_cm === KERNEL ? sym(x.pc) : oct(x.pc)})`);
    else console.log(`  -- not found: ${what}`);
  }
  const iRti = rows.findIndex((x) => isFetch(x) && x.cpu_cm === USER && x.data === 0o000002 && x.i > tT);
  const next = rows.slice(iRti + 1).find((x) => isFetch(x));
  const first = raw.findIndex((x, i) => i > i0 + rows[iRti].i && isFetch(x) && x.addr_v === next.addr_v) - i0;
  console.log(`after rti: fetch at ${oct(next.addr_v)} ${oct(next.data)} T=${first} (${first - tT} after the fptrap entry), SP ${oct(next.sp)}`);
  const uf = settled(raw.slice(iT, i0 + first)).filter((x) => isFetch(x));
  const kf = settled(raw.slice(i0, iT)).filter((x) => isFetch(x) && x.cpu_cm === KERNEL);
  console.log(`kernel: ${kf.length} instructions in ${tT} clocks; fptrap: ${uf.length} instructions in ${first - tT} clocks; SETD fetch -> back at 10: ${first} clocks`);
}
{
  const r = sim.runTo('you have:', { maxCycles: 900_000_000 });
  console.log(`units asks "you have:": ${!r.timeout}`);
}
