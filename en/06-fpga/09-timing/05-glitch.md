---
book: fpga
chapter: 9
id: 9-5
title: Glitches — narrow pulses on a combinational output
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-18
ja: f9fb723044226a1e325b903f51c5c45e9c685ae8
---

# 9-5 Glitches — narrow pulses on a combinational output

> [!WARNING]
> **This has not been built on a breadboard and measured with the AD3.** The number and width of the pulses were measured inside a Tang Nano 20K
> with the circuit of the text and a counting circuit (2026-12-18, "Measured on hardware"). What was measured is `y` inside the FPGA, not the waveform at the pin. Nothing was measured on the 9K.
> The 2 ns and 45 ns in the simulation are **a model with values chosen on purpose**.

In the PWM of 2-11 we wrote that "receiving `out` with one more FF reduces whiskers (glitches)". This exercise makes those whiskers.

A **glitch** is a narrow pulse that appears for an instant on the output of a combinational circuit. An output that by its equation should stay 0 goes to 1 at the moment an input changes.

The cause is that the same input travels **along separate paths** and reaches the combinational circuit **at different times**.
For example, `y = a ^ a` is always 0 by the equation, but if one `a` arrives a little late,
then for the length of that delay `a ^ (a before the delay)` and `a ^ (a after the delay)` disagree, and `y` becomes 1.

## Overview

- **Simulation**: Verilator has no delays, so `y = a ^ a` is always 0 and **no** glitch appears. A model with delays written with `#` does show one
- **Hardware**: LUTs and routing always have delay, and a pulse appears for the difference between the delays.
  The width is only a few ns, though, **too fast** for the AD3 Logic (8 ns per sample), which **may not see it or may miss it**
- A glitch is **harmless as long as it avoids the rising clock edge**. If an FF receives the signal, it only has to be settled at the rising edge
  (the window of 9-1, the maximum frequency of 9-3)
- It does harm when the combinational output is **used as a clock**, **used as an asynchronous reset or set**,
  or **sent straight to an outside instrument**. One glitch makes an FF act one extra time
- There are two remedies. **(1) Receive the combinational output with an FF and use the FF output. (2) Let only one signal change at a time** (make a counter Gray code, for example)

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/plantuml/05-glitch.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 a split into 2 paths and XORed. A pulse appears for the delay difference, though the logic is 0

rectangle "a\n(27 MHz / 16)" as A #E8F0FE
rectangle "LUT × M\n(delayed path)" as D #FFF8E1
rectangle "XOR\n(a ^ delayed a)" as X #E6F4EA
rectangle "y_raw\n(IO74)" as Y #F3E5F5
rectangle "FF\n(27 MHz)" as F #FFF8E1
rectangle "y_reg\n(IO77)" as R #F3E5F5

A --> D
A --> X : direct
D --> X
X --> Y
X --> F
F --> R
@enduml
```

</details>

## Verilog

### glitch.v

The delayed side is made by placing M Gowin LUTs (`LUT1`) directly. For the same reason as in 9-4, the synthesis tool
folds `a ^ a` to 0 and removes it. LUTs placed directly are not removed.

```verilog
// glitch.v  The logic is always 0 (a ^ a), yet the delay difference makes a narrow pulse
// The delayed path is made of M Gowin LUT1 placed directly (so the synthesis tool does not remove them)

`ifdef VERILATOR
/* verilator lint_off DECLFILENAME */
module LUT1 #(parameter [1:0] INIT = 2'b00) (input wire I0, output wire F);
    assign F = INIT[I0];
endmodule
/* verilator lint_on DECLFILENAME */
`endif

module glitch #(
    parameter M = 16           // number of LUTs on the delayed side
) (
    input  wire a,
    output wire y              // the logic is a ^ a = 0
);
    wire [M:0] d;              // d[0] = a. d[i] is a after i stages
    assign d[0] = a;

    genvar i;
    generate
        for (i = 0; i < M; i = i + 1) begin : dly
            LUT1 #(.INIT(2'b10)) buffer (.I0(d[i]), .F(d[i+1]));   // INIT = 2'b10 is F = I0 (passes the input through)
        end
    endgenerate

    assign y = a ^ d[M];
