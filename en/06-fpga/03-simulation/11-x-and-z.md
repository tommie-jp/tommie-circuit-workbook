---
book: fpga
chapter: 3
id: 3-11
title: X and Z — two-state and four-state simulators
tier: 200
source: 自作
board: —
device: SIM
ja: b67b501a53bd97ca32aaf62850099a437757a07d
---

# 3-11 X and Z — two-state and four-state simulators

A real signal line sits at the voltage of either 0 or 1 (or floats at a voltage in between that is neither).
To show this "neither" in simulation, Verilog has two more values besides 0 and 1: **X** and **Z**.
Icarus Verilog computes with these four values (four-state) as they are. For speed, Verilator computes with 0 and 1 only (two-state).

The same circuit run on the two simulators can give different answers. In this exercise three circuits run on both with the same testbench and are compared:
a counter whose reset was forgotten, a bus where two drivers share one line, and a two-way choice selected by X.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- **X** means "unknown whether 0 or 1". The start value of a `reg` that has not been given a value, and a line where 0 and 1 collide, become X
- **Z** means "nobody drives it" (high impedance). A line whose three-state output is turned off becomes Z.
  When a Z line goes into the input of a logic circuit, the answer is X
- A four-state simulator carries X through the calculation. `X + 1` is X. A circuit whose reset was forgotten stays X forever, and that stands out in the waveform
- A two-state simulator (Verilator) has no X and no Z. A value that is not decided is 0 by default.
  Build with `--x-initial unique` and run with `+verilator+rand+reset+2`, and the start values are chosen at random (the seed is `+verilator+seed+N`)
- A real FPGA sets the flip-flop values at power-on to the initial values written in the bitstream (what goes in depends on the tools and how the code is written).
  This can differ from both simulators, so **do not rely on the start value: set it with a reset**

## Logic diagram

Fig. 1 shows the three circuits that the testbench `tb_xz` puts side by side.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/11-x-and-z.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Three circuits, one testbench, run on Icarus Verilog and Verilator

rectangle "testbench\ntb_xz" as TB #FFF8E1
rectangle "counter_norst\ncounter without reset" as CNT #E6F4EA
rectangle "bus2\ntwo drivers share one bus" as BUS #E6F4EA
rectangle "mux_if / mux_q\ntwo-way choice with sel at X" as MUX #E6F4EA
rectangle "$display\n(printed in binary)" as OUT

TB --> CNT : clk
TB --> BUS : oe_a, oe_b, da, db
TB --> MUX : sel (no value given)
CNT --> OUT : q
BUS --> OUT : bus
MUX --> OUT : y_if, y_q
@enduml
```

</details>

## Verilog

The three circuits are in `sim/11-xz.v`. Here the port declarations are packed into one line.

```verilog
// counter whose reset was forgotten
module counter_norst (input wire clk, output reg [3:0] q);
    always @(posedge clk) q <= q + 4'd1;
endmodule

// two drivers share one bus (three-state)
module bus2 (input wire oe_a, input wire oe_b,
             input wire [3:0] da, input wire [3:0] db, output wire [3:0] bus);
    assign bus = oe_a ? da : 4'bzzzz;
    assign bus = oe_b ? db : 4'bzzzz;
endmodule

// the same two-way choice written with if and with ? :
module mux_if (input wire sel, input wire [3:0] a, input wire [3:0] b, output reg [3:0] y);
    always @* begin
        if (sel) y = a;
        else     y = b;
    end
endmodule

module mux_q (input wire sel, input wire [3:0] a, input wire [3:0] b, output wire [3:0] y);
    assign y = sel ? a : b;
endmodule
```

For all four, Verilator's lint (`-Wall`, `--top-module` for each module) gave no warnings (except `DECLFILENAME` for the file name).
**A forgotten reset is still a grammatically correct circuit**, so lint does not find it.

## Testbench

The whole file is `sim/11-xz-tb.v`. The mux's a is tied to 0x5 and b to 0x3, and `sel` is given nothing.

```verilog
// tb_xz.v (excerpt)
always @(negedge clk) begin                      // print q on the falling edge
    $display("%0d ns  q=%b (%0d)", $time, q, q);
    n = n + 1;
    if (n == 4) $finish;
