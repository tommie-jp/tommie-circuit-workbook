---
book: fpga
chapter: 4
id: 4-4
title: A traffic light state machine — the current state lights up in the diagram
tier: 50
source: 自作
board: —
device: WEB
ja: 769a31d8f20952f5e8fc30b5fc5df3842edf9b45
---

# 4-4 A traffic light state machine — the current state lights up in the diagram

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

The soft-fpga example `02-traffic-fsm` is a traffic light with a pedestrian button.
A state machine (FSM) is a circuit that remembers "which state it is in now" and moves to the next state on time or on a button.
In this example, **the current state lights up in the state diagram**. You can see the lights, the state name and the waveform side by side.

## Open it

Open [https://tommie-jp.github.io/soft-fpga/02-traffic-fsm/](https://tommie-jp.github.io/soft-fpga/02-traffic-fsm/).

- At the top: **Run**, **Reset**, the **pedestrian button** and the speed slider (default 30, the number of clocks advanced per redraw)
- State diagram: 4 circles, GREEN, YELLOW, RED and WALK. The current state lights up in green or another color
- The panel under the state diagram: the values of `State`, `Timer` and `btn_req`
- Below that: the logic analyzer screen (Logic Analyzer). 8 lanes, from the top `state` `timer` `green` `yellow` `red` `walk` `btn` `btn_req`.
  The `state` lane shows names such as GREEN, and the background color changes with the state. The `rst` lane is hidden when the page opens; press its tab at the top to show it
- The zoom on opening is 1/4x, so all 4096 samples of the ring buffer fit

## State diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/04-traffic-fsm.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

[*] --> GREEN : reset
GREEN --> YELLOW : timer is 0\n(500 clocks)
YELLOW --> RED : timer is 0 and btn_req = 0\n(100 clocks)
YELLOW --> WALK : timer is 0 and btn_req = 1
RED --> GREEN : timer is 0\n(300 clocks)
WALK --> GREEN : timer is 0\n(400 clocks)\nreturn btn_req to 0
@enduml
```

</details>

- Pressing the button during green (GREEN) sets `btn_req` to 1, and it stays. At the end of yellow (YELLOW) the machine looks at it and goes to pedestrian (WALK) instead of red (RED)
- In WALK the car light is red (`red` is also 1) and the pedestrian light `walk` is 1. At the end, `btn_req` returns to 0 and the machine goes back to GREEN
- The clock counts in parentheses are the default parameter values (`GREEN_TIME = 500` and so on)

## Verilog

`examples/02-traffic-fsm/verilog/traffic_fsm.v` of soft-fpga as it is.

```verilog
module traffic_fsm #(
    parameter GREEN_TIME  = 500,
    parameter YELLOW_TIME = 100,
    parameter RED_TIME    = 300,
    parameter WALK_TIME   = 400
) (
    input        clk,
    input        rst,
    input        btn,
    output reg   red,
    output reg   yellow,
    output reg   green,
    output reg   walk,
    // observation outputs (read by the harness)
    output [1:0] o_state,
    output [9:0] o_timer,
    output       o_btn_req
);
    localparam S_GREEN  = 2'd0;
    localparam S_YELLOW = 2'd1;
    localparam S_RED    = 2'd2;
    localparam S_WALK   = 2'd3;

    reg [1:0] state;
    reg [9:0] timer;
    reg       btn_req;

    assign o_state   = state;
    assign o_timer   = timer;
    assign o_btn_req = btn_req;

    always @(posedge clk) begin
        if (rst) begin
            state   <= S_GREEN;
            timer   <= GREEN_TIME[9:0] - 10'd1;
            btn_req <= 1'b0;
            red     <= 1'b0;
            yellow  <= 1'b0;
            green   <= 1'b1;
            walk    <= 1'b0;
        end else begin
            if (btn) btn_req <= 1'b1;

            if (timer == 10'd0) begin
                case (state)
                    S_GREEN: begin
                        state  <= S_YELLOW;
                        timer  <= YELLOW_TIME[9:0] - 10'd1;
                        red    <= 1'b0; yellow <= 1'b1;
                        green  <= 1'b0; walk   <= 1'b0;
                    end
                    S_YELLOW: begin
                        if (btn_req) begin
                            state  <= S_WALK;
                            timer  <= WALK_TIME[9:0] - 10'd1;
                            red    <= 1'b1; yellow <= 1'b0;
                            green  <= 1'b0; walk   <= 1'b1;
                        end else begin
                            state  <= S_RED;
                            timer  <= RED_TIME[9:0] - 10'd1;
                            red    <= 1'b1; yellow <= 1'b0;
                            green  <= 1'b0; walk   <= 1'b0;
                        end
                    end
                    S_RED: begin
                        state  <= S_GREEN;
                        timer  <= GREEN_TIME[9:0] - 10'd1;
                        red    <= 1'b0; yellow <= 1'b0;
                        green  <= 1'b1; walk   <= 1'b0;
                    end
                    S_WALK: begin
                        btn_req <= 1'b0;
                        state   <= S_GREEN;
                        timer   <= GREEN_TIME[9:0] - 10'd1;
                        red     <= 1'b0; yellow <= 1'b0;
                        green   <= 1'b1; walk   <= 1'b0;
                    end
                    default: begin
                        state <= S_GREEN;
                        timer <= GREEN_TIME[9:0] - 10'd1;
                    end
                endcase
            end else begin
                timer <= timer - 10'd1;
            end
        end
    end
endmodule
```

- The state is the 2 bits of `state`, and the remaining time is `timer`. On the clock after `timer` reaches 0, the `case` picks the next state
- The lights (`red` `yellow` `green` `walk`) are written on the same clock as the state change, so the lights and the state never disagree
- It uses a synchronous reset (`if (rst)` inside `always @(posedge clk)`). The counter of 0-5 had an asynchronous reset. The difference is in 2-3
- `default` is the escape for a `state` other than 0–3 (it cannot happen with 2 bits, but it is written anyway)

Verilator lint (`-Wall`) passes with no warnings (checked).

## Watch it

1. Press Run. GREEN lights up and `Timer` decreases by 1 each clock
2. Press the pedestrian button. `btn_req` becomes 1
3. When GREEN ends, it moves to YELLOW and then to WALK instead of RED. `red` and `walk` become 1 at the same time
4. When WALK ends, `btn_req` returns to 0 and it goes back to GREEN
5. One round without pressing the button goes GREEN → YELLOW → RED → GREEN

The lit circle of the state diagram, the name in the `state` lane below, and the 4 lanes `green` `yellow` `red` `walk` change at the same time in the same direction.

## What the screen should show

Assuming the button is pressed at clock 200, 2000 clocks are drawn with the `logic` fence.
The browser screen has no unit of time, so the scale assumes 1 clock = 1 ms. `clk` is too fine and is not drawn. `btn` is a pulse of only 1 clock and is invisible at this scale, so the figure starts from `btn_req`, the result of the press.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/logic/04-traffic-fsm.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 A press sends YELLOW to WALK, not RED
device: generic
window: 2s
signals:
  btn_req: dio1 edges 0s=0 199ms=1 999ms=0
  S1: dio2 edges 0s=0 599ms=1 999ms=0 1599ms=1 1899ms=0
  S0: dio3 edges 0s=0 499ms=1 999ms=0 1499ms=1 1599ms=0
  green: dio4 edges 0s=1 499ms=0 999ms=1 1499ms=0 1899ms=1
  yellow: dio5 edges 0s=0 499ms=1 599ms=0 1499ms=1 1599ms=0
  red: dio6 edges 0s=0 599ms=1 999ms=0 1599ms=1 1899ms=0
  walk: dio7 edges 0s=0 599ms=1 999ms=0
buses:
  state: S1 S0 dec
cursors: [350ms, 800ms]
trigger: btn_req rising at 199ms
```

</details>

- The `state` numbers are 0 = GREEN, 1 = YELLOW, 2 = RED, 3 = WALK
- X1 (350 ms) is GREEN with `btn_req` at 1; X2 (800 ms) is WALK with `red` and `walk` at 1
- In the second round (after 1000 ms) the button has not been pressed, so YELLOW is followed by RED (state = 2)

## Values to check

The following were obtained by actually running it. The browser (Playwright's Chromium) and the Verilator simulation on the PC agreed on the clocks where the state changes.
The browser figures were measured again on the public page of soft-fpga ac6b663 (2026-10-12), and the changes came at the same clocks as before.
`cxx/main_linux.cpp` for the PC is now a self-test: it checks the state transitions and the trigger and prints `OK: all checks passed` (checked with the same version).
`step` is counted with 0 just after reset and 1 after the first call of `step`. "Pressing the button at the Nth" means calling `press_btn()` just before the Nth `step` (`btn` is 1 only for the 1 clock of that `step`).

| Situation | `step` numbers where the state changes |
| --- | --- |
| button not pressed | YELLOW at 500, RED at 600, GREEN at 900, YELLOW at 1400, RED at 1500 |
| button pressed at 200 | YELLOW at 500, WALK at 600, GREEN at 1000 |
| pressed at 700 (in the middle of RED) | GREEN at 900, YELLOW at 1400, WALK at 1500, GREEN at 1900 |

| Where to look | Value |
| --- | --- |
| Clocks YELLOW lasts | 100 (500 to 599) |
| Clocks RED lasts | 300 (600 to 899) |
| Clocks WALK lasts | 400 (600 to 999) |
| When `btn_req` returns to 0 | the `step` where WALK ends (1000) |
| `Timer` on the browser screen | 399 just after entering WALK (checked by reading the ring buffer) |

Only in the first round, GREEN lasts 499 counted in `step`s (1 to 499). Including the clock started by the reset, it is 500 clocks. From the second round on, it is 500.
Before that, the ring buffer holds the 2 reset samples (`rst` = 1, `timer` = 499), so the first GREEN looks like 501 samples. The `cycles` on the screen also counts 2 right after opening.

## Verification by simulation (including items out of scope)

`examples/02-traffic-fsm` of soft-fpga ac6b663 was built with Verilator 5.042 for the PC, and the same inputs as the tables of the text were given and run again with `sim/04-traffic-fsm-tb.cpp`.
`sim/04-traffic-fsm-tb.cpp` is a short C++ program that calls `sim_init()`, `press_btn()` and `step()` of `harness.cpp` and reads the ring buffer; it was built in place of `main_linux.cpp`.
`step` is counted as in the text (0 just after reset). The Verilog of the fence in the text matched `examples/02-traffic-fsm/verilog/traffic_fsm.v`.
How the browser screen looks was not run.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | no warnings | no warnings (with the file named `traffic_fsm.v`) | Agrees |
| original self-test (`main_linux.cpp`) | `OK: all checks passed` | `OK: all checks passed` | Agrees |
| button not pressed | YELLOW at 500, RED at 600, GREEN at 900, YELLOW at 1400, RED at 1500 | the same | Agrees |
| pressed at 200 | YELLOW at 500, WALK at 600, GREEN at 1000 | the same (`btn_req` is 1 at 200 and 0 at 1000) | Agrees |
| pressed at 700 | GREEN at 900, YELLOW at 1400, WALK at 1500, GREEN at 1900 | the same | Agrees |
| clocks each state lasts | YELLOW 100, RED 300, WALK 400 | 500–599, 600–899, 600–999 | Agrees |
| `timer` just after entering WALK | 399 | 399 (YELLOW 99, RED 299, GREEN 499) | Agrees |
| `step`s and samples of the first GREEN | 499 (1–499), 501 with the 2 reset samples | the same (during reset `timer` is 499 and `rst` is 1) | Agrees |
| edges of Fig. 1 (pressed at 200) | btn_req 199 ms, YELLOW 499 ms, WALK 599 ms, GREEN 999 ms, second-round YELLOW 1499 ms, RED 1599 ms, GREEN 1899 ms | match the `step`s of the table above minus 1 | Agrees |
| lighting of the state diagram, `Timer` display in the browser | how the screen looks | needs a browser | Out of scope |

## Sources

Original work. The example and the Verilog are `examples/02-traffic-fsm` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga). The lane definitions are `js/sft-fsm-la-defs.js` of the same repository.
The screen is [02-traffic-fsm](https://tommie-jp.github.io/soft-fpga/02-traffic-fsm/).
