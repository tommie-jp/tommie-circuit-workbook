---
book: fpga
chapter: 14
id: 14-4
title: Bus cycles of one instruction — reading fetch to write with istate
tier: 300
source: 自作 (道具とハーネスは tommie-jp/soft-fpga の examples/09-pdp11、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。状態の名前は RTL の定数の名前をそのまま使い、RTL は題に写さない)
board: —
device: WEB
ja: 9fa065d27b0f16e592644a7dc8fa067a18de6128
---

# 14-4 Bus cycles of one instruction — reading fetch to write with istate

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the browser and the PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by running the test Wasm model in 391e29d of soft-fpga (`examples/09-pdp11/tests/sim-test.wasm`) under Node 24 (2026-11-22, `sim/04-instr-clocks.mjs`).
> UNIX is not booted: instructions are written straight into main memory and run one clock at a time. The browser screen was not opened today. It has not been run on a real FPGA board.

In Chapter 11 you built a CPU that splits one instruction into a few clocks of "fetch, decode, execute". The PDP-11 core is built the same way: a 5-bit state machine called **istate** splits one instruction into a few states.

The difference is that the length of an instruction is not fixed. A PDP-11 instruction can take its operands from a register or from main memory. Taking one from main memory needs read clocks, and putting the result back into main memory needs write clocks. The same `MOV` takes 8 clocks or 25 clocks depending on how its operands are written.

This exercise does three things.

1. Read the states one instruction goes through, one clock at a time
2. Count how many clocks one access to main memory adds
3. Tabulate the clocks of 31 instructions with different ways of writing the operands (addressing modes), and check the counting rule

## istate — the states that split an instruction

The low 5 bits of the fifth word of the ring (4-8) are istate, and the 16 bits above them are the instruction register (the word of the fetched instruction). On the Logic Analyzer screen (4-2) they are the `istate` and `ISN` rows. They are hidden by default, so show them from the list of rows.

| Value | Name | What it does | Main memory |
| --- | --- | --- | --- |
| 1 | f1 | fetches the instruction. Advances PC by 2 | read |
| 2 | c1 | decodes the instruction | — |
| 3–6 | s1–s4 | prepares the source operand | s2, s3, s4 read |
| 7–10 | d1–d4 | prepares the destination operand | d2, d3, d4 read |
| 11 | e1 | computes. Sets the flags | — |
| 12 | w1 | writes the result back | writes if the destination is in main memory |
| 13–15 | o1–o3 | pops from the stack (return address, PSW) | read |
| 17 | p1 | pushes onto the stack | write |
| 18–22 | t0–t4 | entry of traps and interrupts. Reads the vector, pushes PSW and PC | t1, t2 read, t3, t4 write |
| 23, 0 | i1, h1 | waits for an interrupt with `WAIT`, stops with `HALT` | — |

The names are those of the constants in the RTL. The kind of instruction and the way its operands are written decide which states it goes through.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/04-bus-cycle-istate.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 States of an instruction with two operands — states that touch main memory (colored) take 3 clocks

rectangle "f1\nfetch the instruction" as F #FFD9A0
rectangle "c1\ndecode" as C #FFFFFF
rectangle "s1\nprepare source" as S1 #FFFFFF
rectangle "s2, s3\nform the address" as S2 #FFD9A0
rectangle "s4\nread source value" as S4 #FFD9A0
rectangle "d1\nprepare destination" as D1 #FFFFFF
rectangle "d2, d3\nform the address" as D2 #FFD9A0
rectangle "d4\nread old value\nof destination" as D4 #FFD9A0
rectangle "e1\ncompute" as E #FFFFFF
rectangle "w1\nwrite back (colored\nif to main memory)" as W #FFFFFF

