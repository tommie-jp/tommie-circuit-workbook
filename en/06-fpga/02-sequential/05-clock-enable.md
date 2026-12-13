---
book: fpga
chapter: 2
id: 2-5
title: Clock enable — running slower without dividing the clock
tier: 50
source: 自作
device: SIM
ja: 01ec9820eb932040ee9979d09b7f48b61db4a3c4
---

# 2-5 Clock enable — running slower without dividing the clock

The counter of 2-4 counts at the same speed as the clock. When you want it to count more slowly, it is tempting to divide the clock itself.
But using the divided signal as another clock causes timing problems in an FPGA (covered in 2-17).

Instead, **keep one clock** and make a signal one clock wide that says "you may advance now" (an enable, here `tick`).
Every flip-flop receives every rising edge, but updates its value only when `tick` is 1.
In this book, this is the basic form whenever something has to run slower.

Nothing is built in this exercise, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/05-clock-enable.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 One clock. The divider counter makes tick, and the counter advances only at edges where tick is 1

rectangle "clk" as CLK
rectangle "divider counter cnt\n(W bits, keeps counting)" as DIV #FFF8E1
rectangle "tick\n(all bits of cnt are 1)" as TICK #E6F4EA
rectangle "counter r\n(+1 only when tick is 1)" as CNT #FFF8E1
rectangle "q[3:0]" as OUT

CLK --> DIV : every edge
CLK --> CNT : every edge
DIV --> TICK
TICK --> CNT : enable
CNT --> OUT
@enduml
```

</details>

## Verilog

```verilog
module clk_enable #(
    parameter W = 2
) (
    input          clk,
    input          rst,
    output         tick,
    output [3:0]   q
);
    reg [W-1:0] cnt;
    reg [3:0]   r;

    assign tick = (cnt == {W{1'b1}});
    assign q    = r;

    always @(posedge clk)
        if (rst) begin
            cnt <= {W{1'b0}};
            r   <= 4'd0;
        end else begin
            cnt <= cnt + 1'b1;
            if (tick) r <= r + 1'b1;
        end
endmodule
```

- The divider counter `cnt` has W bits and keeps counting on every clock. `tick` is 1 when all its bits are 1.
  With W = 2 that is once every 4 clocks (when `cnt` is 3)
- `if (tick) r <= r + 1'b1;` is a "register with an enable". When `tick` is 0, nothing is assigned to `r`, so its value is held
- An FPGA has an enable input (CE) on every flip-flop. This style maps onto it directly

## Run it

```verilog
module tb_clk_enable;
    reg clk;
    reg rst;
    wire tick;
    wire [3:0] q;
    integer n_tick;

    clk_enable #(.W(2)) u (.clk(clk), .rst(rst), .tick(tick), .q(q));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    always @(posedge clk) if (!rst && tick) n_tick <= n_tick + 1;

    initial begin
        $dumpfile("clk_enable.vcd");
        $dumpvars(0, tb_clk_enable);
        n_tick = 0;
        rst = 1;
        #12 rst = 0;         // 12 us: release before the rising edge (15)
        #400;
        $display("clocks=40 tick_count=%0d q=%0d", n_tick, q);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall clk_enable.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_clk_enable clk_enable.v tb_clk_enable.v
./obj_dir/Vtb_clk_enable
```

Running it prints how many times `tick` was 1 during 400 µs (40 clocks) and the value of `q` at that time.

```text
clocks=40 tick_count=10 q=10
```

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/05-clock-enable.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Q steps only at the edge after TICK is 1
device: generic
time: 40us/div
signals:
  CLK:  edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0 165us=1 170us=0 175us=1 180us=0 185us=1 190us=0 195us=1 200us=0 205us=1 210us=0 215us=1 220us=0 225us=1 230us=0 235us=1 240us=0 245us=1 250us=0 255us=1 260us=0 265us=1 270us=0 275us=1 280us=0 285us=1 290us=0 295us=1 300us=0 305us=1 310us=0 315us=1 320us=0 325us=1 330us=0 335us=1 340us=0 345us=1 350us=0 355us=1 360us=0 365us=1 370us=0 375us=1 380us=0 385us=1 390us=0 395us=1 400us=0
  TICK: edges 0s=0 35us=1 45us=0 75us=1 85us=0 115us=1 125us=0 155us=1 165us=0 195us=1 205us=0 235us=1 245us=0 275us=1 285us=0 315us=1 325us=0 355us=1 365us=0 395us=1
  Q0:   edges 0s=0 45us=1 85us=0 125us=1 165us=0 205us=1 245us=0 285us=1 325us=0 365us=1
  Q1:   edges 0s=0 85us=1 165us=0 245us=1 325us=0
  Q2:   edges 0s=0 165us=1 325us=0
  Q3:   edges 0s=0 325us=1
buses:
  Q: Q3..Q0 dec
cursors: [100us, 300us]
```

</details>

## Values to check (values obtained by running the simulation)

| Time | What happens |
| --- | --- |
| 35 µs | `cnt` becomes 3 and `tick` becomes 1 |
| 45 µs | a rising edge with `tick` = 1, so `q` becomes 1. At the same time `tick` goes back to 0 (because `cnt` goes back to 0) |
| 85 µs | 4 clocks later. `q` becomes 2 |

- `tick` is 1 for one clock every 4 clocks (35, 75, 115 µs ...). `q` goes up by 1 every 40 µs. It counts at 1/4 of the clock speed
- Cursor X1 = 100 µs shows `q` = 2 and X2 = 300 µs shows `q` = 7. It went up by 5 in 5 periods (200 µs)
- In 400 µs (40 clocks), `tick` was 1 ten times and `q` is 10. This agrees with 40 ÷ 4 = 10
- There is still one clock line, and the clock of `q` is CLK itself. No new signal made by dividing the clock is created
- Changing W changes the interval by powers of 2. For an interval that does not divide that way (for example 27 MHz down to 1 Hz), compare a value instead of checking whether all bits of `cnt` are 1. This is written in 2-7

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/05-clock-enable.v` and the testbench in `sim/05-clock-enable-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | 0 warnings | 0 warnings | Agrees |
| tick and q over 40 clocks | `tick_count=10 q=10` | `clocks=40 tick_count=10 q=10` | Agrees |
| Times of tick | 35, 75, 115 µs ..., one clock wide | Same (CLK, TICK and Q0–Q3 match the `edges` of Fig. 2) | Agrees |
| q at the cursors | 2 at 100 µs, 7 at 300 µs | Same | Agrees |

## Sources

Original work. The idea of "slowing down with an enable instead of dividing the clock" is common practice in FPGA design.
The enable input (CE) of flip-flops is from `$dffe` in the cell list of the Yosys manual
([https://yosyshq.readthedocs.io/projects/yosys/en/latest/](https://yosyshq.readthedocs.io/projects/yosys/en/latest/)).
