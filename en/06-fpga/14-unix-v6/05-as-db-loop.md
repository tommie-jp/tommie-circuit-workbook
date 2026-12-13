---
book: fpga
chapter: 14
id: 14-5
title: Catching your own instruction with as, nm and od — a small loop on the waveform
tier: 300
source: 自作 (道具とハーネスは tommie-jp/soft-fpga の examples/09-pdp11、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。動いているのは UNIX 第 6 版で、Caldera International が 2002 年に出したライセンスで配られている。RTL は題に写さず、UNIX のソースは数行だけ引く)
board: —
device: WEB
ja: 94d0c088fcc7683210e9b63c856c9441f4c71f1c
---

# 14-5 Catching your own instruction with as, nm and od — a small loop on the waveform

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the browser and the PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by running the test Wasm model in 391e29d of soft-fpga (`examples/09-pdp11/tests/sim-test.wasm`) under Node 24 (2026-11-22, `sim/05-as-loop.mjs`).
> The disk was replaced with the one the public page serves (md5 `75669c34…`). The script puts keys in at fixed intervals, so the T numbers are the same every time.
> The browser screen was not opened today. The names on the screen were checked in the page's source. It has not been run on a real FPGA board.

In 14-4, instructions were written straight into main memory without booting UNIX. In this exercise you make a program inside UNIX and stop the Logic Analyzer at the clock in which one of its instructions runs.

UNIX Sixth Edition has the assembler `as`. You pass a 5-instruction loop through `as`, read the resulting file with `od` and `nm`, and learn the address and the word of the instruction you want to stop at. You put both into the trigger and then run it.

On UNIX, other programs and the kernel use the same addresses too. If you stop on the address alone, it stops on something else before your instruction. The second half of this exercise is about checking where it stopped.

In this exercise you do four things.

1. Make the loop with `as` and read the address and the instruction word with `od` and `nm`
2. Stop at the clock where both the address and the instruction word match, and see that one pass of the loop is 14 clocks
3. Count the clocks of the whole loop and find the interrupt that came in partway
4. See it stop inside the kernel when stopping on the address alone, and when running it a second time

## The program

```asm
start:
        mov     $1000,r0
        clr     r1
loop:
        add     r0,r1
        sob     r0,loop
        sys     1
```

- It sets R0 to 1000 (octal; 512 decimal) and R1 to 0. The loop adds R0 to R1, decrements R0 and goes back if it is not 0. It runs 512 times
- Numbers in `as` are octal. To write decimal, add a dot: `1000.`. Immediate values start with `$`
- `sys 1` is the system call that ends the program (exit), and it becomes a `TRAP` instruction (14-7)
- Labels use names. soft-fpga's notes say that the `as` on this disk dies on numeric labels of the form `1:` and `1b` (not tried in this exercise)

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/05-as-db-loop.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Read the address and the instruction word, and put them into the trigger

rectangle "loop.s\n(typed in with cat)" as SRC #FFF8E1
rectangle "as loop.s\n→ a.out (64 bytes)" as AS #FFF8E1
rectangle "nm a.out\nloop is at address 6" as NM #E6F4EA
rectangle "od a.out\nthe word at address 6 is 060001" as OD #E6F4EA
rectangle "Trigger\nPC + Data\nPC(8) = 6, DATA(8) = 060001" as TRIG #E3F2FD
rectangle "run a.out\n→ it stops" as RUN #E3F2FD

