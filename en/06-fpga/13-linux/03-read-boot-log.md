---
book: fpga
chapter: 13
id: 13-3
title: Read the Boot Log — Where OpenSBI, the Kernel, init and the Shell Begin
tier: 300
source: 自作 (記録を出すモデルは tommie-jp/soft-fpga-riscv-linux、Apache-2.0。記録の `@@` の行は Munetomo Maruyama の mmRISC-2、Apache-2.0 の試験台に元からある物。記録に出る字は OpenSBI (BSD-2-Clause)・Linux カーネル (GPL-2.0)・BusyBox (GPL-2.0) の出力で、この題には区切りの行だけを引く)
board: —
device: SIM
ja: 6bdabc81c5f3c85df7ac9b14a5e39ea39bdafb4c
---

# 13-3 Read the Boot Log — Where OpenSBI, the Kernel, init and the Shell Begin

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC and nothing is built; it uses the model of 13-2 as it is and only adds how to read the log.

> [!NOTE]
> The numbers in this exercise were taken from the log of the same single boot as 13-2 (soft-fpga-riscv-linux fd1efd5, 2026-11-11).
> It has not been run on a real FPGA board.

When 13-2 boots Linux to the shell, it leaves a log of about 350 lines. In this exercise you read that log.
Three clocks are mixed in the log: the real time on the PC, the clock count of the model, and the time the kernel keeps for itself.
Put the three side by side at each milestone, and you see where the 14 minutes go and whether the CPU is working or waiting in each part.

In this exercise you

1. tell the kinds of log line apart (UART characters, model lines such as `@@PC`, and the final summary)
2. put the real time at the head of each line and make a table of milestones
3. check how the kernel time relates to the clock count
4. use the "number of finished instructions" every 10 million clocks to separate the parts where the CPU works from the parts where it waits

## Kinds of log line

The output of `make linux-sd < /dev/null` has three kinds of line.

| Line | Example | Printed by |
| --- | --- | --- |
| UART characters | `OpenSBI v1.9`, `[    2.727134] Run /sbin/init as init process` | the software on the CPU. The model sends the characters written to the UART register to standard output |
| model lines | `@@PC 160000000 ffffffff805d34a8 retired 95550917` | the testbench (`tb_mmrisc2.sv`). With `+pcmon=10000000` they come every 10 million clocks |
| summary | `334348446 cycles, 129116476 retired, 6156 traps, …` | the testbench and `main.cpp`. Printed once when the model stops |

The model lines come in groups of three.

```text
@@PC 170000000 ffffffff805d3ab0 retired 96620821
@@IRQ ext=0000 plic_irq=00 pend=0000 gw_ready=1111 claims u/t/eth/sd=0/0/0/38 mip=0000000000000000
@@SD card=0 cmd_done=1 data_done=1 ev_en=00001 rf=0 b2m 4096/4096 en=1 m2b 4096/4096 en=1 dma=0 uart_en=10
```

- `@@PC` is the clock count, the address of the last finished instruction and the number of finished instructions. In CPU terms, executing an instruction to the end is called retiring it.
  A pipelined CPU moves several instructions at once in stages and throws some away on the way, so the count is of "finished" ones
- An address that starts with `ffffffff8…` is inside the kernel; a small one such as `000000000012…` is inside a user program (here BusyBox).
  In Sv39 virtual addresses the upper half belongs to the kernel and the lower half to processes
- `claims u/t/eth/sd` in `@@IRQ` is the number of interrupts the interrupt controller (PLIC) has accepted. In order: UART, timer0, Ethernet, SD card
- `@@SD` is the state of the SD card model. `b2m 4096/4096` means that 4096 of 4096 bytes have been passed from the card to main memory (used in 13-12)
- The `@@` lines help in long stretches where no characters come. Even with no characters, if `retired` is rising, the CPU has not stopped

## Putting the real time at the head of each line

The model does not record real time. Pipe its output and put the time each line arrived at its head.
The tool is `sim/03-boot-milestones.py` (written for this exercise; it needs only Python 3).

