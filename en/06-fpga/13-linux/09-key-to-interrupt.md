---
book: fpga
chapter: 13
id: 13-9
title: Follow a Key Press to the Interrupt in Waveforms
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga-riscv-linux、Apache-2.0。Logic Analyzer の画面は tommie-jp/soft-fpga、MIT。CPU の RTL は Munetomo Maruyama の mmRISC-2、Apache-2.0。動いているのは Linux カーネル (GPL-2.0)・OpenSBI (BSD-2-Clause)・BusyBox (GPL-2.0)。どれもこの題には写さない)
board: —
device: WEB
ja: b78763d39438bfadccd27ace9790bc9c5f31358f
---

# 13-9 Follow a Key Press to the Interrupt in Waveforms

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs in the browser and the PC and nothing is built, so there is nothing to draw.

> [!NOTE]
> The numbers in this exercise were taken by running the Wasm model of the public repository in Node (2026-11-11, `sim/09-key-to-irq.mjs`).
> The procedure on the browser screen was checked on the public page on 2026-10-30 and was not reopened today. It has not been run on a real FPGA board.

Type one character on the page of 13-1, and after a while the character appears on the screen. This exercise follows, in order, what happens inside the CPU meanwhile.

In 11-10 you added interrupts to your own 8-bit CPU and watched it jump to a fixed address when the line went up.
A CPU that runs Linux has the same skeleton, but more things sit in between.

- The UART does not connect its interrupt line straight to the CPU; it hands it to the **PLIC** (Platform-Level Interrupt Controller, the circuit that gathers external interrupts)
- The CPU has 3 privilege modes: **M** (OpenSBI), **S** (kernel) and **U** (user programs). The UART interrupt is taken by the kernel in S mode
- The kernel has stretches where it does not take interrupts. While the **SIE** bit of `sstatus` is 0, S mode does not enter a trap on an interrupt
- The shell waiting for a character (ash) is a U-mode program and is asleep. Only when the kernel wakes it does it read the character

In this exercise you

1. count the clocks from the character entering the UART receive FIFO to entering the interrupt trap
2. look at the 2 steps in between, "wake from `wfi`" and "SIE goes up", as waveforms
3. tabulate what happens after the trap: the kernel takes the interrupt from the PLIC, wakes ash, and the character comes back as an echo

## The path of a typed character

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/09-key-to-interrupt.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Path of a typed character — UART to PLIC, the S-mode kernel, U-mode ash

rectangle "Terminal (xterm.js)\nsends one character" as TERM
rectangle "UART model\nreceive FIFO (RX)" as UART #FFF8E1
rectangle "PLIC\ngathers external interrupts" as PLIC #FFF8E1
rectangle "CPU (mmRISC-2)\nS external interrupt line SExt\nmip.SEIP, Pending" as CPU #E6F4EA
rectangle "Kernel (S mode)\ntrap entry → claim from the PLIC\n→ UART driver → tty" as KERNEL #E6F4EA
rectangle "ash (U mode)\nreceives the character with read\nsends the echo with write" as ASH #E3F2FD

