---
book: fpga
chapter: 9
id: 9-1
title: Setup and hold — the time around the clock edge when D must not move
tier: 50
source: 自作
board: —
device: SIM
ja: 9994cd8fc5e83b969020bb1ca546938a2761579b
---

# 9-1 Setup and hold — the time around the clock edge when D must not move

The D flip-flop (D-FF) of 2-1 took in D at the instant of the rising clock edge.
In simulation an "instant" has no width, so even if D changes 1 ns before the rising edge, the D-FF takes it in cleanly.

A real D-FF is different. To take in D, D must stay still for some time before the rising edge, and for some time after it.

- **Setup time** (t<sub>su</sub>): the time before the rising edge during which D must not move
- **Hold time** (t<sub>h</sub>): the time after the rising edge during which D must not move

If D changes inside the "window" formed by these two, whether Q becomes 0 or 1 is not decided.
Q may also stay between 0 and 1 for a while and take time to settle. This is called **metastability** (see 9-6).

This exercise runs only in Verilator on a PC. It is not built, so it has no wiring diagram and no Analog Discovery 3.

## Overview

- Keeping the window is the job of the person who makes the circuit. The FPGA tools (place-and-route) add up the delays
  of the wires in the circuit and check that every flip-flop keeps its window. The fastest clock that keeps them is the maximum operating frequency (9-3)
- Verilator treats signals as two values, 0 and 1, and has no wire delays. Even if D changes inside the window, Q settles cleanly to either 0 or 1.
  **Setup violations and hold violations cannot be reproduced in simulation**
- Verilog has a way to write a check for violations (`$setuphold` inside `specify`). But Verilator silently skips it
  (checked in "Run it" below)
- So in this exercise the testbench counts the times itself and reports where the window is broken. The value of Q stays as Verilator decided,
  and it is not the same as on real hardware. What can and cannot be shown is summed up at the end of "Values to check"
- t<sub>su</sub> = 2 ns and t<sub>h</sub> = 1 ns are assumed values chosen to show the window. The real values depend on the FPGA family
  and on the wire delays. Read the real numbers in the place-and-route report (9-3)

The Soft-FPGA (Chapters 4 and 5) has no such rule. The C++ that Verilator generates writes the inputs and then computes one clock with `eval()`.
There is no moment at which D changes "near" the rising edge. The window is a rule of the real FPGA only.

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/01-setup-hold.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 D flip-flop. Do not move D inside the window
parts:
  D: port 2,5
  CLK: port 2,7
  U1:
    type: ic3
    at: 6,5
    label: D-FF
    pins: [D, CLK, Q]
  Q: port 10,5
wires:
  - 2,5 -- U1.D
  - 2,7 -- 6,7 -- U1.CLK
  - U1.Q -- 10,5
style:
  pitch: 1.2
```

</details>

## Verilog

The D-FF is the same as in 2-1.

```verilog
// dff.v
module dff (
    input  wire clk,
    input  wire d,
    output reg  q
);
    always @(posedge clk)
        q <= d;
endmodule
```

## Testbench

The clock has a 10 ns period (100 MHz), with rising edges at 5, 15, 25, ... ns.
D changes four times: twice outside the window, once inside the setup window and once inside the hold window.

```verilog
// tb_setup_hold.v
module tb_setup_hold;
    localparam real TSU = 2.0;   // setup time (assumed value, ns)
    localparam real TH  = 1.0;   // hold time (assumed value, ns)

    reg  clk = 0;
    reg  d   = 0;
    reg  win = 0;                // window where D must not move (2 ns before to 1 ns after the rising edge)
    wire q;

    dff u (.clk(clk), .d(d), .q(q));

    always #5 clk = ~clk;        // rising edges at 5, 15, 25, ... ns (100 MHz)
    always begin                 // windows at 3-6, 13-16, ... ns
        #3 win = 1;
        #3 win = 0;
        #4;
    end

    // count setup and hold (Verilator does not do this for us)
    real t_clk = -100.0;         // time of the last rising edge
    real t_d   = -100.0;         // time of the last change of D
    integer ng = 0;
    always @(posedge clk) begin
        if ($realtime - t_d < TSU) begin
            ng = ng + 1;
            $display("%5.1f ns: setup violation (D changed %3.1f ns before)", $realtime, $realtime - t_d);
        end
        t_clk = $realtime;
    end
    always @(d) begin
        if ($realtime - t_clk < TH) begin
            ng = ng + 1;
            $display("%5.1f ns: hold violation (D changed %3.1f ns after the rising edge)", $realtime, $realtime - t_clk);
        end
        t_d = $realtime;
    end

    initial begin
        $dumpfile("setup_hold.vcd");
        $dumpvars(0, tb_setup_hold);
        #10   d = 1;             // 10 ns: 5 ns before rising edge 15 (kept)
        #14   d = 0;             // 24 ns: 1 ns before rising edge 25 (setup violation)
        #11.5 d = 1;             // 35.5 ns: 0.5 ns after rising edge 35 (hold violation)
        #16.5 d = 0;             // 52 ns: 3 ns before rising edge 55 (kept)
        #8    $display("%0d violations", ng);
        $finish;
    end
