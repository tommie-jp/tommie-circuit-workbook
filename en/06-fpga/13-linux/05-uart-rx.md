---
book: fpga
chapter: 13
id: 13-5
title: Add UART Receive to the Model — How a Typed Character Reaches the Shell
tier: 300
source: 自作 (道具は tommie-jp/soft-fpga-riscv-linux、Apache-2.0。受信を足した LITEX_PERIPH_RX.sv は mmRISC-2 (Munetomo Maruyama、Apache-2.0) の LITEX_PERIPH.sv から派生した。レジスタの並びは LiteX の liteuart (BSD-2-Clause) に合わせた。モデルが起こす Linux は GPL-2.0、OpenSBI は BSD-2-Clause、BusyBox は GPL-2.0。どれもこの題には写さない)
board: —
device: SIM
ja: 167db8fab958baf44fcecd18201af01a773742a3
---

# 13-5 Add UART Receive to the Model — How a Typed Character Reaches the Shell

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC, so there is nothing to build.

The model up to 13-4 boots Linux and stops where the shell prompt appears. To go past the prompt, you must be able to type characters.
But the peripheral model that comes with the mmRISC-2 testbench (`LITEX_PERIPH.sv`) has only UART transmit; receive always returns "empty".
It is a model for checking the boot, so that was enough.

In this exercise you

1. add a receive FIFO to the peripheral model (`periph/litex/LITEX_PERIPH_RX.sv`)
2. connect the PC's standard input to that FIFO in `main.cpp`
3. count the clocks as one typed character goes interrupt → kernel → shell → echo

The UART made in 7-1 and 7-2 put bits on the line one at a time and read the middle of each with a 16x clock.
What is added here is the next layer: the registers, FIFO and interrupt seen from the CPU bus. The bits on the line are not modeled (see "There is no bit line" below).

## How receive is built

The UART of a LiteX SoC (liteuart) appears to the CPU as the following 8 registers. In the mmRISC-2 SoC they sit every 4 bytes from `0x1200_4800`.

| Address (+) | Name | Read | Write |
| --- | --- | --- | --- |
| `00` | `rxtx` | the character at the head of the receive FIFO | put one character into the transmit FIFO |
| `04` | `txfull` | 1 if the transmit FIFO is full | — |
| `08` | `rxempty` | 1 if the receive FIFO is empty | — |
| `0C` | `ev_status` | bit 0 transmit has space, bit 1 receive has a character | — |
| `10` | `ev_pending` | the same value | writing 1 to bit 1 removes one character from the receive FIFO |
| `14` | `ev_enable` | events allowed to interrupt (bit 0 transmit, bit 1 receive) | the same |
| `18` | `txempty` | 1 if the transmit FIFO is empty | — |
| `1C` | `rxfull` | 1 if the receive FIFO is full | — |

What was added is a 16-character FIFO and the receive-side reads and writes of the table. Putting into and taking out of the FIFO takes these 5 lines.

```systemverilog
// accept up to 1 character per clock
if (rx_valid && rx_ready) rx_fifo[rx_rd + 4'(rx_count)] <= rx_data;
if (rx_pop && !rx_empty)  rx_rd <= rx_rd + 4'd1;
rx_count <= rx_count + ((rx_valid && rx_ready) ? 5'd1 : 5'd0)
                     - ((rx_pop && !rx_empty) ? 5'd1 : 5'd0);
```

- `rx_valid`, `rx_data` and `rx_ready` connect to the top ports `uart_rx_*` (the table of 13-4). `rx_ready` is 1 while the FIFO is not full
- `rx_pop` is 1 in the clock where the CPU writes 1 to bit 1 of `ev_pending`
- The interrupt line is `uart_irq = |(ev_status & ev_enable)`. While the FIFO has a character, the receive event stays up (a level-triggered interrupt).
  This line connects to input 1 of the PLIC (the circuit that gathers interrupts) and reaches the kernel as an S-mode external interrupt (cause 9)

When an interrupt comes, the Linux driver (`drivers/tty/serial/liteuart.c`) reads `rxtx` and writes the receive bit to `ev_pending`, over and over while `rxempty` is 0.
Reading alone does not advance the FIFO; only the write brings the next character to the head. The model follows this procedure.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/05-uart-rx.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Path of a typed character — standard input to the receive FIFO, interrupt, shell, echo

