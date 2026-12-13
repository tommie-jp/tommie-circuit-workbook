---
book: fpga
chapter: 8
id: 8-15
title: The dedicated carry circuit
tier: 200
source: 自作
board: —
device: FPGA
ja: 2f0e7fab533fae1752a827b38adaddeac8ea1106
---

# 8-15 The dedicated carry circuit

> [!WARNING]
> **This exercise needs no hardware.** Synthesis (yosys), place-and-route (nextpnr) and simulation of the synthesized result (Icarus Verilog) were actually run on a PC to get the numbers.
> Programming the board and measuring with the AD3 are not done in this exercise. The maximum frequencies are nextpnr **estimates**, not measured values.

In 8-14, each additional input doubled the number of LUTs. An 8-bit addition has 16 inputs, so built from LUTs alone it gets large.
Yet in the blink circuit of 8-8, the 24-bit `cnt + 1` took only 24 `ALU`s.
An `ALU` is a circuit built into the FPGA only to pass the **carry** of an addition quickly to the next digit. In this exercise we read what is inside an `ALU` from its model and
compare the number of LUTs and the maximum frequency with and without it (`synth_gowin -noalu`).

There is no wiring diagram, no Analog Discovery 3 and no `logic` figure (**an exercise with nothing to build**: we only read synthesis and place-and-route results, so there is no wiring and no signal).

## Inside one ALU

In the yosys models of the Gowin cells (`share/yosys/gowin/cells_sim.v`), an `ALU` has inputs `I0` `I1` `I3`, a carry input `CIN`, an output `SUM` and a carry output `COUT`.
In the addition mode (`ALU_MODE` is `ADD`) its contents are these three lines.

```verilog
S    = I0 ^ I1;          // whether this digit "propagates" the carry
SUM  = S ^ CIN;          // sum
COUT = S ? CIN : I0;     // if it propagates, pass the carry from below; if not, output I0
```

When `I0` and `I1` differ (S = 1), the carry from the digit below passes straight up. When they are the same (S = 0), the carry is set by `I0` (= `I1`) and does not wait for the digit below.
It gives the same sum and carry as the full adder of 1-6, but with **one multiplexer** instead of AND and OR.

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/15-carry-chain.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 One ALU in add mode as gates, CIN to COUT is one mux
points:
  s: 8,2.5
  c: 11,7
parts:
  I0: port 1,2
  I1: port 1,3
  CIN: port 1,7
  X1: xor 5,2.5
  X2: xor 14,3
  A1: and 14,6.5
  N1: not 10,9.5
  A2: and 14,10
  O1: or 18,8.25
  SUM: port 21,3
  COUT: port 21,8.25
wires:
  - 1,2 -- 3,2 -| X1.a
  - 1,3 -| X1.b
  - X1.out -- s
  - s -| X2.a
  - s -- 8,6 -| A1.a
  - 8,6 -- 8,9.5 -- N1.in
  - N1.out -| A2.a
  - 3,2 -- 3,10.5 -| A2.b
  - 1,7 -- c
  - c -| A1.b
  - c -- 11,3.5 -| X2.b
  - X2.out -- 21,3
  - A1.out -| O1.a
  - A2.out -| O1.b
  - O1.out -- 21,8.25
style:
  grid: off
  pitch: 1.2
