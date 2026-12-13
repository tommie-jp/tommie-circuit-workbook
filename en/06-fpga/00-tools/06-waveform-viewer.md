---
book: fpga
chapter: 0
id: 0-6
title: Tools for viewing waveforms — VCD and waveform viewers
tier: 100
source: 自作
board: —
device: SIM
ja: 7817e40b589cce18ea640c77feafc2a7b83e549b
---

# 0-6 Tools for viewing waveforms — VCD and waveform viewers

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

In 0-5 the waveform was seen in soft-fpga in the browser. To see the waveform of a simulation on a PC, write the waveform to a file and open it in a **waveform viewer**.
In this exercise a 4-bit counter runs in a testbench written only in Verilog, writes a VCD, and the VCD is opened in GTKWave.

3-2 is the exercise that writes a VCD from a C++ testbench and reads its contents. This exercise does the opposite: it writes not one line of C++ and concentrates on viewing in a viewer.

## Overview

- **VCD** (Value Change Dump) is a text file that lists the changes of signals. Every simulator can write it, so it is used to pass waveforms to viewers
- Calling the following two system tasks inside a Verilog testbench writes the waveform
  - `$dumpfile("name.vcd")`: sets the file to write
  - `$dumpvars(0, module_name)`: writes all signals from that module down (`0` means all levels of the hierarchy)
- With `--binary`, Verilator builds the testbench into a runnable form without any C++.
  Writing a wait such as `#50` in the testbench needs `--timing`, and writing the waveform needs `--trace`
- A waveform viewer is a tool that opens a VCD and shows the signals side by side. This exercise covers the following two
  - **GTKWave**: the long-standing standard. 3.3.116 was used to check this exercise
  - **Surfer**: a newer viewer. 0.5.0-dev (a development version) was used to check this exercise, as far as reading the same VCD
- For large waveforms there is a format smaller than VCD, **FST**. Verilator writes it with `--trace-fst`, and GTKWave opens it as it is

## Flow diagram

Fig. 1 is the flow from the testbench making the VCD to opening it in a viewer.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/plantuml/06-waveform-viewer.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "tb_counter4.v\nmakes the clock and reset\nand calls $dumpvars" as TB #E8F0FE
rectangle "counter4.v\n(circuit under test)" as DUT #E6F4EA
rectangle "Verilator\n(built with binary, trace, timing)" as VER #FFF8E1
rectangle "counter4.vcd" as VCD #FFF8E1
rectangle "GTKWave\nor Surfer" as VIEW #F3E5F5

TB --> VER
DUT --> VER
VER --> VCD : written when run
VCD --> VIEW : open
@enduml
```

</details>

## Verilog

The circuit under test is the same `counter4` as in 3-1.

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

The clock has a period of 100 ns. The reset is released at 175 ns. Releasing it between rising edges (50 ns, 150 ns …) makes the waveform easier to read.

```verilog
// tb_counter4.v
`timescale 1ns / 1ps
module tb_counter4;
    reg        clk;
    reg        rst_n;
    wire [3:0] q;

    counter4 dut (.clk(clk), .rst_n(rst_n), .q(q));

    initial begin                   // clock with a 100 ns period
        clk = 1'b0;
        forever #50 clk = ~clk;
    end

    initial begin
        $dumpfile("counter4.vcd");
        $dumpvars(0, tb_counter4);
        rst_n = 1'b0;
        #175 rst_n = 1'b1;          // release between rising edges
        #1000;
        $display("q = %0d", q);
        $finish;
    end
endmodule
```

