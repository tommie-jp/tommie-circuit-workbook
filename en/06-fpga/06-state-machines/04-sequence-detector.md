---
book: fpga
chapter: 6
id: 6-4
title: Sequence detection — finding 1011 (Moore and Mealy)
tier: 100
source: 自作
board: —
device: WEB
ja: 42eeb5887c8ce081feec4e80626a0924a97cf82a
---

# 6-4 Sequence detection — finding 1011 (Moore and Mealy)

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs on soft-fpga in the browser, so there is nothing to build.

Build a circuit that finds "the sequence 1011 has arrived" in a signal that comes in one bit at a time.
It is a standard state machine (FSM) exercise, used to look for the sync marker (preamble) of a communication link.

The method is the same as in 6-1: the state remembers "the sequence so far".
What is new is that the output is written in two ways and the two are compared.

| Type | What decides the output | Clock on which the output appears |
| --- | --- | --- |
| Moore machine | the present state only | the clock after the 4th bit is taken in |
| Mealy machine | the present state and the present input | the very clock on which the 4th bit arrives |

The traffic light of 6-1 (`traffic_fsm2`) was a Moore machine: the lamps depend on the state only.
In a Mealy machine, when the input changes, the output also changes within the same clock. In exchange, it needs one state fewer.

## What the states mean

In both types, a state stands for "the part of the latest inputs that can still serve as the start of 1011".
For example, after `10`, a `1` gives `101`. A `0` leaves nothing usable as a start, so the machine goes back to the beginning.

| State | Meaning (end of the latest inputs) | Moore | Mealy |
| --- | --- | --- | --- |
| S0 | no clue | yes | yes |
| S1 | `1` | yes | yes |
| S2 | `10` | yes | yes |
| S3 | `101` | yes | yes |
| S4 | `1011` (detected) | yes | **no** |

The Mealy machine puts the output on the transition that sees `1` in S3, so it has no "detected" state.

## State diagram

The Moore machine. The output `detect` belongs to the state.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/04-sequence-detector-1.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 Moore machine. detect = 1 on entering S4

[*] --> S0 : reset
S0 : detect = 0
S1 : detect = 0
S2 : detect = 0
S3 : detect = 0
S4 : detect = 1
S0 --> S0 : 0
S0 --> S1 : 1
S1 --> S1 : 1
S1 --> S2 : 0
S2 --> S0 : 0
S2 --> S3 : 1
S3 --> S2 : 0
S3 --> S4 : 1
S4 --> S1 : 1
S4 --> S2 : 0
@enduml
```

</details>

The Mealy machine. The output belongs to the transition arrow (in the order input / output).

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/04-sequence-detector-2.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 2 Mealy machine. detect = 1 only on the arrow where 1 arrives in S3

[*] --> S0 : reset
S0 --> S0 : 0 / 0
S0 --> S1 : 1 / 0
S1 --> S1 : 1 / 0
S1 --> S2 : 0 / 0
S2 --> S0 : 0 / 0
S2 --> S3 : 1 / 0
S3 --> S2 : 0 / 0
S3 --> S1 : 1 / 1
@enduml
```

</details>

- The key point is that the next state right after a detection is not S0. The last `1` of `1011` can also be the start of the next `1011`.
  Going back to S0 misses the second one in `1011011`
- S4 → S1 in Fig. 1 is because `10111` ends in `1`. S4 → S2 is because `10110` ends in `10`. In both cases the machine remembers as much as can start the next detection

## Verilog

The Moore machine, written in the three parts of 6-1 (the state register, the next-state `case`, and the output).

```verilog
// Detects the sequence 1011 (Moore machine). The output depends on the state only.
// The last 1 is reused as the first 1 of the next detection (overlaps allowed)
module seq_moore (
    input        clk,
    input        rst,
    input        din,
    output       detect,
    output [2:0] state
);
    localparam [2:0] S0 = 3'd0,   // no clue
                     S1 = 3'd1,   // latest bit is 1
                     S2 = 3'd2,   // latest bits are 10
                     S3 = 3'd3,   // latest bits are 101
                     S4 = 3'd4;   // latest bits are 1011 (detected)

    reg [2:0] st;
    reg [2:0] next;

    always @(posedge clk)
        if (rst) st <= S0;
        else     st <= next;

    always @(*) begin
        next = st;
        case (st)
            S0:      next = din ? S1 : S0;
            S1:      next = din ? S1 : S2;
            S2:      next = din ? S3 : S0;
            S3:      next = din ? S4 : S2;
            S4:      next = din ? S1 : S2;
            default: next = S0;
        endcase
    end

    assign detect = (st == S4);
    assign state  = st;
endmodule
```

