---
book: fpga
chapter: 9
id: 9-2
title: Receive an outside signal with two flip-flops
tier: 50
source: 自作
board: BB
device: FPGA
ja: 188e84a588450e27f8a84ee781c7e09049cc7590
---

# 9-2 Receive an outside signal with two flip-flops

> [!WARNING]
> **This exercise has not been built on hardware.** The circuit was run in Verilator, and synthesis, place-and-route and the bitstream
> were all run on a PC at hand. Programming the board and measuring with the AD3 have not been done.
> The "Values to check" are simulated and calculated values, not measured ones.
> **Metastability (9-1) does not happen in simulation.** The main reason for receiving with two stages can only be seen on hardware.

Signals from a push button, an outside IC or a circuit on another clock change at times unrelated to the FPGA's clock.
This is called an **asynchronous input** (the signal that 2-10 said cannot be received as it is).

If an asynchronous input is connected to the D of a FF, D may change inside the window (9-1).
Then there is a time when the FF output is neither 0 nor 1 (metastability, 9-6).
If the circuit inside receives this output on several wires, **some wires read it as 0 and others as 1**, and the circuit enters a state it was not designed for.

The remedy is to **chain two FFs** (a two-stage synchronizer, 2-FF synchronizer).

- The first stage may break the window. Its output may be uncertain
- The second stage waits one clock for the first stage to settle, then takes it in. The probability that its output is undecided is small enough
- The circuit inside uses **only the output of the second stage**

In this exercise you make a two-stage synchronizer, pass a signal from the Patterns of the AD3 through it, and measure the delay from the input to the outputs of the first and second stages.

## Overview

- From a change of the input to a change of the second-stage output is **longer than 1 clock and at most 2 clocks**.
  The rising edge at which the first stage takes in the input is somewhere 0–1 clock after the change, and the second stage is 1 clock after that
- The period of 27 MHz is 37.04 ns, so it is later than 37.04 ns and within 74.07 ns (calculated value). The delay of the pin buffers is added to this (written after measuring)
- The difference between the first- and second-stage outputs is **exactly 1 clock** (37.04 ns), whatever the phase
- **A pulse shorter than 1 clock may be missed.** If no rising edge falls inside the pulse, the first stage cannot take in the 1.
  If a rising edge falls inside, it is taken in and the output becomes 1 clock wide
- Receive only **1-bit signals** with two stages. If a bus is received bit by bit, the rising edge that takes in each bit can differ and the value breaks (buses are in 9-8)

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/plantuml/02-sync-two-ff.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Receive an asynchronous input with 2 FFs. The circuit inside uses only the second stage

rectangle "async_in\n(unrelated to the clock)" as IN #E8F0FE
rectangle "FF stage 1\n(may break the window)" as F1 #FFF8E1
rectangle "FF stage 2\n(waits for it to settle)" as F2 #FFF8E1
rectangle "Circuit inside\n(uses only stage 2)" as C #E6F4EA
rectangle "clk\n(27 MHz)" as CLK #E8F0FE

IN --> F1 : d
F1 --> F2 : q1
F2 --> C : q
CLK --> F1
CLK --> F2
@enduml
```

</details>

## Verilog

```verilog
// sync2.v  receive an outside signal with two flip-flops
module sync2 (
    input  wire clk,
    input  wire d_async,   // signal that changes unrelated to the clock
    output wire q1,        // first-stage output (brought out for observation)
    output wire q          // second-stage output. The circuit inside uses this
);
    reg r1;
    reg r2;

    always @(posedge clk) begin
        r1 <= d_async;     // stage 1: may break the window
        r2 <= r1;          // stage 2: waits 1 clock for stage 1 to settle
    end

    assign q1 = r1;
    assign q  = r2;
endmodule
```

- `q1` is brought out to measure the first stage. **An ordinary circuit does not bring it out** (the uncertain value also goes onto that wire)
- Place the two FFs close together. If they are far apart, the wire between them is long and eats into the settling time (how to tell the tools differs from tool to tool, so it is not covered)

The top level for the Tang Nano 20K.

```verilog
// top_sync2.v  top level for the Tang Nano 20K. Receives the signal from the AD3 Patterns with 2 stages and brings out stage 1 and stage 2
module top_sync2 (
    input  clk,        // pin 4. The board's 27 MHz
    input  async_in,   // pin 77. Signal unrelated to the clock, from DIO2 (Patterns) of the AD3
    output sync_out,   // pin 73. Signal received with 2 stages (read by DIO0 of the AD3)
    output ff1_out     // pin 74. First-stage output (read by DIO1 of the AD3)
);
    sync2 u (.clk(clk), .d_async(async_in), .q1(ff1_out), .q(sync_out));
