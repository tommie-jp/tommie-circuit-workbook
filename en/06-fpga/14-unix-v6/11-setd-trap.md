---
book: fpga
chapter: 14
id: 14-11
title: SETD — the first instruction of a C program is a trap that is ignored
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。動いているのは UNIX 第 6 版で、Caldera が 2002 年に出した BSD 形式のライセンスで公開されている。RTL はこの題に写さず、UNIX のソースは数行だけ引く)
board: —
device: SIM
ja: 40c499d3be8a38785644532aa16220c195a0977d
---

# 14-11 SETD — the first instruction of a C program is a trap that is ignored

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by running the test Wasm model of soft-fpga (391e29d) under Node (2026-11-22, `sim/11-setd-trap.mjs`).
> The disk embedded in the test model has different contents from the public page's disk. The kernel `/rkunix` and `ls` and `units` are the same on the two disks (`sim/10-compare-disks.mjs`). The 112 executable files counted are the count on the test disk.
> The browser screen was not opened today. It has not been run on a real FPGA board.

When you type `ls` on V6, `ls` raises a trap with its very first instruction. The kernel spends 131 instructions examining it and returns without doing anything. Every command written in C does this every time it runs.
The reason is written in a comment in the kernel's `trap.c`.

> If illegal instructions are not being caught and the offending instruction is a SETD, the trap is ignored.
> This is because C produces a SETD at the beginning of every program which will trap on CPUs without 11/45 FPU.

The comment says three things.

1. C puts a SETD at the start of every program
2. On a CPU without an FPU (floating-point unit), SETD becomes a trap
3. If the program is not catching illegal instructions, the kernel ignores that trap

The core of this chapter has no FPU, so it is the kind of CPU the comment means. This exercise checks the three in order. It also looks at the reverse side of 3, "a program that is catching them".

## Where SETD is placed, and where it is received

SETD is an instruction of the FPU (FP11), and its instruction word is 170011. It switches the FP11 so that subsequent operations are done in double precision.
It is placed by `crt0.s`, the entry of C programs ([`s4/crt0.s`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/source/s4/crt0.s)). `cc` links this entry at the head of every program.

```asm
start:
    setd
    mov  sp,r0
```

It is received by the kernel's `trap()` ([`ken/trap.c`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/trap.c)).

```c
    case 1+USER: /* illegal instruction */
        if(fuiword(pc-2) == SETD && u.u_signal[SIGINS] == 0)
            goto out;
        i = SIGINS;
```

`pc` is the return address the CPU pushed at the trap, and it points to the instruction after the offending one. `fuiword(pc-2)` reads the word one before it from user space, that is, the offending instruction.
If it is SETD and the process is not catching the illegal-instruction signal SIGINS, `goto out` skips the part that sends the signal.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/11-setd-trap.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Two paths of the SETD trap — to the next instruction if not caught, to the handler if caught

rectangle "User\nfetches SETD (170011)" as U0 #E3F2FD
rectangle "CPU\nreads PC and PS from vector 010,\npushes the old PS and PC on the kernel stack" as CPU #FFF8E1
rectangle "Kernel trap()\nreads the instruction again with fuiword(pc-2)\nlooks at u.u_signal[SIGINS]" as K #E6F4EA
rectangle "ls (crt0)\nrtt to the instruction after SETD\n1477 clocks, 131 instructions" as LS #E3F2FD
rectangle "Kernel psignal(), psig()\nwrites the old PS and PC on the user stack,\nsets the return address to fptrap" as SIG #E6F4EA
rectangle "units (fcrt0)\nfptrap handles SETD,\nrti to the instruction after SETD" as UN #E3F2FD