The Mealy machine. The output line reads not only `st` but also `din`.

```verilog
// Detects the sequence 1011 (Mealy machine). The output depends on the state and the present input.
// detect goes to 1 on the very clock the 4th bit arrives
module seq_mealy (
    input        clk,
    input        rst,
    input        din,
    output       detect,
    output [1:0] state
);
    localparam [1:0] S0 = 2'd0,   // no clue
                     S1 = 2'd1,   // latest bit is 1
                     S2 = 2'd2,   // latest bits are 10
                     S3 = 2'd3;   // latest bits are 101

    reg [1:0] st;
    reg [1:0] next;

    always @(posedge clk)
        if (rst) st <= S0;
        else     st <= next;

    always @(*) begin
        next = st;
        case (st)
            S0:      next = din ? S1 : S0;
            S1:      next = din ? S1 : S2;
            S2:      next = din ? S3 : S0;
            S3:      next = din ? S1 : S2;   // 1 completes 1011. The last 1 starts the next one
            default: next = S0;
        endcase
    end

    assign detect = (st == S3) && din;
    assign state  = st;
endmodule
```

- The next-state `case` has the same form in the Moore and the Mealy machine. Only the last line, `assign detect`, differs
- The Mealy `detect` is connected to `din` through combinational logic only. If `din` changes independently of the clock,
  `detect` shows glitches. Feed in a signal synchronized to the clock, or take `detect` into one more flip-flop stage; then it has the same one-clock delay as the Moore machine
- Both put `next = st;` first to avoid a latch (6-1)

Verilator lint passes both without warnings (`verilator --lint-only -Wall seq_moore.v`, `seq_mealy.v`, checked).

## Test — comparing with a reference

The reference keeps the latest 4 bits in a shift register and checks whether they equal `1011`. Feed in 100,000 random bits and compare both types with it.
Two relations are expected.

- The Mealy `detect` equals the reference on the clock where the 4th bit goes in
- The Moore `detect` equals that delayed by one clock

```verilog
// Compares the Moore and Mealy machines, with the same 100,000 input bits, against a reference that looks at the latest 4 bits
module tb_seq;
    reg clk;
    reg rst;
    reg din;
    wire moore, mealy;
    wire [2:0] ms;
    wire [1:0] ys;

    seq_moore u_moore (.clk(clk), .rst(rst), .din(din), .detect(moore), .state(ms));
    seq_mealy u_mealy (.clk(clk), .rst(rst), .din(din), .detect(mealy), .state(ys));

    initial clk = 1'b0;
    always #5 clk = ~clk;

    reg [3:0] hist;          // latest 4 bits (the present din is the LSB)
    reg       ref_mealy;     // reference: did the 4th bit arrive on this clock
    reg       ref_moore;     // reference: the same, delayed by one clock
    integer   cyc, bad_mealy, bad_moore, n_mealy, n_moore;

    initial begin
        rst = 1'b1; din = 1'b0; hist = 4'b0; ref_moore = 1'b0;
        cyc = 0; bad_mealy = 0; bad_moore = 0; n_mealy = 0; n_moore = 0;
        repeat (2) @(posedge clk);
        #1 rst = 1'b0;
        repeat (100000) begin
            din = ($random & 1) != 0;
            hist = {hist[2:0], din};
            ref_mealy = (hist == 4'b1011);
            #2;   // wait for the combinational outputs to settle
            if (mealy !== ref_mealy) bad_mealy = bad_mealy + 1;
            if (moore !== ref_moore) bad_moore = bad_moore + 1;
            if (mealy) n_mealy = n_mealy + 1;
            if (moore) n_moore = n_moore + 1;
            @(posedge clk);
            #1;
            ref_moore = ref_mealy;
            cyc = cyc + 1;
        end
        $display("bits %0d, mealy detections %0d, moore detections %0d", cyc, n_mealy, n_moore);
        $display("mismatch vs reference: mealy %0d, moore %0d", bad_mealy, bad_moore);
        if (bad_mealy == 0 && bad_moore == 0) $display("PASS"); else $display("FAIL");
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_seq tb_seq.v seq_moore.v seq_mealy.v
./obj_dir/Vtb_seq
```

