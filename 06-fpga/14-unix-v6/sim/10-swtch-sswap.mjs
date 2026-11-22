// 10-swtch-sswap.mjs : 14-10 の数を取る。swtch() の SSWAP の枝 (aretu(u.u_ssav)) をトリガーで止め、
// aretu の前後の SP・R5 とスタックの鎖、cret の読み、戻り先を並べる
//
//   node 10-swtch-sswap.mjs <soft-fpga の場所> [--trace]
//
// 番地は、ヘッドレスのモデルが埋め込んだディスクの /rkunix の物 (swtch = 015562)。
// T は、016000 番地の bicb $10,1(r2) (p_flag から SSWAP を消す命令) のフェッチを 0 として数えたクロック数。
import { openV6, arm, isFetch, settled, oct, KERNEL, TRIG_PC_DATA } from './10-lib.mjs';

const VA_SWTCH = 0o15562;
const VA_SSWAP_CLEAR = 0o16000;
const OP_SSWAP_CLEAR = 0o142762;
const VA_AFTER_ARETU = 0o16016;
const VA_FORK_AFTER_NEWPROC = 0o35004;
const OP_FORK_AFTER_NEWPROC = 0o005700;
const VA_U_RSAV = 0o140000;
const VA_U_SSAV = 0o140336;
const SEEK_DELAY = 4096;
const POST = 500;
const TRACE = process.argv.includes('--trace');   // 付けると、バスサイクルを全部出す
const PROGRAM = 'main(){ int i; sbrk(16000); for(i=0;i<3;i++) fork(); sleep(4); }';

const { sim, sym, symName } = await openV6(process.argv[2]);
const peek = (va) => sim.peekVirt(KERNEL, va);

// メモリが足りなくなるまで fork するプログラムを作る (RAM は 128 KB)
sim.sendLine('cat >swp.c\r', null); sim.step(2_000_000);
sim.sendLine(PROGRAM + '\r', null); sim.step(2_000_000);
sim.sendLine('\x04');
const cc = sim.sendLine('cc swp.c\r');
console.log(`cc swp.c: ${cc.timeout ? 'timeout' : 'done'} (${cc.cycles} clocks)`);
console.log(`swtch at ${oct(VA_SWTCH)}: ${oct(peek(VA_SWTCH))}; insn at ${oct(VA_SSWAP_CLEAR)}: ${oct(peek(VA_SSWAP_CLEAR))}`);

function runToSswap(seek, post) {
  const M = sim.M;
  M._sim_set_rk_delay(seek);
  arm(sim, VA_SSWAP_CLEAR, OP_SSWAP_CLEAR, post);
  sim.sendLine('a.out\r', null);
  if (!sim.runUntilTrigger()) throw new Error('SSWAP の枝で止まらない');
}

function chainFrom(r5) {
  const out = [];
  let fp = r5;
  for (let i = 0; i < 7 && fp >= 0o140000 && fp < 0o142000; i++) {
    const ret = peek(fp + 2);
    out.push(`R5 ${oct(fp)}  ret ${oct(ret)} ${sym(ret)}`);
    const next = peek(fp);
    if (next <= fp) break;
    fp = next;
  }
  return out;
}