rectangle "PC standard input\n(terminal, pipe, /dev/null)" as IN
rectangle "sim/console.cpp\nputs the terminal in raw mode\ndrops cursor position answers" as CON #E6F4EA
rectangle "sim/main.cpp\nwaits for the prompt, one character at a time\nuart_rx_valid / data" as MAIN #E6F4EA
rectangle "LITEX_PERIPH_RX\nreceive FIFO (16 characters)\nrxtx, rxempty, ev_pending" as RX #FFF8E1
rectangle "PLIC input 1\n→ S-mode external interrupt" as PLIC #FFF8E1
rectangle "Linux\nliteuart → tty" as K
rectangle "BusyBox ash\nread() / write()" as SH
rectangle "transmit FIFO (16 characters)\nuart_tx_valid / data" as TX #FFF8E1
rectangle "PC standard output" as OUT

IN --> CON
CON --> MAIN
MAIN --> RX : one character in a clock\nwhere uart_rx_ready is 1
RX --> PLIC : uart_irq
PLIC --> K : trap
K --> RX : reads rxtx,\nwrites ev_pending
K --> SH : read() returns
SH --> K : write() (echo)
K --> TX : writes rxtx
TX --> OUT : main.cpp calls\nputchar()
@enduml
```

</details>

### There is no bit line

The UART of this model has no start bit and no stop bit. A character enters the FIFO in a one-clock handshake (`valid` and `ready`),
and on the sending side one character leaves the FIFO every number of clocks set by `+uart_cycles`.

| | Real SoC (50 MHz, 115 200 bps) | This model |
| --- | --- | --- |
| one transmitted character | 4 340 clocks (the upstream default `+uart_cycles`; 86.8 µs (microseconds) for 10 bits) | 20 clocks (`+uart_cycles=20`) |
| one received character | the same | 1 clock |

- Transmit is made 217 times faster to shorten the time to print the boot log (the same value as upstream `make linux`). The kernel writes after checking for space in the transmit FIFO, so no characters are lost even when it is fast
- Receive takes one character per clock. The FIFO holds 16 characters; while it is full, `uart_rx_ready` is 0 and `main.cpp` waits without passing the next character. No characters are lost
- Topics where the bit width matters (baud rate error, 7-6) cannot be tried on this model

## How standard input is passed

`main.cpp` passes no characters until the first prompt appears (so the booting kernel does not read them). After that, it passes them in one of 3 ways depending on the kind of standard input.

| Standard input | Behavior | Use |
| --- | --- | --- |
| empty (`< /dev/null`) | stops at the first prompt | measuring the boot time (13-2) |
| pipe or file | passes one line each time a prompt appears, and stops at the prompt after everything is passed | typing fixed lines to get numbers |
| terminal | puts it in raw mode and passes typed characters as they are. Ends with `Ctrl-]` | interactive use |

Waiting for the prompt uses `stop_code` from 13-4. It is 1 only while the tail of the sent characters is the prompt (newline, `#`, space), and goes back to 0 when the next character goes out.
"`stop_code` is 1" alone is not enough as the condition to pass a line, because until the echo of the first character of the passed line comes out, the previous prompt is still at the tail.
So "since the last character was passed, `stop_code` has been seen at 0 once" is added to the condition. Without it, the second line is passed too early, and it stops at the following prompt as "everything passed"
(the first line goes through, and it ends without the output of the second line).

Linux does the terminal echo. The PC terminal is in raw mode and does not show typed characters by itself. The time until a typed character appears on the screen is the speed of the model as it is.

### Not passing the cursor position answer

Each time it prints the prompt, BusyBox ash asks the terminal for the cursor position (`ESC[6n`). The terminal answers `ESC[row;columnR`.
When this answer was passed to the model, characters typed right after it were thrown away for a while, and the first line vanished.
Characters typed within 1.3 million clocks of model time after the answer was passed were thrown away; 4 million clocks later they went through (measured on 2026-10-30).
The boundary is around 50 ms (2.5 million clocks), which looks like the time ash's line editing waits after the answer (the inside of BusyBox was not checked).