F -right-> C
C -right-> S1
S1 -right-> S2 : address needs\nthe next word
S2 -right-> S4
S1 -right-> S4 : address is\nin a register
S1 -down-> D1 : source is a register
S4 -down-> D1
D1 -right-> D2 : address needs\nthe next word
D2 -right-> D4 : old value needed
D1 -right-> D4 : address in a register,\nold value needed
D1 -down-> E : destination is a register,\nor old value not needed
D2 -down-> E : old value\nnot needed
D4 -down-> E
E -right-> W
@enduml
```

</details>

## Procedure

### Count on a PC

```bash
# bash on WSL2
git clone https://github.com/tommie-jp/soft-fpga.git
curl -O https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
node <workbook>/06-fpga/14-unix-v6/sim/04-instr-clocks.mjs soft-fpga unix_v6_rk05.dsk
node <workbook>/06-fpga/14-unix-v6/sim/04-instr-clocks.mjs soft-fpga --trace 'MOV 2(R1),R2'
```

The script uses the harness's "initialization without booting UNIX". It fills main memory with 0, writes the instructions in a row from address 1000, sets PC to 1000 and releases reset. The ring takes one sample every clock.

Three setup instructions set SP to 1000, R1 to 2000 and R3 to 2100, and then the instructions under test run from the top in order. An instruction boundary is "the clock in which istate enters f1". Around address 2000 there is data that can be read as indirect addresses.

The disk is used only when the second half of the script boots UNIX (the public page's disk, 14-3). With `--trace`, the named instruction is printed one line per clock.

```text
MOV 2(R1),R2 clock by clock (T = count from the first clock of this instruction)
 T istate rd wr VA     addr_p data   PC     isn    R1     R2
 0 f1     0  0  001034 001034 002000 001036 012701 002000 000111
 1 f1     1  0  001036 001036 002000 001036 012701 002000 000111
 2 f1     1  0  001036 001036 016102 001036 012701 002000 000111
 3 c1     0  0  001036 001036 016102 001040 016102 002000 000111
 4 s1     0  0  001036 001036 016102 001040 016102 002000 000111
 5 s2     0  0  001036 001036 016102 001042 016102 002000 000111
 6 s2     1  0  001040 001040 016102 001042 016102 002000 000111
 7 s2     1  0  001040 001040 000002 001042 016102 002000 000111
 8 s4     0  0  001040 001040 000002 001042 016102 002000 000111
 9 s4     1  0  002002 002002 000002 001042 016102 002000 000111
10 s4     1  0  002002 002002 002022 001042 016102 002000 000111
11 d1     0  0  002002 002002 002022 001042 016102 002000 000111
12 e1     0  0  002002 002002 002022 001042 016102 002000 000111
13 w1     0  0  002002 002002 002022 001042 016102 002000 000111
```

The numbers are octal. `VA` is the address on the bus, `data` is the bus data, and `isn` is the instruction register.

### Look in the browser

On the public page <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>, the same shape is visible after booting UNIX (14-1). The names on the screen were checked in the page's source, but the steps were not carried out today.

1. Set `Smpl:` of the Logic Analyzer to `1tick/smpl`. With the default `4tick/smpl` only one clock in four is visible, and states that last one clock (c1, e1 and others) are lost
2. Show `istate` and `ISN` from the list of rows
3. Set the Trigger kind to `Fetch (istate=f1)` and press `Set`. It fires at the next clock that enters f1, takes as many samples as the `Post` number (100 by default) and stops
4. Read the sequence of istate and `RD`, `WR` to the right of the firing point
5. Continue with `Resume`

Inside UNIX you cannot choose the instruction at which it stops. Ways to choose are covered in 14-5 and 14-6.

## What the results show

### One access to main memory takes 3 clocks

`MOV 2(R1),R2` is the instruction "put the word at address R1 + 2 into R2", and it has two words. The first word is the instruction (016102) and the second is the number to add (2). The 14 lines above are drawn as a figure. The figure uses a provisional scale of 1 clock = 1 µs, and each state row is 1 only while istate has that value.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/logic/04-bus-cycle-istate-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 MOV 2(R1),R2 takes 14 clocks, 3 reads
device: generic
time: 2us/div
start: -2us
signals:
  CLK: clock 1MHz
  f1: edges -2us=0 0us=1 3us=0 14us=1 17us=0
  c1: pulse 3us 1us
  s1: pulse 4us 1us
  s2: pulse 5us 3us
  s4: pulse 8us 3us
  d1: pulse 11us 1us
  e1: pulse 12us 1us
  w1: edges -2us=0 -1us=1 0us=0 13us=1 14us=0
  RD: edges -2us=0 1us=1 3us=0 6us=1 8us=0 9us=1 11us=0 15us=1 17us=0
cursors: [0us, 14us]
trigger: f1 rising at 0us
```

