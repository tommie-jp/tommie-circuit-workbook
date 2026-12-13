---
book: fpga
chapter: 3
id: 3-6
title: A testbench written in Verilog, and Icarus Verilog
tier: 100
source: 自作
board: —
device: SIM
ja: d162e1962e87a51317cbf56936ec63bf77f33433
---

# 3-6 A testbench written in Verilog, and Icarus Verilog

The testbenches of 3-1 to 3-4 were C++. Verilator turns the circuit into C++, so it was natural to write the other side in C++ too.
On the other hand, the Verilog examples around the world and the samples in datasheets often come with **a testbench written in Verilog**.
The tool that runs them is the open-source simulator **Icarus Verilog** (`iverilog`).

In this exercise, the "testbench that compares with expected values and says PASS or FAIL" written in C++ in 3-3 is rewritten in Verilog
and run in Icarus Verilog. The same files are also run in Verilator to see the difference between the two (four-state and two-state).

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- Icarus Verilog runs Verilog **event-driven**. Both a `#5` delay and an `@(posedge clk)` wait work as written
- Signals have **four states** (0, 1, x, z). x is "unknown" and z is "connected to nothing".
  A register that has not been reset starts as x
- It works in two steps. `iverilog` turns the Verilog into an intermediate file called `.vvp`, and `vvp` runs it
- Waveforms are written to a VCD with `$dumpfile` and `$dumpvars`. How to view them is in 0-6
- Verilator computes in **two states**, only 0 and 1. It has no x, so even if you forget to write the reset, it can look as if it started from 0

Compared with the C++ of 3-3, the role is the same and the tool differs.

| | C++ testbench (3-3) | Verilog testbench (this exercise) |
| --- | --- | --- |
| Language | C++ | Verilog |
| Tool that runs it | Verilator (turns the circuit into C++ and builds it) | Icarus Verilog (runs it directly). Verilator also runs it with `--binary --timing` |
| Time | C++ toggles `clk` and calls `eval()` | written with `#5` and `@(posedge clk)` |
| Values | two-state | four-state in Icarus, two-state in Verilator |
| Good for | large circuits, comparison with a C++ model | small circuits, running someone else's Verilog examples |

## Flow diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/06-icarus-testbench.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Icarus Verilog makes a .vvp with iverilog, then runs it with vvp. Results go to standard output and a VCD

rectangle "counter4.v\ntb_counter4.v" as SRC
rectangle "iverilog\n(makes the intermediate file)" as IV #FFF8E1
rectangle "sim.vvp" as VVP
rectangle "vvp\n(runs it)" as RUN #FFF8E1
rectangle "standard output\nPASS / FAIL" as OUT #E6F4EA
rectangle "tb_counter4.vcd\n(view in the waveform viewer of 0-6)" as VCD #E6F4EA

SRC --> IV
IV --> VVP
VVP --> RUN
RUN --> OUT
RUN --> VCD
@enduml
```

</details>

## Verilog

The circuit under test is `counter4`, the same as in 3-1.

```verilog
// counter4.v
module counter4 (
    input  wire       clk,
    input  wire       rst_n,
    output reg  [3:0] q
);
    always @(posedge clk) begin
        if (!rst_n) q <= 4'd0;
        else        q <= q + 4'd1;
    end
endmodule
```

## Testbench

```verilog
// tb_counter4.v
`timescale 1ns/1ps
module tb_counter4;
    reg        clk;
    reg        rst_n;
    wire [3:0] q;
    reg  [3:0] expected;       // reference model: counts the expected value separately
    integer    errors;

    counter4 dut (.clk(clk), .rst_n(rst_n), .q(q));

    initial clk = 1'b0;
    always #5 clk = ~clk;      // period 10 ns

    // reference model. Advances at the rising edge, looking at the same rst_n as the DUT
    always @(posedge clk) begin
        if (!rst_n) expected <= 4'd0;
        else        expected <= expected + 4'd1;
    end

    // compare at the falling edge, looking at the settled values after the rising-edge update
    always @(negedge clk) begin
        if (q !== expected) begin
            errors <= errors + 1;
            if (errors < 3)
                $display("NG: %0t q=%0d, expected %0d", $time, q, expected);
        end
    end

    initial begin
        $timeformat(-9, 0, " ns", 5);
        $dumpfile("tb_counter4.vcd");
        $dumpvars(0, tb_counter4);
        errors = 0;
        rst_n  = 1'b0;
        repeat (2) @(posedge clk);
        #1 rst_n = 1'b1;                  // reset for 2 clocks
        repeat (20) @(posedge clk);
        #1;
        if (errors == 0) $display("PASS: 0 mismatches");
        else             $display("FAIL: %0d mismatches", errors);
        $finish;
    end
endmodule
```

