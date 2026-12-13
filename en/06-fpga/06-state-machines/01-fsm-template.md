---
book: fpga
chapter: 6
id: 6-1
title: Writing a state machine — the state register and the next-state case
tier: 50
source: 自作
board: —
device: SIM
ja: d3522071fdeffda71e3f526576ffdcbc9b23edb7
---

# 6-1 Writing a state machine — the state register and the next-state case

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs only in Verilator on a PC, so there is nothing to build.

A state machine (FSM) is a circuit that keeps "which state it is in now" in flip-flops and moves to the next state on inputs and time.
The traffic light of 4-4 put the state changes and the lamp outputs into one `always`.
This exercise rewrites the same traffic light in a fixed set of **3 parts**.

| Part | What it does | Kind of circuit |
| --- | --- | --- |
| State register | takes `next` into `state` on the rising clock edge. Nothing else | sequential circuit (two D flip-flops of 2-1) |
| Next-state `case` | decides `next` from the present `state` and the inputs | combinational circuit (`always @(*)` and `case` of 1-5) |
| Outputs | decide the lamps from the present `state` | combinational circuit |

Split this way, one arrow of the state diagram is one line of the `case`. The diagram and the Verilog can be compared line by line,
so a missing arrow or a move that is not in the diagram is easy to find (the section "Comparing the state diagram with the Verilog" below).
6-2 puts the Verilog of this exercise on the Pico 2 as it is.

## State diagram

The same traffic light as in 4-4. The arrows are numbered ① to ⑤.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/01-fsm-template.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

