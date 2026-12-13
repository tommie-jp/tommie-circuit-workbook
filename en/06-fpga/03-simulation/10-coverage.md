---
book: fpga
chapter: 3
id: 3-10
title: Coverage — finding the lines not tested
tier: 200
source: 自作
board: —
device: SIM
ja: c5d7e7d7f0199d808551a6796193714526225933
---

# 3-10 Coverage — finding the lines not tested

When a testbench says PASS, it only means "no difference for the inputs tried" (3-9).
The word PASS does not tell which parts of the circuit were tested and which were not.
Let the simulator count **how many times each line of the circuit was passed**, and the untested lines show up. This is called **coverage**.

In this exercise a small 4-bit ALU (arithmetic logic unit) runs under a testbench that tries only addition and subtraction.
Verilator's coverage shows that the AND and OR lines were never passed. A bug hidden there is then found by trying more ops.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- Built with `--coverage`, Verilator counts two kinds. **Line coverage** (how many times a line or a `case` branch was passed) and
  **toggle coverage** (how many times each bit changed 0 → 1 and 1 → 0)
- Calling `VerilatedCov::write("coverage.dat")` at the end of the testbench writes the counts to a file
- `verilator_coverage --annotate <output folder> coverage.dat` makes a copy of the Verilog with a count at the head of each line.
  With `--annotate-min 1`, a line passed even once counts as passed. The mark at the head is `%` for a line never passed and `~` for a line partly passed (some toggle points at 0)
- Coverage only **tells you what was not tested**. Whether the answers on the lines passed are right is known only by comparing with the reference model of 3-3
- Rather than aiming at 100 %, read the remaining holes one by one and decide: "test it" or "write the reason it need not be tested"

## Flow diagram

Fig. 1 is the flow for taking coverage.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/10-coverage.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Build with --coverage, run and count, read the count per line

rectangle "alu4.v\ntb_cov.cpp" as SRC #FFF8E1
rectangle "verilator\n--coverage --build" as BUILD
rectangle "./obj_dir/Valu4 2\n(compare with the reference model)" as RUN #E6F4EA
rectangle "coverage.dat" as DAT
rectangle "verilator_coverage\n--annotate" as ANN
rectangle "count per line\n(% = never passed)" as OUT #E6F4EA

