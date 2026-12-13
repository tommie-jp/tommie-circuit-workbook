---
book: fpga
chapter: 13
id: 13-4
title: Drop --timing and Drive the Clock from C++ — the Same Behavior Clock for Clock
tier: 300
source: 自作 (道具は tommie-jp/soft-fpga-riscv-linux、Apache-2.0。コアは mmRISC-2 (Munetomo Maruyama、Apache-2.0) で、トップの tb_mmrisc2.sv は mmRISC-2 の tb_BIOS.sv から派生した。モデルが起こす Linux は GPL-2.0、OpenSBI は BSD-2-Clause、BusyBox は GPL-2.0。どれもこの題には写さない)
board: —
device: SIM
ja: deedf2e5f6ecf2d5faaf5ee431f79954ff33c5f8
---

# 13-4 Drop --timing and Drive the Clock from C++ — the Same Behavior Clock for Clock

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC, so there is nothing to build.

In 13-2, the testbench that comes with mmRISC-2 (`tb_BIOS.sv` in `SIM/SIM_BIOS`) was built with Verilator as it was, and it booted Linux.
That testbench makes its clock with `always #5 clk = ~clk;`. To run statements that wait, such as a `#5` delay or `@(posedge clk)`, in Verilator,
you build with `--timing` (it uses C++20 coroutines inside).

The goals of this chapter are to save and restore the state of a booted Linux (13-6) and to run the same model in the browser (13-8).
Both need a model that can be stepped one clock at a time from outside. A coroutine in the middle of waiting is not part of what gets saved,
and in the browser the Worker wants to decide "how many clocks to run". So go back to the same form as the testbench of 3-1:
C++ gives the clock and the reset, and the Verilog side has only `always @(posedge clk)`.

In this exercise you

1. count the places where the original testbench relies on `--timing` (3 places)
2. move those 3 places into the C++ main loop (`sim/main.cpp`) and make the top a box of ports only
3. check with numbers that the model after the move behaves the same, clock for clock, as the original testbench
4. make the top ports a common contract so that the core can be swapped

## Where it relies on --timing

In the original testbench and the models inside it (`LITEX_PERIPH.sv`, `SD_MODEL.sv`, `AXI4_SLAVE_MEM.sv`), the statements that use a delay or a wait are only 3 places in `tb_BIOS.sv`.

| Place | Original form | Moved to |
| --- | --- | --- |
| clock | `always #5 clk = ~clk;` | `clk` becomes an input port; `tick()` in `main.cpp` raises and lowers it |
| loading main memory | `initial begin #1; … $readmemh …` | `load.cpp` writes the binary straight into the array after the first `eval()` |
| reset and stop condition | `repeat (20) @(posedge clk)`, `while (…) @(posedge clk)`, `repeat (20000) @(posedge clk)` | the 20 reset clocks and the remaining 20 000 clocks are a `for` in `main.cpp`. The stop condition goes to `stop_code` from an `always @(posedge clk)` |

- The second, `#1`, does not want to wait for time. The main memory model fills its array with serial numbers in its own `initial`, and this orders the load after that.
  In C++, writing "after the first `eval()` (where `initial` runs)" gives the same order
- The other statements are `always @(posedge clk)` and `$display`, and they run without `--timing`
- Main memory drops `$readmemh` and copies `fw_jump.bin` and `Image` as binary. The first 12 seconds of 13-2 (the time to read 32 MB of hex) shrink

## Structure

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/04-clock-in-cpp.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 A common main loop and a box per core — the boundary is the top's ports

rectangle "sim/main.cpp (common)\nclock tick(), reset 20 clocks\nstops by watching stop_code\nstandard input and output" as MAIN #E6F4EA
rectangle "cores/mmrisc2/load.cpp\nfw_jump.bin → 0x8000_0000\nImage → 0x8020_0000" as LOAD #FFF8E1

rectangle "cores/mmrisc2/tb_mmrisc2.sv (top)" as TB #FFF8E1 {
  rectangle "CPU_TOP\n(mmRISC-2, RV64GC)" as CPU
  rectangle "AXI4_SLAVE_MEM\n(main memory 256 MiB)" as MEM
  rectangle "LITEX_PERIPH_RX\n(ROM, timer, UART)" as PER
  rectangle "SD_MODEL\n(SD card image)" as SD
  rectangle "stop condition\n(always → stop_code)" as STOP
}

