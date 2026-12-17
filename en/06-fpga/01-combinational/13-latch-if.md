---
book: fpga
chapter: 1
id: 1-13
title: Writing that makes a latch by accident — if without else
tier: 200
source: 自作
board: —
device: SIM
ja: 9019b216e14e519b4e24a40628e633091f46ef62
---

# 1-13 Writing that makes a latch by accident — if without else

If you write `if` in `always @(*)` intending a combinational circuit and forget the `else`, the circuit becomes a part that remembers a value (a latch).
This is why the lint of 0-7 says `LATCH` and why `default` was written in 1-5.
In this exercise the same inputs go into a version that becomes a latch and a version that does not, and the places where the outputs differ are seen in the waveform.
How the synthesis tool counts the latch, and what happens in synthesis for the Tang Nano 9K, are also checked.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- Inside `always @(*)`, **every signal on a left-hand side gets a value whichever path is taken**. This is the condition for a combinational circuit
- With only `if (en) q = d;`, nothing goes into `q` when `en` is 0. By the rules of Verilog, a `reg` that is given no value keeps its previous value.
  Keeping the previous value needs a part that remembers, so the synthesis tool puts in a latch
- A latch passes `d` straight through while `en` is 1 (transparent) and keeps the value at the moment `en` becomes 0. The D flip-flop of 2-1
  takes in its input only at the moment of the rising clock edge, so it is a different part
- Used in a synchronous circuit, a latch makes timing analysis hard, and in FPGAs it often cannot be made or is hard to make. **Treat an unintended latch as a mistake**
- There are two fixes. Write the `else`, or put a default value before the `if` (`good.v` of 0-7). Either way the value is decided on every path
- Even with an `else`, if **another output is forgotten in one branch**, that output alone becomes a latch (`latch_two` below)

## Logic diagram

Fig. 1 is one bit. The top is the synthesis result of the version that becomes a latch (`latch_bad`), the bottom of the version that puts 0 in the `else` (`latch_fix`).
`latch_fix` is the same as `q = en ? d : 0` and becomes one AND.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/13-latch-if.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 No else, a latch (top). Else with 0, an AND (bottom)
parts:
  d: port 2,3
  en: port 2,6
  U1:
    type: ic3
    at: 8,3
    label: D-latch
    pins: [D, EN, Q]
  q_bad: port 12,3
  A1: and 8,8
  q_fix: port 12,8
wires:
  - 2,3 -- 4,3
  - 4,3 -- U1.D
  - 2,6 -- 5,6
  - 5,6 -- 8,6 -- U1.EN
  - 4,3 |- A1.a
  - 5,6 |- A1.b
  - U1.Q -- 12,3
  - A1.out -- 12,8
style:
  pitch: 1.2
```

</details>

- U1 passes `d` while `en` is 1 and keeps outputting the remembered value while it is 0. Even if `d` changes, `q_bad` does not change while `en` is 0
- A1 outputs 0 regardless of `d` when `en` is 0. Nothing is remembered, so the output is decided by the present inputs alone
- In the 4-bit circuit four of these pairs sit side by side (the synthesis result also has 4 of each; table below)

## Verilog

```verilog
// latch_bad.v  if without else. While en is 0, q remembers the previous value (becomes a latch)
module latch_bad (
    input  wire       en,
    input  wire [3:0] d,
    output reg  [3:0] q
);
    always @(*) begin
        if (en) q = d;
    end
endmodule
```

```verilog
// latch_fix.v  else puts in 0. q is decided on every path, so it becomes a combinational circuit (AND)
module latch_fix (
    input  wire       en,
    input  wire [3:0] d,
    output reg  [3:0] q
);
    always @(*) begin
        if (en) q = d;
        else    q = 4'd0;
    end
endmodule
```

An example that has an `else` but forgets `b` in one branch.

```verilog
// latch_two.v  has an else, but b is forgotten on the else side (only b becomes a latch)
module latch_two (
    input  wire       sel,
    input  wire [3:0] x,
    input  wire [3:0] y,
    output reg  [3:0] a,
    output reg  [3:0] b
);
    always @(*) begin
        if (sel) begin
            a = x;
            b = y;
        end else begin
            a = y;
        end
    end
