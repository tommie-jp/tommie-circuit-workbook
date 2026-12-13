---
book: fpga
chapter: 8
id: 8-14
title: What fits in one LUT — functions of 4 inputs
tier: 200
source: 自作
board: —
device: FPGA
ja: 0fc59515dd29f2d617a7040fab7f6c72d809fe96
---

# 8-14 What fits in one LUT — functions of 4 inputs

> [!WARNING]
> **This exercise needs no hardware.** Synthesis (yosys), place-and-route (nextpnr) and simulation of the synthesized result (Icarus Verilog) were actually run on a PC to get the numbers.
> Programming the board and measuring with the AD3 are not done in this exercise. Every number is "a synthesis result", not a measured value.

In 8-1, a five-gate majority function fit into one LUT. So what kind of function does not fit into one LUT?
The answer is "**a function with five or more inputs**", whatever the function does (however many gates it takes to draw).
In this exercise we synthesize functions that differ only in their number of inputs and count how the number of LUTs grows.

There is no wiring diagram, no Analog Discovery 3 and no `logic` figure (**an exercise with nothing to build**: we only read synthesis results, so there is no wiring and no signal).

## A LUT4 holds any of 65,536 functions

A LUT4 holds a 16-bit table (`INIT`) and outputs the one bit of the table selected by the value of its four inputs (0–15) (8-1).
A 16-bit table can hold 2<sup>16</sup> = 65,536 different contents, and there are also 65,536 logic functions of 4 inputs.
**Any function of 4 inputs fits into one LUT4: you only choose the contents of the table.** A function worth four AND gates and a function that takes dozens of gates to draw both take the same one LUT4.

## Logic diagram

The first example is **parity** (a 4-input XOR), which outputs 1 when an odd number of the four inputs are 1.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/14-lut4-function.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 4-input XOR drawn with gates takes 3 XORs
parts:
  d0: port 1,2.5
  d1: port 1,3.5
  d2: port 1,6.5
  d3: port 1,7.5
  X1: xor 6,3
  X2: xor 6,7
  X3: xor 11,5
  y: port 14,5
wires:
  - 1,2.5 -| X1.a
  - 1,3.5 -| X1.b
  - 1,6.5 -| X2.a
  - 1,7.5 -| X2.b
  - X1.out -| X3.a
  - X2.out -| X3.b
  - X3.out -- 14,5
style:
  grid: off
  pitch: 1.2
```

</details>

With gates it takes three XORs in two levels. On the FPGA it takes one LUT4 in one level.

The second is a function that outputs 1 when the 4-bit number n is **prime**. It is 1 for n = 2, 3, 5, 7, 11 and 13.
Drawn with gates, even simplified to sum-of-products form it needs four 3-input ANDs, one 4-input OR and NOTs
(y = n̄3·n̄2·n1 + n̄3·n2·n0 + n̄2·n1·n0 + n2·n̄1·n0, where the bar means NOT). Still, it has only four inputs, so it should fit into one LUT4.

## Verilog

The prime function is written as nothing more than a lookup in a table of primes stored as a 256-bit constant.
Changing the input width `N` from 4 to 8 gives five circuits that differ only in their number of inputs.

```verilog
module parity4 (
    input  wire [3:0] d,
    output wire       y
);
    assign y = d[0] ^ d[1] ^ d[2] ^ d[3];
endmodule

