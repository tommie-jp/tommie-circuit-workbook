---
book: fpga
chapter: 13
id: 13-12
title: The Wait from init to the Shell — Sleeping to the Next Tick after Each SD Read
tier: 300
source: 自作 (道具は tommie-jp/soft-fpga-riscv-linux、Apache-2.0。コアと SD カードのモデルは mmRISC-2 (Munetomo Maruyama、Apache-2.0)。動かす Linux は GPL-2.0、OpenSBI は BSD-2-Clause、BusyBox は GPL-2.0。Linux のドライバのソースは読んで引くだけで、この題には写さない)
board: —
device: SIM
ja: f9cad6b812f9f73bf64da3a598b8cda9d549f1ca
---

# 13-12 The Wait from init to the Shell — Sleeping to the Next Tick after Each SD Read

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC and nothing is built; it uses the save file of 13-6 as it is and only adds how to measure.

> [!NOTE]
> The numbers in this exercise were taken with the Verilator model on the PC and its Wasm version (Node) (2026-11-11). It has not been run on a real FPGA board.

Reading the boot log in 13-3 showed that during the 130 million clocks from init starting to the shell appearing, the CPU advanced only one instruction per 11 clocks.
That is 5 and a half minutes of real time, about 40 % of the boot spent "waiting". Meanwhile only the SD card interrupts kept rising without a break.

In this exercise you find out what it is waiting for. The answer first:

- It is not waiting for the SD card itself. The card finishes passing 4 KB in about 0.4 ms (milliseconds)
- The kernel waits for a short command it issues after each read (done in 4 µs (microseconds)) by "sleeping 5 µs", and 3 times out of 4 that sleep stretches to the next tick (the timer interrupt every 10 ms)
- This happens because this kernel is configured to count time only in ticks of 100 a second

Starting from the save file of 13-6, you can reproduce the same waiting for just one second and measure it, without redoing the 14-minute boot.

## The kernel's time tick

Linux advances its time by taking a timer interrupt `HZ` times a second. One of these is called a tick.
The configuration of the kernel that comes with mmRISC-2 (`LitexSystem/software/boot/linux.config`) is as follows.

| Setting | Value | Meaning |
| --- | --- | --- |
| `CONFIG_HZ` | 100 | a tick every 10 ms |
| `CONFIG_HZ_PERIODIC` | y | ticks do not stop even when idle |
| `CONFIG_HIGH_RES_TIMERS` | not set | no timer finer than the tick |

In a kernel with no high-resolution timer, even if you ask to "sleep 5 µs", you are woken at the next tick.
The sleep lasts not the requested length but the rest of the time to the next tick (0 to 10 ms).

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/12-init-to-shell-wait.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The path of an SD card read and the path that counts time

rectangle "init, shell (BusyBox)\nread()" as U #FFF8E1
rectangle "page cache and\nblock layer" as BLK #E6F4EA
rectangle "MMC layer and\ndriver litex_mmc" as DRV #E6F4EA
rectangle "SD card model\n(command 4 µs, 4 KB in about 0.4 ms)" as SD
rectangle "PLIC\n(external interrupts)" as PLIC
rectangle "CPU timer (Sstc)\ntick every 10 ms" as TMR
rectangle "scheduler\n(sleep, wake)" as SCH #E6F4EA

U --> BLK
BLK --> DRV : read request
DRV --> SD : command
SD --> PLIC : data-done interrupt
PLIC --> DRV
DRV --> SCH : sleep and wait
TMR --> SCH : wake at the tick
@enduml
```

</details>

- The SD card interrupt is an external interrupt through the PLIC (trap cause 9). The tick is the timer inside the CPU (`stimecmp` of Sstc), cause 5. In the Logic Analyzer's ring the two can be told apart by trap cause (13-9)
- The model clock is 50 MHz. 10 ms is 500 000 clocks, which takes about 1.3 seconds in the simulation on the PC

## Procedure

### Making it read the SD card from the saved point

Start from the save file of 13-6, drop the cache, and read the SD card directly. Read twice and compare the case with nothing in the cache with the case where it is in the cache.

```bash
# bash on WSL2
cd soft-fpga-riscv-linux
printf '%s\n' 'cat /proc/interrupts' \
  'echo 3 > /proc/sys/vm/drop_caches' \
  'time dd if=/dev/mmcblk0 of=/dev/null bs=4096 count=64' \
  'cat /proc/interrupts' \
  'time dd if=/dev/mmcblk0 of=/dev/null bs=4096 count=64' \
  'cat /proc/interrupts' | make restore
