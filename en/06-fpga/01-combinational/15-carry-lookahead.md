---
book: fpga
chapter: 1
id: 1-15
title: Carry-lookahead adder — comparing the number of stages with ripple
tier: 200
source: 自作
board: —
device: SIM
ja: d47cd896d1c5b5af4e4def41a9e5420c5b34a4a7
---

# 1-15 Carry-lookahead adder — comparing the number of stages with ripple

The 4-bit adder of 1-7 put four full adders in a row and passed the carry from the lower digit up in turn (ripple).
An upper digit cannot settle its answer until the carry of the lower digit arrives, so the more digits, the more stages to wait for.
**Carry lookahead** makes the carry of each digit directly from the inputs without waiting for the answers of the lower digits.
Both are written for 16 bits, the synthesis tool counts the gate stages, and a simulation with a delay of 1 ns per gate compares the times at which the carry arrives.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- From the two inputs of digit i, `a[i]` and `b[i]`, two signals are made
  - **generate** `g[i] = a[i] & b[i]`: if both are 1, a carry comes out whatever comes from below
  - **propagate** `p[i] = a[i] ^ b[i]`: if exactly one is 1, a carry from below is passed straight up
- The carry from digit i upward is `c[i+1] = g[i] | (p[i] & c[i])`. Expanding this downward, it can be written without `c[i]`
  - `c1 = g0 | p0·cin`
  - `c2 = g1 | p1·g0 | p1·p0·cin`
  - `c3 = g2 | p2·g1 | p2·p1·g0 | p2·p1·p0·cin`
- The expanded equations can be written in two stages, an AND stage and an OR stage. More digits do not add stages; instead the number of AND inputs and the number of terms grow
- The terms grow too many, so they are grouped every 4 bits. Each 4-bit group outputs `gg`, "generates a carry", and `pg`, "passes cin straight through",
  and the lookahead circuit of the upper stage makes the carries between groups with the same equations (two-level carry lookahead)
- The sum at each digit is `sum[i] = p[i] ^ c[i]`

## Logic diagram

Fig. 1 draws `c1` and `c2` of the expanded equations with 2-input gates. A1 (`p0·cin`) is used for both c1 and c2.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/15-carry-lookahead.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 c1 and c2 straight from g and p (2 bits of lookahead)
parts:
  cin: port 1,2
  p0: port 1,4
  g0: port 1,6
  p1: port 1,8
  g1: port 1,11
  A1: and 10,3
  O1: or 18,6
  c1: port 26,6
  A2: and 10,9.5
  A3: and 18,13
  O2: or 18,10
  O3: or 24,11
  c2: port 30,11
wires:
  - 1,2 -- 3,2
  - 3,2 |- A1.a
  - 1,4 -- 5,4
  - 5,4 |- A1.b
  - 1,6 -- 7,6
  - 7,6 |- O1.b
  - 7,6 |- A2.a
  - 1,8 -- 6,8
  - 6,8 |- A2.b
  - 6,8 |- A3.b
  - 1,11 -- 15,11
  - 15,11 |- O2.b
  - A1.out -- 14,3
  - 14,3 |- O1.a
  - 14,3 |- A3.a
  - A2.out -- 13,9.5
  - 13,9.5 |- O2.a
  - O1.out -- 26,6
  - O2.out -- 21,10
  - 21,10 |- O3.a
  - A3.out -- 21,13
  - 21,13 |- O3.b
  - O3.out -- 30,11
style:
  grid: off
  pitch: 0.8
```

</details>

- c2 does not use c1. From cin to c2 it takes 3 gates, A1 → A3 → O3.
  With ripple it takes 4, cin → c1 (AND, OR) → c2 (AND, OR), and each digit adds 2 more
- On the lookahead side, more digits hardly add stages from cin. In exchange, the number of gates grows (table below)

## Verilog

```verilog
// cla4.v  4-bit carry lookahead. Carries made directly from g and p without waiting for the lower digits
module cla4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       gg,    // these 4 bits generate a carry
    output wire       pg     // these 4 bits pass cin straight through
);
    wire [3:0] g = a & b;    // generate: a carry for sure if both are 1
    wire [3:0] p = a ^ b;    // propagate: passes cin if exactly one is 1
    wire c1 = g[0] | (p[0] & cin);
    wire c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & cin);
    wire c3 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & cin);
    assign gg  = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]);
    assign pg  = &p;
    assign sum = p ^ {c3, c2, c1, cin};
