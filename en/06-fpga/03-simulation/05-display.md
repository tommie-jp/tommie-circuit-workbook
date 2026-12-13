---
book: fpga
chapter: 3
id: 3-5
title: Printing a log with $display
tier: 100
source: 自作
board: —
device: SIM
ja: 7c7294c0da9f78c55f3db1f127294f126508f42d
---

# 3-5 Printing a log with $display

In 3-1 to 3-3, the C++ testbench printed values with `printf`. A Verilog testbench can do the same from inside,
with `$display`. **If you write the testbench in Verilog, the first way to see values is the `$display` family**.
In this exercise the four tasks `$display`, `$write`, `$strobe` and `$monitor` are run on the same counter,
and `$display` and `$strobe` show "written at the same time, yet the values differ".

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).
Verilator 5 with `--binary --timing` runs the Verilog testbench directly (as in 2-10).

## Overview

- `$display("format", value, ...)` fills the values into the format, prints one line and adds a newline. The same idea as `printf` in C
- `$write` uses the same format but **adds no newline**
- `$strobe` reads the values after all processing at that time is done and prints one line
- `$monitor`, once written, prints a line **every time any of its arguments changes**. To stop it, use `$monitoroff`
- `$fdisplay(fd, ...)` prints to a file. `fd` is the number returned by `$fopen`

| Format | What comes out | When q = 3 (4 bits) |
| --- | --- | --- |
| `%d` | decimal. The width matches the number of digits of the maximum value (2 digits) | one space + `3` |
| `%0d` | decimal, with no padding | `3` |
| `%h` | hexadecimal | `3` |
| `%b` | binary, as many digits as the bit width | `0011` |
| `%t` | time. `$timeformat` decides the form | `15 ns` |

The values in the table were checked by actually printing them in Icarus Verilog and Verilator (both gave the same).

## Logic diagram

Fig. 1 shows the circuit under test, `counter4` (the same as in 3-1), and where the testbench watches.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/05-display.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The testbench drives clk and rst_n and reads q with $display, $strobe and $monitor

rectangle "testbench\ntb_display" as TB #FFF8E1 {
  rectangle "makes clk\nchanges rst_n" as GEN
  rectangle "$display / $strobe\n$monitor / $write" as LOG #E6F4EA
}
rectangle "counter4\n(under test)" as DUT #E6F4EA
rectangle "standard output\nlog.txt" as OUT

GEN --> DUT : clk, rst_n
DUT --> LOG : q
LOG --> OUT
@enduml
```

</details>

## Verilog

The circuit under test is `counter4`, the same as in 3-1.

```verilog
// counter4.v
module counter4 (
    input  wire       clk,
    input  wire       rst_n,
    output reg  [3:0] q
);
    always @(posedge clk) begin
        if (!rst_n) q <= 4'd0;
        else        q <= q + 4'd1;
    end
endmodule
```

## Testbench

```verilog
// tb_display.v
`timescale 1ns/1ps
module tb_display;
    reg        clk;
    reg        rst_n;
    wire [3:0] q;
    integer    fd;

    counter4 dut (.clk(clk), .rst_n(rst_n), .q(q));

    initial clk = 1'b0;
    always #5 clk = ~clk;                         // period 10 ns

    initial begin
        $timeformat(-9, 0, " ns", 5);             // print %t in the form "15 ns"
        fd = $fopen("log.txt", "w");
        rst_n = 1'b0;
        #1;
        $display("%t rst_n=%b q=%0d (0x%h, 0b%b)", $time, rst_n, q, q, q);

        #11 rst_n = 1'b1;                         // release the reset at 12 ns
        repeat (3) begin
            @(posedge clk);
            $display("%t display q=%0d", $time, q);
            $strobe ("%t strobe  q=%0d", $time, q);
            $fdisplay(fd, "%0d", q);              // it can also write to a file
        end

        #1;
        $write("write adds no newline: ");
        $write("q=%0d ", q);
        $write("\n");

        $monitor("%t monitor q=%0d", $time, q);   // one line every time q changes
        repeat (3) @(posedge clk);
        #1 $monitoroff;                           // nothing more from here on
        @(posedge clk);
        $fclose(fd);
        $finish;
    end
endmodule
```

- `$time` returns the present time as an integer in the unit of `` `timescale `` (ns here)
- `$timeformat(-9, 0, " ns", 5)` decides how `%t` is printed: the unit is 10 to the minus 9th (ns), 0 decimal places, a space and `ns` after it, and a width of 5
- `@(posedge clk)` means "wait until the rising clock edge". Pay attention to `$display` and `$strobe` after the wait

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall counter4.v
verilator --binary --timing --timescale 1ns/1ps --top-module tb_display counter4.v tb_display.v
./obj_dir/Vtb_display
cat log.txt
```

