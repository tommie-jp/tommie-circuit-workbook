---
book: fpga
chapter: 2
id: 2-1
title: D flip-flop — always @(posedge clk)
tier: 50
source: 自作
device: SIM
ja: 4e98c96556c683f2bb574e0eb6f3316c4c32ac85
---

# 2-1 D flip-flop — always @(posedge clk)

In a combinational circuit (Chapter 1), the output changed as soon as the input changed. It remembered nothing.
A sequential circuit remembers past inputs. The smallest part that remembers is the **D flip-flop** (D-FF). It remembers 1 bit.

A D-FF does only one thing. **At the instant the clock (CLK) changes from 0 to 1** (the rising edge) it takes in D,
puts it out on Q and holds it until the next rising edge. However D moves between rising edges, Q does not change.

This exercise runs only in Verilator on a PC. Nothing is built, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/circuit/01-d-flip-flop.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 D flip-flop. Q takes in D as CLK goes from 0 to 1
parts:
  D: port 2,5
  CLK: port 2,8
  U1:
    type: ic3
    at: 6,5
    label: D-FF
    pins: [D, CLK, Q]
  Q: port 10,5
wires:
  - 2,5 -- U1.D
  - 2,8 -- 6,8 -- U1.CLK
  - U1.Q -- 10,5
style:
  pitch: 1.2
```

</details>

## Verilog

```verilog
module dff (
    input  clk,
    input  d,
    output reg q
);
    always @(posedge clk)
        q <= d;
endmodule
```

- `always @(posedge clk)` means "run the statements inside once each time clk changes from 0 to 1".
  `q` gets a value only at the rising edge, so `q` becomes a register that remembers its value
- The `reg` in `output reg q` marks "this signal is assigned inside an always block".
  As hardware, it becomes one flip-flop
- `<=` is a nonblocking assignment. Sequential circuits use it. The reason is checked on waveforms in 2-2

## Run it

The testbench (Verilog that feeds signals to the circuit) changes D before and after the rising edges.
The important point is that it also changes D between rising edges.

```verilog
module tb_dff;
    reg clk;
    reg d;
    wire q;

    dff u (.clk(clk), .d(d), .q(q));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    initial begin
        $dumpfile("dff.vcd");
        $dumpvars(0, tb_dff);
        d = 0;
        #8  d = 1;           //  8 us: 1 before the rising edge (15)
        #9  d = 0;           // 17 us: 0 after the rising edge (15)
        #11 d = 1;           // 28 us: set to 1 between rising edges
        #4  d = 0;           // 32 us: back to 0 before the rising edge (35)
        #4  d = 1;           // 36 us: 1 before the rising edge (45)
        #11 d = 0;           // 47 us: 0 after the rising edge (45)
        #33 $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall dff.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_dff dff.v tb_dff.v
./obj_dir/Vtb_dff
```

The first line, `--lint-only -Wall`, checks for mistakes in the code. It passed with 0 warnings.
The second line turns the code into C++ and builds a program that runs. The time unit is read as 1 µs (microsecond)
(the clock has a 10 µs period, 100 kHz. This is not the real speed, only a stand-in unit that makes the waveforms easy to read).
Running it writes `dff.vcd`. The waveform viewer is covered in 0-6.

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/01-d-flip-flop.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 D changes and Q. Q takes only the value at the edge
device: generic
time: 10us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0
  D:   edges 0s=0 8us=1 17us=0 28us=1 32us=0 36us=1 47us=0
  Q:   edges 0s=0 15us=1 25us=0 45us=1 55us=0
cursors: [14us, 16us]
```

</details>

## Values to check (values obtained by running the simulation)

The rising edges are at 5, 15, 25, 35, 45 and 55 µs.

| Time of the rising edge | D at that instant | Q taken in (after it) |
| --- | --- | --- |
| 15 µs | 1 (since 8 µs) | 1 |
| 25 µs | 0 (since 17 µs) | 0 |
| 35 µs | 0 (the 1 from 28 to 32 µs is over) | 0 |
| 45 µs | 1 (since 36 µs) | 1 |
| 55 µs | 0 (since 47 µs) | 0 |

- At the rising edge at 5 µs, D is 0, and Q stays 0 from the start
- In Fig. 2, cursor X1 = 14 µs shows D = 1, Q = 0, and X2 = 16 µs shows D = 1, Q = 1. D is 1 all the time, but Q becomes 1 only across the rising edge (15 µs)
- The 1 on D from 28 to 32 µs does not reach a rising edge, so it does not appear on Q (D is 0 at the rising edge at 35 µs)
- When D goes back to 0 at 17 µs, Q stays 1 until the rising edge at 25 µs
- Verilator is a two-state simulator and sets the first value of Q to 0. A real flip-flop has no defined value right after power-up.
  How to set the first value is covered in 2-3 (reset) and 2-18

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/01-d-flip-flop.v` and the testbench in `sim/01-d-flip-flop-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | 0 warnings | 0 warnings | Agrees |
| Changes of Q | 1 at 15 µs, 0 at 25 µs, 1 at 45 µs, 0 at 55 µs | Same (all three of CLK, D and Q match the `edges` of Fig. 2) | Agrees |
| The 1 on D from 28 to 32 µs | does not appear on Q | does not appear | Agrees |
| First value of Q | 0 | 0 (0 s in the VCD) | Agrees |
| Connections of Fig. 1 | D, CLK, Q on one D-FF | matches the netlist | Agrees |

## Sources

Original work. The `always @(posedge clk)` style follows the always statement of IEEE 1364-2005 (Verilog) and the Verilator manual
([https://verilator.org/guide/latest/](https://verilator.org/guide/latest/)).
