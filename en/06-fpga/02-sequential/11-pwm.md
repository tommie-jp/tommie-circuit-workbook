---
book: fpga
chapter: 2
id: 2-11
title: PWM — a counter and a comparator
tier: 100
source: 自作
board: —
device: SIM
ja: 798b9bbe7d4406409fd728c0e8bd457044ff1209
---

# 2-11 PWM — a counter and a comparator

To change the brightness of an LED or the speed of a motor, instead of changing the output voltage, **switch quickly between 1 and 0 and change the share of 1**.
This is PWM (pulse-width modulation). The share of time that is 1 in one period is called the duty.
With a duty of 25 %, the output is 1 for only 1 clock in 4 and 0 for the other 3 clocks.

It is made of two things: the counter of 2-4 and a circuit that compares numbers (a comparator). The counter counts from 0 to (period − 1),
and the output is 1 only while `counter value < duty` holds. A larger duty makes the time at 1 longer.

Nothing is built in this exercise, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/11-pwm.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The counter cnt repeats 0 to 7 every period, and out is 1 only while cnt < duty

rectangle "clk" as CLK
rectangle "counter cnt\n(3 bits, 0 to 7)" as CNT #FFF8E1
rectangle "comparator\ncnt < duty" as CMP #E6F4EA
rectangle "duty[3:0]\n(0 to 8)" as DUTY
rectangle "out" as OUT