Lint of `counter4.v` passed with no warnings. Adding `-Wall` to the build that includes the testbench stopped it with a `SYNCASYNCNET` warning where `$strobe` and `$monitor`
read `q`. So the build in this exercise was run without `-Wall`.
Lint of the circuit under test is taken on `counter4.v` alone.

The result of running it was as follows (Verilator 5.042).

```text
 1 ns rst_n=0 q=0 (0x0, 0b0000)
15 ns display q=0
15 ns strobe  q=1
25 ns display q=1
25 ns strobe  q=2
35 ns display q=2
35 ns strobe  q=3
write adds no newline: q=3 
45 ns monitor q=4
55 ns monitor q=5
65 ns monitor q=6
```

`log.txt` received `0`, `1` and `2` written by `$fdisplay`, one per line.

- **At the same rising edge at 15 ns, `$display` gave `q=0` and `$strobe` gave `q=1`.**
  When `@(posedge clk)` returns, `q <= q + 1` (a nonblocking assignment) of `counter4` has not yet taken effect.
  `$display` reads on the spot, so it gets 0 from before the update; `$strobe` reads after the updates at that time are done, so it gets 1 from after the update.
  The order of nonblocking assignments was seen in 2-2
- When you want "the value at the rising edge", remember that `$display` gives the value before the update and `$strobe` the value after it.
  If in doubt, read at the falling edge as in 3-3, and either one reads the updated value reliably
- `$monitor` printed a line only at the times `q` changed (45, 55, 65 ns). It prints nothing at clocks where `q` does not change.
  Icarus Verilog (3-6) also printed a line at the time `$monitor` was written (36 ns). Verilator 5.042 did not
- The `q` on the 1 ns line was 0 in Verilator. In Icarus Verilog the same line shows `q=x`. This difference is seen in 3-6

## Instrument settings

Nothing is built, so no instrument is used. The changes of `clk`, `rst_n` and `q` during the run are drawn in Fig. 2 in the same form as a logic analyzer screen.
It is not a waveform measured on hardware but a figure made from the change times in a VCD written by Verilator.
Cursor X1 (13 ns) is just before the rising edge at 15 ns and matches the value `$display` read (`q` = 0).
X2 (17 ns) is after the rising edge and matches the value `$strobe` read (`q` = 1).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/05-display.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Edge at 15 ns. $display reads 0, $strobe 1
device: generic
time: 5ns/div
signals:
  clk: edges 0ns=0 5ns=1 10ns=0 15ns=1 20ns=0 25ns=1 30ns=0 35ns=1 40ns=0 45ns=1 50ns=0
  rst_n: edges 0ns=0 12ns=1
  q0: edges 0ns=0 15ns=1 25ns=0 35ns=1 45ns=0
  q1: edges 0ns=0 25ns=1 45ns=0
  q2: edges 0ns=0 45ns=1
  q3: edges 0ns=0
buses:
  q: q3 q2 q1 q0 dec
cursors: [13ns, 17ns]
```

</details>

## Values to check

| Time | q read by `$display` | q read by `$strobe` | Note |
| --- | --- | --- | --- |
| 15 ns (first rising edge) | 0 | 1 | the reset was released at 12 ns |
| 25 ns | 1 | 2 | |
| 35 ns | 2 | 3 | |

- On every line, the `$strobe` value is 1 more than the `$display` value
- There are three `$monitor` lines, at 45, 55 and 65 ns, matching the times `q` became 4, 5 and 6 (Fig. 2 is drawn up to 50 ns, so only `q` = 4 at 45 ns is visible)
- After `$monitoroff` at 66 ns, nothing was printed even past the rising edge at 75 ns

## Verification by simulation

`counter4` and `tb_display.v` from the text were run again in both Verilator 5.042 and Icarus Verilog 12.0
(`sim/01-testbench.v`, `sim/05-display-tb.v`).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint of `counter4.v` | no warnings | no warnings | Agrees |
| `-Wall` with the testbench | stops on `SYNCASYNCNET` | stops on the same warning | Agrees |
| 11 lines of Verilator output | the run result in the text | all lines agree | Agrees |
| `$display` and `$strobe` at 15 ns | q=0 and q=1 | same | Agrees |
| `$monitor` lines | 45, 55, 65 ns | same | Agrees |
| `log.txt` | 0, 1, 2 | same | Agrees |
| Difference in Icarus Verilog | `q=x` at 1 ns, one `$monitor` line at 36 ns | same | Agrees |
| Format table (q = 3) | `%d` gives one space + 3, `%0d` and `%h` give 3, `%b` gives 0011, `%t` gives 15 ns | same (in both tools) | Agrees |
| edges of Fig. 2 (change times in the VCD) | q changes at 15, 25, 35, 45 ns, rst_n at 12 ns | agrees with the Icarus VCD | Agrees |

## Sources

Original work. `$display`, `$strobe` and `$monitor` are defined in Clause 21 (input/output system tasks) of IEEE 1800-2017.
Their handling in Verilator follows the [Verilator manual](https://veripool.org/guide/latest/).
