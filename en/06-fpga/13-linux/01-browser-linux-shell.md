---
book: fpga
chapter: 13
id: 13-1
title: Touch RISC-V Linux in the Browser — a BusyBox Shell from a Saved State
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga-riscv-linux、Apache-2.0。CPU の RTL は Munetomo Maruyama の mmRISC-2、Apache-2.0。ページが読み戻す状態には Linux カーネル (GPL-2.0)・OpenSBI (BSD-2-Clause)・BusyBox (GPL-2.0、Debian の busybox-static) が入っている。どれもこの題には写さない)
board: —
device: WEB
ja: 136cec0c3e8c46f74ed697ccfb58386d5137158a
---

# 13-1 Touch RISC-V Linux in the Browser — a BusyBox Shell from a Saved State

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the browser and nothing is built, so there is nothing to draw.

> [!NOTE]
> The numbers in this exercise were taken by opening the public page in a browser (Playwright's Chromium 149 on a Linux PC) (2026-11-11).
> It has not been run on a real FPGA board. The speed changes with the PC and the browser.

In Chapter 11 you built a CPU yourself and ran BASIC and CP/M on an 8-bit machine (11-8, 11-9).
In this chapter you boot Linux on a ready-made 64-bit RISC-V core and look inside it.
The core is [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (RV64GC, virtual memory Sv39), an RTL design
made to run Linux on a real FPGA board (Digilent Arty A7-100T).
This chapter does not use an FPGA. It follows the same path as 4-1 (Verilog → Verilator → C++ → Emscripten → browser) and computes the RTL one clock at a time.

The first exercise touches the finished result. Open the public page
<https://tommie-jp.github.io/soft-fpga-riscv-linux/mmrisc2/> and the BusyBox shell prompt `#` appears in about 2 seconds.
Type `ls /` and the answer comes back in about 10 seconds. During those 10 seconds the browser computes about 3.18 million clocks of the CPU RTL.

In this exercise you

1. open the page and use the shell
2. learn what happens between opening the page and the prompt appearing
3. measure the seconds and clocks one command takes, and calculate how long it would take on a real board
4. read `/proc` to confirm that what runs is real Linux

The following exercises show how it is made, in order (13-2 boot, 13-6 save and restore, 13-8 Wasm, and from 13-9 the Logic Analyzer).

## How the page is built

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/01-browser-linux-shell.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 How the public page is built — restore the saved state and run it one clock at a time in a Worker

rectangle "PC (only once)\nboot Linux on the Verilator model\nand save at the first prompt (13-2, 13-6)" as PC #FFF8E1
rectangle "state.gz\n(8.3 MB, 336 MB unpacked)" as ST #FFF8E1
rectangle "Page index.html\nterminal (xterm.js), send box,\nLogic Analyzer, register panel" as UI #E6F4EA
rectangle "Worker (worker.js)\nruns for 30 ms, then takes\nkeystrokes and controls" as W #E6F4EA
rectangle "sim.wasm (1.1 MB)\nmmRISC-2 RTL + main memory +\nSD card and UART models" as SIM #E6F4EA

PC --> ST : save (about 14 min)
ST --> W : fetch and gunzip
W --> SIM : restore,\nrun 2000 clocks at a time
SIM --> W : characters from the UART,\nwaveform record
W --> UI : characters, waveforms, speed
UI --> W : typed characters
@enduml
```

</details>

- **The boot is not shown**. Booting Linux on the PC takes about 330 million clocks, about 14 minutes, to reach the shell (13-2). Waiting for this in the browser every time is not possible, so
  the PC boots once and, at the moment the first prompt appears, writes the whole model state (registers, caches, main memory, contents of the SD card model) to a file.
  The page restores this file and continues from there (13-6)
- The saved state is 336 MB raw. The 256 MB main memory and most of the SD card are zeros, so gzip makes it 8.3 MB (13-7).
  The browser unpacks the fetched bytes with [DecompressionStream](https://developer.mozilla.org/en-US/docs/Web/API/DecompressionStream)
- The model runs inside a Web Worker (for the same reason as 4-9: not to freeze the screen). The Worker runs for 30 ms, pauses, and takes typed characters and Logic Analyzer controls
- The terminal is [xterm.js](https://github.com/xtermjs/xterm.js). Typed characters go to the UART receiver, and characters from the UART go to the terminal (13-5).
  The shell sends typed characters back (echo), so a character appears on the screen only after the CPU has received it and sent it back

[![Screenshot of the public page (the terminal shows the answers of uname, /proc/interrupts, free and ls)](../../../06-fpga/13-linux/01-browser-linux-shell-page.png)](../../../06-fpga/13-linux/01-browser-linux-shell-page.png)

The line under the terminal shows the time the restore took, the current clock count and the model speed.

## Procedure

1. Open <https://tommie-jp.github.io/soft-fpga-riscv-linux/mmrisc2/> (the index is one level up,
   <https://tommie-jp.github.io/soft-fpga-riscv-linux/>). The button at the top right switches between Japanese and English
2. The status under the terminal goes through "loading Wasm", "fetching and unpacking the saved state (state.gz)" and "restoring", and when it reaches "running" a `#` appears in the terminal
3. Click the terminal, type `ls /` and press Enter. Or write it in the box under the terminal and press "Send", or press one of the "Example commands" buttons
4. Wait for the answer. Meanwhile the "Clock" number keeps rising. The difference between the numbers before and after is the clock count of that command
5. Then type `cat /proc/cpuinfo`, `uname -a`, `cat /proc/interrupts` and `free`

- A typed character does not appear at once. For each character it appears only after the CPU has finished computing UART interrupt → kernel → shell → echo (13-9 shows this path as waveforms)
- Reopening the page starts again from the same saved state. Files you make do not stay (the SD card model sits in main memory and is not written back outside the page)
- On a screen 640 px wide or less, the terminal becomes 80 columns and scrolls sideways (this exercise did not check it on a real smartphone)

## What the results show

### From opening the page to the prompt

The line under the terminal said "running (fetched and unpacked 336 MB in 1.1 s, restored in 0.5 s)".

- 8.3 MB (8 297 821 bytes) is fetched and unpacks to 336 MB. The 1.1 seconds is the total of fetching and gunzipping (it changes with the connection and the cache)
- The 0.5 seconds of restoring is the time to copy the 336 MB of bytes into the model's variables. After the copy, the model is in the same state, down to the bit, as at the moment it was saved on the PC (clock 334 328 446)
- The first `#` in the terminal is printed by the page itself. The real prompt left the UART before the state was saved, and the restored model does not print it again

### How long one command takes

The time until the answer comes back and the prompt returns was measured in the browser. It starts from "write in the send box and press Enter", so it includes the time to receive the command one character at a time.

| Command | Seconds | Clocks | On a 50 MHz board (calculated) |
| --- | --- | --- | --- |
| `ls /` (1st time) | 9.7 | 3 182 000 | 64 ms |
| `cat /proc/cpuinfo` | 12.3 | 3 808 972 | 76 ms |
| `uname -a` | 21.8 | 6 626 125 | 133 ms |
| `cat /proc/interrupts` | 12.9 | 4 122 000 | 82 ms |
| `free` | 12.4 | 3 793 502 | 76 ms |
| `ls /` (2nd time) | 8.7 | 2 498 539 | 50 ms |

- The clock count is the difference of the page's "Clock" display before and after. The display changes only once a second, so it is off by a few hundred thousand clocks (a coarse measurement)
- The page showed a speed of 292–318 k clocks/s. The board that carries mmRISC-2 runs at 50 MHz, so the browser runs at about 1/160 of the real speed (50 000 000 ÷ 310 000 ≒ 161)
- Every command takes millions of clocks. On the real board that is 0.1 seconds, which looks instant to a person.
  In that time the CPU handles an interrupt for each typed character, `fork` and `exec`, reading files from the SD card, page faults, and sending out the characters of the answer (seen in 13-10)
- `ls /` is shorter the second time. This looks like the directory read the first time staying in the kernel cache (which reads went away was not checked)

### What runs is Linux

```text
# uname -a
Linux litex 7.2.0-rc2-g4929f78c004e-dirty #1 SMP PREEMPT Sun Oct  4 23:10:42 JST 2026 riscv64 GNU/Linux
# cat /proc/cpuinfo
processor       : 0
hart            : 0
isa             : rv64imafdc_zicboz_zicntr_zicond_zicsr_zifencei_zihintntl_zihintpause_zihpm_zaamo_zalrsc_zca_zcd_zba_zbb_zbc_zbs_sscofpmf_sstc
mmu             : sv39
uarch           : mmrisc,mmrisc-2
# cat /proc/interrupts
            CPU0
  10:        728  RISC-V INTC    5 Edge      riscv-timer
  12:        197  SiFive PLIC    1 Edge      liteuart
  14:          0  RISC-V INTC   13 Edge      riscv-pmu
  15:        395  SiFive PLIC    4 Edge      litex-mmc
# free
              total        used        free      shared  buff/cache   available
Mem:         243012       12268      228212           0        2532      226556
```

(The terminal wraps at 100 columns. The wrapping above has been undone, and some lines of `/proc/cpuinfo` and `/proc/interrupts` are left out.)

- `rv64imafdc` in `isa` is RV64GC. It has integer (I), multiply/divide (M), atomics (A), single and double precision floating point (F, D) and 16-bit compressed instructions (C).
  The RV32I CPU built in 11-13 to 11-15 has only the 32-bit version of I
- `mmu : sv39` is a 3-level page table for 39-bit virtual addresses. With an MMU, ordinary Linux, where each process has its own address space, runs
- The kernel banner and the `isa` list show that the kernel image (`Image`) in the mmRISC-2 repository runs as it is. The kernel was not rebuilt for this exercise
- `liteuart` in `/proc/interrupts` is the count of UART interrupts. It rises with every typed character (compare `cat /proc/interrupts` before and after typing).
  `litex-mmc` is the SD card interrupt, mostly from reads during boot (13-12)
- `total` in `free` is 243 012 KB. The model's main memory is 256 MB, and this is what remains after the kernel itself and the reserved areas.
  About 12 MB is in use; only one BusyBox shell is running

### While nothing is typed

Even with nothing typed, "Clock" keeps rising by about 310 000 a second. The browser console (developer tools) shows a model record every 10 million clocks.

```text
@@PC 340000000 ffffffff805d3ab0 retired 129171229
@@PC 350000000 ffffffff805d3ab0 retired 129241036
@@PC 360000000 ffffffff805d3ab0 retired 129320085
```

- A `@@PC` line gives the clock count, the address of the last finished instruction, and the number of finished (retired) instructions (how to read it is in 13-3)
- About 70 000 instructions retire in 10 million clocks (129 241 036 − 129 171 229 = 69 807). Only one instruction advances every 143 clocks
- The address stays the same. With nothing to do, the kernel stops the CPU with `wfi` (wait for interrupt), wakes on a timer interrupt, and sleeps again.
  This looks like that place (the address was not matched against the kernel symbols)
- Even while the CPU sleeps, the model computes the whole circuit every clock. So even while waiting it uses up one CPU core of the PC

## Values to check

The public page (gh-pages cbd8b53, tools at soft-fpga-riscv-linux fd1efd5, mmRISC-2 Rev.02-4-gc9587f7) was opened in Chromium 149 (Playwright) on a Linux PC (2026-11-11).

| Where to look | Value | Kind |
| --- | --- | --- |
| Fetched state | 8 297 821 bytes (336 024 967 bytes unpacked) | how the page is built (size checked) |
| Fetch and unpack | 1.1 s | checked in the browser |
| Restore | 0.5 s | checked in the browser |
| Model speed | 292–318 k clocks/s | checked in the browser |
| `ls /` | 8.7–9.7 s, 2.50–3.18 million clocks | checked in the browser |
| `cat /proc/cpuinfo` | 12.3 s, `rv64imafdc…`, `sv39` | checked in the browser |
| `uname -a` | 21.8 s, `Linux litex 7.2.0-rc2-… riscv64` | checked in the browser |
| Instructions advanced while nothing is typed | about 70 000 per 10 million clocks | checked in the browser |
| Ratio to a 50 MHz board | about 1/160 | calculated value |
| `ls /` on a 50 MHz board | 50–64 ms | calculated value (not measured on a board) |

## Verification by simulation (including items out of scope)

For the browser procedure, the public page was opened in Playwright's Chromium and the values above were taken (2026-11-11).
The same model (`sim.wasm`) and the same saved state were also run locally on Node 24 (soft-fpga-riscv-linux fd1efd5,
`make wasm-restore LINES="'ls /' 'cat /proc/cpuinfo'"`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| `state.gz` of the public page | 8 297 821 bytes | HTTP `content-length` is 8 297 821. Same size as the one made locally | Agrees |
| Restore point | clock 334 328 446 | Node prints `restored at cycle 334328446` | Agrees |
| Answer of `ls /` | 15 names (`bin` to `tmp`) | same order in Node and in the browser | Agrees |
| `cat /proc/cpuinfo` | `rv64imafdc…`, `sv39`, `mmrisc,mmrisc-2` | same in Node and in the browser | Agrees |
| Length of the two commands | in the browser 3.18 million + 3.81 million = 6.99 million clocks | Node: 4 464 130 clocks (12.9 s, 345 569 clocks/s) | Differs (below) |
| Ratio to 50 MHz | about 1/160 | 50 000 000 ÷ 310 000 = 161 | Agrees (calculated) |
| `ls /` on the board | 50–64 ms | 2 498 539 ÷ 50 MHz = 50 ms, 3 182 000 ÷ 50 MHz = 64 ms | Agrees (calculated) |
| Behavior on a real board | — | needs a board | Out of scope |

- Node counts about 2.5 million fewer clocks for the two commands. The Node script puts the next line into the receive queue at the clock the prompt appears,
  and stops and counts at the last prompt. The browser counts from the page's once-a-second display, and also includes the wait for characters to reach the Worker.
  They do not measure the same quantity, so they need not agree. The answer characters are the same
- The browser speed (292–318 k clocks/s) is about 0.9 times Node (346 k). It is slower by the Logic Analyzer recording and the copying to the screen (13-8)

## Sources

- Original work. The page and tools are `web/` and `sim/wasm/` of [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0).
  The public page is <https://tommie-jp.github.io/soft-fpga-riscv-linux/>. It is a personal project that uses mmRISC-2 and is not endorsed by the author of mmRISC-2
- CPU RTL and the boot set (kernel image, OpenSBI): [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0). Version used: Rev.02-4-gc9587f7
- What the saved state contains: the Linux kernel (GPL-2.0; source in the [mmRISC-2 Release](https://github.com/munetomo-maruyama/mmRISC-2/releases/tag/linux-src-4929f78c004e)),
  [OpenSBI](https://github.com/riscv-software-src/opensbi) (BSD-2-Clause), BusyBox 1.37.0 (GPL-2.0; `busybox-static` of Debian's [busybox](https://packages.debian.org/source/trixie/busybox))
- Tool that builds the model: [Verilator](https://github.com/verilator/verilator) 5.042. The terminal is [xterm.js](https://github.com/xtermjs/xterm.js) (MIT).
  The Logic Analyzer is rtlscope from [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)