endmodule
```

The constraint file `sync2.cst`. How to write it is in 8-5.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "async_in" 77;
IO_PORT "async_in" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "sync_out" 73;
IO_PORT "sync_out" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "ff1_out" 74;
IO_PORT "ff1_out" IO_TYPE=LVCMOS33 DRIVE=8;
```

```bash
# bash on WSL2
verilator --lint-only -Wall top_sync2.v sync2.v
```

The lint passed with 0 warnings (Verilator 5.042).

## Testbench (simulation)

Make a 27 MHz clock and an input that changes at **times unrelated to the clock**. The input goes to 1 at 100 ns and to 0 at 400 ns,
and then 3 narrow pulses come (10 ns, 30 ns, 30 ns). Count the time from a change of the input to a change of the output.

```verilog
// tb_sync2.v  receive an input unrelated to the clock with 2 stages. Compare the time it changed with the time it comes out
module tb_sync2;
    localparam real HALF = 18.5185;   // half period of 27 MHz (ns). Period 37.037 ns

    reg  clk = 0;
    reg  d_async = 0;
    wire q1, q;
    real t_rise = 0, t_fall = 0;     // time the input last went to 1, and to 0
    integer n_edge = 0;

    sync2 u (.clk(clk), .d_async(d_async), .q1(q1), .q(q));

    always #(HALF) clk = ~clk;        // rising edges at 18.5185 + 37.037 × k ns

    // print the time (ns and clocks) from a change of the input to a change of q
    always @(posedge d_async) t_rise = $realtime;
    always @(negedge d_async) t_fall = $realtime;
    always @(posedge q) begin
        n_edge = n_edge + 1;
        $display("%7.1f ns: Q to 1. %5.1f ns (%4.2f clocks) after the input went to 1",
                 $realtime, $realtime - t_rise, ($realtime - t_rise) / (2 * HALF));
    end
    always @(negedge q) begin
        n_edge = n_edge + 1;
        $display("%7.1f ns: Q to 0. %5.1f ns (%4.2f clocks) after the input went to 0",
                 $realtime, $realtime - t_fall, ($realtime - t_fall) / (2 * HALF));
    end

    // change the input at times unrelated to the 27 MHz clock
    initial begin
        $dumpfile("sync2.vcd");
        $dumpvars(0, tb_sync2);
        #100.0 d_async = 1;           // 1 for a long time
        #300.0 d_async = 0;           // 400 ns
        #300.0 d_async = 1;           // 700 ns: narrow 10 ns pulse
        #10.0  d_async = 0;           // 710 ns
        #90.0  d_async = 1;           // 800 ns: 30 ns pulse (shorter than 1 clock)
        #30.0  d_async = 0;           // 830 ns
        #30.0  d_async = 1;           // 860 ns: 30 ns pulse
        #30.0  d_async = 0;           // 890 ns
        #100.0 d_async = 1;           // 990 ns: 1 for a long time
        #200.0 $display("Q changed %0d times", n_edge);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --timescale 1ns/1ps --binary --timing --trace --top-module tb_sync2 sync2.v tb_sync2.v
./obj_dir/Vtb_sync2
```

```text
  166.7 ns: Q to 1.  66.7 ns (1.80 clocks) after the input went to 1
  463.0 ns: Q to 0.  63.0 ns (1.70 clocks) after the input went to 0
  907.4 ns: Q to 1.  47.4 ns (1.28 clocks) after the input went to 1
  944.5 ns: Q to 0.  54.5 ns (1.47 clocks) after the input went to 0
 1055.6 ns: Q to 1.  65.6 ns (1.77 clocks) after the input went to 1
Q changed 5 times
```

## Simulated waveforms