endmodule
```

- A LUT1 with `INIT = 2'b10` is `F = I0` (passes the input through). With M of them in a row, a arrives M stages late
- `y = a ^ d[M]` is the same as `a ^ a` by the equation, and always 0

### Top level (top_glitch.v)

```verilog
// top_glitch.v  From a, divided down from 27 MHz, make the glitch output and the same output received by an FF
module top_glitch #(
    parameter M = 16
) (
    input  wire clk,           // pin 4. The board's 27 MHz
    output wire a_out,         // pin 73. a (27 MHz / 16 = 1.6875 MHz)
    output wire y_raw,         // pin 74. The combinational output as it is
    output reg  y_reg          // pin 77. The same output received by an FF
);
    reg [3:0] cnt;
    initial cnt = 4'd0;
    always @(posedge clk)
        cnt <= cnt + 4'd1;

    wire a = cnt[3];           // toggles every 8 clocks (27 MHz / 16)
    wire y;

    glitch #(.M(M)) g (.a(a), .y(y));

    assign a_out = a;
    assign y_raw = y;

    always @(posedge clk)
        y_reg <= y;
endmodule
```

The constraints file `glitch.cst`. How to write it is in 8-5.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "a_out" 73;
IO_PORT "a_out" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "y_raw" 74;
IO_PORT "y_raw" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "y_reg" 77;
IO_PORT "y_reg" IO_TYPE=LVCMOS33 DRIVE=8;
```

```bash
# bash on WSL2
verilator --lint-only -Wall top_glitch.v glitch.v
```

Lint passed with 0 warnings (Verilator 5.042).

## Simulation

### The delay model

A model with the delay DLY written with `#`. **It is not the real delay.** Two cases are made: a small delay (2 ns), and a delay
longer than 1 clock (37 ns), 45 ns.

```verilog
// glitch_model.v  A "model" of glitch. The delay DLY is put on the delayed side with # (not the real delay)
module glitch_model #(
    parameter real DLY = 2.0   // delay of the delayed side (ns). A value chosen for the model
) (
    input  wire a,
    output wire y,             // the logic is a ^ a = 0
    output wire d              // the delayed a (brought out to see it in the waveform)
);
    assign #(DLY) d = a;
    assign y = a ^ d;
endmodule
```

The testbench sends the same `a` through (1) `glitch.v` without delay, (2) the 2 ns model and (3) the 45 ns model,
also receives the outputs of (2) and (3) with 27 MHz FFs, and counts the pulses.

```verilog
// tb_glitch.v  Send the same a through the circuit without delay, the 2 ns model and the 45 ns model, and count the pulses
module tb_glitch;
    localparam real HALF = 18.5185;    // half period of 27 MHz (ns)

    reg        clk = 0;
    reg  [3:0] cnt = 4'd0;
    wire       a = cnt[3];             // toggles every 8 clocks (27 MHz / 16)
    wire       y_zero;                 // delay 0 (the LUT chain of glitch.v. Delay 0 in the simulator)
    wire       y_2, d_2;               // the 2 ns model
    wire       y_45, d_45;             // the 45 ns model (longer than 1 clock, 37 ns)
    reg        yr_2 = 0, yr_45 = 0;    // each received by a 27 MHz FF
    integer    n_a = 0, n_zero = 0, n_2 = 0, n_45 = 0, n_r2 = 0, n_r45 = 0;

    glitch #(.M(16)) g0 (.a(a), .y(y_zero));
    glitch_model #(.DLY(2.0))  g2  (.a(a), .y(y_2),  .d(d_2));
    glitch_model #(.DLY(45.0)) g45 (.a(a), .y(y_45), .d(d_45));

    always #(HALF) clk = ~clk;
    always @(posedge clk) begin
        cnt  <= cnt + 4'd1;
        yr_2  <= y_2;
        yr_45 <= y_45;
    end

    always @(posedge a or negedge a) n_a = n_a + 1;
    always @(posedge y_zero) n_zero = n_zero + 1;
    always @(posedge y_2)    n_2    = n_2 + 1;
    always @(posedge y_45)   n_45   = n_45 + 1;
    always @(posedge yr_2)   n_r2   = n_r2 + 1;
    always @(posedge yr_45)  n_r45  = n_r45 + 1;

    initial begin
        $dumpfile("glitch.vcd");
        $dumpvars(0, tb_glitch);
        #10000;
        $display("a changed %0d times", n_a);
        $display("circuit with delay 0  : %0d pulses on y", n_zero);
        $display("2 ns model            : %0d pulses on y, %0d pulses on the FF output", n_2, n_r2);
        $display("45 ns model           : %0d pulses on y, %0d pulses on the FF output", n_45, n_r45);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only --timing -Wall glitch_model.v
verilator --timescale 1ns/1ps --binary --timing --trace --top-module tb_glitch glitch.v glitch_model.v tb_glitch.v
./obj_dir/Vtb_glitch
```