</details>

| T [clocks] | istate | What happens |
| --- | --- | --- |
| 0 | f1 | prepares to put PC (1036) on the bus address. `RD` is still 0 |
| 1–2 | f1 | `RD` is 1. The data (016102) appears in the second clock |
| 3 | c1 | the instruction register becomes 016102, and PC has advanced to 1040 |
| 4 | s1 | the source operand has the "address needs a word" form, so it decides to read the next word |
| 5–7 | s2 | reads the number to add (2) from address 1040. PC advances to 1042 |
| 8–10 | s4 | reads the operand value (2022) from address 2002 (R1 + 2) |
| 11 | d1 | the destination operand is R2. Main memory is not touched |
| 12 | e1 | the `MOV` operation (just passes the value) and the flags |
| 13 | w1 | writes the result back to R2. R2 changes in the next clock |

- Every state that touches main memory takes 3 clocks. The first clock prepares the address, and `RD` (`WR` when writing) is 1 in the remaining 2 clocks. The data can be read in the last clock
- A state that does not touch main memory takes 1 clock
- So the clocks of an instruction are "number of states that do not touch + 3 × number of states that touch". `MOV 2(R1),R2` is 5 + 3 × 3 = 14

The cursors are on the first clock of the instruction and on the first clock of the next instruction. ΔX (Δ is delta) is the clock count of this instruction.

### Read, modify, write

`INC (R1)` is the instruction "add 1 to the word at the address R1 points to", and it has only one operand. It skips the s states, reads the value in a d state and writes it back in w1.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/logic/04-bus-cycle-istate-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 INC (R1), 12 clocks, read d4, write w1
device: generic
time: 2us/div
start: -2us
signals:
  CLK: clock 1MHz
  f1: edges -2us=0 0us=1 3us=0 12us=1 15us=0
  c1: pulse 3us 1us
  d1: pulse 4us 1us
  d4: pulse 5us 3us
  e1: pulse 8us 1us
  w1: edges -2us=0 -1us=1 0us=0 9us=1 12us=0
  RD: edges -2us=0 1us=1 3us=0 6us=1 8us=0 13us=1 15us=0
  WR: pulse 10us 2us
cursors: [0us, 12us]
trigger: f1 rising at 0us
```

</details>

- d4 reads 000266 from address 2000, e1 adds 1, and w1 writes 000267 to the same address
- w1 takes 3 clocks. `WR` is 1 in the last 2 clocks
- The time scale is the same as in Fig. 2. The 3 s states (7 clocks) are gone, d4 and the write are added, and the total is 12 clocks

### Ways of writing the operands and clock counts

The measured instructions are listed with the states they went through. `×3` means 3 clocks in a row.

| Instruction | Clocks | Sequence of istate | Main memory |
| --- | --- | --- | --- |
| `BR`, `BNE`, `NOP` | 6 | f1×3 c1 e1 w1 | read 1 |
| `INC R2` | 7 | f1×3 c1 d1 e1 w1 | read 1 |
| `MOV R0,R2`, `ADD R0,R2` | 8 | f1×3 c1 s1 d1 e1 w1 | read 1 |
| `CLR (R1)` | 9 | f1×3 c1 d1 e1 w1×3 | read 1, write 1 |
| `MOV R2,(R1)` | 10 | f1×3 c1 s1 d1 e1 w1×3 | read 1, write 1 |
| `TST (R1)` | 10 | f1×3 c1 d1 d4×3 e1 w1 | read 2 |
| `MOV #1234,R2`, `MOV (R1),R2`, `MOV (R1)+,R2`, `MOV -(R1),R2`, `MOVB (R1),R2`, `ADD (R1),R2` | 11 | f1×3 c1 s1 s4×3 d1 e1 w1 | read 2 |
| `INC (R1)` | 12 | f1×3 c1 d1 d4×3 e1 w1×3 | read 2, write 1 |
| `MOV R2,2(R1)` | 13 | f1×3 c1 s1 d1 d2×3 e1 w1×3 | read 2, write 1 |
| `MOV (R1),(R3)` | 13 | f1×3 c1 s1 s4×3 d1 e1 w1×3 | read 2, write 1 |
| `ADD R2,(R1)` | 13 | f1×3 c1 s1 d1 d4×3 e1 w1×3 | read 2, write 1 |
| `MOV 2(R1),R2`, `MOV @(R1)+,R2` | 14 | f1×3 c1 s1 s2×3 s4×3 d1 e1 w1 | read 3 |
| `CMP (R1),(R3)` | 14 | f1×3 c1 s1 s4×3 d1 d4×3 e1 w1 | read 3 |
| `ADD R2,2(R1)` | 16 | f1×3 c1 s1 d1 d2×3 d4×3 e1 w1×3 | read 3, write 1 |
| `MOV @2(R1),R2` | 17 | f1×3 c1 s1 s2×3 s3×3 s4×3 d1 e1 w1 | read 4 |
| `MOV 2(R1),4(R3)` | 19 | f1×3 c1 s1 s2×3 s4×3 d1 d2×3 e1 w1×3 | read 4, write 1 |
| `MOV @2(R1),@4(R3)` | 25 | f1×3 c1 s1 s2×3 s3×3 s4×3 d1 d2×3 d3×3 e1 w1×3 | read 6, write 1 |

