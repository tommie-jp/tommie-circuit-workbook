---
book: fpga
chapter: 2
id: 2-7
title: Dividing the clock to blink an LED at 1 Hz
tier: 50
source: 自作
device: WEB
ja: 67e28a8aadfe138f88cbfeb0fcf514ef09ae474e
---

# 2-7 Dividing the clock to blink an LED at 1 Hz

An FPGA clock is fast, tens of MHz, and an LED connected to it directly looks lit all the time to the human eye.
To blink once a second, count the clock and **make some multiple of the clock period equal to 1 second**.

With a clock of `CLK_HZ` [Hz] and a wanted blink rate of `BLINK_HZ` [Hz], the LED is on for half of each period and off for the other half,
so the number of clocks until the LED toggles is as follows (calculated value).

```text
HALF = CLK_HZ / (2 x BLINK_HZ)
```

If the LED toggles each time the counter has counted HALF clocks, the period is 2 x HALF clocks, so it blinks at `BLINK_HZ`.

The Verilog of this exercise is used unchanged in 5-2 (Pico 2) and 8-4 (FPGA). **The clock frequency is a `parameter`**,
so the only thing to change for each place it runs is the value of `CLK_HZ`. It runs on WEB (soft-fpga in the browser),
and here it was checked with Verilator. Nothing is built in this exercise, so there is no wiring diagram and no Analog Discovery 3.

## Calculating the division

Following the idea of 2-4, you could also divide by taking one bit of a counter. Bit k toggles with a period of 2^(k+1) clocks, so its frequency is `CLK_HZ / 2^(k+1)`.
With a 27 MHz clock the result is as follows, and it does not come to 1 Hz (calculated values).

| Bit taken | Frequency |
| --- | --- |
| Bit 23 | 27 000 000 / 2^24 ≈ 1.61 Hz |
| Bit 24 | 27 000 000 / 2^25 ≈ 0.80 Hz |

This is because it can divide only by powers of 2. Instead, when the value of `cnt` equals `HALF - 1`, set it back to 0 and toggle the LED.

| Item | Value (calculated) |
| --- | --- |
| Clock `CLK_HZ` | 27 000 000 Hz (the crystal of the Tang Nano 9K, see Sources) |
| Blink `BLINK_HZ` | 1 Hz |
| `HALF` | 27 000 000 / (2 x 1) = 13 500 000 |
| Counter width `W` | 24 (2^23 = 8 388 608 is smaller than HALF and 2^24 = 16 777 216 is larger, so 24 bits are needed) |

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/07-blink-1hz.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Toggle led each time the counter has counted HALF. HALF = CLK_HZ / (2 x BLINK_HZ)

rectangle "clk" as CLK
rectangle "rst" as RST
rectangle "counter cnt\n(0 to HALF - 1)" as CNT #FFF8E1
rectangle "cnt == HALF - 1 ?" as CMP #E6F4EA
rectangle "led (one D-FF)\n~led on a match" as LED #FFF8E1