- The reference model `expected` counts in an `always` separate from the DUT. It plays the same role as the C++ variable of 3-3
- The comparison `!==` is a **four-state inequality** that compares x and z as values too. With `!=`, a comparison involving x gives x
  (in "Run it" of this exercise, `!=` was confirmed to miss a mistake)
- The reason for comparing at the falling edge instead of the rising edge is the same as in 3-5. At the time of the rising edge, the nonblocking assignments have not yet taken effect
- `$dumpfile` and `$dumpvars(0, tb_counter4)` write every signal under `tb_counter4` to the VCD

## Run it

On Ubuntu, Icarus Verilog is installed with `sudo apt install iverilog` (the version checked is 12.0).

```bash
# bash on WSL2
iverilog -g2012 -Wall -Wno-timescale -o sim.vvp counter4.v tb_counter4.v
vvp sim.vvp
```

- `-g2012` allows SystemVerilog (2012) syntax
- `-Wno-timescale` stops the warning that `counter4.v` has no `` `timescale ``.
  Without it, a warning says "some modules have no time unit", but the behavior does not change (`counter4` has no delays)

The result of running it was as follows.

```text
VCD info: dumpfile tb_counter4.vcd opened for output.
PASS: 0 mismatches
tb_counter4.v:42: $finish called at 216000 (1ps)
```

`216000 (1ps)` on the last line means 216 ns. Icarus prints the time in the unit of the VCD (ps).
Running the same two files in Verilator gave the following, with the same `PASS`.

```bash
# bash on WSL2
verilator --lint-only -Wall counter4.v
verilator --binary --timing --timescale 1ns/1ps -Wall --top-module tb_counter4 counter4.v tb_counter4.v
./obj_dir/Vtb_counter4
```

```text
PASS: 0 mismatches
```

### Comparing with a wrong circuit

As in 3-3, prepare a deliberately wrong `counter4`. The `if (!rst_n)` line is deleted, the form in which the reset was forgotten.

```text
-        if (!rst_n) q <= 4'd0;
-        else        q <= q + 4'd1;
+        q <= q + 4'd1;
```

With the same testbench, the results of Icarus Verilog and Verilator are put side by side. The Verilator build stops on a lint warning (below), so `-Wno-UNUSEDSIGNAL` was added to get it through.

| | Icarus Verilog 12.0 | Verilator 5.042 |
| --- | --- | --- |
| Line 1 | `NG: 10 ns q=x, expected 0` | `NG: 10 ns q=1, expected 0` |
| Line 2 | `NG: 20 ns q=x, expected 0` | `NG: 20 ns q=2, expected 0` |
| Line 3 | `NG: 30 ns q=x, expected 1` | `NG: 30 ns q=3, expected 1` |
| Last | `FAIL: 21 mismatches` | `FAIL: 21 mismatches` |

- Both gave FAIL, with the same count (21). **Both found the mistake**
- They look different. With no reset, `q` in Icarus stays **x** to the end (`x + 1` is x).
  `q` in Verilator started from 0 and counted 1, 2, 3, ignoring the reset
- Seeing x tells you at a glance that "the initial value is undefined". In Verilator's two states, it only looks like a difference from the expected 0.
  **A forgotten reset is easier to find with a four-state simulator**
- Verilator's lint (`verilator --lint-only -Wall`) gave this wrong `counter4`
  a warning that "`rst_n` is not used" (`UNUSEDSIGNAL`). Lint was seen in 0-7
- Rewriting `!==` as `!=` and running the wrong circuit in Icarus printed **`PASS: 0 mismatches`**.
  When `q` is x, `q != expected` is x, and `if` treats x as false, so the mismatch is not counted.
  It is an example of why a passing test is not always reassuring

## Instrument settings

Nothing is built, so no instrument is used. The run of the correct `counter4` is drawn in Fig. 2 in the same form as a logic analyzer screen.
It is a figure made from the change times in a VCD written by Verilator, not a waveform measured on hardware.
The cursors are placed at the falling edges where the comparison is done (40 ns and 60 ns).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/06-icarus-testbench.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 q and expected, compared at 40 and 60 ns
device: generic
time: 10ns/div
signals:
  clk: edges 0ns=0 5ns=1 10ns=0 15ns=1 20ns=0 25ns=1 30ns=0 35ns=1 40ns=0 45ns=1 50ns=0 55ns=1 60ns=0 65ns=1 70ns=0 75ns=1 80ns=0 85ns=1 90ns=0 95ns=1 100ns=0
  rst_n: edges 0ns=0 16ns=1
  q0: edges 0ns=0 25ns=1 35ns=0 45ns=1 55ns=0 65ns=1 75ns=0 85ns=1 95ns=0
  q1: edges 0ns=0 35ns=1 55ns=0 75ns=1 95ns=0
  q2: edges 0ns=0 55ns=1 95ns=0
  q3: edges 0ns=0 95ns=1
  e0: edges 0ns=0 25ns=1 35ns=0 45ns=1 55ns=0 65ns=1 75ns=0 85ns=1 95ns=0
  e1: edges 0ns=0 35ns=1 55ns=0 75ns=1 95ns=0
  e2: edges 0ns=0 55ns=1 95ns=0
  e3: edges 0ns=0 95ns=1
buses:
  q: q3 q2 q1 q0 dec
  expected: e3 e2 e1 e0 dec
cursors: [40ns, 60ns]
```