```

</details>

The output of X1 is S. A1, N1, A2 and O1 together draw the multiplexer `S ? CIN : I0`.
**From CIN to COUT there is one AND and one OR**, a shorter path than the one from I0 and I1 (which goes through the XOR).

The delays written in the model (the `specify` values, in ps, picoseconds) show this difference too.

| Path | Delay (model value) |
| --- | --- |
| `I0` → `COUT` | 1,010–1,380 ps |
| `I1` → `COUT` | 1,021–1,505 ps |
| `CIN` → `COUT` | **49–82 ps** |

In an 8-bit addition, the carry goes through `CIN` → `COUT` eight times, from the lowest digit to the highest. Each pass is a few tens of ps, so even a long chain adds little delay.
The `COUT` → `CIN` link between `ALU`s is not routing between LUTs but a dedicated wire straight to the neighboring `ALU` (in the report of 9-3, the wire delay inside the chain shows as 0.00 ns).

## Verilog

We write a single 8-bit addition. The whole file is `sim/15-carry-chain-add8.v`.

```verilog
module add8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    output wire [8:0] s          // s[8] is the carry out of the top digit
);
    assign s = a + b;
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall -Wno-DECLFILENAME 15-carry-chain-add8.v
yosys -p "read_verilog 15-carry-chain-add8.v; synth_gowin -top add8; stat; write_verilog -noattr add8_net.v"
yosys -p "read_verilog 15-carry-chain-add8.v; synth_gowin -top add8 -noalu; stat"
```

Lint gives 0 warnings (only `DECLFILENAME`, the warning that the file name differs from the module name, is turned off).

## Synthesize and compare

| Synthesis | yosys 0.33 | yosys 0.70+16 |
| --- | --- | --- |
| as is | ALU 9 | ALU 9 |
| `-noalu` | LUT 35 (LUT1 8, LUT2 5, LUT3 5, LUT4 17), MUX2_LUT 20 | LUT 38 (LUT1 2, LUT2 3, LUT3 9, LUT4 24), MUX2_LUT 25 |

- **As is, there are 0 LUTs and only 9 ALUs.** Eight are the per-digit ALUs, with each `COUT` chained to the next `CIN`.
  The lowest `CIN` is the constant 0 (`GND`). The ninth is an ALU that brings out the top carry (`s[8]`) as its `SUM` (read from the netlist)
- In the netlist `ALU_MODE` is 2 (`ADDSUB`) and `I3` is connected to `VCC`. `ADDSUB` adds when `I3` = 1, so it does the same as the `ADD` above
- **With `-noalu`, the carry is built from a tree of LUTs and multiplexers.** In 0.70+16 that is 38 LUTs and 25 multiplexers. One addition is larger than two of the 8-input prime functions of 8-14

## What changes with a long chain

The counter of 9-3 (`top_fmax`, which brings the top bit of `count + 1` out to a pin) was synthesized and placed-and-routed with the width W and `-noalu` varied.
Tools: yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63, `--freq 27`, default `--seed`. The commands are the same as in 9-3, with only `-noalu` added to synthesis.

```bash
# bash on WSL2
yosys -p "read_verilog top_fmax.v counter.v; chparam -set W 32 top_fmax; \
          synth_gowin -top top_fmax -noalu -json t32n.json"
nextpnr-himbaechel --json t32n.json --write p32n.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=fmax.cst --freq 27
```

| W | With ALU: LUT4 / ALU | Maximum frequency | `-noalu`: LUT4 | Maximum frequency |
| --- | --- | --- | --- | --- |
| 8 | 12 / 10 | 310.75 MHz | 32 | 322.06 MHz |
| 16 | 20 / 18 | 272.18 MHz | 76 | 196.54 MHz |
| 32 | 36 / 34 | 218.05 MHz | 270 | 110.51 MHz |

LUT4 and ALU are the counts from nextpnr's `Device utilisation` (as in 8-8, the LUT4 line includes the ALUs). There are W FFs in every case.

- **With ALUs, four times the digits takes only about three times the LUT4s, and the maximum frequency drops by only about 30 %.** Without ALUs, 32 digits take 270 LUT4s (7.5 times as many as with ALUs) and the frequency halves to 110.51 MHz
- **At 8 digits `-noalu` was slightly faster** (322.06 MHz against 310.75 MHz). A short addition takes only a few levels of LUTs, and the delay of the ALU at the entry of the chain (the first 1.04 ns in the report of 9-3) stands out more. The dedicated circuit pays off **when the number of digits is large**
- There are two more `ALU`s than digits because of the ALUs marked `HEAD` and `DUMMY` seen in 8-8 (nextpnr adds them to each chain)

As long as the clock is 27 MHz, every one of them meets timing (PASS). The difference starts to matter when the PLL of 8-10 makes a fast clock, or in circuits with many long additions and comparisons.

## Run it — check the synthesized result with every input

The testbench `sim/15-carry-chain-tb.v` applies all 65,536 combinations of a and b and compares `s` with `a + b`.
The same testbench was used on the RTL and on the synthesized netlists (the one with ALUs and the `-noalu` one).

```verilog
for (i = 0; i < 256; i = i + 1)
    for (j = 0; j < 256; j = j + 1) begin
        a = i[7:0]; b = j[7:0];
        #1;
        if (s !== i + j) err = err + 1;
        if (s[8]) carries = carries + 1;
    end