Lint of `glitch_model.v` passed with 0 warnings. The run gave the following (over 10 µs).

```text
a changed 33 times
circuit with delay 0  : 0 pulses on y
2 ns model            : 33 pulses on y, 0 pulses on the FF output
45 ns model           : 33 pulses on y, 33 pulses on the FF output
```

### Waveforms

The VCD drawn in the form of a logic analyzer screen (waveforms of the model).
D2 and D45 are a delayed by 2 ns and 45 ns. Y2 and Y45 are `a ^ D`. YR2 and YR45 are those received by a 27 MHz FF.
YZ is the output of `glitch.v` without delay.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/05-glitch-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Y2 pulses 2 ns, Y45 45 ns. FF catches only Y45
device: generic
time: 12ns/div
start: 270ns
signals:
  CLK: edges 0s=0 277.785ns=1 296.304ns=0 314.823ns=1 333.342ns=0 351.861ns=1 370.38ns=0 388.899ns=1
  A: edges 0s=0 277.785ns=1
  D2: edges 0s=0 279.785ns=1
  Y2: edges 0s=0 277.785ns=1 279.785ns=0
  D45: edges 0s=0 322.785ns=1
  Y45: edges 0s=0 277.785ns=1 322.785ns=0
  YR2: edges 0s=0
  YR45: edges 0s=0 314.823ns=1 351.861ns=0
  YZ: edges 0s=0