```text
bits 100000, mealy detections 6304, moore detections 6304
mismatch vs reference: mealy 0, moore 0
PASS
```

Over 100,000 bits, neither type disagreed with the reference on any clock (run with Verilator 5.042).
There were 6304 detections, close to 1/16 of 100,000 bits (6250). Overlapping detections are counted too.

## Viewing it on soft-fpga in the browser

Following the procedure of 4-3, replace `counter.v` of soft-fpga's `01-counter` with the code below.
The 8-bit output width and the names `clk`, `rst`, `count` stay the same, so the harness and the screen work as they are.
A fixed 16-bit sequence goes in one bit per clock, and the outputs of the two detectors are laid out in `count`.

```verilog
// Replacement for soft-fpga's 01-counter. The ports are the same as the original counter (clk, rst, count[7:0]).
// Feeds a fixed 16-bit sequence one bit per clock and lays out the Moore and Mealy outputs in count
module counter (
    input        clk,
    input        rst,
    output [7:0] count
);
    // in time order 0,1,0,1,1,0,1,1,0,0,1,1,0,1,0,0 (LSB first)
    localparam [15:0] PAT = 16'b0010_1100_1101_1010;

    reg  [3:0] phase;
    wire       din = PAT[phase];
    wire       moore;
    wire       mealy;
    wire [2:0] mstate;
    wire [1:0] ystate;

    always @(posedge clk)
        if (rst) phase <= 4'd0;
        else     phase <= phase + 4'd1;

    seq_moore u_moore (.clk(clk), .rst(rst), .din(din), .detect(moore), .state(mstate));
    seq_mealy u_mealy (.clk(clk), .rst(rst), .din(din), .detect(mealy), .state(ystate));

    // b0 = din, b1 = Mealy, b2 = Moore, b5:b3 = Moore state, b7:b6 = Mealy state
    assign count = {ystate, mstate, moore, mealy, din};
endmodule
```

- The input sequence `PAT` is `0101 1011 0011 0100` (in time order, left to right) and contains `1011` twice. The first and the second share the last `1` (`1011011`)
- On the screen, lane `b0` is the input `din`, `b1` is Mealy, `b2` is Moore, `b5`–`b3` is the Moore state and `b7`–`b6` is the Mealy state
- Put `seq_moore.v` and `seq_mealy.v` in `verilog/` as well. The `verilator --cc` line in soft-fpga's `scripts/build-wasm.sh`
  names only `counter.v`, so add these two to it (the same goes for `SOURCES` in the CMake build on the PC)

Verilator lint passes without warnings (`verilator --lint-only -Wall --top-module counter counter.v seq_moore.v seq_mealy.v`, checked).
For the simulation on the PC, `examples/01-counter` was copied to another place and the two `.v` files were added to `SOURCES` in `CMakeLists.txt`.

```text
OK: 100 cycles, last count=219
```

219 is `11 011 0 1 1` in binary. It is the value at clock 100 (the 4th of the 16 clocks, the same position as 4 ms in Fig. 3) and reads as
`din` = 1, Mealy = 1, Moore = 0, Moore state = 3 (S3), Mealy state = 3 (S3).
The browser build (it needs emsdk) and the screen display were not checked in this exercise.

## Simulated waveforms