U0 --> CPU : cannot decode the instruction
CPU --> K : trap entry
K --> LS : SIGINS is 0\n(not caught)
K --> SIG : SIGINS holds the address of fptrap\n(caught)
SIG --> UN : rtt
@enduml
```

</details>

## Procedure

### Count on a PC

You need Node (22 or later) and a copy of [soft-fpga](https://github.com/tommie-jp/soft-fpga). No build is needed (same as 14-10).

```bash
# bash on WSL2
git clone https://github.com/tommie-jp/soft-fpga.git
node <workbook>/06-fpga/14-unix-v6/sim/11-setd-trap.mjs soft-fpga
```

The script runs in this order. It takes about 10 seconds in all.

1. It reads every executable file in `/bin`, `/usr/bin` and `/etc` on the disk and sorts them by their first instruction. A V6 executable starts with a 16-byte header, and right after it is the instruction at address 0
2. It sets a trigger on the clock at which instruction word 170011 is fetched at address 0, and runs `ls /usr/sys`. After firing it takes 1600 more samples before stopping, so the trap from start to end goes into the ring (4-8)
3. With the same trigger it runs `cat /etc/ttys` and sees that it does not fire
4. It moves the trigger to address 007100 (the entry of `fptrap` inside `units`) and runs `units`

### Look at it in the browser

On the [public page](https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/), the Trigger presets include the same two.

1. Log in as root, choose the preset `V6 crt0: SETD at user 0 (trap ignored)` and press Set. Type `ls` in the terminal, and it stops before the listing appears
2. Set the Logic Analyzer rows to `VA`, `Data`, `WR`, `RD`, `PC`, `Mode`, `TRAP`, `SP`, and the reads and writes in the table below can be followed on the waveform
3. For `units`, use the preset `V6 units: fptrap entry (SIGINS caught)`

## What the results show

### C commands start with SETD

Looking at the start of `ls` with `od`, 170011 follows the 8 words of the header.

```text
# od /bin/ls
0000000 000410 010400 001050 002366 000000 000000 000000 000001
0000020 170011 010600 011046 005720 010066 000002 004767 000010
```

The 112 executable files of the three directories fall into three groups by their first instruction.

| First instruction | Count | Examples | Entry |
| --- | --- | --- | --- |
| `setd` (170011) | 79 | `ls`, `sh`, `date`, `cc`, `ed` | `crt0.s` |
| `sys signal; 4; fptrap` followed by `setd` | 6 | `units`, `cdb`, `prof`, `sa`, `typo`, `ac` | `fcrt0.s` |
| others | 27 | `cat`, `as`, `mkdir`, `nroff`, `db` | commands written in assembler |

The first instruction of `cat` is 012605 (`mov (sp)+,r5`), and running `cat /etc/ttys` with the SETD trigger set does not fire it.
The comment's "every program" means every program written in C. Claim 1 is right.

### The trap entry

Running `ls /usr/sys` fires on the fetch at address 0. Taking the clock at which instruction word 170011 appears on the bus as T = 0, the 25 clocks of the entry are drawn.
The figure uses a provisional scale of 1 clock = 1 µs. The ring records one sample per clock, so every transition in the figure is on a clock boundary (no sampling check is attached). `SETD` is a row placed at the T = 0 clock for the figure, and the trigger fires on its rising edge (on the screen, read it from the `VA` and `Data` rows). The trigger mark is not shown in the figure because it would overlap the cursor labels. `User` is 1 while `Mode` is user.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/logic/11-setd-trap.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 SETD fetch to kernel code in 20 clocks
device: generic
window: 30us
start: -5us
signals:
  SETD: dio0 pulse 0 1us
  RD: dio1 edges -5us=0 -4us=1 -2us=0 -1us=1 1us=0 3us=1 5us=0 7us=1 9us=0 10us=1 12us=0 19us=1 21us=0 24us=1
  WR: dio2 edges -5us=0 13us=1 15us=0 16us=1 18us=0
  TRAP: dio3 pulse 2us 1us
  User: dio4 edges -5us=0 -2us=1 6us=0
cursors: [0.5us, 20.5us]
```

</details>