end

initial begin
    da = 4'h5; db = 4'h3;
    oe_a = 1'b0; oe_b = 1'b0; #1 $display("oe_a=0 oe_b=0  bus=%b", bus);
    oe_a = 1'b1; oe_b = 1'b0; #1 $display("oe_a=1 oe_b=0  bus=%b", bus);
    oe_a = 1'b0; oe_b = 1'b1; #1 $display("oe_a=0 oe_b=1  bus=%b", bus);
    oe_a = 1'b1; oe_b = 1'b1; #1 $display("oe_a=1 oe_b=1  bus=%b", bus);
    oe_a = 1'b0; oe_b = 1'b0;
    #1 $display("sel=%b  y_if=%b  y_q=%b", sel, y_if, y_q);   // sel stays X
end
```

## Run it

```bash
# bash on WSL2
iverilog -g2012 -Wall -o a.vvp 11-xz.v tb_xz.v && vvp -n a.vvp
verilator --binary --timing --top-module tb_xz 11-xz.v tb_xz.v && ./obj_dir/Vtb_xz
verilator --binary --timing --x-initial unique --top-module tb_xz -Mdir objx 11-xz.v tb_xz.v
./objx/Vtb_xz +verilator+rand+reset+2 +verilator+seed+1
```

The outputs of Icarus Verilog 12.0 (four-state) and Verilator 5.042 (two-state) side by side:

| Printed | Icarus Verilog | Verilator (default) |
| --- | --- | --- |
| `oe_a=0 oe_b=0  bus=` | `zzzz` | `0000` |
| `oe_a=1 oe_b=0  bus=` | `0101` | `0101` |
| `oe_a=0 oe_b=1  bus=` | `0011` | `0011` |
| `oe_a=1 oe_b=1  bus=` | `0xx1` | `0111` |
| `sel=  y_if=  y_q=` | `x`, `0011`, `0xx1` | `0`, `0011`, `0011` |
| `10 ns q=` to `40 ns q=` | `xxxx` four times | `0001`, `0010`, `0011`, `0100` |

Read it in three parts.

1. **The counter without reset**. In Icarus, `q` stays `xxxx` to the end, and the bug shows at once.
   In Verilator the start value is 0 and it **counts neatly 1, 2, 3, 4**. Test only on a two-state simulator and the forgotten reset is hidden
2. **The bus**. With nobody driving, Icarus gives `zzzz` (floating) and Verilator gives `0000`.
   With both driving at once, Icarus makes the bits where 0101 and 0011 differ (the middle two bits) `x` (colliding),
   and Verilator gave `0111`. On hardware the two outputs would push current into each other here; Verilator's answer does not show what happens on hardware
3. **The two-way choice selected by X**. Even in Icarus, `if (sel)` takes X as "not true" and chooses `else`, so `y_if` became b (`0011`).
   `? :` kept only the bits where a and b are the same and made the different bits `x` (`0xx1`). **Written with `if`, X disappears even on a four-state simulator**
   (this is called treating X optimistically). To follow X, use `? :` or print `sel` to check it

### Making the start value random

Verilator was rebuilt with `--x-initial unique` and run with different seeds. The start value of `q` (the value at 0 ns read from the VCD) and
the printed values up to 40 ns were as follows.

| How it was run | q at 0 ns | q at 10, 20, 30, 40 ns |
| --- | --- | --- |
| default (no random) | 0 | 1, 2, 3, 4 |
| `+verilator+rand+reset+2 +verilator+seed+1` | 5 | 6, 7, 8, 9 |
| `+verilator+rand+reset+2 +verilator+seed+3` | 7 | 8, 9, 10, 11 |

- The seed changes where the count starts, so a test such as "q should be 4" fails. **This is how to find a forgotten reset on a two-state simulator**
- The random values also go into the testbench's `reg`. With seed 2, `clk` started at 1, and one more line was printed for a falling edge at 0 ns.
  `sel` also became 0 or 1 depending on the seed (0 for seed 1, 1 for seed 2)
- Use both, each for its job. Verilator for running many cases fast; Icarus when you want to see X and Z or to check the reset

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 overlays `q` of the counter without reset, run on Verilator three times (default, seed 1, seed 3),
in the same form as a logic analyzer screen. It is a calculated figure made from the change times in the VCD, not a waveform measured on hardware.
The four-state X cannot be drawn on a logic analyzer screen, so Icarus's `xxxx` is not in the figure. Lane `d` is the bits of `q` for the default run, `s` for seed 1 and `t` for seed 3. Cursor X1 is at the time printed for 10 ns.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/11-x-and-z.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 No-reset counter, starts at 0, 5 and 7
device: generic
window: 40ns
axis: ns
signals:
  clk: edges 0ns=0 5ns=1 10ns=0 15ns=1 20ns=0 25ns=1 30ns=0 35ns=1 40ns=0
  d0: edges 0ns=0 5ns=1 15ns=0 25ns=1 35ns=0
  d1: edges 0ns=0 15ns=1 35ns=0
  d2: edges 0ns=0 35ns=1
  d3: edges 0ns=0
  s0: edges 0ns=1 5ns=0 15ns=1 25ns=0 35ns=1
  s1: edges 0ns=0 5ns=1 25ns=0
  s2: edges 0ns=1 25ns=0
  s3: edges 0ns=0 25ns=1
  t0: edges 0ns=1 5ns=0 15ns=1 25ns=0 35ns=1
  t1: edges 0ns=1 5ns=0 25ns=1
  t2: edges 0ns=1 5ns=0
  t3: edges 0ns=0 5ns=1
buses:
  q_default: d3..d0 dec
  q_seed1: s3..s0 dec
  q_seed3: t3..t0 dec
cursors: [10ns]
```

