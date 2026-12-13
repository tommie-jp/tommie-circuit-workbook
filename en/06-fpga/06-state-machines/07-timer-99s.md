---
book: fpga
chapter: 6
id: 6-7
title: 99-second timer — three states (set, count, ring), buzzer at 0
tier: 100
source: 自作
board: —
device: SIM
ja: 3a5d6d74fcf6f4eb78e15b5c9e67b837b9680112
---

# 6-7 99-second timer — three states (set, count, ring), buzzer at 0

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint with 0 warnings. A self-checking test in a PC
> simulation confirms set → count → ring at 0 → back after 30 seconds, pause, fast advance on a long press, and the stop at 99.
> The "Values to check" are design values and simulation values, not measured values.

This exercise puts the parts of Chapter 2 and Chapter 6 into one unit and makes a **99-second timer like a kitchen timer**.
"+" sets the seconds, "Start/Stop" starts the count, and the buzzer sounds at 0.
It is the third step of the clock-and-timer line (2-7 → 2-9 → this exercise → the clock of 12-4).

| Part | Exercise | Role in this exercise |
| --- | --- | --- |
| Fixed clock | 5-7 | Runs at **1 kHz (1 clock = 1 ms)**. One second is 1000 clocks |
| Decimal counter and carry | 2-9 | Holds the remaining seconds as two decimal digits (the same as `digit` in [the clock of 12-4](../12-projects/04-clock.md)) |
| 7-segment decoder | 1-8 | Turns 0–9 into a–g (`seg7dec.v` of 12-4 as it is) |
| Debouncing | [6-3](03-debounce.md) | Accepts each of the two buttons after 20 ms of steady level (`debounce.v` as it is) |
| Repeat on a long press | 6-6 | Fast advance of "+" |
| State machine | 6-1 | Three states: set, count, ring |

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| States | Three: set (`SET`), count (`RUN`), ring (`RING`) | Enough to describe how a kitchen timer behaves |
| "+" (SW1) | Works only in `SET`. +1 s at the moment of the press; when held, +1 s every 0.1 s from 0.5 s on. **Stops at 99** (never 100) | Two digits, so 99 is the limit. Uses the long-press idea of 6-6 |
| "Start/Stop" (SW2) | `SET` → `RUN` (does not start at 00), `RUN` → `SET` (pause; the remaining seconds stay), `RING` → `SET` (stop) | Two buttons are enough |
| On reaching 0 | Enters `RING`, sounds for 0.5 s and rests for 0.5 s. **After 30 seconds of ringing it returns to `SET` by itself** (`RING_S`) | It does not ring forever when nobody notices |
| On return from `RING` | The display shows `00` | No circuit is added to remember the seconds set before (kept small for an Introductory exercise) |
| Buzzer | **Passive piezo sounder Murata PKM13EPYH4000-A0** driven directly from a GPIO. The tone frequency is `parameter TONE_HZ` | A type without an oscillator circuit, so it sounds at the frequency the circuit makes. The current is small (6-19), and no resistor or transistor is needed |
| Tone frequency | **500 Hz** in this exercise | The clock is 1 kHz, so the highest square wave is 500 Hz, toggling every clock |

The display (two 7-segment digits driven directly), the power supply, the resonance and loudness of the sounder, and the current are in 6-19.

## State diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/07-timer-99s.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 Three states SET, RUN, RING. The buttons are "+" and "Start/Stop" (SS)