`tb_counter.v` ran `counter` for 24 clocks and printed the values on each clock. The figure uses a nominal scale of 1 ms per clock.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/04-sequence-detector.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Mealy fires on the 4th bit, Moore one clock later
device: generic
window: 24ms
signals:
  CLK: clock 1kHz
  DIN: edges 0s=0 1ms=1 2ms=0 3ms=1 5ms=0 6ms=1 8ms=0 10ms=1 12ms=0 13ms=1 14ms=0 17ms=1 18ms=0 19ms=1 21ms=0 22ms=1
  MEALY: edges 0s=0 4ms=1 5ms=0 7ms=1 8ms=0 20ms=1 21ms=0 23ms=1
  MOORE: edges 0s=0 5ms=1 6ms=0 8ms=1 9ms=0 21ms=1 22ms=0
  Q2: edges 0s=0 5ms=1 6ms=0 8ms=1 9ms=0 21ms=1 22ms=0
  Q1: edges 0s=0 3ms=1 5ms=0 6ms=1 8ms=0 9ms=1 10ms=0 13ms=1 16ms=0 19ms=1 21ms=0 22ms=1
  Q0: edges 0s=0 2ms=1 3ms=0 4ms=1 5ms=0 7ms=1 8ms=0 11ms=1 13ms=0 14ms=1 15ms=0 18ms=1 19ms=0 20ms=1 21ms=0 23ms=1
buses:
  Moore_state: Q2 Q1 Q0 dec
cursors: [4.5ms, 5.5ms]
trigger: CLK rising at 0s
```

</details>

- X1 (4.5 ms) is the clock where the 4th bit (the last `1` of `1011`) goes in. `MEALY` is 1 and the Moore state is S3 (3). `MOORE` is still 0
- X2 (5.5 ms) is one clock later. The Moore machine has entered S4 (4) and `MOORE` is 1. ΔX (delta X) = 1 ms (= 1 clock)
- 7 ms is the second detection, which uses the last `1` of the first one (4 ms) as its start. The Moore machine goes from S4 at 5 ms with `0` to S2 (6 ms), with `1` to S3 (7 ms) and with `1` to S4 (8 ms).
  The Mealy machine sees `1` in S3 at 7 ms and goes to 1 on the spot

## Values to check

Values obtained by actually running it in Verilator (5.042) on a PC.

| Measure | Value |
| --- | --- |
| lint (`-Wall`) | 0 warnings for all three |
| 100,000-bit test | 0 mismatches with the reference for both Mealy and Moore. 6304 detections each |
| Clocks of the Mealy detections (Fig. 3) | 4, 7, 20, 23 ms (the clock where the 4th bit goes in) |
| Clocks of the Moore detections (Fig. 3) | 5, 8, 21 ms (one clock after Mealy) |
| Number of states | Moore 5, Mealy 4 (state registers of 3 bits and 2 bits) |
| soft-fpga PC simulation (after 100 clocks) | `last count=219` |

## Verification by simulation (including items out of scope)

The text's `seq_moore.v`, `seq_mealy.v`, the test `tb_seq` and the soft-fpga `counter.v` were extracted and rerun with Verilator 5.042 and Icarus Verilog 12.0.
The originals are `sim/04-sequence-detector-moore.v`, `-mealy.v`, `-tb.v` and `-counter.v`.
The text has no test for the 24-clock waveform and the value after 100 clocks of `counter.v`, so they were read with
`sim/04-sequence-detector-counter-tb.v`, written as the text describes (it holds reset for one clock and then runs).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | no warnings for all three | 0 warnings (`seq_moore`, `seq_mealy`, `counter`) | Agrees |
| 100,000-bit test | 6304 detections each, 0 mismatches with the reference, `PASS` | 6304 each, 0, `PASS` | Agrees |
| Clocks of the Mealy detections (24 clocks) | 4, 7, 20, 23 | 4, 7, 20, 23 | Agrees |
| Clocks of the Moore detections | 5, 8, 21 (one clock after Mealy) | 5, 8, 21 | Agrees |
| Number of states | Moore 5, Mealy 4 | `seq_moore` has S0–S4, `seq_mealy` has S0–S3 | Agrees |
| `count` after 100 clocks | 219 (`din`=1, Mealy 1, Moore 0, Moore S3, Mealy S3) | 219, and each bit reads the same | Agrees |

Not verified:

- The display on soft-fpga in the browser (it needs emsdk and the soft-fpga harness). The text also says this part was not checked
- The `OK: 100 cycles` line of the soft-fpga PC simulation itself (the harness is not at hand). The value was checked by the test above

## Sources

Original work. The distinction between Moore and Mealy machines, and building a sequence detector that allows overlaps, are standard exercises in digital circuit textbooks.
The waveform comes from the output of `tb_counter.v`. The code replaces `examples/01-counter` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga).