SRC --> AS
AS --> NM
AS --> OD
NM --> TRIG : address
OD --> TRIG : instruction word
TRIG --> RUN
@enduml
```

</details>

## Procedure

### Make it and stop it in the browser

1. Boot UNIX on the public page <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/> and log in as `root` (14-1)
2. Type `cat >loop.s`, type the 7 lines above, and finish with Ctrl + D. The page's `EDITOR` button does the same
3. Type `as loop.s`. If the prompt comes back with no output, it went through. `a.out` is made
4. Read the address and the word with `nm a.out` and `od a.out` ("What the results show" below)
5. Set `Smpl:` of the Logic Analyzer to `1tick/smpl`
6. Set the Trigger kind to `PC + Data`, enter `6` in `PC(8)`, `060001` in `DATA(8)` and `40` in `Post`, and press `Set`
7. Type `a.out`. `⏸ Triggered!` appears and it stops
8. Check that `Mode` at the stopping point is `User` and `istate` is `f1`. If not, press `Resume`

### Check on a PC

```bash
# bash on WSL2
git clone https://github.com/tommie-jp/soft-fpga.git
curl -O https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
node <workbook>/06-fpga/14-unix-v6/sim/05-as-loop.mjs soft-fpga unix_v6_rk05.dsk
```

The script does the same with the input queue in place of keys. It boots UNIX twice, so it takes about 30 seconds on a PC. The start of the output is as follows.

```text
--- as loop.s (4500000 clocks)
--- ls -l a.out (2000000 clocks)
-rwxrwxrwx  1 root       64 Aug 15 00:13 a.out
--- od a.out (2300000 clocks)
0000000 000407 000014 000000 000000 000030 000000 000000 000000
0000020 012700 001000 005001 060001 077002 104401 000000 000000
0000040 000000 000000 000000 000000 072163 071141 000164 000000
0000060 000002 000000 067554 070157 000000 000000 000002 000006
0000100
--- nm a.out (1400000 clocks)
000006t loop
000000t start
--- db a.out, 0,6?
Memory fault -- Core dumped
```

The clock counts are from finishing typing until the prompt comes back, counted in steps of 100,000 clocks.

## What the results show

### Reading the address and the word from od and nm

`a.out` is 64 bytes and has three parts.

| Position in the file (octal) | Contents |
| --- | --- |
| 0–17 | the 8-word header. 000407 marks an executable file, 000014 is the program size (12 bytes), 000030 the size of the symbol table (24 bytes) |
| 20–33 | the 6 words of the program |
| 34–77 | relocation information (all 0) and the symbol table (`start` = 0, `loop` = 6) |

UNIX places the program from user address 0. Position 20 of the file becomes address 0.

| Address (octal) | Word | Instruction | Clocks (14-4) |
| --- | --- | --- | --- |
| 0 | 012700 001000 | `mov $1000,r0` | 11 |
| 4 | 005001 | `clr r1` | 7 |
| 6 | 060001 | `add r0,r1` | 8 |
| 10 | 077002 | `sob r0,loop` | 6 |
| 12 | 104401 | `sys 1` | 6, plus the trap entry |

- `nm` prints names and addresses. `loop` is 6
- The `add r0,r1` to stop at is at address 6, and its word is 060001. 06 is `ADD`, 00 the source R0, and 01 the destination R1
- The low 6 bits of 077002 (2) are the number of words to go back. Going back 2 words from 12, the address of the next instruction, gives 6

### db dies

UNIX Sixth Edition has the debugger `db`. In the steps of soft-fpga's notes, typing `0,6?` after `db a.out` disassembles the first 6 instructions. On this model it printed `Memory fault -- Core dumped` and died. With the disk embedded in the test model it was `Illegal instruction -- Core dumped`. The cause has not been followed. soft-fpga's notes also say `db` does not work and recommend `nm` and `od`.

Even without a disassembler, the table above can be made by hand for the program of this exercise.

### Where it stopped — one pass of the loop is 14 clocks

The `PC + Data` trigger fires at the clock where, during a read (`RD` is 1), the virtual bus address equals `PC(8)` and the bus data equals `DATA(8)`. The first time `a.out` was run, it fired at T = 35,911,931.

```text
T=35911931, mode User, PC 000006, VA 000006, physical address 163106, data 060001, istate f1, instruction register 005001, UISA0 1631, R0 001000
```

The clocks around the firing are drawn as a figure. The clock at which `add` enters f1 is set to 0. The figure uses a provisional scale of 1 clock = 1 µs, and each state row is 1 only while istate has that value. `Fire` is a row made for the figure, placed at the firing clock.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/logic/05-as-db-loop.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 One pass is 14 clocks, add 8 and sob 6
device: generic
time: 3us/div
start: -1us
signals:
  CLK: clock 1MHz
  f1: edges -1us=0 0us=1 3us=0 8us=1 11us=0 14us=1 17us=0 22us=1 25us=0 28us=1
  c1: edges -1us=0 3us=1 4us=0 11us=1 12us=0 17us=1 18us=0 25us=1 26us=0
  s1: edges -1us=0 4us=1 5us=0 18us=1 19us=0
  d1: edges -1us=0 5us=1 6us=0 19us=1 20us=0
  e1: edges -1us=0 6us=1 7us=0 12us=1 13us=0 20us=1 21us=0 26us=1 27us=0
  w1: edges -1us=1 0us=0 7us=1 8us=0 13us=1 14us=0 21us=1 22us=0 27us=1 28us=0
  RD: edges -1us=0 1us=1 3us=0 9us=1 11us=0 15us=1 17us=0 23us=1 25us=0
  Fire: pulse 2us 1us
cursors: [0us, 14us]
trigger: Fire rising at 2us
```