| T [clocks] | Address | Mode | What happened |
| --- | --- | --- | --- |
| 0 (X1) | 000000 | user | instruction word 170011 appears on the bus (trigger) |
| 2 | — | user | `TRAP` is up for 1 clock. The CPU cannot decode 170011 |
| 6 | — | kernel | `Mode` changes to kernel |
| 8 | 000010 | kernel | reads the first word of the vector, 000320. It becomes the new PC |
| 11 | 000012 | kernel | reads the second word of the vector, 000341. It becomes the new PS |
| 14 | 141776 | kernel | pushes the old PS 170004 on the kernel stack |
| 17 | 141774 | kernel | pushes the old PC 000002 on the kernel stack |
| 20 (X2) | 000320 | kernel | the first instruction of the `trap` entry, 016766, appears on the bus |

- The vector is at address 010, used by the illegal and reserved instruction traps. This is claim 2
- The second word 000341 is the PS for interrupt priority 7 (000340) plus 1. The entry assembler takes out these low bits and passes them to `trap()`. The 1 of `case 1+USER` is this
- The pushed PC is 000002. SETD is a one-word instruction, so the return address points to the next instruction
- There is also a read of address 2 at T = 3 and T = 4 (`RD` in the figure). It is taken to be the start of fetching the next instruction, but this has not been checked in the RTL
- The read from T = −4 to −2 is `rtt` returning from `exec` and taking out the PS. There `Mode` becomes user and `ls` starts

### Checking whether it is SETD, and returning

The path from the system call entry is the same as 14-7, so only what this exercise needs is listed.

| T [clocks] | Address | Mode | What happened |
| --- | --- | --- | --- |
| 248 | 021536 | kernel | enters the C `trap()`. Until then the entry assembler pushes registers |
| 638 | 000000 | user | `fuiword(pc-2)` reads 170011 from user address 0 |
| 713 | 022000 | kernel | back in `trap()`, fetches the instruction that compares the word read with 170011 |
| 738 | 140352 | kernel | reads `u.u_signal[SIGINS]`. The value is 000000 |
| 762 | 022734 | kernel | enters `issig()` at `out:` |
| 999 | 014610 | kernel | enters `setpri()` |
| 1467 | 000522 | kernel | fetches `rtt` |
| 1472 | 141774 | kernel | pops PC 000002 |
| 1475 | 141776 | kernel | pops PS 170004 |
| 1477 | 000002 | user | the fetch of `mov sp,r0` (010600) at address 2 starts |

- At T = 638, `Mode` becomes user for only 3 clocks. Inside `fuiword` is the instruction `mfpi`, which reads the space of the previous mode while staying in the kernel (14-8). It reads the same word fetched at T = 0
- `u.u_signal[SIGINS]` was 0. `ls` does not catch SIGINS, so both conditions hold. The routines passed through do not include `psignal` and `psig`
- The 2 words pushed at T = 14 and T = 17 come back unchanged at T = 1475 and T = 1472. The user SP is 177754 before and after, and nothing is pushed on the user stack
- Seen from `ls`, SETD just advanced by one as an instruction that does nothing. This is claim 3

In that time the kernel executed 131 instructions and used 1477 clocks. The next `mov sp,r0` finishes in 8 clocks.
At T = 1426 there is another place where `Mode` becomes user for 1 clock. The entry assembler is executing the instruction that restores the user SP (`mtpi sp`).

### In a program that catches it, it is not ignored

Claim 3 has the condition "if not caught". The reason this condition is needed is the other entry, `fcrt0.s` ([`s4/fcrt0.s`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/source/s4/fcrt0.s)).

```asm
start:
    sys  signal; 4; fptrap
    setd
```

Programs built with `cc -f` have this entry in place of `crt0.s`. `fptrap` is a routine that executes FP11 instructions one by one in software.
The first `sys signal; 4; fptrap` registers it as the SIGINS handler, so it is called every time an FP11 instruction traps. This is how programs that use floating point run on a machine without an FPU.
If SETD were ignored here, `fptrap` would run without knowing about the switch to double precision. So for a process that catches SIGINS, the kernel delivers the SETD trap as it is.