On real hardware, a person almost never types within 50 ms. The simulation is about 130 times slower than real hardware, so on the PC it becomes about 6 seconds in which typed characters vanish.
`console.cpp` drops the characters from the terminal that have the form `ESC[digits;digitsR`. ash works normally without the answer.

## Procedure

Run it in the same public repository as 13-4. Typing from the boot means a 14-minute wait, so use the procedure that starts from the saved point of 13-6 first (how to make the save file is in 13-6).

```bash
# bash on WSL2
printf 'ls /\ncat /proc/cpuinfo\n' | make restore   # type 2 lines and stop at the last prompt
make restore                                         # interactive from the terminal. Ctrl-] ends it
```

To count the clocks of one character, use `sim/05-uart-rx-key.mjs` of this exercise. It runs the Wasm version of the model (13-8) in Node one clock at a time
and reads receive, the interrupt line, traps, privilege mode and transmit from the record for the Logic Analyzer (13-9).

```bash
# bash on WSL2
make wasm-restore            # make the Wasm model and the gzipped save file (once only)
REPO=$PWD node <sim of this exercise>/05-uart-rx-key.mjs 'ls /'
```

```text
mmrisc2-67c16bf6.state.gz: restored at cycle 334328446, first char at cycle 337328446 (SETTLE 3000000)
+0      rx  'l' enters the RX FIFO (clock 0 after the send)
+1  irq lines 0000 -> 1000 (bit 3 S ext, 2 M ext, 1 M timer, 0 M soft), priv 1
+134  trap interrupt cause 9, to S, from priv 1, epc 805d583e
+881  irq lines 1000 -> 0000 (bit 3 S ext, 2 M ext, 1 M timer, 0 M soft), priv 1
+13961  irq lines 0000 -> 1000 (bit 3 S ext, 2 M ext, 1 M timer, 0 M soft), priv 1
+14870  trap interrupt cause 9, to S, from priv 1, epc 805ddc58
+15704  irq lines 1000 -> 0000 (bit 3 S ext, 2 M ext, 1 M timer, 0 M soft), priv 1
+32210  priv S -> U
+32540  trap exception cause 8, to S, from priv 0, epc b5922
+32541  priv U -> S
+36490  priv S -> U
+37339  trap exception cause 8, to S, from priv 0, epc b5922
+37340  priv U -> S
+40762  irq lines 0000 -> 1000 (bit 3 S ext, 2 M ext, 1 M timer, 0 M soft), priv 1
+41731  trap interrupt cause 9, to S, from priv 1, epc 805ddc58
+42636  irq lines 1000 -> 0000 (bit 3 S ext, 2 M ext, 1 M timer, 0 M soft), priv 1
+43608  tx  'l' leaves the TX FIFO (echo)
first char: irq +1, trap +134, echo +43608 clocks (5 traps before the echo)
rest of the line: 4 chars entered the RX FIFO in 4 consecutive clocks: yes
newline at cycle 337372059; first output +48857, prompt +2757246 clocks; 178 chars out
```

`SETTLE` is the number of clocks run after the restore before the first character is passed. After waiting the default 3 million clocks, the shell is asleep in `read()` and the CPU is waiting for an interrupt.
The `+` numbers at the head are clocks counted from the rising edge where the character entered the receive FIFO.

## What the results show

### From the character entering to the trap

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/logic/05-uart-rx-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Character in, IRQ next clock, trap at 134
device: generic
window: 3us
start: -200ns
signals:
  uart_rx_valid: dio0 edges -200ns=0 -20ns=1 0s=0
  rx_has_char: dio1 edges -200ns=0 0s=1
  irq_s_ext: dio2 edges -200ns=0 20ns=1
  trap: dio3 edges -200ns=0 2.68us=1 2.7us=0
