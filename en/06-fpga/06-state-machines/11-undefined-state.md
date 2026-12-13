---
book: fpga
chapter: 6
id: 6-11
title: Getting back from an undefined state
tier: 200
source: 自作
board: —
device: SIM
ja: ec8393bdd5fab8d3a50d468d3e284895e77ac9b9
---

# 6-11 Getting back from an undefined state

This exercise has no wiring diagram and no Analog Discovery 3 figure. It is checked only by simulation and synthesis on a PC, and there is nothing to build.

Put five states in a 3-bit register and three codes, 5, 6 and 7, are left over. After reset these codes should never be reached,
but if a disturbance on the power supply, noise or a cosmic ray flips one flip-flop, the state register can land on one of them.
If it cannot get back from there, the circuit stays stuck until reset is applied.

6-5 checked that the `default` line in the RTL (the Verilog source) sends the machine back to S0 on the next clock.
This exercise goes one step further and asks **whether that survives synthesis**. The answer is "it can vanish, depending on the tool":
yosys re-encoded the states as one-hot and threw the `default` line away.

## The state machine under test

It waits on red, and on `go` it goes once round green → green → yellow → red and back to waiting. It is a shortened round of a traffic light.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/11-undefined-state.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 Five states (S0 to S4) and three undefined codes (5, 6, 7)

[*] --> S0 : reset
S0 : red (wait)
S1 : green
S2 : green
S3 : yellow
S4 : red
S0 --> S1 : go
S1 --> S2
S2 --> S3
S3 --> S4
S4 --> S0
state "5, 6, 7" as U
U : all lamps off
U --> S0 : default (cycle5)
U --> U : empty default (cycle5_stay)
@enduml
```

</details>

## Verilog

`sim/11-undefined-state.v` holds three modules. `cycle5` keeps the form of 6-1 and goes back to S0 in `default`.

```verilog
// (1) go back to S0 in default
module cycle5 (
    input  clk, rst, go,
    output red, yellow, green
);
    localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
    reg [2:0] st, next;
    always @(posedge clk)
        if (rst) st <= S0;
        else     st <= next;
    always @(*) begin
        next = st;
        case (st)
            S0: if (go) next = S1;
            S1: next = S2;
            S2: next = S3;
            S3: next = S4;
            S4: next = S0;
            default: next = S0;          // back from 5, 6, 7
        endcase
    end
    assign red    = (st == S0) || (st == S4);
    assign green  = (st == S1) || (st == S2);
    assign yellow = (st == S3);
endmodule
```

The other two differ from `cycle5` in one line only.

| Module | The different line | Purpose |
| --- | --- | --- |
| `cycle5_stay` | `default: ;` | a coding mistake. `next = st;` is left as it is, so once it falls into 5, 6 or 7 it stays there |
| `cycle5_keep` | `(* fsm_encoding = "none" *) reg [2:0] st;` | a mark that tells the synthesis tool "do not rebuild this as a state machine" (a yosys attribute) |

Verilator's lint (`-Wall`) gives no warning for any of the three. Lint does not find the mistake in `cycle5_stay`.

## What happens in synthesis

`sim/11-undefined-state-syn.ys` runs `cycle5` and `cycle5_keep` through the generic yosys synthesis (`synth`) and writes them out as gate-level Verilog.
The log for `cycle5` (excerpt) is below.

```text
Found FSM state register cycle5.st.
  transition:      3'000 2'10 ->      3'001 8'00010010
  ...
Recoding FSM `$fsm$\st$49' from module `\cycle5' using `auto' encoding:
  mapping auto encoding to `one-hot` for this FSM.
  000 -> ----1
  100 -> ---1-
  010 -> --1--
  001 -> -1---
  011 -> 1----
```

- yosys takes `st` as a state machine and tabulates **only the arrows of the five codes reachable from reset**. The arrows out of 5, 6 and 7 (the `default` line) are not in the table
- It then re-encodes the states as 5-bit one-hot (00001 = S0, 00010 = S4, 00100 = S2, 01000 = S1, 10000 = S3). The register grows from 3 bits to 5 bits, and the undefined codes grow from 3 to 27
- `cycle5_keep` is not picked up as a state machine (nothing appears under `FSM_DETECT`). It stays 3 bits and keeps the `default` line

In the gate-level Verilog of the synthesized `cycle5` (`cycle5_syn`), the next value of the S0 bit came out like this (the yosys output as it is; `rst` is a synchronous reset).

```verilog
  assign _05_ = rst | go;
  assign _06_ = st[0] & ~(_05_);
  assign _07_ = _06_ | rst;
  assign _04_ = _07_ | st[1];
  always @(posedge clk)
    st[0] <= _04_;