```

```bash
# bash on WSL2
iverilog -o net.out 15-carry-chain-tb.v add8_net.v /usr/share/yosys/gowin/cells_sim.v
vvp -n net.out
```

```text
s[8] = 1 in 32640 of 65536 cases, mismatches 0
```

32,640 agrees with the number of pairs with a + b ≥ 256 (255 × 256 ÷ 2 = 32,640, calculated value).
All five runs (the RTL, and 0.33 and 0.70+16 each with and without ALUs) printed the same line.

## Values to check

Synthesis and place-and-route results (not measured values).

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| 8-bit addition | 9 ALUs, 0 LUTs | yosys `stat` (0.33, 0.70+16) |
| the same addition with `-noalu` | 38 LUTs, 25 multiplexers (0.70+16) | (same) |
| delay `CIN` → `COUT` | 49–82 ps (`I0` → `COUT` is 1,010–1,380 ps) | `specify` in `cells_sim.v` |
| maximum frequency of the 32-digit counter | 218.05 MHz with ALUs, 110.51 MHz with `-noalu` | nextpnr 0.11.1-63 estimate |
| LUT4s of the 32-digit counter | 36 and 270 | nextpnr `Device utilisation` |
| mismatches of the synthesized addition | 0 (65,536 cases) | Icarus Verilog |

To check this on hardware, make a clock faster than 27 MHz with the PLL of 8-10, run the 32-digit counter, and see whether only the `-noalu` version miscounts at a frequency between the two estimates above. Measure the result and write it down.

## Verification by simulation

`sim/15-carry-chain-add8.v`, `sim/15-carry-chain-tb.v` and, from 9-3, `sim/03-fmax-report.v`, `sim/03-fmax-report-counter.v` and `sim/03-fmax-report.cst` were run again with
Verilator 5.042, Icarus Verilog, Yosys 0.33, Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 0 warnings | 0 | Agrees |
| synthesis of `add8` (as is) | ALU 9 (0.33, 0.70+16) | same | Agrees |
| synthesis of `add8` (`-noalu`) | the LUT and MUX2_LUT counts in the table | same | Agrees |
| ALU connections | 8 in a chain, lowest CIN on GND, `ALU_MODE` 2, I3 on VCC, the ninth gives `s[8]` | same in the netlist | Agrees |
| comparison over 65,536 cases (five runs) | s[8] = 1 in 32,640 cases, 0 mismatches | same | Agrees |
| W = 8, 16, 32 (with ALUs) | LUT4 12, 20, 36; ALU 10, 18, 34; 310.75, 272.18, 218.05 MHz | same (also the same as the table of 9-3) | Agrees |
| W = 8, 16, 32 (`-noalu`) | LUT4 32, 76, 270; ALU 0; 322.06, 196.54, 110.51 MHz | same | Agrees |

The `specify` delays were read from `cells_sim.v` of yosys 0.33 and are separate from nextpnr's delay model. The nextpnr delay of one digit of the chain (0.06 ns) is the value in the report of 9-3.

## Sources

Original work.

- What the `ALU` does and its delays: the `ALU` model in `share/yosys/gowin/cells_sim.v`, included in OSS CAD Suite and yosys 0.33
- Synthesis: `synth_gowin` of [Yosys](https://github.com/YosysHQ/yosys) (with `-noalu`). Place-and-route: [nextpnr](https://github.com/YosysHQ/nextpnr).
  Simulation: [Icarus Verilog](https://steveicarus.github.io/iverilog/)

See also: [Adder (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/加算器)