</details>

Fig. 2 shows `q` and `expected` after the reset is released, compared at the falling edges at 40 ns and 60 ns.

## Values to check

| Where to look | q | expected | Result of the comparison |
| --- | --- | --- | --- |
| falling edge at 40 ns (X1) | 2 | 2 | agree |
| falling edge at 60 ns (X2) | 4 | 4 | agree |

- With the correct `counter4`, they agree at every falling edge, and both Icarus Verilog and Verilator give `PASS: 0 mismatches`
- With the `counter4` whose reset was forgotten, both tools give `FAIL: 21 mismatches`. `q` in Icarus is x; `q` in Verilator counts 1, 2, 3
- Comparing with `!=`, a mistake involving x passes in Icarus. Use `!==` for comparisons

## Verification by simulation

`counter4` and `tb_counter4.v` from the text, and the circuit with the forgotten reset, were run again in both Icarus Verilog 12.0 and Verilator 5.042
(`sim/01-testbench.v`, `sim/06-icarus-testbench-tb.v`, `sim/06-icarus-testbench-bad.v`).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| Correct circuit (Icarus) | `PASS: 0 mismatches`, `$finish` at 216000 (1ps) | same | Agrees |
| Correct circuit (Verilator) | `PASS: 0 mismatches` | same | Agrees |
| Wrong circuit (Icarus) | q=x, `FAIL: 21 mismatches` | same (the 3 lines at 10, 20, 30 ns also agree) | Agrees |
| Wrong circuit (Verilator) | q=1, 2, 3, 21 mismatches | same | Agrees |
| Lint warning | `UNUSEDSIGNAL` for `rst_n` | same, at `counter4.v:3:23` | Agrees |
| Icarus result with `!=` | `PASS: 0 mismatches` (misses it) | same | Agrees |
| Warning without `-Wno-timescale` | behavior does not change | only a warning; the result is the same | Agrees |
| edges of Fig. 2 | q=2 at the falling edge at 40 ns, q=4 at 60 ns, rst_n at 16 ns | agrees with the reading of the VCD | Agrees |

## Sources

Original work. Icarus Verilog: [steveicarus.github.io/iverilog](https://steveicarus.github.io/iverilog/).
`!==` and four-state handling follow IEEE 1800-2017.
