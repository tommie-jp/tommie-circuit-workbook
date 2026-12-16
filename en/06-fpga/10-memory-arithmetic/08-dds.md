---
book: fpga
chapter: 10
id: 10-8
title: DDS — making a sine wave by adding to the phase
tier: 200
source: 自作
board: BB
device: FPGA
ja: d40b3ea88faf806efd8efba00df6ed6f866441f2
---

# 10-8 DDS — making a sine wave by adding to the phase

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was run for 27 000 000 clocks (1 second) in Verilator to check the numbers,
> and synthesis, place-and-route and bitstream generation were run on a local PC (for the Tang Nano 20K and the 9K). Programming the board and measuring with the AD3 were not done.
> The "Values to check" are calculated values and simulation values, not measured values.

**DDS** (Direct Digital Synthesis) makes the sequence of values of a sine wave with only a counter and a table.
Each clock the counter is increased not by 1 but by **a fixed number (FTW)**, and its value is read as "where in the wave we are" (the phase).
Looking up a sine table with the upper digits of the phase gives the values of a sine wave whose frequency is proportional to the FTW.

In this exercise a 24-bit phase runs on the 27 MHz clock of the Tang Nano 20K, its upper 4 bits look up a sine table of 16 words × 8 bits,
and the sequence of values at **10 kHz** goes out on 8 pins. The Logic tool of the AD3 reads the 8 pins as a bus, to check that the table values line up in the shape of a sine and that the FTW sets the frequency.
The DACs that turn the values into a voltage are covered in 1-bit ΔΣ (10-9), PWM (10-10) and the R-2R resistor network (12-5).
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" after the wiring diagram (8-2).

## Overview

- **Phase accumulator**: each clock, `FTW` (frequency tuning word) is added to the 24-bit register `phase`. What goes beyond 24 bits is discarded, so
  `phase` keeps cycling between 0 and 2<sup>24</sup> − 1. **2<sup>24</sup> is defined as one cycle (360°)**
- **Output frequency**: one cycle takes 2<sup>24</sup> ÷ FTW clocks, so f<sub>out</sub> = FTW × f<sub>clk</sub> ÷ 2<sup>24</sup>.
  With f<sub>clk</sub> = 27 MHz, each increase of 1 in FTW raises the frequency by 1.609 Hz (this is the frequency step)

| Wanted frequency | FTW = round(f × 2<sup>24</sup> ÷ 27 MHz) | Output frequency (calculated value) |
| --- | --- | --- |
| 1 kHz | 621 | 999.39 Hz |
| 10 kHz (this exercise) | 6 214 | 10 000.35 Hz |
| 100 kHz | 62 138 | 100 000.26 Hz |

- **Looking up the table**: the upper 4 bits of `phase` (`phase[23:20]`) are the address into a sine table that divides one cycle into 16.
  The values are floor(127.5 + 127.5 × sin(2π i ÷ 16) + 0.5): the 16 values 128, 176, 218, 245, 255, 245, …, 0, …, 79 (0–255).
  The lower 20 bits are not used to look up the table, but they are needed to carry the remainder over and set the frequency finely
- **The steps are not all the same length**: the address advances by one when `phase` has grown by 2<sup>20</sup>, which is 2<sup>20</sup> ÷ 6 214 = 168.74 clocks.
  Clocks are whole numbers, so each step is **168 or 169 clocks**, mixed so that the average is 168.74. The period, too, mixes 2 700 and 2 699 clocks, averaging 2 699.906 clocks (99.9965 µs).
  Carrying the remainder over instead of trying to divide it away is the heart of DDS: the frequency comes out fine-grained, but the width of the steps of the waveform wobbles slightly (phase jitter)
- **sync**: a square wave that is the top bit of `phase`, inverted. It is 1 for phase 0–180° and 0 for 180–360°. It is used as the Logic trigger and to read the frequency
- The 16 steps of the table are coarse. The more steps (address bits) and value bits, the closer to a sine (12-5 uses 1 024 words × 8 bits)

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/08-dds.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The upper 4 bits of a phase that gains FTW each clock look up a 16-word sine table

