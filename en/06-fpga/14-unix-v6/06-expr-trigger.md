---
book: fpga
chapter: 14
id: 14-6
title: Expression trigger — stopping at the clock where an expression of signals holds
tier: 300
source: 自作 (式の構文解析と Wasm への変換・ページ・ハーネスは tommie-jp/soft-fpga、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。動いているのは UNIX 第 6 版で、Caldera International が 2002 年に出したライセンスで配られている。どれも題には写さない)
board: —
device: WEB
ja: 1967a51cf9b0ebe5b9322132a0b579d4fe88562a
---

# 14-6 Expression trigger — stopping at the clock where an expression of signals holds

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the browser and the PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by running the test Wasm model in 391e29d of soft-fpga and the same JavaScript the page uses (`js/trigger-expr.js`, `js/trigger-expr-compiler.js`) under Node 24 (2026-11-22, `sim/06-expr-trigger.mjs`).
> The disk was replaced with the one the public page serves (md5 `75669c34…`). The way expressions are evaluated was made the same as the page's Worker by reading its source.
> The browser screen was not opened today. It has not been run on a real FPGA board.

In 14-5 it stopped at the clock where two things, the address and the instruction word, matched. Even so, on the second run it stopped on the kernel's read that erases main memory. The condition you want to stop on spans several signals, such as "in user mode, on an instruction fetch, at address 6".

The Trigger of the public page has the kind `Expr`. Write an expression such as `VA == 06 && PSW >= 0o140000`, and it looks for the sample in which the expression holds on the signals in the ring (4-8) and stops. The Pong trigger of 12-10 was one signal and one condition. Here you can combine any number of signals.

In this exercise you do four things.

1. Learn how to write expressions and which signals can be used
2. Find the clock at which each of 14 expressions first holds between reset and `login:`
3. See `Mode == "USER"` hold inside the kernel, and rewrite it with `PSW`
4. Learn where the expression is evaluated, and count the offset of the stopping point and what is missed because of the sampling interval

## Where the expression is evaluated

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/06-expr-trigger.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Two kinds of trigger — the harness checks every clock, the Worker checks expressions in batches

rectangle "Page (UI)\nparses the expression and\nturns it into a small Wasm" as UI #E6F4EA
rectangle "Worker\nruns 4,095 clocks, then\npasses the new ring samples\nto the expression one by one" as W #E6F4EA
rectangle "Expression Wasm\n20 words of the current and\nprevious samples → 0 or 1" as EV #E3F2FD
rectangle "Harness in sim.wasm\nruns the CPU RTL 1 clock\nand writes 1 sample to the ring" as SIM #FFF8E1
rectangle "Trigger inside the harness\nPC Match, PC + Data, Fetch,\nI/O Page, TRAP, Bus Error" as HW #FFF8E1