TERM --> UART : receive port of 13-5
UART --> PLIC : interrupt line
PLIC --> CPU : SExt
CPU --> KERNEL : trap\n(cause S-ext)
KERNEL --> ASH : wake\n(sret to U)
ASH --> UART : echo (TX)
@enduml
```

</details>

- The UART receive port is the one added in 13-5. A character enters the receive FIFO from the model's `uart_rx_valid` and `uart_rx_data`
- `mip` is the "pending interrupts" register, and SEIP (bit 9) is the S external interrupt. When an interrupt allowed by `mie` is pending, **Pending** becomes 1
- The signals of the Logic Analyzer (4-2) are the top ports `obs_*` of the model, recorded one sample per clock. The signals used in this exercise are in the table below

| Signal (name on the screen) | Meaning |
| --- | --- |
| `RX` | a typed character entered the UART receive FIFO (1 clock) |
| `SExt` | the S external interrupt line from the PLIC to the CPU |
| `Pending` | an allowed interrupt is pending. The condition to wake from `wfi` |
| `SIE` | SIE of `mstatus`. While it is 1, S mode takes interrupts |
| `Trap`, `Cause` | the clock where a trap was entered, and its cause (`S-ext`, `ecall-U` and so on) |
| `Retire`, `PC`, `Insn`, `Priv` | the clock where one instruction retired, and its address, instruction and privilege |
| `Claim` | the kernel took the interrupt from the PLIC (claim) |
| `TX`, `Char` | the clock where the UART sent one character, and the character |

## Procedure

### Looking in the browser

1. Open the public page <https://tommie-jp.github.io/soft-fpga-riscv-linux/mmrisc2/> and wait until the prompt `#` appears (13-1)
2. Open "⚙ Trigger ▾" of "Inside the CPU (Logic Analyzer)" and choose "Key press" from the presets. The box gets the signal `RX`, the condition "↑ rising" and post `6000`. Press **Set** (triggers are used the same way as 12-10)
3. Click the terminal and type one `l`. It fires at the clock where the character entered, records 6000 samples after that and stops
4. Zoom in to the right of the red vertical line (the trigger position) and look at the rows `SExt` `Pending` `SIE` `Trap` `Cause`. At the `Trap` pulse, `Cause` becomes `S-ext`
5. Press the `S-ext` row of the "trap record" below, and marker A is placed there. The T column is the number of samples since the trigger
6. "▶ Thaw" resumes. "Clear" stops it

### Counting on the PC

Get the public repository, make the Wasm model and the save file (13-6, 13-8), and pass its location to the script of this exercise.

```bash
# bash on WSL2
git clone --recurse-submodules https://github.com/tommie-jp/soft-fpga-riscv-linux.git
cd soft-fpga-riscv-linux
make rootfs && make linux-sd-save < /dev/null && make state-gz && make wasm   # boot and save (about 14 min on the PC)
node <workbook>/06-fpga/13-linux/sim/09-key-to-irq.mjs .
```

The script idles 3 million clocks from the saved point to put the CPU to sleep and sends one `l`.
The ring (4-8) keeps only the latest 16384 samples, so it runs 8000 clocks at a time and reads the new samples (`sim/09-trace-lib.mjs`).
Taking the clock where the character entered as T = 0, it prints the T at which each event first happens.

```text
state mmrisc2-67c16bf6.state.gz restored at cycle 334328446
idle 3000000 clocks: 46969 retired, wfi 6, traps {"S-ext":3,"ecall-U":4,"S-timer":6}
T=     0  RX  char "l"  (retired 0)
T=     1  SExt rises  (retired 0)
T=     1  Pending rises  (retired 0)
T=     5  first retire  805d3ab0 wfi  (retired 1)
T=   131  SIE rises  (retired 85)
T=   134  Trap S-ext  to S, epc 805d583e  (retired 86)
T=   880  PLIC claim  (retired 459)
T=   881  SExt falls  (retired 459)
T=  8288  first sret  (retired 3488)
T= 32210  first U-mode retire  pc 805df006  (retired 13509)
T= 32540  Trap ecall-U  to S, epc b5922  (retired 13550)
T= 43608  TX (echo)  char "l"  (retired 17993)
T= 64818  last retire before the kernel sleeps in wfi again  (retired 27733)
T=337060  wfi retires again (woken by the next interrupt)  (retired 27733)
T<=6000: 2493 retired, DTLB-miss clocks 224, memory reads 32
until the next wake: {"traps":{"S-ext":4,"ecall-U":3},"sret":7,"sretToU":3,"dtlb":1429,"memRd":214,"retiredU":515,"retiredS":27218,"retiredM":0}
```

## What the results show

### 134 clocks to the trap

