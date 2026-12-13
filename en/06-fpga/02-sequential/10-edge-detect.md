---
book: fpga
chapter: 2
id: 2-10
title: Rising-edge detection — making a 1-clock pulse
tier: 100
source: 自作
board: —
device: SIM
ja: 67139ce2671c10ee4b78e675ebec2765089e4616
---

# 2-10 Rising-edge detection — making a 1-clock pulse

The signal of a push button or a switch stays 1 the whole time it is pressed. Connect it directly to the enable of a counter and
the counter keeps counting while the button is held. What you want is "only once, at the instant it is pressed".

The way to make it is to compare the present signal with **the signal delayed by 1 clock**.
If it is 1 now and was 0 one clock ago, it has just risen. That gives a signal that is 1 for just 1 clock.
In the same way you can get the falling edge (0 now, 1 one clock ago).

This "1-clock pulse" can be used as the enable of 2-5. Connect it to `up` of 2-8 and you get a counter that counts one per press.

Nothing is built in this exercise, so it has no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/10-edge-detect.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 A D-FF delays in by 1 clock (in_d), compared with the present in. rise is "1 now, 0 before", fall is "0 now, 1 before"

rectangle "in" as IN
rectangle "D-FF\n(delay by 1 clock)" as FF #FFF8E1
rectangle "in & ~in_d" as RISE #E6F4EA
rectangle "~in & in_d" as FALL #E6F4EA
rectangle "rise" as OR
rectangle "fall" as OF

IN --> FF : in
FF --> RISE : in_d
FF --> FALL : in_d
IN --> RISE : in
IN --> FALL : in
RISE --> OR
FALL --> OF
@enduml
```

</details>

## Verilog

```verilog
// edge_detect.v
module edge_detect (
    input  clk,
    input  rst,
    input  in,
    output rise,
    output fall
);
    reg in_d;    // in one clock ago

    always @(posedge clk)
        if (rst) in_d <= 1'b0;
        else     in_d <= in;

    assign rise =  in & ~in_d;
    assign fall = ~in &  in_d;
endmodule
```

- `in_d` is one D-FF. It takes in `in` at every rising edge, so `in_d` is always "`in` one clock ago"
- `rise` and `fall` are combinational expressions, not flip-flops. When `in` changes, `rise` becomes 1 within that same clock, and at the next rising edge `in_d` catches up and `rise` goes back to 0
- During reset `in_d` is 0. If `in` is already 1 when the reset is released, one `rise` comes out right after the release. To avoid it, make the reset value of `in_d` match `in`
- `in` is assumed to be **a signal synchronous to the clock**. Do not feed a push-button signal from outside straight in. A signal that changes regardless of the clock must first pass through 2 stages of flip-flops (9-2). Also, the fine bouncing when the button is pressed (contact bounce) is not removed by this circuit (6-3)

## Run it

```verilog
// tb_edge_detect.v
module tb_edge_detect;
    reg  clk;
    reg  rst;
    reg  in;
    wire rise;
    wire fall;
    integer n_rise;
    integer n_fall;

    edge_detect u (.clk(clk), .rst(rst), .in(in), .rise(rise), .fall(fall));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    // count rise and fall just before each rising edge
    always @(posedge clk) begin
        if (rst) begin
            n_rise <= 0;
            n_fall <= 0;
        end else begin
            if (rise) n_rise <= n_rise + 1;
            if (fall) n_fall <= n_fall + 1;
        end
    end

    // in changes 1 us after a rising edge (a signal synchronous to the clock)
    task hold(input v, input integer clocks);
        begin
            in = v;
            repeat (clocks) @(posedge clk);
            #1;
        end
    endtask

    initial begin
        $dumpfile("edge_detect.vcd");
        $dumpvars(0, tb_edge_detect);
        rst = 1; in = 0;
        #12 rst = 0;                  // 12 us: release before the rising edge (15)
        @(posedge clk); #1;           // 1 us after 15 us
        hold(0, 2);
        hold(1, 6);                   // a long 1: only one rise
        hold(0, 3);
        hold(1, 1);                   // a 1 that lasts only 1 clock
        hold(0, 2);
        hold(1, 3);
        hold(0, 3);
        #20;
        $display("rise pulses=%0d fall pulses=%0d", n_rise, n_fall);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall edge_detect.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_edge_detect edge_detect.v tb_edge_detect.v
./obj_dir/Vtb_edge_detect
```

The `-Wall` lint passed with 0 warnings. With `in` held at 1 for 3 different lengths, 6 clocks, 1 clock and 3 clocks, `rise` and `fall` came out this many times.

```text
rise pulses=3 fall pulses=3
```

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/10-edge-detect.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 IN held at 1 gives one RISE and one FALL
device: generic
time: 24us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0 165us=1 170us=0 175us=1 180us=0 185us=1 190us=0 195us=1 200us=0 205us=1 210us=0 215us=1 220us=0 225us=1 230us=0 235us=1
  IN: edges 0s=0 36us=1 96us=0 126us=1 136us=0 156us=1 186us=0
  RISE: edges 0s=0 36us=1 45us=0 126us=1 135us=0 156us=1 165us=0
  FALL: edges 0s=0 96us=1 105us=0 136us=1 145us=0 186us=1 195us=0
cursors: [40us, 100us]
```

</details>

## Values to check (values obtained by running the simulation)

| IN became 1 | How long IN was 1 | RISE width | IN became 0 | FALL width |
| --- | --- | --- | --- | --- |
| 36 µs | 6 clocks (60 µs) | 9 µs (36 µs to 45 µs) | 96 µs | 9 µs (96 µs to 105 µs) |
| 126 µs | 1 clock (10 µs) | 9 µs (126 µs to 135 µs) | 136 µs | 9 µs (136 µs to 145 µs) |
| 156 µs | 3 clocks (30 µs) | 9 µs (156 µs to 165 µs) | 186 µs | 9 µs (186 µs to 195 µs) |

- At cursor X1 = 40 µs in Fig. 2, IN = 1, RISE = 1, FALL = 0. At X2 = 100 µs, IN = 0, RISE = 0, FALL = 1
- Even when IN is 1 for 6 clocks, RISE comes once, for only 9 µs. Whatever the length, the number of pulses equals the number of changes of IN: 3
- RISE is 9 µs wide, not 10 µs, because the testbench changes IN 1 µs after a rising edge. The time from the change of IN to the next rising edge is the width. For a signal made inside the FPGA by a flip-flop on the same clock, the change comes almost at the same time as the rising edge, so the width is almost 1 clock
- An IN that lasts only 1 clock (126 µs to 136 µs) still gets one rising edge and one falling edge detected. An IN shorter than 1 clock does not span the time of a rising edge, so it cannot be detected

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/10-edge-detect.v` and the testbench in `sim/10-edge-detect-tb.v`. The waveforms of the figure (the `edges` of the logic fence) were compared one by one with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | 0 warnings | 0 warnings | Agrees |
| number of rise and fall | 3 and 3 | `rise pulses=3 fall pulses=3` | Agrees |
| width of RISE and FALL | 9 µs | 9 µs (CLK, IN, RISE, FALL match the `edges` of Fig. 2) | Agrees |

## Sources

Original work. "Detect a change by comparing with the value one clock ago" is the usual practice in synchronous circuits.

See also: [Signal edge (Wikipedia)](https://en.wikipedia.org/wiki/Signal_edge)