cursors: [279ns, 318ns]
```

</details>

## Values to check (values obtained by running the simulation)

| Time | What happened |
| --- | --- |
| 277.8 ns | a goes 0 → 1. Y2 and Y45 go to 1 together (the delayed side is still 0, so `a ^ 0 = 1`) |
| 279.8 ns | D2 goes to 1 and Y2 returns to 0. Width 2 ns |
| 314.8 ns | Rising edge. Y45 is still 1, so the FF (YR45) catches 1. YR2 stays 0 |
| 322.8 ns | D45 goes to 1 and Y45 returns to 0. Width 45 ns |
| 351.9 ns | Rising edge. Y45 is back at 0, so YR45 also returns to 0. The width of YR45 is 1 clock (37 ns) |

- At cursor X1 = 279 ns in Fig. 2, A = 1, D2 = 0, Y2 = 1 (inside the 2 ns pulse). At X2 = 318 ns, D45 = 0, Y45 = 1, YR45 = 1
- The circuit with delay 0 (YZ) gives 0 pulses although a changes 33 times. **In simulation, the glitch of this circuit cannot be seen**
- The 2 ns pulses were not caught by the FF (YR2), because each appears just after a rising edge and ends before the next one
- The 45 ns pulses are longer than 1 clock (37 ns), so they always span a rising edge, and the FF caught them.
  **Even with an FF receiving it, a glitch does not go away if the combinational delay exceeds 1 clock** (it breaks the window of 9-1)

**What this cannot show**: the real pulse width (the 2 ns and 45 ns of the model are chosen values). The widths measured inside the 20K are in "Measured on hardware" later on.

## Synthesis and place-and-route

3 of the 4 steps for the 20K in 8-25 were run (yosys 0.70+16, nextpnr 0.11.1-179 and gowin_pack of the OSS CAD Suite. The board was not programmed).

```bash
# bash on WSL2
yosys -p "read_verilog top_glitch.v glitch.v; synth_gowin -family gw2a -top top_glitch -json g.json; stat"
nextpnr-himbaechel --json g.json --write pg.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=glitch.cst --freq 27
gowin_pack -d GW2A-18C -o g.fs pg.json
```

- Synthesis gave 5 DFFs (4 for cnt and `y_reg`), 4 ALUs, 17 LUT1 (16 on the delayed path + 1) and 1 LUT2 (the XOR).
  The 16 LUTs placed directly were not removed. nextpnr used 24 LUT4, 6 ALU, 5 DFF and 4 IOB
- **The nextpnr `Max frequency` falls nearly in inverse proportion to M.** The slowest path goes from an FF of `cnt` through all the LUTs in the row into `y_reg`.
  Dividing 1 ÷ frequency by M gives, where M is large, about 0.7 ns per stage on the 20K and 1.4 ns on the 9K (LUT plus wire)

  | M | 20K | 9K |
  | --- | --- | --- |
  | 4 | 267.45 MHz | 145.58 MHz |
  | 16 | 81.73 MHz | 40.49 MHz |
  | 64 | 21.93 MHz | 11.39 MHz |
  | 256 | 5.61 MHz | 2.81 MHz |
  | 1024 | 1.41 MHz | 0.72 MHz |

- With M of 64 or more, it does not reach 27 MHz: nextpnr prints `FAIL at 27.00 MHz` and stops with exit code 1. It is telling you that the delayed path is longer than 1 clock (37 ns),
  the 45 ns case of the model above. **The tool warns in advance about a circuit whose glitch does not go away even when received in `y_reg`**
- With 16 LUTs on the delayed path, the real pulse width was 9.6 ns (after `a` rises) and 8.6 ns (after it falls) ("Measured on hardware")

## Schematic

DIO0, DIO1 and DIO2 of the AD3 are Logic inputs that read IO73 (`a_out`), IO74 (`y_raw`) and IO77 (`y_reg`, header position 05).
IO75 (position 03) is not used, because on the board it goes to the boot selection (BOOT) of the BL616 (8-2).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/05-glitch-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 DIO0, DIO1, DIO2 read a_out, y_raw, y_reg
parts:
  AD:
    type: device
    at: 4,4
    label: AD3
    pins: [DIO0, DIO1, DIO2, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5.2
  G2: ground 10.5,5
wires:
  - AD.DIO0 -- U1.IO73
  - AD.DIO1 -- U1.IO74
  - AD.DIO2 -| 6,4.75
  - U1.IO77 -- 6,4.75
  - AD.GND -| 5.5,5.2
  - U1.GND39 -| 10.5,5
```

</details>

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Power and programming over USB-C |
| — | Breadboard (half, 30 columns) | 1 | |
| — | Jumper wire | 9 | 3 for GND, 3 for DIO, 3 for the battery + |
| BAT | 3 AA batteries and battery box (4.5 V) | 1 | Power supply for running away from the PC (8-3) |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | Logic reads IO73, IO74 and IO77 |

The supply is **3.3 V** (the FPGA pins), not the default 5 V. 5 V would destroy them (0-3).
Set the AD3 DIO to **3.3 V** (0-4).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/05-glitch-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 8-3 plus DIO2 (i14), IO73, IO74, IO77 to DIO0-DIO2
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - AD.DIO1 -- i11 yellow
  - AD.DIO2 -- i14 blue
