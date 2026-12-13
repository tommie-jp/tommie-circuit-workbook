---
book: fpga
chapter: 3
id: 3-9
title: Testing with random numbers
tier: 200
source: 自作
board: —
device: SIM
ja: cfe2e41a33400365834d5f166112b3a9db65630b
---

# 3-9 Testing with random numbers

In 3-4 we tried all 512 cases of a 4-bit adder. A 32-bit adder has 65 input bits, and about 3.7 × 10<sup>19</sup>
combinations. Trying them all is not possible.
Instead, we pick the inputs with random numbers and run about 100,000 cases. Random numbers are less biased than inputs chosen by hand, and they also try inputs nobody thought of.

Random numbers have a weak spot, though. In this exercise we put in one bug that random numbers find at once and one bug they never find however many times they run.
We look at the difference, and at the fix: mixing **corner values** into the random numbers.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- The random numbers come from C++ `std::mt19937` (Mersenne Twister). Fix the **seed** and the same sequence comes out every time.
  When a test fails, running again with the same seed fails on the same input. Always print the seed with the result
- The correct answer comes from addition in C++ (the reference model of 3-3). A 32-bit sum computed in a 64-bit integer is correct, overflow included
- **Uniform random numbers** give every value the same probability. For a 32-bit value, the chance of `0x00000000` is 1 in 2<sup>32</sup> per draw (about 1 in 4.3 billion)
- Bugs tend to gather at **corner values** such as 0, 1, the maximum and the sign boundary. Uniform random numbers almost never hit the corners
- So one draw in four is taken from a table of corner values (`0`, `1`, `0x7FFFFFFF`, `0x80000000`, `0xFFFFFFFF`). We call this **random numbers with corners mixed in**.
  Choosing random numbers biased toward given properties is generally called constrained random

## Flow diagram

Fig. 1 shows the flow of this testbench.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/09-random.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 Random numbers from a seed, 100,000 cases compared with the reference model

start
:read the seed from the argument (1 if none);
repeat :one case;
  if (mix in corners? and 1 time in 4) then (yes)
    :pick a and b from the corner table;
  else (no)
    :pick a and b with uniform random numbers;
  endif
  :pick cin at random, eval;
  if (differs from C++ a + b + cin?) then (yes)
    :count the mismatch (print the first 3);
  endif