module prime #(
    parameter N = 4                    // input width in bits (1 to 8)
) (
    input  wire [N-1:0] n,
    output wire         y
);
    // bit i is 1 when i is prime (0 to 255). A circuit that only looks up the table
    localparam [255:0] PRIMES =
        256'h8028228800800a28028208820a00a08800228a20208828828208a20a08a28ac;
    wire [7:0] i = {{(8 - N){1'b0}}, n};
    assign y = PRIMES[i];
endmodule
```

`prime4` to `prime8` are modules that only wrap `prime` with `N` set to 4 to 8. The whole file is `sim/14-lut4-function.v`.
The low 16 bits of `PRIMES` are 0x28AC, with bits 2, 3, 5, 7, 11 and 13 set to 1.

```bash
# bash on WSL2
verilator --lint-only -Wall -Wno-DECLFILENAME --top-module prime4 14-lut4-function.v
yosys -p "read_verilog 14-lut4-function.v; synth_gowin -top prime4; stat; write_verilog -noattr prime4_net.v"
```

Lint gives 0 warnings for every one of the seven modules, including `eq4` (the comparison below). (The seven modules sit in one file in sim, so only the file-name warning `DECLFILENAME` is turned off.)

## Synthesize and count

We counted the LUTs and the multiplexers (`MUX2_LUT5` to `MUX2_LUT8`, 8-8) in the `stat` output, with two versions of the tool, yosys 0.33 and 0.70+16.

| Circuit | Inputs | LUT4 | MUX2_LUT5 / 6 / 7 / 8 | Difference from 0.33 |
| --- | --- | --- | --- | --- |
| `parity4` | 4 | 1 | 0 / 0 / 0 / 0 | same |
| `prime4` | 4 | 1 | 0 / 0 / 0 / 0 | same |
| `prime5` | 5 | 2 | 1 / 0 / 0 / 0 | same |
| `prime6` | 6 | 4 | 2 / 1 / 0 / 0 | 0.33 gives LUT4 3, LUT1 1 |
| `prime7` | 7 | 8 | 4 / 2 / 1 / 0 | 0.33 gives LUT4 5, LUT1 3 |
| `prime8` | 8 | 16 | 8 / 4 / 2 / 1 | 0.33 gives LUT4 9, LUT1 7 |

The table gives the numbers from yosys 0.70+16.

- **Up to 4 inputs, one LUT4.** Parity and prime both take the same one LUT4. The number of gates (three XORs; four ANDs, one OR and NOTs) does not matter
- **Each additional input doubles the number of LUT4s.** A 5-input table has 32 bits and is split into two 16-bit tables.
  `MUX2_LUT5` picks which of the two to output by the top bit of n. With 6 inputs, one `MUX2_LUT6` and two `MUX2_LUT5`s pick among four tables
- **An 8-input function takes 16 LUT4s and 15 multiplexers.** Gowin FPGAs have multiplexers up to `MUX2_LUT8`, so any function of up to 8 inputs can be built from LUTs and multiplexers alone
- The `LUT1` of 0.33 is a LUT whose table is all zeros (it makes a constant 0). It comes from each version packing the lopsided parts of the prime table in its own way.
  The numbers change between versions, but every version has the same shape: "one for 4 inputs, then about twice as many for each extra input"

The prime table is irregular, so no input can be dropped. What about a function with a pattern? `eq4`, which outputs whether two 4-bit numbers a and b are equal (8 inputs),
also came out with 16 LUT4s and 15 multiplexers in yosys 0.70+16, the same as prime (0.33 gives LUT4 4, LUT1 12, multiplexers 15).
**yosys `synth_gowin` tends to build functions of up to 8 inputs as a tree of LUTs and multiplexers, and a pattern does not necessarily reduce the count.**
A function with a chain of digits, such as addition, goes into the dedicated carry circuit instead of LUTs (8-15).

## The INIT value depends on the order of the inputs

Reading the LUT4 in the netlist gives `INIT` = 0x6996 for `parity4` and 0x4CD0 for `prime4`.

| Circuit | INIT | I0 | I1 | I2 | I3 |
| --- | --- | --- | --- | --- | --- |
| `parity4` | 0x6996 | d[0] | d[1] | d[2] | d[3] |
| `prime4` | 0x4CD0 | n[3] | n[0] | n[1] | n[2] |

The `INIT` of `prime4` is not the prime table 0x28AC, because yosys **reordered** the four bits of n when connecting them to the LUT inputs I0 to I3.
Rebuilding the prime table in the order I0 = n[3], I1 = n[0], I2 = n[1], I3 = n[2] gives 0x4CD0 (checked in Python by reordering all 16 cases).
**When you read an `INIT`, read not only the table but also what is connected to I0 to I3.** Parity is the same function in any input order, so even after reordering it stays 0x6996.

## Run it — check the synthesized result with every input

The synthesized netlist (the output of `write_verilog`) runs in Icarus Verilog together with the yosys models of the Gowin cells (`share/yosys/gowin/cells_sim.v`).
The testbench `sim/14-lut4-function-tb.v` applies every value from 0 to 255 and compares the outputs of `prime4` to `prime8` with a prime test done by division. `parity4` and `eq4` are compared over the same 256 cases.
`all_net033.v` is a file that joins the netlists of the seven modules into one.

```verilog
// apply every input combination and compare with the answer computed in the testbench (excerpt)
for (i = 0; i < 256; i = i + 1) begin
    n = i[7:0];
    #1;
    if (i < 16 && yp !== ^n[3:0])        err = err + 1;
    if (i < 16 && y4 !== is_prime(i))    err = err + 1;
    if (y8 !== is_prime(i))              err = err + 1;
    // y5, y6 and y7 likewise (32, 64 and 128 cases). eq4's ye is compared with n[3:0] == n[7:4]
end
```

```bash
# bash on WSL2
iverilog -o net.out 14-lut4-function-tb.v all_net033.v /usr/share/yosys/gowin/cells_sim.v
vvp -n net.out
```

```text
parity4: 1 in 8 of 16 cases
prime8 : 54 primes in 256 cases
mismatches 0
```

The RTL (`14-lut4-function.v`) and the netlists from both 0.33 and 0.70+16 printed the same three lines.
The LUT4 with the reordered `INIT` and the 8-input circuit stacked up to `MUX2_LUT8` are the same functions as the original Verilog.

## Values to check

Synthesis results (not measured values).

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| function of 4 inputs (parity, prime) | 1 LUT4 | yosys `stat` (both 0.33 and 0.70+16) |
| prime of 5 inputs | 2 LUT4s + 1 `MUX2_LUT5` | (same) |
| prime of 8 inputs | 16 LUT4s + 15 multiplexers (0.70+16) | (same) |
| `INIT` of `parity4` | 0x6996 | netlist |
| `INIT` of `prime4` | 0x4CD0 (I0 = n[3], I1 = n[0], I2 = n[1], I3 = n[2]) | (same) |
| mismatches of the synthesized result | 0 (256 cases, all seven modules) | every input applied in Icarus Verilog |

## Verification by simulation

`sim/14-lut4-function.v`, `sim/14-lut4-function-tb.v` and `sim/14-lut4-function-prime8.cst` were run again with Verilator 5.042, Icarus Verilog, Yosys 0.33, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (OSS CAD Suite).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, seven modules) | 0 warnings | 0 | Agrees |
| synthesis (0.33) | parity4 and prime4 LUT4 1; prime5 LUT4 2 + MUX2_LUT5 1; prime6 LUT4 3, LUT1 1, MUX 2/1; prime7 LUT4 5, LUT1 3, MUX 4/2/1; prime8 LUT4 9, LUT1 7, MUX 8/4/2/1 | same | Agrees |
| synthesis (0.70+16) | as in the table | same | Agrees |
| synthesis of `eq4` | 0.70+16 LUT4 16, MUX 8/4/2/1; 0.33 LUT4 4, LUT1 12, MUX 8/4/2/1 | same | Agrees |
| contents of the LUT1s of 0.33 | all zeros | `INIT` 0 for all 11 in prime6 to prime8 | Agrees |
| `INIT` (0.33) | 0x6996, 0x4CD0 and the order of I0 to I3 | same | Agrees |
| whether 0x4CD0 is the reordered prime table | 0x4CD0 with the order I0 = n[3] … | 0x4CD0 from reordering the 16 cases in Python | Agrees |
| RTL simulation | 1 in 8 cases, 54 primes, 0 mismatches | same | Agrees |
| netlist simulation (0.33, 0.70+16) | (same) | same (both versions) | Agrees |
| place-and-route of `prime8` (`json` from 0.70+16) | LUT4 16, MUX2_LUT5 to 8 at 8, 4, 2, 1, IOB 9 | same | Agrees |

Only `prime8` was put through place-and-route, with nextpnr-himbaechel 0.11.1-63 from OSS CAD Suite (constraint file `sim/14-lut4-function-prime8.cst`: n[7:0] on the same eight pins as 12-6, y on pin 38).
`Device utilisation` was LUT4 16, MUX2_LUT5 8, MUX2_LUT6 4, MUX2_LUT7 2, MUX2_LUT8 1, ALU 0, IOB 9, the same as the synthesis counts (there is no ALU, so the addition seen in 8-8 does not happen).
`gowin_pack` also passed. The circuit has no clock, so no maximum frequency is reported.

## Sources

Original work.

- What LUT4 and `MUX2_LUT5` to `MUX2_LUT8` do: the models in yosys `share/yosys/gowin/cells_sim.v`, included in OSS CAD Suite (as in 8-8)
- Synthesis: `synth_gowin` of [Yosys](https://github.com/YosysHQ/yosys). Simulation: [Icarus Verilog](https://steveicarus.github.io/iverilog/)

See also: [Lookup table (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ルックアップテーブル)
