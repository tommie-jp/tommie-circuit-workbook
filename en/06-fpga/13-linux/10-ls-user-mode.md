---
book: fpga
chapter: 13
id: 13-10
title: Watch ls Run in U Mode — System Calls and sret
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga-riscv-linux、Apache-2.0。Logic Analyzer の画面は tommie-jp/soft-fpga、MIT。CPU の RTL は Munetomo Maruyama の mmRISC-2、Apache-2.0。動いているのは Linux カーネル (GPL-2.0)・OpenSBI (BSD-2-Clause)・BusyBox (GPL-2.0)。どれもこの題には写さない)
board: —
device: WEB
ja: 1f30209610fa6e978cef8cf9e3bb88b2aa95e839
---

# 13-10 Watch ls Run in U Mode — System Calls and sret

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs in the browser and the PC and nothing is built, so there is nothing to draw.

> [!NOTE]
> The numbers in this exercise were taken by running the Wasm model of the public repository in Node (2026-11-11, `sim/10-ls-privilege.mjs`).
> The procedure on the browser screen was checked on the public page on 2026-10-30 and was not reopened today. It has not been run on a real FPGA board.

13-9 followed a typed character through the interrupt to the kernel, up to where ash starts running in U mode.
This exercise goes further: from typing `ls /` and pressing Enter until the listing appears and the prompt returns.

`ls` is a user program and runs in U mode. A U-mode program cannot touch the disk or the screen directly.
Reading a directory and printing characters are both requested from the kernel with **system calls**. On RISC-V the rules are as follows.

- The program puts the number of the requested job in register `a7` and the arguments in `a0` to `a5`, and executes the `ecall` instruction
- `ecall` does not retire; it becomes a trap (cause `ecall-U`). The CPU switches to S mode and jumps to the kernel entry
- The kernel does the job, puts the answer in `a0`, and goes back to U mode with the `sret` instruction. The program continues from the instruction after `ecall`

In CP/M of 11-9, a program called the BDOS with `CALL 0005h`. That was just a subroutine call, and the program and the OS ran with the same rights.
Here, the way in is always a trap and the way back is always `sret`, and the privilege changes each time.

In this exercise you

1. count how many instructions retire in U mode and in S mode during one `ls /`
2. pick up the system calls one by one and line up which process asked for what
3. draw one round trip of the shortest system call (`getpid`) at clock resolution
4. settle a procedure for looking at long events that do not fit in the ring, with a trigger and "only clocks with events"

## 2 processes and 72 system calls

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/10-ls-user-mode.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 One ls / — ash makes a child, the child runs as ls, ash prints the prompt

rectangle "ash (satp 00082119)\nreceives 5 characters with read, echoes with write\n(read 5, write 5, ppoll 4)" as A1 #E3F2FD
rectangle "ash\nmakes a child with clone\n(T = 1 383 832)" as A2 #E3F2FD
rectangle "child (satp 0008211C)\nreads / with openat, getdents64\nchecks 16 names with newfstatat\nprints 3 lines with 3 writes\nends with exit_group" as C #E6F4EA
rectangle "ash\nreceives the child's end with wait4\nprints the prompt with write\n(T = 2 794 843)" as A3 #E3F2FD
rectangle "kernel (S mode)\n72 system calls, 61 page faults\n23 S external interrupts, 5 S timer" as K #FFF8E1