The figure shows the part up to the trap. It uses a provisional scale of 1 µs (microsecond) per clock (the model clock is 50 MHz, so one clock is really 20 ns).
`wfi` is a row for the figure that puts a one-clock pulse at the clock where the `wfi` instruction retired (on the screen you read it from the `Retire` and `Insn` rows).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/logic/09-key-to-interrupt.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Trap 134 clocks after the character
device: generic
window: 150us
start: -15us
signals:
  RX: dio0 pulse 0 1us
  SExt: dio1 edges -15us=0 1us=1
  Pending: dio2 edges -15us=0 1us=1
  wfi: dio3 pulse 5us 1us
  SIE: dio4 edges -15us=0 131us=1 135us=0
  Trap: dio5 pulse 134us 1us
cursors: [0us, 134us]
trigger: RX rising at 0us
```

</details>

| T [clocks] | What happened |
| --- | --- |
| 0 (X1) | `l` enters the UART receive FIFO. The CPU is in S mode, stopped in `wfi` (wait for interrupt) |
| 1 | the PLIC raises the S external interrupt line `SExt`. `mip` becomes `0200` (SEIP) and `Pending` is 1 |
| 5 | `wfi` retires. The CPU wakes and moves on from the next instruction |
| 5 to 131 | the kernel retires 85 instructions. Meanwhile `SIE` is 0 and the interrupt stays pending |
| 131 | `csrsi sstatus,2` retires and `SIE` becomes 1 |
| 134 (X2) | it enters the trap. Cause `S-ext`, destination S mode. The return address (`EPC`) is the instruction after `csrsi` |
| 135 | having entered the trap, `SIE` goes back to 0 (no interrupts are taken inside the trap) |

- Waking from `wfi` does not need SIE. By the RISC-V rules, `wfi` moves on if an allowed interrupt is pending (`Pending`), even with the global enable (SIE) at 0. Linux sleeps in `wfi` with interrupts off and gives the permission after it wakes
- So there are 133 clocks between "the interrupt line goes up" and "it enters the trap". The small CPU of 11-10 jumped at the next instruction boundary after the line went up. Here, the kernel's `csrsi` decides when to jump
- From `SIE` going up to the trap is 3 clocks. Which pipeline stages these 3 clocks are was not checked
- The number 134 is for waking from sleep. If a character comes while the kernel is running, it is earlier in a stretch where SIE is 1, and in a stretch where it is 0 it waits until that ends (not measured in this exercise)

### After the trap — 40 thousand clocks to the echo

| T [clocks] | What happened | Model time (50 MHz) |
| --- | --- | --- |
| 134 | trap for the S external interrupt (to the kernel entry) | 2.7 µs |
| 880 | the kernel claims from the PLIC. At the next clock `SExt` and `Pending` go down | 17.6 µs |
| 8 288 | first `sret`. What was interrupted was the kernel itself (where it slept), so the return is also to S mode | 0.17 ms |
| 32 210 | `sret` to U mode. ash starts to run | 0.64 ms |
| 32 540 | ash's first `ecall` (trap cause `ecall-U`). From here it is the story of 13-10 | 0.65 ms |
| 43 608 | the UART sends `l` (echo) | 0.87 ms |
| 64 818 | the last instruction retires, and the kernel sleeps in `wfi` again | 1.30 ms |

- For one character, 27 732 instructions retired before it slept. U mode (ash) is 515 instructions; the remaining 27 217 instructions (98%) are the kernel
- There are 7 traps: 4 `S-ext` and 3 `ecall-U`. There are 7 `sret`s, and 3 of them returned to U mode
- The 2nd to 4th `S-ext` (T = 14 870, 41 731, 47 668) are interrupts the UART raised after receiving the character. They are taken to be transmit interrupts, but the UART registers were not checked
- The post of the "Key press" preset is 6000. By T = 6000, 2 493 instructions retire, DTLB misses (while walking the page table) take 224 clocks, and there are 32 reads from main memory. Where ash starts running (T = 32 210) is outside the 6000, so to see it use the "U mode" preset of 13-10
- The browser runs about 300 000 clocks a second (13-8). The 43 608 clocks from typing to the echo are about 0.15 seconds (calculated value). On a real board (50 MHz) it is 0.87 ms

## Values to check

The Wasm model of fd1efd5 of the public repository (mmRISC-2 Rev.02-4-gc9587f7) was run in Node 24, starting from the save file `mmrisc2-67c16bf6.state.gz` (2026-11-11).

| What to look at | Value | Kind |
| --- | --- | --- |
| from the character entering to `SExt` and `Pending` going up | 1 clock | checked by running |
| until `wfi` retires | 5 clocks | checked by running |
| until `SIE` goes up | 131 clocks (85 instructions meanwhile) | checked by running |
| until it enters the trap (`S-ext`, to S mode) | 134 clocks | checked by running |
| PLIC claim | 880 clocks. `SExt` goes down at 881 | checked by running |
| ash starts running in U mode | 32 210 clocks | checked by running |
| the echo `l` leaves the UART | 43 608 clocks | checked by running |
| the kernel sleeps in `wfi` again | 64 818 clocks, 27 732 instructions retired (515 in U mode) | checked by running |
| to the trap and to the echo in model time | 2.7 µs, 0.87 ms | calculated value (50 MHz) |
| to the echo in the browser | about 0.15 s | calculated value (300 000 clocks a second) |
| idling 3 million clocks | 6 `S-timer` traps (one per 500 000 clocks = HZ 100) | checked by running |
| typing `ls` with the browser preset "Key press" | `S-ext` trap 133 to 139 samples after the key press | checked in the browser on 2026-10-30 |

- Run from the same save file with the same procedure, and the output is the same every time (matched in 2 runs). In the browser the moment you type differs every time, so its position relative to the timer ticks shifts and the numbers after T = 134 change
- The 3 `S-ext` and 4 `ecall-U` during the idling are ash finishing printing the prompt right after the save

## Verification by simulation

`sim/09-key-to-irq.mjs` was run on the model made by `make wasm` from fd1efd5 of the public repository (Node 24.14, 2026-11-11).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| T of Fig. 2 and the table (0, 1, 5, 131, 134, 135) | as at left | the same | Agrees |
| T in the table after the trap | 880, 8 288, 32 210, 32 540, 43 608, 64 818 | the same | Agrees |
| retired instructions and breakdown | 27 732 (U 515, S 27 217) | `retiredU` 515 + `retiredS` 27 218, minus the one `wfi` after waking | Agrees |
| numbers of traps and `sret` | `S-ext` 4, `ecall-U` 3, `sret` 7 (3 to U) | the same | Agrees |
| up to T = 6000 | 2 493 instructions, DTLB misses 224 clocks, 32 main memory reads | the same | Agrees |
| timer tick | 6 `S-timer` in 3 million clocks | the same. 3 000 000 ÷ 6 = 500 000 clocks = 10 ms | Agrees (calculation) |
| model time | 134 × 20 ns = 2.7 µs, 43 608 × 20 ns = 0.87 ms | calculation | Agrees (calculation) |
| readings of Fig. 2 | X1 = 0, X2 = 134 µs (provisional scale), ΔX (Δ is delta) = 134 µs | the same as the readings of `npm run check` | Agrees |
| procedure in the browser (preset, Set, trap record) | as in the procedure | needs a browser. The check of 2026-10-30 is quoted | out of scope |
| what the 3 clocks from SIE to the trap are | not checked | the inside of the RTL was not traced | out of scope |

## Sources

Original work.

- Tools, page, harness (`sim/wasm/harness.cpp`) and signal definitions (`web/la-defs.js`): [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0). The public page is <https://tommie-jp.github.io/soft-fpga-riscv-linux/>
- Logic Analyzer screen and ring: rtlscope of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)
- CPU RTL: [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0). The Linux kernel running is GPL-2.0, OpenSBI BSD-2-Clause, BusyBox GPL-2.0
- Rules of `wfi`, SIE of `sstatus` and `mip`: [The RISC-V Instruction Set Manual, Volume II: Privileged Architecture](https://github.com/riscv/riscv-isa-manual)
- PLIC claim: [RISC-V Platform-Level Interrupt Controller Specification](https://github.com/riscv/riscv-plic-spec)