endmodule
```

The 16-bit version puts four `cla4`s in a row and makes the carries between groups, `c[1]`–`c[4]`, with equations of the same form.

```verilog
// cla16.v  (excerpt) the carry c[k] into group k, made directly from gg and pg
    assign c[1] = gg[0] | (pg[0] & c[0]);
    assign c[2] = gg[1] | (pg[1] & gg[0]) | (pg[1] & pg[0] & c[0]);
    // c[3] and c[4] have the same form. c[4] is cout
    genvar k;
    generate
        for (k = 0; k < 4; k = k + 1) begin : g_blk
            cla4 u_cla (.a(a[4*k+3:4*k]), .b(b[4*k+3:4*k]), .cin(c[k]),
                        .sum(sum[4*k+3:4*k]), .gg(gg[k]), .pg(pg[k]));
        end
    endgenerate
```

- `&p` ANDs all 4 bits of p (a reduction operator). `pg` is 1 only when all 4 digits propagate
- `cla4` does not output `cout`. Inside the 16 bits, the upper stage makes the carries of the groups. Used alone as 4 bits, `cout = gg | (pg & cin)`
- The ripple compared against is `ripple_n` (`N = 16`), of the same form as `g_ripple` of 1-12. The box that puts the two side by side and makes `same` 1 when the answers agree is `adder16_cmp`.
  The full text is in `sim/15-carry-lookahead.v`

## Run it

The testbench that compares answers (Verilator) compares 5 examples and 1 million cases made with random numbers (`std::mt19937` with seed 1) with `a + b + cin` in C++.
Only `cla4` is tried for all inputs (512 cases), with Icarus Verilog.

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module adder16_cmp adder16_cmp.v cla16.v cla4.v ripple_n.v full_adder.v half_adder.v
verilator -Wall --cc --exe --build --top-module adder16_cmp adder16_cmp.v cla16.v cla4.v ripple_n.v full_adder.v half_adder.v tb_adder16_cmp.cpp
./obj_dir/Vadder16_cmp
```

The lint passed with no warnings. The result of the run is as follows (hexadecimal).

```text
# a b cin sum cout same
ffff 0001 0 0000 1 1
1234 4321 0 5555 0 1
8000 8000 0 0000 1 1
7fff 0000 1 8000 0 1
abcd 5432 1 0000 1 1
1000000 cases tried, 0 mismatches
```

The 512 cases of `cla4` also had 0 mismatches.

### Count the stages

Yosys `synth -noabc -flatten` turned it into 2-input gates (AND, OR, XOR), and `ltp -noff` counted the gates on the longest path from input to output.

```bash
# bash on WSL2
yosys -p "read_verilog 15-carry-lookahead.v; synth -noabc -flatten -top cla16; ltp -noff; stat"
```

### Run it with delays

The circuit of 2-input gates above was written out as Verilog (`write_verilog`), and a delay of `#1` (1 ns) was added to each gate `assign` (`sim/15-carry-lookahead-gates.v`).
This is a rough guide that **assumes 1 ns per gate and zero wiring delay**, not the delay of a real FPGA.
After settling with `a = 0xFFFF` and `b = 0`, `b` is changed to `0x0001` at 0 ns. This is the farthest case, where the carry born at the lowest digit crosses all 16 digits.

```text
# t_ns what
2 sum_r=fffe
2 sum_c=fffe
3 sum_r=fffc
3 sum_c=fffc
5 sum_r=fff8
5 sum_c=ffe0
6 cout_c=1
7 sum_r=fff0
7 sum_c=ee00
9 sum_r=ffe0
9 sum_c=0000
11 sum_r=ffc0
(from 13 to 29 ns, one 1 of sum_r disappears every 2 ns as well)
31 sum_r=0000
32 cout_r=1
```

## Simulated waveforms

