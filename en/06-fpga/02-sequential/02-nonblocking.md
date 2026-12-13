---
book: fpga
chapter: 2
id: 2-2
title: Nonblocking assignment — how it differs from blocking assignment, on waveforms
tier: 50
source: 自作
device: SIM
ja: c853b3d000406fbf20dcf042825f9d96b2add291
---

# 2-2 Nonblocking assignment — how it differs from blocking assignment, on waveforms

Verilog has two kinds of assignment. `<=` is a **nonblocking assignment** and `=` is a **blocking assignment**.
Many people remember "use `<=` inside an always block driven by the clock". Here the difference is checked on waveforms.

The difference is in "when the value changes".

- `<=`: reads **all the right-hand sides first** and puts them into the left-hand sides together when the always block ends.
  Within one rising edge, every statement sees "the value just before the rising edge"
- `=`: rewrites the left-hand side on the spot. The next statement sees **the value after the rewrite**

A circuit of two D-FFs in a row (D → Q1 → Q2) is built in both styles. Nothing is built, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

Written with `<=`, it becomes two D-FFs in series, as in Fig. 1.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/circuit/02-nonblocking-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two nonblocking stages. Q2 takes the previous Q1
parts:
  D: port 2,5
  CLK: port 2,8
  U1:
    type: ic3
    at: 6,5
    label: D-FF
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 14,5
    label: D-FF
    pins: [D, CLK, Q]
  Q1: port 10,2
  Q2: port 18,5
wires:
  - 2,5 -- U1.D
  - 2,8 -- 6,8 -- U1.CLK
  - 6,8 -- 14,8 -- U2.CLK
  - U1.Q -- 10,5
  - 10,5 -- U2.D
  - 10,5 -- 10,2
  - U2.Q -- 18,5
style:
  pitch: 1.2
```

</details>

Written with `=`, `q2 = q1;` runs right after `q1 = d;`, so `q2` gets the `d` that was just put in, not the old value of `q1`.
`q1` becomes a plain wire, and the only flip-flop left is `q2` (Fig. 2).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/circuit/02-nonblocking-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Two blocking stages. Q1 is a wire, one stage left
parts:
  D: port 2,5
  CLK: port 2,8
  Q1: port 6,2
  U1:
    type: ic3
    at: 10,5
    label: D-FF
    pins: [D, CLK, Q]
  Q2: port 14,5
wires:
  - 2,5 -- 5,5
  - 5,5 -- U1.D
  - 5,5 -- 6,2
  - 2,8 -- 10,8 -- U1.CLK
  - U1.Q -- 14,5
style:
  pitch: 1.2
```

</details>

## Verilog

The `<=` version.

```verilog
module shift_nb (
    input  clk,
    input  d,
    output reg q1,
    output reg q2
);
    always @(posedge clk) begin
        q1 <= d;
        q2 <= q1;
    end
endmodule
```

The `=` version.

```verilog
module shift_bl (
    input  clk,
    input  d,
    output reg q1,
    output reg q2
);
    always @(posedge clk) begin
        q1 = d;
        q2 = q1;
    end
endmodule
```

The only difference between the two is the assignment symbol.

A version that keeps `=` and only reverses the order of the statements is also made. The testbench compares it side by side too.

```verilog
module shift_bl_rev (
    input  clk,
    input  d,
    output reg q1,
    output reg q2
);
    always @(posedge clk) begin
        q2 = q1;
        q1 = d;
    end
endmodule
```

## Run it

```verilog
module tb_nb;
    reg clk;
    reg d;
    wire nb_q1, nb_q2, bl_q1, bl_q2, rv_q1, rv_q2;

    shift_nb      u_nb (.clk(clk), .d(d), .q1(nb_q1), .q2(nb_q2));
    shift_bl      u_bl (.clk(clk), .d(d), .q1(bl_q1), .q2(bl_q2));
    shift_bl_rev  u_rv (.clk(clk), .d(d), .q1(rv_q1), .q2(rv_q2));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    initial begin
        $dumpfile("nb.vcd");
        $dumpvars(0, tb_nb);
        d = 0;
        #8  d = 1;           //  8 us: give a 1 for one clock only
        #10 d = 0;           // 18 us
        #52 $finish;
    end
endmodule
```