```

```text
# time dd if=/dev/mmcblk0 of=/dev/null bs=4096 count=64
64+0 records in
64+0 records out
real    0m 0.98s
user    0m 0.04s
sys     0m 0.08s
# cat /proc/interrupts
            CPU0       
  10:        752  RISC-V INTC    5 Edge      riscv-timer
  12:        339  SiFive PLIC    1 Edge      liteuart
  15:        543  SiFive PLIC    4 Edge      litex-mmc
# time dd if=/dev/mmcblk0 of=/dev/null bs=4096 count=64
64+0 records in
64+0 records out
real    0m 0.04s
user    0m 0.00s
sys     0m 0.04s
```

(An excerpt. The `@@` lines and the zero rows of the interrupt table are left out. `litex-mmc` before the first `dd` was 379)

The `time` values are time inside the model. On the PC this first `dd` takes about 2 minutes.

### Taking the time of each read

`time` does not give the breakdown, so run the Wasm version of the model (13-8) in Node and read the Logic Analyzer's ring at every clock.
`sim/12-sd-read-trace.mjs` of this exercise picks up the following times, from typing the `dd` line until the prompt returns, and writes them as CSV.

- the SD card model started, the command finished, the data finished (the SD state and the two "done" bits in word 9 of the ring)
- the traps for S-mode external interrupts and timer interrupts (trap and cause in word 0)

```bash
# bash on WSL2
SIM_MJS=soft-fpga-riscv-linux/build/mmrisc2/wasm/sim.mjs \
  node sim/12-sd-read-trace.mjs soft-fpga-riscv-linux/state/mmrisc2-67c16bf6.state.gz > reads.csv
```

```text
dd line to prompt: 58133808 clocks = 1162.7 ms of model time
SD commands: 290, with a data transfer: 145
retired 5333785 in 58133808 recorded clocks (0.092 per clock), wfi retired 138
S timer interrupts: 116, interval [ms]: n=115 mean=10.000 median=10.000 min=9.911 max=10.086
start -> cmd done [ms]: n=290 mean=0.004 median=0.004 min=0.004 max=0.004
start -> data done [ms]: n=145 mean=0.411 median=0.411 min=0.398 max=0.428
```

(An excerpt. It runs about 58 million clocks 2000 at a time and reads the ring, so it takes about 3 minutes in Node)

## What the results show

### A read that is not in the cache is 25 times slower

| Run | Time inside the model (`real`) | SD card interrupts |
| --- | --- | --- |
| 1st (not in the cache) | 0.98 s | 379 → 543 (164) |
| 2nd (in the cache) | 0.04 s | no increase |

Reading the same 256 KB takes 0.98 seconds when it goes all the way to the SD card and 0.04 seconds from the cache in main memory.
`user` and `sys` add up to only 0.12 seconds, so the remaining 0.86 seconds or so of the first run is time `dd` spent waiting without using the CPU.
The 164 include the reads for running the `cat /proc/interrupts` after it. For the `dd` line alone it was 145 (counted below).

### The SD card finishes passing in 0.4 ms

Taken from the ring, there were 290 commands to the SD card during the one `dd` line, alternating one read that carries data and one command with no data (145 pairs).

| Interval | Time (median of 145) |
| --- | --- |
| issue the read command → command done | 0.004 ms (200 clocks) |
| issue the read command → data done | 0.411 ms |
| data done → S-mode external interrupt | 0.007 ms |
| data done → next command (with no data) | 0.226 ms |
| issue the command with no data → done | 0.004 ms |

- One read is 4 KB (`b2m 4096/4096` in the `@@SD` line of the log, 13-3). The SD card model passes 4 bytes in 16 clocks, so 4 KB is 16,384 clocks (0.33 ms).
  Adding the waits between blocks and the time to write to main memory makes 0.41 ms
- The interrupt comes right after "data done". The kernel wakes on the interrupt and issues the next command 0.23 ms later. **It does not sleep in the read itself**
- Which number the command with no data is was not checked. From the flow of the driver it is taken to be the stop command (CMD12) that ends a multiple-block read
- 145 pairs are more than the 256 KB `dd` asked for (64 pairs). Because the cache was dropped, BusyBox itself, which runs `dd`, is also read again from the SD card (the breakdown was not checked)

The SD card works about 0.42 ms per pair, about 60 ms for 145 pairs. That is only 5 % of the 1163 ms of the one `dd` line.

### The wait is "until the next tick" after the SD card finishes a pair

The time from the SD card finishing a pair (a read and the command after it) to the next pair starting was split up for the 145 pairs.

| What happens before the next pair | Pairs | Pair period (median) |
| --- | --- | --- |
| nothing happens until a timer interrupt comes | 110 | 9.995 ms |
| the next pair starts at once | 34 | 0.897 ms |
| (the last pair) | 1 | — |

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/logic/12-init-to-shell-wait.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 5 SD reads and the wait to the next tick
device: generic
time: 2ms/div
start: 40ms
axis: ms
signals:
  SD_RD: edges 0s=0 41.967ms=1 42.3948ms=0 42.9505ms=1 43.3612ms=0 44.06ms=1 44.4712ms=0 44.9589ms=1 45.3694ms=0 53.9788ms=1 54.3891ms=0
  SD_STOP: edges 0s=0 42.6591ms=1 42.8091ms=0 43.783ms=1 43.933ms=0 44.6918ms=1 44.8418ms=0 45.59ms=1 45.74ms=0 54.614ms=1 54.764ms=0
  IRQ_SD: edges 0s=0 42.4322ms=1 42.5822ms=0 43.3614ms=1 43.5114ms=0 44.4718ms=1 44.6218ms=0 45.3695ms=1 45.5195ms=0 54.4006ms=1 54.5506ms=0
  IRQ_TIMER: edges 0s=0 43.4985ms=1 43.6485ms=0 53.4327ms=1 53.5827ms=0
cursors: [45.59ms, 53.4327ms]
trigger: IRQ_TIMER rising at 53.4327ms
```