cursors: [0s, 2.68us]
```

</details>

The times in the figure are drawn at the 50 MHz the SoC assumes (20 ns per clock). The 10 ns of the 13-4 figures is the step of the testbench's `$time` and has no effect on the circuit.
The clock line is not drawn, because with 150 clocks on one screen it becomes a solid fill.

- `main.cpp` raises `uart_rx_valid` for one clock only. At the rising edge at 0 s (X1) the character enters the FIFO and `rx_has_char` (bit 1 of `ev_status`; a line for the explanation) becomes 1
- `irq_s_ext` (the S-mode external interrupt line to the core, bit 3 of `obs_irq`) rises at the next clock. That is one register stage inside the PLIC
- `trap` is at clock 134 (2.68 µs, X2). It enters S mode with cause 9 (S-mode external interrupt).
  The breakdown of the 133 clocks from the interrupt line rising to the trap (time for the sleeping core to wake, cleanup of the instructions in the pipeline) was not checked separately
- 13-9 looks at the same place as waveforms in the browser's Logic Analyzer

### From the trap to the echo

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/logic/05-uart-rx-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 43608 clocks to echo, 3 IRQs, 2 user mode
device: generic
window: 1ms
start: -50us
signals:
  irq_s_ext: dio0 edges -50us=0 20ns=1 17.62us=0 279.22us=1 314.08us=0 815.24us=1 852.72us=0
  user_mode: dio1 edges -50us=0 644.2us=1 650.82us=0 729.8us=1 746.8us=0
  uart_tx: dio2 edges -50us=0 872.16us=1
cursors: [0s, 872.16us]
```

</details>

| Clock | Time (50 MHz) | Event |
| --- | --- | --- |
| 0 (X1) | 0 | `l` enters the receive FIFO |
| +1 | 20 ns | the S-mode external interrupt line rises |
| +134 | 2.68 µs | trap (cause 9), to the kernel's interrupt entry |
| +881 | 17.62 µs | the interrupt line falls (the driver read the character and removed it from the FIFO) |
| +13 961 to +15 704 | 279 to 314 µs | second external interrupt (trap at +14 870) |
| +32 210 | 644.2 µs | back to user mode (ash wakes from `read()`) |
| +32 540 | 650.8 µs | `ecall` from user mode (cause 8). It runs only 330 clocks and goes back to the kernel |
| +36 490 to +37 339 | 730 to 747 µs | second user mode and `ecall` |
| +40 762 to +42 636 | 815 to 853 µs | third external interrupt (trap at +41 731) |
| +43 608 (X2) | 872.16 µs | `l` leaves the transmit FIFO (echo) |

- `user_mode` is 1 while the privilege mode of the last retired instruction is U. `uart_tx` is drawn as 1 from the rising edge where the echo character went out (the real `uart_tx_valid` is a one-clock pulse)
- The echo of one character takes 43 608 clocks, 0.87 ms on real 50 MHz hardware. Of that, user mode is 330 + 849 = 1 179 clocks (2.7 %); the rest is inside the kernel
- Which system calls the 2 `ecall`s are was not checked (it reads as ash returning the read character with `write()`).
  Where the second and third external interrupts come from was not checked either (input 1 of the PLIC is the UART, so they are taken to be transmit events)
- The PC runs about 390 000 clocks a second, so 43 608 clocks is about 0.11 seconds. A typed character appears on the screen almost at once

### Typing one line

The other 4 characters (`s`, space, `/`, newline) entered the FIFO in the next 4 clocks. That is orders of magnitude faster than a person types, but nothing is lost while it fits in the 16-character FIFO.
From the newline entering to the first character of the `ls /` output took 48 857 clocks (0.98 ms), and to the next prompt 2 757 246 clocks (55 ms).
On the PC that is about 7 seconds. The echo is fast and the command is slow, because `ls` loads a program from the disk and makes a new process; 13-10 looks inside that.

## Values to check

fd1efd5 of the public repository (mmRISC-2 `Rev.02-4-gc9587f7`) built with Verilator 5.042 and run from the saved state `mmrisc2-67c16bf6.state` (2026-11-11).

