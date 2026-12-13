---
book: fpga
chapter: 2
id: 2-8
title: Up/down counter with load
tier: 100
source: 自作
board: —
device: SIM
ja: c8a29f6690f86621131d816cb65d9c1d748d4837
---

# 2-8 Up/down counter with load

The counter of 2-4 only added 1. This exercise adds "subtract 1" and "load any value".
There are 3 inputs. When `up` is 1 the counter adds 1, when `down` is 1 it subtracts 1, and when `load` is 1 it takes the value of `d` as it is.
At each rising edge of the clock, only one of the 3 takes effect.

The trouble comes when 2 or more are 1 at the same time. Write down which one wins as an **order of priority**.
This exercise uses the order `rst` (2-3) → `load` → `up` → `down`.

- `load` beats `up` and `down`. When a value is loaded, the up/down request is ignored
- When `up` and `down` are both 1, `up` wins. The design could also make them cancel so the counter does not move; here there is one single rule

The counter has 4 bits, so 15 plus 1 wraps around to 0, and 0 minus 1 wraps around to 15.

Nothing is built in this exercise, so it has no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/08-updown-load.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The next value follows the order of priority. Check rst, load, up, down in turn; the first one that is 1 wins

rectangle "rst = 1 ?\n→ 0" as RST #FFF8E1
rectangle "load = 1 ?\n→ d" as LOAD #FFF8E1
rectangle "up = 1 ?\n→ r + 1" as UP #E6F4EA
rectangle "down = 1 ?\n→ r - 1" as DOWN #E6F4EA
rectangle "all 0\n→ r stays" as HOLD
rectangle "register r\n(4 D-FFs)" as R #FFF8E1
rectangle "count[3:0]" as OUT