The testbench sets D to 1 for one clock only (raised at 8 µs (microseconds), lowered at 18 µs. Only the one rising edge at 15 µs falls inside it).

```bash
# bash on WSL2
verilator --lint-only -Wall shift_nb.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_nb shift_nb.v shift_bl.v shift_bl_rev.v tb_nb.v
./obj_dir/Vtb_nb
```

When the `=` version goes through lint, Verilator stops it.

```bash
# bash on WSL2
verilator --lint-only -Wall shift_bl.v
```

```text
%Warning-BLKSEQ: shift_bl.v:8:12: Blocking assignment '=' in sequential logic process
%Warning-BLKSEQ: shift_bl.v:9:12: Blocking assignment '=' in sequential logic process
%Error: Exiting due to 2 warning(s)
```

BLKSEQ of `-Wall` is the warning "there is an `=` inside an always block driven by the clock". It finds this kind of mistake as soon as it is written.
The `<=` version (`shift_nb.v`) passed with 0 warnings. `shift_bl.v` was also built to get the waveforms. The warning appears with `--lint-only`,
but the build above (`--binary`) does not stop on it.

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/02-nonblocking.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Nonblocking lags one stage, blocking does not
device: generic
time: 10us/div
signals:
  CLK:   edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0
  D:     edges 0s=0 8us=1 18us=0
  NB_Q1: edges 0s=0 15us=1 25us=0
  NB_Q2: edges 0s=0 25us=1 35us=0
  BL_Q1: edges 0s=0 15us=1 25us=0
  BL_Q2: edges 0s=0 15us=1 25us=0
cursors: [20us, 30us]
```

</details>

## Values to check (values obtained by running the simulation)

| Time | What happens |
| --- | --- |
| 15 µs | Q1 becomes 1 with both `<=` and `=`. Q2 of `=` also becomes 1 **at the same 15 µs**. Q2 of `<=` is still 0 |
| 25 µs | Q1 of `<=` goes back to 0 and Q2 becomes 1 (one clock later). Q1 and Q2 of `=` go back to 0 together at 25 µs |
| 35 µs | Q2 of `<=` goes back to 0 |

- At cursor X1 = 20 µs, `<=` shows Q1 = 1, Q2 = 0 and `=` shows Q1 = 1, Q2 = 1. At X2 = 30 µs, `<=` shows Q1 = 0, Q2 = 1 and `=` shows Q1 = 0, Q2 = 0
- The `=` version was meant to have two stages and collapsed into one. Only the Q1 stage delays D by one clock, and Q2 follows D
- Even with `=`, reversing the order of the statements to `q2 = q1; q1 = d;` gave the same waveforms as `<=` (checked by running it).
  With `=` the result depends on the order of the statements. With `<=` swapping the order gives the same result. When several flip-flops are written, not having to care about the order is the advantage of `<=`
- Rule: `<=` in an always block driven by the clock, `=` in an `always @(*)` of a combinational circuit (1-5)

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/02-nonblocking.v` and the testbench in `sim/02-nonblocking-tb.v`. The testbench in the text calls `shift_bl_rev` (the version with the statements reversed), but the text had neither that module nor the build line for it, and as written it did not build (`MODMISSING`). The module and `shift_bl_rev.v` were added to the text to fix this. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`shift_nb.v`) | 0 warnings | 0 warnings | Agrees |
| lint (`shift_bl.v`) | two `BLKSEQ`, lines 8 and 9 | the same two | Agrees |
| Q2 of `<=` | 1 at 25 µs, 0 at 35 µs | Same (matches the `edges` of Fig. 3) | Agrees |
| Q1 and Q2 of `=` | both 1 at 15 µs, 0 at 25 µs | Same | Agrees |
| `=` with the statements reversed | same waveforms as `<=` | rv_q1 at 15 µs and 25 µs, rv_q2 at 25 µs and 35 µs, same as `<=` | Agrees |
| Connections of Fig. 1 and Fig. 2 | `<=` has two D-FF stages, `=` one (Q1 is a wire) | matches the netlist | Agrees |

## Sources

Original work. The definitions of blocking and nonblocking assignment follow the procedural assignment section of IEEE 1364-2005 (Verilog) and
the BLKSEQ section of the warnings in the Verilator manual
([https://verilator.org/guide/latest/warnings.html](https://verilator.org/guide/latest/warnings.html)).
