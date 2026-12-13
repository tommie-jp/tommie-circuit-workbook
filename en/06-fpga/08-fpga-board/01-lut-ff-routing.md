---
book: fpga
chapter: 8
id: 8-1
title: Inside an FPGA — LUTs, flip-flops and routing
tier: 50
source: 自作
board: —
ja: 1883cb5edc814392ce8b9f0db66afe5e19083cab
---

# 8-1 Inside an FPGA — LUTs, flip-flops and routing

**This exercise is not built.** It has no wiring diagram, no Analog Discovery 3 and no `logic` figure
(it only reads the structure inside the FPGA from the synthesis results, and uses neither a board nor an instrument).

The Verilog written in Chapters 1–7 ran as C++ computation in the browser and on the Pico 2 (0-1).
On a real FPGA, the same Verilog is laid out **as a circuit**. There are only three materials to lay it out with.

| Material | What it does | Count in the Tang Nano 9K FPGA (GW1NR-9) |
| --- | --- | --- |
| LUT (lookup table) | a small table that remembers the output for each input combination. Handles combinational logic | 8,640 four-input LUT4s |
| Flip-flop (FF) | takes in a value on the rising clock edge and holds it. Handles sequential logic (2-1) | 6,480 |
| Routing | the wires between LUTs, FFs and pins, and the switches that choose what connects to what | not published |

The counts are the values on Sipeed's Tang Nano 9K page (the same as 8-2).
The chip also has dedicated carry circuits, block RAM, PLLs and multipliers, which are covered from 8-8 on.

This exercise synthesizes the gates of 1-1, a circuit of five gates and a 2-bit counter with yosys `synth_gowin`,
and reads what goes into the LUTs and FFs.

## A LUT is the truth table itself

A LUT4 has four inputs and one output, and holds a 16-bit table inside.
The value of the four inputs (0–15) selects one bit of the table, and that bit goes to the output.
Rewrite the table contents and it becomes any logic function of up to four inputs.
AND, OR and XOR are the same part on a LUT. Only the table contents differ.

The table contents appear in the synthesis result as a number called `INIT`. Bit i of `INIT` is the output when the inputs, read as a binary number, equal i.

### Five gates fit in one LUT

Take a 3-input majority (1 when two or more inputs are 1) as the example. Drawn with gates, it is three ANDs and two ORs.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/01-lut-ff-routing.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 3-input majority drawn as gates - 3 ANDs and 2 ORs
parts:
  a: port 1,2
  b: port 1,5
  c: port 1,8
  A1: and 10,3
  A2: and 10,7
  A3: and 10,11
  O1: or 16,5
  O2: or 22,8
  y: port 27,8
wires:
  - 1,2 -- 3,2
  - A1.a -| 3,2
  - A3.a -| 3,2
  - 1,5 -- 5,5
  - A1.b -| 5,5
  - A2.a -| 5,5
  - 1,8 -- 7,8
  - A2.b -| 7,8
  - A3.b -| 7,8
  - A1.out -| O1.a
  - A2.out -| O1.b
  - O1.out -| O2.a
  - A3.out -| O2.b
  - O2.out -- 27,8
style:
  grid: off
  pitch: 1.2