```bash
# bash on WSL2
make linux-sd < /dev/null 2>&1 | python3 03-boot-milestones.py --stamp > boot.log   # put [real time in s] at the head of each line
python3 03-boot-milestones.py boot.log > 03-boot-milestones.csv                     # pick out the milestones
```

```text
[   411.0] [    2.675088] EXT4-fs (mmcblk0p2): mounted filesystem … r/w with ordered data mode. Quota mode: disabled.
[   415.9] @@PC 160000000 ffffffff805d34a8 retired 95550917
[   417.4] [    2.727134] Run /sbin/init as init process
```

- The `[ 411.0]` on the left is the real time on the PC (seconds), the next `[ 2.675088]` is the kernel time (seconds), and the number after `@@PC` is the clock count. Now the three clocks stand in one log
- The clock count of a milestone is interpolated in a straight line over real time from the `@@PC` lines before and after it (whose clock counts are known). The model speed is nearly constant, so the error stays within a few hundred thousand clocks
- The whole log (351 lines) is not in this exercise. [03-boot-milestones.csv](03-boot-milestones.csv) with the milestones picked out and
  [03-boot-progress.csv](03-boot-progress.csv) with the `@@PC` and `@@IRQ` lines as a table are next to it

## Table of milestones

| Milestone | Real time | Kernel time | Clock count | On a 50 MHz board (calculated value) |
| --- | --- | --- | --- | --- |
| model starts running | 0.8 s | — | 0 | 0 |
| OpenSBI banner | 11.3 s | — | about 4 million | 0.08 s |
| first kernel line | 24.6 s | 0.000000 s | about 9.2 million | 0.18 s |
| kernel clock starts | 63.6 s | 0.000016 s | about 24.2 million | 0.48 s |
| PLIC found | 131.5 s | 0.519990 s | about 50.3 million | 1.01 s |
| switch to the real console | 294.5 s | 1.756236 s | about 112.1 million | 2.24 s |
| SD card found | 365.9 s | 2.317146 s | about 140.2 million | 2.80 s |
| ext4 mounted | 411.0 s | 2.675088 s | about 158.0 million | 3.16 s |
| init started | 417.4 s | 2.727134 s | about 160.6 million | 3.21 s |
| shell banner | 857.1 s | — | about 333.6 million | 6.67 s |
| stopped at the prompt | 859.0 s | — | 334 348 446 | 6.69 s |

- Real time is seconds since typing `make`. The first 0.8 seconds is the time for the model process to prepare 256 MB of main memory and read the images
- The 14 minutes 18 seconds split into two large parts: 6 minutes 57 seconds (160 million clocks) until the kernel starts init, and 7 minutes 20 seconds (170 million clocks) from init to the shell
- OpenSBI takes about 4 million clocks before its banner. That is initialization before any characters are printed; what it does was not traced
- Between the shell banner and the prompt are the time BusyBox takes to send the banner to the UART one character at a time and the 20 000 clocks before the stop (13-2)

### The kernel time is a count of clocks

Compare the kernel time with the interpolated clock count between two milestones.

| Interval | Kernel time difference | Clock count difference | Quotient |
| --- | --- | --- | --- |
| real console → init | 0.970898 s | about 48.53 million | 49.98 MHz |
| kernel clock starts → init | 2.727118 s | about 136.4 million | 50.02 MHz |

- Both come to 50 MHz. The kernel makes its time by trusting the timer rate written in the device tree (`aclint-mtimer @ 500000Hz` in the log, a counter that advances 500 000 times a second).
  The quotient is 50 MHz, so this counter advances 1 every 100 clocks, and to the kernel one clock is 20 ns (nanoseconds)
- So the kernel time says "which second this would be if it ran on a 50 MHz board". It has nothing to do with the real time on the PC.
  The kernel log says `2.727134`, but on the PC it took 417 seconds to get there
- Kernel time 0 is not clock count 0. The clock starts at about clock 24.2 million, so they differ by 0.48 seconds.
  Subtract the kernel time from the right-hand column (clock count ÷ 50 MHz), and every row gives about 0.48 seconds

## Is the CPU working or waiting?