</details>

- `SD_RD` is from issuing the read command to data done. `SD_STOP` is the command with no data, `IRQ_SD` the S-mode external interrupt and `IRQ_TIMER` the timer interrupt (tick).
  The bottom 3 are really events of a few µs, drawn 0.15 ms wide so that they can be seen. The time axis is measured from typing the `dd` line
- The 4 pairs on the left follow one another with no gap (0.9 ms per pair)
- From after the 4th pair (X1 = 45.59 ms) to the next tick (X2 = 53.43 ms) is 7.84 ms in which neither the SD card nor the CPU does anything. The next pair starts 0.55 ms after the tick
- Ticks come every 10.000 ms: 3.43 ms, 13.43 ms, 23.43 ms, … (the mean of 116 intervals; some are 0.07 ms late, as at 43.50 ms)

Adding up "from finishing a pair to the tick" for the 110 pairs gives 917 ms. 79 % of the 1163 ms of the one `dd` line is this wait.
The rest is the 60 ms the SD card works, the 38 ms from typing the line to the first read, and the time the kernel and `dd` spend advancing instructions.

Meanwhile the CPU retires only 0.092 instructions per clock (one instruction per 11 clocks). That is the same rate as the "one instruction per 11.0 clocks" read from the boot log in 13-3.

### It sleeps where it checks "done" for the command with no data

Where it sleeps was checked by function name. The kernel has `CONFIG_KALLSYMS=y`, so looking up `/proc/kallsyms` from the shell inside the model gives the addresses of functions.

```bash
# the Linux shell inside the model
grep -F -w -e usleep_range_state -e schedule -e litex_mmc_send_cmd \
  -e litex_mmc_sdcard_wait_done -e mmc_request_done -e wait_for_completion /proc/kallsyms
```

(Typed inside the model. The names are only some of them; 24 were actually looked up. It searches 25,640 lines from end to end, so it takes about 20 minutes on the PC)

Run the script with those addresses in `FUNCS`, and the CSV gets which functions had their first instruction retire between issuing a command and the next command.

| Command | Functions entered (in order) | Count |
| --- | --- | --- |
| read | `litex_mmc_send_cmd` → `wait_for_completion` → `schedule` → (interrupt) `litex_mmc_interrupt` → `litex_mmc_sdcard_wait_done` | all 145 |
| command with no data, waited to the tick | `litex_mmc_send_cmd` → `litex_mmc_sdcard_wait_done` → `usleep_range_state` → `schedule` → (tick) → `mmc_request_done` | 109 of 110 |
| command with no data, did not wait | `litex_mmc_send_cmd` → `litex_mmc_sdcard_wait_done` → `mmc_request_done` | all 34 |

Put together with the flow of the driver (`drivers/mmc/host/litex_mmc.c`), it reads like this.

1. A read command sleeps waiting for the interrupt (`wait_for_completion`). The SD card model raises the interrupt at "data done", so everything is finished when it wakes.
   The following check for "done" (`litex_mmc_sdcard_wait_done`) passes the first time and does not sleep