```

</details>

```verilog
// maj3.v — 3-input majority. As gates, 3 ANDs and 2 ORs
module maj3 (
    input  wire a,
    input  wire b,
    input  wire c,
    output wire y
);
    assign y = (a & b) | (b & c) | (a & c);
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall maj3.v
yosys -p "read_verilog maj3.v; synth_gowin -top maj3; stat; write_verilog -noattr maj3_net.v"
```

Lint gives 0 warnings. The synthesis result is **only one LUT3** (the rest are the I/O buffers, 3 IBUFs and 1 OBUF).
The LUT in the netlist written to `maj3_net.v` is as follows.

```verilog
  LUT3 #(
    .INIT(8'he8)
  ) y_OBUF_O_I_LUT3_F (
    .F(y_OBUF_O_I),
    .I0(a_IBUF_I_O[0]),
    .I1(a_IBUF_I_O[1]),
    .I2(a_IBUF_I_O[2])
```

`I0`–`I2` are a, b and c (yosys bundled the three into one bus and named it).
`INIT` 0xE8 in binary is 1110 1000. Laid out in a table from the low bit up, it is exactly the truth table of the majority.

| Inputs c b a (I2 I1 I0) | Number i | Bit i of INIT = output y |
| --- | --- | --- |
| 0 0 0 | 0 | 0 |
| 0 0 1 | 1 | 0 |
| 0 1 0 | 2 | 0 |
| 0 1 1 | 3 | 1 |
| 1 0 0 | 4 | 0 |
| 1 0 1 | 5 | 1 |
| 1 1 0 | 6 | 1 |
| 1 1 1 | 7 | 1 |

Counted in gates, it is a circuit of five gates in two levels, but as LUTs it takes one LUT in one level.
**The size of an FPGA circuit is counted in LUTs, not in gates.**

### The gates of 1-1

Synthesizing `gates.v` of 1-1 (AND, OR, NOT) with the same command gives two LUT2s and one LUT1.

| Output | LUT | INIT | Table (output for inputs b a = 00, 01, 10, 11 in order) |
| --- | --- | --- | --- |
| `y_and` | LUT2 | 0x8 (1000) | 0, 0, 0, 1 |
| `y_or` | LUT2 | 0xE (1110) | 0, 1, 1, 1 |
| `y_not` | LUT1 | 0x1 (01) | 1 when a = 0, 0 when a = 1 |

All three are LUTs. Only `INIT` differs.

## Flip-flops follow the LUTs

A sequential circuit splits into "combinational logic that makes the next value" and "FFs that hold the value" (2-1).
On an FPGA, LUTs handle the first half and FFs the second half. Check it with the counter of 2-4 cut down to 2 bits.

```verilog
// count2.v — 2-bit counter (2-4 cut down to 2 bits)
module count2 (
    input  wire       clk,
    input  wire       rst,
    output reg  [1:0] q
);
    always @(posedge clk)
        if (rst) q <= 2'd0;
        else     q <= q + 2'd1;
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall count2.v
yosys -p "read_verilog count2.v; synth_gowin -top count2; stat; write_verilog -noattr count2_net.v"
```

Lint gives 0 warnings. The synthesis result is **two FFs (DFFR), one LUT1 and one LUT2**.
A DFFR is an FF with a reset input (`RESET`). Reading the netlist gives the connections in the figure below.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/01-lut-ff-routing.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 2 A 2-bit counter is 2 LUTs and 2 FFs. The LUTs make the next value, the FFs hold it

rectangle "LUT1\nINIT = 0x1 (NOT)\nnext q[0] = ~q[0]" as L0 #E6F4EA
rectangle "LUT2\nINIT = 0x6 (XOR)\nnext q[1] = q[1] ^ q[0]" as L1 #E6F4EA
rectangle "FF (DFFR)\nq[0]" as F0 #FFF8E1
rectangle "FF (DFFR)\nq[1]" as F1 #FFF8E1
rectangle "clk, rst" as CK

L0 --> F0 : D
L1 --> F1 : D
F0 --> L0 : q[0]
F0 --> L1 : q[0]
F1 --> L1 : q[1]
CK --> F0
CK --> F1
@enduml
```

</details>

- q[0] inverts on every clock, so its next value is NOT (LUT1 with INIT 0x1)
- q[1] inverts only when q[0] is 1, so its next value is q[1] XOR q[0] (LUT2 with INIT 0x6 = 0110)
- `rst` goes straight to the reset input of the FFs. It uses no LUT

The addition `q + 2'd1` takes only two LUTs, NOT and XOR, for 2 bits.
With more bits, addition is assigned to the dedicated carry circuit (ALU). The 24-bit counter of 8-4 uses ALUs.

## Routing is the setting of "what connects to what"

LUTs and FFs sit in a grid inside the FPGA, and bundles of routing wires run between them.
Where the wires cross there are switches, and only the switches turned on make a connection.
**Synthesis** is the step that turns Verilog into connections of LUTs and FFs (a netlist), and
**place-and-route** is the step that decides where in the FPGA each LUT and FF of the netlist goes and which switches to turn on.

The settings written to the FPGA (the bitstream) fall into these three groups.

| Setting | Example |
| --- | --- |
| table contents of each LUT | 0xE8 for the majority |
| how each FF is used | whether it uses reset, which clock it takes |
| on or off for each routing switch | which FF's D input a LUT output connects to |

8-4 runs through the tools that make these three (synthesis, place-and-route, programming) in order.

## Functions of more than four inputs

A LUT4 has at most four inputs. A function of five or more inputs is made by combining two or more LUTs.
Gowin FPGAs have a dedicated selector that picks one of two LUT outputs (`MUX2_LUT5` and others),
and make a 5-input function from two LUT4s and this selector. Synthesizing the blink circuit of 8-4 gives six `MUX2_LUT5`s.

## Values to check

This exercise is not built. Check that you get the same numbers from synthesis on your own machine.

| Circuit | Synthesis result (yosys 0.33 `synth_gowin`) | What it shows |
| --- | --- | --- |
| majority `maj3` | LUT3 × 1 (INIT 0xE8) | five gates fit in one LUT |
| `gates` of 1-1 | LUT2 × 2 (0x8, 0xE), LUT1 × 1 (0x1) | AND, OR and NOT differ only in `INIT` |
| 2-bit counter `count2` | DFFR × 2, LUT1 × 1 (0x1), LUT2 × 1 (0x6) | the LUTs make the next value, the FFs hold it |

The number of LUTs can change with the synthesis tool and its version, even for the same Verilog. If the numbers differ, it is enough that the `INIT` tables give the same truth table.

## Verification by simulation

`maj3.v` and `count2.v` from the text and `gates.v` of 1-1 were run again with Verilator 5.042 and Yosys 0.33 and 0.70+16.
They are in `sim/01-lut-ff-routing-maj3.v` and `sim/01-lut-ff-routing-count2.v` (`gates.v` is the one of 1-1).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, all three) | 0 warnings | 0 | Agrees |
| synthesis of `maj3` | LUT3 × 1 (INIT 0xE8), IBUF 3, OBUF 1 | same | Agrees |
| synthesis of `gates` | LUT2 × 2 (0x8, 0xE), LUT1 × 1 (0x1) | same | Agrees |
| synthesis of `count2` | DFFR × 2, LUT1 × 1 (0x1), LUT2 × 1 (0x6) | same | Agrees |
| `maj3`, `gates` and `count2` on 0.70+16 | (the numbers of 0.33) | LUT3 × 1, (LUT2 × 2 and LUT1 × 1), (DFFR × 2, LUT1 × 1 and LUT2 × 1). Same numbers as 0.33 | Agrees |
| `MUX2_LUT5` of the blink circuit | 6 | synthesizing `top.v` of 8-4 with yosys 0.33 and running it through nextpnr 0.11.1-63 gives MUX2_LUT5 6, MUX2_LUT6 3, MUX2_LUT7 1. On yosys 0.70+16, 4, 1 and 0 | Agrees (fewer with the version) |

Of the total LUTs and FFs of the Tang Nano 9K (8,640 and 6,480) and the statement that the blink circuit gives six `MUX2_LUT5`s,
the first are the manufacturer's values and the second was checked by running `top.v` of 8-4 through nextpnr (table above. 8,640 and 6,480 were also the denominators in nextpnr's `Device utilisation`).

## Sources

Original work.

- LUT and flip-flop counts of the GW1NR-9: Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- Synthesis: `synth_gowin` of [Yosys](https://github.com/YosysHQ/yosys) (run with yosys 0.33 on my machine)
- Lint: [Verilator](https://veripool.org/guide/latest/) 5.042