function report(label) {
  const raw = sim.readRing(sim.ringSize);
  const i0 = raw.findIndex((x) => x.rd && x.addr_v === VA_SSWAP_CLEAR);
  const rows = settled(raw.slice(i0));
  const before = raw[i0];
  console.log(`\n== ${label} ==`);
  console.log(`post samples ${raw.length - i0}; KISA6 ${oct(before.kisa6, 4)}`);
  console.log(`u_rsav ${oct(peek(VA_U_RSAV))} ${oct(peek(VA_U_RSAV + 2))}   u_ssav ${oct(peek(VA_U_SSAV))} ${oct(peek(VA_U_SSAV + 2))}`);
  console.log(`before aretu: SP ${oct(before.sp)} R5 ${oct(before.r5)}`);
  for (const l of chainFrom(before.r5)) console.log(`  ${l}`);
  const after = rows.find((x) => x.rd && x.addr_v === VA_AFTER_ARETU);
  console.log(`after aretu (fetch at ${oct(VA_AFTER_ARETU)}): T=${after.i} SP ${oct(after.sp)} R5 ${oct(after.r5)}`);
  for (const l of chainFrom(after.r5)) console.log(`  ${l}`);
  let prevSp = before.sp, prevR5 = before.r5;
  const intr = [];
  for (const x of rows) {
    const fetch = isFetch(x);
    const spMoved = x.sp !== prevSp, r5Moved = x.r5 !== prevR5;
    const where = x.addr_v >= 0o140000 ? '' : ` ${sym(x.addr_v)}`;
    const stack = !fetch && (x.rd || x.wr) && x.addr_v >= 0o140000 && x.addr_v < 0o142000;
    if (x.i <= 240 && (TRACE || fetch || stack || spMoved || r5Moved)) {
      console.log(`T=${String(x.i).padStart(4)}  ${oct(x.addr_v)}  ${x.rd ? 'RD' : x.wr ? 'WR' : '--'}  ${oct(x.data)}  ${fetch ? 'fetch' : '     '}  SP ${oct(x.sp)}${spMoved ? '*' : ' '} R5 ${oct(x.r5)}${r5Moved ? '*' : ' '} R0 ${oct(x.r0)}${fetch ? where : ''}`);
    }
    prevSp = x.sp; prevR5 = x.r5;
  }
  raw.slice(i0).forEach((x, k) => { if (x.bus_int && (k === 0 || !raw[i0 + k - 1].bus_int)) intr.push(k); });
  const landing = raw.slice(i0).findIndex((x) => isFetch(x) && x.addr_v >= 0o20000);
  const land = raw[i0 + landing];
  console.log(`landing: T=${landing} ${oct(land.addr_v)} ${sym(land.addr_v)} R0 ${oct(land.r0)} SP ${oct(land.sp)} R5 ${oct(land.r5)}; interrupts at T=[${intr.join(',')}]`);
}

// 1. ディスクの待ちあり (4096 クロック)
runToSswap(SEEK_DELAY, POST);
report(`RK seek ${SEEK_DELAY} clocks`);
sim.M._sim_clear_trigger();
let r = sim.runTo('# ', { maxCycles: 900_000_000 });
console.log(`a.out finished: ${!r.timeout}`);

// 2. ディスクの待ちなし
runToSswap(0, POST);
report('RK seek off');
sim.M._sim_clear_trigger();
r = sim.runTo('# ', { maxCycles: 900_000_000 });
console.log(`a.out finished: ${!r.timeout}`);

// 3. 待ちありでもう一度止め、fork+46 のトリガーに付け替える
runToSswap(SEEK_DELAY, 0);
const ssav = [peek(VA_U_SSAV), peek(VA_U_SSAV + 2)];
sim.M._sim_clear_trigger();
sim.M._sim_set_trigger(TRIG_PC_DATA, ((OP_FORK_AFTER_NEWPROC << 16) | VA_FORK_AFTER_NEWPROC) >>> 0);
const hit = sim.runUntilTrigger({ maxCycles: 5_000_000, chunk: 1_000 });
const g = sim.gpr();
console.log(`\n== fork+46 trigger ==\nhit ${hit}: pc ${sym(sim.pc())} R0 ${oct(g.r0)} SP ${oct(g.sp)} R5 ${oct(g.r5)}; u_ssav was ${oct(ssav[0])} ${oct(ssav[1])}; (u_ssav R5) = ${oct(peek(ssav[1]))}`);
sim.M._sim_clear_trigger();
r = sim.runTo('# ', { maxCycles: 900_000_000 });
console.log(`a.out finished: ${!r.timeout}`);