```

Every bit says only "1 next if the previous state's bit is 1". If the register falls into the code with all 5 bits at 0, no bit ever becomes 1, and it stops with all lamps off.

## Test — pushing in the codes one by one

The test `sim/11-undefined-state-tb.v` works on four circuits (the RTL `cycle5` and `cycle5_stay`, and the synthesized `cycle5_syn` and `cycle5_keep_syn`).
After reset it writes the codes into the state register one at a time (`d0.st = code;`) and counts the clocks until a defined code comes back. If none comes back within 50 clocks, the code counts as "never".
It runs two cases: `go` held pressed (1) and not pressed (0).

```bash
# bash on WSL2
# copy 11-undefined-state.v and 11-undefined-state-syn.ys from sim/ to a work folder and type
yosys -q -s 11-undefined-state-syn.ys     # makes cycle5_syn.v and cycle5_keep_syn.v
iverilog -g2012 -o tb 11-undefined-state.v cycle5_syn.v cycle5_keep_syn.v 11-undefined-state-tb.v && vvp -n tb
```

```text
go = 1
cycle5           codes  8, undefined  3 (all lamps off  3): back in 1 clock  3, later  0 (max 0), never  0
cycle5_stay      codes  8, undefined  3 (all lamps off  3): back in 1 clock  0, later  0 (max 0), never  3
cycle5_syn       codes 32, undefined 27 (all lamps off  1): back in 1 clock  0, later  0 (max 0), never 27
cycle5_keep_syn  codes  8, undefined  3 (all lamps off  3): back in 1 clock  3, later  0 (max 0), never  0
go = 0
cycle5           codes  8, undefined  3 (all lamps off  3): back in 1 clock  3, later  0 (max 0), never  0
cycle5_stay      codes  8, undefined  3 (all lamps off  3): back in 1 clock  0, later  0 (max 0), never  3
cycle5_syn       codes 32, undefined 27 (all lamps off  1): back in 1 clock  1, later 25 (max 4), never  1
cycle5_keep_syn  codes  8, undefined  3 (all lamps off  3): back in 1 clock  3, later  0 (max 0), never  0
```

- The RTL `cycle5` and `cycle5_keep_syn`, synthesized with the mark, come back on the next clock from all three codes
- `cycle5_stay` comes back from none of the three. It stops with all lamps off
- The synthesized `cycle5_syn`, with `go` held pressed, comes back from none of the 27. A code with two or more bits set keeps going round with the bits still set
- Without `go`, 25 of them come back within 4 clocks. That is luck: the two set bits merge into one while waiting in S0. From the all-zero code it never comes back, whatever `go` is

## Simulated waveforms

With `go` held pressed, at the start of the 4th clock, 6 was written into the RTL `cycle5` and 00101 (the two bits of S0 and S2) into the synthesized `cycle5_syn`.
The figure copies the output of `sim/11-undefined-state-wave-tb.v`. One clock is taken as 1 ms, a provisional scale.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/11-undefined-state.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 RTL back to red in 1 clock, synthesized keeps 2 lamps
device: generic
window: 20ms
signals:
  CLK: clock 1kHz
  POKE: edges 0s=0 4ms=1 5ms=0
  RTL_R: edges 0s=1 1ms=0 5ms=1 6ms=0 9ms=1 11ms=0 14ms=1 16ms=0 19ms=1
  RTL_Y: edges 0s=0 3ms=1 4ms=0 8ms=1 9ms=0 13ms=1 14ms=0 18ms=1 19ms=0
  RTL_G: edges 0s=0 1ms=1 3ms=0 6ms=1 8ms=0 11ms=1 13ms=0 16ms=1 18ms=0
  ST: counter bits 3 on CLK rising sequence 0 1 2 3 6 0 1 2 3 4 0 1 2 3 4 0 1 2 3 4
  SYN_R: edges 0s=1 1ms=0 4ms=1 5ms=0 6ms=1 10ms=0 11ms=1 15ms=0 16ms=1
  SYN_Y: edges 0s=0 3ms=1 4ms=0 5ms=1 6ms=0 7ms=1 8ms=0 10ms=1 11ms=0 12ms=1 13ms=0 15ms=1 16ms=0 17ms=1 18ms=0
  SYN_G: edges 0s=0 1ms=1 3ms=0 4ms=1 7ms=0 8ms=1 12ms=0 13ms=1 17ms=0 18ms=1
buses:
  RTL_state: ST2 ST1 ST0 dec
cursors: [4.5ms, 5.5ms]
trigger: CLK rising at 0s
```

