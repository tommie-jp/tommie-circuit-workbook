---
book: fpga
chapter: 3
id: 3-4
title: Trying every input — exhaustive test of an adder
tier: 50
source: 自作
board: —
device: SIM
ja: b7fb603e61606ec792ff53eb8d36a01283c79347
---

# 3-4 Trying every input — exhaustive test of an adder

In 1-7, the ripple adder and the adder built with the `+` operator were compared with 5 inputs. Even if 5 cases agree, the rest do not necessarily agree.
A circuit with few input combinations can be tested with **every input**. In this exercise all 512 cases of a 4-bit adder are tried and
compared with addition in C++. After that, a calculation gives a rough guide to how large a circuit can be tested exhaustively.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- The output of a combinational circuit (a circuit with no memory) is decided by the present inputs alone. Feeding every input combination checks all of its behavior
- With 4-bit a and b and 1-bit cin, the input is 9 bits. The combinations number 2 to the 9th power, 512
- The right answer is made with `a + b + cin` in C++. It is the same idea as the reference model of 3-3
- The strength of an exhaustive test is that there are no holes in the range checked, unlike tests with random or representative values. That it becomes impossible as the inputs grow is shown later in "How large a circuit can be tested exhaustively"

## Flow diagram

Fig. 1 is the flow of the test. Every input is fed in turn into `adder4_cmp` of 1-7.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/04-exhaustive.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

start
:mismatches = 0, tried = 0;
repeat :a = 0 to 15;
  repeat :b = 0 to 15;
    repeat :cin = 0 to 1;
      :apply the inputs and eval;
      :right answer = a + b + cin (C++);
      if (circuit answer differs, or same is 0?) then (yes)
        :count the mismatch (print the first 3);
      endif
    repeat while (more cin left?) is (yes)
  repeat while (more b left?) is (yes)
repeat while (more a left?) is (yes)
:print the number tried and the number of mismatches;
stop
@enduml
```

</details>

## Verilog

`half_adder` and `full_adder` of 1-6 and `adder4_ripple`, `adder4_plus` and `adder4_cmp` of 1-7 are used as they are.
The output `same` of `adder4_cmp` is 1 when the outputs of the two adders agree.

## Testbench

```cpp
// tb_exhaustive.cpp
#include <cstdio>
#include "Vadder4_cmp.h"

int main() {
    Vadder4_cmp top;
    int tried = 0;
    int errors = 0;
    for (int a = 0; a < 16; a++) {
        for (int b = 0; b < 16; b++) {
            for (int cin = 0; cin < 2; cin++) {
                top.a = a;
                top.b = b;
                top.cin = cin;
                top.eval();
                const int expected = a + b + cin;                 // C++ addition is the right answer
                const int got = (top.cout << 4) | top.sum;
                tried++;
                if (got != expected || !top.same) {
                    errors++;
                    if (errors <= 3) {
                        std::printf("NG: %d + %d + %d should be %d but got %d (same=%d)\n",
                                    a, b, cin, expected, got, top.same);
                    }
                }
            }
        }
    }
    std::printf("tried %d cases, %d mismatches\n", tried, errors);
    return errors == 0 ? 0 : 1;
}
```

- Three nested `for` loops feed every combination of a, b and cin
- There are two ways to catch a difference: comparing with the C++ right answer (`expected`), and looking at `same`, which shows whether the two adders agree. If either one trips, it counts as a mismatch
- `return errors == 0 ? 0 : 1;` passes the result on as the exit code, as in 3-3

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall adder4_cmp.v adder4_ripple.v adder4_plus.v full_adder.v half_adder.v
verilator -Wall --cc --exe --build adder4_cmp.v adder4_ripple.v adder4_plus.v full_adder.v half_adder.v tb_exhaustive.cpp
./obj_dir/Vadder4_cmp ; echo "exit code $?"
```

The result of running it was as follows.

```text
tried 512 cases, 0 mismatches
```