UI --> W : Wasm bytes\n(63–106 bytes)
W --> SIM : run
SIM --> W : ring
W --> EV : samples
EV --> W : holds
SIM --> HW : every clock
HW --> SIM : takes Post samples\nthen stops
@enduml
```

</details>

- `PC Match` and `PC + Data`, used in 14-5, are checked by the harness every clock. From the matching clock it takes `Post` samples and stops exactly there
- Expressions are checked by the Worker. It runs the model 4,095 clocks, then passes the samples that went into the ring in that time to the expression, oldest first. Even if a sample holds, the model has already run to the end of that batch
- The ring holds 4,096 samples, so as long as each batch is at most 4,095 clocks, the sample that held always stays in the ring

## How to write an expression

```text
VA == 06 && PSW >= 0o140000
WR.rising && ADDR == 0o777566
(istate == "T0" || TRAP == 1) && !(Mode == "KERNEL")
```

| Element | How to write it |
| --- | --- |
| comparison | `signal == value`. Also `!=` `<` `>` `<=` `>=` (unsigned) |
| change | `signal.rising` (0 to 1), `signal.falling`, `signal.edge` (the value changed). Compared with the previous sample |
| combination | `&&`, `\|\|`, `!`, `( )` |
| numbers | `06` and `0o6` are octal, `0x1FF` is hexadecimal, a number not starting with 0 is decimal |
| strings | `"KERNEL"` `"USER"` for `Mode`, `"F1"` `"T0"` and so on for `istate`. Case does not matter |

Forget the leading 0 and the number is decimal. Writing `VA == 10` meaning address 10 (octal) waits for address 12 (octal).

The commonly used signals are these. Case does not matter in the names.

| Signal | Meaning |
| --- | --- |
| `VA`, `ADDR` | virtual bus address (16 bits), physical address (18 bits) |
| `Data`, `RD`, `WR` | bus data, read and write flags |
| `PC` | program counter. After an instruction is fetched it has moved to the next address |
| `PSW` | status word. The top 2 bits are the current mode |
| `Mode` | the mode **of the bus** ("Mode and PSW" below) |
| `istate`, `ISN` | CPU state (14-4) and instruction register |
| `R0`–`R5`, `SP` | registers |
| `TRAP`, `TBUS`, `NXM` | entered a trap, bus error trap, address with no main memory |
| `INT`, `VEC` | interrupt request and its vector |
| `RK` | RK11 state machine |
| `UIPAR0`, `KISA6`, `CTX` | where user page 0 points, where kernel page 6 points, flag that `UIPAR0` changed (14-8, 14-10) |

To stop at an instruction address, use `VA`, not `PC`. During the instruction fetch, `VA` is the address of that instruction and so is `PC`, but in the next clock `PC` advances by 2 (Fig. 2 of 14-4).

## Procedure

### Use it in the browser

1. Boot UNIX on the public page <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/> (14-1)
2. Set the Trigger kind to `Expr`, write an expression in the `Expr` field and press `Set`. According to soft-fpga's notes, `Smpl:` switches to `1tick/smpl` at this point
3. Keep it running, and `⏸ Triggered!` appears and it stops where the expression holds
4. Continue with `Resume`

### Check on a PC

```bash
# bash on WSL2
git clone https://github.com/tommie-jp/soft-fpga.git
curl -O https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
node <workbook>/06-fpga/14-unix-v6/sim/06-expr-trigger.mjs soft-fpga unix_v6_rk05.dsk
```

The script boots UNIX again for each expression. As in 14-3, it puts `rkunix` in at clock 1,000,000 from reset. The expressions are evaluated the same way as the Worker (`runExpr` in `sim/03-trace-lib.mjs`). It takes about a minute and a half in all.

## What the results show

### The clock at which each of 14 expressions first holds

| Expression | Wasm | First T at which it holds | What is happening |
| --- | --- | --- | --- |
| `RK != 0` | 66 bytes | 394 | the boot ROM starts reading block 0 |
| `VA == 0 && istate == "F1" && RD == 1` | 89 | 18,796 | fetches the first instruction of the block 0 program |
| `WR.rising && ADDR == 0o777566` | 89 | 586,044 | writes `@` to the console |
| `KISA6.edge` | 74 | 3,301,709 | the kernel writes where page 6 points for the first time |
| `WR.rising && ADDR == 0o777572` | 89 | 3,301,772 | turns on the MMU |
| `Mode == "USER"` | 66 | 3,516,341 | PSW is 030340 (kernel). The instruction is `mfpi (r1)` |
| `NXM == 1` | 66 | 8,061,826 | PSW is 030344 (kernel). Both `RD` and `WR` are 0 |
| `TRAP == 1` | 66 | 8,108,980 | the `mfpi (r1)` that read the end of main memory |
| `TBUS == 1` | 66 | 8,108,980 | the same clock. It is a bus error trap |
| `istate == "T0"` | 63 | 8,108,987 | the entry of that trap |
| `INT.rising && VEC == 0o100` | 87 | 8,121,069 | the first clock interrupt request |
| `PSW >= 0o140000` | 70 | 8,265,952 | the first user mode. PC is 0 |
| `PSW >= 0o140000 && INT.rising` | 92 | 10,161,273 | the first interrupt request that came during user mode |
| `CTX == 1` | 66 | 129 | the first sample right after reset |

- The stages picked out from addresses and PC in 14-3 (586,044, 3,301,772, 8,121,069, 8,265,952) come out at the same clocks with a one-line expression
- What 14-3 described as "reading the end of main memory causes a trap" is confirmed by `TRAP == 1` and `TBUS == 1` holding at the same T = 8,108,980
- The expression Wasm is 63–74 bytes for one condition, and 106 bytes even for the expression below with four conditions
- `CTX` is the flag "`UIPAR0` changed since the previous sample", and it is 1 even in the first sample, which has nothing to compare with. Use it once the boot is under way
- `NXM` is the flag "the bus address points outside main memory", and it is 1 even when no read or write is in progress. At T = 8,061,826 the kernel had pointed user page 0 near the end of main memory, and the address left on the bus went outside it. To stop at the clock of an actual read, use `TBUS == 1` or add `RD == 1`

### Mode and PSW

`Mode == "USER"` first holds at T = 3,516,341, 4.75 million clocks before the first user mode (T = 8,265,952). PSW at that moment is 030340, and the current mode is kernel.

The PDP-11 PSW has the previous mode (bits 13, 12) besides the current mode (bits 15, 14). The instructions `mfpi` and `mtpi` read and write main memory at an address of the previous mode. They are the instructions by which the kernel touches a user program's main memory, and a PSW of 030340 means "kernel now, user before".

What the ring's `Mode` holds is **the mode used for the bus read or write in that clock**. Usually it is the same as the current mode, but only in the clocks where `mfpi` and `mtpi` read or write their operand it is the previous mode. The `Mode` row on the screen looks at the same signal.

| What to stop on | Expression |
| --- | --- |
| instructions in user mode | `PSW >= 0o140000` (top 2 bits `11`) |
| instructions in kernel mode | `PSW < 0o40000` (top 2 bits `00`) |
| clocks where the kernel touches user main memory | `Mode == "USER" && PSW < 0o40000` |

Try catching the loop's `add r0,r1` of 14-5 (address 6, word 060001) with four expressions. This is the case of typing `a.out` for the first time after `as`.

| Expression | Where it held | Verdict |
| --- | --- | --- |
| `VA == 06 && Mode == "USER"` | the kernel's `mfpi (r0)+` (PC 003000, d4, physical address 150106) | Miss |
| `VA == 06 && PSW >= 0o140000` | user mode, f1, R0 = 001000 | Hit |
| `VA == 06 && Data == 0o060001 && istate == "F1" && PSW >= 0o140000` | 1 clock later in the same instruction (the clock where the data appears) | Hit |
| `R0 == 0o400 && VA == 06 && PSW >= 0o140000` | user mode, f1, R0 = 000400 (the 257th pass of the loop) | Hit |

- soft-fpga's notes recommend the expression of the first row, but it stops at the same place as `PC Match` of 14-5 (the read while the shell makes a copy of itself)
- The expression of the second row also holds for another user program that has an instruction at address 6. Adding the instruction word and `istate == "F1"` as in the third row keeps it from missing even on the second run of 14-5 (the second run was not checked today. The condition implies it)
- As in the fourth row, a register value can choose "which pass". The trigger inside the harness cannot do this

### The stopping point is up to 4,094 samples later

The difference between the sample in which the expression held and the clock at which the model actually stopped was measured.

| Expression | T at which it held | T at which it stopped | Difference |
| --- | --- | --- | --- |
| `INT.rising && VEC == 0o100` | 8,121,069 | 8,121,204 | 135 |
| `VA == 0 && istate == "F1" && RD == 1` | 18,796 | 20,603 | 1,807 |
| `WR.rising && ADDR == 0o777566` | 586,044 | 589,808 | 3,764 |
| `TRAP == 1` | 8,108,980 | 8,113,014 | 4,034 |
| `CTX == 1` | 129 | 4,223 | 4,094 |

- The difference depends on where in the 4,095-clock batch the sample that held was. At the start of the batch it is 4,094; at the end, 0
- The sample that held stays in the ring, so the screen can show it as the firing position. But the register and main memory panels show the values at the clock where it stopped
- If you want "stop at this clock and look at the registers", use `PC Match` or `PC + Data` with `Post` at 0. As seen in 14-5, these stop at the firing clock

### One sample every 4 clocks misses things

By default the ring takes only one sample every 4 clocks (`4tick/smpl`). Expressions see only samples, so something that starts and ends between samples never holds.

Take writes to the console as an example. `WR` lasts 2 clocks. The figure uses a provisional scale of 1 clock = 1 µs, and the sampling clocks (T a multiple of 4) are placed on the `Smpl` row.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/logic/06-expr-trigger.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 A 2-clock WR is seen only on a sample clock
device: generic
time: 1us/div
start: -1us
signals:
  CLK:  clock 1MHz
  Smpl: edges -1us=0 0us=1 1us=0 4us=1 5us=0 8us=1 9us=0
  WR_a: pulse 0us 2us
  WR_k: pulse 5us 2us
cursors: [5us, 7us]
trigger: WR_a rising at 0us
```

