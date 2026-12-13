---
book: fpga
chapter: 14
id: 14-9
title: Clock interrupts and RK11 transfers — 60 Hz ticks and disk reads
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga、MIT。CPU・時計・RK11 の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。動いているのは UNIX 第 6 版で、Caldera が 2002 年に出した BSD 形式のライセンスで公開されている。RTL も UNIX のソースもこの題には写さない)
board: —
device: SIM
ja: 94d0abcbb559ca6f3ccb532bf2f3d94ab7528bbf
---

# 14-9 Clock interrupts and RK11 transfers — 60 Hz ticks and disk reads

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by running soft-fpga's test Wasm model under Node (2026-11-22, `sim/09-clock-rk.mjs`).
> The disk embedded in the test model has different contents from the public page's disk.
> The browser screen was not opened today. It has not been run on a real FPGA board. The "seconds" in this exercise are seconds UNIX makes by counting ticks, not real time.

The system call of 14-7 was a trap the program raised itself. This exercise looks at two interrupts that come from outside the program.
One is the clock, which comes at fixed intervals. UNIX counts it to advance the time and to decide the order of processes again.
The other is the disk, which comes when a requested read or write is done. Until it comes, the CPU gets on with other work.

In 11-10 a single interrupt was added. On the PDP-11 each device has a fixed vector and priority: the clock uses vector 100 at priority 6, and the RK11 (the disk controller circuit) vector 220 at priority 5.
The RISC-V of 13-9 needed a circuit that gathers interrupts (the PLIC), but on the PDP-11 the device hands the vector straight to the CPU.

In this exercise you do four things.

1. Count 310 clock interrupts while nothing is happening, and find the interval and the weight of one
2. Check with `sleep 5` how many clocks one UNIX second is
3. Have it read one source file, and count the RK11 transfers one by one
4. With the "RK seek" setting on the screen, add a wait before the transfer starts, and count the instructions the CPU runs in that time

## The two devices

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/09-clock-rk11.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The clock and the RK11 — registers in the I/O page, interrupts to the CPU by vector

rectangle "CPU\naccepts only interrupts higher than\nits priority (PS bits 7–5)" as CPU #E6F4EA
rectangle "Clock (KW11-L)\nregister 777546\ninterrupts every fixed number of clocks" as KW #FFF8E1
rectangle "RK11\nRKCS 777404, RKWC 777406\nRKBA 777410, RKDA 777412" as RK #FFF8E1
rectangle "Main memory\n15 buffers (512 B)" as RAM #E3F2FD
rectangle "Disk image\n(RK05, 4872 blocks)" as DISK #E3F2FD

KW --> CPU : vector 100\npriority 6
RK --> CPU : vector 220\npriority 5
CPU --> RK : writes 4 registers
DISK --> RK : one word at a time
RK --> RAM : writes without the CPU (DMA)
@enduml
```

</details>

When the kernel asks the RK11 for a read, it writes the 4 registers in this order.

| Register | Value put in | Value seen in this exercise (octal) |
| --- | --- | --- |
| RKDA | place on the disk (cylinder, surface, sector) | `002120` |
| RKBA | main memory address (buffer) | `104274` |
| RKWC | negative word count | `177400` (−256) |
| RKCS | function and GO bit | `000105` (interrupt enabled, read, GO) |

- One UNIX block is 512 B (256 words), the same size as one RK05 sector
- In RKDA the low 4 bits are the sector (0–11), the next bit the surface, and the 8 bits above that the cylinder. `002120` is cylinder 34, surface 1, sector 0, and the block number is (34 × 2 + 1) × 12 + 0 = 828
- The RK05 has 203 cylinders × 2 surfaces × 12 sectors = 4872 blocks. Times 512 B that is 2,494,464 B, which agrees with the size of the disk image file

## Procedure

### Count on a PC

Fetch the public repository and pass its location to the script. The test model is in the repository, so no build is needed.

```bash
# bash on WSL2
git clone --recurse-submodules https://github.com/tommie-jp/soft-fpga.git
node <workbook>/06-fpga/14-unix-v6/sim/09-clock-rk.mjs soft-fpga
```

After logging in as root, the script does three things. The ring (4-8) is set to one sample per clock, and every sample is read (`sim/07-trace-lib.mjs`).

1. It runs 3.1 million clocks at the prompt and counts the clocks at which vector 100 is read and from there until it returns with `rtt`
2. It types `sleep 5` and counts the ticks until the next prompt
3. It has `wc` read kernel source files one at a time. From the clock at which GO is written to RKCS, it follows `RK` in the ring (the RK11 state) and vector 220. The wait is changed to 0, 4096 and 65536 clocks with the harness's `sim_set_rk_delay`

The start of the output is as follows.

```text
A. While waiting at the prompt
  ticks 310, interval [clocks]: min 10001, median 10001, max 10001
  from the interrupt line rising to reading vector 100 [clocks]: min 4, median 8, max 18
  handler (from reading the vector to returning with rtt) [clocks]: min 565, median 565, max 5629, instructions: min 49, median 49, max 588
  interval of long handlers [ticks]: 60 60 60 60 60
  of 3100000 clocks: stopped in wait 0 (0.0%), clock handler 198839 (6.4%), instructions 334918 (of which 1007 wait instructions)