```

</details>

- a is 1.6875 MHz, within the range of the breadboard (3 MHz and below). The narrow pulse itself contains faster components.
  **The parasitic capacitance of the breadboard wires can round off an ns pulse.** If it disappears, shorten the wires
- The battery wiring is the same as in 8-3 (D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time).
  **Whether the board runs when powered from the `5V` pin has not been checked** (8-3). Programming needs a USB-C cable
- On the 20K, `5V` is position 40 (column 10) and `GND` is position 39 (column 11)

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin map and constraints file for the 9K (Fig. 6, Fig. 7)</summary>

On the 9K (8-2), place it as in Fig. 4 of 8-3 (`@ b10` on a full breadboard, with the batteries and the diode in columns 1–9 on the left), and connect DIO0–DIO2 to positions 01–03 of the bottom row (j10–j12).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/05-glitch-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 6 With the 9K. DIO0-DIO2 read IO38, IO37, IO36
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, DIO2, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,5.2
  G2: ground 10.5,9
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.DIO1 -| 5.5,3.48
  - U1.IO37 |- 5.5,3.48
  - AD.DIO2 -| 6,3.72
  - U1.IO36 |- 6,3.72
  - AD.GND -| 3.5,5.2
  - U1.GND -| 10.5,9
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/05-glitch-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 7 With the 9K. DIO0-DIO2 to header 01-03 (IO38-IO36)
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b15 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
  - AD.DIO2 -- j12 blue
```

</details>