MAIN --> TB : clk, rst_n, max_cycles\nuart_rx_*
TB --> MAIN : uart_tx_*, stop_code\ncycle_count, obs_*
LOAD --> MEM : writes the array directly\n(public.vlt)
MAIN --> LOAD : core_load()
CPU --> MEM
CPU --> PER
PER --> SD
PER --> STOP : tail of the sent characters
@enduml
```

</details>

- Green is the same for every core. Yellow is written per core (`cores/<core>/`)
- `main.cpp` touches only the model's ports. The hierarchical names Verilator gives (names such as `rootp->tb_mmrisc2__DOT__u_mem__DOT__mem`, 4-15) appear only in `load.cpp`
- The 2 arrays `load.cpp` writes (main memory and ROM) are made visible from outside by `public.vlt`. The upstream files are not rewritten.
  `--public-flat-rw`, which exposes every signal, is not used (it makes optimization less effective)

## Main loop

The clock in `main.cpp` is the following 8 lines. One call advances one clock.

```cpp
constexpr uint64_t kHalfPeriod = 5;   // original: always #5 (timescale 1ns)

void tick(VerilatedContext& ctx, Vtop& top) {
    top.clk = 1;
    top.eval();
    ctx.timeInc(kHalfPeriod);
    top.clk = 0;
    top.eval();
    ctx.timeInc(kHalfPeriod);
}
```

The time advanced by `timeInc()` has no effect on how the circuit behaves (it is for messages that use `$time`, and it keeps the same 10 ns period as the original).
The main loop runs in this order.

1. Call `eval()` once with `clk = 0`, `rst_n = 0`. The `initial` blocks run here
2. `core_load()` writes main memory and the ROM
3. `tick()` 20 times with `rst_n = 0` still
4. Set `rst_n = 1` and repeat `tick()` until `stop_code` is not 0
5. After the stop condition, `tick()` 20 000 times (to flush the lines left in the UART)
6. Call `final()`. The testbench's `final` prints the clock count, the number of retired instructions and the number of traps

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/logic/04-clock-in-cpp-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 20 reset clocks, then cycle_count counts
device: generic
window: 300ns
signals:
  clk: dio0 clock 100MHz
  rst_n: dio1 edges 0s=0 195ns=1
  cnt: dio2..dio5 counter on clk rising sequence 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 1 2 3 4 5 6 7 8 9 10
buses:
  cycle_count: cnt3..cnt0 dec
cursors: [0ns, 200ns]
```

</details>

- The rising edges of `clk` are at 0, 10, 20 ns … When the 20th call to `tick()` returns, the time is 200 ns, and X1 to X2 is the 20 reset clocks
- `rst_n` is set to 1 after the 20th `tick()` returns and before the next `tick()` raises `clk` (in model time both are 200 ns; the figure draws it at 195 ns so that it does not overlap the rising edge).
  At that rising edge (200 ns) `cycle_count` becomes 1
- `cycle_count` counts clocks since the reset ended. "330 million clocks" in this chapter means this number

## Stop condition

The original testbench compared the tail of the characters the UART had sent (`tx_tail`) every clock in a `while (…) @(posedge clk)` inside `initial`.
This is rewritten as `always @(posedge clk)` and the result goes out on the 8-bit `stop_code`. `main.cpp` stops when it is not 0, without knowing why.

| `stop_code` | Reason to stop | Characters watched |
| --- | --- | --- |
| 0 | keep running | — |
| 1 | shell prompt | the last 3 characters are a newline, `#` and a space |
| 2 | the kernel stopped | `Kernel panic` |
| 3 | waiting for the root device (no SD card, `make linux` of 13-2) | `Waiting for root device` |
| 4 | cannot mount root | `VFS: Unable to mount` |
| 5 | reached the limit | `cycle_count` is `max_cycles` or more |

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/logic/04-clock-in-cpp-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Stop goes through 1 register stage
device: generic
window: 80ns
signals:
  clk: dio0 clock 100MHz
  uart_tx_valid: dio1 edges 0s=0 20ns=1 30ns=0
  tail_match: dio2 edges 0s=0 30ns=1
  stop_code: dio3 edges 0s=0 40ns=1
cursors: [30ns, 40ns]
```

</details>

- `uart_tx_valid` is the signal "one character goes out at the next rising edge". In the figure, the last space of the prompt goes out at the rising edge at 30 ns (X1)
- `tail_match` is a line drawn for the explanation; it is not a port. It is 1 while the last 3 characters of `tx_tail` match the prompt
- `stop_code` looks at `tail_match` and becomes 1 at the next rising edge (X2). The original testbench looked at `tail_match` directly and stopped, so this one stops 1 clock later.
  That is why only the clock count is 1 larger in "Values to check" below
- The check is in Verilog rather than C++ because the original comparison (the tail of `tx_tail` against a string) can be used as it is, and because what to stop on is decided by the core and the OS
- If the next character (the echo of a typed character) goes out while `stop_code` is 1, it goes back to 0. 13-5 uses this to know "the shell is waiting for input"

## Procedure

Get the public repository ([tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux)) and run it with the same tools as 13-2 (Verilator 5.042 and so on).

```bash
# bash on WSL2
git clone --recurse-submodules https://github.com/tommie-jp/soft-fpga-riscv-linux.git
cd soft-fpga-riscv-linux
make rootfs                 # the BusyBox tree (once only)
make linux < /dev/null      # without the SD card, up to where the kernel waits for root (about 6.5 min)
make linux-sd < /dev/null   # from the SD card model to the BusyBox shell (about 14 min)
```

At the end, the testbench's `final` and `main.cpp` print lines of this form (below is the end of `make linux-sd`; the numbers are in "Values to check").

```text
 LINUX RUN ENDED : the shell prompt
 334348446 cycles, 129116476 retired, 6156 traps, pc of the last retired ffffffff803ea3a4