B. sleep 5: 3856472 clocks from Enter to the next '#', 386 ticks in between (6.43 seconds divided by 60)
   of which inside the sleep system call: 2965494 clocks, 297 ticks (4.95 seconds divided by 60)
```

### Look at it in the browser

Show the `INT`, `Vec` and `RK` rows in the Logic Analyzer of the [public page](https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/) (14-1).

1. While it waits at the prompt, narrow pulses line up at equal intervals on `INT`. `Vec` is `100`
2. Type a command that reads the disk, such as `ls -l /usr/sys/ken`, and intervals appear where `RK` is not 0. At the end of each comes an `INT` with `Vec` at `220`
3. Set "RK seek" above the Logic Analyzer to `4K clk` and do the same, and an interval with `RK` at 23 (17 in hexadecimal) is added at the front

## What the results show

### The clock every 10,001 clocks

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/logic/09-clock-rk11-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Clock handler, 565 of every 10,001 clocks
device: generic
sample: 1MHz
time: 2.5ms/div
start: -1ms
signals:
  clock_handler: dio0 edges -1ms=0 8us=1 573us=0 10009us=1 10574us=0 20010us=1 20575us=0
cursors: [290us, 10291us]
```

</details>

The figure uses a provisional scale of 1 clock = 1 µs, and 0 is the clock at which the interrupt line rose.
`clock_handler` is a row made for the figure that is 1 from reading vector 100 until returning with `rtt` (on the screen, read it from `Vec` and `PC`).

- All 310 intervals were 10,001 clocks, because the clock circuit counts clocks from 0 to 10,000
- From the line rising to reading the vector takes 4–18 clocks. The CPU takes the interrupt after it finishes the instruction it is running, so it depends on which instruction it was in the middle of
- The 2 words of vector 100 are PC = `000270` and PS = `000300` (priority 6). It is entered the same way as the trap of 14-7: the old PS and PC are pushed onto the kernel stack
- An ordinary tick finishes in 565 clocks, 49 instructions. That is 5.6% of 10,001 clocks
- Only one in 60 is long. It takes about 3,540 clocks (366 instructions) or about 5,620 clocks (587 instructions). After counting 60 ticks, `clock()` advances 1 second and recalculates the priority of every process. The longer one appears every 240 ticks (4 seconds): once every 4 seconds, the work of deciding the order of processes again is added

### One UNIX second is 600,060 clocks

UNIX counts 60 ticks as 1 second. In this model that is 60 × 10,001 = 600,060 clocks.

- The `sleep 5` system call returned after 297 ticks (4.95 seconds). It is 3 ticks short of 5 seconds, taken to be because `sleep` counts at the turn of a second (not checked)
- The whole command took 386 ticks (6.43 seconds). The remaining 89 ticks (about 1.5 seconds) are the time the shell took to start `sleep` with `fork` and `exec`
- These 1.5 seconds are longer than on the real machine. With the setting for a real FPGA, the clock circuit counts 833,333 clocks of 50 MHz to make 60 Hz. This model interrupts at 10,000, so the clock runs about 83 times fast compared with the CPU's progress
- While waiting, the CPU runs about 64,800 instructions per second (600,060 clocks) (334,918 instructions ÷ 310 ticks × 60)

### The CPU does not stop even while waiting

When there is no process to run, UNIX executes the `wait` instruction in `idle()`. `wait` is the instruction that stops the CPU until an interrupt comes.
The CPU of this model did not stop. In 3.1 million clocks it executed `wait` 1,007 times, and it spent 0 clocks in the stopped state (i1 of 14-4).
The interrupted addresses are inside `swtch` and `idle`: the CPU runs a loop that checks the process table and goes straight through `wait`. This differs from the RISC-V of 13-9, which really stopped with `wfi`.

### One read — 8,261 clocks

