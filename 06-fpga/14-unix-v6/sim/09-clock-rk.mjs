// 09-clock-rk.mjs : 14-9 の数を取る。時計の割り込み (KW11、ベクタ 100) と RK11 の転送を数える
//
//   node 09-clock-rk.mjs <soft-fpga の場所>
//
// A. プロンプトで待っている間の 310 回の刻み: 間隔、ハンドラのクロックと命令、wait で止まっている割合
// B. sleep 5 が何クロック・何刻みか
// C. wc でソースを 1 本読む間の RK11 の転送を 1 回ずつ。RK seek を 0・4096・65536 クロックにして比べる
import { openSim, oct, ISTATE } from './07-trace-lib.mjs';

const F1 = 1, T1 = 19, O2 = 14, I1 = 23, SEEK0 = 23;
const RTT = 0o6, RTI = 0o2;
const RKCS = 0o777404, RKWC = 0o777406, RKBA = 0o777410, RKDA = 0o777412;
const median = (a) => [...a].sort((x, y) => x - y)[a.length >> 1];
const minmax = (a) => `最小 ${Math.min(...a)}・中央 ${median(a)}・最大 ${Math.max(...a)}`;

const t = await openSim(process.argv[2]);
const { sim, M } = t;
t.login();
const sym = await t.kernelSymbols();
t.run(300_000);

