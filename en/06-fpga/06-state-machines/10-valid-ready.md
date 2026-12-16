---
book: fpga
chapter: 6
id: 6-10
title: Handing data over with valid and ready
tier: 200
source: 自作
board: —
device: SIM
ja: 07fc1990acaaf982d620a3e66ec66ce762e43f19
---

# 6-10 Handing data over with valid and ready

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs only in a simulation on a PC, so there is nothing to build.

When two parts of a circuit hand data over one word at a time, neither the sender nor the receiver can always act.
The sender may have no data yet, and the receiver may still be busy with the previous word.
So two signals tell each other "I can hand over" and "I can take".

| Signal | Direction | Meaning |
| --- | --- | --- |
| `valid` | sender → receiver | the word on `data` now is real |
| `ready` | receiver → sender | it can take a word on this clock |
| `data` | sender → receiver | the word handed over |

**One word passes on a rising clock edge where `valid` and `ready` are both 1.** If either is 0, nothing passes and they try again on the next clock.
This form is the basic rule of many buses, such as Arm's AMBA AXI, and the same form is used to hand characters to the UART transmitter (7-1) and to connect FIFOs (10-3, 7-10).

There are three rules:

1. Once the sender sets `valid` to 1, it does not lower `valid` and does not change `data` until the word has been handed over
2. The sender must not wait for `ready` before putting out `valid` (do not make `valid` from `ready`). If each side waits for the other, they stop, and a loop of combinational logic forms as well
3. The receiver may make `ready` from `valid`. But once it sets `ready` to 1, it must take the word on that clock

This exercise puts **a one-stage register** (a pipeline stage) between the sender and the receiver. To the sender the stage is a receiver, and to what follows it is a sender: it is a small state machine that keeps both sets of rules at once. It is written in three ways, and how fast data flows through each is compared.

## The three stages

| Stage | How `in_ready` is made | Speed (when neither side stalls) | Weakness |
| --- | --- | --- | --- |
| `pipe_half` | 1 when empty (`!full`) | 1 word every 2 clocks | slow |
| `pipe_full` | 1 when empty or handing over now (`!full \|\| out_ready`) | 1 word per clock | combinational path from `out_ready` to `in_ready` |
| `pipe_skid` | 1 when the spare register is empty (`!sv`) | 1 word per clock | twice the registers |

When dozens of `pipe_full` stages are chained, the `ready` at the very end passes through every stage as combinational logic and reaches the very front. The path within one clock gets long, and the clock cannot be raised (9-3, 9-10).
`pipe_skid` (a skid buffer) makes `in_ready` from register outputs only, so this path is cut at each stage. In exchange, it learns one clock late that what follows has stalled, and it parks the word that came in that clock in a spare register.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/10-valid-ready.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 The 3 states of pipe_skid. in_ready = 0 only while the spare is full

[*] --> Empty : reset
Empty : out_valid = 0
Empty : in_ready = 1
Main : out_valid = 1
Main : in_ready = 1
MainAndSpare : out_valid = 1
MainAndSpare : in_ready = 0
Empty --> Main : took
Main --> Main : took and handed over
Main --> Empty : handed over, took nothing
Main --> MainAndSpare : took, could not hand over
MainAndSpare --> Main : handed over (spare to main)
@enduml
```

</details>

The state register is 2 bits: `mv`, "the main register is full", and `sv`, "the spare is full". `mv` = 0 with `sv` = 1 does not occur. The arrows back to the same state on clocks where nothing happens are left out.

## Verilog

The three stages are in `sim/10-valid-ready.v`. All three have the same ports; `in_` is the receiving side and `out_` the handing-over side. Only `pipe_skid` is shown here.

```verilog
// (3) Skid buffer: holds one spare register and drives in_ready from a flip-flop. One word per clock
module pipe_skid #(parameter W = 8) (
    input              clk, rst,
    input              in_valid,
    output             in_ready,
    input      [W-1:0] in_data,
    output             out_valid,
    input              out_ready,
    output     [W-1:0] out_data
);
    reg         mv, sv;                              // whether the main register and the spare register are full
    reg [W-1:0] md, sd;
    assign in_ready  = !sv;                          // take if the spare is empty (decided by register outputs only)
    assign out_valid = mv;
    assign out_data  = md;
    always @(posedge clk)
        if (rst) begin
            mv <= 1'b0;
            sv <= 1'b0;
        end else if (!mv || out_ready) begin         // the main register is empty, or it hands over
            if (sv) begin
                md <= sd;  mv <= 1'b1;  sv <= 1'b0;  // the spare goes out first
            end else begin
                md <= in_data;  mv <= in_valid;
            end
        end else if (in_valid && in_ready) begin     // what follows has stalled: park the incoming word in the spare
            sd <= in_data;  sv <= 1'b1;
        end