Follow the first read of `wc /usr/sys/ken/main.c` (block 828). T is counted from the clock at which GO is written to RKCS.

| T [clocks] | What happened |
| --- | --- |
| −179, −163, −147 | writes RKDA, RKBA, RKWC |
| 0 | writes `000105` to RKCS |
| 3–356 | the RK11 tells the disk side the place and word count (states 1–12) |
| 357–8,205 | writes 256 words into main memory one at a time (alternating states 13 and 14). About 31 clocks per word |
| 8,263 | the interrupt line rises |
| 8,264 | the RK11 state goes back to 0 |
| 8,274 | the CPU reads vector 220 |

- The 20 reads of 256 words took 8,254–9,571 clocks from GO to vector 220
- In that time the CPU does not stop and runs 742–791 instructions. The process that asked for the read sleeps, and the kernel looks for another process (14-10)
- The whole command took 2,758,131 clocks (279 ticks) from Enter to the next prompt, with 23 transfers (20 reads, 3 writes). What the writes are for has not been checked
- Typing the same command again increased the transfers to 31. There are only 15 buffers so not everything stays, but why it increased has not been checked

### RK seek — making the transfer wait

A real RK05, once asked, moves the head and waits for the platter to come around. It takes 70 ms on average. The disk of this model starts the transfer without waiting.
"RK seek" is a setting that adds a wait of a fixed number of clocks between GO and the preparation of the transfer. While waiting, `RK` in the ring is 23.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/logic/09-clock-rk11-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 RK seek 4096, line rises 12,276 after GO
device: generic
sample: 1MHz
time: 1.5ms/div
start: -1ms
signals:
  RK_busy: dio0 edges -1ms=0 3us=1 12277us=0
  seek: dio1 edges -1ms=0 3us=1 4100us=0
  setup: dio2 edges -1ms=0 4100us=1 4454us=0
  words: dio3 edges -1ms=0 4454us=1 12221us=0
