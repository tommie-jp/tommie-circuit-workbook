---
book: fpga
chapter: 2
id: 2-17
title: Why a divided signal is not used as a clock
tier: 200
source: 自作
board: —
device: SIM
ja: 882e7af4c4546442f0e3d22ebccd3e0cab35331e
---

# 2-17 Why a divided signal is not used as a clock

When you want part of a circuit to run slower, it is tempting to use a bit of the counter of 2-4 or the divided output of 2-7 (`clk_div`) as the clock of another `always @(posedge clk_div)`.
In circuits built from ICs such as the 74HC series this is the usual way, and it also works in simulation. But in an FPGA it is not used. This book uses the clock enable of 2-5. There are three reasons.

1. **Data and clock race each other**. `clk_div` is the output of a flip-flop, so it changes a little after the rising edge of `clk`. The outputs of the other flip-flops running on the same `clk` (`cnt` below) also change after about the same delay. In a circuit that captures `cnt` on `clk_div`, whether `clk_div` or `cnt` arrives first decides whether the old or the new value is taken. The difference is on the order of ns and changes with the routing
2. **The clock routing cannot be used**. An FPGA has dedicated routing that delivers the clock to all flip-flops at the same time (the clock network). `clk` coming from an external clock pin goes onto it, but `clk_div` made by logic is delivered on ordinary routing, and its arrival time varies from flip-flop to flip-flop (skew)
3. **Timing checks become hard**. Synthesis and place-and-route tools are good at checking paths within one clock. With two clocks, you have to write down and tell the tools the relationship between them (9-9)

In this exercise, reason 1 is checked by a simulation with delays. For reason 2, the Yosys synthesis result shows that there are two clock lines.

Nothing is built in this exercise, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/17-divided-clock.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 div_bad uses clk_div as the clock of cap. div_good keeps clk as the only clock and uses tick as an enable

package "div_bad (two clocks)" {
  rectangle "clk" as c1
  rectangle "cnt\n(4 bits)" as n1 #FFF8E1
  rectangle "clk_div\n(one FF divides by 2)" as d1 #FFF8E1
  rectangle "cap\n(takes cnt at the rising edge of clk_div)" as p1 #FCE8E6
  c1 --> n1 : CLK
  c1 --> d1 : CLK
  n1 --> p1 : D
  d1 --> p1 : CLK (second clock)
}

package "div_good (one clock)" {
  rectangle "clk" as c2
  rectangle "cnt\n(4 bits)" as n2 #FFF8E1
  rectangle "tick\n(one FF, 1 once every 2 clocks)" as t2 #FFF8E1
  rectangle "cap\n(takes cnt at edges where tick is 1)" as p2 #E6F4EA
  c2 --> n2 : CLK
  c2 --> t2 : CLK
  c2 --> p2 : CLK
  n2 --> p2 : D
  t2 --> p2 : CE (enable)
}
@enduml
```

</details>

## Verilog

The bad way: `clk_div` becomes a second clock.

```verilog
module div_bad (
    input            clk,
    input            rst,
    output reg [3:0] cnt,
    output reg       clk_div,
    output reg [3:0] cap
);
    always @(posedge clk)
        if (rst) begin
            cnt     <= 4'd0;
            clk_div <= 1'b0;
        end else begin
            cnt     <= cnt + 4'd1;
            clk_div <= ~clk_div;
        end

    always @(posedge clk_div)        // second clock
        cap <= cnt;
endmodule
```

The good way: `clk` is the only clock, and as in 2-5, `tick` is used as an enable.

```verilog
module div_good (
    input            clk,
    input            rst,
    output reg [3:0] cnt,
    output reg       tick,
    output reg [3:0] cap
);
    always @(posedge clk)
        if (rst) begin
            cnt  <= 4'd0;
            tick <= 1'b0;
            cap  <= 4'd0;
        end else begin
            cnt  <= cnt + 4'd1;
            tick <= ~tick;
            if (tick) cap <= cnt;      // same clock. Take it only when tick is 1
        end