`units`, which converts units, uses this entry. Stopping at the entry of `fptrap` (`dec reenter` at address 007100), the user SP is 177760 and the top 2 words are 000010 and 170004.
The SP before the trap was 177764. The kernel's `psig()` pushed the 2 words, building on the user stack the same 2 words the CPU pushes on an interrupt.
They are listed with the SETD fetch (address 6) as T = 0. These are the values of a run in which no interrupt came in between.

| T [clocks] | Address | Mode | What happened |
| --- | --- | --- | --- |
| 0 | 000006 | user | instruction word 170011 appears on the bus |
| 638 | 000006 | user | `fuiword(pc-2)` reads 170011 |
| 738 | 140352 | kernel | reads `u.u_signal[SIGINS]`. The value is 007100 |
| 805 | 022644 | kernel | enters `psignal()` |
| 1372 | 023144 | kernel | enters `psig()` |
| 2019 | 177762 | user | writes the old PS 170004 on the user stack |
| 2265 | 177760 | user | writes the old PC 000010 on the user stack |
| 2412 | 141774 | kernel | rewrites the return address on the kernel stack to 007100 |
| 2997 | 000522 | kernel | fetches `rtt` |
| 3008 | 007100 | user | fetches `dec reenter` of `fptrap` |
| 3184 | 000006 | user | `fptrap` reads 170011 from the word before the return address |
| 3335 | 007502 | user | fetches the `bis` that sets the double-precision flag |
| 3517 | 007636 | user | fetches `rti` |
| 3527 | 000010 | user | the fetch of `mov sp,r0` at address 10 starts. SP is back at 177764 |

- Up to T = 738 it does not differ from `ls` by a single clock. The split is the value of `u.u_signal[SIGINS]`, which here holds 007100, the address of `fptrap`
- The PC `rtt` pops is 007100, rewritten at T = 2412. The return goes to the handler, not to the instruction after SETD
- `fptrap` reads the stopped instruction itself, the same way the kernel does. Handling SETD is one instruction that sets the double-precision flag in its own status word
- The final `rti` runs in user mode, pops the 2 words `psig()` pushed, and returns to address 10
- Inside the kernel it is 263 instructions and 3008 clocks, inside `fptrap` 47 instructions and 519 clocks. 3527 clocks in all, 2.4 times as long as `ls`

`psig()` does not remove the registration of the SIGINS handler alone after calling it. Every FP11 instruction `units` executes goes along this path.