SRC --> BUILD
BUILD --> RUN
RUN --> DAT
DAT --> ANN
ANN --> OUT
@enduml
```

</details>

## Verilog

```verilog
// alu4.v
module alu4 (
    input  wire [1:0] op,      // 0: add 1: subtract 2: AND 3: OR
    input  wire [3:0] a,
    input  wire [3:0] b,
    output reg  [3:0] y,
    output reg        zero
);
    always @* begin
        case (op)
            2'd0:    y = a + b;
            2'd1:    y = a - b;
            2'd2:    y = a & b;
            default: y = a | b;
        endcase
        zero = (y == 4'd0);
    end
endmodule
```

There is also a wrong circuit. The OR line is written as XOR.

```text
-            default: y = a | b;
+            default: y = a ^ b;   // meant OR, wrote XOR
```

## Testbench

The whole file is `sim/10-coverage-tb.cpp`. An argument chooses the number of ops to try, and a and b run through all 16 × 16 (3-4).

```cpp
// tb_cov.cpp (excerpt)
const int nop = argc > 1 ? std::atoi(argv[1]) : 4;    // 2 means add and subtract only
Verilated::commandArgs(argc, argv);
for (int a = 0; a < 16; a++) {
    for (int b = 0; b < 16; b++) {
        for (int op = 0; op < nop; op++) {
            top.op = op;
            top.a = a;
            top.b = b;
            top.eval();
            const int y = model(op, a, b);                 // reference model
            const bool ng = top.y != y || top.zero != (y == 0);
            if (ng) errors++;
            tried++;
        }
    }
}
std::printf("%d ops, %d cases, %d mismatches\n", nop, tried, errors);
VerilatedCov::write("coverage.dat");          // lines passed and the number of bit changes
```

- `model()` is the reference model that computes the four ops with a C++ `switch` (the whole of it is in the file in sim/)
- The lines for a = 5, b = 3 and a = 12, b = 10 are written to `trace.txt`. Fig. 2 uses them

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall alu4.v
verilator -Wall --cc --exe --build --coverage alu4.v tb_cov.cpp
./obj_dir/Valu4 2 ; echo "exit code $?"         # add and subtract only
verilator_coverage --annotate-min 1 --annotate ann coverage.dat
```

Lint passed with no warnings (except `DECLFILENAME`, given when the file name differs from the module name; 3-8).
The test with only addition and subtraction passed on the correct circuit.

```text
2 ops, 512 cases, 0 mismatches
Total coverage (8/12) 66.00%
See lines with '%00' in ann
```

The middle of `ann/alu4.v` was as follows (the first 6 digits are the count).

```text
~000256     input  wire [1:0] op,      // 0: add 1: subtract 2: AND 3: OR
~000008     input  wire [3:0] a,
 000128     input  wire [3:0] b,
 000127     output reg  [3:0] y,
 000030     output reg        zero
        );
 000513     always @* begin
 000513         case (op)
 000257             2'd0:    y = a + b;
 000256             2'd1:    y = a - b;
%000000             2'd2:    y = a & b;
%000000             default: y = a | b;
```

- The AND and OR lines were **never passed** (`%000000`). This is a hole the word PASS did not show
- The `~` on the `op` line says that `op[1]` never became 1. With `--annotate-points` the counts come per point:
  `op[1]:0->1` and `op[1]:1->0` were 0
- The `~` on the `a` line is because `a[3]:1->0` was 0. a counts up from 0 to 15 only once, so `a[3]` becomes 1 at 8 and never falls
- The 12 in `Total coverage (8/12)` is the number of lines that have coverage points. A line with even one point not passed is not counted. 4 of the 12 lines have holes
- The add line shows 257 because Verilator evaluates `always @*` once at the start (the `always @*` line also shows 513)

### The bug hidden in the hole

Running the same two-op test on the wrong circuit (OR written as XOR) **passed** (0 mismatches, exit code 0).
The XOR line is never passed, so the bug cannot be noticed. Coverage said "the OR line was not tested", so we raise the ops to four.

```bash
# bash on WSL2
./obj_dir/Valu4 4 ; echo "exit code $?"
```

| Circuit | `Valu4 2` | `Valu4 4` |
| --- | --- | --- |
| Correct | 0 in 512 cases, exit code 0 | 0 in 1,024 cases, exit code 0 |
| Wrong (XOR) | 0 in 512 cases, exit code 0 (missed) | **175** in 1,024 cases, exit code 1 |

The 175 is the number of pairs where a and b share a 1 bit (the pairs where OR and XOR differ). Each bit agrees in the 3 cases other than "both 1",
so 3<sup>4</sup> = 81 pairs agree and 256 − 81 = 175 pairs differ (calculated value; it matches the run).

The coverage of the four-op test on the correct circuit was as follows.

```text
4 ops, 1024 cases, 0 mismatches
Total coverage (11/12) 91.00%
```

The one line left is the `a` line, where `a[3]:1->0` stays at 0. `alu4` is a combinational circuit and keeps no earlier value,
so `a[3]` "changing" from 1 to 0 does not affect the answer. All values (0–15) were passed, so we decide this hole need not be tested and write the reason here.
In a sequential circuit such as a counter, the return from 1 to 0 (overflow) is where bugs are likely, so fill the toggle holes there.

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the 8 cases with a = 5, b = 3 and a = 12, b = 10, from the four-op test on the wrong circuit,
in the same form as a logic analyzer screen. It is a calculated figure made from `trace.txt`, not a waveform measured on hardware.
Each change of input is taken as 1 ms (`ng` is the testbench's verdict). Cursors X1 and X2 are in the middle of the two cases with op = 3 (OR).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/10-coverage.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 alu4 with XOR for OR, ng only at op 3
device: generic
window: 8ms
axis: ms
signals:
  op0: pattern 01010101 bit 1ms
  op1: pattern 00110011 bit 1ms
  a0: pattern 11110000 bit 1ms
  a1: pattern 00000000 bit 1ms
  a2: pattern 11111111 bit 1ms
  a3: pattern 00001111 bit 1ms
  b0: pattern 11110000 bit 1ms
  b1: pattern 11111111 bit 1ms
  b2: pattern 00000000 bit 1ms
  b3: pattern 00001111 bit 1ms
  y0: pattern 00100000 bit 1ms
  y1: pattern 01011101 bit 1ms
  y2: pattern 00011001 bit 1ms
  y3: pattern 10000010 bit 1ms
  ng: pattern 00010001 bit 1ms
buses:
  op: op1 op0 dec
  a: a3..a0 hex
  b: b3..b0 hex
  y: y3..y0 hex
cursors: [3.5ms, 7.5ms]
```

</details>

## Values to check

| Time | op | a | b | y (wrong circuit) | Correct y | ng |
| --- | --- | --- | --- | --- | --- | --- |
| 0.5 ms | 0 (add) | 0x5 | 0x3 | 0x8 | 0x8 | 0 |
| 2.5 ms | 2 (AND) | 0x5 | 0x3 | 0x1 | 0x1 | 0 |
| 3.5 ms (X1) | 3 (OR) | 0x5 | 0x3 | 0x6 | 0x7 | **1** |
| 7.5 ms (X2) | 3 (OR) | 0xC | 0xA | 0x6 | 0xE | **1** |

| Test | Holes in line coverage | Total coverage |
| --- | --- | --- |
| Add and subtract only (`Valu4 2`) | the AND and OR lines (`%000000`), the toggles of `op[1]` and `a[3]:1->0` | 8/12 lines (66.00 %) |
| Four ops (`Valu4 4`) | only the toggle `a[3]:1->0` (decided not to test) | 11/12 lines (91.00 %) |

- The percentages are as `verilator_coverage` prints them (it truncates 8/12 and shows 66.00 %)
- The four-op test is 1,024 cases and took less than 0.01 seconds on this PC (WSL2)

## Verification by simulation

With `--coverage` and `verilator_coverage` of Verilator 5.042, `sim/10-coverage.v` (correct circuit) and `sim/10-coverage-bad.v` (XOR)
were each built with `sim/10-coverage-tb.cpp` and run again with both `2` and `4`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| correct circuit, two ops | 0, 8/12 (66.00 %), AND and OR at `%000000` | Same | Agrees |
| correct circuit, four ops | 0, 11/12 (91.00 %), the rest is `a[3]:1->0` | Same (with `--annotate-points` it is the only point at 0) | Agrees |
| points at 0 with two ops | the two of `op[1]`, `a[3]:1->0`, the two of `case` | Same | Agrees |
| wrong circuit, two ops | 0, exit code 0 (missed) | Same | Agrees |
| wrong circuit, four ops | 175, exit code 1 | Same | Agrees |
| Fig. 2 | the 8 lines of `trace.txt` | Every bit matches (bus reading of `check`: y = 0x8 0x2 0x1 0x6 0x6 0x2 0x8 0x6) | Agrees |

## Sources

Original work. The way line and toggle coverage are counted follows the Coverage Analysis section of the Verilator manual and `verilator_coverage`.

See also: [Verilator manual](https://www.verilator.org/guide/latest/), [Code coverage (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B3%E3%83%BC%E3%83%89%E7%B6%B2%E7%BE%85%E7%8E%87)