| What to look at | Value | Kind |
| --- | --- | --- |
| depth of the receive FIFO | 16 characters | read from the source |
| one received character | 1 clock. 4 characters entered in 4 consecutive clocks | checked by running |
| one transmitted character | 20 clocks (`+uart_cycles=20`). The upstream default is 4 340 clocks | read from the source |
| from the character entering to the interrupt line | 1 clock | checked by running |
| from the character entering to the trap | 134 clocks (2.68 µs), cause 9, to S mode | checked by running |
| from the character entering to the echo | 43 608 clocks (0.87 ms), 5 traps meanwhile (3 interrupts, 2 `ecall`s) | checked by running |
| of that, user mode | 1 179 clocks (2.7 %) | checked by running |
| from the newline to the first character of `ls /` | 48 857 clocks (0.98 ms) | checked by running |
| from the newline to the next prompt | 2 757 246 clocks (55 ms), 178 characters out | checked by running |
| 2 lines `ls /` and `cat /proc/cpuinfo` (PC, `make restore`) | 4 484 130 clocks, 11.7 s, 383 k clocks/s | checked by running |
| one character typed right after the restore (`SETTLE=0`) | interrupt line +2 219, trap +13 241, echo +59 202 clocks | checked by running |
| how long typed characters are thrown away after the cursor position answer | thrown away at 1.3 million clocks, through at 4 million clocks | measured on 2026-10-30 with the same model |

- The second-to-last row is for typing right away from the saved point (just after the last character of the prompt went out). The shell and the kernel are still running, and it has to wait until interrupts are allowed.
  The numbers differ a lot from typing after waiting (the rows above), so when comparing numbers, type at the same point
- The model behaves deterministically. Type at the same point from the same save file, and the numbers are the same however many times it runs (checked with 2 runs)
- The times are calculated values converted to real 50 MHz hardware and have not been checked on a real board

## Verification by simulation (including items out of scope)

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| 2 lines go through after the prompt | the `ls /` listing and `cat /proc/cpuinfo` | the 3 lines `bin dev etc …`, then `isa : rv64imafdc_…` and `mmu : sv39`, and `stop_code=1` | Agrees |
| the 2 numbers of Fig. 2 | interrupt line +1, trap +134 | the same in 2 runs of `05-uart-rx-key.mjs` | Agrees |
| table of Fig. 3 | +881 … +43 608 | the same (output above) | Agrees |
| user mode clocks | 330 + 849 = 1 179, 1 179 ÷ 43 608 = 2.7 % | (32 540 − 32 210) + (37 339 − 36 490) | Agrees (calculation) |
| times | 134 × 20 ns = 2.68 µs, 43 608 × 20 ns = 872.16 µs, 2 757 246 × 20 ns = 55.1 ms | calculation | Agrees (calculation) |
| transmit speed-up | 4 340 ÷ 20 = 217 times | calculation | Agrees (calculation) |
| 4 340 clocks and 115 200 bps | 50 MHz ÷ 115 200 × 10 bits = 4 340 clocks, 86.8 µs | calculation | Agrees (calculation) |
| time on the PC | 43 608 ÷ 383 k = 0.11 s, 2 757 246 ÷ 383 k = 7.2 s | calculation | Agrees (calculation) |
| interactive use from the terminal and `Ctrl-]` | as in the procedure | needs a terminal | out of scope |
| cursor position answer | 1.3 million and 4 million clocks | not run today | out of scope (record of 2026-10-30) |

## Sources

Original work. The tools are `periph/litex/LITEX_PERIPH_RX.sv`, `sim/main.cpp` and `sim/console.cpp` of [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0).

- Original peripheral model: `SIM/SIM_BIOS/LITEX_PERIPH.sv` of [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0) (`Rev.02-4-gc9587f7`).
  The additions are written at the head of `LITEX_PERIPH_RX.sv`. This is a personal project that uses mmRISC-2, not endorsed by the author of mmRISC-2
- Register layout and how receive pops: LiteX [`litex/soc/cores/uart.py`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/cores/uart.py) (BSD-2-Clause) and
  Linux [`drivers/tty/serial/liteuart.c`](https://github.com/torvalds/linux/blob/master/drivers/tty/serial/liteuart.c) (GPL-2.0). Both were only read and matched, not copied
- The Linux (GPL-2.0) and OpenSBI (BSD-2-Clause) the model boots are the ones in the mmRISC-2 repository; BusyBox (GPL-2.0) is Debian's `busybox-static`