The Seventh Edition `trap.c` still has the same comment and the same test ([`trap.c`](https://github.com/dspinellis/unix-history-repo/blob/Research-V7/usr/sys/sys/trap.c)). Its `crt0.s` also starts with `setd` ([`csu`](https://github.com/dspinellis/unix-history-repo/tree/Research-V7/usr/src/libc/csu)).
With this design the same `ls` runs unchanged on machines with and without an FPU. In exchange, a machine without an FPU goes through one trap that is only ignored every time it runs a C command.

## Values to check

The test Wasm model of 391e29d of soft-fpga was run on Node 24.14 (2026-11-22). Addresses are octal, and T counts from the clock at which the SETD instruction word appears on the bus.

| Item | Value | Kind |
| --- | --- | --- |
| executables in `/bin`, `/usr/bin`, `/etc` | 112. 79 start with `setd`, 6 with `fcrt0`, 27 others | checked by running (test disk) |
| word at address 0 of `/bin/ls` | 170011 | checked by running |
| clock at which `TRAP` is up | T = 2 (1 clock) | checked by running |
| the 2 words of vector 010 | 000320 (T = 8), 000341 (T = 11) | checked by running |
| the 2 words pushed on the kernel stack | 170004 (T = 14), 000002 (T = 17) | checked by running |
| the kernel's first instruction appears on the bus | T = 20 | checked by running |
| re-reading by `fuiword` | T = 638, value 170011 | checked by running |
| `u.u_signal[SIGINS]` (`ls`) | 000000 (T = 738) | checked by running |
| return to address 2 (`ls`) | T = 1477, 131 instructions in the kernel | checked by running |
| user SP (`ls`) | 177754 before and after | checked by running |
| `cat /etc/ttys` | the trigger does not fire | checked by running |
| `u.u_signal[SIGINS]` (`units`) | 007100 | checked by running |
| user stack at the entry of `fptrap` | SP 177760, 000010 and 170004 | checked by running |
| enters `fptrap`, returns to address 10 (`units`) | T = 3008, T = 3527 (263 kernel instructions, 47 `fptrap` instructions) | checked by running |
| `units` on a run with an interrupt | 3578–3593 clocks to `fptrap` (312–313 kernel instructions) | checked by running |
| time of one clock, and seconds for 1477 clocks | not measured | not checked |

- The user SP of 177754 is the value when `ls /usr/sys` is typed. Arguments are pushed on the stack, so typing it differently changes this value
- With `units`, an interrupt often comes in between typing and SETD. The script idles 50,000 clocks before `units` to get a run without one. Five runs with the idling at 0, 100,000, 150,000, 200,000 and 250,000 clocks all had an interrupt
- Running the same steps twice, the output does not change by a single character

## Verification by simulation

`sim/11-setd-trap.mjs` was run against 391e29d of soft-fpga (Node 24.14, 2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| count of executables | 79, 6, 27 (112 in all) | same | Agrees |
| T and values of the entry table | 0, 2, 6, 8, 11, 14, 17, 20 | same (checked on the clock-by-clock record) | Agrees |
| transitions of `RD`, `WR`, `TRAP`, `User` in Fig. 2 | as in the figure | same as the clock-by-clock record | Agrees |
| readings of Fig. 2 | X1 = 0.5 µs, X2 = 20.5 µs, ΔX (Δ is delta) = 20 µs (20 clocks on the provisional scale) | same as the readings of `check` | Agrees |
| return table of `ls` | 248, 638, 713, 738, 762, 999, 1467, 1472, 1475, 1477 | same | Agrees |
| kernel instruction count for `ls` | 131 | same. `psignal` and `psig` are not passed through | Agrees |
| table of `units` | 14 rows, 0–3527 | same | Agrees |
| instructions and clocks of `fptrap` | 47 instructions, 519 clocks | same | Agrees |
| 3527 ÷ 1477 | 2.4 times | 2.39 | Agrees (calculation) |
| soft-fpga's test `tests/setd` | 17 cases | all 17 passed | Agrees |
| steps in the browser (presets) | as in the procedure | needs a browser. The preset names were checked in soft-fpga's source | Out of scope |
| that the core has no FPU | every 17xxxx instruction traps | read the illegal-instruction decision in the RTL. FP11 instructions were not tried one by one | Agrees (read) |

## Sources

Original work. The subject and the observation steps follow soft-fpga's document [The first instruction of a C program is an ignored illegal instruction (in Japanese)](https://github.com/tommie-jp/soft-fpga/blob/main/docs/09-PDP11/28-setd-the-trap-is-ignored.md), with the numbers taken again.

- Tools, page and tests (`examples/09-pdp11/tests/setd`): [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The public page is <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- CPU RTL: Brad Parker's [cpus-pdp11](https://github.com/lisper/cpus-pdp11)
- UNIX Sixth Edition source: [the V6 tree of TUHS](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/trap.c) (`ken/trap.c`, `ken/sig.c`, `s4/crt0.s`, `s4/fcrt0.s`). It is published under [Caldera's 2002 license](https://www.tuhs.org/Archive/Caldera-license.pdf)
- Seventh Edition source: the Research-V7 branch of [dspinellis/unix-history-repo](https://github.com/dspinellis/unix-history-repo/blob/Research-V7/usr/sys/sys/trap.c)