endmodule
```

The box that puts the two side by side, `latch_cmp`, feeds the same `en` and `d` to `latch_bad` and `latch_fix` and outputs them on `q_bad` and `q_fix`
(the full text is in `sim/13-latch-if.v`).

## Testbench

A latch remembers "the previous value", so the order in which the inputs change decides the result. A Verilog testbench, which can describe the flow of time (3-6),
changes `en` and `d` 8 times, once every 1 ms. The outputs are read in the middle of each step (0.5 ms later).

```verilog
// tb_latch_cmp.v  changes en and d every 1 ms and prints q_bad and q_fix side by side (excerpt)
    reg [7:0] steps [0:7];   // {en, 3'b0, d}
    initial begin
        steps[0] = 8'h13; steps[1] = 8'h15; steps[2] = 8'h05; steps[3] = 8'h09;
        steps[4] = 8'h19; steps[5] = 8'h1c; steps[6] = 8'h02; steps[7] = 8'h07;
        $display("# t_ms en d q_bad q_fix");
        for (i = 0; i < 8; i = i + 1) begin
            en = steps[i][4];
            d  = steps[i][3:0];
            #0.5;
            $display("%0d %b %h %h %h", i, en, d, q_bad, q_fix);
            #0.5;
        end
        $finish;
    end
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module latch_bad latch_bad.v
verilator --lint-only -Wall --top-module latch_two latch_two.v
verilator --lint-only -Wall --top-module latch_fix latch_fix.v
iverilog -g2005 -o latch.vvp latch_cmp.v latch_bad.v latch_fix.v tb_latch_cmp.v
vvp -n latch.vvp
```

The lint gave one `LATCH` each for `latch_bad` and `latch_two`, with exit code 1. `latch_fix` passed with no warnings.

```text
%Warning-LATCH: latch_bad.v:7:5: Latch inferred for signal 'q' (not all control paths of combinational always assign a value)
%Warning-LATCH: latch_two.v:9:5: Latch inferred for signal 'b' (not all control paths of combinational always assign a value)
```

For `latch_two` only `b` was named; `a`, written in both branches, does not become a latch. The result of the run is as follows.

```text
# t_ms en d q_bad q_fix
0 1 3 3 3
1 1 5 5 5
2 0 5 5 0
3 0 9 5 0
4 1 9 9 9
5 1 c c c
6 0 2 c 0
7 0 7 c 0
```

## Simulated waveforms

This exercise is not built, so no instrument is used. Fig. 2 draws the result of the run in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with one step taken as 1 ms. Cursors X1 and X2 are at 2.5 ms and 3.5 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/13-latch-if.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 While en is 0, q_bad stays 5, q_fix is 0
device: generic
window: 8ms
axis: ms
signals:
  en: pattern 11001100 bit 1ms
  d0: pattern 11111001 bit 1ms
  d1: pattern 10000011 bit 1ms
  d2: pattern 01100101 bit 1ms
  d3: pattern 00011100 bit 1ms
  qb0: pattern 11111000 bit 1ms
  qb1: pattern 10000000 bit 1ms
  qb2: pattern 01110111 bit 1ms
  qb3: pattern 00001111 bit 1ms
  qf0: pattern 11001000 bit 1ms
  qf1: pattern 10000000 bit 1ms
  qf2: pattern 01000100 bit 1ms
  qf3: pattern 00001100 bit 1ms
buses:
  d: d3..d0 hex
  q_bad: qb3..qb0 hex
  q_fix: qf3..qf0 hex
cursors: [2.5ms, 3.5ms]
```

</details>

## Values to check (results of the run)

| Time | en | d | q_bad | q_fix | How to read it |
| --- | --- | --- | --- | --- | --- |
| 0–1 ms | 1 | 0x3 | 0x3 | 0x3 | while en is 1, both output d as it is |
| 1–2 ms | 1 | 0x5 | 0x5 | 0x5 | (same) |
| 2–3 ms (X1) | 0 | 0x5 | 0x5 | 0x0 | en became 0. q_bad remembers 5, q_fix is 0 |
| 3–4 ms (X2) | 0 | 0x9 | 0x5 | 0x0 | **even though d changed to 9, q_bad stays 5** |
| 4–6 ms | 1 | 0x9, 0xC | 0x9, 0xC | 0x9, 0xC | when en returns to 1, d passes through again |
| 6–8 ms | 0 | 0x2, 0x7 | 0xC | 0x0 | q_bad remembers the C from just before en became 0 |

