---
book: fpga
chapter: 2
id: 2-4
title: Binary counter
tier: 50
source: 自作
device: WEB
ja: be71330a60d89c28f648c235790f6c21de43811b
---

# 2-4 Binary counter

A binary counter adds 1 at every rising edge of the clock. An 8-bit one counts from 0 to 255, and after 255 it goes back to 0.
It is made by putting eight of the D-FFs of 2-1 side by side and connecting "the present value + 1" to their inputs.

Each bit of the count follows a rule. The lowest bit toggles every clock, the bit above it every 2 clocks,
and the one above that every 4 clocks. Each bit changes at half the speed of the bit below it. This is the basis of the frequency division in 2-7.

This exercise runs on WEB (soft-fpga in the browser). Here the Verilog and its behavior were checked in Verilator.
Nothing is built, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/04-binary-counter.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 8-bit counter. Add 1 to the register and put it back into the register at the next rising edge

rectangle "register r\n(8 D-FFs)" as R #FFF8E1
rectangle "+1\n(adder)" as ADD #E6F4EA
rectangle "clk" as CLK
rectangle "rst" as RST
rectangle "count[7:0]" as OUT

CLK --> R : rising edge
RST --> R : set to 0
R --> ADD : r
ADD --> R : r + 1
R --> OUT : count
@enduml
```

</details>

## Verilog

```verilog
module counter #(
    parameter W = 8
) (
    input          clk,
    input          rst,
    output [W-1:0] count
);
    reg [W-1:0] r;

    assign count = r;

    always @(posedge clk)
        if (rst) r <= {W{1'b0}};
        else     r <= r + 1'b1;
endmodule
```

- `parameter W = 8` lets you change the number of bits (1-12)
- `r + 1'b1` is the adder, and `r <= ...` loads the eight D-FFs. When `rst` is 1, a synchronous reset (2-3) sets it to 0
- The ports (`clk` `rst` `count[W-1:0]`) are the same as `counter.v` in `examples/01-counter` of the upstream soft-fpga ([GitHub](https://github.com/tommie-jp/soft-fpga/tree/main/examples/01-counter)),
  so it can be swapped in as it is with the procedure of 4-3
  (the upstream one has an asynchronous reset. Either style works)

## Run it

```verilog
module tb_counter;
    reg clk;
    reg rst;
    wire [7:0] count;
    integer i, k;
    integer toggles [0:7];
    reg [7:0] prev;

    counter #(.W(8)) u (.clk(clk), .rst(rst), .count(count));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    initial begin
        $dumpfile("counter.vcd");
        $dumpvars(0, tb_counter);
        for (k = 0; k < 8; k = k + 1) toggles[k] = 0;
        rst = 1;
        #12 rst = 0;                       // 12 us: release before the rising edge (15)
        #1;                                // 13 us: before the first rising edge (15)
        prev = count;
        for (i = 0; i < 256; i = i + 1) begin
            @(posedge clk); #1;            // read 1 us after the rising edge
            for (k = 0; k < 8; k = k + 1)
                if (count[k] !== prev[k]) toggles[k] = toggles[k] + 1;
            prev = count;
        end
        for (k = 0; k < 8; k = k + 1)
            $display("bit %0d: toggles in 256 clocks = %0d", k, toggles[k]);
        #20 $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall counter.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_counter counter.v tb_counter.v
./obj_dir/Vtb_counter
```

The testbench counts how many times each bit toggles during 256 clocks and prints the counts.

To see it in the browser, bring up the counter waveforms with the procedure of 0-5 and swap in your own `counter.v` with 4-3.
The display in the browser was not checked in this exercise (the check went as far as Verilator).

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/04-binary-counter.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Each higher bit toggles at half the speed
device: generic
time: 20us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0 165us=1 170us=0 175us=1 180us=0 185us=1 190us=0 195us=1 200us=0
  Q0:  edges 0s=0 15us=1 25us=0 35us=1 45us=0 55us=1 65us=0 75us=1 85us=0 95us=1 105us=0 115us=1 125us=0 135us=1 145us=0 155us=1 165us=0 175us=1 185us=0 195us=1
  Q1:  edges 0s=0 25us=1 45us=0 65us=1 85us=0 105us=1 125us=0 145us=1 165us=0 185us=1
  Q2:  edges 0s=0 45us=1 85us=0 125us=1 165us=0
  Q3:  edges 0s=0 85us=1 165us=0
  Q4:  edges 0s=0 165us=1
  Q5:  edges 0s=0
  Q6:  edges 0s=0
  Q7:  edges 0s=0
buses:
  Count: Q7..Q0 dec
cursors: [100us, 180us]
```

</details>

## Values to check (values obtained by running the simulation)

The number of times each bit toggled during 256 clocks (printed by the testbench).

| Bit | Toggles | Toggle interval |
| --- | --- | --- |
| Q0 | 256 | every clock |
| Q1 | 128 | every 2 clocks |
| Q2 | 64 | every 4 clocks |
| Q3 | 32 | every 8 clocks |
| Q4 | 16 | every 16 clocks |
| Q5 | 8 | every 32 clocks |
| Q6 | 4 | every 64 clocks |
| Q7 | 2 | every 128 clocks |

- Each higher bit toggles half as many times. Q7 toggles twice in 256 clocks (it becomes 1 at clock 128 and goes back to 0 at clock 256)
- In Fig. 2 the count goes up by 1 at every rising edge (1 at 15 µs (microseconds), 2 at 25 µs, ...). Cursor X1 = 100 µs reads Count = 9 and X2 = 180 µs reads Count = 17
- In the window of Fig. 2 (200 µs = 20 clocks), Q4 becomes 1 at 165 µs (count 16). Q5 and above do not change inside the window
- The waveforms in the browser should show the same rule from Q0 to Q7 (each one half as fast)

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/04-binary-counter.v` and the testbench in `sim/04-binary-counter-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | 0 warnings | 0 warnings | Agrees |
| Toggles in 256 clocks | 256, 128, 64, 32, 16, 8, 4, 2 from Q0 to Q7 | Same (printed by the testbench) | Agrees |
| Waveforms of Fig. 2 (200 µs) | `edges` of Q0 to Q7 | match each bit of `count` in the VCD | Agrees |
| Count at the cursors | 9 at 100 µs, 17 at 180 µs | match the 9 and 17 rising edges up to 95 µs and 175 µs | Agrees |

The display in soft-fpga in the browser was not checked (out of scope).

## Sources

Original work. The shape of the module (the port names) follows `examples/01-counter` of soft-fpga
([https://github.com/tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga)).