endmodule
```

- If the spare is full on a clock where the main register empties, the spare moves to the main register first. At that time `in_ready` is 0, so nothing comes in at the entrance. The order of the words is not swapped
- A word that comes in at the entrance on a clock where what follows has stalled (`mv` = 1, `out_ready` = 0) goes into the spare. Once the spare is full, `in_ready` is 0 from the next clock
- `pipe_half` is a stage with only a 1-bit `full`. While it is full, `in_ready` = 0, and it empties on the clock it hands over. It goes between full and empty one clock each, so it passes 1 word every 2 clocks

## Test — watching the rules and counting the speed

The test `sim/10-valid-ready-tb.v` connects the same sender and receiver to each of the three stages and runs each for 100,000 clocks with the same random stalls.

- The sender sends 0, 1, 2 and so on. It puts out `valid` at a rate chosen at random, and once it does, it does not lower it until the word is handed over (rule 1)
- The receiver puts out `ready` on each clock at a chosen rate
- The watcher, at the stage output, counts (a) `out_valid` falling or `out_data` changing although `out_valid` = 1 and `out_ready` = 0 on the previous clock, and (b) received words not in the order 0, 1, 2 and so on (missing or duplicated)
- To check that the watcher works, a broken stage that overwrites even when full (`pipe_bad`) goes through the same test

```bash
# bash on WSL2
iverilog -g2012 -o tb sim/10-valid-ready.v sim/10-valid-ready-tb.v && vvp -n tb
```

```text
valid 100% ready 100%: words/clock half 0.499 full 0.999 skid 0.999, errors 0 0 0
valid 100% ready 50%: words/clock half 0.334 full 0.502 skid 0.502, errors 0 0 0
valid 50% ready 100%: words/clock half 0.400 full 0.500 skid 0.500, errors 0 0 0
valid 70% ready 70%: words/clock half 0.395 full 0.567 skid 0.588, errors 0 0 0
broken stage (valid 70% ready 70%): errors 58583
PASS
```

- When neither side stalls, `pipe_half` passes 0.499 words/clock (1 word every 2 clocks) and the other two 0.999 words/clock. They fall short of 1 because the stage is empty on the first clock after the reset
- When one side works only 50 % of the time, `pipe_full` and `pipe_skid` keep up with the 50 % of the slower side. `pipe_half` is slower than that
- When both sides stall at random at 70 %, `pipe_skid`, which can hold 2 words, is the fastest at 0.588. The spare absorbs the unevenness of the stalls
- Rule violations and out-of-order words are 0 for all three stages. The broken stage gives 58 583, so the watcher works

## Simulated waveforms

The sender always has `valid` = 1, and the receiver lowers `ready` on clocks 5–6 and on clock 11. Both sides of `pipe_skid` were printed with `sim/10-valid-ready-wave-tb.v`. The scale takes one clock as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/10-valid-ready.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 On a stall, one word to the spare, in_ready late
device: generic
window: 20ms
signals:
  CLK: clock 1kHz
  IN_VALID: high
  IN_READY: edges 0s=1 6ms=0 8ms=1 12ms=0 13ms=1
  ID: counter bits 5 on CLK rising sequence 0 1 2 3 4 5 6 6 6 7 8 9 10 10 11 12 13 14 15 16
  SKID: edges 0s=0 6ms=1 8ms=0 12ms=1 13ms=0
  OUT_VALID: edges 0s=0 1ms=1
  OUT_READY: edges 0s=1 5ms=0 7ms=1 11ms=0 12ms=1
  OD: counter bits 4 on CLK rising sequence 0 0 1 2 3 4 4 4 5 6 7 8 8 9 10 11 12 13 14 15
buses:
  IN_DATA: ID4..ID0 dec
  OUT_DATA: OD3..OD0 dec
cursors: [5.5ms, 6.5ms]
trigger: CLK rising at 0s
```