rectangle "clk\n27 MHz" as CLK
rectangle "FTW\n6214" as FTW #E8F0FE
rectangle "phase\n24 bits\nphase + FTW" as ACC #FFF8E1
rectangle "sine table\n16 words × 8 bits" as ROM #E6F4EA
rectangle "dac[7:0]\nIO73 to IO26" as DAC #F3E5F5
rectangle "sync\nIO29" as SYNC #F3E5F5

CLK --> ACC
FTW --> ACC
ACC --> ROM : phase[23:20]
ACC --> SYNC : phase[23] inverted
ROM --> DAC
@enduml
```

</details>

## Verilog

```verilog
// dds16.v  basic DDS. Add FTW to the phase accumulator each clock and look up a 16-word sine table with the upper 4 bits of the phase
//   output frequency = FTW x 27 MHz / 2^24. FTW = 6214 gives 10 000.35 Hz
module dds16 #(
    parameter [23:0] FTW = 24'd6214     // phase advance per clock (2^24 is one cycle)
) (
    input            clk,               // pin 52. The board's 27 MHz
    input            rst_n,             // pin 4. The board's push button (0 when pressed)
    output reg [7:0] dac,               // sine value (0-255). IO38 (dac[0]) to IO28 (dac[7])
    output           sync               // 1 only in the first half of the phase (0 to pi). To IO29
);
    reg [23:0] phase;
    // Values right after programming. The circuit starts here even if the reset (S1) is never pressed (2-18)
    initial phase = 24'd0;

    // 16-word sine table: floor(127.5 + 127.5 x sin(2 pi i / 16) + 0.5)
    function [7:0] sine16(input [3:0] i);
        case (i)
            4'd0:  sine16 = 8'd128;  4'd1:  sine16 = 8'd176;  4'd2:  sine16 = 8'd218;  4'd3:  sine16 = 8'd245;
            4'd4:  sine16 = 8'd255;  4'd5:  sine16 = 8'd245;  4'd6:  sine16 = 8'd218;  4'd7:  sine16 = 8'd176;
            4'd8:  sine16 = 8'd128;  4'd9:  sine16 = 8'd79;   4'd10: sine16 = 8'd37;   4'd11: sine16 = 8'd10;
            4'd12: sine16 = 8'd0;    4'd13: sine16 = 8'd10;   4'd14: sine16 = 8'd37;   default: sine16 = 8'd79;
        endcase
    endfunction

    always @(posedge clk)
        if (!rst_n) phase <= 24'd0;
        else        phase <= phase + FTW;     // what goes beyond 2^24 is discarded (after one cycle it returns to the start)

    always @(posedge clk)
        dac <= sine16(phase[23:20]);          // look up the table with the upper 4 bits only

    assign sync = ~phase[23];
endmodule
```

- The addition is the one line `phase + FTW`. Put into the 24-bit `phase`, the overflowing 25th bit is discarded by itself (as with the counter of 2-4)
- The table is small (16 words), so it is written as a `case` function (synthesis turns it into LUTs). A large table goes into block RAM with `$readmemh` (10-1, 8-24, 12-5)
- `dac` puts the table value into a register before it goes out. Only flip-flop outputs reach the pins, and glitches from the table's combinational logic do not (8-13). In exchange, it lags `phase` by one clock
- `FTW` is a `parameter`, so the frequency is fixed at synthesis. To change it while running, make it an input port (12-5 changes it with buttons and UART)

The port comments of `dds16` keep the 9K pin numbers. On the 20K the button is 1 when pressed, so one top module is added that inverts it into `rst_n` of `dds16` (sim/08-dds-20k.v, the same idea as 8-25). The inside of `dds16` is unchanged.

```verilog
// top_dds20k.v  top module for the Tang Nano 20K. S1 is 1 when pressed, so invert it into rst_n
module top_dds20k (
    input        clk,    // pin 4. The board's 27 MHz
    input        rst,    // pin 88. The board's push button S1 (1 when pressed)
    output [7:0] dac,    // IO73, IO74, IO77, IO27, IO28, IO25, IO26, IO29 (positions 01, 02, 05, 08-12)
    output       sync    // IO30 (position 13)
);
    dds16 u (.clk(clk), .rst_n(~rst), .dac(dac), .sync(sync));