The exit code was 0. In all 512 cases, both the ripple adder and the `+` adder agreed with the C++ answer.
The run took about 0.003 seconds, measured in this environment (a PC on WSL2) (0.002–0.003 seconds over repeated runs).

### Checking that a deliberate mistake is found

Passing everything does not tell you whether the test itself is right. Make one mistake in the carry connections of the ripple adder and see whether it is found.
The carry input of `u_fa2`, the full adder of bit 2, is wrongly connected to the carry from two bits below (`c1`) instead of one bit below (`c2`).

```text
-    full_adder u_fa2 (.a(a[2]), .b(b[2]), .cin(c2),  .sum(sum[2]), .cout(c3));
+    full_adder u_fa2 (.a(a[2]), .b(b[2]), .cin(c1),  .sum(sum[2]), .cout(c3));
```

This mistake was already found by lint, before the test was run, because lint warned that `c2` was no longer used.

```text
%Warning-UNUSEDSIGNAL: adder4_ripple.v:9:14: Signal is not used: 'c2'
```

Ignoring the warning (adding `-Wno-fatal`) and running the same exhaustive test gave the following. The exit code was 1.

```text
NG: 0 + 1 + 1 should be 2 but got 6 (same=0)
NG: 0 + 5 + 1 should be 6 but got 10 (same=0)
NG: 0 + 9 + 1 should be 10 but got 14 (same=0)
tried 512 cases, 128 mismatches
```

128 of the 512 cases differed. For inputs where the carry from bit 0 (`c1`) and the carry from bit 1 (`c2`) have different values, the answer from bit 2 up goes wrong.
Lint can find only mistakes of form, such as a signal left unused. Whether the answers are right can be known only from this test.

## How large a circuit can be tested exhaustively

With n input bits there are 2 to the n-th power combinations. Changing the adder width makes them grow as follows.
"1 µs per case" is an assumed number, not a measured value. The 512 cases finished in about 0.003 seconds (the measurement above), so the real speed is faster than 1 µs.

| Adder width | Input width (a + b + cin) | Combinations (2 to the n-th) | Time at 1 µs per case (calculated) |
| --- | --- | --- | --- |
| 4 bits | 9 | 512 | 0.5 ms |
| 8 bits | 17 | 131,072 | 0.13 seconds |
| 16 bits | 33 | about 8.6 × 10<sup>9</sup> | about 2.4 hours |
| 32 bits | 65 | about 3.7 × 10<sup>19</sup> | about 1.17 million years |

- Up to 8 bits, every input can be tried in an instant. 16 bits can be tried, but it takes hours every time the circuit is fixed
- Trying every input of 32 bits is impossible. Beyond this point, test with chosen inputs: inputs where the carry travels far, boundary values, random values and so on (3-9)
- In a sequential circuit (a counter and so on), the internal state joins the inputs in the combinations, so the range that can be tested exhaustively is even narrower

## Instrument settings

Nothing is built, so no instrument is used. Six cases, including ones where the carry travels far, are fed through another small testbench (`tb_pick.cpp`),
and the result is drawn in Fig. 2 in the same form as a logic analyzer screen. It is not a waveform measured on hardware but a calculated figure made from the run, with each change of input treated as 1 ms.

```cpp
// tb_pick.cpp  (the 6 cases shown in the figure)
#include <cstdio>
#include "Vadder4_cmp.h"

int main() {
    Vadder4_cmp top;
    const int a_list[]   = {0, 15, 15, 8, 7, 15};
    const int b_list[]   = {0, 0, 1, 8, 9, 15};
    const int cin_list[] = {0, 1, 0, 0, 0, 1};
    std::printf("# a b cin sum cout\n");
    for (int i = 0; i < 6; i++) {
        top.a = a_list[i];
        top.b = b_list[i];
        top.cin = cin_list[i];
        top.eval();
        std::printf("%x %x %x %x %x\n", top.a, top.b, top.cin, top.sum, top.cout);
    }
    return 0;
}
```