cursors: [0us, 12276us]
```

</details>

Fig. 3 also uses a provisional scale of 1 clock = 1 µs, and 0 is the clock at which GO was written. All 4 are rows made for the figure from the value of `RK` in the ring: `RK_busy` is 1 while it is not 0, `seek` while it is 23, `setup` while it is 1–12, and `words` while it is 13 or 14.

| Setting | Wait clocks | GO to vector 220 (median) | Instructions the CPU ran meanwhile (median) | File read |
| --- | --- | --- | --- | --- |
| Off | 0 | 8,497–9,353 | 776–779 | `main.c` (twice) |
| 4K clk | 4,097 | 13,635 | 1,159 | `slp.c` |
| 64K clk | 65,537 | 73,805 | 7,845 | `prf.c` |

- The wait is 1 clock longer than the setting (4,097, 65,537)
- At 64K clk one read stretches to 7 ticks (73,805 ÷ 10,001). In that time the CPU runs about 7,800 instructions and takes 7 clock interrupts
- Even at Off, the CPU runs about 780 instructions during the transfer. What adding the wait changes is the number of instructions the CPU runs before the first word reaches main memory. At Off the first word arrives 357 clocks after GO, but at 4K clk 4,454 clocks after. UNIX has code that relies on this order, covered in 14-10
- The choices on the screen come with times: `4K clk (1.2 ms)`, `64K clk (20 ms)`, `256K clk (79 ms)`. This conversion takes 1 clock as about 0.3 µs. Counted in UNIX seconds (1 clock = 1.67 µs) they are 6.8 ms, 109 ms and 437 ms, 5.5 times different. Neither conversion is real time

## Values to check

The test model of 391e29d of soft-fpga (`sim-test.wasm`) was run on Node 24 (2026-11-22).

| Item | Value | Kind |
| --- | --- | --- |
| interval of clock interrupts | 10,001 clocks (all 310) | checked by running |
| from the line rising to reading vector 100 | 4–18 clocks (median 8) | checked by running |
| handler of an ordinary tick | 565 clocks, 49 instructions | checked by running |
| handler once every 60 ticks | 3,539–5,629 clocks, 366–588 instructions | checked by running |
| share used by the clock handler | 6.4% (198,839 of 3.1 million clocks) | checked by running |
| `wait` while waiting | executed 1,007 times, 0 clocks stopped | checked by running |
| one UNIX second | 600,060 clocks | calculated value (60 × 10,001) |
| the `sleep 5` system call | 297 ticks (4.95 seconds), 2,965,494 clocks | checked by running |
| the whole `sleep 5` command | 386 ticks (6.43 seconds) | checked by running |
| order of registers written to request a read | RKDA → RKBA → RKWC → RKCS (179, 163, 147 clocks before GO, and 0) | checked by running |
| read of 256 words (Off) | 8,254–9,571 clocks from GO to vector 220 | checked by running |
| transfer of one word | about 31–35 clocks | checked by running |
| instructions the CPU runs during a read (Off) | 742–791 | checked by running |
| wait at 4K clk, 64K clk | 4,097, 65,537 clocks | checked by running |
| first read at 4K clk | the line rises 12,276 clocks after GO, and the vector is read at 12,280 | checked by running |
| `wc /usr/sys/ken/main.c` | 2,758,131 clocks, 23 transfers | checked by running |
| average wait of a real RK05 | 70 ms (seek 50 ms + half a rotation 20 ms) | value from the literature |
| the 256K clk setting | — | not checked |

- Running the same steps on the same model gives the same output every time (two runs agreed)
- The three settings read different files because a block read once stays in a buffer, and the second time the number of transfers changes. What can be compared between settings is the numbers for one transfer, not the clocks of the whole command

## Verification by simulation

`sim/09-clock-rk.mjs` was run with `sim-test.wasm` of 391e29d of soft-fpga (Node 24.14, 2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| tick interval and handler | 10,001; 565 clocks, 49 instructions | same | Agrees |
| long handlers | every 60 ticks. 3,539, 5,614, 3,539, 3,554, 3,554, 5,629 clocks | same | Agrees |
| shares | 565 ÷ 10,001 = 5.6%, 198,839 ÷ 3,100,000 = 6.4% | calculation | Agrees (calculation) |
| readings of Fig. 2 | X1 = 290 µs, X2 = 10.291 ms, ΔX (Δ is delta) = 10.001 ms (provisional scale) | the logic fence's `check` gives 4 digits: X2 10.29 ms, ΔX 10.00 ms | Agrees |
| instructions per second | 334,918 ÷ 310 × 60 = 64,823 | calculation | Agrees (calculation) |
| ratio of clock speeds | 833,333 ÷ 10,000 = 83 | read the two settings in `clk_regs.v` | Agrees (calculation) |
| `sleep 5` | 297 ticks, 386 ticks | same | Agrees |
| block number | `002120` → (34 × 2 + 1) × 12 = 828 | same as the script's output | Agrees (calculation) |
| table of one read | −179, −163, −147, 0, 3, 357, 8,263, 8,264, 8,274 | same | Agrees |
| intervals of Fig. 3 | 3–4,100 (wait), 4,100–4,454 (preparation), 4,454–12,221 (words), 0 at 12,277 | same | Agrees |
| readings of Fig. 3 | X1 = 0, X2 = 12.276 ms, ΔX = 12.276 ms (provisional scale) | `check` gives 4 digits: 12.28 ms | Agrees |
| RK seek table | as in the table | same | Agrees |
| conversion of the screen's times | 1.2 ms ÷ 4096 = 0.29 µs, 4096 × 1.67 µs = 6.8 ms | calculation | Agrees (calculation) |
| steps in the browser | as in the procedure | needs a browser. The screen layout was written from reading `web/index.html` | Out of scope |
| instruction speed on a real PDP-11/40 | not checked | the literature was not consulted | Out of scope |

## Sources

Original work.

- Tools, page, harness (`examples/09-pdp11/cxx/harness.cpp`) and test model: [examples/09-pdp11](https://github.com/tommie-jp/soft-fpga/tree/main/examples/09-pdp11) of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The public page is <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- RTL of the CPU, clock (`rtl/clk_regs.v`) and RK11 (`rtl/rk_regs.v`): [cpus-pdp11](https://github.com/lisper/cpus-pdp11) (Brad Parker). No license is stated. The RK seek wait was added in the [fork](https://github.com/tommie-jp/cpus-pdp11) soft-fpga uses
- UNIX Sixth Edition source: the clock in [clock.c](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/clock.c), the RK11 in [rk.c](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/dmr/rk.c), `idle` in [m40.s](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/conf/m40.s) (The Unix Heritage Society, [Caldera license (2002)](https://www.tuhs.org/Archive/Caldera-license.pdf))
- Device specifications: [KW11-L Line Time Clock](https://gunkies.org/wiki/KW11-L_Line_Time_Clock), [RK11 disk controller](https://gunkies.org/wiki/RK11_disk_controller), [RK05 disk drive](https://gunkies.org/wiki/RK05_disk_drive) (Computer History Wiki). The 70 ms average wait of the RK05 is the value on these pages