endmodule
```

The constraints file `dds-20k.cst` (sim/08-dds-20k.cst) has 11 entries: clock, reset, the 8 `dac` lines and `sync`.
`dac[0]` to `dac[2]` are positions 01, 02 and 05 of the bottom row of the Tang Nano 20K (IO73, IO74, IO77), `dac[3]` to `dac[7]` are IO27, IO28, IO25, IO26, IO29 (positions 08–12), and `sync` is IO30 (position 13).
**IO15, IO16 (positions 06 and 07) and 15–18 (IO17 to IO20) are numbers also connected to the on-board LEDs** (8-25), so they are not used for signals taken outside.
IO75 (position 03) is wired on the board to the BL616's boot strap (BOOT), so it is not used (8-2). IO85 (position 04) is also avoided, because on the board it goes to the TF card slot (8-2). All 20K header pins are 3.3 V (8-2).

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "dac[0]" 73;
IO_PORT "dac[0]" IO_TYPE=LVCMOS33 DRIVE=8;
...                       (dac[1] to dac[7] are 74, 77, 27, 28, 25, 26, 29)
IO_LOC "sync" 30;
IO_PORT "sync" IO_TYPE=LVCMOS33 DRIVE=8;
```

## Run it (simulation)

The testbench (sim/08-dds-tb.v) counts the rising edges after reset is released. For the first 6 000 clocks it prints the number of each clock at which `dac` or `sync` changed;
then, over 27 000 000 clocks (1 second), it counts the rising edges of `sync` and prints the minimum and maximum length of a `dac` step and of the H and L of `sync`. Its core is the following.

```verilog
// n is the number of rising edges the DUT has counted since reset was released
always @(posedge clk) if (rst_n) n <= n + 1;

// read on the falling edge (the value changed by the last rising edge can be read without a race)
always @(negedge clk) if (n > 0) begin
    if (dac !== pdac) begin
        if (n <= 6000) $display("clk %0d dac %0d", n, dac);
        ...
```

```bash
# bash on WSL2
verilator --lint-only -Wall dds16.v
verilator --binary --timing --top-module tb_dds dds16.v tb_dds.v
./obj_dir/Vtb_dds
```

The lint gave 0 warnings (Verilator 5.042). The start and end of the output are as follows (1 clock = 1/27 µs = 37.04 ns).

```text
clk 170 dac 176
clk 339 dac 218
clk 508 dac 245
clk 676 dac 255
...
clk 1350 sync 0
clk 1351 dac 128
...
clk 2700 sync 1
clk 2701 dac 128
...
sync rising edges in 1 second (27 000 000 clocks): 10000
dac step: 168-169 clocks, sync H and L: 1349-1350 clocks
```

- `sync` rose 10 000 times in 1 second. This agrees with the integer part of the calculated 10 000.35 Hz (the fraction of 0.35 Hz cannot be counted in 1 second)
- The step lengths mix 169, 169, 168, 169, … (170 → 339 → 508 → 676), as in "The steps are not all the same length" above
- `dac` changes on the clock after the `phase` address changes (`sync` changes at 1350 and `dac` at 1351). This is the one-clock lag of the `dac` register

## Synthesis and place-and-route

The three 20K steps of 8-25 were run (programming the board was not done). They were run again after moving the pins off IO85 (position 04), and the numbers below did not change. The tools are Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3) from the OSS CAD Suite.

