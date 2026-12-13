---
book: fpga
chapter: 6
id: 6-6
title: A state machine with time — long press and short press
tier: 100
source: 自作
board: —
device: SIM
ja: 04670ff8dda63321092c588ce920cef53babc414
---

# 6-6 A state machine with time — long press and short press

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was checked with the Verilator lint and a simulation on a PC:
> a short press (300 ms), a long press (2.5 s), bounce on pressing and on releasing (contact bounce), presses just before and after the 1-second boundary, and a short glitch.
> The procedure for running it on the Pico 2 (checked up to building the `.uf2`) and how to measure it with the AD3 are in 6-18.
> The "Values to check" are simulated values, not measured ones.

Even a single push button can do different things depending on **how long it was held**. Like the setting button of a microwave oven or a clock,
a quick tap advances by one, and holding it advances quickly.

Write a state machine that counts how long the button is held, and tell apart three events.

| Event | When it appears | LED that shows it |
| --- | --- | --- |
| `short` (short press) | once, at the release, when released before 1 second | D1 (green) |
| `long` (long press) | once, when held for 1 second | D2 (yellow) |
| `repeat` | every 0.2 seconds while still held after a long press | D3 (red) |

- The button signal goes through the debouncer of 6-3 (`debounce`), so that a bounce does not give several short presses
- 1 second and 0.2 seconds are the `parameter`s `LONG_MS = 1000` and `REPEAT_MS = 200`. They stay in ms even if the clock changes
- All three events are pulses of one clock (1 ms). A 1 ms flash cannot be seen, so the LEDs get them stretched to 100 ms (`pulse_stretch`)
- The clock is fixed at **1 kHz** with the method of 5-7. 1 second is 1000 clocks

The traffic light of 6-1 only did "move on when the time runs out", but in this exercise **both the input (the button) and time** decide where to go.
It counts time while the button is held and changes what it puts out depending on whether the release came before or after 1 second (uses in 6-7 and 12-4, at the end).

## State diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/06-long-short-press.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

state "Wait (IDLE)" as IDLE
state "Pressed (PRESS)" as PRESS : timer counts how long it is held
state "After a long press (HOLD)" as HOLD : timer counts 0.2 s