</details>

| Row | Character | Clocks where `WR` is 1 | Remainder mod 4 | With one sample every 4 clocks |
| --- | --- | --- | --- | --- |
| `WR_a` | `@` | T = 586,044, 586,045 | 0, 1 | seen (T = 0 in the figure) |
| `WR_k` | `k` (echo of a typed character) | T = 1,003,153, 1,003,154 | 1, 2 | not seen (T = 5, 6 in the figure) |

The figure puts two writes side by side on one screen, aligned so that their remainders mod 4 match. In reality they are 410,000 clocks apart.

18 characters are written to the console before `login:`. The number of times the expression held was counted for each sampling interval.

| Expression | Every clock | One every 4 clocks |
| --- | --- | --- |
| `WR.rising && ADDR == 0o777566` | 18 times | 7 times |
| `WR == 1 && ADDR == 0o777566` | 36 samples | 7 samples |
| `istate == "T0"` | 910 samples | 217 samples |

- A 2-clock `WR` overlaps a sample taken every 4 clocks only when its starting T leaves a remainder of 0 or 3 when divided by 4. 7 of the 18 characters did
- A t0 that lasts only 1 clock is seen only once in 4 times. 217 of 910, almost a quarter
- So when setting an expression, use `1tick/smpl`. In exchange, the time the 4,096 samples of the ring cover becomes a quarter