CLK --> CNT
CNT --> CMP : cnt
DUTY --> CMP : duty
CMP --> OUT
@enduml
```

</details>

## Verilog

```verilog
// pwm.v
module pwm #(
    parameter W = 3
) (
    input          clk,
    input          rst,
    input  [W:0]   duty,
    output         out
);
    reg [W-1:0] cnt;

    assign out = ({1'b0, cnt} < duty);

    always @(posedge clk)
        if (rst) cnt <= {W{1'b0}};
        else     cnt <= cnt + 1'b1;
endmodule
```

- The period is 2 to the power `W` clocks. With `W = 3` it is 8 clocks. The counter has 3 bits and goes back to 0 by itself when it has counted to the end (2-4)
- `duty` has `W + 1` bits and can be set from 0 to 2^W (= 8). 0 is always 0 and 8 is always 1 (100 %).
  With only `W` bits, 100 % cannot be made (8 does not fit in 3 bits)
- `{1'b0, cnt}` adds one 0 at the top so that the width matches `duty` for the comparison. Lint warns if the widths differ
- The output `out` is a combinational expression from the counter through the comparator, and `out` itself has no flip-flop. If it drives an LED or a motor,
  catching `out` in one more flip-flop reduces glitches (9-5). This exercise does not check that

## Run it

The duty was changed from 0 to 8, and for each value the number of clocks with `out` at 1 during 8 periods (64 clocks) was counted.

```verilog
// tb_pwm.v
module tb_pwm;
    reg        clk;
    reg        rst;
    reg  [3:0] duty;
    wire       out;
    integer    hi;
    integer    i;
    integer    d;

    pwm #(.W(3)) u (.clk(clk), .rst(rst), .duty(duty), .out(out));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    initial begin
        $dumpfile("pwm.vcd");
        $dumpvars(0, tb_pwm);
        rst = 1; duty = 4'd0;
        #12 rst = 0;                     // 12 us: release before the rising edge (15)
        for (d = 0; d <= 8; d = d + 1) begin
            duty = d[3:0];
            @(posedge clk); #1;          // advance one period to discard the period in which duty changed
            repeat (7) @(posedge clk);
            #1;
            hi = 0;
            for (i = 0; i < 64; i = i + 1) begin
                @(posedge clk);
                if (out) hi = hi + 1;
            end
            $display("duty=%0d/8: out was 1 for %0d of 64 clocks", d, hi);
        end
        #20 $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall pwm.v
verilator --lint-only -Wall -GW=8 pwm.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_pwm tb_pwm.v pwm.v
./obj_dir/Vtb_pwm
```

Lint passed with 0 warnings for both `W` = 3 and 8.

```text
duty=0/8: out was 1 for 0 of 64 clocks
duty=1/8: out was 1 for 8 of 64 clocks
duty=2/8: out was 1 for 16 of 64 clocks
duty=3/8: out was 1 for 24 of 64 clocks
duty=4/8: out was 1 for 32 of 64 clocks
duty=5/8: out was 1 for 40 of 64 clocks
duty=6/8: out was 1 for 48 of 64 clocks
duty=7/8: out was 1 for 56 of 64 clocks
duty=8/8: out was 1 for 64 of 64 clocks
```

## Simulated waveforms

The duty was changed to 2, 4 and 6 in turn, two periods each. The times are shifted so that the start of a period (85 µs in the original simulation) is 0.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/11-pwm.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 OUT is 1 for duty clocks (duty 2, 4, 6)
device: generic
time: 48us/div
signals:
  CLK: edges 0s=1 5us=0 10us=1 15us=0 20us=1 25us=0 30us=1 35us=0 40us=1 45us=0 50us=1 55us=0 60us=1 65us=0 70us=1 75us=0 80us=1 85us=0 90us=1 95us=0 100us=1 105us=0 110us=1 115us=0 120us=1 125us=0 130us=1 135us=0 140us=1 145us=0 150us=1 155us=0 160us=1 165us=0 170us=1 175us=0 180us=1 185us=0 190us=1 195us=0 200us=1 205us=0 210us=1 215us=0 220us=1 225us=0 230us=1 235us=0 240us=1 245us=0 250us=1 255us=0 260us=1 265us=0 270us=1 275us=0 280us=1 285us=0 290us=1 295us=0 300us=1 305us=0 310us=1 315us=0 320us=1 325us=0 330us=1 335us=0 340us=1 345us=0 350us=1 355us=0 360us=1 365us=0 370us=1 375us=0 380us=1 385us=0 390us=1 395us=0 400us=1 405us=0 410us=1 415us=0 420us=1 425us=0 430us=1 435us=0 440us=1 445us=0 450us=1 455us=0 460us=1 465us=0 470us=1 475us=0 480us=1
  D0: edges 0s=0
  D1: edges 0s=1 161us=0 321us=1
  D2: edges 0s=0 161us=1
  D3: edges 0s=0
  OUT: edges 0s=1 20us=0 80us=1 100us=0 160us=1 200us=0 240us=1 280us=0 320us=1 380us=0 400us=1 460us=0 480us=1
buses:
  Duty: D3..D0 dec
cursors: [0s, 80us]
```

</details>

## Values to check (values obtained by running the simulation)

| Duty | Width of `out` at 1 (per period) | Clocks at 1 in 64 clocks |
| --- | --- | --- |
| 0/8 | 0 clocks | 0 |
| 2/8 (25 %) | 2 clocks | 16 |
| 4/8 (50 %) | 4 clocks | 32 |
| 6/8 (75 %) | 6 clocks | 48 |
| 8/8 (100 %) | 8 clocks | 64 |

- The difference ΔX (delta X) between the cursors X1 = 0 s and X2 = 80 µs in Fig. 2 is 80 µs, and 1/ΔX = 12.5 kHz. This is the PWM frequency, 1/8 of the 100 kHz clock
- With duty 2, OUT is 1 for 20 µs in each of two periods, from 0 µs to 20 µs and from 80 µs to 100 µs. Changed to duty 4, it is 40 µs each, from 160 µs to 200 µs and from 240 µs to 280 µs; with duty 6, 60 µs each, from 320 µs to 380 µs and from 400 µs to 460 µs
- The period does not change; only the width of the 1 changes. The average voltage is (share of 1) x (supply voltage)

### Choosing the period (calculated values)

The PWM frequency is the clock frequency ÷ 2^W. For LED brightness, make it fast enough that no flicker is visible.
With a 27 MHz clock the results are as follows. A larger W gives more steps (finer duty) but a lower frequency.

| W | Period (clocks) | PWM frequency (calculated) | Duty steps |
| --- | --- | --- | --- |
| 3 | 8 | 27 000 000 / 8 = 3 375 000 Hz | 9 steps (0/8 to 8/8) |
| 8 | 256 | 27 000 000 / 256 ≈ 105 469 Hz | 257 steps |
| 16 | 65 536 | 27 000 000 / 65 536 ≈ 412 Hz | 65 537 steps |

How the LED brightness looks on hardware is not measured in this exercise. Experiments that take the PWM signal out to a breadboard and view it on the AD3
are in the exercises for the Soft-FPGA on the Pico 2 (Chapter 5) and the FPGA board (Chapter 8).

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/11-pwm.v`, and the testbenches are in `sim/11-pwm-tb.v` and `sim/11-pwm-wave-tb.v`. The text has no testbench for the waveforms of Fig. 2, so `sim/11-pwm-wave-tb.v` was written (it changes duty to 2, 4 and 6 in turn, 1 µs after a rising edge). The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`W` = 3 and 8) | 0 warnings | 0 warnings for both | Agrees |
| Count of out at 1 in 64 clocks | 0, 8, 16, ..., 64 for duty 0 to 8 | Same | Agrees |
| OUT in Fig. 2 | width of the 1 is 20, 40, 60 µs, period 80 µs | CLK, D0–D3 and OUT match the `edges` | Agrees |
| PWM frequency | 12.5 kHz (1/8 of 100 kHz) | period 80 µs, 12.5 kHz | Agrees |
| Frequencies at 27 MHz (calculated) | 3 375 000 Hz, 105 469 Hz, 412 Hz | 27 000 000 / 8, / 256, / 65 536 = 3 375 000, 105 469, 412 | Agrees |

## Sources

Original work. The PWM idea (a counter and a comparator) is common practice in microcontrollers and digital circuits.
The 27 MHz crystal of the Tang Nano 9K is from Sipeed's Tang Nano 9K page
([https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)).