[*] --> GREEN : reset
GREEN --> YELLOW : ① done
YELLOW --> RED : ② done and btn_req = 0
YELLOW --> WALK : ③ done and btn_req = 1
RED --> GREEN : ④ done
WALK --> GREEN : ⑤ done\n(clear btn_req to 0)
@enduml
```

</details>

- `done` means "the time of the present state has run out" (`timer` is 0). Every state moves on when its time runs out
- `btn_req` remembers that the pedestrian button was pressed. A press during GREEN sets it to 1, and the end of YELLOW decides where to go
- The lamps depend only on the state. GREEN is green, YELLOW is yellow, RED is red, WALK is red plus the pedestrian lamp

## Verilog

`traffic_fsm2.v`. The port names and the default lengths are the same as in `traffic_fsm` of 4-4. The differences are
that `state` is a port and that the width of `timer` can be changed with `W` (6-2 uses this to count in seconds).

```verilog
// Rewrite the traffic light of 4-4 as a state register and a next-state case
module traffic_fsm2 #(
    parameter W           = 10,   // width of timer (wide enough for the longest time)
    parameter GREEN_TIME  = 500,  // length of each state (clocks)
    parameter YELLOW_TIME = 100,
    parameter RED_TIME    = 300,
    parameter WALK_TIME   = 400
) (
    input            clk,
    input            rst,
    input            btn,
    output           red,
    output           yellow,
    output           green,
    output           walk,
    output reg [1:0] state
);
    localparam [1:0] S_GREEN  = 2'd0;
    localparam [1:0] S_YELLOW = 2'd1;
    localparam [1:0] S_RED    = 2'd2;
    localparam [1:0] S_WALK   = 2'd3;

    localparam [W-1:0] T_GREEN  = GREEN_TIME[W-1:0]  - 1'b1;
    localparam [W-1:0] T_YELLOW = YELLOW_TIME[W-1:0] - 1'b1;
    localparam [W-1:0] T_RED    = RED_TIME[W-1:0]    - 1'b1;
    localparam [W-1:0] T_WALK   = WALK_TIME[W-1:0]   - 1'b1;

    reg [1:0]   next;
    reg [W-1:0] timer;
    reg         btn_req;
    wire        done = (timer == {W{1'b0}});

    // (1) State register: only takes in next on the rising clock edge
    always @(posedge clk)
        if (rst) state <= S_GREEN;
        else     state <= next;

    // (2) Next state: decided by combinational logic from the present state and the inputs
    always @(*) begin
        next = state;                 // stay in the present state if no arrow applies
        case (state)
            S_GREEN:  if (done) next = S_YELLOW;
            S_YELLOW: if (done) next = btn_req ? S_WALK : S_RED;
            S_RED:    if (done) next = S_GREEN;
            S_WALK:   if (done) next = S_GREEN;
            default:            next = S_GREEN;
        endcase
    end

    // (3) Time of the state: load the length of the next state on the clock where the state changes, otherwise count down by 1
    always @(posedge clk)
        if (rst)
            timer <= T_GREEN;
        else if (next != state)
            case (next)
                S_GREEN:  timer <= T_GREEN;
                S_YELLOW: timer <= T_YELLOW;
                S_RED:    timer <= T_RED;
                default:  timer <= T_WALK;
            endcase
        else
            timer <= timer - 1'b1;

    // Pedestrian button memory: 1 when pressed, 0 on the clock where WALK ends
    always @(posedge clk)
        if (rst)                         btn_req <= 1'b0;
        else if (state == S_WALK && done) btn_req <= 1'b0;
        else if (btn)                    btn_req <= 1'b1;

    // (4) Outputs: decided by the present state only
    assign green  = (state == S_GREEN);
    assign yellow = (state == S_YELLOW);
    assign red    = (state == S_RED) || (state == S_WALK);
    assign walk   = (state == S_WALK);
endmodule
```

- The `always @(posedge clk)` of (1) writes only `state <= next`. It does not bring in any decision about where to go
- The `always @(*)` of (2) is combinational, so it uses `=` (`<=` is for the clocked side, 2-2). One line of the `case` is one arrow of the state diagram
- `timer` and `btn_req` in (3) are values (data) kept apart from the state. They learn of the clock where the state changes from `next != state`
- The lamps of (4) only read `state`. The lamps change on the same clock as the state, with no lag. A machine whose outputs depend on the state only is called a Moore machine (one whose outputs also change with the inputs is a Mealy machine, 6-4)

The Verilator lint passes with no warnings (`verilator --lint-only -Wall traffic_fsm2.v`, checked).

### What the lint says if you forget it — `next = state;`

Delete the first line `next = state;` of (2), and there is a path on which nothing is written to `next` while `done` is 0.
What was meant as combinational logic becomes a circuit that holds a value (a latch). The Verilator lint reports this (checked).

```text
%Warning-LATCH: traffic_fsm2.v:39:5: Latch inferred for signal 'traffic_fsm2.next' (not all control paths of combinational always assign a value)
%Error: Exiting due to 1 warning(s)
```

At the top of `always @(*)`, first write "this value if nothing else applies" for every output. That is the rule of this pattern.

## Comparing the state diagram with the Verilog

Match the diagram and the Verilog one to one, and check in both directions.

| Arrow | Condition in the diagram | Verilog line |
| --- | --- | --- |
| ① GREEN → YELLOW | `done` | `S_GREEN:  if (done) next = S_YELLOW;` |
| ② YELLOW → RED | `done` and `btn_req` = 0 | the latter part of `S_YELLOW: if (done) next = btn_req ? S_WALK : S_RED;` |
| ③ YELLOW → WALK | `done` and `btn_req` = 1 | the former part of the same line |
| ④ RED → GREEN | `done` | `S_RED:    if (done) next = S_GREEN;` |
| ⑤ WALK → GREEN | `done` | `S_WALK:   if (done) next = S_GREEN;` and the line that clears `btn_req` to 0 |
| (no arrow) | a value not in the diagram | `default: next = S_GREEN;` (2 bits hold 4 states, so it does not happen) |

1. **Diagram → Verilog**: trace the arrows one by one with a finger and see that the line in the right column of the table is in the `case`. All 5 arrows ① to ⑤ are there
2. **Verilog → diagram**: read the `case` line by line and see that there is an arrow in the left column of the table. The only line not in the diagram is `default`
3. **Run it and count**: run the test for a long time and count that each of the 5 arrows was taken at least once and that moves not in the diagram happened 0 times.
   Also feed the same inputs to `traffic_fsm` of 4-4 and compare the state and the lamps on every clock (a check that the rewrite did not change the behavior)

1 and 2 are done by eye. 3 is done by the next test.

### Test — comparing with 4-4 and counting the arrows

With short lengths (5, 2, 3 and 4 clocks), run 100,000 clocks. The button is pressed at random, about once every 16 clocks.

```verilog
// Run traffic_fsm of 4-4 and the two-part traffic_fsm2 with the same inputs and compare them on every clock.
// Also count how many times each of the 5 arrows of the state diagram was taken
module tb_fsm2;
    reg clk;
    initial clk = 1'b0;
    reg rst = 1'b1;
    reg btn = 1'b0;

    wire r1, y1, g1, w1, r2, y2, g2, w2;
    wire [1:0] s1, s2;
    wire [9:0] t1;   // not compared (the contents of timer may differ between the two ways of writing)
    wire       q1;

    traffic_fsm  #(.GREEN_TIME(5), .YELLOW_TIME(2), .RED_TIME(3), .WALK_TIME(4)) old_fsm (
        .clk(clk), .rst(rst), .btn(btn),
        .red(r1), .yellow(y1), .green(g1), .walk(w1),
        .o_state(s1), .o_timer(t1), .o_btn_req(q1));
    traffic_fsm2 #(.GREEN_TIME(5), .YELLOW_TIME(2), .RED_TIME(3), .WALK_TIME(4)) new_fsm (
        .clk(clk), .rst(rst), .btn(btn),
        .red(r2), .yellow(y2), .green(g2), .walk(w2), .state(s2));

    always #1 clk = ~clk;

    integer cyc = 0, errors = 0;
    integer gy = 0, yr = 0, yw = 0, rg = 0, wg = 0, other = 0;
    reg [1:0] prev;

    initial begin
        repeat (2) @(posedge clk);
        rst = 1'b0;
        prev = s2;
        repeat (100000) begin
            @(negedge clk);
            btn = ($random % 16) == 0;          // press about once every 16 clocks
            @(posedge clk); #0.1;
            cyc = cyc + 1;
            if ({s1, r1, y1, g1, w1} !== {s2, r2, y2, g2, w2}) begin
                errors = errors + 1;
                if (errors < 5) $display("NG cycle %0d: old %b new %b", cyc,
                                         {s1, r1, y1, g1, w1}, {s2, r2, y2, g2, w2});
            end
            if (s2 != prev)
                case ({prev, s2})
                    4'b00_01: gy = gy + 1;
                    4'b01_10: yr = yr + 1;
                    4'b01_11: yw = yw + 1;
                    4'b10_00: rg = rg + 1;
                    4'b11_00: wg = wg + 1;
                    default:  other = other + 1;
                endcase
            prev = s2;
        end
        $display("cycles %0d, mismatches %0d", cyc, errors);
        $display("arrows: GREEN->YELLOW %0d, YELLOW->RED %0d, YELLOW->WALK %0d, RED->GREEN %0d, WALK->GREEN %0d, other %0d",
                 gy, yr, yw, rg, wg, other);
        if (errors == 0 && other == 0 && gy > 0 && yr > 0 && yw > 0 && rg > 0 && wg > 0)
            $display("PASS");
        else
            $display("FAIL");
        $finish;
    end
endmodule
```

`traffic_fsm.v` is the Verilog of 4-4 (`examples/02-traffic-fsm/verilog/traffic_fsm.v` of soft-fpga), used as it is.

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_fsm2 tb_fsm2.v traffic_fsm.v traffic_fsm2.v
./obj_dir/Vtb_fsm2
```

```text
cycles 100000, mismatches 0
arrows: GREEN->YELLOW 9605, YELLOW->RED 5649, YELLOW->WALK 3955, RED->GREEN 5649, WALK->GREEN 3955, other 0
PASS
```

In 100,000 clocks, the number of clocks on which the state or the lamps differed from 4-4 is 0. All 5 arrows were taken, and moves not in the diagram happened 0 times (run with Verilator 5.042).
② and ④, and ③ and ⑤, have the same counts because once in RED or WALK, the machine always goes back to GREEN.

## Waveforms — `next` changes first, and `state` follows one clock later

With lengths of 5, 2, 3 and 4 clocks, 22 clocks were run from right after the reset. The button is pressed for one clock only, on clock 2.
The values on each clock were printed with `$display` (the table below) and copied into the `logic` fence.
There is no unit of time, so the scale takes one clock as 1 ms. The rising clock edges are at 0 ms, 1 ms, 2 ms and so on.

| Clock | 0–1 | 2 | 3 | 4 | 5 | 6 | 7–9 | 10 | 11–14 | 15 | 16 | 17 | 18–19 | 20 | 21 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `btn` | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `btn_req` | 0 | 0 | 1 | 1 | 1 | 1 | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `done` | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 1 | 0 | 1 | 0 | 1 | 0 | 1 | 0 |
| `next` | 0 | 0 | 0 | 1 | 1 | 3 | 3 | 0 | 0 | 1 | 1 | 2 | 2 | 0 | 0 |
| `state` | 0 | 0 | 0 | 0 | 1 | 1 | 3 | 3 | 0 | 0 | 1 | 1 | 2 | 2 | 0 |

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/01-fsm-template.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 next changes when done is 1, state follows
device: generic
window: 25ms
start: -1ms
signals:
  CLK: clock 1kHz
  btn: edges 0s=0 2ms=1 3ms=0
  btn_req: edges 0s=0 3ms=1 11ms=0
  done: edges 0s=0 4ms=1 5ms=0 6ms=1 7ms=0 10ms=1 11ms=0 15ms=1 16ms=0 17ms=1 18ms=0 20ms=1 21ms=0
  N1: edges 0s=0 6ms=1 10ms=0 17ms=1 20ms=0
  N0: edges 0s=0 4ms=1 10ms=0 15ms=1 17ms=0
  S1: edges 0s=0 7ms=1 11ms=0 18ms=1 21ms=0
  S0: edges 0s=0 5ms=1 11ms=0 16ms=1 18ms=0
buses:
  next: N1 N0 dec
  state: S1 S0 dec
cursors: [6.5ms, 7.5ms]
trigger: btn rising at 2ms
```

</details>

- The state numbers are 0 = GREEN, 1 = YELLOW, 2 = RED, 3 = WALK
- X1 (6.5 ms) is the last clock of YELLOW. `done` is 1 and `btn_req` is 1, so `next` is already 3 (WALK). `state` is still 1
- X2 (7.5 ms) is one clock later. `state` has become 3. ΔX (delta X) = 1 ms (= 1 clock) is the delay of "taking `next` into `state`"
- In the second round (after 11 ms) the button was not pressed, so YELLOW is followed by 2 (RED)

## Values to check

Values obtained by actually running Verilator (5.042) on a PC.

| What to look at | Value |
| --- | --- |
| lint (`-Wall`) | 0 warnings |
| lint with `next = state;` deleted | 1 `LATCH` warning |
| clocks that differ from 4-4 (100,000 clocks) | 0 |
| arrows ① to ⑤ taken | 9605, 5649, 3955, 5649 and 3955 times. Moves not in the diagram 0 times |
| from the change of `next` until `state` follows | 1 clock (ΔX of Fig. 1) |
| first round with short lengths (5, 2, 3, 4) | GREEN 5, YELLOW 2, WALK 4 clocks (0–4, 5–6, 7–10) |

## Verification by simulation

The Verilog and the testbench of the text were extracted and run again with Verilator 5.042 (`--lint-only -Wall`, `--binary --timing`) and Icarus Verilog 12.0.
The sources are in `sim/`.

| File | Contents |
| --- | --- |
| `sim/01-fsm-template.v` | `traffic_fsm2` (the Verilog of the text) |
| `sim/01-fsm-template-tb.v` | the test `tb_fsm2` of the text |
| `sim/01-fsm-template-ref.v` | `traffic_fsm` of 4-4. The Verilog of [4-4](../04-soft-fpga-web/04-traffic-fsm.md) as it is |
| `sim/01-fsm-template-wave-tb.v` | the test that makes the waveform table. It is not in the text, so it was written from the description (lengths 5, 2, 3, 4; `btn` for one clock on clock 2 after the reset) |

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | no warnings | 0 warnings | Agrees |
| lint with `next = state;` deleted | 1 `LATCH` warning (39:5) | 1 `Latch inferred for signal 'traffic_fsm2.next'` (39:5) | Agrees |
| difference from 4-4 (100,000 clocks) | 0 | 0 | Agrees |
| counts of arrows ① to ⑤ | 9605, 5649, 3955, 5649, 3955; moves not in the diagram 0 | 9605, 5649, 3955, 5649, 3955; 0 | Agrees |
| waveform table (22 clocks of `btn_req`, `done`, `next`, `state`) | as in the table | the same as the table on every clock | Agrees |
| first round with short lengths | GREEN 5, YELLOW 2, WALK 4 clocks | `state` is 0 for 5 clocks, 1 for 2 clocks, 3 for 4 clocks | Agrees |

The assumption is that `traffic_fsm` of 4-4 was used exactly as the Verilog in the text of 4-4.

## Sources

Original work. The traffic-light state machine is a rewrite of `examples/02-traffic-fsm` (4-4) of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga).
The meaning of the Verilator warning `LATCH` is in the Verilator documentation,
[Warnings — LATCH](https://verilator.org/guide/latest/warnings.html#cmdoption-arg-LATCH).