endmodule
```

- At each rising edge, look at "how many ns since D last changed". If it is shorter than `TSU`, it is a setup violation
- At each change of D, look at "how many ns since the last rising edge". If it is shorter than `TH`, it is a hold violation
- `win` is a signal for showing the window in the waveform. It has nothing to do with the circuit

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall dff.v
verilator --timescale 1ns/100ps --binary --timing --trace --top-module tb_setup_hold dff.v tb_setup_hold.v
./obj_dir/Vtb_setup_hold
```

The lint on the first line passed the circuit (`dff.v`) with 0 warnings. As in 2-1, the testbench is built without `-Wall`
(the way the testbench writes initial values draws warnings meant for circuits). Verilator 5.042 was used.
Running it printed these 3 lines.

```text
 25.0 ns: setup violation (D changed 1.0 ns before)
 35.5 ns: hold violation (D changed 0.5 ns after the rising edge)
2 violations
```

### `$setuphold` is skipped

Add these 3 lines to `dff.v` to write the window in Verilog.

```verilog
    specify
        $setuphold(posedge clk, d, 2, 1);
    endspecify
```

`verilator --lint-only -Wall` passed with 0 warnings.
With the hand-written check (the two `always` blocks) removed from the testbench and the same D applied, not one line of the 2 violations appeared.
Verilator accepts `$setuphold` but does not check it. To see violations, count them yourself as above, or
use a timing tool (the place-and-route report, 9-3).

## Simulated waveforms

The VCD (3-2) was read and drawn in the same form as a logic analyzer screen.
These are simulated values, not a waveform measured on hardware. WIN is `win` of the testbench and is 1 inside the window.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/01-setup-hold.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 D moves in the window, Verilator's Q still settles
device: generic
time: 6ns/div
signals:
  CLK: pattern 010101010101 bit 5ns
  WIN: edges 0s=0 3ns=1 6ns=0 13ns=1 16ns=0 23ns=1 26ns=0 33ns=1 36ns=0 43ns=1 46ns=0 53ns=1 56ns=0
  D:   edges 0s=0 10ns=1 24ns=0 35.5ns=1 52ns=0
  Q:   edges 0s=0 15ns=1 25ns=0 45ns=1 55ns=0
cursors: [24.5ns, 28ns]
```

</details>

## Values to check (values obtained by running the simulation)

| Rising edge | Time D changed | Relation to the window | What the check says | Verilator's Q |
| --- | --- | --- | --- | --- |
| 15 ns | 10 ns (0 → 1) | 5 ns before. Outside the window | nothing | 1 |
| 25 ns | 24 ns (1 → 0) | 1 ns before. Inside the setup window (23–25 ns) | setup violation | 0 |
| 35 ns | 35.5 ns (0 → 1) | 0.5 ns after. Inside the hold window (35–36 ns) | hold violation | stays 0 |
| 45 ns | (1 since 35.5 ns) | outside the window | nothing | 1 |
| 55 ns | 52 ns (1 → 0) | 3 ns before. Outside the window | nothing | 0 |

- Cursor X1 = 24.5 ns in Fig. 2 is inside the window: WIN = 1, D = 0, Q = 1. X2 = 28 ns is after the window: WIN = 0, D = 0, Q = 0.
  D changed inside the window at 24 ns, yet Verilator's Q went to 0 without hesitation at the 25 ns rising edge
- At 35 ns, Verilator took in D as it was at the rising edge (0). The change 0.5 ns later does not reach Q
- The 3 changes outside the window (15, 45 and 55 ns) are taken in as in this table on real hardware too

**What it shows**: at which rising edge the window was broken (the time, and how many ns were missing).

**What it does not show**: the real Q when the window is broken. On real hardware the Q at 25 ns and 35 ns is not decided between 0 and 1,
and the time to settle may grow. The 0 in the "Verilator's Q" column is only the value the simulator chose.
The real numbers of t<sub>su</sub> and t<sub>h</sub>, and the maximum frequency that keeps them, are not produced on this PC
(not in this exercise. The estimate of the place-and-route tool nextpnr is in 06-fpga/09-timing/03-fmax-report.md (9-3). Hardware values are written after measuring).

## Verification by simulation

The `dff.v` and `tb_setup_hold.v` of the text were extracted and run again in Verilator 5.042.
They are at `sim/01-setup-hold.v` and `sim/01-setup-hold-tb.v`. The times of the changes of D and Q were read from the VCD (time precision 100 ps).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `dff.v`) | 0 warnings | 0 | Agrees |
| output of the check | 25.0 ns setup violation (1.0 ns before), 35.5 ns hold violation (0.5 ns after), 2 violations | the same 3 lines | Agrees |
| times D changes | 10, 24, 35.5, 52 ns | the same | Agrees |
| times Q changes | 1 at 15 ns, 0 at 25 ns, 1 at 45 ns, 0 at 55 ns | the same | Agrees |
| `dff.v` with `$setuphold` added | 0 lint warnings, 0 violations shown | 0 lint warnings. Running the testbench without the check prints nothing | Agrees |

The real t<sub>su</sub> and t<sub>h</sub> are not produced in this exercise either (hardware is needed).
The maximum frequency was checked in 9-3 by running nextpnr 0.11.1-179 (Yosys 0.70+16).

## Sources

Original work. The definitions of setup time and hold time and `$setuphold` follow clause 15
(timing checks) of IEEE 1364-2005 (Verilog). That Verilator does not check `specify` was confirmed above with Verilator 5.042.
The Verilator manual is [https://verilator.org/guide/latest/](https://verilator.org/guide/latest/).