endmodule
```

To check the delays, a model `div_bad_delay` that adds real-world delays to `div_bad` was also written (`sim/17-divided-clock.v`; used only for simulation, not synthesized).
The output of `cnt` changes `D_Q` after the rising edge, and `clk_div` reaches `cap` after `D_DIV`.

```verilog
            cnt     <= #(D_Q)   cnt + 4'd1;     // D_Q   = 2 ns
            clk_div <= #(D_DIV) ~clk_div;       // D_DIV = 1 ns or 3 ns
```

2 ns, and 1 ns and 3 ns, are made-up values chosen to show which way the race goes; they are not the delays of the Tang Nano 9K.

## Run it

The testbench (`sim/17-divided-clock-tb.v`) runs four instances on the same `clk`: `div_bad`, `div_good`, and `div_bad_delay` in two versions (`D_DIV` = 1 ns and 3 ns). It prints the `cap` values side by side 1 µs after each rising edge.

```bash
# bash on WSL2
verilator --lint-only -Wall --timing --top-module div_bad divided_clock.v     # likewise for div_good and div_bad_delay
verilator --binary --timing --trace --top-module tb_divided_clock divided_clock.v tb_divided_clock.v
./obj_dir/Vtb_divided_clock
```

The delays are written with `#`, so `` `timescale 1us/1ns `` is written at the top of the file (if `--timescale` is passed on the command line as in the other exercises, the unit of `#(0.002)` is not fixed). Lint gave 0 warnings for all three. The output is as follows.

```text
t=16000 cnt=1  bad: clk_div=1 cap=1  good: tick=1 cap=0  delay(div 1ns)=0 delay(div 3ns)=1
t=26000 cnt=2  bad: clk_div=0 cap=1  good: tick=0 cap=1  delay(div 1ns)=0 delay(div 3ns)=1
t=36000 cnt=3  bad: clk_div=1 cap=3  good: tick=1 cap=1  delay(div 1ns)=2 delay(div 3ns)=3
t=46000 cnt=4  bad: clk_div=0 cap=3  good: tick=0 cap=3  delay(div 1ns)=2 delay(div 3ns)=3
t=56000 cnt=5  bad: clk_div=1 cap=5  good: tick=1 cap=3  delay(div 1ns)=4 delay(div 3ns)=5
t=66000 cnt=6  bad: clk_div=0 cap=5  good: tick=0 cap=5  delay(div 1ns)=4 delay(div 3ns)=5
t=76000 cnt=7  bad: clk_div=1 cap=7  good: tick=1 cap=5  delay(div 1ns)=6 delay(div 3ns)=7
t=86000 cnt=8  bad: clk_div=0 cap=7  good: tick=0 cap=7  delay(div 1ns)=6 delay(div 3ns)=7
```

The same testbench was also run in Icarus Verilog 12.0 (`iverilog -g2012`, 3-6), and all 8 lines of output were the same.

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/17-divided-clock.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Just after 15 us. DIV_E early, DIV_L late
device: generic
time: 1ns/div
start: 14.997us
axis: ns
signals:
  CLK: edges 0s=0 15us=1
  CNT0: edges 0s=0 15.002us=1
  DIV_E: edges 0s=0 15.001us=1
  CAP_E0: edges 0s=0
  DIV_L: edges 0s=0 15.003us=1
  CAP_L0: edges 0s=0 15.003us=1