repeat while (100,000 cases not reached?) is (not yet)
:print the seed, the method and the mismatch count;
:exit code 0 if no mismatch, 1 otherwise;
stop
@enduml
```

</details>

## Verilog

The module under test is the 32-bit adder `adder32`. There is a correct circuit and two circuits with one bug each.

```verilog
// adder32.v
module adder32 (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire        cin,
    output wire [31:0] sum,
    output wire        cout
);
    assign {cout, sum} = {1'b0, a} + {1'b0, b} + {32'd0, cin};
endmodule
```

Bug 1 adds the lower 16 bits and the upper 16 bits separately and forgets to pass the carry `c16` between them to the upper half.

```text
-    assign {cout, sum} = {1'b0, a} + {1'b0, b} + {32'd0, cin};
+    assign {c16, sum[15:0]}  = {1'b0, a[15:0]}  + {1'b0, b[15:0]} + {16'd0, cin};
+    assign {cout, sum[31:16]} = {1'b0, a[31:16]} + {1'b0, b[31:16]};   // forgot to add c16
```

Bug 2 adds a shortcut "if b is 0, the answer is a" and drops `cin`.

```text
-    assign {cout, sum} = {1'b0, a} + {1'b0, b} + {32'd0, cin};
+    assign {cout, sum} = (b == 32'd0) ? {1'b0, a}
+                                      : {1'b0, a} + {1'b0, b} + {32'd0, cin};
```

## Testbench

The whole file is `sim/09-random-tb.cpp`. Here are the parts that pick the random numbers and compare.

```cpp
// tb_random.cpp (excerpt)
const unsigned seed = argc > 1 ? std::strtoul(argv[1], nullptr, 0) : 1;
const bool corner = argc > 2 && argv[2][0] == 'c';
std::mt19937 rng(seed);                       // the same seed gives the same sequence
const uint32_t corners[] = {0x00000000, 0x00000001, 0x7FFFFFFF, 0x80000000, 0xFFFFFFFF};
auto pick = [&]() -> uint32_t {
    if (corner && rng() % 4 == 0) return corners[rng() % 5];   // a corner value 1 time in 4
    return rng();
};

for (int i = 0; i < n; i++) {                 // n = 100000
    const uint32_t a = pick();
    const uint32_t b = pick();
    const unsigned cin = rng() & 1;
    top.a = a;
    top.b = b;
    top.cin = cin;
    top.eval();
    const uint64_t expected = (uint64_t)a + b + cin;            // addition in C++ is the right answer
    const uint64_t got = ((uint64_t)top.cout << 32) | top.sum;
    // if got and expected differ, count it and print the index, a, b and cin of the first 3
}
std::printf("seed %u, %s, %d cases, %d mismatches\n", seed, corner ? "corners mixed in" : "uniform", n, errors);
```

- The first argument is the seed. Write `c` as the second to mix in corners. With no arguments, it is uniform random numbers with seed 1
- The output shows the seed and the index of the input. With the seed and the index, a failed input can be made again
- The first 12 cases are written to `vec.txt`. Fig. 2 uses them

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall adder32.v
verilator -Wall --cc --exe --build adder32.v tb_random.cpp
./obj_dir/Vadder32 1 ; echo "exit code $?"      # seed 1, uniform
./obj_dir/Vadder32 1 c ; echo "exit code $?"    # seed 1, corners mixed in
```

The correct `adder32` passed lint with no warnings (except `DECLFILENAME`, given when the file name differs from the module name; 3-8).
With seed 1, 2 or 3, uniform or with corners, it gave 0 mismatches and exit code 0.

```text
seed 1, uniform, 100000 cases, 0 mismatches
```

The 100,000 cases took less than 0.01 seconds on this PC (WSL2).

### Bug 1 — uniform random numbers find it at once

For bug 1, lint said `c16` is "unused" (`UNUSEDSIGNAL`) (the same kind of bug as in 3-4). We ignored the warning (`-Wno-fatal`), built it, and ran uniform random numbers with seed 1.

```text
NG: index 0 a=0x6ac1f425 b=0xff4780eb cin=0 gives 0x16a087510, expected 0x16a097510
NG: index 5 a=0xab7479fc b=0x65928d86 cin=1 gives 0x111060783, expected 0x111070783
NG: index 6 a=0x89efe4b2 b=0xd8a7d514 cin=0 gives 0x16296b9c6, expected 0x16297b9c6
seed 1, uniform, 100000 cases, 50075 mismatches
```

The very first case found it. The sum of the lower 16 bits gives a carry about once in two, so about half of the random inputs give a wrong answer.
The upper 16 bits of the answer are smaller by 1 (`0x16a08…` against `0x16a09…`): that is the mark of a dropped carry.

### Bug 2 — uniform random numbers do not find it

```text
seed 1, uniform, 100000 cases, 0 mismatches
```

Seeds 2 and 3 also gave 0, and the exit code was 0. **A wrong circuit passed.** This circuit also passes lint with no warnings.
The bug spoils the answer only when b is 0 and cin is 1. With uniform random numbers, b is 0 with a chance of 1 in 2<sup>32</sup>,
so the chance of hitting it in 100,000 cases is only 100,000 ÷ 2<sup>32</sup> ÷ 2 ≈ 0.001 % (calculated value).

Random numbers with corners mixed in found it on the 11th case (index 10).

```text
NG: index 10 a=0x00000000 b=0x00000000 cin=1 gives 0x000000000, expected 0x000000001
NG: index 16 a=0xa91f6c40 b=0x00000000 cin=1 gives 0x0a91f6c40, expected 0x0a91f6c41
NG: index 57 a=0x1f105d4a b=0x00000000 cin=1 gives 0x01f105d4a, expected 0x01f105d4b
seed 1, corners mixed in, 100000 cases, 2515 mismatches
```

- b comes from the corner table 1 time in 4, 0 is chosen from the table 1 time in 5, and cin is 1 one time in 2.
  Together that is 1 in 40 per case, so 2,500 are expected in 100,000 cases (calculated value). Seeds 1, 2 and 3 gave 2,515, 2,433 and 2,504
- A different seed changes the index of the first hit (10, 25, 19) and the count, but every seed found it
- With corners mixed in, bug 1 was still found on the first case of seed 1 (46,147 mismatches). The uniform part remains, so ordinary bugs are not missed

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the first 12 cases of seed 1 with corners mixed in, run on the bug 2 circuit,
in the same form as a logic analyzer screen. It is a calculated figure made from `vec.txt`, not a waveform measured on hardware.
Each change of input is taken as 1 ms, and only the lower 8 of the 32 bits are shown (`ng` is the testbench's verdict).
Cursor X1 is on index 10 (10.5 ms), the first mismatch.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/09-random.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Bug 2, corners mixed in, ng at index 10
device: generic
window: 12ms
signals:
  a0: pattern 111111011001 bit 1ms
  a1: pattern 111101010101 bit 1ms
  a2: pattern 001111110101 bit 1ms
  a3: pattern 111101001001 bit 1ms
  a4: pattern 001101010100 bit 1ms
  a5: pattern 101111011001 bit 1ms
  a6: pattern 111111111000 bit 1ms
  a7: pattern 111101011001 bit 1ms
  b0: pattern 010001101101 bit 1ms
  b1: pattern 010101101000 bit 1ms
  b2: pattern 010011101000 bit 1ms
  b3: pattern 010001000001 bit 1ms
  b4: pattern 000111100001 bit 1ms
  b5: pattern 000101010001 bit 1ms
  b6: pattern 010011110001 bit 1ms
  b7: pattern 000111100000 bit 1ms
  cin: pattern 101010101010 bit 1ms
  sum0: pattern 000100011100 bit 1ms
  sum1: pattern 010011010100 bit 1ms
  sum2: pattern 100001110100 bit 1ms
  sum3: pattern 110011100001 bit 1ms
  sum4: pattern 010111111100 bit 1ms
  sum5: pattern 100111001001 bit 1ms
  sum6: pattern 100001011000 bit 1ms
  sum7: pattern 100101001000 bit 1ms
  ng: pattern 000000000010 bit 1ms
buses:
  a: a7..a0 hex
  b: b7..b0 hex
  sum: sum7..sum0 hex
cursors: [10.5ms]
```

</details>

## Values to check

| Index | a | b | cin | sum (circuit) | Correct sum | ng |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | 0xFF4780EB | 0x80000000 (corner) | 1 | 0x7F4780EC | 0x7F4780EC | 0 |
| 2 | 0xFFFFFFFF (corner) | 0x80000000 (corner) | 1 | 0x80000000 | 0x80000000 | 0 |
| 5 | 0xFFFFFFFF (corner) | 0xFFFFFFFF (corner) | 0 | 0xFFFFFFFE | 0xFFFFFFFE | 0 |
| 10 (X1) | 0x00000000 (corner) | 0x00000000 (corner) | 1 | 0x00000000 | 0x00000001 | **1** |

| Circuit | Uniform random numbers (seeds 1, 2, 3) | Corners mixed in (seeds 1, 2, 3) |
| --- | --- | --- |
| Correct | 0, 0, 0 | 0, 0, 0 |
| Bug 1 (drops the carry) | 50,075, 50,126, 49,987 | 46,147, 46,091, 46,053 |
| Bug 2 (shortcut for b = 0) | **0, 0, 0** (missed) | 2,515, 2,433, 2,504 |

- When a random test passes, all it says is "no difference for the inputs tried". Counting which values were hit is 3-10 (coverage)
- In CI, run a fixed seed for the same inputs every time, and add a run with a changing seed: the same time then tries more inputs.
  Add any seed that failed to the table of seeds of the fixed run

## Verification by simulation

With Verilator 5.042, `sim/09-random.v` (correct circuit), `sim/09-random-bad1.v` and `sim/09-random-bad2.v`
were each built with `sim/09-random-tb.cpp` and run again with seeds 1, 2 and 3, uniform and with corners mixed in (18 runs in all).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| correct circuit | 0 for every seed and method, exit code 0 | Same (all 6 runs) | Agrees |
| first NG of bug 1 (seed 1, uniform) | index 0, `0x16a087510`, expected `0x16a097510` | Same | Agrees |
| bug 2, uniform | 0, exit code 0 (missed) | Same (seeds 1, 2, 3) | Agrees |
| bug 2, corners mixed in | first NG at index 10, 25, 19; 2,515, 2,433, 2,504; exit code 1 | Same | Agrees |
| expected count for bug 2 | 100,000 ÷ 40 = 2,500 | 2,433–2,515 | Agrees |
| each bit in Fig. 2 | the 12 lines of `vec.txt` | Lower 8 bits rearranged, they match | Agrees |
| lint | no warnings | Only `DECLFILENAME` (because of the file names in sim/) | Agrees |
| lint (the two bugs) | bug 1 gives `UNUSEDSIGNAL` for `c16`, bug 2 no warnings | Same | Agrees |

## Sources

Original work.

See also: [Mersenne Twister (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%83%A1%E3%83%AB%E3%82%BB%E3%83%B3%E3%83%8C%E3%83%BB%E3%83%84%E3%82%A4%E3%82%B9%E3%82%BF), [Verilator manual](https://www.verilator.org/guide/latest/)