The VCD drawn in the form of a logic analyzer screen (simulated values). IN is the input, Q1 the first stage and Q the second-stage output.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/02-sync-two-ff-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Q is 1 clock after Q1. Pulses at 700, 800 ns missed
device: generic
time: 120ns/div
signals:
  CLK: edges 0s=0 18.519ns=1 37.038ns=0 55.557ns=1 74.076ns=0 92.595ns=1 111.114ns=0 129.633ns=1 148.152ns=0 166.671ns=1 185.19ns=0 203.709ns=1 222.228ns=0 240.747ns=1 259.266ns=0 277.785ns=1 296.304ns=0 314.823ns=1 333.342ns=0 351.861ns=1 370.38ns=0 388.899ns=1 407.418ns=0 425.937ns=1 444.456ns=0 462.975ns=1 481.494ns=0 500.013ns=1 518.532ns=0 537.051ns=1 555.57ns=0 574.089ns=1 592.608ns=0 611.127ns=1 629.646ns=0 648.165ns=1 666.684ns=0 685.203ns=1 703.722ns=0 722.241ns=1 740.76ns=0 759.279ns=1 777.798ns=0 796.317ns=1 814.836ns=0 833.355ns=1 851.874ns=0 870.393ns=1 888.912ns=0 907.431ns=1 925.95ns=0 944.469ns=1 962.988ns=0 981.507ns=1 1000.03ns=0 1018.54ns=1 1037.06ns=0 1055.58ns=1 1074.1ns=0 1092.62ns=1 1111.14ns=0 1129.66ns=1 1148.18ns=0 1166.7ns=1 1185.22ns=0
  IN: edges 0s=0 100ns=1 400ns=0 700ns=1 710ns=0 800ns=1 830ns=0 860ns=1 890ns=0 990ns=1
  Q1: edges 0s=0 129.633ns=1 425.937ns=0 870.393ns=1 907.431ns=0 1018.54ns=1
  Q: edges 0s=0 166.671ns=1 462.975ns=0 907.431ns=1 944.469ns=0 1055.58ns=1
cursors: [140ns, 180ns]
```

</details>

## Values to check (values obtained by running the simulation)

| Input change | Q1 changes | Q changes | Input to Q | What happened |
| --- | --- | --- | --- | --- |
| 100 ns (0 → 1) | 129.6 ns | 166.7 ns | 66.7 ns (1.80 clocks) | taken in |
| 400 ns (1 → 0) | 425.9 ns | 463.0 ns | 63.0 ns (1.70 clocks) | taken in |
| 10 ns pulse from 700 ns | — | — | — | **missed** (fell between the rising edges at 685.2 ns and 722.2 ns) |
| 30 ns pulse from 800 ns | — | — | — | **missed** (fell between the rising edges at 796.3 ns and 833.3 ns) |
| 30 ns pulse from 860 ns | 1 at 870.4 ns, 0 at 907.4 ns | 1 at 907.4 ns, 0 at 944.5 ns | 47.4 ns (on the rise to 1) | taken in; the output became 1 clock (37 ns) wide |
| 990 ns (0 → 1) | 1018.5 ns | 1055.6 ns | 65.6 ns (1.77 clocks) | taken in |

- The delays of the 5 changes taken in (47.4–66.7 ns) fall within the calculated range, and Q changed exactly 1 clock after Q1
- At cursor X1 = 140 ns in Fig. 2, IN = 1, Q1 = 1 and Q = 0. At X2 = 180 ns, Q = 1
- The same 30 ns pulse was missed from 800 ns and taken in from 860 ns. Whether it gets in **depends on the phase relative to the clock**.
  To avoid missing it, make the pulse at least 1 clock wide
- The half period of the clock was written `#(18.5185)`, but it was rounded to the 1 ps time precision and became 18.519 ns (period 37.038 ns)

**What it does not show**: metastability (Verilator uses two values, 0 and 1). How the circuit breaks without the second stage cannot be seen either. The hardware waveform is measured in 9-6.

## Synthesis and place-and-route

3 of the 4 steps for the 20K in 8-25 were run (yosys 0.70+16, nextpnr 0.11.1-63 and gowin_pack of the OSS CAD Suite. The board was not programmed).

```bash
# bash on WSL2
yosys -p "read_verilog top_sync2.v sync2.v; synth_gowin -family gw2a -top top_sync2 -json t.json; stat"
nextpnr-himbaechel --json t.json --write p.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=sync2.cst --freq 27
gowin_pack -d GW2A-18C -o t.fs p.json
```

- The synthesis result is DFF 2, IBUF 2, OBUF 2, LUT 0. Both FF stages remained
- Place-and-route used DFF 2, IOB 4, LUT4 0
- The place-and-route estimate `Max frequency for clock` is 3759.40 MHz (PASS at 27.00 MHz). It is the value of a path with only one wire from FF to FF,
  and it does not mean the hardware runs that fast (9-3)
- The path from the input pin (`async_in`) is not included in this estimate

## Schematic