- `` `timescale 1ns / 1ps `` is the declaration that makes `#50` read as 50 ns. Without it the unit of the wait is not defined
- `$finish` stops it. Without it the simulation never ends, because of the `forever` that makes the clock
- `q` is used in `$display` partly to avoid the `-Wall` lint warning about an "unused signal"

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall counter4.v
verilator --binary --trace -Wall --timing tb_counter4.v counter4.v --top-module tb_counter4
./obj_dir/Vtb_counter4
```

On the second line both `tb_counter4.v` and `counter4.v` passed with no warnings. The result of the run was as follows.

```text
q = 10
- tb_counter4.v:22: Verilog $finish
```

`counter4.vcd` (709 bytes) appears in the current directory.

- `--top-module tb_counter4` makes the testbench the top level. Without it Verilator chooses the top level itself
- The executable is named `V` + the name of the top level and is made under `obj_dir/`
- To write FST, give `$dumpfile` a name ending in `.fst` and add `--trace-fst` to the build.
  With the circuit of this exercise too, `counter4.fst` was made and was checked to convert back to VCD with `fst2vcd`

## Open it in a waveform viewer

### GTKWave

```bash
# bash on WSL2
gtkwave counter4.vcd
```

- Select `tb_counter4` in the **SST** (the tree of the signal hierarchy) at the top left, and the signals under it are listed at the bottom left
- Select the signals to see (`clk` `rst_n` `q`) and add them to the waveform pane on the right with **Append** (or Insert)
- With the mouse on the waveform pane, choose **Time → Zoom → Zoom Full** to see the whole
- For the value of the 4-bit `q`, right-click the signal and choose hexadecimal, decimal or binary in **Data Format**.
  The figure of this exercise is left in hexadecimal, so 10 shows as `A`
- Clicking on a waveform puts a vertical line (marker) at that time. The `Marker:` and `Cursor:` fields at the top show the time

Fig. 2 is the GTKWave screen opened with the steps above (opened and captured inside Xvfb).

![The GTKWave screen with counter4.vcd open](../../../06-fpga/00-tools/06-gtkwave.png)

### Surfer

```bash
# bash on WSL2
surfer counter4.vcd
```

Surfer also read the same VCD. Its operation differs from GTKWave, so see the Surfer documentation when you use it.
Instead of setting up GTKWave by hand each time, save the order of the signals in a `.gtkw` file (the GTKWave save file), and it opens with the same order from then on.

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 3 is a `logic` figure made by reading the values every 25 ns from the VCD;
it is not a waveform measured on hardware but a calculated figure. It has the same order as the GTKWave screen of Fig. 2.
Cursor X1 is in the middle of the first bit where `q` became 1 (250–275 ns), X2 in the middle of the bit where `q` became 10 (1150–1175 ns).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/logic/06-waveform-viewer.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 counter4 read from the VCD (every 25 ns)
device: generic
window: 1.2us
signals:
  clk: pattern 001100110011001100110011001100110011001100110011 bit 25ns
  rst_n: pattern 000000011111111111111111111111111111111111111111 bit 25ns
  q0: pattern 000000000011110000111100001111000011110000111100 bit 25ns
  q1: pattern 000000000000001111111100000000111111110000000011 bit 25ns
  q2: pattern 000000000000000000000011111111111111110000000000 bit 25ns
  q3: pattern 000000000000000000000000000000000000001111111111 bit 25ns
buses:
  q: q3 q2 q1 q0 dec
cursors: [262.5ns,1162.5ns]
```

</details>

## Values to check

| Where to look | Time (ns) | q |
| --- | --- | --- |
| initial state | 0 | 0 |
| rst_n becomes 1 | 175 | 0 |
| first rising edge (after reset is released) | 250 | 1 |
| last rising edge | 1150 | 10 |

- At the rising edges before the reset is released (50 ns, 150 ns), `q` stays 0
- From 250 ns to 1150 ns there are 10 rising edges, and `q` advances from 1 to 10 (`A` in hexadecimal)
- X1 and X2 are 900 ns apart, 9 clock periods. `q` increased by 9, from 1 to 10
- The time is the time inside Verilator, not the time on hardware. It does not mean a circuit running at 10 MHz was seen

## Verification by simulation

The tool is Verilator 5.042 (`--binary --trace --timing`). GTKWave and Surfer are on the PC, but the screen operations were not checked.
`sim/06-waveform-viewer.v` (counter4) and `sim/06-waveform-viewer-tb.v` (the testbench) were added as in the text.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`counter4.v`) | no warnings | no warnings | Agrees |
| output of `$display` | `q = 10` | `q = 10`, `$finish` stopped at 1 µs (175 + 1000 ns) | Agrees |
| size of `counter4.vcd` | 709 bytes | 709 bytes | Agrees |
| q at 250 ns | 1 | 1 | Agrees |
| q at 1150 ns | 10 | 10 | Agrees |
| number of rising edges (250–1150 ns) | 10 | 10 (q from 1 to 10) | Agrees |
| pattern of Fig. 3 (every 25 ns) | 6 lines, clk, rst_n, q0–q3 | the strings match exactly the 6 lines read from the VCD every 25 ns | Agrees |

Running the lint on the testbench without `--timing` gives the error `NEEDTIMINGOPT`. Build it as on the second line of the text (`--binary --trace -Wall --timing`).

## Sources

Original work. `$dumpfile` and `$dumpvars` are standard system tasks of Verilog.
`--binary` `--trace` `--trace-fst` `--timing` follow the [Verilator manual](https://veripool.org/guide/latest/).
GTKWave is at [gtkwave.sourceforge.net](https://gtkwave.sourceforge.net/), Surfer at [surfer-project.org](https://surfer-project.org/).