A1 --> A2
A2 --> C : new page table\n(satp changes)
C --> A3 : child ends
A1 ..> K : ecall
C ..> K : ecall
@enduml
```

</details>

- T is counted from the clock where the first character `l` entered the UART. The Node script sends the 5 characters of `ls /` and the newline together
- `satp` is the register that points to the root of the page table, and it differs per process. Where the `satp` row of the Logic Analyzer changes is where the running process changes
- **`execve` never appeared**. A normal shell makes a child and then replaces it with another program by `execve`. The `ls` here is a function (applet) inside BusyBox, and ash is taken to call it directly inside the child (the BusyBox configuration and source were not checked)
- There were 0 traps to OpenSBI (M mode). The S-mode kernel takes even the timer directly (because the CPU has the Sstc extension)

## Procedure

### Looking in the browser

Open the public page <https://tommie-jp.github.io/soft-fpga-riscv-linux/mmrisc2/> and start after the prompt appears (13-1). Triggers are used as in 12-10; the signal names are in the table of 13-9.

1. **Entering U mode**: choose "U-mode" from the presets of "⚙ Trigger ▾". The box gets the signal `Priv`, condition `==`, value `0` and post `4000`. Press **Set** and type one character in the terminal. It fires where ash starts running in U mode. The `Priv` row changes from `S` to `U`, and `PC` becomes a small address (a user program)
2. **System call**: Set the preset "System call" (`Cause` `==` `08`, post `6000`) and type a character. It fires at the `ecall-U` trap. In the `Asm` row just before the trigger, you see the instruction that puts the number into `a7`
3. **Returning to U**: Set the preset "sret" (`Insn` `==` `10200073`, post `4000`). It fires at the clock where `sret` retired
4. **Looking longer**: switch "Record" to "only clocks with events", then Set one of the above. About 3 times as many clocks fit in the same 16384 samples ("What you can read" below). Read the number of clocks between samples in the `Clock` row (shown by opening the Clock group)

- `sret` is also used to return from an interrupt to the kernel. If `Priv` stays `S` where the preset "sret" stopped, that is not an `sret` back to U (28 of 160 in the table below)
- `ecall` does not retire, so a condition on the value of `Insn` does not stop on it. That is why the preset "System call" watches `Cause`
- The whole of `ls` (about 2.8 million clocks) does not fit in the ring. Choose a condition that fires near what you want to see. For where the `ls` child starts running, looking by eye for where the value of `satp` changes is quicker than typing `ls /` and Setting "U-mode" again

### Counting on the PC

The setup is the same as 13-9.

```bash
# bash on WSL2
node <workbook>/06-fpga/13-linux/sim/10-ls-privilege.mjs <path to soft-fpga-riscv-linux> --zoom getpid
```

The script reads all the ring samples (`sim/09-trace-lib.mjs` of 13-9) and counts retires, traps, `sret`s and `satp`.
The number of a system call is `a7` at the time of the `ecall` trap. The value of `a7` itself is not in the ring,
so it is found by following the writeback record (the register and value written by each retired instruction; 13-11) from the start. With `-v` it prints the 72 calls one per line.

```text
--- zoom getpid: T=0 is the ecall trap (ls T=1787411), a7=172
  t=0  trap ecall-U to S epc 10634 | retire #1 10630 li a7,172 [U]
  t=1  SIE=0
  t=22  retire #2 805dee18 csrrw tp,sscratch,tp [S]
  t=26  retire #3 805dee1c bnez tp,0x805deeb6 [S]
  t=206  SIE=1
  t=577  SIE=0
  t=765  SIE=1 | retire #290 805df006 sret [U]
  t=772  back in U after 290 kernel insns
ls / : 2802469 clocks from the first key to the prompt, 179 chars out
samples in the events-only mode: 869799 (3.22 clocks per sample)
retired {"U":87485,"S":738717,"M":0} total 826202
traps {"S-ext":23,"ecall-U":72,"S-timer":5,"s-page":27,"i-page":14,"l-page":20} to M: 0
sret 160 (to U 132, to S 28)
U-mode runs: 131, median 123 insns, max 8292, first 42
system calls 72 {"newfstatat":17,"ioctl":12,"write":9,"rt_sigaction":6,"read":5,"ppoll":4,"rt_sigprocmask":3,"setpgid":2,"wait4":2,"getdents64":2,"clock_nanosleep":1,"clone":1,"set_robust_list":1,"getpid":1,"prctl":1,"openat":1,"fstat":1,"close":1,"exit_group":1,"rt_sigreturn":1}
ecall -> back in U: median 4030 clocks, min 534, max 1202663
satp 00082119: first U retire T=33302 pc b5926, 20395 U insns
satp 0008211c: first U retire T=1664524 pc 102d76, 66958 U insns
```

The output has lines starting with `@@` in between, which the model prints every 10 million clocks (left out above). Lines such as `clone` are also left out.

## What the results show

### 10 % in U mode, 90 % in the kernel

| Privilege | Retired instructions | Share |
| --- | --- | --- |
| U (ash) | 20 395 | 2.5% |
| U (child = `ls`) | 66 958 | 8.1% |
| `sret` back to U (the `Priv` of the retiring sample is already U) | 132 | — |
| S (kernel) | 738 717 | 89.4% |
| M (OpenSBI) | 0 | 0% |
| total | 826 202 | in 2.8 million clocks. 3.4 clocks per instruction on average |

- U mode is split into 131 runs, and the median number of instructions retired in a row per run is 123. The longest is 8 292 instructions. `ls` spends most of its time asking the kernel
- There are 161 traps (72 system calls, 61 page faults, 23 S external interrupts, 5 S timer). There are 160 `sret`s; one fewer because `exit_group` does not return
- The 61 page faults (14 instruction, 20 load, 27 store) are mostly after the child is made. `clone` shares the parent's pages instead of copying them, and copies a page only when it is written (`s-page`)

### The order of system calls

| T [clocks] | Process | System call | What it is doing |
| --- | --- | --- | --- |
| 33 588 to 128 992 | ash | 5 rounds of `read`, `write`, `ppoll` | reads one character, writes the echo, waits for the next. For 5 characters: `read` 5, `write` 5, `ppoll` 4 |
| 147 537 | ash | `clock_nanosleep` | sleeps about 1.2 million clocks (24 ms in model time). The reason was not checked |
| 1 353 125 onward | ash | `ioctl` 3, `rt_sigaction`, `rt_sigprocmask` | terminal settings and signal preparation |
| 1 383 832 | ash | `clone` | makes a child. 132 483 clocks until it returns to ash |
| 1 628 214 | ash | `wait4` | waits for the child to end |
| 1 664 524 | child | (first instruction in U mode) | `satp` changes to `0008211C` |
| 1 787 411 | child | `getpid` | the plainest round trip (Fig. 2 below) |
| 1 997 552 | child | `openat`, `fstat` | opens `/` |
| 2 015 069 | child | `getdents64` | reads the directory contents. It reads from the SD card model, so it takes 35 082 clocks to return |
| 2 080 542 to 2 308 592 | child | 16 `newfstatat` | checks the 16 names one at a time |
| 2 314 654 | child | `getdents64`, `close` | nothing more (2nd call). Closes it |
| 2 407 982 to 2 480 247 | child | 3 `write` | prints the 3 lines of the listing |
| 2 527 625 | child | `exit_group` | ends |
| 2 734 225 onward | ash | `rt_sigreturn`, `wait4`, `ioctl` 6 | receives the notice (signal) that the child ended, and restores the terminal |
| 2 794 843 | ash | `write` | prints the prompt `#` |