```bash
# bash on WSL2
yosys -p "read_verilog top_dds20k.v dds16.v; synth_gowin -family gw2a -top top_dds20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=dds-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

| What to look at | yosys 0.70+16 |
| --- | --- |
| ALU | 23 |
| FF (DFF, DFFR, DFFS) | 29 |
| LUT (LUT1 to LUT4) | 8 |
| nextpnr maximum frequency estimate | 453.31 MHz (PASS at 27 MHz) |

- 24 of the 29 FFs are `phase`. The 8 `dac` lines were merged into 5. Some bits of the table values have the same pattern in all 16 words, such as bits 0 and 2, or bits 1 and 3, and synthesis made each pair one (D0 and D2, and D1 and D3, have the same waveform in Fig. 4)
- The 24-bit addition became a row of ALUs (dedicated carry logic)
- Passing it through nextpnr gave 32 LUT4, 24 ALU, 29 DFF, 11 IOB, with 0 BSRAM and 0 multipliers (DSP). `gowin_pack` wrote the `.fs` (4 618 782 characters) without errors
- `synth_gowin` of the local Yosys 0.33 does not know `-family`, so it cannot synthesize for the 20K. For the 9K it was compared with 0.33 ("Building it with the Tang Nano 9K")
- Programming is `openFPGALoader -b tangnano20k top.fs` (not run)

## Schematic

The 9 FPGA outputs go straight into the Logic inputs of the AD3. There are no parts.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/circuit/08-dds-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 DIO0-DIO8 read 8 dac bits and sync, common GND
parts:
  AD:
    type: device
    at: 6,2
    label: AD3
    pins: [GND, DIO8, DIO7, DIO6, DIO5, DIO4, DIO3, DIO2, DIO1, DIO0]
    turn: r270
  U1: tang-nano-20k 9.5,6.5
  G1: ground 5,3.5
  G2: ground 8,9.75
wires:
  - AD.DIO0 |- U1.IO73
  - AD.DIO1 |- U1.IO74
  - AD.DIO2 |- U1.IO77
  - AD.DIO3 |- U1.IO27
  - AD.DIO4 |- U1.IO28
  - AD.DIO5 |- U1.IO25
  - AD.DIO6 |- U1.IO26
  - AD.DIO7 |- U1.IO29
  - AD.DIO8 |- U1.IO30
  - AD.GND -- 5,3.5
  - U1.GND20 -| 8,9.75
```

</details>

- The DIO of the AD3 can read 3.3 V signals. The FPGA pins are also 3.3 V, so nothing goes in between (0-4)
- IO75 (position 03), wired to the BL616 BOOT, IO85 (position 04), shared with the TF card, and IO15, IO16 (positions 06 and 07), shared with the board LEDs, are skipped, so DIO2 is on pin 5 and DIO3 onward start from pin 8
- The 27 MHz clock (pin 4) and the reset push button (S1, pin 88, 1 when pressed) are connected to the FPGA on the board (8-25)

## Parts

| Part | Value or part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Power and programming through USB-C |
| — | breadboard (half, 30 columns) | 1 | the board covers columns 10–29; the batteries and D<sub>1</sub> go in columns 1–9 on the left |
| — | jumper wires | 15 | 9 for DIO, 3 for GND, 3 for battery + |
| BAT | three AA batteries in a battery box (4.5 V) | 1 | power supply when running away from the PC (8-3) |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | reads the 9 lines with Logic |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V. 5 V into an FPGA pin destroys it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/breadboard/08-dds-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Skip header 03, 04, 06, 07; 9 lines to DIO0-8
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
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
  - AD.DIO2 -- j14 orange
  - AD.DIO3 -- j17 blue
  - AD.DIO4 -- j18 purple
  - AD.DIO5 -- j19 gray
  - AD.DIO6 -- j20 white
  - AD.DIO7 -- j21 brown
  - AD.DIO8 -- j22 pink