2. A command with no data does not use the interrupt. The driver reads the "done" register, and if it is not done yet, sleeps 5 µs and reads again (`SD_SLEEP_US` of `readx_poll_timeout`)
3. The command finishes 200 clocks (4 µs) after it is issued. The driver's first read is often earlier than that, sees "not yet" and enters `usleep_range_state`
4. With no high-resolution timer, the 5 µs sleep stretches to the next tick. The 7.84 ms from X1 to X2 in Fig. 2 is this

- The functions in the table are the main ones of the 24 addresses passed. The script splits rows where the SD card starts, so in the CSV the start of `litex_mmc_send_cmd` lands at the end of the previous row
- The 110 waits had 2,614 to 2,624 instructions (median 2,624) retired between issuing the command and the tick, almost the same every time. This shows that the path to the sleep is the same every time
- The 34 that did not wait are those where the first read saw "done". Why only those were in time was not checked (the instructions retired in the 200 clocks after issuing the command were 137 to 140 in both cases, no difference)
- One of the 110 did not enter `usleep_range_state`. It is taken to be one that happened to cross a tick for another reason

So the source of the wait is the design "wait for a job done in 4 µs by sleeping 5 µs", and combined with a kernel whose shortest sleep is 10 ms, 4 µs becomes up to 10 ms.

### Applying it to the boot

In the log of 13-3, from clock 160 million where init starts to clock 290 million, the SD card interrupts rose from 14 to 347, by 333.
There is one interrupt per read, so one read takes 390 000 clocks, 7.8 ms of time inside the model.
That is almost the same as the value measured with `dd` (1106 ms ÷ 145 = 7.6 ms per pair).

| | Boot (init → clock 290 million) | One `dd` line |
| --- | --- | --- |
| number of reads | 333 | 145 |
| time inside the model | 2.6 s (130 million clocks) | 1.106 s (from the first read to the last) |
| per read | 7.8 ms | 7.6 ms |
| instruction progress | one instruction per 11.0 clocks | one instruction per 10.9 clocks |

- One read is shorter than the 10 ms tick because about 1 pair in 4 follows on without waiting
- The SD card's working time alone would be 0.14 seconds (7 million clocks) for 333 reads. Without the wait, this stretch is expected to shrink from 130 million clocks to about 20 million clocks (an estimate, taking the time other than the wait as 17 %, the same as `dd`)
- A real board should wait the same way, since the kernel and the driver are the same and the SD card speed has almost no effect on the wait (not checked on a board)

### If it were to be fixed

| Measure | Effect | How this book handles it |
| --- | --- | --- |
| start from the saved point (13-6) | the boot happens only once. The wait does not go away, but it no longer matters | adopted |
| on the simulation side, skip the stretch where the CPU sleeps in `wfi` and nothing happens until the next interrupt | the waiting clocks need not be run. The SD card and UART models run on the clock, so it takes care to judge how long can be skipped | not done |
| rebuild the kernel with `CONFIG_HIGH_RES_TIMERS=y` | the 5 µs sleep is expected to take 5 µs | not done (the kernel is the one that comes with mmRISC-2, used as it is) |
| in the driver, read again without sleeping for a command with no data | the 4 µs wait is expected to take 4 µs | not done (it means changing the main body of Linux) |

In a slow simulation, "10 ms once" becomes 1.3 seconds on the PC. What is 2.6 seconds for 333 reads on a real board becomes 5 and a half minutes in simulation.
A small wait in the software appears stretched by the speed ratio of the simulation (about 1/130). This always comes with running an OS on an RTL simulation.

## Values to check

soft-fpga-riscv-linux fd1efd5 (mmRISC-2 Rev.02-4-gc9587f7) built with Verilator 5.042 and run from the save file `mmrisc2-67c16bf6.state` (2026-11-11).