- The immediate `#1234` is "read the word PC points to and advance PC", that is `(PC)+`. So `MOV #1234,R2` has the same sequence as `MOV (R1)+,R2`. The PDP-11 design that treats PC as one of the registers (R7) shows up directly in the sequence of states
- `MOV` and `CLR` do not need the old value of the destination, so they skip d4. `ADD` and `INC` need the old value, so they go through it. These 3 clocks are the difference between `MOV R2,(R1)` at 10 clocks and `ADD R2,(R1)` at 13 clocks
- `TST` and `CMP` only set the flags and do not write. They go through w1, but it ends in 1 clock
- A branch took 6 clocks whether it jumped or not
- The shortest measured was 4 states (6 clocks), the longest 11 states (25 clocks). The RTL comment says "shortest 3 states, longest 12 states". This exercise has not found an instruction that needs only 3 states or one with 12 states

### Jump, call, interrupt

| Instruction | Clocks | Sequence of istate | Main memory |
| --- | --- | --- | --- |
| `JMP @#address` | 10 | f1×3 c1 d1 d2×3 e1 w1 | read 2 |
| `JSR PC,@#1400` | 13 | f1×3 c1 d1 d2×3 p1×3 e1 w1 | read 2, write 1 (pushes the return address) |
| `RTS PC` | 9 | f1×3 c1 e1 o3×3 w1 | read 2 (pops the return address) |
| `TRAP 0` | 6 | f1×3 c1 e1 w1 | read 1 |
| trap entry | 16 | f1×3 t0 t1×3 t2×3 t3×3 t4×3 | read 3, write 2 |
| `RTI` | 11 | f1×3 c1 e1 o1×3 o2×3 | read 3 |

- The `TRAP` instruction itself ends in 6 clocks. The CPU starts fetching the next instruction (f1), throws it away and moves to t0. t1 and t2 read the new PC and PSW from the vector (addresses 34 and 36), and t3 and t4 push the old PSW and PC onto the stack
- From starting to fetch `TRAP` to starting to fetch the first instruction of the entry takes 6 + 16 = 22 clocks. Returning with `RTI` takes 11 clocks, so just going there and back costs 33 clocks
- Interrupts go through the same t0–t4 (14-9). A UNIX system call continues with kernel processing after these 22 clocks (14-7)

### The same inside UNIX

The second half of the script boots UNIX to `login:`, stops it with the same trigger as the page's `Fetch (istate=f1)`, and lists the instructions that follow.

```text
inside UNIX (after login:): stopped by the Fetch trigger=1, stopped 60 samples after firing
PC 002506 instr 000207 (Kernel) | 9 | f1×3 c1 e1 o3×3 w1 | R002506 R141712
PC 015742 instr 000727 (Kernel) | 6 | f1×3 c1 e1 w1 | R015742
PC 015622 instr 105067 (Kernel) | 12 | f1×3 c1 d1 d2×3 e1 w1×3 | R015622 R015624 W061100
PC 015626 instr 016702 (Kernel) | 14 | f1×3 c1 s1 s2×3 s4×3 d1 e1 w1 | R015626 R015630 R117236
PC 015632 instr 005067 (Kernel) | 12 | f1×3 c1 d1 d2×3 e1 w1×3 | R015632 R015634 W117236
```