Plot `retired` from the `@@PC` lines and the number of SD card interrupts from the `@@IRQ` lines against the clock count.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/graph/03-read-boot-log.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 1 Boot progress, every 10 million clocks
x: Clocks million 0..340
y:
  - Retired instructions million 0..140
  - SD interrupts count 0..400
data: 03-boot-progress.csv model log
notes:
  - band 160 290
  - text 165 125million: init reads the SD card (few instructions)
  - mark 160
  - mark 290
```

</details>

The points are the values in the log of one boot of 13-2 (counted by the model, not measured on hardware).

| Interval (clocks) | Retired instructions | Clocks per instruction | SD interrupts | What it is doing |
| --- | --- | --- | --- | --- |
| 0 to 160 million | 95.55 million | 1.7 | 0 → 14 | initialization of OpenSBI and the kernel. The CPU keeps working |
| 160 million to 290 million | 11.83 million | 11.0 | 14 → 347 | init reads from the SD card. The CPU is mostly waiting |
| 290 million to 334 million | 21.74 million | 2.0 | 347 → 378 | the shell starts and prints its banner and the prompt |

- The slope is how busy the CPU is. The first 160 million clocks go at a nearly constant rate of one instruction per 1.7 clocks. The slope is the same in stretches with no characters, so the CPU has not stopped
- At clock 160 million (where init starts) the slope flattens. At the same time the SD interrupts start to rise, 20 to 40 per 10 million clocks, until clock 290 million.
  In this interval, 11 of the 13 `@@PC` addresses are the same `ffffffff805d3ab0`, the same address seen in 13-1 while nothing was typed.
  The CPU sleeps waiting for an interrupt; each time one SD card read finishes it moves on a little and sleeps again
- This "sleep and wait" interval takes about 40 % of the boot clock count (130 million ÷ 334 million), about 5 and a half minutes of real time. Why one read waits this long is looked into in 13-12
- The address at clock 290 million is `000000000012e47e`. A user address is seen for the first time: the BusyBox shell has started running
- From kernel time 0.52 seconds to 1.76 seconds (about clock 50.3 million to 112.1 million, 163 seconds of real time) not a single line of characters comes out.
  In the figure the slope does not change in this interval either, so the CPU is working. What it is doing was not checked in this exercise

### Two runs give the same numbers

Compared with the log of `make linux` without the SD card, the 14 `@@PC` lines from 0 to 130 million clocks match to the character, in both address and number of retired instructions.
They differ from clock 140 million (the kernel takes a different path depending on whether there is an SD card).

- No random numbers and no real time go into the model. Run the same images on the same model, and the same thing happens at the same clock every time
- The clock where it stopped (334 348 446) was also the same as when the same model was booted and saved on 2026-10-30 (13-6).
  The point the page of 13-1 restores, clock 334 328 446, is this number minus 20 000
- This property is what lets a state saved on the PC be restored and continued in the browser (13-6, 13-8). It also lets you name a place that does not work by its clock count

## Reading the final summary

```text
 ORC.B retired (Zbb string functions of Linux) : 73641
 cbo.zero retired (Zicboz, clear_page of Linux) : 61760
 clmul* retired (Zbc, the CRCs of Linux)        : 409908
 CSR instructions on stimecmp (Sstc)         : 1226
 LINUX RUN ENDED : the shell prompt
 334348446 cycles, 129116476 retired, 6156 traps, pc of the last retired ffffffff803ea3a4
 stop_code=1, cycle 334348446, 334348446 cycles in 857.7 s, 389826 cycles/s