This exercise is not built, so no instrument is used. Fig. 2 draws the result of the simulation with delays in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure with 1 ns per gate. `_r` is the ripple, `_c` the carry lookahead. `s15` is the top bit of the sum.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/15-carry-lookahead.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Carry of 0xFFFF + 1 arriving (1 ns/gate)
device: generic
window: 40ns
start: -4ns
axis: ns
signals:
  b0: edges -4ns=0 0s=1
  cout_c: edges -4ns=0 6ns=1
  s15_c: edges -4ns=1 9ns=0
  cout_r: edges -4ns=0 32ns=1
  s15_r: edges -4ns=1 31ns=0
cursors: [6ns, 32ns]
```

</details>

## Values to check (results of the run)

| Circuit | Number of gates | Longest path (`ltp`) | Time cout becomes 1 for 0xFFFF + 1 | Time the sum settles |
| --- | --- | --- | --- | --- |
| ripple 4 bits | 20 | 9 | — | — |
| carry lookahead 4 bits (`cla4`) | 36 | 6 | — | — |
| ripple 16 bits | 80 | 33 | 32 ns (X2) | 31 ns |
| carry lookahead 16 bits (`cla16`) | 170 | 12 | 6 ns (X1) | 9 ns |

- The path of the 16-bit ripple is 33 = 1 XOR + 2 (AND and OR) per digit × 16 digits. It grows in proportion to the number of digits
- The carry lookahead is 12, about a third of the ripple. In exchange it needs a little over twice the gates (170 and 80). It buys speed with area
- In time too, cout is at 6 ns and 32 ns. The difference ΔX is 26 ns. The ripple sum changes to 0 one digit at a time from the bottom every 2 ns (`sum_r` in the result)
- The `ee00` at 7 ns on the lookahead side is an intermediate value before the group carries arrive. The output of a combinational circuit passes through intermediate values until it settles (the glitch of 9-5).
  A circuit that takes it in on a clock uses only the value after it has settled
- `synth -noabc`, used to count the stages, splits the written equations into 2-input gates as they are. With the default `synth` (rebuilt by ABC), the ripple stays at 33, but `cla16` drops from 170 gates to 87 and its path grows from 12 to 31.
  When the synthesis tool cuts the number of gates, the speed bought by the way of writing can disappear
- A real FPGA has a dedicated carry circuit for addition. Synthesizing `a + b + cin` (16 bits) with `synth_gowin` for the Tang Nano 9K put 17 carry-only cells called `ALU` in a row.
  Using this dedicated circuit is faster than building carry lookahead from LUTs (8-15)

## Verification by simulation

The tools are Verilator 5.042, Icarus Verilog 12.0 and Yosys 0.70+16. The circuit is `sim/15-carry-lookahead.v` (6 modules).
The testbenches are in `sim/15-carry-lookahead-tb.cpp` (Verilator), `sim/15-carry-lookahead-cla4-tb.v` (exhaustive for `cla4`) and `sim/15-carry-lookahead-delay-tb.v` (with delays).
The modules are side by side in one file, so `-Wno-DECLFILENAME` was added for the lint and the build.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`cla4`, `cla16`, `ripple_n`, `adder16_cmp`) | no warnings | no warnings | Agrees |
| 5 examples | as shown in the text | the same | Agrees |
| 1 million random cases | 0 mismatches | 0 | Agrees |
| exhaustive for `cla4` | 512 cases, 0 | 512 cases, 0 | Agrees |
| number of gates and `ltp` | 20 and 9, 36 and 6, 80 and 33, 170 and 12 | the same (the 4-bit ripple with `chparam -set N 4`; `$scopeinfo` only keeps the hierarchy names, so it is not counted as a gate) | Agrees |
| `ltp` of the default `synth` (with ABC) | 33 and 31, 87 gates for `cla16` | the same | Agrees |
| with delays (`vvp`) | cout_c 6 ns, cout_r 32 ns, sum 9 ns and 31 ns | the same | Agrees |
| `a + b + cin` with `synth_gowin` | 17 `ALU` | 17 `ALU` | Agrees |
| Fig. 2 | the times in the text | matches the run with delays | Agrees |

`sim/15-carry-lookahead-gates.v` is the output of Yosys rewritten, with `#1` added to the 250 gate `assign` lines (80 ripple, 170 lookahead).

## Sources

Original work.

See also: [Carry-lookahead adder (Wikipedia)](https://en.wikipedia.org/wiki/Carry-lookahead_adder)