```

</details>

- The placement is the same as in 8-3 (`@ b10`, with the batteries and diode in columns 1–9 on the left). Positions 01, 02, 05 (j10, j11, j14) and 08–13 (j17–j22) of the bottom header row are used
- Wire colors: black is GND only. From `dac[0]` upward: green, yellow, orange, blue, purple, gray, white, brown; `sync` is pink. Red is only the + from the batteries to the board's `5V` (position 40, column 10)
- Even the fastest `dac` bit changes only once per step of 6.25 µs (160 kHz). This is within the range of the breadboard (3 MHz and below)
- The battery wiring is the same as in 8-3 (D<sub>1</sub> blocks reverse current when USB and the batteries are connected at the same time).
  **Whether the board runs when fed from the `5V` pin has not been checked** (8-3). Programming needs a USB-C cable

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin mapping, constraints file and synthesis results for the 9K (Fig. 6, Fig. 7)</summary>

The 9K (8-2) plugs in at `@ b10`, the same as the 9K figure of 8-3, and the batteries and diode go in columns 1–9 on the left of a full (63-column) breadboard.
On the 9K, positions 01–09 of the bottom row can be used in a row (none is shared with an LED), so the 9 lines go to j10–j18.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/circuit/08-dds-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 6 AD3 DIO0-DIO8 read 9K dac bits and sync
parts:
  AD:
    type: device
    at: 1,6.25
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, GND]
    turn: mirror
  U1: tang-nano-9k 5.5,8
  G1: ground 2.5,8
  G2: ground 7.5,11.25
wires:
  - AD.DIO0 -- U1.IO38
  - AD.DIO1 -- U1.IO37
  - AD.DIO2 -- U1.IO36
  - AD.DIO3 -- U1.IO39
  - AD.DIO4 -- U1.IO25
  - AD.DIO5 -- U1.IO26
  - AD.DIO6 -- U1.IO27
  - AD.DIO7 -- U1.IO28
  - AD.DIO8 -- U1.IO29
  - AD.GND -| 2.5,8
  - U1.GND -| 7.5,11.25
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/breadboard/08-dds-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 7 On the 9K, j10 to j18 go to DIO0 to DIO8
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
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t41 -- -b41 black
  - AD.GND -- -b22 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
  - AD.DIO2 -- j12 orange
  - AD.DIO3 -- j13 blue
  - AD.DIO4 -- j14 purple
  - AD.DIO5 -- j15 gray
  - AD.DIO6 -- j16 white
  - AD.DIO7 -- j17 brown
  - AD.DIO8 -- j18 pink
```

</details>