</details>

| T [clocks] | Instruction | istate | What happens |
| --- | --- | --- | --- |
| 0–2 | `add r0,r1` | f1 | reads address 6. At T = 2 the data becomes 060001 and it fires |
| 3–7 | | c1 s1 d1 e1 w1 | both operands are registers. Main memory is not touched |
| 8–10 | `sob r0,loop` | f1 | reads address 10. R1 has become 001000 |
| 11–13 | | c1 e1 w1 | decrements R0 and sets PC back to 6 |
| 14– | `add r0,r1` | f1 | the second pass. R0 is 000777 |

- `add` takes 8 clocks and `sob` 6, the same as the instructions of the same form counted in 14-4. Neither the MMU being on nor user mode changes that
- The physical bus address is 163106. User page 0 points to block 1631 of main memory, giving 1631 × 100 + 6 (octal) (14-8)
- The instruction register at the firing clock is 005001 (`clr r1`), still the previous instruction. The instruction register changes to 060001 from the next c1

### The whole loop — 7,797 clocks for 512 passes

`a.out` was run without a trigger, and the times the instructions at addresses 6 and 10 entered f1 in user mode were counted.

| Counted | Value |
| --- | --- |
| from the first `add` to the last `sob` | 7,797 clocks |
| 512 passes × 14 clocks | 7,168 clocks |
| difference | 629 clocks |
| entries into the trap entry (t0) during the loop | 1 |
| times `add` entered f1, times `sob` entered f1 | 513, 512 |

- The 629-clock difference is one interrupt that came in partway. The clock of this model interrupts every 10,000 clocks (14-3), so a 7,000-clock loop usually catches one
- `add` enters f1 one extra time because of the fetch in progress that the interrupt threw away. As seen in 14-4, the CPU starts fetching the next instruction before moving to the trap entry. After returning it fetches the same address again
- What the interrupt does is seen in 14-9

### On the address alone it stops somewhere else

With the kind set to `PC Match` and stopping on address 6 alone, it stopped after typing `a.out` but before your program ran.

```text
--- PC match (address 6), 1st: stopped=1
T=24057945, mode Kernel, PC 003000, VA 000006, physical address 150106, data 006520, istate d4, instruction register 006520, UISA0 1501, R0 000010
```

- It stopped inside the kernel (PC 003000), and istate is d4. It is a data read, not an instruction fetch
- The instruction register 006520 is `mfpi (r0)+`, the instruction "read 1 word from an address of the previous mode (user)". When the shell makes a copy of itself (fork), the kernel copies main memory 64-byte block by block. Each time, it reads address 6 within the block
- Set again, it stopped again at the next clock of the same read and at the next block (physical address 150206)
- `PC Match` looks only at "the virtual address during a read". It looks neither at whether the read is an instruction fetch nor at the mode

### The second time, it stops on the read before erasing

With `PC + Data`, the first time it stopped at your own `add`. Setting the same trigger again and typing `a.out` once more, it stopped somewhere else this time.

```text
--- PC and data match, 2nd: stopped=1
T=36621524, mode Kernel, PC 003104, VA 000006, physical address 163106, data 060001, istate d4, instruction register 006620, UISA0 1631, R0 000010
```

- Inside the kernel (PC 003104), with the instruction register at 006620 (`mtpi (r0)+`). It is the instruction "write 1 word to an address of the previous mode"
- Before placing a new program, the kernel fills its place with 0. `clearseg` in the UNIX source is that 3-instruction loop

```asm
1:
        clr     -(sp)
        mtpi    (r0)+
        sob     r1,1b
```

