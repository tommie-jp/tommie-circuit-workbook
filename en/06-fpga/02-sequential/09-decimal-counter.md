---
book: fpga
chapter: 2
id: 2-9
title: Decimal counter and carry — stopwatch seconds on a 2-digit 7-segment display
tier: 100
source: 自作
board: —
device: WEB
ja: 28ea439cf53edf814f5567fd8ace1d48b87df857
---

# 2-9 Decimal counter and carry — stopwatch seconds on a 2-digit 7-segment display

A binary counter (2-4) counts from 0 to 15 and goes back to 0. The "seconds" that people read count from 0 to 9, and then the next digit goes up.
So make the 4-bit counter **go back to 0 after 9**, and you have a 1-digit decimal counter.
Put 2 of them side by side and they count from 00 to 99.

There is one key point when making 2 digits: **at the instant the lower digit goes back from 9 to 0, advance the upper digit by one**.
This "going back from 9 to 0" signal is called the carry (`carry`), and it connects to the enable (2-5) of the upper digit.
The upper digit also gets every clock, but it updates its value only when `carry` is 1.

The counted value is a 4-bit BCD (binary-coded decimal: 4 bits holding 0 to 9), and it cannot go to the 7-segment display as it is.
It passes through a decoder `seg7` that turns it into which of the 7 lines (a to g) to light.

This exercise runs on WEB (soft-fpga in the browser); here the Verilog and its behavior were checked with Verilator.
Nothing is built in this exercise, so it has no wiring diagram and no Analog Discovery 3. Putting a 7-segment display on the breadboard is 5-15.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/09-decimal-counter.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 When the lower digit is 9, carry becomes 1 and enables the upper digit. Both digits go through seg7 to the 7-segment display

rectangle "tick\n(1 clock wide, once a second)" as TICK
rectangle "ones place ones\n(0 to 9)" as D0 #FFF8E1
rectangle "tens place tens\n(0 to 9)" as D1 #FFF8E1
rectangle "seg7" as S0 #E6F4EA
rectangle "seg7" as S1 #E6F4EA
rectangle "seg_ones[6:0]" as O0
rectangle "seg_tens[6:0]" as O1