A wire from DIO2 of the AD3 (the Patterns output) to IO77 (header position 05) is added to the connections of 8-3. DIO0 and DIO1 (Logic) read IO73 and IO74.
IO75 (position 03) is not used, because on the board it goes to the boot selection (BOOT) of the BL616 (8-2).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/02-sync-two-ff-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 DIO2 to IO77. DIO0 reads stage 2, DIO1 stage 1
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
| — | Jumper wires | 9 | 3 for GND, 3 for DIO, 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | power supply for running away from the PC (8-3) |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | DIO2 is Patterns (output), DIO0 and DIO1 are Logic (input) |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).
Set the DIO of the AD3 to **3.3 V** (0-4).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/02-sync-two-ff-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 Wiring as in 8-3 plus DIO2 (i14). IO77 is lower-row position 05
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Bat 4.5V (AA×3)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic/Patterns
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

- Green (IO73, stage 2) and yellow (IO74, stage 1) are Logic inputs; blue (IO77) is the Patterns output
- The signals are 1 MHz or less, within the range of the breadboard (3 MHz or less). The 27 MHz clock stays on the board
- The battery wiring is the same as in 8-3 (D<sub>1</sub> blocks reverse current when USB and the batteries are connected at the same time).
  **Whether the board runs when powered through the `5V` pin has not been checked** (8-3). Programming needs a USB-C cable
- On the 20K, `5V` is position 40 (column 10) and `GND` is position 39 (column 11)

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin map and constraint file for the 9K (Fig. 6, Fig. 7)</summary>

On the 9K (8-2), use the same placement as Fig. 4 of 8-3 (`@ b10` on a full breadboard, with the batteries and the diode in columns 1–9 on the left), and connect DIO0–DIO2 to positions 01–03 of the lower row.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/02-sync-two-ff-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 6 With the 9K. DIO2 to IO36, DIO0/DIO1 read IO38/IO37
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

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/02-sync-two-ff-2.svg)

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
    label: Bat 4.5V (AA×3)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic/Patterns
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
| `sync_out` (DIO0) | IO73 (position 01) | IO38 (position 01) |
| `ff1_out` (DIO1) | IO74 (position 02) | IO37 (position 02) |
| `async_in` (DIO2) | IO77 (position 05) | IO36 (position 03) |

Only the 4 `IO_LOC` lines of the constraint file change (the `IO_PORT` lines are the same as for the 20K). The file is `sim/02-sync-two-ff.cst`.
The top level `top_sync2.v` is the same (only the pin numbers in the comments differ).

```text
IO_LOC "clk" 52;
IO_LOC "async_in" 36;
IO_LOC "sync_out" 38;
IO_LOC "ff1_out" 37;
```

Synthesis and place-and-route were run with the 3 steps of 8-4 (yosys 0.69+274, nextpnr 0.11.1-54. The board was not programmed).

```bash
# bash on WSL2
yosys -p "read_verilog top_sync2.v sync2.v; synth_gowin -top top_sync2 -json t.json; stat"
nextpnr-himbaechel --json t.json --write p.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=sync2.cst --freq 27
gowin_pack -d GW1N-9C -o t.fs p.json
```

- The synthesis result is DFF 2, IBUF 2, OBUF 2, LUT 0, the same as for the 20K
- The place-and-route estimate `Max frequency for clock` is 1166.86 MHz (3759.40 MHz on the 20K). Both are values of a path with only one wire from FF to FF
- On the 9K, `5V` is position 31 (column 27) and `GND` is position 26 (column 32), in different places from the 20K (8-3)
- **`IO79`–`IO86` in the right row are 1.8 V**, so they are not used for the wires of this exercise (0-3). IO36–IO38 are 3.3 V
- The board name for programming is `tangnano9k` (not run)

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Patterns | Enable DIO2. Type Clock, frequency 1 MHz, duty 50 %. Output 3.3 V (0-4). It runs on the AD3's internal clock, unrelated to the FPGA's 27 MHz |
| Logic | Enable DIO0, DIO1 and DIO2. DIO at 3.3 V. Make GND common (0-4) |
| Time base | 20 ns/div (200 ns window). From 40 ns before the rising edge of DIO2 |
| Sampling | 125 MS/s (the upper limit of the AD3 Logic). 1 sample = 8 ns |
| Trigger | rising edge of DIO2 (repeated) |

## Expected Logic screen

Fig. 5 is the first change of Fig. 2 (100 ns: IN → Q1 is 29.6 ns, IN → Q is 66.7 ns) read in the 8 ns steps of the AD3.
DIO1 is first 1 at the 32 ns sample and DIO0 at the 72 ns sample. On hardware the clocks of the AD3 and the FPGA are independent, so the delay changes at every trigger.
**The values in the figure are an example of one phase in the simulation.**

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/02-sync-two-ff-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 5 DIO2 rise at 0. DIO1 is 1 at 32 ns, DIO0 at 72 ns
device: ad3
time: 20ns/div
start: -40ns
sample: 125MHz
signals:
  IN:  dio2 pattern 000001 bit 8ns from -40ns
  FF1: dio1 pattern 0000000001 bit 8ns from -40ns
  OUT: dio0 pattern 000000000000001 bit 8ns from -40ns