// ── A. 待っている間の刻み ──
{
  let prev = null, depth = 0, cur = null, lastRise = null, waitClocks = 0, total = 0, insns = 0, waitInsns = 0;
  const ticks = [], gaps = [];
  let riseT = null;
  t.run(3_100_000, (s, T) => {
    total++;
    if (s.istate === I1) waitClocks++;
    if (prev) {
      if (s.istate === F1 && prev.istate !== F1) { insns++; if (cur) cur.insns++; }
      if (s.isn === 1 && prev.isn !== 1) waitInsns++;
      if (s.bus_int && !prev.bus_int) { if (lastRise !== null) gaps.push(T - lastRise); lastRise = T; riseT = T; }
      if (s.istate === T1 && s.rd && !prev.rd) {
        depth++;
        if (s.addr_v === 0o100 && !cur) cur = { T, latency: T - riseT, from: s.pc, wasWait: prev.istate === I1 || s.isn === 1, insns: 0, depth, ipl: null };
      }
      if (prev.istate === O2 && s.istate === F1 && (s.isn === RTT || s.isn === RTI)) {
        if (cur && depth === cur.depth) { cur.clocks = T - cur.T; ticks.push(cur); cur = null; }
        depth--;
      }
    }
    prev = s; return undefined;
  });
  const n = ticks.length;
  console.log('A. プロンプトで待っている間');
  console.log(`  刻みの数 ${gaps.length + 1}、間隔 [クロック]: ${minmax(gaps)}`);
  console.log(`  割り込みの線が上がってからベクタ 100 を読むまで [クロック]: ${minmax(ticks.map((x) => x.latency))}`);
  console.log(`  割り込まれた所: ${[...new Set(ticks.map((x) => sym(x.from)))].join(' ')}`);
  console.log(`  ハンドラ (ベクタを読んでから rtt で戻るまで) [クロック]: ${minmax(ticks.map((x) => x.clocks))}、命令: ${minmax(ticks.map((x) => x.insns))}`);
  const long = ticks.map((x, i) => [i, x]).filter(([, x]) => x.clocks > 2 * median(ticks.map((y) => y.clocks)));
  console.log(`  長いハンドラ (中央の 2 倍より長い) ${long.length} 回: ${long.map(([i, x]) => `#${i} ${x.clocks} clk ${x.insns} 命令`).join(' / ')}`);
  console.log(`  長いハンドラの間隔 [刻み]: ${long.slice(1).map(([i], k) => i - long[k][0]).join(' ')}`);
  const sumH = ticks.reduce((a, x) => a + x.clocks, 0);
  console.log(`  ${total} クロックのうち: wait で止まっている ${waitClocks} (${(100 * waitClocks / total).toFixed(1)}%)、時計のハンドラ ${sumH} (${(100 * sumH / total).toFixed(1)}%)、命令 ${insns} (うち wait 命令 ${waitInsns} 回)`);
}

// ── B. sleep 5 ──
{
  for (const ch of 'sleep 5') { sim.sendKey(ch.charCodeAt(0)); t.run(60_000); }
  t.takeConsole(); sim.sendKey(13);
  let prev = null, ticksSeen = 0, done = null, call = null;
  const T0 = t.clockNow();
  t.run(6_000_000, (s, T) => {
    if (prev && s.istate === T1 && s.rd && !prev.rd && s.addr_v === 0o100) ticksSeen++;
    // sleep のシステムコール (sys 35 = 104443) の入口と、同じプロセスがユーザーモードへ戻る所
    if (prev && s.trapped && s.isn === 0o104443 && prev.cm === 3) call = { T, ticks: ticksSeen, kisa6: s.kisa6 };
    if (prev && call && !call.end && s.cm === 3 && prev.cm === 0 && s.isn === RTT && s.kisa6 === call.kisa6) { call.end = T; call.endTicks = ticksSeen; }
    if (prev && s.wr && !prev.wr && s.addr_p === 0o777566 && (s.data & 0o177) === 0o43) { done = { T: T - T0, ticks: ticksSeen }; return false; }
    prev = s; return undefined;
  });
  console.log(`B. sleep 5: Enter から次の '#' まで ${done.T} クロック、その間の刻み ${done.ticks} 回 (60 で割ると ${(done.ticks / 60).toFixed(2)} 秒)`);
  console.log(`   そのうち sleep のシステムコールの中: ${call.end - call.T} クロック、刻み ${call.endTicks - call.ticks} 回 (60 で割ると ${((call.endTicks - call.ticks) / 60).toFixed(2)} 秒)`);
  t.run(300_000);
}

// ── C. RK11 の転送 ──
const rkRun = (line, delay) => {
  M._sim_set_rk_delay(delay);
  for (const ch of line) { sim.sendKey(ch.charCodeAt(0)); t.run(60_000); }
  t.takeConsole(); sim.sendKey(13);
  const T0 = t.clockNow();
  const xfers = [];
  let prev = null, reg = {}, cur = null, promptT = null, insns = 0, ticksSeen = 0;
  t.run(60_000_000, (s, Tabs) => {
    const T = Tabs - T0;
    if (prev) {
      if (s.istate === F1 && prev.istate !== F1) { insns++; if (cur && !cur.vecT) cur.insns++; }
      if (s.wr && !prev.wr) {
        if (s.addr_p === RKDA) { reg.da = s.data; reg.daT = T; }
        if (s.addr_p === RKBA) { reg.ba = s.data; reg.baT = T; }
        if (s.addr_p === RKWC) { reg.wc = s.data; reg.wcT = T; }
        if (s.addr_p === RKCS && (s.data & 1)) {
          const da = reg.da ?? 0, sect = da & 0o17, surf = (da >> 4) & 1, cyl = (da >> 5) & 0o377;
          cur = { T, cs: s.data, func: (s.data >> 1) & 7, words: (0x10000 - (reg.wc ?? 0)) & 0xFFFF, ba: reg.ba,
            block: (cyl * 2 + surf) * 12 + sect, da, wcRaw: reg.wc, setup: [reg.daT - T, reg.baT - T, reg.wcT - T], phases: [], busy: 0, seek: 0, word: 0, insns: 0, from: sym(s.pc), waited: 0 };
          xfers.push(cur);
        }
        if (s.addr_p === 0o777566 && (s.data & 0o177) === 0o43 && T > 1000) promptT = T;
      }
      if (cur && !cur.endT) {
        if (s.rk !== 0) { cur.busy++; if (s.rk === SEEK0) cur.seek++; if (s.rk === 13 || s.rk === 14) cur.word++; }
        if (s.rk === 0 && prev.rk !== 0) cur.endT = T;
        if (s.rk !== prev.rk) cur.phases.push([T - cur.T, s.rk]);
        if (s.bus_int && !prev.bus_int && s.int_vec === 0o220 && cur.intT === undefined) cur.intT = T;
      }
      if (s.istate === T1 && s.rd && !prev.rd) {
        if (s.addr_v === 0o220 && cur && !cur.vecT) cur.vecT = T;
        if (s.addr_v === 0o100) ticksSeen++;
      }
    }
    prev = s;
    return promptT !== null && T > promptT + 30_000 ? false : undefined;
  });
  console.log(`\nC. ${JSON.stringify(line)}  RK seek ${delay} クロック  出力 ${JSON.stringify(t.takeConsole().trim())}`);
  console.log(`  Enter から次の '#' まで ${promptT} クロック (刻み ${ticksSeen} 回)。転送 ${xfers.length} 回`);
  console.log('     #  T(GO)    RKCS    働き  語数   RKDA    ブロック  RKBA     動いていたclk  うち待ち  うち語の転送  GO→ベクタ220  その間の命令  呼んだ所');
  xfers.forEach((x, i) => {
    if (i < 6 || i === xfers.length - 1) console.log(`  ${String(i + 1).padStart(4)}  ${String(x.T).padStart(7)}  ${oct(x.cs)}  ${x.func === 2 ? '読み' : x.func === 1 ? '書き' : 'f' + x.func}  ${String(x.words).padStart(4)}  ${oct(x.da)}  ${String(x.block).padStart(6)}  ${oct(x.ba ?? 0)}  ${String(x.busy).padStart(10)}  ${String(x.seek).padStart(8)}  ${String(x.word).padStart(10)}  ${String((x.vecT ?? NaN) - x.T).padStart(10)}  ${String(x.insns).padStart(8)}  ${x.from}`);
    else if (i === 6) console.log('     …');
  });
  const rd = xfers.filter((x) => x.func === 2 && x.words === 256 && x.vecT);
  if (rd.length) {
    console.log(`  256 語の読み ${rd.length} 回: 動いていたクロック ${minmax(rd.map((x) => x.busy))}、GO からベクタ 220 まで ${minmax(rd.map((x) => x.vecT - x.T))}、その間に CPU が進めた命令 ${minmax(rd.map((x) => x.insns))}`);
    console.log(`  1 語あたり ${(median(rd.map((x) => x.word)) / 256).toFixed(2)} クロック (語の転送の状態にいたクロック ÷ 256)`);
  }
  if (xfers[0]) {
    // 最初の転送の中身: 状態が変わったクロック (13 と 14 の行き来は最初と最後だけ)
    const x = xfers[0], ph = x.phases.filter(([, st], i, a) => !((st === 13 || st === 14) && i > 0 && (a[i - 1][1] === 13 || a[i - 1][1] === 14) && i + 1 < a.length && (a[i + 1][1] === 13 || a[i + 1][1] === 14)));
    console.log(`  1 回目の転送の状態 (GO からのクロック:状態): ${ph.map(([T, st]) => `${T}:${st}`).join(' ')}`);
    console.log(`  1 回目: レジスタを書いたクロック (GO から) RKDA ${x.setup[0]}、RKBA ${x.setup[1]}、RKWC ${x.setup[2]} (値 ${oct(x.wcRaw)})`);
    console.log(`  1 回目: 割り込みの線が上がる GO+${x.intT - x.T}、ベクタ 220 を読む GO+${x.vecT - x.T}、状態が 0 に戻る GO+${x.endT - x.T}`);
  }
  const wr = xfers.filter((x) => x.func === 1);
  console.log(`  書きは ${wr.length} 回`);
  return { promptT, xfers };
};
rkRun('wc /usr/sys/ken/main.c', 0);
rkRun('wc /usr/sys/ken/main.c', 0);      // 2 回目: バッファに残っている分は転送しない
rkRun('wc /usr/sys/ken/slp.c', 4096);
rkRun('wc /usr/sys/ken/prf.c', 65536);