```

- The first 4 lines count how many times the kernel actually used the instructions of the extensions added to RV64GC. For example, `cbo.zero` is an instruction that fills a page with zeros, and it was used 60 000 times.
  The CPU announces these extensions in the device tree, so the kernel uses them (`zicboz` `zbb` `zbc` `sstc` in `/proc/cpuinfo` of 13-1)
- `traps` is the number of times the CPU jumped for an interrupt or exception. Of the 6156, about 380 are SD card interrupts (378 at clock 330 million). The breakdown of the rest (timer, page faults, system calls) cannot be read from this log
- `stop_code=1` marks a stop at the prompt. Waiting for root it is 3 (`make linux`)

## Values to check

The log of one run of `make linux-sd < /dev/null` with soft-fpga-riscv-linux fd1efd5 (mmRISC-2 Rev.02-4-gc9587f7) built with Verilator 5.042 on a PC (Intel Core Ultra 9 285K, WSL2) (2026-11-11).

| What to look at | Value | Kind |
| --- | --- | --- |
| OpenSBI banner | 11.3 s | checked by running |
| first kernel line | 24.6 s | checked by running |
| init started | 417.4 s, kernel time 2.727134 s, about 160.6 million clocks | checked by running (the clock count is interpolated) |
| shell banner | 857.1 s | checked by running |
| stopped at the prompt | 859.0 s, 334 348 446 clocks | checked by running |
| ratio of kernel time to clock count | 50 MHz (20 ns per clock) | calculated from the log |
| Fig. 1 at clock 160 million | 95.55 million instructions retired, 14 SD interrupts | checked by running |
| Fig. 1 at clock 290 million | 107.38 million instructions retired, 347 SD interrupts | checked by running |
| progress while init reads the SD card | one instruction per 11.0 clocks | calculated from the log |
| range that matches `make linux` | the 14 `@@PC` lines from 0 to 130 million clocks | checked by running |

## Verification by simulation (including items out of scope)

The log was taken in the boot of 13-2, and `sim/03-boot-milestones.py` picked out the milestones. Fig. 1 was compared with the readings of `graph-fence check`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| table of milestones | 11 rows | 12 rows in the `03-boot-milestones.csv` the tool wrote (the table leaves out the SD card driver row) | Agrees |
| Fig. 1 mark (160 million) | 95.55 million instructions, 14 | `graph-fence check` reads 95.6 million, 14.0 | Agrees |
| Fig. 1 mark (290 million) | 107.38 million instructions, 347 | reads 107 million, 347 | Agrees |
| 50 MHz (console → init) | 49.98 MHz | (160 614 754 − 112 084 942) ÷ (2.727134 − 1.756236) = 49.98 MHz | Agrees (calculation) |
| 50 MHz (clock → init) | 50.02 MHz | (160 614 754 − 24 214 559) ÷ (2.727134 − 0.000016) = 50.02 MHz | Agrees (calculation) |
| clocks per instruction | 1.7, 11.0, 2.0 | 160 ÷ 95.55 = 1.67, 130 ÷ 11.83 = 10.99, 44.35 ÷ 21.74 = 2.04 | Agrees (calculation) |
| share of the sleep-and-wait interval | about 40 %, about 5 and a half minutes | 130 ÷ 334.3 = 0.39. Real time 742.8 − 415.9 = 326.9 s | Agrees (calculation) |
| match with `make linux` | 14 lines the same | `diff` of the `@@PC` lines of the two logs: the first 14 lines match, they differ from line 15 (140 million) | Agrees |
| match with the saved point | 334 348 446 − 20 000 = 334 328 446 | the restore message of 13-1, `restored at cycle 334328446` | Agrees |
| time on a real board | right-hand column | needs a board | out of scope |

## Sources

- Original work. The model that made the log is [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0) fd1efd5.
  The tool that picks out the milestones is `sim/03-boot-milestones.py` of this exercise
- The `@@PC`, `@@IRQ` and `@@SD` lines and the final summary are original to the testbench `SIM/SIM_BIOS/tb_BIOS.sv` of
  [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0) (`+pcmon`). `cores/mmrisc2/tb_mmrisc2.sv` of soft-fpga-riscv-linux inherits them
- Characters in the log: [OpenSBI](https://github.com/riscv-software-src/opensbi) (BSD-2-Clause), the Linux kernel (GPL-2.0; source at the
  [mmRISC-2 Release](https://github.com/munetomo-maruyama/mmRISC-2/releases/tag/linux-src-4929f78c004e)), BusyBox (GPL-2.0)
- See also: [RISC-V Kernel Boot Requirements and Constraints](https://docs.kernel.org/arch/riscv/boot.html) (what the kernel assumes at boot)
