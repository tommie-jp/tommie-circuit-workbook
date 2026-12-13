---
book: fpga
chapter: 1
id: 1-3
title: Bundles of bits — wide signals, concatenation and slicing
tier: 50
source: 自作
board: —
device: SIM
ja: 74f69bd18d8e138fb689c49abeb9bbab0cba0d4d
---

# 1-3 Bundles of bits — wide signals, concatenation and slicing

So far every signal has been 1 bit (0 or 1). To handle numbers and addresses, you use signals that bundle several bits.
In this exercise you join the 2-bit signals a and b into a 4-bit signal (concatenation) and take parts out of it (slicing).

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- `wire [3:0] x;` is a 4-bit signal. `[3:0]` means "the bit at the upper end is number 3, the one at the lower end is number 0".
  The bit at the upper end is called the **MSB**, the one at the lower end the **LSB**
- Concatenation `{a, b}` places the signal written on the left in the upper bits and the one on the right in the lower bits. The width is the sum of the two
- Slicing `x[1:0]` takes out the 2 bits numbered 1 to 0, and `x[3]` takes out only bit 3
- When you read a bundle as one number, writing it in hexadecimal keeps the digits aligned. 4 bits make exactly one hexadecimal digit

## Logic diagram

Concatenating and slicing bundles needs no gates. The wires are only rearranged and reconnected.
Fig. 1 puts names on four wires: the 4 bits of `cat`, and `low` (2 wires) and `msb` (1 wire) taken out of it.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/03-bit-vectors.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 cat joins a and b, low and msb are taken from it
parts:
  a1: port 1,2
  a0: port 1,4
  b1: port 1,6
  b0: port 1,8
  cat3: port 12,2
  cat2: port 12,4
  cat1: port 12,6
  cat0: port 12,8
  msb: port 17,2
  low1: port 17,6
  low0: port 17,8
wires:
  - 1,2 -- 12,2
  - 1,4 -- 12,4
  - 1,6 -- 12,6
  - 1,8 -- 12,8
  - 12,2 -- 17,2
  - 12,6 -- 17,6
  - 12,8 -- 17,8
style:
  grid: off
  pitch: 1.2
```

</details>

- From the top come the upper bit of a, `a1`, its lower bit `a0`, the upper bit of b, `b1`, and its lower bit `b0`.
  The order of `{a, b}` becomes the order `cat3` to `cat0` as it is
- `msb` is the same wire as `cat3`, and `low1` and `low0` are the same wires as `cat1` and `cat0`. No new circuit is added

## Verilog

```verilog
// bits.v
module bits (
    input  wire [1:0] a,
    input  wire [1:0] b,
    output wire [3:0] cat,
    output wire [1:0] low,
    output wire       msb
);
    assign cat = {a, b};      // concatenation: a in the upper bits, b in the lower bits
    assign low = cat[1:0];    // slice: the lower 2 bits
    assign msb = cat[3];      // slice: the top bit
endmodule
```

- `[1:0]` and `[3:0]` declare the width. A signal without a width is 1 bit
- `cat` is 4 bits and matches the width of `{a, b}`, 2 + 2, exactly. Verilator's `-Wall` warns about an assignment whose widths do not match
- `cat` is an output, but the same module may read it, as in `cat[1:0]`

## Run it

```cpp
// tb_bits.cpp
#include <cstdio>
#include "Vbits.h"

int main() {
    Vbits top;
    const int a_list[] = {0, 1, 2, 3};
    const int b_list[] = {0, 2, 3, 1};
    std::printf("# a b cat low msb\n");
    for (int i = 0; i < 4; i++) {
        top.a = a_list[i];
        top.b = b_list[i];
        top.eval();
        std::printf("%x %x %x %x %x\n", top.a, top.b, top.cat, top.low, top.msb);
    }
    return 0;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall bits.v
verilator -Wall --cc --exe --build bits.v tb_bits.cpp
./obj_dir/Vbits
```

In C++ a bundle looks like an integer (`int`). Writing `top.a = 2;` makes the 2 bits of a `10`. The run gave the following (in hexadecimal).

```text
# a b cat low msb
0 0 0 0 0
1 2 6 2 0
2 3 b 3 1
3 1 d 1 1
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the result of the run in the same form as a logic analyzer screen.
The `a`, `b`, `cat` and `low` at the bottom are bus (bundle) rows that read the bit lines above together in hexadecimal.
It is not a measured waveform but a calculated figure made from the run, with each change of the inputs taken as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/03-bit-vectors.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 cat, low and msb for four a and b (Verilator run)
device: generic
window: 4ms
signals:
  a0: pattern 0101 bit 1ms
  a1: pattern 0011 bit 1ms
  b0: pattern 0011 bit 1ms
  b1: pattern 0110 bit 1ms
  cat0: pattern 0011 bit 1ms
  cat1: pattern 0110 bit 1ms
  cat2: pattern 0101 bit 1ms
  cat3: pattern 0011 bit 1ms
  low0: pattern 0011 bit 1ms
  low1: pattern 0110 bit 1ms
  msb: pattern 0011 bit 1ms
buses:
  a: a1 a0 hex
  b: b1 b0 hex
  cat: cat3 cat2 cat1 cat0 hex
  low: low1 low0 hex
```

</details>

## Values to check

| a | b | cat = {a, b} | low = cat[1:0] | msb = cat[3] |
| --- | --- | --- | --- | --- |
| 0 (00) | 0 (00) | 0x0 (0000) | 0x0 | 0 |
| 1 (01) | 2 (10) | 0x6 (0110) | 0x2 | 0 |
| 2 (10) | 3 (11) | 0xB (1011) | 0x3 | 1 |
| 3 (11) | 1 (01) | 0xD (1101) | 0x1 | 1 |

- In the third row, a = 2 (`10`) goes in the upper bits and b = 3 (`11`) in the lower bits, giving `1011` = 0xB. This matches the `b` in the run
- `low` is the lower 2 bits of `cat`, so it always has the same value as `b`
- `msb` has the same value as the upper bit of `a`

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/03-bit-vectors-tb.cpp`, built with `--cc --exe --build` and run) and Icarus Verilog 12.0. The circuit is in `sim/03-bit-vectors.v`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings | Agrees |
| 4 runs (hexadecimal) | cat = 0, 6, b, d; low = 0, 2, 3, 1; msb = 0, 0, 1, 1 | the same | Agrees |
| pattern of Fig. 2 | the 11 lines of a, b, cat, low and msb | matches the calculated sequence | Agrees |

The heading line of the result comes out as `# a b cat low msb`, so a `#` was added to the output shown in the text.

## Sources

Original work.

See also: [Verilog HDL (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Verilog_HDL)