[*] --> SET : reset (00)
SET --> SET : "+" adds 1 s\n(held: every 0.1 s, stops at 99)
SET --> RUN : SS (if not 00)
RUN --> SET : SS (pause)
RUN --> RUN : −1 s every 1 s
RUN --> RING : 01 becomes 00
RING --> SET : SS, or 30 s of ringing
@enduml
```

</details>

- The state is the 2 bits of `state`. The remaining seconds (`tens` and `ones`) and the clock count within one second (`ms`) are data attached to the state, in the same role as `timer` of 6-1
- `ms` starts counting from 0 on the clock that enters `RUN` and takes off 1 s on the clock after 999, so the first second goes exactly 1 s after the press
- A pause resets `ms` to 0, so on resuming that second is counted again (at most 1 s longer in total)
- In `RING`, `rang` goes up by 1 every second, and the machine returns to `SET` at the end of the second in which it reaches 30

## Verilog

There are four modules (`timer99`, `key_repeat`, `seg7dec` and `debounce` of 6-3; the test `tb_timer99` is not counted), one module per file. `debounce.v` is a copy of the code block of 6-3. `seg7dec.v` has the same content as in 12-4, but it is given here because this exercise is read first.

### timer99.v — the body of the timer

```verilog
// 99-second timer. Three states: set (SET), count (RUN), ring (RING)
module timer99 #(
    parameter CLK_HZ  = 1000,        // the clock fixed in 5-7. 1 clock = 1 ms
    parameter TONE_HZ = 500,         // buzzer tone. A 1 kHz clock can make up to 500 Hz
    parameter RING_S  = 30,          // seconds of ringing before returning to SET
    parameter DEB_MS  = 20,          // debounce length (6-3)
    parameter LONG_MS = 500,         // time held on "+" before repeating starts (6-6)
    parameter REP_MS  = 100          // repeat interval
) (
    input        clk,
    input        rst,
    input        btn_plus_n,         // "+". 0 when pressed
    input        btn_ss_n,           // "Start/Stop". 0 when pressed
    output [6:0] seg_tens,           // {g, f, e, d, c, b, a} of the tens digit. 1 lights
    output [6:0] seg_ones,           // ones digit
    output       buzzer,             // to the piezo sounder. 0 while silent
    output       sec,                // 1 only in the first half of each second in RUN (AD3 measures the second)
    output [1:0] o_state,            // for the test. Not on a pin
    output [7:0] o_count             // remaining seconds {tens, ones}. For the test
);
    localparam MS     = CLK_HZ / 1000;             // clocks per 1 ms
    localparam SEC_W  = $clog2(CLK_HZ);
    localparam [SEC_W-1:0] SEC_LAST = CLK_HZ[SEC_W-1:0] - 1'b1;
    localparam [SEC_W-1:0] SEC_HALF = CLK_HZ[SEC_W:1];   // CLK_HZ / 2
    localparam HALF   = (CLK_HZ / (2 * TONE_HZ) > 0) ? CLK_HZ / (2 * TONE_HZ) : 1;
    localparam TONE_W = (HALF > 1) ? $clog2(HALF) : 1;
    localparam [TONE_W-1:0] TONE_LAST = HALF[TONE_W-1:0] - 1'b1;
    localparam RING_W = $clog2(RING_S + 1);
    localparam [RING_W-1:0] RING_LAST = RING_S[RING_W-1:0] - 1'b1;

    localparam [1:0] SET = 2'd0, RUN = 2'd1, RING = 2'd2;

    // Buttons: debounce (6-3), and repeat on a long press of "+" only (6-6)
    wire plus_clean_n, plus_press, ss_press, plus_step;
    debounce #(.N(DEB_MS * MS)) u_db_plus (
        .clk(clk), .rst(rst), .btn_n(btn_plus_n), .clean_n(plus_clean_n), .press(plus_press));
    /* verilator lint_off PINCONNECTEMPTY */    // Start/Stop uses only the moment of the press
    debounce #(.N(DEB_MS * MS)) u_db_ss (
        .clk(clk), .rst(rst), .btn_n(btn_ss_n), .clean_n(), .press(ss_press));
    /* verilator lint_on PINCONNECTEMPTY */
    key_repeat #(.LONG(LONG_MS * MS), .REP(REP_MS * MS)) u_rep (
        .clk(clk), .rst(rst), .clean_n(plus_clean_n), .press(plus_press), .step(plus_step));

    reg [1:0]        state;
    reg [3:0]        tens, ones;     // remaining seconds as two decimal digits (held as in 12-4)
    reg [SEC_W-1:0]  ms;             // clock count within one second
    reg [RING_W-1:0] rang;           // seconds since ringing started
    reg [TONE_W-1:0] tone_cnt;
    reg              tone;

    wire sec_end  = (ms == SEC_LAST);              // last clock of the second
    wire is_zero  = (tens == 4'd0) && (ones == 4'd0);
    wire is_99    = (tens == 4'd9) && (ones == 4'd9);
    wire is_one   = (tens == 4'd0) && (ones == 4'd1);

    // +1 in SET (stops at 99), -1 every second in RUN. Ones 9 -> 0 carries into tens, 0 -> 9 borrows
    wire up   = (state == SET) && plus_step && !is_99;
    wire down = (state == RUN) && sec_end;

    always @(posedge clk)
        if (rst) begin
            state <= SET;
            tens  <= 4'd0;
            ones  <= 4'd0;
        end else begin
            if (up) begin
                if (ones == 4'd9) begin ones <= 4'd0; tens <= tens + 4'd1; end
                else              ones <= ones + 4'd1;
            end else if (down) begin
                if (ones == 4'd0) begin ones <= 4'd9; tens <= tens - 4'd1; end
                else              ones <= ones - 4'd1;
            end

            case (state)
                SET:  if (ss_press && !is_zero) state <= RUN;         // does not start at 00
                RUN:  if (ss_press)             state <= SET;         // pause (remaining seconds stay)
                      else if (down && is_one)  state <= RING;        // end of the second that turns 01 into 00
                RING: if (ss_press || (sec_end && rang == RING_LAST)) state <= SET;
                default:                        state <= SET;
            endcase
        end

    // Count the second. Held at 0 in SET; counting starts on entering RUN and RING
    always @(posedge clk)
        if (rst || state == SET || (state == RUN && ss_press)) ms <= {SEC_W{1'b0}};
        else if (sec_end)                                       ms <= {SEC_W{1'b0}};
        else                                                    ms <= ms + 1'b1;

    always @(posedge clk)
        if (rst || state != RING) rang <= {RING_W{1'b0}};
        else if (sec_end)         rang <= rang + 1'b1;

    // Tone: a square wave toggling every HALF clocks. At 1 kHz it toggles every clock, giving 500 Hz
    always @(posedge clk)
        if (rst || state != RING) begin
            tone_cnt <= {TONE_W{1'b0}};
            tone     <= 1'b0;
        end else if (tone_cnt == TONE_LAST) begin
            tone_cnt <= {TONE_W{1'b0}};
            tone     <= ~tone;
        end else
            tone_cnt <= tone_cnt + 1'b1;

    wire half1 = (ms < SEC_HALF);                  // first half of the second
    assign buzzer = tone & half1;                  // sound 0.5 s, rest 0.5 s
    assign sec    = (state == RUN) && half1;

    seg7dec u_tens (.n(tens), .seg(seg_tens));
    seg7dec u_ones (.n(ones), .seg(seg_ones));

    assign o_state = state;
    assign o_count = {tens, ones};
endmodule
```

- `tens` and `ones` are the tens and ones digits of the remaining seconds. As with `digit` in 12-4, each digit is held as a 4-bit decimal value. Counting up, the ones digit goes from 9 back to 0 and the tens digit goes up by 1 (carry);
  counting down, it goes from 0 back to 9 and the tens digit goes down by 1 (borrow). 12-4 only counts up, so the downward direction is added
- `up` is "+" only in `SET`. At 99 (`is_99`) it does not count up. `down` is only the end of a second (`sec_end`) in `RUN`
- `RUN` moves to `RING` on the same clock that turns `01` into `00` (`down && is_one`)
- `half1` is the first half of the second (`ms` is 0–499). In `RING` it makes the 0.5 s on, 0.5 s off pattern; in `RUN` it goes out on `sec`
- The tone is made by toggling `tone` every `HALF = CLK_HZ / (2 × TONE_HZ)` clocks (at 1 kHz and 500 Hz, `HALF` = 1, a toggle every clock)
- All lengths are `parameter`s (`TONE_HZ`, `RING_S`, `DEB_MS`, `LONG_MS`, `REP_MS`) written in ms or Hz, so they do not change when `CLK_HZ` changes
- `o_state` and `o_count` are outputs for the test and do not go to pins

### key_repeat.v — repeat on a long press of "+"

```verilog
// One pulse at the press; after LONG clocks of holding, step is 1 for one clock every REP clocks
module key_repeat #(
    parameter LONG = 500,            // until repeating starts (0.5 s at 1 kHz)
    parameter REP  = 100             // repeat interval (0.1 s at 1 kHz; 10 times a second)
) (
    input      clk,
    input      rst,
    input      clean_n,              // debounced value (0 when pressed)
    input      press,                // one clock at the moment of the press
    output     step
);
    localparam W = $clog2(LONG + 1);
    localparam [W-1:0] LONG_LAST = LONG[W-1:0] - 1'b1;
    localparam [W-1:0] REP_LAST  = REP[W-1:0] - 1'b1;

    reg [W-1:0] hold;                // clocks since the press, or since the previous repeat
    reg         fast;                // 1 once repeating has started
    reg         rep;

    always @(posedge clk)
        if (rst || clean_n || press) begin
            hold <= {W{1'b0}};
            fast <= 1'b0;
            rep  <= 1'b0;
        end else if (hold == (fast ? REP_LAST : LONG_LAST)) begin
            hold <= {W{1'b0}};
            fast <= 1'b1;
            rep  <= 1'b1;
        end else begin
            hold <= hold + 1'b1;
            rep  <= 1'b0;
        end

    assign step = press | rep;
endmodule
```

- `step` is 1 for one clock at the moment of the press (`press`), once after `LONG` clocks (0.5 s) of holding, and then once every `REP` clocks (0.1 s)
- Releasing (`clean_n` is 1) restarts the count. It looks at the value after debouncing, so a bounce does not start the repeat
- `press_fsm` of 6-6 gives a short press **at the release** to tell it apart from a long press. The "+" of the timer should advance at the moment of the press, so this is a small form that does not tell them apart.
  The repeat idea is the same as in 6-6

### seg7dec.v — 0–9 to a–g (same as 12-4)

```verilog
// Turn 0 to 9 into a-g of a 7-segment display (same as 1-8 and 12-4). 1 lights
module seg7dec (
    input      [3:0] n,
    output reg [6:0] seg    // {g, f, e, d, c, b, a}
);
    always @(*)
        case (n)
            4'd0:    seg = 7'b0111111;
            4'd1:    seg = 7'b0000110;
            4'd2:    seg = 7'b1011011;
            4'd3:    seg = 7'b1001111;
            4'd4:    seg = 7'b1100110;
            4'd5:    seg = 7'b1101101;
            4'd6:    seg = 7'b1111101;
            4'd7:    seg = 7'b0000111;
            4'd8:    seg = 7'b1111111;
            4'd9:    seg = 7'b1101111;
            default: seg = 7'b0000000;
        endcase
endmodule
```

The Verilator lint gives 0 warnings (`verilator --lint-only -Wall --top-module timer99 timer99.v debounce.v key_repeat.v seg7dec.v`).
Adding `-GCLK_HZ=27000000 -GTONE_HZ=4000` still gives 0.

## Run it — simulation on a PC

`CLK_HZ` is set to 1000 so that one clock counts as 1 ms, and each press bounces every 1 ms for the first 5 ms.
`expect_st` gives a pass or fail on the state and the remaining seconds (3-3). The order is as follows.

1. Pressing Start at `00` does not start the count
2. Three short presses of "+" give `03`; then holding it for 2 s gives `20`
3. Start begins the count; 5.5 s later it shows `15`. The rising edges of `sec` are 1000 ms apart
4. Start/Stop pauses; after 3 s it still shows `15`. Pressing again resumes the count, and `RING` comes 15 s later
5. In the first 1 s of ringing, `buzzer` rises 250 times, 2 ms apart (500 Hz). It sounds 0.5 s and rests 0.5 s, so half of 500
6. After 30 s of ringing it returns to `SET`, shows `00`, and `buzzer` is 0
7. Holding "+" for 12 s stops at `99`; one more press still gives `99`
8. It counts 99 s and enters `RING`. Start/Stop stops it while it rings

```verilog
// With CLK_HZ = 1000 (1 clock = 1 ms), run set -> count -> ring at 0 -> back after 30 s, and report pass or fail
module tb_timer99;
    reg clk = 0;
    reg rst = 1;
    reg plus_n = 1;
    reg ss_n   = 1;
    wire [6:0] seg_tens, seg_ones;
    wire       buzzer, sec;
    wire [1:0] state;
    wire [7:0] count;
    integer errors = 0;
    integer now = 0;                         // current time in ms

    timer99 #(.CLK_HZ(1000), .TONE_HZ(500), .RING_S(30)) u (
        .clk(clk), .rst(rst), .btn_plus_n(plus_n), .btn_ss_n(ss_n),
        .seg_tens(seg_tens), .seg_ones(seg_ones), .buzzer(buzzer), .sec(sec),
        .o_state(state), .o_count(count));

    always #1 clk = ~clk;                    // 1 period = 2 time units, taken as 1 ms
    always @(posedge clk) now <= now + 1;

    task ms(input integer n);
        repeat (n) @(posedge clk);
    endtask

    task expect_st(input [1:0] want_state, input [7:0] want_count, input [8*28-1:0] what);
        if (state !== want_state || count !== want_count) begin
            $display("NG %0s: state=%0d count=%h (want %0d %h)", what, state, count, want_state, want_count);
            errors = errors + 1;
        end else
            $display("ok %0s: state=%0d count=%h", what, state, count);
    endtask

    // Press, wait n ms, release. The first 5 ms of the press bounce every 1 ms
    task push(input integer which, input integer n);
        integer i;
        begin
            for (i = 0; i < 5; i = i + 1) begin
                if (which == 0) plus_n = i[0]; else ss_n = i[0];
                ms(1);
            end
            if (which == 0) plus_n = 0; else ss_n = 0;
            ms(n);
            if (which == 0) plus_n = 1; else ss_n = 1;
            ms(50);
        end
    endtask

    localparam PLUS = 0, SS = 1;
    localparam [1:0] SET = 0, RUN = 1, RING = 2;

    // Print the time when the state changes
    reg [1:0] last_state = 0;
    integer t_run = 0, t_ring = 0, t_set = 0;
    always @(posedge clk) begin
        if (state !== last_state) begin
            $display("   %7d ms  state %0d -> %0d  count=%h", now, last_state, state, count);
            if (state == RUN)  t_run  = now;
            if (state == RING) t_ring = now;
            if (state == SET && last_state == RING) t_set = now;
        end
        last_state <= state;
    end

    // Spacing of the rising edges of sec, and the number and spacing of buzzer rising edges
    integer sec_last = 0, sec_gap = 0, bz_rises = 0, bz_last = 0, bz_gap = 0;
    reg sec_d = 0, bz_d = 0;
    always @(posedge clk) begin
        sec_d <= sec;
        bz_d  <= buzzer;
        if (sec && !sec_d) begin sec_gap = now - sec_last; sec_last = now; end
        if (buzzer && !bz_d) begin bz_rises = bz_rises + 1; bz_gap = now - bz_last; bz_last = now; end
    end

    initial begin
        ms(3); rst = 0; ms(10);
        expect_st(SET, 8'h00, "after reset");
        push(SS, 100);   expect_st(SET, 8'h00, "start at 00 is ignored");

        push(PLUS, 100); push(PLUS, 100); push(PLUS, 100);
        expect_st(SET, 8'h03, "plus x3 (short)");
        push(PLUS, 2000);                                   // hold 2 s
        expect_st(SET, 8'h20, "plus held 2 s");

        push(SS, 100);                                      // to RUN (enters about 25 ms after the press)
        ms(5370);        expect_st(RUN, 8'h15, "run 5.5 s");
        $display("   sec period %0d ms", sec_gap);
        if (sec_gap != 1000) begin $display("NG sec period"); errors = errors + 1; end

        push(SS, 100);   expect_st(SET, 8'h15, "pause");
        ms(3000);        expect_st(SET, 8'h15, "pause 3 s later");
        push(SS, 100);                                      // press again to resume
        ms(15000);       expect_st(RING, 8'h00, "0 -> ring");
        $display("   RUN -> RING %0d ms", t_ring - t_run);
        if (t_ring - t_run != 15000) begin $display("NG run length"); errors = errors + 1; end

        bz_rises = 0;
        ms(1000);
        $display("   buzzer: %0d rises in 1 s, period %0d ms", bz_rises, bz_gap);
        if (bz_rises != 250 || bz_gap != 2) begin $display("NG buzzer"); errors = errors + 1; end

        ms(29500);       expect_st(SET, 8'h00, "back to SET after 30 s");
        $display("   rang %0d ms", t_set - t_ring);
        if (t_set - t_ring != 30000) begin $display("NG ring length"); errors = errors + 1; end
        if (buzzer !== 1'b0) begin $display("NG buzzer stays on"); errors = errors + 1; end

        push(PLUS, 12000);                                  // hold 12 s: stops at 99
        expect_st(SET, 8'h99, "plus held 12 s stops at 99");
        push(PLUS, 100); expect_st(SET, 8'h99, "plus at 99");

        push(SS, 100);   ms(100000);                        // count 99 s and ring
        expect_st(RING, 8'h00, "99 s -> ring");
        push(SS, 100);   expect_st(SET, 8'h00, "stop while ringing");

        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d", errors);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_timer99 tb_timer99.v timer99.v debounce.v key_repeat.v seg7dec.v
./obj_dir/Vtb_timer99
```

```text
ok after reset: state=0 count=00
ok start at 00 is ignored: state=0 count=00
ok plus x3 (short): state=0 count=03
ok plus held 2 s: state=0 count=20
      2714 ms  state 0 -> 1  count=20
ok run 5.5 s: state=1 count=15
   sec period 1000 ms
      8239 ms  state 1 -> 0  count=15
ok pause: state=0 count=15
ok pause 3 s later: state=0 count=15
     11394 ms  state 0 -> 1  count=15
     26394 ms  state 1 -> 2  count=00
ok 0 -> ring: state=2 count=00
   RUN -> RING 15000 ms
   buzzer: 250 rises in 1 s, period 2 ms
     56394 ms  state 2 -> 0  count=00
ok back to SET after 30 s: state=0 count=00
   rang 30000 ms
ok plus held 12 s stops at 99: state=0 count=99
ok plus at 99: state=0 count=99
     69259 ms  state 0 -> 1  count=99
    168259 ms  state 1 -> 2  count=00
ok 99 s -> ring: state=2 count=00
    169414 ms  state 2 -> 0  count=00
ok stop while ringing: state=0 count=00
PASS
```

Every test is ok and the result is `PASS` (run with Verilator 5.042 and 5.048). The lines with only numbers are the times at which the state changed; `state` 0 is `SET`, 1 is `RUN` and 2 is `RING`.

- `20` in `plus held 2 s`: the long press added 17 to the `03` of the three short presses. 1 at the moment of the press, 1 at 0.5 s, and 15 at every 0.1 s from 0.6 to 2.0 s
- After the pause, 15 000 ms pass from resuming to `RING` (`RUN -> RING`). Exactly the remaining 15 s
- 30 000 ms pass from the start of ringing to the return to `SET` (`rang`)
- `plus held 12 s`: by calculation it would advance more than 100 times, but it stopped at `99`

The delay from pressing Start to the start of counting is 22.5 ms for a press without bounce (a separate short test; the rising edges of the clock are at 0.5 ms, 1.5 ms, …).
That is the two-stage input register of the debouncer (2 ms) plus the check for 20 ms of steady level.

## Building it and running it on the Pico 2

The schematic, parts, choice of resistors and wiring diagram are in [6-19](19-timer-99s-wiring.md); the Pico 2 program, the settings and screen of the AD3 Logic, and the check with picoemu are in [6-17](17-timer-99s-pico.md). All of these are things to build and measure, so this exercise has no wiring diagram, AD3 figure or Logic figure.

## Values to check

Design values and simulation values (not measured on hardware; add them to the table when you read them). The values read with Logic are in 6-17; the current and loudness are in 6-19.

| Measure | Design value / simulation | Where it came from | Hardware (measure and write in) |
| --- | --- | --- | --- |
| From 15 s to `RING` | 15.000 s | test | |
| Length of `RING` (when not pressed) | returns to `SET` at 30.000 s | test | |
| Long press of "+" | once at 0.5 s, then every 0.1 s (+17 in 2 s) | test | |
| Pressing "+" at 99 | stays at 99 | test | |

## Verification by simulation (including items out of scope)

The three `.v` files of the text and the test `tb_timer99` were extracted and run again with Verilator 5.042 (`debounce.v` is `sim/03-debounce.v` of 6-3).
The sources are `sim/07-timer-99s.v` (`timer99`), `-key-repeat.v`, `-seg7dec.v` and `-tb.v`. The "separate short test" (the 22.5 ms start delay) was rewritten as `sim/07-timer-99s-start-tb.v` (pressed at 300 ms). `tb_timer99` was also run with Verilator 5.048 in `sfa-dev:local`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 warnings | Agrees |
| lint (`-GCLK_HZ=27000000 -GTONE_HZ=4000`) | 0 warnings | 0 warnings | Agrees |
| Test output (26 lines) | `PASS`, state changes at 2714, 8239, 11394, 26394, 56394, 69259, 168259, 169414 ms | all 26 lines the same | Agrees |
| Period of `SEC` | 1000 ms | 1000 ms | Agrees |
| From 15 s to `RING` | 15 000 ms | 15 000 ms | Agrees |
| Length of `RING` | 30 000 ms | 30 000 ms | Agrees |
| Buzzer | 250 rising edges in 1 s, period 2 ms | 250, 2 ms | Agrees |
| From pressing Start to the start of counting | 22.5 ms | 322.5 ms (pressed at 300 ms) = 22.5 ms | Agrees |
| First rising edge of the buzzer | 1 ms after entering `RING` | `RING` at 1322.5 ms, first rising edge at 1323.5 ms | Agrees |
| Long press of "+" (+17 in 2 s), stop at 99 | `20`, stays `99` | as the test's `ok` lines show | Agrees |

Not verified:

- Writing to the Pico 2, lighting the 7-segment display, the sound of the buzzer, measurement with the AD3 (6-17, 6-19)

## Sources

Original work.

- Driving and resonant frequency of the PKM13EPYH4000-A0: Murata Manufacturing Product Search Data Sheet (2024-05-28). Akizuki Denshi [catalog code P-04118](https://akizukidenshi.com/catalog/g/g104118/) (the table of values is in 6-19)