…
 stop_code=1, cycle 334348446, 334348446 cycles in 851.5 s, 392658 cycles/s
```

To compare with the original testbench, run the upstream `make linux-sd` in the submodule `cores/mmrisc2/upstream/SIM/SIM_BIOS` (the procedure of 13-2).
Run it with the same SD card image and compare the final 4 numbers: `cycles`, `retired`, `traps` and `pc`.

## What the results show

### The same, clock for clock

Even with the clock made differently, the circuit should take the same values at the same rising edges. To check, compare the numbers after a long run.
The Linux boot retires 129 million instructions in 330 million clocks, and 6 thousand traps, interrupts included, come in meanwhile.
If anything slips by even one clock on the way, a timer interrupt lands at a different instruction, and the number of retired instructions and the last PC change.

On 2026-10-29 the upstream testbench and this model were run with the same SD card image, and the number of retired instructions, the number of traps and the last PC matched.
The clock count is 1 larger (the one stage of Fig. 3). `make linux` without the SD card matched the same way.

### How much faster it got

The real time shrank by about 8 % (909 seconds → 837 to 841 seconds). About 1.5 seconds of that is from reading binary instead of hex; the rest is from dropping the `--timing` machinery.
The C++ optimization flags are the same as upstream (the default of `--binary`), so the difference comes only from `--timing` and the loading.
The speed is measured the same way as 3-16 (clock count ÷ real time).

8 % is not much. The aim of dropping `--timing` is not speed but a form that can go on to `--savable` in 13-6 and Wasm in 13-8.

### Variables inside the model and values given from outside

`+maxcycles` (the limit) was originally read into a variable inside the model by `$value$plusargs` in `initial`.
It is replaced by the top input port `max_cycles`, and `main.cpp` reads the argument and passes it every time.
Variables inside the model are saved in 13-6, and on restore they would go back to their values at the time of saving.
"Make what you want to decide from outside a port" is not only for the clock and the reset.

## A form where the core can be swapped

There are other RISC-V cores in Verilog. To share the main loop, and the Wasm interface and browser page made in later exercises,
the ports of the top (`cores/<core>/tb_<core>.sv`) are a contract.

| Port | Direction | Contents |
| --- | --- | --- |
| `clk`, `rst_n` | in | clock and reset |
| `uart_tx_valid`, `uart_tx_data[7:0]` | out | send one character at the next rising edge |
| `uart_rx_valid`, `uart_rx_data[7:0]`, `uart_rx_ready` | in, in, out | have it receive one character (13-5) |
| `max_cycles[63:0]` | in | limit. When `cycle_count` reaches it, `stop_code` becomes 5 |
| `stop_code[7:0]` | out | 0 keeps running; not 0 stops |
| `cycle_count[63:0]` | out | clocks since the reset ended |
| `obs_*` | out | signals seen in the Logic Analyzer (13-9 to 13-11): retire, PC, instruction, privilege mode, trap, TLB miss, main memory reads and writes and so on |
| `reg_sel[7:0]`, `reg_val[63:0]` | in, out | a window to read registers (13-11). Read with `eval()` only, without moving the clock |

- The names and widths of `obs_*` do not depend on the core. A signal that cannot be provided is 0. Then the page's signal definitions can also be shared
- Per core you write 3 things: the top `.sv`, `core.mk` (list of sources and `make` targets) and `load.cpp` (addresses and array names).
  The kernel, OpenSBI and device tree also change per core. The rootfs can be shared by ISA width (RV64)
- `cycle_count` is 64 bits. The original `int` (32 bits) overflows at about 2.1 billion clocks, which this PC reaches in about 1.5 hours
- The only core so far is mmRISC-2. Whether the contract is enough when a second core is plugged in has not been checked

## Values to check

The first table was measured on 2026-10-29, and the last 2 rows of the second table on 2026-10-30 and 2026-11-11. The PC is an Intel Core Ultra 9 285K (WSL2), Verilator 5.042, 1 thread.
mmRISC-2 is `Rev.02-4-gc9587f7`.

| What to look at | Upstream testbench (`--timing`) | This model (no `--timing`) | Kind |
| --- | --- | --- | --- |
| clock count of `linux-sd` | 331 360 232 | 331 360 233 (1 more) | measured on 2026-10-29 with the same image |
| number of retired instructions | 129 033 288 | same | (same) |
| number of traps | 6 147 | same | (same) |
| PC of the last retired instruction | — | same as upstream | (same) |
| real time until stopping at the prompt | 909.1 s | 837.0 s, 841.2 s (2 runs) | (same) |
| simulation speed | 365 k clocks/s | 396 k, 394 k clocks/s | (same) |
| peak resident memory | 334 MB | 350 MB | (same) |
| clock count of `linux` (no SD card) | 152 411 649 | 152 411 650 (1 more) | (same). Retired 93 076 694 and traps 4 332 are the same |
| real time of `linux` | 426.9 s | 397.9 s | (same) |

| What to look at | Value | Kind |
| --- | --- | --- |
| places relying on `--timing` | 3 (clock, loading main memory, reset and stop condition) | read from the source |
| reset | 20 clocks (200 ns) | read from the source |
| run after the stop condition | 20 000 clocks | read from the source |
| delay of the stop condition | 1 clock | difference of the clock counts in the table above |
| `linux-sd` of the published version (fd1efd5) | 334 348 446 clocks, 129 116 476 retired, 6 156 traps, 851.5 s, 393 k clocks/s | measured on 2026-10-30 |
| `linux-sd` of the same version run on 2026-11-11 | clocks, retired, traps and last PC the same as on 10-30. 857.7 s, 390 k clocks/s | checked by running |

- The peak resident memory grew by 16 MB because `load.cpp` reads the files into memory once before copying them into main memory
- The clock count of the published version differs from the 10-29 number because the model was changed after that (UART receive, `obs_*` ports) and the SD card image was rebuilt.
  How much each contributed was not checked separately. Comparison with upstream was done only on the 10-29 version
- What was compared is the final 4 numbers (clocks, retired, traps, last PC). The signals at every clock along the way were not compared

## Verification by simulation (including items out of scope)

`make linux-sd < /dev/null` was run on 2026-11-11 on a local model built from fd1efd5 of the public repository with Verilator 5.042.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| `linux-sd` stops at the prompt | `stop_code=1` | `LINUX RUN ENDED : the shell prompt`, `stop_code=1` | Agrees |
| clock count, retired, traps, last PC | 334 348 446, 129 116 476, 6 156, `ffffffff803ea3a4` (10-30) | all 4 the same | Agrees |
| real time and speed | 851.5 s, 393 k clocks/s (10-30) | 857.7 s, 390 k clocks/s (other simulations were running side by side on the same PC) | Agrees (0.7 % difference) |
| the limit `max_cycles` works through the port | `stop_code` is 5 | run from the saved point with `+maxcycles=335000000`: `stop_code=5, cycle 335020001` (it became 5 at the clock after the limit and ran the remaining 20 000 clocks) | Agrees |
| 1-clock delay of the stop condition | 331 360 233 − 331 360 232 = 1 | calculation | Agrees (calculation) |
| shrank by 8 % | 909.1 → 837.0, 841.2 s | 1 − 837.0 ÷ 909.1 = 7.9 %, 1 − 841.2 ÷ 909.1 = 7.5 % | Agrees (calculation) |
| match with the upstream testbench | retired, traps, last PC | the upstream `make linux-sd` (about 15 minutes) was not run today | out of scope (record of 2026-10-29) |
| `linux` (no SD card) | 152 411 650 clocks | 152 411 650 (the value 13-2 got on 2026-11-11 with the public repository) | Agrees |

## Sources

Original work. The tools are `sim/main.cpp`, `sim/core.h` and `cores/mmrisc2/` of [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0).

- Core and original testbench: `Rev.02-4-gc9587f7` of [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0).
  `tb_mmrisc2.sv` is derived from `SIM/SIM_BIOS/tb_BIOS.sv`, and the changes are written at the head of the file.
  This is a personal project that uses mmRISC-2, not endorsed by the author of mmRISC-2
- The Linux (GPL-2.0) and OpenSBI (BSD-2-Clause) the model boots are the ones in the mmRISC-2 repository; BusyBox (GPL-2.0) is Debian's `busybox-static`
- `--timing` and `--savable`: [verilator Arguments](https://verilator.org/guide/latest/exe_verilator.html) in the Verilator guide.
  How to give the clock from C++: [Connecting to Verilated Models](https://verilator.org/guide/latest/connecting.html)