cursors: [48ns, 88ns]
trigger: IN rising at 0s
```

</details>

## Values to check

Simulated and calculated values (not measured).

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| clock period | 37.04 ns | 1 ÷ 27 MHz (calculated value) |
| IN → DIO1 (stage 1) | more than 0 and at most 37.04 ns (+ pin delay) | calculated value. **The pin delay is written after measuring** |
| IN → DIO0 (stage 2) | more than 37.04 ns and at most 74.07 ns (+ pin delay) | calculated value. 47.4–66.7 ns in simulation |
| DIO0 − DIO1 | 37.04 ns (calculated value). Read in 8 ns steps | the same |
| missed narrow pulses | can happen below 1 clock (37 ns) | simulation |
| how often pulses are missed on hardware | written after measuring | vary the Patterns pulse width over 10–60 ns and count how often DIO0 responds |

On hardware, take the delays of DIO1 and DIO0 about 10 times and add the minimum and maximum. Check that the range falls within the calculated values and that
DIO0 − DIO1 is close to 37.04 ns (in 8 ns steps, a single value wanders by about ±8 ns).

## Verification by simulation (including items out of scope)

The 3 files of the text were run again with Verilator 5.042 and Yosys 0.33. They are at `sim/02-sync-two-ff.v` `sim/02-sync-two-ff-top.v` `sim/02-sync-two-ff-tb.v`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `top_sync2.v` and `sync2.v`) | 0 warnings | 0 | Agrees |
| changes of Q | 5 times at 166.7, 463.0, 907.4, 944.5, 1055.6 ns | the same | Agrees |
| delay from input to Q | 66.7, 63.0, 47.4, 54.5, 65.6 ns | the same | Agrees |
| changes of Q1 | 129.6, 425.9, 870.4, 907.4, 1018.5 ns | the same | Agrees |
| pulses at 700 and 800 ns | missed | no change in Q1 or Q | Agrees |
| Fig. 5 | 29.6 ns and 66.7 ns read in 8 ns steps | 29.6 → 32, 66.7 → 72 | Agrees |
| 20K synthesis (`synth_gowin -family gw2a`, Yosys 0.70+16) | DFF 2, IBUF 2, OBUF 2, LUT 0 | the same | Agrees |
| 20K place-and-route (nextpnr-himbaechel 0.11.1-63, `GW2AR-LV18QN88C8/I7`, `--freq 27`) | `Max frequency` 3759.40 MHz (PASS at 27.00 MHz), DFF 2, IOB 4, LUT4 0 | the same | Agrees |
| 20K `gowin_pack -d GW2A-18C` | a bitstream is made | the `.fs` was made (4,618,782 bytes. Not programmed) | Agrees |
| 9K synthesis (`synth_gowin`, Yosys 0.33 and 0.70+16) | DFF 2, IBUF 2, OBUF 2, LUT 0 | the same (cells 6) | Agrees |
| 9K place-and-route (nextpnr-himbaechel 0.11.1-63, `--freq 27`) | `Max frequency` 1166.86 MHz (PASS at 27.00 MHz) | the same. LUT4 0, DFF 2 | Agrees |
| 9K `gowin_pack` | a bitstream is made | the `.fs` was made (not programmed) | Agrees |

The constraint files are `sim/02-sync-two-ff-20k.cst` for the 20K and `sim/02-sync-two-ff.cst` for the 9K. The 9K place-and-route was run again with the versions in the table (the steps in the 9K subsection used Yosys 0.69+274 and nextpnr 0.11.1-54).
Numbers not checked: the pin delay, the measurement with the AD3 and the metastability waveform (hardware is needed).

## Sources

Original work. The two-stage synchronizer (2-FF synchronizer) is the standard way to bring an asynchronous 1-bit signal onto a clock.
The upper sampling limit of the AD3 Logic (125 MS/s) is from the `ad3` column of the logic-fence cheat sheet.

See also: [Clock domain crossing (Wikipedia)](https://en.wikipedia.org/wiki/Clock_domain_crossing), [Metastability (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Metastability_(electronics)), [the Verilator manual](https://www.verilator.org/guide/latest/)