- `mtpi` in this core reads the same address once before writing (d4). There was the 060001 left by the first `a.out`. The physical address is the same 163106 as the first time
- So both the address and the word matched, but it was not fetched as an instruction. It only read the leftover of the previous run just before erasing it

In both cases you can tell them apart by `Mode` and `istate` at the stopping point. Your own instruction is `User` and `f1`; a read by the kernel is `Kernel` and `d4`. Adding "user mode" and "f1" to the condition to exclude these from the start is covered with the expression trigger of 14-6.

## Values to check

`sim-test.wasm` of 391e29d of soft-fpga was run on Node 24.14 and booted with the public page's disk (2026-11-22).

| Item | Value | Kind |
| --- | --- | --- |
| size of `a.out` | 64 bytes (header 16, program 12, relocation 12, symbol table 24) | checked by running |
| address of `loop` | 6 (`nm`) | checked by running |
| word at address 6 | 060001 (position 26 of `od`) | checked by running |
| clocks for `as loop.s` | about 4.5 million (steps of 100,000) | checked by running |
| `db a.out` | dies (`Memory fault -- Core dumped`) | checked by running |
| first firing of `PC + Data` | user mode, f1, physical address 163106, R0 = 001000 | checked by running |
| `add r0,r1`, `sob r0,loop` | 8, 6 clocks | checked by running |
| one pass of the loop | 14 clocks (ΔX (Δ is delta) = 14 µs in Fig. 2, provisional scale) | checked by running |
| the whole loop | 7,797 clocks (512 × 14 = 7,168, plus 629 for one interrupt) | checked by running |
| where `PC Match` (address 6) stops | the kernel's `mfpi (r0)+` (PC 003000, d4) | checked by running |
| where the second `PC + Data` stops | the kernel's `mtpi (r0)+` (PC 003104, d4), the same physical address 163106 | checked by running |
| final value of R1 | 000400 (512 + 511 + … + 1 = 131,328 cut to 16 bits) | calculated value (not looked at) |
| the steps on the browser screen | — | not checked (not opened today) |

The T numbers (35,911,931 and so on) are set by when the script puts the keys in. Typing by hand in the browser gives different numbers.

## Verification by simulation

`sim/05-as-loop.mjs` was run (Node 24.14, 2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| output of `od`, `nm`, `ls -l` | as on the left | same. Two runs gave matching output | Agrees |
| instruction words | 012700 001000 005001 060001 077002 104401 | same as words assembled by hand from the instruction format | Agrees (calculation) |
| T table of Fig. 2 | f1 0–2, c1 3, s1 4, d1 5, e1 6, w1 7, f1 8–10, c1 11, e1 12, w1 13 | same as the clock-by-clock output around the firing | Agrees |
| readings of Fig. 2 | X1 = 0, X2 = 14 µs, ΔX = 14 µs | same as the readings of `logic-fence check` | Agrees |
| the whole loop | 7,797 = 7,168 + 629, t0 once | same | Agrees |
| where `PC Match` stops three times in a row | physical addresses 150106, 150106, 150206 | same. The second was the clock after the first (the second clock of the same read) | Agrees |
| the 3 instructions of `clearseg` | 005046, 006620, 077103 at PC 003100–003104 | they appear in that order in the output of the 23 clocks before it stops. The source was read in `/usr/sys/conf/m40.s` on the disk | Agrees |
| `db` with the embedded disk | `Illegal instruction -- Core dumped` | seen on a locally built test model | Out of scope (different disk) |
| why `db` dies | not followed | — | Out of scope |
| `as` dying on numeric labels | not tried | — | Out of scope |
| browser screen | — | not opened today | Out of scope |

## Sources

Original work.

- Tools, harness (the trigger in `examples/09-pdp11/cxx/harness.cpp`), test model and the notes on `as` and `db`: [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The public page is <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- CPU RTL: [lisper/cpus-pdp11](https://github.com/lisper/cpus-pdp11) (Brad Parker. No license is stated, only a copyright notice)
- UNIX Sixth Edition manual and source: [as](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/man/man1/as.1), [nm](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/man/man1/nm.1), [db](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/man/man1/db.1); `clearseg` and `copyseg` are in [`usr/sys/conf/m40.s`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/conf/m40.s) (TUHS). The terms of distribution are [Caldera International's 2002 license](https://www.tuhs.org/Archive/Caldera-license.pdf)