| What to look at | Value | Kind |
| --- | --- | --- |
| kernel tick | `CONFIG_HZ=100`, no high-resolution timer | checked in the configuration file |
| interval of timer interrupts | 10.000 ms (mean of 115; 9.911 to 10.086 ms) | checked by running |
| `dd` 256 KB, not in the cache | `real` 0.98 s, 164 SD interrupts | checked by running |
| the same, in the cache | `real` 0.04 s, 0 interrupts | checked by running |
| read command → data done | 0.411 ms (0.398 to 0.428 ms) | checked by running |
| command → command done | 0.004 ms (200 clocks) | checked by running |
| pairs that waited to the tick after finishing | 110 of 145 | checked by running |
| period of the pairs that waited | 9.995 ms (median) | checked by running |
| period of the pairs that did not wait | 0.897 ms (median) | checked by running |
| total wait | 917 ms (79 % of 1163 ms) | checked by running |
| X1 → X2 in Fig. 2 | 7.84 ms | checked by running |
| instruction progress while waiting | 0.092 instructions per clock | checked by running |
| functions entered when it waited | `litex_mmc_sdcard_wait_done` → `usleep_range_state` → `schedule` (109 of 110) | checked by running |
| when it did not wait | does not enter `usleep_range_state` (all 34) | checked by running |
| from issuing the command to sleeping | 2,614 to 2,624 instructions retired | checked by running |
| per read in the boot | 7.8 ms (390 000 clocks) | calculated from the log of 13-3 |

## Verification by simulation (including items out of scope)

The 2 steps of the procedure and one run with the function addresses were done, and the CSV of `sim/12-sd-read-trace.mjs` was totaled and compared with the numbers in the text (2026-11-11).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| `CONFIG_HZ` and the high-resolution timer | 100, not set | `CONFIG_HZ=100`, `CONFIG_HZ_PERIODIC=y`, `# CONFIG_HIGH_RES_TIMERS is not set` in `linux.config` | Agrees |
| `real` of `dd` | 0.98 s and 0.04 s | the same on the PC model | Agrees |
| SD interrupts | 379 → 543 → 543 | the same in `/proc/interrupts` | Agrees |
| number of commands | 290 (145 pairs, alternating) | in the CSV, rows with and without data alternate | Agrees |
| pairs that waited and did not | 110, 34 | the same, counting the CSV rows that "have a timer interrupt before the next command" | Agrees |
| total wait | 917 ms | sum of (timer interrupt − command done) for the 110 pairs: 917.2 ms | Agrees |
| tick interval | 10.000 ms | mean of the intervals of 116 interrupts | Agrees |
| times in Fig. 2 | rows 3 to 11 of the CSV | cursor reading of `logic-fence check` ΔX (Δ is delta) = 7.843 ms | Agrees |
| the sleeping function | `usleep_range_state` only when it waited | ran with the `/proc/kallsyms` addresses in `FUNCS` (`usleep_range_state` at `ffffffff805dd15e`, `litex_mmc_sdcard_wait_done` at `ffffffff80445264` and so on, 24 in all) and counted the last column of the CSV | Agrees |
| how the driver waits | a command with no data does not use the interrupt; it sleeps 5 µs and reads again | checked by reading `litex_mmc_send_cmd()` and `SD_SLEEP_US` in `litex_mmc.c` (master version. The model's kernel is 7.2.0-rc2, and whether the lines are the same was not checked) | checked in the documents |
| time to pass 4 KB | 0.33 ms | 4096 ÷ 4 × 16 = 16,384 clocks ÷ 50 MHz = 0.328 ms (`WORD_CYCLES = 16` in `SD_MODEL.sv`) | Agrees (calculation) |
| per read in the boot | 7.8 ms | 130 million ÷ 333 = 390 000 clocks = 7.8 ms | Agrees (calculation) |
| per read in `dd` | 7.6 ms | (1144.68 − 38.31) ÷ 145 = 7.63 ms | Agrees (calculation) |
| how a real board waits | should be the same | needs a board | out of scope |
| kernel with `HIGH_RES_TIMERS=y` | the wait is expected to go away | the kernel was not rebuilt | out of scope |

## Sources

- Original work. The tools that run the model are [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0)
- Core, SD card model (`SIM/SIM_BIOS/SD_MODEL.sv`) and kernel configuration (`LitexSystem/software/boot/linux.config`): [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0)
- SD card driver: Linux [drivers/mmc/host/litex_mmc.c](https://github.com/torvalds/linux/blob/master/drivers/mmc/host/litex_mmc.c) (GPL-2.0). `litex_mmc_send_cmd()` and `SD_SLEEP_US`
- `readx_poll_timeout()`, which waits for done: Linux [include/linux/iopoll.h](https://github.com/torvalds/linux/blob/master/include/linux/iopoll.h)
- How sleep functions relate to the tick: the Linux documents [Delay and sleep mechanisms](https://docs.kernel.org/timers/delay_sleep_functions.html) and [High resolution timers and dynamic ticks design notes](https://docs.kernel.org/timers/highres.html)
- The circuit the SD card model follows: [core.py of litesdcard](https://github.com/enjoy-digital/litesdcard/blob/master/litesdcard/core.py) (BSD-2-Clause)