RST --> LOAD : if 0
LOAD --> UP : if 0
UP --> DOWN : if 0
DOWN --> HOLD : if 0
RST --> R : if 1
LOAD --> R : if 1
UP --> R : if 1
DOWN --> R : if 1
HOLD --> R
R --> OUT
@enduml
```

</details>

## Verilog

```verilog
// updown.v
module updown #(
    parameter W = 4
) (
    input          clk,
    input          rst,
    input          load,
    input  [W-1:0] d,
    input          up,
    input          down,
    output [W-1:0] count
);
    reg [W-1:0] r;

    assign count = r;

    always @(posedge clk)
        if (rst)       r <= {W{1'b0}};
        else if (load) r <= d;
        else if (up)   r <= r + 1'b1;
        else if (down) r <= r - 1'b1;
endmodule
```

- `if` / `else if` is checked from the top, so the order in which you write them is the order of priority. Swap the order and a different input wins
- When all 3 are 0, no `if` matches and nothing is assigned to `r`. The value is kept (as in 2-5)
- `r + 1'b1` and `r - 1'b1` are computed in W bits, and the overflow is thrown away. That gives the wrap-arounds 15 → 0 and 0 → 15

## Run it

```verilog
// tb_updown.v
module tb_updown;
    reg        clk;
    reg        rst;
    reg        load;
    reg  [3:0] d;
    reg        up;
    reg        down;
    wire [3:0] count;

    updown #(.W(4)) u (.clk(clk), .rst(rst), .load(load), .d(d), .up(up), .down(down), .count(count));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    // change the inputs 1 us after a rising edge; the next rising edge takes them in
    task step(input l, input [3:0] dd, input u_, input dn);
        begin
            load = l; d = dd; up = u_; down = dn;
            @(posedge clk); #1;
            $display("load=%b d=%2d up=%b down=%b -> count=%0d", l, dd, u_, dn, count);
        end
    endtask

    initial begin
        $dumpfile("updown.vcd");
        $dumpvars(0, tb_updown);
        rst = 1; load = 0; d = 0; up = 0; down = 0;
        @(posedge clk); #1 rst = 0;
        step(0, 0, 0, 0);    // do nothing
        step(1, 5, 0, 0);    // load 5
        step(0, 0, 1, 0);    // up
        step(0, 0, 1, 0);    // up
        step(0, 0, 1, 0);    // up
        step(0, 0, 0, 1);    // down
        step(0, 0, 0, 1);    // down
        step(1, 12, 1, 1);   // load beats up and down
        step(0, 0, 1, 1);    // up beats down
        step(1, 15, 0, 0);   // load 15
        step(0, 0, 1, 0);    // up: 15 -> 0
        step(0, 0, 0, 1);    // down: 0 -> 15
        step(0, 0, 0, 0);    // hold
        #20 $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall updown.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_updown updown.v tb_updown.v
./obj_dir/Vtb_updown
```

The `-Wall` lint passed with 0 warnings. When run, each `step` prints its inputs and `count` 1 µs after the rising edge.

```text
load=0 d= 0 up=0 down=0 -> count=0
load=1 d= 5 up=0 down=0 -> count=5
load=0 d= 0 up=1 down=0 -> count=6
load=0 d= 0 up=1 down=0 -> count=7
load=0 d= 0 up=1 down=0 -> count=8
load=0 d= 0 up=0 down=1 -> count=7
load=0 d= 0 up=0 down=1 -> count=6
load=1 d=12 up=1 down=1 -> count=12
load=0 d= 0 up=1 down=1 -> count=13
load=1 d=15 up=0 down=0 -> count=15
load=0 d= 0 up=1 down=0 -> count=0
load=0 d= 0 up=0 down=1 -> count=15
load=0 d= 0 up=0 down=0 -> count=15
```

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/08-updown-load.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 LOAD beats UP, UP beats DOWN, 15 wraps to 0
device: generic
time: 16us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1
  RST: edges 0s=1 6us=0
  LOAD: edges 0s=0 16us=1 26us=0 76us=1 86us=0 96us=1 106us=0
  UP: edges 0s=0 26us=1 56us=0 76us=1 96us=0 106us=1 116us=0
  DOWN: edges 0s=0 56us=1 96us=0 116us=1 126us=0
  D0: edges 0s=0 16us=1 26us=0 96us=1 106us=0
  D1: edges 0s=0 96us=1 106us=0
  D2: edges 0s=0 16us=1 26us=0 76us=1 86us=0 96us=1 106us=0
  D3: edges 0s=0 76us=1 86us=0 96us=1 106us=0
  Q0: edges 0s=0 25us=1 35us=0 45us=1 55us=0 65us=1 75us=0 95us=1 115us=0 125us=1
  Q1: edges 0s=0 35us=1 55us=0 65us=1 85us=0 105us=1 115us=0 125us=1
  Q2: edges 0s=0 25us=1 55us=0 65us=1 115us=0 125us=1
  Q3: edges 0s=0 55us=1 65us=0 85us=1 115us=0 125us=1
buses:
  D: D3..D0 dec
  Q: Q3..Q0 dec
cursors: [60us, 110us]
```

</details>

## Values to check (values obtained by running the simulation)

| Rising edge | Inputs | `count` |
| --- | --- | --- |
| 25 µs | load = 1, d = 5 | 5 |
| 35 µs to 55 µs | up = 1 (3 times) | 6, 7, 8 |
| 65 µs and 75 µs | down = 1 (2 times) | 7, 6 |
| 85 µs | load = 1, up = 1, down = 1 | 12 (load wins) |
| 95 µs | up = 1, down = 1 | 13 (up wins) |
| 105 µs | load = 1, d = 15 | 15 |
| 115 µs | up = 1 | 0 (after 15 it wraps around to 0) |
| 125 µs | down = 1 | 15 (after 0 it wraps around to 15) |

- At cursor X1 = 60 µs in Fig. 2, Q = 8; at X2 = 110 µs, Q = 15. X1 is after up has acted 3 times, X2 is after 15 has been loaded
- The 85 µs row checks the order of priority. Load, up and down are all 1, yet 12 goes in. In the 95 µs row load is off, only up acts, and the count becomes 13
- In the waveform, `count` changes only at the instant of a rising edge. It does not change at the times when `load` or `up` becomes 1 (16 µs, 26 µs, ...). The value is taken in at the next rising edge

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/08-updown-load.v` and the testbench in `sim/08-updown-load-tb.v`. The waveforms of the figure (the `edges` of the logic fence) were compared one by one with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | 0 warnings | 0 warnings | Agrees |
| `count` over the 13 steps | 0, 5, 6, 7, 8, 7, 6, 12, 13, 15, 0, 15, 15 | exactly matches the block in the text | Agrees |
| order of priority | load beats up and down, up beats down | 12 and 13 | Agrees |
| wrap-around | 15 → 0, 0 → 15 | the same | Agrees |
| Fig. 2 waveforms | CLK, RST, LOAD, UP, DOWN, D0–D3, Q0–Q3 | match the VCD | Agrees |

## Sources

Original work. Setting the order of priority by the sequence of `if` / `else if` is the usual Verilog practice.

See also: [Counter (digital) (Wikipedia)](https://en.wikipedia.org/wiki/Counter_(digital))