CLK --> CNT
CLK --> LED
RST --> CNT : set to 0
RST --> LED : set to 0
CNT --> CMP
CMP --> CNT : back to 0 on a match
CMP --> LED : toggle on a match
@enduml
```

</details>

## Verilog

```verilog
module blink #(
    parameter CLK_HZ   = 27_000_000,
    parameter BLINK_HZ = 1
) (
    input      clk,
    input      rst,
    output reg led
);
    localparam HALF = CLK_HZ / (2 * BLINK_HZ);
    localparam W    = (HALF > 1) ? $clog2(HALF) : 1;

    localparam [W-1:0] LAST = HALF[W-1:0] - 1'b1;

    reg [W-1:0] cnt;

    // Values right after programming. The circuit starts here even if the reset (S1) is never pressed (2-18)
    initial begin cnt = {W{1'b0}}; led = 1'b0; end

    always @(posedge clk)
        if (rst) begin
            cnt <= {W{1'b0}};
            led <= 1'b0;
        end else if (cnt == LAST) begin
            cnt <= {W{1'b0}};
            led <= ~led;
        end else begin
            cnt <= cnt + 1'b1;
        end
endmodule
```

- `parameter CLK_HZ` and `BLINK_HZ` are the inputs. `HALF` and the counter width `W` (the smallest number of bits that holds HALF, from `$clog2`) are calculated as `localparam`.
  When HALF changes, `W` changes with it
- When `HALF` does not divide evenly (when `CLK_HZ` is not a multiple of `2 x BLINK_HZ`), it runs with `HALF` truncated to an integer, so the frequency is slightly off
- There are three ports: `clk`, `rst` and `led`. `rst` resets on 1 (2-3). Like `01-counter` of soft-fpga it has `clk` and `rst`, so it can be swapped in by the procedure of 4-3

## Run it

Lint passed with 0 warnings for several values of `CLK_HZ`.

```bash
# bash on WSL2
verilator --lint-only -Wall blink.v
verilator --lint-only -Wall -GCLK_HZ=16 blink.v
verilator --lint-only -Wall -GCLK_HZ=2 blink.v
verilator --lint-only -Wall -GCLK_HZ=100000000 -GBLINK_HZ=4 blink.v
```

### Slowing it down to see the waveforms

At 27 MHz, 1 second is 27 million clocks and cannot be drawn as a waveform. First set `CLK_HZ` to 16, making the clock 16 Hz.
Then HALF = 16 / 2 = 8, so the LED toggles every 8 clocks and the period is 16 clocks = 1 second.

```verilog
module tb_blink16;
    reg clk;
    reg rst;
    wire led;

    blink #(.CLK_HZ(16), .BLINK_HZ(1)) u (.clk(clk), .rst(rst), .led(led));

    initial clk = 0;
    always #31250 clk = ~clk;    // 16 Hz: period 62500 us. Rising edges at 31250, 93750, ... us

    initial begin
        $dumpfile("blink16.vcd");
        $dumpvars(0, tb_blink16);
        rst = 1;
        #50000 rst = 0;          // 50 ms: release before the second rising edge (93.75 ms)
        #3000000 $finish;        // 3 s
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall blink.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_blink16 blink.v tb_blink16.v
./obj_dir/Vtb_blink16
```

### Checking the count at 27 MHz

With the default `CLK_HZ` (27 000 000), a testbench that counts the clocks between LED changes was run in Verilator.

```verilog
module tb_blink27m;
    reg clk;
    reg rst;
    wire led;
    integer cycles;
    integer last;
    reg     prev;

    blink u (.clk(clk), .rst(rst), .led(led));    // defaults: CLK_HZ = 27_000_000, BLINK_HZ = 1

    initial clk = 0;
    always #1 clk = ~clk;        // the time unit is not used. What is counted is the number of clocks

    always @(posedge clk) begin
        if (rst) begin
            cycles <= 0; last <= 0; prev <= 1'b0;
        end else begin
            cycles <= cycles + 1;
            prev   <= led;
            if (led !== prev) begin
                $display("led=%b at clock %0d (previous change %0d clocks ago)", led, cycles, cycles - last);
                last <= cycles;
            end
        end
    end

    initial begin
        rst = 1;
        #6 rst = 0;
        #(2 * 55_000_000) $finish;   // 55 M clocks
    end
endmodule
```

```bash
# bash on WSL2
verilator --timescale 1us/1ns --binary --timing --top-module tb_blink27m blink.v tb_blink27m.v
./obj_dir/Vtb_blink27m
```

```text
led=1 at clock 13500000 (previous change 13500000 clocks ago)
led=0 at clock 27000000 (previous change 13500000 clocks ago)
led=1 at clock 40500000 (previous change 13500000 clocks ago)
led=0 at clock 54000000 (previous change 13500000 clocks ago)
```

The LED toggled every 13 500 000 clocks. At 27 MHz that is every 0.5 seconds, a period of 1 second (1 Hz).

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/07-blink-1hz.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 LED toggles every 8 counts (CLK_HZ = 16)
device: generic
time: 300ms/div
signals:
  CLK: edges 0s=0 31.25ms=1 62.5ms=0 93.75ms=1 125ms=0 156.25ms=1 187.5ms=0 218.75ms=1 250ms=0 281.25ms=1 312.5ms=0 343.75ms=1 375ms=0 406.25ms=1 437.5ms=0 468.75ms=1 500ms=0 531.25ms=1 562.5ms=0 593.75ms=1 625ms=0 656.25ms=1 687.5ms=0 718.75ms=1 750ms=0 781.25ms=1 812.5ms=0 843.75ms=1 875ms=0 906.25ms=1 937.5ms=0 968.75ms=1 1000ms=0 1031.25ms=1 1062.5ms=0 1093.75ms=1 1125ms=0 1156.25ms=1 1187.5ms=0 1218.75ms=1 1250ms=0 1281.25ms=1 1312.5ms=0 1343.75ms=1 1375ms=0 1406.25ms=1 1437.5ms=0 1468.75ms=1 1500ms=0 1531.25ms=1 1562.5ms=0 1593.75ms=1 1625ms=0 1656.25ms=1 1687.5ms=0 1718.75ms=1 1750ms=0 1781.25ms=1 1812.5ms=0 1843.75ms=1 1875ms=0 1906.25ms=1 1937.5ms=0 1968.75ms=1 2000ms=0 2031.25ms=1 2062.5ms=0 2093.75ms=1 2125ms=0 2156.25ms=1 2187.5ms=0 2218.75ms=1 2250ms=0 2281.25ms=1 2312.5ms=0 2343.75ms=1 2375ms=0 2406.25ms=1 2437.5ms=0 2468.75ms=1 2500ms=0 2531.25ms=1 2562.5ms=0 2593.75ms=1 2625ms=0 2656.25ms=1 2687.5ms=0 2718.75ms=1 2750ms=0 2781.25ms=1 2812.5ms=0 2843.75ms=1 2875ms=0 2906.25ms=1 2937.5ms=0 2968.75ms=1 3000ms=0
  RST: edges 0s=1 50ms=0
  LED: edges 0s=0 531.25ms=1 1031.25ms=0 1531.25ms=1 2031.25ms=0 2531.25ms=1
  C0:  edges 0s=0 93.75ms=1 156.25ms=0 218.75ms=1 281.25ms=0 343.75ms=1 406.25ms=0 468.75ms=1 531.25ms=0 593.75ms=1 656.25ms=0 718.75ms=1 781.25ms=0 843.75ms=1 906.25ms=0 968.75ms=1 1031.25ms=0 1093.75ms=1 1156.25ms=0 1218.75ms=1 1281.25ms=0 1343.75ms=1 1406.25ms=0 1468.75ms=1 1531.25ms=0 1593.75ms=1 1656.25ms=0 1718.75ms=1 1781.25ms=0 1843.75ms=1 1906.25ms=0 1968.75ms=1 2031.25ms=0 2093.75ms=1 2156.25ms=0 2218.75ms=1 2281.25ms=0 2343.75ms=1 2406.25ms=0 2468.75ms=1 2531.25ms=0 2593.75ms=1 2656.25ms=0 2718.75ms=1 2781.25ms=0 2843.75ms=1 2906.25ms=0 2968.75ms=1
  C1:  edges 0s=0 156.25ms=1 281.25ms=0 406.25ms=1 531.25ms=0 656.25ms=1 781.25ms=0 906.25ms=1 1031.25ms=0 1156.25ms=1 1281.25ms=0 1406.25ms=1 1531.25ms=0 1656.25ms=1 1781.25ms=0 1906.25ms=1 2031.25ms=0 2156.25ms=1 2281.25ms=0 2406.25ms=1 2531.25ms=0 2656.25ms=1 2781.25ms=0 2906.25ms=1
  C2:  edges 0s=0 281.25ms=1 531.25ms=0 781.25ms=1 1031.25ms=0 1281.25ms=1 1531.25ms=0 1781.25ms=1 2031.25ms=0 2281.25ms=1 2531.25ms=0 2781.25ms=1
cursors: [531.25ms, 1531.25ms]
```

</details>

## Values to check

Values obtained by running the simulation (`CLK_HZ` = 16).

| Item | Value |
| --- | --- |
| Interval between LED toggles | 8 clocks = 0.5 s |
| Times the LED becomes 1 | 0.53125 s, 1.53125 s, 2.53125 s (every 1 s) |
| ΔX (delta X) of the cursors in Fig. 2 and 1/ΔX | 1 s and 1 Hz |

- The reset is released by the first rising edge (93.75 ms), so after 8 counts the LED first becomes 1 at 93.75 ms + 7 x 62.5 ms = 531.25 ms. After that it toggles the same way every 1 s
- `cnt` counts from 0 to 7 and goes back to 0, and the LED toggles each time it goes back (C2 C1 C0 in Fig. 2 are the 3 bits of `cnt`)
- Passing `CLK_HZ` = 27 000 000 to the same `blink.v` made it toggle every 13 500 000 clocks (checked by running it, as above). yosys generic synthesis (`synth`) also passed, giving 25 flip-flops (24 for `cnt` + 1 for `led`)

### `CLK_HZ` for each place it runs

| Where it runs | Value for `CLK_HZ` |
| --- | --- |
| soft-fpga in the browser (4-3) | a small value that makes the waveforms easy to see (for example 16). To see a real blink every second you need the number of clocks the browser can run in one second. That number has not been measured; it is measured and written from 4-1 on |
| Soft-FPGA on the Pico 2 (5-2) | the clock measured in 5-5 (the number of clocks in 1 second). Not decided before it is measured |
| Tang Nano 9K (8-4) | 27 000 000 (the crystal on the board) |

The only thing taken out to the breadboard is the 1 Hz signal that blinks the LED, which stays below 3 MHz.

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/07-blink-1hz.v`, and the testbenches are in `sim/07-blink-1hz-tb.v` (CLK_HZ = 16) and `sim/07-blink-1hz-tb27m.v` (27 MHz). Synthesis was done with yosys 0.70+16. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (default, `CLK_HZ=16`, `CLK_HZ=2`, `CLK_HZ=100000000 BLINK_HZ=4`) | 0 warnings | 0 warnings in all four | Agrees |
| Times the LED becomes 1 with `CLK_HZ=16` | 0.53125 s, 1.53125 s, 2.53125 s | Same (CLK, RST, LED and C0–C2 match the `edges` of Fig. 2) | Agrees |
| Toggle interval at 27 MHz | 13 500 000 clocks (0.5 s) | 13 500 000 clocks, for all 4 toggles | Agrees |
| `HALF` and `W` | 13 500 000 and 24 | `$clog2(13500000)` = 24, FFs are 24 for cnt + 1 for led | Agrees |
| yosys `synth` | 25 flip-flops | 24 `$_SDFF_PP0_` and 1 `$_SDFFE_PP0P_`, 25 in all | Agrees |
| Division by powers of 2 (calculated) | 1.61 Hz at bit 23, 0.80 Hz at bit 24 | 27 000 000 / 2^24 = 1.609 Hz, / 2^25 = 0.805 Hz | Agrees |

The browser speed and blinking on the Pico 2 and the Tang Nano 9K were not checked (out of scope; the value for `CLK_HZ` is measured where it runs).

## Sources

Original work. The 27 MHz crystal of the Tang Nano 9K: Sipeed's Tang Nano 9K page
([https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)) says
"onboard 27 MHz clock". `$clog2` is a built-in function of IEEE 1364-2005 (Verilog).