</details>

- X1 (5.5 ms) is the first clock on which the receiver stalls. The 4 on `OUT_DATA` does not pass, but `IN_READY` is still 1, so the stage takes the 5 at the entrance and puts it in the spare (`SKID` becomes 1 on the next clock)
- At X2 (6.5 ms), `IN_READY` becomes 0. The sender keeps 6 on the bus and waits until it is taken at 8 ms (rule 1). ΔX = 1 ms is the delay until the entrance learns that what follows has stalled
- When the receiver comes back at 7 ms, the 4 passes, and at 8 ms the 5 in the spare moves to the main register and passes. The words come out in order from 0 with none missing
- At 0 ms nothing is on `OUT_DATA` yet (`out_valid` = 0), so it is drawn as 0

## Values to check

Values obtained by actually running Icarus Verilog (12.0), Verilator (5.042) and yosys (0.70+16) on a PC.

| What to look at | `pipe_half` | `pipe_full` | `pipe_skid` |
| --- | --- | --- | --- |
| words/clock when neither side stalls | 0.499 | 0.999 | 0.999 |
| words/clock when both sides are at 70 % | 0.395 | 0.567 | 0.588 |
| rule violations, missing and duplicated words (400,000 clocks) | 0 | 0 | 0 |
| is `in_ready` decided combinationally from `out_ready` | no | yes | no |
| FF / LUT of `synth_gowin` (W = 8) | 9 / 3 | 9 / 4 | 18 / 16 |

FF is the total of DFFE, DFFR and DFFRE, and LUT the total of LUT1–LUT4 (`pipe_skid` also has one MUX2_LUT5).

## Verification by simulation

`pipe_skid` in the text is a copy of `sim/10-valid-ready.v`, and the test and Fig. 2 are the outputs of running `sim/10-valid-ready-tb.v` and `sim/10-valid-ready-wave-tb.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall`) | no warnings | 0 for all three stages | Agrees |
| test (Icarus Verilog 12.0) | the 6 lines of the text | the same 6 lines | Agrees |
| the same test (Verilator 5.042, `--binary --timing`) | `PASS`, 0.499, 0.999, 0.999 with both sides at 100 % | `PASS`, the same three. The `$random` sequence differs, so the 70 % line is 0.395, 0.569, 0.590 | Agrees |
| the 20 clocks of Fig. 2 | values of the lanes and the 2 buses | the same on every clock | Agrees |
| FF / LUT (`yosys -p "read_verilog 10-valid-ready.v; synth_gowin -top pipe_skid; stat"` and the other two) | as in the table | the same | Agrees |

Fmax (how high the clock can go) is not given, because no place-and-route tool (nextpnr or Gowin EDA) is at hand.
The long path of `pipe_full` can be measured by chaining stages and placing and routing them on a Tang Nano 9K (measure and fill in).

## Sources

Original work. The rule of handing over one word at a time with `valid` and `ready` has the same form as VALID / READY of each channel of Arm's [AMBA AXI](https://developer.arm.com/documentation/ihi0022/latest/) (rules 1 and 2 are in that specification).
The skid buffer is a standard way to cut the `ready` path of a pipeline.