- 000207 is `RTS PC` at 9 clocks, 000727 is a branch at 6 clocks, and 016702 is `MOV address,R2` (relative to PC) at 14 clocks. They are the same as the instructions of the same form in the tables above
- While UNIX runs, the MMU is on and addresses are relocated (14-8). The clock counts still do not change. The MMU of this core relocates addresses with combinational logic, so it adds no clocks
- In the user program made in 14-5, too, `ADD R0,R1` took 8 clocks

## Values to check

`sim-test.wasm` of 391e29d of soft-fpga was run on Node 24.14 (2026-11-22).

| Item | Value | Kind |
| --- | --- | --- |
| length of a state that touches main memory | 3 clocks (`RD`, `WR` in the last 2 clocks) | checked by running |
| length of a state that does not touch main memory | 1 clock | checked by running |
| `MOV R0,R2` | 8 clocks | checked by running |
| `MOV 2(R1),R2` | 14 clocks (ΔX = 14 µs in Fig. 2, provisional scale) | checked by running |
| `INC (R1)` | 12 clocks (ΔX = 12 µs in Fig. 3) | checked by running |
| `MOV @2(R1),@4(R3)` | 25 clocks, main memory read 6 times and written once | checked by running |
| branch (taken, not taken) | 6 clocks | checked by running |
| `JSR`, `RTS` | 13, 9 clocks | checked by running |
| trap entry, `RTI` | 16, 11 clocks | checked by running |
| rule for clock counts | states that do not touch + 3 × states that touch | agreed for all 31 measured instructions |
| instructions of the same form inside UNIX | 9, 6, 12, 14 clocks, same as the tables | checked by running |
| clock counts on a real PDP-11 | — | not checked (the real machine is microprogrammed and built differently from this core) |
| steps on the browser screen | — | not checked (not opened today) |

## Verification by simulation

`sim/04-instr-clocks.mjs` was run (Node 24.14, 2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| clock counts and istate sequences of the two tables | as on the left | same. Two runs gave the same output | Agrees |
| T table of Fig. 2 | f1 0–2, c1 3, s1 4, s2 5–7, s4 8–10, d1 11, e1 12, w1 13 | same as the output of `--trace 'MOV 2(R1),R2'` | Agrees |
| readings of Fig. 2 | X1 = 0, X2 = 14 µs, ΔX = 14 µs | same as the readings of `logic-fence check` | Agrees |
| readings of Fig. 3 | X1 = 0, X2 = 12 µs, ΔX = 12 µs | same. Also agrees with the output of `--trace 'INC (R1)'` | Agrees |
| rule for clock counts | states that do not touch + 3 × states that touch | in every row of the tables, the count from the sequence equals the clock count | Agrees (calculation) |
| result of the run | R2 = 000045, address 2000 = 0 | same as the final register line. Intermediate values were not followed | Agrees |
| 5 instructions inside UNIX | 9, 6, 12, 14, 12 | same (booted with the public page's disk) | Agrees |
| instructions with 3 states (shortest) and 12 states (longest) | not found | only 31 instructions were measured | Out of scope |
| the 203 clocks of the first setup instruction | not in the text | right after reset it stays in f1 for 195 clocks. The reason was not followed | Out of scope |
| browser screen | — | not opened today | Out of scope |

## Sources

Original work.

- Tools, harness (`sim_init_bare`, `sim_write_word`, `sim_step_bare` in `examples/09-pdp11/cxx/harness.cpp`) and test model: [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The public page is <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- CPU RTL and state names: [`rtl/pdp11.v`](https://github.com/lisper/cpus-pdp11/blob/master/rtl/pdp11.v) of [lisper/cpus-pdp11](https://github.com/lisper/cpus-pdp11) (Brad Parker. No license is stated, only a copyright notice)
- Instruction word layout and addressing modes: [PDP-11 architecture (Wikipedia)](https://en.wikipedia.org/wiki/PDP-11_architecture)