| Signal | 20K pin | 9K pin |
| --- | --- | --- |
| `clk` (the board's 27 MHz) | 4 (8-25) | 52 |
| reset (the board's push button S1) | 88 (`rst`, 1 when pressed, 8-25) | 4 (`rst_n`, **0 when pressed**) |
| `dac[0]` to `dac[4]` (DIO0 to DIO4) | IO73, IO74, IO77, IO27, IO28 (positions 01, 02, 05, 08, 09) | IO38, IO37, IO36, IO39, IO25 (positions 01–05) |
| `dac[5]` to `dac[7]` (DIO5 to DIO7) | IO25, IO26, IO29 (positions 10–12) | IO26, IO27, IO28 (positions 06–08) |
| `sync` (DIO8) | IO30 (position 13) | IO29 (position 09) |

- The 9K button is 0 when pressed, so `dds16` itself is the top module (`top_dds20k` is not needed)
- The 9K constraints file `dds.cst` (sim/08-dds.cst) is below. All of them are in the 3.3 V row; **on the 9K, `IO79` to `IO86` (BANK3) in the right-hand row are 1.8 V**, so they are not used (0-3)
- The placement is the same as in 8-3 and 8-13 (`@ b10`). Positions 01–09 of the bottom row come out at j10–j18. `5V` is position 31 (column 27) and `GND` pin 26 (column 32)

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "dac[0]" 38;
IO_PORT "dac[0]" IO_TYPE=LVCMOS33 DRIVE=8;
...                       (dac[1] to dac[7] are 37, 36, 39, 25, 26, 27, 28)
IO_LOC "sync" 29;
IO_PORT "sync" IO_TYPE=LVCMOS33 DRIVE=8;
```

For the 9K, synthesis and place-and-route were run without `-family gw2a` and with the 9K part names. The board name for programming is `tangnano9k` (not run).

```bash
# bash on WSL2
yosys -p "read_verilog dds16.v; synth_gowin -top dds16 -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=dds.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
```

| What to look at | yosys 0.33 | yosys 0.70+16 |
| --- | --- | --- |
| ALU | 23 | 23 |
| FF (DFF, DFFR, DFFS) | 29 | 29 |
| LUT (LUT1 to LUT4) | 31 | 9 |
| nextpnr maximum frequency estimate | 256.28 MHz (PASS at 27 MHz) | 245.52 MHz (PASS at 27 MHz) |

- Passing the 0.70+16 result through nextpnr gave 33 LUT4, 24 ALU, 29 DFF, 11 IOB, with 0 BSRAM and 0 multipliers (DSP). `gowin_pack` wrote the `.fs` (2 069 320 characters) without errors

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0 to DIO8. Group DIO0 to DIO7 as a Bus (DIO7 is the MSB) shown in decimal. Common GND (0-4) |
| Time base | 11 µs/div (110 µs window). A little more than one period at 10 kHz |
| Sampling | 10 MS/s. About 62 samples per step (6.25 µs) |
| Trigger | rising edge of DIO8 (`sync`) |

## Expected Logic screen

The clock numbers printed by the simulation were converted to time at 1 clock = 1/27 µs and drawn (not measured values). t = 0 is the rising edge where reset was released.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/08-dds.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 DAC up to 255, down to 0, back to 128 at 100 us
device: ad3
time: 11us/div
sample: 10MHz
signals:
  SYNC: dio8 edges 0s=1 50us=0 100us=1
  D7: dio7 edges 0s=1 56.296us=0 100.037us=1
  D6: dio6 edges 0s=0 12.556us=1 43.815us=0 56.296us=1 62.556us=0 93.815us=1 100.037us=0
  D5: dio5 edges 0s=0 6.296us=1 12.556us=0 18.815us=1 37.556us=0 43.815us=1 50.037us=0 62.556us=1 68.815us=0 87.556us=1 93.815us=0 106.296us=1
  D4: dio4 edges 0s=0 6.296us=1 50.037us=0 106.296us=1
  D3: dio3 edges 0s=0 12.556us=1 18.815us=0 25.037us=1 31.296us=0 37.556us=1 43.815us=0 56.296us=1 62.556us=0 68.815us=1 75.037us=0 81.296us=1 87.556us=0 93.815us=1 100.037us=0
  D2: dio2 edges 0s=0 18.815us=1 37.556us=0 56.296us=1 68.815us=0 87.556us=1 100.037us=0
  D1: dio1 edges 0s=0 12.556us=1 18.815us=0 25.037us=1 31.296us=0 37.556us=1 43.815us=0 56.296us=1 62.556us=0 68.815us=1 75.037us=0 81.296us=1 87.556us=0 93.815us=1 100.037us=0
  D0: dio0 edges 0s=0 18.815us=1 37.556us=0 56.296us=1 68.815us=0 87.556us=1 100.037us=0
buses:
  DAC: D7..D0 dec
cursors: [30us, 80us]
trigger: SYNC rising at 100us
```

</details>

Plotting the value of the DAC bus against time gives the following staircase.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/graph/08-dds.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 16 steps trace the sine, one step per 22.5° of phase
x: Time µs 0..100
y: dac value LSB 0..255
lines:
  Table value LSB: floor(127.5 + 127.5 * sin(2 * pi * floor(x / 6.2498) / 16) + 0.5)
  Sine LSB: 127.5 + 127.5 * sin(2 * pi * x / 99.9965)
notes:
  - mark 25
  - mark 50
```

</details>

- The staircase is a calculated value, drawn by putting the times the address changes (every 6.2498 µs) into the table formula above. It differs from the times of change in the simulation (6.296 µs, 12.556 µs, …) by the one clock of the `dac` register (0.037 µs) and by the wobble of the step lengths
- The staircase appears to lag the sine by half a step on average (3.1 µs, 11.25°), because each step's value is set by the phase at the start of its address

## Values to check

Simulation values and calculated values. Not measured on hardware.

| Item | Value to check | Where it comes from | Measured value |
| --- | --- | --- | --- |
| SYNC period (from 0 to the next rising edge) | 100.0 µs (10.00 kHz) | simulation (2 700 clocks). The average is 99.9965 µs (calculated value) | measure and write it in |
| SYNC rising edges in 1 second | 10 000 | simulation. The calculated value is 10 000.35 Hz | measure and write it in (the AD3 frequency reading includes its crystal error (ppm). 5-12) |
| DAC sequence (one period) | 128 176 218 245 255 245 218 176 128 79 37 10 0 10 37 79 | simulation | measure and write it in |
| length of one step | 168 or 169 clocks (6.22 µs or 6.26 µs) | simulation | measure and write it in (at 10 MS/s it can be read only in 0.1 µs steps) |
| DAC lags SYNC | 1 clock (37 ns) | simulation | measure and write it in (not visible at 10 MS/s. At 125 MS/s it is 4.6 samples) |
| resources used | 32 LUT4, 24 ALU, 29 DFF, 11 IOB | nextpnr (20K, synthesis by 0.70+16) | — |

At cursor X1 = 30 µs in Fig. 4, DAC = 255 (the top of the table); at X2 = 80 µs, DAC = 0 (the bottom of the table). ΔX = 50 µs is half a period (1/ΔX, 20 kHz, is not the frequency). SYNC falls at 50 µs and rises at 100 µs (the trigger T). To see one more period, set the window to 220 µs (22 µs/div) (the bus numbers become too small to read).

## Verification by simulation

sim/08-dds.v (`dds16`) and sim/08-dds-tb.v (`tb_dds`) were run with Verilator 5.042. For the 20K, sim/08-dds-20k.v, sim/08-dds.v and sim/08-dds-20k.cst were put through Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3). For the 9K, sim/08-dds.v and sim/08-dds.cst were put through Yosys 0.33 and 0.70+16.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| SYNC rising edges in 1 second | 10 000 | 10000 | Agrees |
| length of one step, H and L of SYNC | 168–169, 1 349–1 350 clocks | same | Agrees |
| DAC sequence and times of change | Fig. 4 | made by dividing the clock numbers printed by the testbench by 27 | Agrees |
| 20K synthesis (0.70+16) | 23 ALU, 29 FF, 8 LUT | same | Agrees |
| 20K nextpnr | 453.31 MHz; 32 LUT4, 24 ALU, 29 DFF, 11 IOB | same | Agrees |
| 20K `gowin_pack` | no errors | `.fs` of 4 618 782 characters | Agrees |
| 9K synthesis (0.33 / 0.70+16) | the table in "Building it with the Tang Nano 9K" | same | Agrees |
| 9K nextpnr | 256.28 MHz / 245.52 MHz; 33 LUT4, 24 ALU, 29 DFF, 11 IOB (0.70+16) | same | Agrees |
| 9K `gowin_pack` | no errors | `.fs` of 2 069 320 characters (with synthesis by either version) | Agrees |

The staircase and sine of Fig. 5 are arithmetic values; what the simulation checked is the values of the 16 steps and the step lengths.
nextpnr's `Max frequency` is the value of one run; `--seed` was not varied. There is no hardware, so numbers that would come from hardware are not verified.

## Sources

Original work. The DDS method of a phase accumulator and a table is widely known and is also used in signal generator ICs (such as the AD9833 from Analog Devices).
Tang Nano 20K clock (pin 4) and push button (pin 88, 1 when pressed): the constraints files of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (8-25).
Tang Nano 9K clock 27 MHz (pin 52) and reset push button (pin 4): the constraints file of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example).

See also: [Direct digital synthesis (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ダイレクト・デジタル・シンセサイザ), [Direct digital synthesis (Wikipedia)](https://en.wikipedia.org/wiki/Direct_digital_synthesis)