| Signal | 20K pin | 9K pin |
| --- | --- | --- |
| `clk` (the board's 27 MHz) | 4 | 52 (8-25) |
| `a_out` (DIO0) | IO73 (position 01) | IO38 (position 01) |
| `y_raw` (DIO1) | IO74 (position 02) | IO37 (position 02) |
| `y_reg` (DIO2) | IO77 (position 05) | IO36 (position 03) |

Only the 4 `IO_LOC` lines of the constraints file change. The file is `sim/05-glitch.cst`.

```text
IO_LOC "clk" 52;
IO_LOC "a_out" 38;
IO_LOC "y_raw" 37;
IO_LOC "y_reg" 36;
```

Synthesis and place-and-route passed with the 3 steps of 8-4 (yosys 0.70+16, nextpnr 0.11.1-179. The board was not programmed).

```bash
# bash on WSL2
yosys -p "read_verilog top_glitch.v glitch.v; synth_gowin -top top_glitch -json g.json; stat"
nextpnr-himbaechel --json g.json --write pg.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=glitch.cst --freq 27
gowin_pack -d GW1N-9C -o g.fs pg.json
```

- Synthesis gave DFF 5, ALU 4, LUT1 17 and LUT2 1, the same as on the 20K
- The nextpnr `Max frequency` is 40.49 MHz with M = 16 (81.73 MHz on the 20K). It falls as M grows, as on the 20K (table above)
- The 9K has a different FPGA family (GW1NR-9), so **the pulse width (the delay of the 16 LUTs on the delayed path) is not necessarily the same as on the 20K**. Measure it and write it here
- On the 9K, `5V` is position 31 (column 27) and `GND` is position 26 (column 32), in different places from the 20K (8-3)
- **`IO79`–`IO86` in the right row are 1.8 V**, so they are not used for the wires of this exercise (0-3). IO36–IO38 are 3.3 V
- The board name for programming is `tangnano9k` (not run)

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0, DIO1 and DIO2. DIO at 3.3 V. Common GND (0-4) |
| Time base | 100 ns/div (1 µs window). The half period of a (296 ns) is about 3 divisions |
| Sampling | 125 MS/s (the limit of the AD3 Logic). 1 sample = 8 ns. **Pulses narrower than 8 ns are missed** |
| Trigger | Rising edge of DIO0 (a_out) (repeated) |

## Expected Logic screen

Fig. 5 is **an example that assumes a pulse width of 24 ns (3 samples)**. The real width is set by the delay of the 16 LUTs on the delayed path and is unknown until measured.
If it is narrower than 8 ns, it does not appear on the Logic screen, or appears as a single sample.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/05-glitch-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 5 Example (24 ns). y_raw pulses, y_reg stays 0
device: ad3
time: 100ns/div
start: -100ns
sample: 125MHz
signals:
  a_out: dio0 clock 1.6875MHz
  y_raw: dio1 pattern 0000000000000000000000000111111000000000000000000000000000000000000000000000000000000000000000000001111110000000000000000000000000000000000000000000000000000000000000000000011111100000000000000000000000000000000000000000000000000000000000000000000111111 bit 4ns from -100ns
  y_reg: dio2 low
cursors: [8ns, 200ns]
trigger: a_out rising at 0s
```

</details>

## Values to check

Values from the simulation and calculated values. Not measured with the AD3. The values measured inside the FPGA are in the next section, "Measured on hardware".

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Frequency of a | 1.6875 MHz (period 592.6 ns) | 27 MHz ÷ 16 (calculated value) |
| Interval between changes of a | 296.3 ns | calculated value |
| y in the simulation without delay | always 0 (0 pulses) | simulation |
| Width of the `y_raw` pulses (M = 16) | 9.6 ns (after `a` rises), 8.6 ns (after it falls). Value inside the FPGA | measured inside the 20K ("Measured on hardware"). AD3 Logic samples in 8 ns steps, so a pulse may or may not fall on a sample |
| Number of `y_raw` pulses | 1 for each change of a. Counted inside the 20K: 3,375,000 per second, not one off | hardware (inside the FPGA) |
| Pulses on `y_reg` | 0 (for M = 4, 8 and 16, never 1 in 20 seconds) | hardware (inside the FPGA) |

Measured with M at 4, 8 and 16, the pulse width grew almost in proportion to M (next section).
Once the width exceeds 37.04 ns, pulses should also appear on `y_reg` (as with the 45 ns model in the simulation).
Each LUT adds 0.5–0.6 ns, so M = 64 should give around 37 ns, but nextpnr stops for M = 64 saying it does not reach 27 MHz, so it was not measured.
If the width is too narrow for Logic, read `y_raw` with the AD3 Scope (check first that its bandwidth and sampling are enough).

### Measured on hardware

Three copies of `top_glitch` with M = 4, 8 and 16 were put in a Tang Nano 20K, and the following three things were counted inside the FPGA (`npm run fpga:hw -- 9-5`, 2026-12-18).
`glitch.v` and `top_glitch.v` are unchanged from the text. The outputs for M = 16 were also put on the same pins as in the text (IO73, IO74, IO77).

- **Number of pulses**: an FF toggling on the rising edge of `y`. This does on purpose the "harmful" use in the text (using a combinational output as a clock), and counts the FF moving once per glitch
- **Number of clocks in which `y_reg` was 1**
- **Pulse width**: `y` was sampled continuously at 47.317 MHz from the clock chip MS5351 on the board (15-9; a crystal separate from the board's 27 MHz), and the fraction of ones was counted.
  The phase between the two clocks drifts little by little, so **fraction of ones = pulse width × pulses per second**. This gives widths much finer than the sampling interval (21 ns).
  Sampling again at 31.123 MHz gave the same widths to within 0.01 ns

| M | Pulses (10 seconds) | `y_reg` at 1 | Width (after `a` rises) | Width (after it falls) | Tool estimate |
| --- | --- | --- | --- | --- | --- |
| 4 | 33,750,000 | 0 | 2.53 ns | 2.38 ns | 2.41 ns |
| 8 | 33,750,000 | 0 | 4.80 ns | 4.53 ns | 4.47 ns |
| 16 | 33,750,000 | 0 | 9.55 ns | 8.56 ns | 8.70 ns |

- **A pulse appeared every time a changed.** 33,750,000 in 10 seconds (27 MHz ÷ 8 × 10 seconds), not one off. Even an output that is always 0 in the equation makes an FF move 3.375 million extra times a second when used as a clock
- **The FF output `y_reg` was never 1.** The pulse ends within 10 ns after a changes and has settled by the next rising edge (37 ns later)
- Going from M = 4 to 16 made the width 7.0 ns longer (6.2 ns after falling). That is 0.59 ns (0.52 ns) per LUT, in good agreement with the delay of one stage measured in 9-4 (average 0.58–0.62 ns)
- The tool estimate is the difference between the delayed path and the direct path arriving at the XOR, from the delays (typical values) nextpnr wrote out with `--sdf`. The average of rising and falling was 2–5 % longer than the estimate.
  The estimate does not separate rise from fall, but on the real chip the width after rising is 6–12 % longer
- The width is the length of the delayed path **minus the length of the direct path**. For M = 4 the direct path has 1.0 ns of routing alone, which shortens the width by that much (estimate)
- A broken circuit (one side of the XOR inverted: `y = a ^ ~d[M]`) made `y_reg` 1 on every clock and failed

## Verification by simulation (including items out of scope)

The 4 files in the text were run again with Verilator 5.042 and Yosys 0.70+16. They are `sim/05-glitch.v` `sim/05-glitch-top.v` `sim/05-glitch-model.v` `sim/05-glitch-tb.v`.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`top_glitch.v` and `glitch.v`, `glitch_model.v`) | 0 warnings | 0 | Agrees |
| changes of a | 33 | 33 | Agrees |
| pulses of the circuit with delay 0 | 0 | 0 | Agrees |
| 2 ns model | 33 on y, 0 on the FF output | same | Agrees |
| 45 ns model | 33 on y, 33 on the FF output | same | Agrees |
| times in Fig. 2 and in the values to check | at 277.8 ns Y2 and Y45 go to 1, at 279.8 ns Y2 to 0, at 314.8 ns YR45 to 1, at 322.8 ns Y45 to 0, at 351.9 ns YR45 to 0 | same (VCD) | Agrees |
| 9K synthesized cells (Yosys 0.70+16) | DFF 5, ALU 4, LUT1 17, LUT2 1 | DFF 5, ALU 4, LUT1 17, LUT2 1 | Agrees |
| 20K synthesized cells (Yosys 0.70+16, `-family gw2a`, M = 4, 16, 64, 256, 1024) | DFF 5, ALU 4, LUT1 17, LUT2 1 at M = 16 | same (M + 1 LUT1) | Agrees |
| 20K nextpnr (M = 16, `--freq 27`) | LUT4 24, ALU 6, DFF 5, IOB 4, 81.73 MHz | same (PASS at 27.00 MHz) | Agrees |
| 20K `Max frequency` for M = 4, 16, 64, 256, 1024 | 267.45, 81.73, 21.93, 5.61, 1.41 MHz | same. With M = 64 or more, FAIL at 27.00 MHz (exit code 1) | Agrees |
| 20K `gowin_pack -d GW2A-18C` | a bitstream is made (not programmed) | the `.fs` was made (M = 16, 4,618,824 bytes) | Agrees |
| 9K nextpnr `Max frequency` (M = 16, `--freq 27`) | 40.49 MHz | 40.49 MHz (PASS at 27.00 MHz) | Agrees |
| 9K `Max frequency` for M = 4, 16, 64, 256, 1024 | 145.58, 40.49, 11.39, 2.81, 0.72 MHz | same (M + 1 LUT1) | Agrees |
| 9K `gowin_pack` | a bitstream is made (not programmed) | the `.fs` was made (M = 16) | Agrees |

Place-and-route was run with Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-179 of the OSS CAD Suite.
The constraints files are `sim/05-glitch-20k.cst` for the 20K and `sim/05-glitch.cst` for the 9K. The clock was reported under the name `clk_IBUF_I_O`.
Numbers not checked: the real pulse width on the 9K, the waveform of `y_raw` at the pin (AD3), and whether pulses appear on `y_reg` with M = 64. Why nextpnr does not reflect M was not investigated in this check either.

## Sources

Original work.

- The explanation of glitches (hazards) is a standard topic in digital circuit textbooks
- How to read the LUT `INIT` (`2'b10` is F = I0): checked by running yosys `synth_gowin` and reading the LUT `INIT` it produced (9-4)
- Commands (nextpnr `--device` and `--vopt family`, gowin_pack `-d GW2A-18C` and `-d GW1N-9C`): the README and `examples/Makefile` of [Apicula](https://github.com/YosysHQ/apicula) (8-4, 8-25)