cursors: [15.001us, 15.003us]
```

</details>

The figure looks at the moment just after the rising edge at 15 µs in 1 ns steps. CNT0 is the lowest bit of `cnt`; DIV_E and DIV_L are `clk_div` with delays of 1 ns and 3 ns (DIV_E arrives before CNT0, DIV_L after it); CAP_E0 and CAP_L0 are the lowest bits of the `cap` each one captured.

## Values to check (values obtained by running the simulation)

The sequence of `cap` values, captured once every 2 clocks.

| Style | Values taken | When taken |
| --- | --- | --- |
| `div_bad` (simulation without delays) | 1, 3, 5, 7 | the rising edges of `clk_div` (15, 35, 55, 75 µs) |
| `div_bad_delay`, `clk_div` arrives at 1 ns (before `cnt`) | 0, 2, 4, 6 | 15.001, 35.001 µs ... |
| `div_bad_delay`, `clk_div` arrives at 3 ns (after `cnt`) | 1, 3, 5, 7 | 15.003, 35.003 µs ... |
| `div_good` | 1, 3, 5, 7 | the rising edge of `clk` after `tick` is 1 (25, 45, 65, 85 µs) |

- **In the same circuit, swapping the arrival order by 2 ns shifted the values taken by one**. At cursor X1 = 15.001 µs in Fig. 2, DIV_E rises while CNT0 is still 0, so CAP_E0 stays 0. At X2 = 15.003 µs, DIV_L rises when CNT0 is already 1, so CAP_L0 becomes 1
- On real hardware, if the difference is even smaller, it can violate the hold time (9-1) of the `cap` flip-flop, and the output may stay neither 0 nor 1 for a while (metastability, 9-6)
- In the simulation without delays, `div_bad` took 1, 3, 5, 7. `clk_div` and `cnt` change at the same time, and the simulator happened to update `cnt` first. "It worked" in simulation guarantees nothing about which way the real hardware goes
- In `div_good`, every flip-flop takes the value from just before the same rising edge of `clk`. There is no race of arrival order, so it takes 1, 3, 5, 7 whatever the routing delays (one clock later than `div_bad`)

### Synthesis results (`synth_gowin` of Yosys 0.70+16)

| Style | Flip-flops | Clock lines |
| --- | --- | --- |
| `div_bad` | 5 `DFFR` (`cnt` and `clk_div`), 4 `DFF` (`cap`) | 2. 5 on `clk` (from the input buffer `IBUF`), 4 on `clk_div` (from the Q of a `DFFR`) |
| `div_good` | 5 `DFFR` (`cnt` and `tick`), 4 `DFFRE` (`cap`, with enable) | 1. 9 on `clk` |

The `cap` of `div_good` became `DFFRE`, which has an enable (CE) input. This is a real example of "it maps directly onto the flip-flop enable" written in 2-5.
The `clk_div` of `div_bad` comes from the Q of a flip-flop, so whether it goes onto the clock network is up to the place-and-route tool. The place-and-route tools (nextpnr, Gowin EDA) are not in this environment, so the actual routing and skew were not checked.

### If you still need a slower clock

- If you only want to run slower, use a clock enable (2-5)
- If you only send a slow signal to another IC, putting the divided signal on a pin is fine. As long as it is not the clock of other flip-flops, no race occurs (8-13)
- If you really need a clock of a different frequency, make it with the FPGA's PLL, and pass data between the two clocks by the methods of 9-7 and 9-8

## Verification by simulation

The tools are Verilator 5.042 (`--binary --timing --trace`, lint with `--lint-only -Wall --timing` for each module), Icarus Verilog 12.0 and Yosys 0.70+16. The circuit is in `sim/17-divided-clock.v` and the testbench in `sim/17-divided-clock-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (3 modules) | 0 warnings | 0 warnings for all three | Agrees |
| Values taken | bad 1, 3, 5, 7; delay 1 ns 0, 2, 4, 6; delay 3 ns 1, 3, 5, 7; good 1, 3, 5, 7 | as in the output above (same in Verilator and Icarus Verilog) | Agrees |
| Waveforms of Fig. 2 | CNT0 15.002 µs, DIV_E 15.001 µs, DIV_L and CAP_L0 15.003 µs | match the VCD | Agrees |
| Clock lines after synthesis | bad 2 (5 and 4), good 1 (9) | counted from the CLK connections of the DFFs in `write_json` | Agrees |

The delays are made-up values, not the delays of the flip-flops and routing of a real Tang Nano 9K. It was not checked on hardware (which value is taken).

## Sources

Original work. The synthesis results are from `synth_gowin` of Yosys
([list of Gowin commands](https://yosyshq.readthedocs.io/projects/yosys/en/latest/cmd/index_techlibs_gowin.html)).

See also: [Clock skew (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/クロックスキュー)