</details>

- X1 (4.5 ms) is just after the write. The RTL is in state 6 with all lamps off. The synthesized circuit lights red and green together
- At X2 (5.5 ms) the RTL is back in S0 (red), and from then on it keeps the 5-clock round correctly. ΔX = 1 ms is the time it takes to get back
- The synthesized circuit repeats the same pattern every 5 clocks (red+green → yellow+green → red+green → red+yellow → red+green) and never comes back until reset

## Ways to get back

| Method | What was checked |
| --- | --- |
| Go back to a known state in `default` | works in the RTL. Can vanish in synthesis (`cycle5_syn` in this exercise) |
| Mark the state register so its encoding is not changed (in yosys, `fsm_encoding = "none"`) | still back in 1 clock after synthesis (`cycle5_keep_syn`) |
| Run the push-in test on the gates after synthesis | the test in this exercise. A test of the RTL alone does not find it |

- The way to write the mark differs from tool to tool. The vendors' tools, such as Gowin EDA, have a setting that keeps the circuit for getting back from undefined states. This exercise checked only the yosys attribute
- To keep one-hot and still be safe, add a circuit that checks "exactly one bit is set" and goes back to S0 if not (the end of 6-5)
- The marked `cycle5_keep` needs fewer FFs because it does not go one-hot. With `synth_gowin` for the Tang Nano 9K, `cycle5` took 5 FFs and 7 LUTs, and `cycle5_keep` 3 FFs and 7 LUTs

## Values to check

Values obtained by actually running Icarus Verilog (12.0), Verilator (5.042) and yosys (0.33) on a PC.

| Item | Value |
| --- | --- |
| lint (`-Wall`) | 0 warnings for all three (it says nothing about the mistake in `cycle5_stay`) |
| Encoding chosen by yosys | `cycle5` is one-hot (5 bits). `cycle5_keep` is not re-encoded (3 bits) |
| Number of undefined codes | 3 in the RTL, 27 in the synthesized `cycle5_syn` |
| Clocks to get back (`go` = 1) | `cycle5` and `cycle5_keep_syn`: 1 for all 3. `cycle5_stay`: never, for all 3. `cycle5_syn`: never, for all 27 |
| Clocks to get back (`go` = 0, `cycle5_syn`) | 1 code in 1, 25 codes in 2 to 4, 1 code (all zero) never |
| FF / LUT with `synth_gowin` | `cycle5` 5 / 7, `cycle5_keep` 3 / 7 |

## Verification by simulation

The `cycle5` in the text is a copy of `sim/11-undefined-state.v`, and the numbers in the text are the output of running the four files in `sim/`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall -Wno-MULTITOP`) | no warnings | 0 | Agrees |
| yosys re-encoding (`yosys -s sim/11-undefined-state-syn.ys -l`) | one-hot, the 5 rows of the table | the same. `cycle5_keep` does not appear under `FSM_DETECT` | Agrees |
| Push-in test (Icarus Verilog 12.0) | the 10 lines in the text | the same 10 lines | Agrees |
| The 20 clocks of Fig. 2 | values of the lanes and the bus | the same on every clock | Agrees |
| FF / LUT with `synth_gowin` | `cycle5` 5 / 7, `cycle5_keep` 3 / 7 | DFF 5, LUT2 5, LUT3 1, LUT4 1, and DFFRE 3, LUT2 2, LUT3 4, LUT4 1 | Agrees |

What has not been checked:

- Synthesis with Gowin EDA (not at hand). How the re-encoding and the setting that keeps the recovery circuit behave can be found by synthesizing with Gowin EDA and running the same test
- How often a real flip-flop flips. The push-in test looks only at the behavior after the flip

## Sources

Original work. How yosys handles FSMs (the `fsm` passes and the `fsm_encoding` attribute): [Yosys documentation — FSM handling](https://yosyshq.readthedocs.io/projects/yosys/en/latest/using_yosys/synthesis/fsm.html).