- `newfstatat` is 17 calls: one for `/` itself and one each for the 16 names in the listing (`bin` to `tmp`), so the count agrees
- The numbers and names correspond as in Linux's `asm-generic` table (riscv64 uses this table). `getpid` is 172, `write` 64, `clone` 220

### One round trip of getpid

`getpid` only asks for its own process number and has nothing to wait for. The figure uses a provisional scale of 1 µs (microsecond) per clock (the model clock is 50 MHz, so one clock is really 20 ns).
`U` is 1 while `Priv` is U and `S` is 1 while it is S; these are rows for the figure (on the screen they appear as the letters `U` `S` in the single `Priv` row).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/logic/10-ls-user-mode.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 getpid round trip, ecall to sret 765 clocks
device: generic
window: 1ms
start: -100us
signals:
  U: dio0 edges -100us=1 1us=0 765us=1
  S: dio1 edges -100us=0 1us=1 765us=0
  SIE: dio2 edges -100us=1 1us=0 206us=1 577us=0 765us=1
cursors: [0us, 765us]
```

</details>

| t [clocks] | What happened |
| --- | --- |
| just before | `li a7,172` retires in U mode (172 = `getpid`) |
| 0 (X1) | `ecall` becomes a trap. Cause `ecall-U`, destination S mode, `EPC` is the address of `ecall` |
| 1 | `Priv` changes to S and `SIE` becomes 0 (entering a trap stops interrupts) |
| 22 | the first instruction of the kernel entry, `csrrw tp,sscratch,tp`, retires |
| 206 to 577 | the kernel sets `SIE` to 1 and does the job (interrupts can be taken meanwhile) |
| 765 (X2) | `sret` retires. `SIE` goes back to 1, and from this sample `Priv` is U |
| 772 | the instruction after `ecall` retires in U mode |

- The round trip is 765 clocks, and 289 instructions retired in the kernel (including `sret`). Even a job that "only returns a number" costs saving and restoring all the registers
- There are 22 clocks from the trap to the first retire. This is taken to be the time to fetch the kernel entry instructions, but the breakdown (cache or TLB) was not checked
- Of the 72 calls, the shortest is `set_robust_list` at 534 clocks and the median is 4 030 clocks. The long ones include time when the kernel switched to another process (`clone` 132 483, `clock_nanosleep` 1 202 663)

### The ring holds at most 2 % of the whole

| Record | Clocks in 16384 samples | Against `ls /` (2 802 469 clocks) |
| --- | --- | --- |
| every clock | 16 384 | 0.58% |
| only clocks with events | about 52 800 (3.22 clocks per sample on average) | 1.9% |

- "Only clocks with events" writes to the ring only clocks with a retire, trap or UART event, and clocks where a slow signal (interrupt lines, TLB miss, main memory, SD and so on) changed. It skips the clocks where the CPU waits, so about 3.2 times the length fits in the same ring
- Still the whole does not fit. So the Logic Analyzer is not used as "record everything and search later" but, as in 12-10, by setting a trigger on the event you want to see and waiting
- In model time, 2 802 469 clocks is 56 ms. The browser (about 300 000 clocks a second, 13-8) takes about 9.3 seconds (calculated value). It is less than the value counted in the browser in 13-1 because here the 5 characters are sent together, with no gap between characters

## Values to check

The Wasm model of fd1efd5 of the public repository (mmRISC-2 Rev.02-4-gc9587f7) was run in Node 24; from the save file `mmrisc2-67c16bf6.state.gz` it idled 3 million clocks and then `ls /` was sent (2026-11-11).

| What to look at | Value | Kind |
| --- | --- | --- |
| from the first character to the prompt | 2 802 469 clocks, 179 characters out | checked by running |
| retired instructions | 826 202 (U 87 485, S 738 717, M 0) | checked by running |
| traps | `ecall-U` 72, page faults 61, `S-ext` 23, `S-timer` 5. 0 to M mode | checked by running |
| `sret` | 160 (132 to U, 28 to S) | checked by running |
| system calls | 72, 20 kinds. `execve` 0 times | checked by running |
| processes | 2 values of `satp`. ash 20 395 instructions, child 66 958 instructions (U mode) | checked by running |
| one round trip of `getpid` | 765 clocks, 289 kernel instructions | checked by running |
| from `ecall` to `sret` | shortest 534, median 4 030 clocks | checked by running |
| thinning by "only clocks with events" | 3.22 clocks per sample on average | checked by running |
| model time, browser time | 56 ms, about 9.3 s | calculated value (50 MHz, 300 000 clocks a second) |
| preset "U-mode" with "only clocks with events" | `ls` starts running in U mode and enters an `ecall-U` trap within a few dozen instructions | checked in the browser on 2026-10-30 |
| preset "System call" | stops at the `ecall-U` trap after `mv a7,t3` | checked in the browser on 2026-10-30 |

## Verification by simulation

`sim/10-ls-privilege.mjs` was run on the model made by `make wasm` from fd1efd5 of the public repository (Node 24.14, 2026-11-11).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| clocks and characters out | 2 802 469, 179 | the same. The output is the echo of `ls /`, a 3-line listing and `#` | Agrees |
| breakdown of retires | U 87 485 = 20 395 + 66 958 + 132 | 87 485 | Agrees (calculation) |
| shares | 2.5%, 8.1%, 89.4%, 3.4 clocks per instruction | 20 395 ÷ 826 202, 66 958 ÷ 826 202, 738 717 ÷ 826 202, 2 802 469 ÷ 826 202 = 3.39 | Agrees (calculation) |
| traps and `sret` | 72 + 61 + 23 + 5 = 161, `sret` 160 | the same. The difference of 1 is `exit_group` | Agrees |
| kinds and counts of system calls | as in the table (`newfstatat` 17 = 1 + 16) | the same as the 72 lines of `-v`. The listing has 16 names | Agrees |
| t of Fig. 2 and the table | 0, 1, 22, 206, 577, 765, 772 | the same as `--zoom getpid`. That `Priv` changes to S at the clock after the trap was checked separately by reading where `Priv` changes in the ring | Agrees |
| readings of Fig. 2 | X1 = 0, X2 = 765 µs (provisional scale), ΔX (Δ is delta) = 765 µs | the same as the readings of `npm run check` | Agrees |
| clocks in the ring | 16 384 × 3.22 = about 52 800, 1.9% | 2 802 469 ÷ 869 799 = 3.22, 52 800 ÷ 2 802 469 = 1.9% | Agrees (calculation) |
| model time, browser time | 56 ms, 9.3 s | 2 802 469 × 20 ns = 56.0 ms, 2 802 469 ÷ 300 000 = 9.3 s | Agrees (calculation) |
| S timer | 5 | a length of 2 802 469 ÷ 500 000 = 5.6 ticks (tick in 13-9) | Agrees (calculation) |
| procedure in the browser (3 presets, switching the record) | as in the procedure | needs a browser. The check of 2026-10-30 is quoted | out of scope |
| why `execve` does not appear, why `clock_nanosleep` | not checked | the BusyBox source and configuration were not looked at | out of scope |

## Sources

Original work.

- Tools, page, harness (`sim/wasm/harness.cpp`), signal definitions and presets (`web/la-defs.js`): [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0). The public page is <https://tommie-jp.github.io/soft-fpga-riscv-linux/>
- Logic Analyzer screen and ring: rtlscope of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)
- CPU RTL: [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0). The Linux kernel running is GPL-2.0, OpenSBI BSD-2-Clause, BusyBox ([busybox.net](https://busybox.net/)) GPL-2.0
- Rules of `ecall`, `sret` and `satp`: [The RISC-V Instruction Set Manual, Volume II: Privileged Architecture](https://github.com/riscv/riscv-isa-manual)
- System call numbers: Linux [include/uapi/asm-generic/unistd.h](https://github.com/torvalds/linux/blob/master/include/uapi/asm-generic/unistd.h). The list is [syscalls(2)](https://man7.org/linux/man-pages/man2/syscalls.2.html)