TICK --> D0 : en
D0 --> D1 : carry (1 when ones is 9)
D0 --> S0 : ones[3:0]
D1 --> S1 : tens[3:0]
S0 --> O0
S1 --> O1
@enduml
```

</details>

## Verilog

A 1-digit decimal counter.

```verilog
// bcd_digit.v
module bcd_digit (
    input            clk,
    input            rst,
    input            en,
    output reg [3:0] q,
    output           carry
);
    assign carry = en && (q == 4'd9);

    always @(posedge clk)
        if (rst)     q <= 4'd0;
        else if (en) q <= (q == 4'd9) ? 4'd0 : q + 4'd1;
endmodule
```

2 digits. The `carry` of the lower digit goes into the `en` of the upper digit.

```verilog
// bcd2.v
module bcd2 (
    input        clk,
    input        rst,
    input        en,
    output [3:0] ones,
    output [3:0] tens,
    output       carry
);
    wire c0;

    bcd_digit d0 (.clk(clk), .rst(rst), .en(en), .q(ones), .carry(c0));
    bcd_digit d1 (.clk(clk), .rst(rst), .en(c0), .q(tens), .carry(carry));
endmodule
```

The 7-segment decoder. 1 means lit, and `seg` is in the order g f e d c b a from the top bit.

```verilog
// seg7.v
module seg7 (
    input      [3:0] d,
    output reg [6:0] seg
);
    always @(*)
        case (d)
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

The stopwatch seconds. Make `tick` (1 clock wide, once a second) by the same counting as 2-7, and feed it to the 2 digits.

```verilog
// stopwatch.v
module stopwatch #(
    parameter CLK_HZ = 27_000_000
) (
    input        clk,
    input        rst,
    output [6:0] seg_ones,
    output [6:0] seg_tens
);
    localparam LAST = CLK_HZ - 1;
    localparam W    = (CLK_HZ > 1) ? $clog2(CLK_HZ) : 1;

    reg [W-1:0] cnt;
    wire        tick = (cnt == LAST[W-1:0]);
    wire [3:0]  ones;
    wire [3:0]  tens;
    wire        unused_carry;

    always @(posedge clk)
        if (rst || tick) cnt <= {W{1'b0}};
        else             cnt <= cnt + 1'b1;

    bcd2 sec (.clk(clk), .rst(rst), .en(tick), .ones(ones), .tens(tens), .carry(unused_carry));
    seg7 s0 (.d(ones), .seg(seg_ones));
    seg7 s1 (.d(tens), .seg(seg_tens));
endmodule
```

- The `en` in `carry = en && (q == 4'd9)` matters. While `en` is 0 the digit does not move, so if `carry` stayed 1 the whole time `q` sat at 9, the upper digit would run ahead. With `en` ANDed in, `carry` is 1 only on a counting clock
- The `carry` of `bcd2` becomes 1 at the instant it goes back from 99 to 00. It is not used here, so `stopwatch` takes it into `unused_carry`. It becomes the carry when a third digit is added
- `CLK_HZ` of `stopwatch` follows the same convention as 2-7: this value is the only thing to rewrite for each place you run it
- How to write the 7-segment decoder itself is covered in 1-8. In this exercise lit is 1 and the order is g f e d c b a

## Run it

The lint passed with 0 warnings for both `CLK_HZ` = the default (27 000 000) and 4.

```bash
# bash on WSL2
verilator --lint-only -Wall bcd_digit.v
verilator --lint-only -Wall bcd2.v bcd_digit.v
verilator --lint-only -Wall seg7.v
verilator --lint-only -Wall --top-module stopwatch stopwatch.v bcd2.v bcd_digit.v seg7.v
verilator --lint-only -Wall -GCLK_HZ=4 --top-module stopwatch stopwatch.v bcd2.v bcd_digit.v seg7.v
```

### Seeing the carry in the waveform

The enable of `bcd2` is tied to 1, so it counts up by 1 on every clock.

```verilog
// tb_bcd2.v
module tb_bcd2;
    reg        clk;
    reg        rst;
    wire [3:0] ones;
    wire [3:0] tens;
    wire       carry;
    wire       c0 = u.c0;       // carry of the ones place (enable of the tens place)
    integer    n;

    bcd2 u (.clk(clk), .rst(rst), .en(1'b1), .ones(ones), .tens(tens), .carry(carry));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    initial begin
        $dumpfile("bcd2.vcd");
        $dumpvars(0, tb_bcd2);
        rst = 1;
        #12 rst = 0;                     // 12 us: release before the rising edge (15)
        for (n = 1; n <= 101; n = n + 1) begin
            @(posedge clk); #1;
            if (n <= 12 || n >= 98)
                $display("clock %0d: tens=%0d ones=%0d carry=%b", n, tens, ones, carry);
        end
        #20 $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_bcd2 tb_bcd2.v bcd2.v bcd_digit.v
./obj_dir/Vtb_bcd2
```

```text
clock 8: tens=0 ones=8 carry=0
clock 9: tens=0 ones=9 carry=0
clock 10: tens=1 ones=0 carry=0
clock 11: tens=1 ones=1 carry=0
clock 98: tens=9 ones=8 carry=0
clock 99: tens=9 ones=9 carry=1
clock 100: tens=0 ones=0 carry=0
clock 101: tens=0 ones=1 carry=0
```

(From the output for clocks 1 to 12 and 98 to 101, only the lines around a digit change are shown.)

### Seeing the seconds display

With `CLK_HZ` set to 4, so that 4 clocks make 1 second, `stopwatch` ran for 100 seconds, and `seg_tens` and `seg_ones` were printed every second.

```verilog
// tb_stopwatch.v
module tb_stopwatch;
    reg        clk;
    reg        rst;
    wire [6:0] seg_ones;
    wire [6:0] seg_tens;
    integer    n;
    integer    sec;

    stopwatch #(.CLK_HZ(4)) u (.clk(clk), .rst(rst), .seg_ones(seg_ones), .seg_tens(seg_tens));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    initial begin
        rst = 1;
        #12 rst = 0;                     // 12 us: release before the rising edge (15)
        // CLK_HZ = 4, so 4 clocks are 1 second. After 4 x seconds, read 1 us after the rising edge
        for (n = 1; n <= 4 * 100 + 4; n = n + 1) begin
            @(posedge clk); #1;
            if (n % 4 == 0) begin
                sec = n / 4;
                if (sec <= 11 || sec >= 98)
                    $display("sec=%0d tens=%07b ones=%07b", sec, seg_tens, seg_ones);
            end
        end
        #20 $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --timescale 1us/1ns --binary --timing --top-module tb_stopwatch tb_stopwatch.v stopwatch.v bcd2.v bcd_digit.v seg7.v
./obj_dir/Vtb_stopwatch
```

```text
sec=1 tens=0111111 ones=0000110
sec=2 tens=0111111 ones=1011011
sec=9 tens=0111111 ones=1101111
sec=10 tens=0000110 ones=0111111
sec=11 tens=0000110 ones=0000110
sec=98 tens=1101111 ones=1111111
sec=99 tens=1101111 ones=1101111
sec=100 tens=0111111 ones=0111111
sec=101 tens=0111111 ones=0000110
```

(From the output for sec=1 to 11 and 98 to 101, only the lines worth reading are shown.)

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/09-decimal-counter.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Ones at 9 sets C0, next edge advances tens
device: generic
time: 16us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0
  C0: edges 0s=0 35us=1 45us=0 135us=1 145us=0
  O0: edges 0s=1 5us=0 15us=1 25us=0 35us=1 45us=0 55us=1 65us=0 75us=1 85us=0 95us=1 105us=0 115us=1 125us=0 135us=1 145us=0 155us=1
  O1: edges 0s=0 5us=1 25us=0 65us=1 85us=0 105us=1 125us=0
  O2: edges 0s=1 25us=0 85us=1 125us=0
  O3: edges 0s=0 25us=1 45us=0 125us=1 145us=0
  T0: edges 0s=0 45us=1 145us=0
  T1: edges 0s=0 145us=1
  T2: edges 0s=0
  T3: edges 0s=0
buses:
  Ones: O3..O0 dec
  Tens: T3..T0 dec
cursors: [40us, 50us]
```

</details>

The times in Fig. 2 are shifted so that 60 µs of the original simulation is 0. In the original times, `ones` becomes 9 at 95 µs and the tens place advances at 105 µs.

## Values to check (values obtained by running the simulation)

The 7 bits the 7-segment decoder produced (in the order g f e d c b a, 1 means lit).

| Number | `seg` | Number | `seg` |
| --- | --- | --- | --- |
| 0 | 0111111 | 5 | 1101101 |
| 1 | 0000110 | 6 | 1111101 |
| 2 | 1011011 | 7 | 0000111 |
| 3 | 1001111 | 8 | 1111111 |
| 4 | 1100110 | 9 | 1101111 |

- At cursor X1 = 40 µs in Fig. 2, Ones = 9, Tens = 0, C0 = 1. At X2 = 50 µs, Ones = 0, Tens = 1, C0 = 0. Going back from 9 to 0 and the tens place advancing by one happen at **the same rising edge**. C0 became 1 one period earlier
- After 99 the count goes back to 00. The `carry` of `bcd2` is 1 for only the one clock period that shows 99 (the `clock 99` line of the output)
- `stopwatch` advances by one every `CLK_HZ` clocks. Run for 100 seconds, it showed 00 at the 100th second and 01 at the 101st
- The shape of each digit is set by the order of the 7-segment symbols. If the real 7-segment display is common-anode, swap 1 and 0 (lit becomes 0). 5-15 writes it for the parts you have

### `CLK_HZ` for each place you run it

| Where it runs | Value for `CLK_HZ` |
| --- | --- |
| soft-fpga in the browser (4-3) | a small value that makes the waveform easy to see (for example 4). To see the real display every second, you need the number of clocks the browser can run per second. That number has not been measured; it is to be measured and written from 4-1 on. How the 7-segment display looks in the browser has not been checked in this exercise either |
| Soft-FPGA on the Pico 2 (5-15) | the clock measured in 5-5. Not decided before it is measured |
| Tang Nano 9K (same crystal as 8-4) | 27 000 000 |

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/09-decimal-counter.v`, and the testbenches in `sim/09-decimal-counter-tb.v` and `sim/09-decimal-counter-tb-stopwatch.v`. The waveforms of the figure (the `edges` of the logic fence) were compared one by one with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (5 runs; `CLK_HZ` the default and 4) | 0 warnings | 0 warnings in all 5 | Agrees |
| carry (clocks 9 to 11) | ones=9 → tens=1 ones=0 | the same | Agrees |
| after 99 | carry=1 at clock 99, 00 at clock 100 | the same | Agrees |
| 7-segment output every second (sec=1 to 11, 98 to 101) | the block in the text | output matches the lines in the text | Agrees |
| Fig. 2 waveforms | C0 is 1 at 35–45 µs and 135–145 µs, ones and tens | match the VCD with 60 µs of the original times shifted to 0 | Agrees |
| 7-segment table (0–9) | 0111111 to 1101111 | the same | Agrees |

## Sources

Original work. Using the carry as the enable of the upper digit is the usual way to build a 2-digit decimal counter. The order a to g of the
7-segment display and the digit shapes follow the usual notation for seven-segment displays
([Seven-segment display (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/7%E3%82%BB%E3%82%B0%E3%83%A1%E3%83%B3%E3%83%88%E3%83%87%E3%82%A3%E3%82%B9%E3%83%97%E3%83%AC%E3%82%A4)).
The 27 MHz crystal of the Tang Nano 9K is from Sipeed's Tang Nano 9K page
([https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)).