### Expressions that cannot be written

| Expression | What you are told |
| --- | --- |
| `Cycle == "FETCH"` | `Cycle` is a row the screen builds from several words and cannot be made into Wasm. Use `istate == "F1" && RD.rising` instead |
| `ISN == "CLR R1"` | cannot compare by instruction name. Write the word: `ISN == 0o5001` |
| `PSW == "KK P7"` | cannot compare by the PSW display text. Write a number |
| `FOO == 1` | unknown signal name |
| `PC = 6` | a comparison operator is needed (`==`) |
| `VA == 06 &&` | the expression ends partway |

## Values to check

`sim-test.wasm` of 391e29d of soft-fpga and the expression compiler in `js/` were run on Node 24.14 and booted with the public page's disk (2026-11-22). The keys were put in at the same time as in 14-3.

| Item | Value | Kind |
| --- | --- | --- |
| `WR.rising && ADDR == 0o777566` first holds | T = 586,044 (same as `@` of 14-3) | checked by running |
| `Mode == "USER"` first holds | T = 3,516,341, PSW 030340 (kernel) | checked by running |
| `PSW >= 0o140000` first holds | T = 8,265,952 (same as the first user mode of 14-3) | checked by running |
| `TRAP == 1` and `TBUS == 1` | both T = 8,108,980 | checked by running |
| size of the expression Wasm | 63–106 bytes | checked by running |
| offset of the stopping point | 135–4,094 samples (varies with the expression. The upper limit is 4,094) | checked by running |
| of the 18 console characters, how many are seen with one sample every 4 clocks | 7 characters | checked by running |
| samples of `istate == "T0"` | 910 every clock, 217 with one every 4 clocks | checked by running |
| width of `WR` in Fig. 2 | 2 clocks (ΔX (Δ is delta) = 2 µs, provisional scale) | checked by running |
| where `VA == 06 && Mode == "USER"` stops | the kernel's `mfpi (r0)+` (PC 003000) | checked by running |
| where `VA == 06 && PSW >= 0o140000` stops | the user-mode `add r0,r1`, R0 = 001000 | checked by running |
| time to evaluate one expression | — | not checked |
| that pressing `Set` in the browser switches to `1tick/smpl` | — | not checked (quoted from soft-fpga's notes) |

## Verification by simulation

`sim/06-expr-trigger.mjs` was run (Node 24.14, 2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| T and Wasm size of the 14 expressions | as in the table | same. Two runs gave matching output | Agrees |
| agreement with the stages of 14-3 | 586,044, 3,301,772, 8,121,069, 8,265,952 | the same T as the output of the 14-3 script | Agrees |
| offset of the stopping point | 135, 1,807, 3,764, 4,034, 4,094 | same | Agrees |
| misses | 18 and 7 times, 36 and 7, 910 and 217 | same | Agrees |
| breakdown of the 7 characters | characters with remainder 0 or 3 | the starting T of the 18 characters were taken separately and counted. Remainder 0 for 5 characters, 3 for 2 | Agrees (calculation) |
| readings of Fig. 2 | X1 = 5 µs, X2 = 7 µs, ΔX = 2 µs | same as the readings of `logic-fence check` | Agrees |
| the 4 expressions that catch the loop of 14-5 | as in the table | same | Agrees |
| the 6 expressions that cannot be written | as in the table | same meaning as the error messages the compiler threw | Agrees |
| whether the evaluation is the same as the Worker | 4,095 clocks at a time, 10 words each of the current and previous samples | copied from reading the Worker's source. The browser's Worker itself was not run | Out of scope |
| number of arguments of the expression Wasm | 20 (10 current words and 10 previous words) | read the comments in the compiler source and how the Worker calls it. soft-fpga's notes say 18 | Out of scope |
| that the third-row expression does not miss on the second run of 14-5 | the condition implies it | not run | Out of scope |
| browser screen | — | not opened today | Out of scope |

## Sources

Original work.

- Expression parser (`js/trigger-expr.js`), Wasm compiler ([`js/trigger-expr-compiler.js`](https://github.com/tommie-jp/soft-fpga/blob/main/js/trigger-expr-compiler.js)), Worker and harness ([`examples/09-pdp11/cxx/harness.cpp`](https://github.com/tommie-jp/soft-fpga/blob/main/examples/09-pdp11/cxx/harness.cpp)): [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The guide to expressions is [number 26 of docs/09-PDP11 (in Japanese)](https://github.com/tommie-jp/soft-fpga/blob/main/docs/09-PDP11/26-%E5%BC%8F%E3%83%88%E3%83%AA%E3%82%AC%E3%83%BC-%E3%83%AA%E3%83%95%E3%82%A1%E3%83%AC%E3%83%B3%E3%82%B9.md). The public page is <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- CPU RTL: [lisper/cpus-pdp11](https://github.com/lisper/cpus-pdp11) (Brad Parker. No license is stated, only a copyright notice)
- How the Wasm bytes are built: [Binary Format of the WebAssembly Core Specification](https://webassembly.github.io/spec/core/binary/index.html)
- UNIX Sixth Edition: [the V6 tree of TUHS](https://www.tuhs.org/cgi-bin/utree.pl?file=V6). The terms of distribution are [Caldera International's 2002 license](https://www.tuhs.org/Archive/Caldera-license.pdf)
