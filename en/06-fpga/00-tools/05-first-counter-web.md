---
book: fpga
chapter: 0
id: 0-5
title: The first one — see the waveform of a counter in soft-fpga in the browser
tier: 50
source: 自作
board: —
device: WEB
ja: aa50d686ea630342fad3507cc9aecca8dbbcf3e4
---

# 0-5 The first one — see the waveform of a counter in soft-fpga in the browser

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

The first Verilog run in this book is one 8-bit counter.
Open the example `01-counter` of soft-fpga, published in the browser, and see how the 8 bits change at each clock.
There is nothing to install.

## Open it

Open [https://tommie-jp.github.io/soft-fpga/01-counter/](https://tommie-jp.github.io/soft-fpga/01-counter/).

The screen shows the following.

- **Run**: press it to run (the button text changes to `Pause`), press it again to stop
- **Reset**: returns the counter to 0 and stops
- **Speed**: the number of clocks advanced per drawing (about 60 times a second). The default is 200
- 8 waveforms named `b7` at the top to `b0` at the bottom. The left is the past, the right the latest

## Logic diagram

The inside of the counter is only an 8-bit register `r` and a circuit that adds 1. At each rising edge of the clock `r` becomes `r + 1`.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/plantuml/05-first-counter-web.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "r\n8-bit register\n(updated on the clock's rising edge)" as R #E8F0FE
rectangle "+ 1" as ADD #FFF8E1
rectangle "count[7:0]\noutput" as OUT #E6F4EA

R --> ADD : r
ADD --> R : r + 1
R --> OUT
@enduml
```

</details>

When `rst` becomes 1, `r` returns to 0 (asynchronous reset; the difference is in 2-3).

## Verilog

This is `examples/01-counter/verilog/counter.v` of soft-fpga as it is.

```verilog
module counter #(parameter W = 8) (
    input             clk,
    input             rst,
    output [W-1:0]    count
);
    reg [W-1:0] r;
    assign count = r;

    always @(posedge clk or posedge rst)
        if (rst) r <= {W{1'b0}};
        else     r <= r + 1'b1;
endmodule
```

- `parameter W = 8` is the number of bits. Here it is 8
- `always @(posedge clk or posedge rst)` means "act on the rising edge of the clock or the rising edge of the reset". On the browser screen the Reset button does the reset
- `r <= r + 1'b1` is the work of one clock. `<=` is read in detail in 2-2

The Verilator lint (`verilator --lint-only -Wall counter.v`) passes with no warnings (checked).

## Watch it

Press Run, let it run a little, then press Run again to stop. The waveforms flow from left to right.

- `b0` (the bottom one) is the finest and inverts at every clock
- `b1` inverts every 2 clocks, `b2` every 4 clocks. Each one up is twice as slow
- The top one, `b7`, inverts every 128 clocks

The counter counts in binary, so bit k inverts every 2<sup>k</sup> clocks.
The value of `count` is the binary number with `b7` as the top digit.

Drawn in advance with the `logic` fence, the waveforms on the screen look like the following. The browser screen has no unit of time; one horizontal pixel is one clock.
Here one clock is taken as 1 ms (a provisional scale for seeing how it counts).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/logic/05-first-counter-web.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 After reset, count goes 1 → 2 → 3 …
device: generic
time: 1ms/div
signals:
  CLK: dio0 clock 1kHz
  Q: dio1..dio8 counter on CLK rising start 1 wrap 256
buses:
  Count: Q7..Q0 dec
cursors: [2.25ms, 6.25ms]
trigger: CLK rising at 0s
```

</details>

## Values to check

The top two rows are values obtained by running the 01-counter of soft-fpga in the browser (after Reset, `step` was called 10 times and the ring buffer the screen uses was read). The rest are calculated values.

| Where to look | Value | What it shows |
| --- | --- | --- |
| `count` after advancing 1 clock right after reset | 1 | it starts counting from 0 and becomes 1 at the first rising edge |
| sequence of `count` over 10 clocks | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | it increases by 1 at each clock |
| period of `b0` (calculated value) | 2 clocks | it inverts at every clock |
| period of `b7` (calculated value) | 256 clocks | it inverts every 128 clocks |
| `count` after 255 (calculated value) | 0 | it is 8 bits, so it returns to 0 at 256 |

Running with Run increases the `cycles` number on the screen. With the speed at the default 200 and the display at 60 times a second,
about 12,000 clocks advance per second (calculated value). Running it for half a second actually gave 6,000 cycles.

## Verification by simulation (including items out of scope)

The tools are Icarus Verilog 12.0 and Verilator 5.042. `sim/05-first-counter-web.v` (the `counter.v` of the text as it is) and `sim/05-first-counter-web-tb.v` (releases the reset and advances 300 clocks) were added.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| count after advancing 1 clock right after reset | 1 | 1 | Agrees |
| sequence over 10 clocks | 1, 2, 3, …, 10 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | Agrees |
| count after 255 | 0 | 255 at clock 255, 0 at clock 256, 1 at clock 257 | Agrees |
| periods of b0 and b7 | 2 clocks and 256 clocks | agree from the counting rule (bit k has a period of 2<sup>k+1</sup> clocks) and the count sequence | Agrees |
| lint | no warnings | `verilator --lint-only -Wall` no warnings | Agrees |

The browser speed (about 12,000 clocks per second, 6,000 cycles in half a second) is a value of soft-fpga running in the browser, so it is not checked (out of scope).

## Sources

Original work. The waveform screen is the [01-counter of soft-fpga](https://tommie-jp.github.io/soft-fpga/01-counter/),
the Verilog is `examples/01-counter/verilog/counter.v` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga).
How the counter value is taken out inside the browser is in 4-1.