- Between X1 and X2, `d` changed from 0x5 to 0x9. `q_fix` is 0x0 at both, and `q_bad` is 0x5 at both.
  `q_bad` is not decided by the present inputs (`en` = 0, `d` = 9) alone. This is what "not a combinational circuit" means
- Run through the synthesis tool, the difference in counting is clear (the statistics of `synth` in `yosys`)

| Circuit | Synthesis result | How to read it |
| --- | --- | --- |
| `latch_bad` | 4 `$_DLATCH_P_` | 4 bits of latches that are transparent when en is 1 |
| `latch_two` | 4 `$_DLATCH_P_` + 4 `$_MUX_` | the 4 bits of `b` are latches, `a` is a multiplexer chosen by sel |
| `latch_fix` | 4 `$_AND_` | 4 of the ANDs at the bottom of Fig. 1 |

- `synth_gowin` for the Tang Nano 9K (Yosys 0.70+16) turned `latch_bad` into 4 latch cells, `DL`, and finished without an error.
  `latch_fix` is 4 LUT2s. **Passing synthesis does not mean there is no latch.** What the maker's tool (Gowin EDA) does was not checked
- The latch warning appears in 2 places: the lint (`LATCH`) and the synthesis log (`Latch inferred for signal`).
  The lint tells you earliest, so as in 0-7, get to 0 warnings with `-Wall` before going on

## On an FPGA

There is one case where the simulation and the real chip disagree: **when `d` changes at the same moment as `en` falls**.
`latch_bad` was put on the Tang Nano 20K, `en` and `d` were changed on the same clock, and the 4 bits were recorded clock by clock (2026-12-17).

| | Value left in `q_bad` when `en` goes 1 → 0 and `d` goes 0x2 → 0xC |
| --- | --- |
| Simulation | The old value (0x2) |
| Tang Nano 20K | The new value (0xC) |

`en` and `d` travel over different wires, so they do not reach the latch at the same time. If the 0 of `en` arrives late, the new value of `d` gets through in the meantime.
Which one arrives first depends on place and route, and nothing in the Verilog text says so. For a flip-flop, the tools check this timing and tell you (9-1).
When `d` was kept still only at the moment of closing, the chip and the simulation agreed on every clock.

## Verification by simulation

The tools are Icarus Verilog 12.0, Verilator 5.042 and Yosys 0.70+16. The circuit is in `sim/13-latch-if.v` (4 modules),
and the testbench in `sim/13-latch-if-tb.v`. The modules are side by side in one sim file, so the lint was run per module with `-Wno-DECLFILENAME` added.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`latch_bad`, `latch_two`) | one `LATCH` each (`q`, `b`) | the same. Exit code 1 | Agrees |
| lint (`latch_fix`) | no warnings | no warnings | Agrees |
| 8 steps of the run (`vvp`) | the table in the text | the same | Agrees |
| the same testbench on Verilator | the table in the text | built with `--binary --timing`, the same 8 lines | Agrees |
| statistics of `synth` | 4 / 4 + 4 / 4 | 4 `$_DLATCH_P_`, 4 `$_DLATCH_P_` + 4 `$_MUX_`, 4 `$_AND_` | Agrees |
| `synth_gowin` | 4 `DL` for `latch_bad`, 4 LUT2s for `latch_fix` | 4 DL (5 IBUF, 4 OBUF), 4 LUT2s (5 IBUF, 4 OBUF) | Agrees |
| pattern of Fig. 2 | en, d, q_bad, q_fix | matches the sequence made from the run | Agrees |

To run the same testbench on Verilator, `-Wno-LATCH` was added so that it does not stop at the `LATCH` of `latch_bad` (the latch is made on purpose).

## Sources

Original work. The warning names and meanings follow "Errors and Warnings" in the [Verilator manual](https://veripool.org/guide/latest/).

See also: [Latch (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%83%A9%E3%83%83%E3%83%81%E5%9B%9E%E8%B7%AF)