</details>

## Values to check

| Point | q_default | q_seed1 | q_seed3 | Icarus |
| --- | --- | --- | --- | --- |
| 0 ns (start value) | 0 | 5 | 7 | x |
| 10 ns (X1) | 1 | 6 | 8 | x |
| 40 ns | 4 | 9 | 11 | x |

- All three go up by 1 per clock, so the shape of the waveform alone does not look wrong. Only the start value differs
- Add a reset (`if (!rst_n) q <= 4'd0;`) and every run gives the same values after the reset is released (`dec_counter` of 3-8)

## Verification by simulation

`sim/11-xz.v` and `sim/11-xz-tb.v` were run again on Icarus Verilog 12.0 and Verilator 5.042.
Verilator was built two ways, default and `--x-initial unique`, and the latter was run with seeds 1, 2 and 3. Fig. 2 was read from the VCD written with `+vcd`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| the four bus cases (Icarus) | `zzzz`, `0101`, `0011`, `0xx1` | Same | Agrees |
| the four bus cases (Verilator) | `0000`, `0101`, `0011`, `0111` | Same | Agrees |
| two-way choice with sel at X (Icarus) | `y_if=0011`, `y_q=0xx1` | Same | Agrees |
| counter without reset (Icarus) | `xxxx` four times | Same | Agrees |
| same (Verilator default) | 1, 2, 3, 4 | Same (0 at 0 ns in the VCD) | Agrees |
| same (seed 1, seed 3) | 5 and 7 at 0 ns, 9 and 11 printed at 40 ns | Same | Agrees |
| seed 2 | one more printed line at 0 ns, sel=1 | Same (`0 ns  q=0110 (6)`) | Agrees |
| lint (the four modules) | no warnings | Only `DECLFILENAME` | Agrees |

## Sources

Original work. The meaning of the four values follows section 3.1 (value set) of IEEE 1364-2005; Verilator's two-state handling, `--x-initial` and `+verilator+rand+reset` follow
the Verilator manual.

See also: [Verilator manual](https://www.verilator.org/guide/latest/), [Icarus Verilog documentation](https://steveicarus.github.io/iverilog/), [Three-state logic (Wikipedia)](https://en.wikipedia.org/wiki/Three-state_logic)