```bash
# bash on WSL2
verilator -Wall --cc --exe --build --top-module adder4_cmp -Mdir obj_pick adder4_cmp.v adder4_ripple.v adder4_plus.v full_adder.v half_adder.v tb_pick.cpp
./obj_pick/Vadder4_cmp
```

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/04-exhaustive.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Six cases with carries through 4 bits
device: generic
window: 6ms
signals:
  a0: pattern 011011 bit 1ms
  a1: pattern 011011 bit 1ms
  a2: pattern 011011 bit 1ms
  a3: pattern 011101 bit 1ms
  b0: pattern 001011 bit 1ms
  b1: pattern 000001 bit 1ms
  b2: pattern 000001 bit 1ms
  b3: pattern 000111 bit 1ms
  cin: pattern 010001 bit 1ms
  sum0: pattern 000001 bit 1ms
  sum1: pattern 000001 bit 1ms
  sum2: pattern 000001 bit 1ms
  sum3: pattern 000001 bit 1ms
  cout: pattern 011111 bit 1ms
buses:
  a: a3 a2 a1 a0 hex
  b: b3 b2 b1 b0 hex
  sum: sum3 sum2 sum1 sum0 hex
```

</details>

## Values to check

| a | b | cin | Answer (decimal) | sum | cout | What to look at |
| --- | --- | --- | --- | --- | --- | --- |
| 0x0 | 0x0 | 0 | 0 | 0x0 | 0 | all 0 |
| 0xF | 0x0 | 1 | 16 | 0x0 | 1 | cin passes through all 4 bits and comes out on cout |
| 0xF | 0x1 | 0 | 16 | 0x0 | 1 | the carry passes through all 4 bits |
| 0x8 | 0x8 | 0 | 16 | 0x0 | 1 | a carry comes only from the top bit |
| 0x7 | 0x9 | 0 | 16 | 0x0 | 1 | every bit makes a carry and passes it on |
| 0xF | 0xF | 1 | 31 | 0xF | 1 | the largest combination |

- The sum and cout columns of the run agree with this table
- The inputs where the carry passes through all 4 bits (rows 2 and 3) are the inputs where the carry travels farthest in a ripple adder. The exhaustive test naturally includes such inputs too
- The exhaustive test gave 0 mismatches in 512 cases for the correct circuit, and 128 mismatches for the circuit with one carry connection wrong

## Verification by simulation

The 5 modules of 1-6 and 1-7 and `tb_exhaustive.cpp` and `tb_pick.cpp` from the text were run again with Verilator 5.042
(`sim/04-exhaustive.v`, `sim/04-exhaustive-bad.v`, `sim/04-exhaustive-tb.cpp`, `sim/04-exhaustive-pick-tb.cpp`).
`sim/04-exhaustive.v` gathers the 5 modules into one file.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| Exhaustive test of the correct circuit | 512 cases, 0 mismatches, exit code 0 | same | Agrees |
| Run time | 0.007 seconds (corrected to 0.002–0.003 seconds after re-running) | 0.002–0.003 seconds | Corrected (the value in the text was changed to the re-measured value) |
| Lint of the wrong connection (c2 → c1) | `UNUSEDSIGNAL` warns about `c2` (`adder4_ripple.v` line 9) | same, with the modules in separate files | Agrees |
| Exhaustive test of the wrong connection | 128 mismatches, exit code 1, the first 3 NG lines | same | Agrees |
| sum and cout of the 6 cases of Fig. 2 | the table in Values to check | all rows agree | Agrees |
| pattern of Fig. 2 (a, b, cin, sum, cout) | each bit of the 6 cases | all bits agree | Agrees |
| Table of 2 to the n-th and times | 512 / 131,072 / about 8.6 × 10<sup>9</sup> / about 3.7 × 10<sup>19</sup> | checked by calculation (also 2.4 hours and about 1.17 million years) | Agrees |

"1 µs per case" in the time table is an assumed number, not a measurement.

## Sources

Original work.

See also: [Icarus Verilog documentation](https://steveicarus.github.io/iverilog/), [Verilator manual](https://www.verilator.org/guide/latest/)