[*] --> IDLE : reset
IDLE --> PRESS : pressed
PRESS --> IDLE : released before 1 s\n(put out short)
PRESS --> HOLD : held for 1 s\n(put out long)
HOLD --> HOLD : held for 0.2 s\n(put out repeat, timer to 0)
HOLD --> IDLE : released (nothing)
@enduml
```

</details>

| State | Meaning | `timer` | Exit |
| --- | --- | --- | --- |
| IDLE | the button is released | stays 0 | to PRESS when pressed |
| PRESS | from the press up to 1 s | clocks since entering | to IDLE when released (`short`). To HOLD after 1000 clocks (`long`) |
| HOLD | still held past 1 s | clocks since the last `long` or `repeat` | `repeat` and count again every 200 clocks. To IDLE when released |

- "Pressed" and "released" are seen on the value that went through `debounce` of 6-3 (`pressed`). `pressed` lags the press by about 21.5 ms (6-3)
- A release after a long press puts out nothing. Putting something out would count the long press twice
- `timer` is data attached to the state, as in the traffic light of 6-1. The difference is that it goes back to 0 every time HOLD puts out `repeat`

## Verilog

There are four files.

| File | Contents |
| --- | --- |
| `debounce.v` | the one of 6-3, used as it is. Accepts a value once it has lasted 20 ms |
| `press_fsm.v` | the state machine of this exercise. Counts how long the button is held and puts out `short`, `long` and `repeat` |
| `pulse_stretch.v` | stretches a one-clock pulse to 100 ms |
| `press_top.v` | top level for the Pico 2. Connects the three above |

### press_fsm.v — telling the three apart by how long the button is held

As in 6-1, it is written in four parts: the state register, the next-state `case`, the time attached to the state, and the outputs.

```verilog
// A state machine that separates short press, long press and repeat by how long the button is held.
// pressed is the value through debounce of 6-3 (1 while held). The outputs are pulses that are 1 for one clock only
module press_fsm #(
    parameter CLK_HZ    = 1000,   // clock frequency (make it a multiple of 1000)
    parameter LONG_MS   = 1000,   // held this long = long press
    parameter REPEAT_MS = 200,    // interval of repeat while still held after a long press
    parameter W         = 16      // width of timer (wide enough for the clocks of LONG_MS)
) (
    input            clk,
    input            rst,
    input            pressed,
    output           short_p,     // released before 1 second
    output           long_p,      // held for 1 second
    output           repeat_p,    // every 0.2 seconds after a long press
    output reg [1:0] state
);
    localparam [1:0] S_IDLE  = 2'd0;   // wait
    localparam [1:0] S_PRESS = 2'd1;   // pressed (counting until it is a long press)
    localparam [1:0] S_HOLD  = 2'd2;   // still held after a long press

    localparam integer LONG_CYC   = CLK_HZ / 1000 * LONG_MS;
    localparam integer REPEAT_CYC = CLK_HZ / 1000 * REPEAT_MS;
    localparam [W-1:0] T_LONG   = LONG_CYC[W-1:0]   - 1'b1;
    localparam [W-1:0] T_REPEAT = REPEAT_CYC[W-1:0] - 1'b1;

    reg [1:0]   next;
    reg [W-1:0] timer;                 // clocks since entering the present state (in HOLD, since the last repeat)
    wire long_done   = (state == S_PRESS) && (timer == T_LONG);
    wire repeat_done = (state == S_HOLD)  && (timer == T_REPEAT);

    // (1) state register
    always @(posedge clk)
        if (rst) state <= S_IDLE;
        else     state <= next;

    // (2) next state
    always @(*) begin
        next = state;
        case (state)
            S_IDLE:  if (pressed)        next = S_PRESS;
            S_PRESS: if (!pressed)       next = S_IDLE;
                     else if (long_done) next = S_HOLD;
            S_HOLD:  if (!pressed)       next = S_IDLE;
            default:                     next = S_IDLE;
        endcase
    end

    // (3) time attached to the state: back to 0 on the clock where the state changes and on the clock that puts out repeat
    always @(posedge clk)
        if (rst || state == S_IDLE || next != state || repeat_done)
            timer <= {W{1'b0}};
        else
            timer <= timer + 1'b1;

    // (4) outputs: decided by the state and the input (Mealy machine). Each is 1 for one clock only
    assign short_p  = (state == S_PRESS) && !pressed;
    assign long_p   = long_done   && pressed;
    assign repeat_p = repeat_done && pressed;
endmodule
```

- One line of the `case` in (2) is one arrow of the state diagram. The PRESS line looks first at "was it released" and then at "has it reached 1 second",
  so a release on exactly the 1-second clock is a short press
- `timer` in (3) stays 0 during IDLE. It counts up by 1 from the clock where PRESS is entered, and at 999 (`T_LONG`) it becomes a long press
  (the 1000th clock after entering, 1.000 s at 1 kHz)
- HOLD has an arrow back to itself (`repeat` every 0.2 s). It does not change the state; it sets `timer` back to 0 on the `repeat_done` clock
- The outputs of (4) depend on `state` and on the input `pressed`. Putting out an event "on the arrow it moves along" is a Mealy machine (6-4; the lamps of 6-1 are a Moore machine).
  `pressed` comes from a flip-flop of `debounce`, so it does not wobble within a clock
- Times are turned into clocks with `CLK_HZ / 1000 * LONG_MS`. If `CLK_HZ` is a multiple of 1000 it divides exactly (the 27 MHz of an FPGA too).
  But 1 s at 27 MHz (27 million clocks) does not fit in `W = 16` (up to 65 535), so make `W` 25 or more

### pulse_stretch.v — stretching a 1 ms pulse to 100 ms

```verilog
// Stretch a one-clock pulse to N clocks. A 1 ms pulse cannot be seen, so the LED gets 100 ms
module pulse_stretch #(
    parameter N = 100
) (
    input  clk,
    input  rst,
    input  pulse,
    output out
);
    localparam W = $clog2(N + 1);
    localparam [W-1:0] LEN = N[W-1:0];

    reg [W-1:0] cnt;                         // clocks left

    always @(posedge clk)
        if (rst)                    cnt <= {W{1'b0}};
        else if (pulse)             cnt <= LEN;          // restart when a pulse comes
        else if (cnt != {W{1'b0}})  cnt <= cnt - 1'b1;

    assign out = (cnt != {W{1'b0}});
endmodule
```

- `out` is 1 for `N` clocks starting on the clock after the pulse arrives. At 100 ms the eye can tell it lit
- Repeats come every 200 ms, so they look like a blink, 100 ms on and 100 ms off. If they came faster than every 100 ms, the LED would stay on

### press_top.v — top level for the Pico 2

```verilog
// Top level for the Pico 2. Shows short press, long press and repeat of one button on 3 LEDs
module press_top #(
    parameter CLK_HZ    = 1000,
    parameter LONG_MS   = 1000,
    parameter REPEAT_MS = 200,
    parameter SHOW_MS   = 100        // how long an LED stays lit
) (
    input        clk,
    input        rst,
    input        btn_n,              // GP0. 0 when pressed
    output       led_short,          // GP15 (D1 green)
    output       led_long,           // GP14 (D2 yellow)
    output       led_repeat,         // GP16 (D3 red)
    output [1:0] o_state,            // watched by the test. Not put on a pin
    output [2:0] o_pulse             // watched by the test. One-clock pulses {short, long, repeat}
);
    localparam integer SHOW_CYC = CLK_HZ / 1000 * SHOW_MS;

    wire clean_n;
    wire press_unused;
    wire short_p, long_p, repeat_p;

    debounce #(.N(CLK_HZ / 50)) u_db (       // 6-3. 1/50 s = 20 ms
        .clk(clk), .rst(rst), .btn_n(btn_n), .clean_n(clean_n), .press(press_unused));

    press_fsm #(.CLK_HZ(CLK_HZ), .LONG_MS(LONG_MS), .REPEAT_MS(REPEAT_MS)) u_fsm (
        .clk(clk), .rst(rst), .pressed(~clean_n),
        .short_p(short_p), .long_p(long_p), .repeat_p(repeat_p), .state(o_state));

    pulse_stretch #(.N(SHOW_CYC)) u_s (.clk(clk), .rst(rst), .pulse(short_p),  .out(led_short));
    pulse_stretch #(.N(SHOW_CYC)) u_l (.clk(clk), .rst(rst), .pulse(long_p),   .out(led_long));
    pulse_stretch #(.N(SHOW_CYC)) u_r (.clk(clk), .rst(rst), .pulse(repeat_p), .out(led_repeat));

    assign o_pulse = {short_p, long_p, repeat_p};
endmodule
```

- `clean_n` of `debounce` is 0 when pressed, so it is passed to the state machine as `~clean_n`
- `press` of `debounce` (one clock at the moment of the press) is not used (the state machine looks at **the time during which** the button is held, so `clean_n` is enough).
  The name contains `unused` because the Verilator lint does not report a signal with such a name as "unused" (the default of `--unused-regexp` is `*unused*`)
- `o_state` and `o_pulse` are outputs for the test to watch. They are not assigned to Pico 2 pins

The Verilator lint passes with no warnings (`verilator --lint-only -Wall --top-module press_top press_top.v press_fsm.v pulse_stretch.v debounce.v`,
checked with Verilator 5.042).

## Running it on the Pico 2

The schematic, parts and wiring diagram, the Pico 2 program, the Logic settings and screen, and the check with picoemu are split off into [6-18](18-long-short-press-pico.md). They are all things built on the Pico 2, so this exercise has no figures.

## Run it — simulation on a PC

With the clock at 1 kHz (rising edges at 0.5 ms, 1.5 ms, 2.5 ms and so on), feed in five presses one after another.
Time 0 ms is the first press.

| # | Press | Time | Correct events |
| --- | --- | --- | --- |
| 1 | short press of 300 ms. Bounces 3.1 ms on pressing and 1.4 ms on releasing (the same shape as 6-3) | 0–300 ms | `short` once |
| 2 | long press of 2.5 s. Bounces in the same way | 800–3300 ms | `long` once, `repeat` 7 times |
| 3 | 0.9 s without bounce (just before the 1-second boundary) | 4000–4900 ms | `short` once |
| 4 | 1.1 s without bounce (past the boundary, released before the repeat) | 5500–6600 ms | `long` once |
| 5 | L for only 5 ms (a glitch, not a press) | 7000–7005 ms | nothing |

`repeat` is 7 times in 2 because the 1.5 s held after the first second gives 1.5 s ÷ 0.2 s = 7.5, and the button is released before the 8th.

`tb_press.v`:

```verilog
`timescale 1us / 100ns
// Feed 5 presses with a 1 kHz clock and count short, long and repeat for each press.
// Times are written with the first press (T0 = 100 ms) as 0
module tb_press;
    reg clk;
    reg rst;
    reg btn_n;
    wire led_s, led_l, led_r;
    wire [1:0] st;
    wire [2:0] p;

    press_top #(.CLK_HZ(1000)) dut (
        .clk(clk), .rst(rst), .btn_n(btn_n),
        .led_short(led_s), .led_long(led_l), .led_repeat(led_r), .o_state(st), .o_pulse(p));

    // rising clock edges at 0.5 ms, 1.5 ms, 2.5 ms ...
    initial begin
        clk = 1'b0;
        #500;
        forever begin clk = 1'b1; #500; clk = 1'b0; #500; end
    end

    localparam real T0 = 100000.0;           // 100 ms (in µs)
    integer n_s = 0, n_l = 0, n_r = 0;       // counts for the press being counted now
    integer errors = 0;

    always @(posedge clk) begin
        if (p[2]) begin n_s = n_s + 1; $display("%9.1f ms  short",  ($realtime - T0) / 1000.0); end
        if (p[1]) begin n_l = n_l + 1; $display("%9.1f ms  long",   ($realtime - T0) / 1000.0); end
        if (p[0]) begin n_r = n_r + 1; $display("%9.1f ms  repeat", ($realtime - T0) / 1000.0); end
    end

    always @(led_s or led_l or led_r)
        if (!rst) $display("%9.1f ms    LED short=%b long=%b repeat=%b",
                           ($realtime - T0) / 1000.0, led_s, led_l, led_r);

    // check the counts for each press, then reset them
    task check(input [8*24-1:0] name, input integer s, input integer l, input integer r);
        begin
            if (n_s == s && n_l == l && n_r == r)
                $display("ok   %0s: short %0d long %0d repeat %0d", name, n_s, n_l, n_r);
            else begin
                $display("NG   %0s: short %0d long %0d repeat %0d (want %0d %0d %0d)",
                         name, n_s, n_l, n_r, s, l, r);
                errors = errors + 1;
            end
            n_s = 0; n_l = 0; n_r = 0;
        end
    endtask

    initial begin
        rst = 1'b1; btn_n = 1'b1;
        #2000 rst = 1'b0;                       // release the reset at 2 ms
        #98000;                                 // T0 = 100 ms
        // (1) short press of 300 ms. Bounces 3.1 ms on pressing and 1.4 ms on releasing
        btn_n = 1'b0; #800 btn_n = 1'b1; #800 btn_n = 1'b0; #600 btn_n = 1'b1; #900 btn_n = 1'b0;   // 0-3.1 ms
        #296900 btn_n = 1'b1; #700 btn_n = 1'b0; #700 btn_n = 1'b1;                                  // 300-301.4 ms
        #498600 check("short 300 ms", 1, 0, 0);                                                      // 800 ms
        // (2) long press of 2.5 s. Bounces in the same way
        btn_n = 1'b0; #800 btn_n = 1'b1; #800 btn_n = 1'b0; #600 btn_n = 1'b1; #900 btn_n = 1'b0;   // 800 ms
        #2496900 btn_n = 1'b1; #700 btn_n = 1'b0; #700 btn_n = 1'b1;                                 // 3300 ms
        #698600 check("long 2.5 s", 0, 1, 7);                                                        // 4000 ms
        // (3) just before the boundary: 0.9 s without bounce
        btn_n = 1'b0; #900000 btn_n = 1'b1;
        #600000 check("clean 0.9 s", 1, 0, 0);                                                       // 5500 ms
        // (4) past the boundary: 1.1 s without bounce (a long press, released before the repeat)
        btn_n = 1'b0; #1100000 btn_n = 1'b1;
        #400000 check("clean 1.1 s", 0, 1, 0);                                                       // 7000 ms
        // (5) L for only 5 ms (glitch)
        btn_n = 1'b0; #5000 btn_n = 1'b1;
        #500000 check("glitch 5 ms", 0, 0, 0);
        if (errors == 0) $display("PASS"); else $display("FAIL");
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_press tb_press.v press_top.v press_fsm.v pulse_stretch.v debounce.v
./obj_dir/Vtb_press
```

```text
    322.5 ms  short
    322.5 ms    LED short=1 long=0 repeat=0
    422.5 ms    LED short=0 long=0 repeat=0
ok   short 300 ms: short 1 long 0 repeat 0
   1825.5 ms  long
   1825.5 ms    LED short=0 long=1 repeat=0
   1925.5 ms    LED short=0 long=0 repeat=0
   2025.5 ms  repeat
   2025.5 ms    LED short=0 long=0 repeat=1
   2125.5 ms    LED short=0 long=0 repeat=0
   2225.5 ms  repeat
   2225.5 ms    LED short=0 long=0 repeat=1
   2325.5 ms    LED short=0 long=0 repeat=0
   2425.5 ms  repeat
   2425.5 ms    LED short=0 long=0 repeat=1
   2525.5 ms    LED short=0 long=0 repeat=0
   2625.5 ms  repeat
   2625.5 ms    LED short=0 long=0 repeat=1
   2725.5 ms    LED short=0 long=0 repeat=0
   2825.5 ms  repeat
   2825.5 ms    LED short=0 long=0 repeat=1
   2925.5 ms    LED short=0 long=0 repeat=0
   3025.5 ms  repeat
   3025.5 ms    LED short=0 long=0 repeat=1
   3125.5 ms    LED short=0 long=0 repeat=0
   3225.5 ms  repeat
   3225.5 ms    LED short=0 long=0 repeat=1
   3325.5 ms    LED short=0 long=0 repeat=0
ok   long 2.5 s: short 0 long 1 repeat 7
   4922.5 ms  short
   4922.5 ms    LED short=1 long=0 repeat=0
   5022.5 ms    LED short=0 long=0 repeat=0
ok   clean 0.9 s: short 1 long 0 repeat 0
   6522.5 ms  long
   6522.5 ms    LED short=0 long=1 repeat=0
   6622.5 ms    LED short=0 long=0 repeat=0
ok   clean 1.1 s: short 0 long 1 repeat 0
ok   glitch 5 ms: short 0 long 0 repeat 0
PASS
```

For all five presses, the number of events was correct (run with Verilator 5.042 and 5.048).

- The time of each line is the rising clock edge on which the pulse was read. The LED lights there and goes off 100 ms later
- Short press (1): `short` comes 22.5 ms after the release at 300 ms (the last bounce at 301.4 ms + 21 ms of `debounce` + 1 clock). Only once, despite the bounce
- Long press (2): `long` comes 1025.5 ms after the press at 800 ms (24.5 ms of `debounce` delay with the bounce + 1000 clocks + 1 clock)
- Repeat (2): 7 times, every 200 ms starting 200 ms after `long` (2025.5–3225.5 ms). Nothing after the release (from 3300 ms)
- Around the boundary (3 and 4): 0.9 s is a short press and 1.1 s a long press (released before the repeat, so `repeat` is 0 times).
  With a clean press, `long` comes after 1022.5 ms (21.5 ms of `debounce` + 1000 clocks + 1 clock)
- Glitch (5): shorter than 20 ms, so `debounce` does not accept it

## Values to check

Simulated values. The times read from Logic on hardware (the delays of D1 and D2, the interval of D3, how long they stay lit) are in the "Values to check" of 6-18.

| What to look at | Simulation or design value | Hardware (measure and fill in) |
| --- | --- | --- |
| events from a short press of 300 ms | `short` once, `long` and `repeat` 0 times | |
| events from a long press of 2.5 s | `long` once, `repeat` 7 times, `short` 0 times | |
| the 1-second boundary | 0.9 s is a short press, 1.1 s a long press | |
| events from a 5 ms glitch | 0 | |

## Uses — the timer of 6-7 and the clock of 12-4

- If the setting of 6-7 (99-second timer) counts each of `short`, `long` and `repeat` as "+1 second",
  a tap advances by one, and holding advances 5 per second from 1 s on (`press_fsm` stays as it is; the 3 pulses go to the adder side)
- The time setting of the clock of 12-4 (`button.v`) counts only once even if the button is held. Replace it with `debounce` and `press_fsm`, and a long press advances quickly

## Verification by simulation (including items out of scope)

The 3 `.v` files and the test `tb_press` of the text were extracted and run again with Verilator 5.042 (`debounce.v` is `sim/03-debounce.v` of 6-3).
The sources are `sim/06-long-short-press.v` (`press_fsm`), `-stretch.v`, `-top.v` and `-tb.v`. `tb_press` was also run with Verilator 5.048 of `sfa-dev:local` (`verilator --binary --timing`).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`--top-module press_top`, `-Wall`) | no warnings | 0 warnings | Agrees |
| events of the 5 presses | short press 1, long press 1 + repeat 7, short press at 0.9 s, long press at 1.1 s, glitch 0 | all `ok`, `PASS` | Agrees |
| simulation output (39 lines, 5.042 and 5.048) | as in the `text` block of the text | all 39 lines the same in both (times and LED on/off too), `PASS` | Agrees |
| short press, from the release until `short` | 22.5 ms (21.1 ms from the last bounce at 301.4 ms) | 322.5 − 300 = 22.5 ms, 322.5 − 301.4 = 21.1 ms | Agrees |
| long press, from the press until `long` | 1025.5 ms (with bounce), 1022.5 ms (without) | 1825.5 − 800 = 1025.5 ms, 6522.5 − 5500 = 1022.5 ms | Agrees |
| interval and count of `repeat` | 7 times, every 200 ms | 7 times from 2025.5 to 3225.5 ms, 200 ms apart | Agrees |

## Sources

Original work. The debouncer `debounce.v` is from 6-3 and the way of writing the state machine from 6-1.
The default of Verilator's `--unused-regexp` is in the Verilator documentation,
[Verilator Arguments](https://verilator.org/guide/latest/exe_verilator.html#cmdoption-unused-regexp).
