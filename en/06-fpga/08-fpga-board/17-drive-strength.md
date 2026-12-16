---
book: fpga
chapter: 8
id: 8-17
title: Seeing pin drive strength and rise time in the waveform
tier: 200
source: 自作
board: BB
device: FPGA
ja: c0166030439409134f5f9cb64fec03e80f651b3c
---

# 8-17 Seeing pin drive strength and rise time in the waveform

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was run in Verilator to check the values, and synthesis, place-and-route and bitstream generation
> were run on a PC. Programming and the measurement with the AD3 have not been run.
> The waveform of Fig. 3 and the rise times in the "Values to check" come from a **rough-guide model** built from datasheet values, not from measurement.

The constraints files of the earlier exercises have `DRIVE=8` for every output pin (8-5). This is the **drive strength**:
how many mA the pin can carry while keeping a set voltage. Changing the strength does not change 0 and 1. What changes is
**how fast the pin can charge the capacitance attached to it**, that is, the speed of the rising edge.

In this exercise the same square wave goes to a `DRIVE=4` pin and a `DRIVE=24` pin, each with a 4.7 nF capacitor,
and the **Scope** of the AD3 compares the rising edges. This book usually uses Logic (`logic` figures), but this exercise looks at
**the shape of the voltage**, not the sequence of 0 and 1, so it uses an oscilloscope figure (`scope`).
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

## What the drive strength is

Table 2-1 of the datasheet (DS226) of the Tang Nano 20K's FPGA (GW2AR-18) says the output strength of 3.3 V LVCMOS33 can be chosen from 4, 8, 12, 16 and 24 mA.
Table 3-11 sets the output voltage when that current flows.

| Item | Datasheet value |
| --- | --- |
| Selectable strengths (LVCMOS33, GW2AR-18) | 4, 8, 12, 16, 24 mA |
| Voltage at L, V<sub>OL</sub> (maximum) | 0.4 V (at I<sub>OL</sub> = the current of the chosen strength) |
| Voltage at H, V<sub>OH</sub> (minimum) | V<sub>CCIO</sub> − 0.4 V (when sourcing the same current as I<sub>OH</sub>) |

The selectable strengths and V<sub>OL</sub>, V<sub>OH</sub> are the same as for the 9K's FPGA (GW1NR-9).
DS226 has no table like the 9K datasheet's "maximum output frequency with a 30 pF load" that could be found (the 9K values are in the subsection at the end of the exercise).

"It drops only 0.4 V while carrying 4 mA", so seeing the output as a switch and a resistor, the resistance is smaller than 0.4 V ÷ 4 mA = 100 Ω.
At 24 mA it is smaller than 0.4 V ÷ 24 mA = 16.7 Ω. **The product of this resistance and the attached capacitance is a rough guide to the upper limit of the rise time constant** (assumption: the output can be represented by one resistor. A real output circuit is not a resistor, so the shape and the values are rough guides).

| Strength | Upper limit of resistance (rough guide) | τ = R × 4.7 nF (rough guide) | 10–90 % rise = 2.2 τ (rough guide) |
| --- | --- | --- | --- |
| 4 mA | 100 Ω | 470 ns | 1.03 µs |
| 24 mA | 16.7 Ω | 78 ns | 172 ns |

τ (tau) is the time constant. Both are upper-limit rough guides, and the real ones should be faster.
4.7 nF was chosen to be slow enough compared with the bandwidth of the AD3 oscilloscope (9 MHz, which as a rise time is 0.35 ÷ 9 MHz ≈ 39 ns). Without it there is only the capacitance of the pin, the breadboard and the AD3 (tens of pF), and the rise takes a few ns, too fast for the AD3 to read.

## Verilog

The circuit just splits the output of one FF to two pins. The difference is not in the Verilog but in **one word of the constraints file**.
`top_drive` is the same for the 9K and the 20K (the file is `sim/17-drive-strength.v`).

```verilog
// Sends the same 50 kHz square wave to 2 pins. The only difference between the 2 is DRIVE (drive strength) in the constraints file
module top_drive (
    input  clk,        // the board's 27 MHz (pin 4 on the 20K, pin 52 on the 9K)
    input  rst_n,      // 0 resets (on the 20K the top level inverts the button)
    output sq_4ma,     // the DRIVE=4 pin (IO73 on the 20K, IO38 on the 9K)
    output sq_24ma     // the DRIVE=24 pin (IO31 on the 20K, IO57 on the 9K)
);
    localparam [8:0] HALF = 9'd270;   // invert every 270 clocks → 27 MHz ÷ 540 = 50 kHz

    reg [8:0] cnt;
    reg       q;

    // Values right after programming. The circuit starts here even if the reset (S1) is never pressed (2-18)
    initial begin cnt = 9'd0; q = 1'b0; end

    always @(posedge clk)
        if (!rst_n) begin
            cnt <= 9'd0;
            q   <= 1'b0;
        end else if (cnt == HALF - 9'd1) begin
            cnt <= 9'd0;
            q   <= ~q;
        end else begin
            cnt <= cnt + 9'd1;
        end

    assign sq_4ma  = q;
    assign sq_24ma = q;
endmodule
```

The 20K button gives 1 when pressed, so the top level `top_drive20k` inverts it and passes it to `rst_n` of `top_drive` (8-25. The file is `sim/17-drive-strength-20k.v`).

```verilog
// Top level that puts out the 2 square waves of 8-17 on the Tang Nano 20K. It uses top_drive (17-drive-strength.v) as is and only matches the button polarity
module top_drive20k (
    input  clk,        // pin 4. The board's 27 MHz
    input  rst,        // pin 88. Board push button S1 (1 when pressed)
    output sq_4ma,     // pin 73 (header position 01). DRIVE=4
    output sq_24ma     // pin 31 (header position 14). DRIVE=24
);
    top_drive u (.clk(clk), .rst_n(~rst), .sq_4ma(sq_4ma), .sq_24ma(sq_24ma));
endmodule
```

The constraints file `sim/17-drive-strength-20k.cst`. The outputs are the last 4 lines.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "sq_4ma" 73;
IO_PORT "sq_4ma" IO_TYPE=LVCMOS33 DRIVE=4;
IO_LOC "sq_24ma" 31;
IO_PORT "sq_24ma" IO_TYPE=LVCMOS33 DRIVE=24;
```

At 50 kHz the half period is 10 µs, so the next falling edge comes after the 4 mA rise (rough guide 1 µs) has finished.

## Run it (simulation)

```bash
# bash on WSL2
verilator --lint-only -Wall -Wno-DECLFILENAME 17-drive-strength.v
verilator --binary --timing --top-module tb_drive 17-drive-strength-tb.v 17-drive-strength.v
./obj_dir/Vtb_drive
```

```text
sq_4ma : H 2700 clocks, L 2700 clocks (5400 clocks = 10 periods)
clocks where sq_4ma and sq_24ma differed: 0
```

The lint gives 0 warnings. One period is 540 clocks (20 µs, 50 kHz), and the two lines do not differ by a single clock.
The testbench runs the common `top_drive`. The 20K `top_drive20k` only connects the button inverted.
**Drive strength does not appear in simulation.** Simulation handles only 0 and 1, and the difference shows only on the real pins.

## Synthesis, place-and-route, and whether DRIVE gets into the bitstream

The same three steps as 8-4 were run with the 20K commands of 8-25 (programming not run).

```bash
# bash on WSL2
yosys -p "read_verilog 17-drive-strength.v 17-drive-strength-20k.v; synth_gowin -family gw2a -top top_drive20k -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=17-drive-strength-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

The yosys 0.70+16 synthesis passed through nextpnr gives LUT4 20, ALU 10, DFF 10, IOB 4, and an estimated maximum frequency of 397.14 MHz (PASS at 27 MHz).
The estimate changes when the run is repeated (413.91 MHz when run again on 2026-12-14).

To check that the open tools really put `DRIVE` into the bitstream, only the `DRIVE` of IO31 (`sq_24ma`) was changed, files were made with `gowin_pack`, and the `.fs` files (1,358 lines of text) were compared.

| DRIVE of IO31 | Lines that differ from the `.fs` of DRIVE=4 |
| --- | --- |
| 6 | 4 |
| 8 | 4 |
| 12 | 3 |
| 16 | 2 |
| 24 | 3 |

- **Changing the strength changes a few lines of the bitstream.** The `DRIVE` of the constraints file is written as an output setting of the FPGA
- **Writing 6, which is not in the datasheet, gave no error from the tools.** The resulting `.fs` did not differ by a single line from `DRIVE=8`.
  It reads as if the tools moved it to a nearby value, but they change it silently, so choose the strength from the 5 in the datasheet

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/17-drive-strength-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 4.7 nF on IO73 (4 mA) and IO31 (24 mA), AD3 1+ and 2+
parts:
  AD:
    type: device
    at: 1,6
    label: AD3
    pins: [1+, 2+, 1-, 2-]
    turn: mirror
  U1: tang-nano-20k 12,6
  C1: capacitor 8,3.75 8,5.5 4.7n
  C2: capacitor 8,7 8,9 4.7n
  G1: ground 4.5,8
  G2: ground 8,5.5
  G3: ground 8,9
  G4: ground 14.5,5.3
wires:
  - AD.1+ -| 5.5,3.75
  - 5.5,3.75 -- 8,3.75
  - 8,3.75 -- U1.IO73
  - AD.2+ -| 6.5,7
  - 6.5,7 -- 8,7
  - 8,7 -- U1.IO31
  - AD.1- -| 4.5,8
  - AD.2- -| 4.5,8
  - U1.GND39 -| 14.5,5.3
```

</details>

- C<sub>1</sub> and C<sub>2</sub> are the same 4.7 nF. The only difference between the pins is the `DRIVE` in the constraints file
- 1− and 2− of the AD3 go to GND. Keep the probe GND short
- IO73 and IO31 are 3.3 V pins. All header pins of the 20K are 3.3 V (8-2)

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | The FPGA board. Power and programming from USB-C (after programming it can also run on batteries) |
| C1, C2 | 4.7 nF (472), ceramic | 2 | The load capacitance on the pins |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | 13 | the 10 of Fig. 2 and 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |
| AD | Analog Discovery 3 | 1 | 1+ and 2+ of Scope watch the 2 pins |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/17-drive-strength-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 4 mA on IO73 (col 20), 24 mA on IO31 (col 33)
board: full
parts:
  U1: tang-nano-20k @ b20
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky b11 b15 1N5819 cap=above
  C1: capacitor i16 i14 4.7n cap=left
  C2: capacitor i43 i45 4.7n cap=right
  AD:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1-, 1+, 2+, 2-]
wires:
  - BAT.+ -- a11 red
  - BAT.- -- -t13 black
  - a15 -- +t15 red
  - +t20 -- a20 red
  - -t21 -- a21 black
  - -t52 -- -b52 black
  - j20 -- h16 yellow [h-70, v-40]
  - j33 -- h43 blue [v-10, h190, v-30]
  - j14 -- -b14 black
  - j45 -- -b45 black
  - AD.1+ -- j16 yellow
  - AD.1- -- -b13 black
  - AD.2+ -- j43 blue
  - AD.2- -- -b46 black
```

</details>

- Insert the Tang Nano 20K at column 20 of the full breadboard (`@ b20`) to leave free columns on both sides. Wires run from the j holes of column 20 for IO73 (header position 01) and column 33 for IO31 (header position 14) to column 16 on the left and column 43 on the right (h holes)
- The capacitors C<sub>1</sub> and C<sub>2</sub> both lie flat in row i, and the columns of their other pins (columns 14 and 45) are connected from the j holes to the lower GND rail. 1+ and 2+ of the AD3 go into the j holes of columns 16 and 43
- The two pins were chosen apart so the capacitors and the AD3 wires can be placed without crossing.
  Pins 15–18 (IO17–IO20) are also connected to the board LEDs (8-25). With the LED load attached the rise times could not be compared, so they were avoided
- `5V` (position 40) is in column 20 and `GND` (position 39) in column 21. The batteries go in rows a and b on the left (D<sub>1</sub> is `b11`→`b15`, in row b to keep clear of the USB-C cable drawing).
  The battery wiring follows "Running on batteries" in 8-3, and D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Whether it runs on power fed into the `5V` pin has not been checked
- The USB-C cable drawing covers rows c to g on the left, so the IO73 wire runs from `j20` to `h16`

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin table, datasheet values, synthesis and DRIVE comparison for the 9K (Fig. 4, Fig. 5)</summary>

The 9K (8-2) also goes in at column 20 of the full breadboard (`@ b20`). The 4 mA side is the same IO38 (position 01), and the 24 mA side is position 22 near the right end (IO57).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/17-drive-strength-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 4 4.7 nF on IO38 (4 mA) and IO57 (24 mA), AD3 1+ and 2+
parts:
  AD:
    type: device
    at: 1,6
    label: AD3
    pins: [1+, 2+, 1-, 2-]
    turn: mirror
  U1: tang-nano-9k 12,6
  C1: capacitor 8,3.25 8,5.5 4.7n
  C2: capacitor 8,8.5 8,10.5 4.7n
  G1: ground 4.5,10.5
  G2: ground 8,5.5
  G3: ground 8,10.5
  G4: ground 14.5,9.3
wires:
  - AD.1+ -| 6,3.25
  - 6,3.25 -- 8,3.25
  - 8,3.25 -- U1.IO38
  - AD.2+ -| 6,8.5
  - 6,8.5 -- 8,8.5
  - 8,8.5 -- U1.IO57
  - AD.1- -| 4.5,10.5
  - AD.2- -| 4.5,10.5
  - U1.GND |- 14.5,8.75 -- 14.5,9.3
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/17-drive-strength-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 5 IO38 to column 16, IO57 to 49, then 4.7 nF and AD3
board: full
parts:
  U1: tang-nano-9k @ b20
  C1: capacitor i16 i14 4.7n cap=left
  C2: capacitor g49 g51 4.7n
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
    label: AD3 Scope
    pins: [1-, 1+, 2+, 2-]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t37 -- a37 red
  - a42 -- -t42 black
  - -t54 -- -b54 black
  - j20 -- h16 yellow [h-70, v-40]
  - j41 -- f49 blue
  - j14 -- -b14 black
  - j51 -- -b51 black
  - AD.1+ -- j16 yellow
  - AD.1- -- -b13 black
  - AD.2+ -- j49 blue
  - AD.2- -- -b52 black
```

</details>

| Signal | 20K pin | 9K pin | Where it changes |
| --- | --- | --- | --- |
| `clk` | pin 4 | pin 52 | the board's 27 MHz (8-25) |
| Reset | pin 88 (`rst`, 1 when pressed) | pin 4 (`rst_n`, 0 when pressed) | on the 9K, `top_drive` is the top level and the button goes straight to `rst_n` |
| `sq_4ma` | IO73 (header position 01) | IO38 (header position 01) | |
| `sq_24ma` | IO31 (header position 14) | IO57 (header position 22) | |

The 9K constraints file `sim/17-drive-strength.cst`.

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "sq_4ma" 38;
IO_PORT "sq_4ma" IO_TYPE=LVCMOS33 DRIVE=4;
IO_LOC "sq_24ma" 57;
IO_PORT "sq_24ma" IO_TYPE=LVCMOS33 DRIVE=24;
```

- Tables 2-1 and 3-12 of the datasheet (DS117) of the 9K's FPGA (GW1NR-9) also give LVCMOS33 strengths of 4, 8, 12, 16 and 24 mA, with V<sub>OL</sub> 0.4 V and V<sub>OH</sub> V<sub>CCIO</sub> − 0.4 V, the same as the 20K.
  Table 3-18 gives the maximum output frequency with a 30 pF load as 150 MHz at 4 mA and 300 MHz when stronger
- 9K synthesis and place-and-route use `synth_gowin -top top_drive`, `--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C` and `gowin_pack -d GW1N-9C`.
  The yosys 0.70+16 synthesis passed through nextpnr gives LUT4 21, ALU 10, DFF 10, and an estimated maximum frequency of 203.71 MHz (PASS at 27 MHz)
- On the 9K, changing only the `DRIVE` of IO57 and comparing the `.fs` (728 lines), the lines that differ from DRIVE=4 are 6: 5, 8: 5, 12: 5, 16: 3, 24: 4, and 6 and 8 do not differ by a single line
- Breadboard: short wires run from the j holes of column 20 for IO38 (position 01) and column 41 for IO57 (position 22) to column 16 on the left (an h hole) and column 49 on the right (an f hole).
  C<sub>1</sub> lies in row i and C<sub>2</sub> in row g, and columns 14 and 51 go to the GND rail. 1+ and 2+ of the AD3 go into columns 16 and 49
- The batteries go in columns 1–5 on the left. D<sub>1</sub> is `c1`→`c5`, and the wire from the + rail to the board's `5V` (position 31) comes down at column 37
- **`IO79`–`IO86` (BANK3) in the right-hand row are 1.8 V** (8-5), so they are not used for the 2 lines of this exercise. IO38 and IO57 are 3.3 V pins
- The 9K programming board name is `tangnano9k` (not run)

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Scope | IO73 (4 mA) on 1+, IO31 (24 mA) on 2+. 1− and 2− to GND |
| Vertical | both 500 mV/div, 0 V placed 3 divisions below the center. 3.3 V comes near the top of the screen |
| Time base | 500 ns/div. The trigger point 1 division from the left |
| Trigger | rising edge of 2+ (24 mA), 1.65 V |
| Measurements | Rise Time (10–90 %), Maximum |

## Expected Scope screen

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/scope/17-drive-strength.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Same square wave, 4 mA charges 4.7 nF slowly (model)
time: 500ns/div
trigger: ch2 rising 1.65V at -4div
ch1: {wave: square 50kHz 1.65V offset 1.65V | rc 470ns, range: 500mV/div, position: -3div}
ch2: {wave: square 50kHz 1.65V offset 1.65V | rc 78ns, range: 500mV/div, position: -3div}
measure: [rise, vmax]
```

</details>

- The figure is a **rough guide** drawn from the upper limits of resistance derived from the datasheet (100 Ω and 16.7 Ω) charging 4.7 nF as an RC
- The rise time (10–90 %) is 1.032 µs on CH1 (4 mA) and 171.4 ns on CH2 (24 mA). These agree with 2.2 τ in the table above
- A real output rises faster than a resistor, so the measured values should be shorter than these. When measured, overlay them with `data:`

## Steps for checking on hardware

1. Program with `sim/17-drive-strength-20k.cst` as it is, and measure the two rises with the same settings as Fig. 3
2. Change the `DRIVE` of IO31 to 8, 12 and 16, program again, and line up the rise times (run the 3 steps each time. 8-4)
3. Do the same with the capacitors removed. The rise should become faster than the bandwidth of the AD3 (rough guide 39 ns), and the difference in strength should no longer be readable

## Values to check

Calculated values and simulation values. Not measured on hardware.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Frequency of the square wave | 50 kHz (H 270, L 270 clocks) | 27 MHz ÷ 540 (calculated). Checked in simulation |
| Rise of IO73 (4 mA) | 1.03 µs or less (rough guide). Measured value is "measure and write" | 0.4 V ÷ 4 mA × 4.7 nF × 2.2 (calculated) |
| Rise of IO31 (24 mA) | 172 ns or less (rough guide). Measured value is "measure and write" | 0.4 V ÷ 24 mA × 4.7 nF × 2.2 (calculated) |
| Voltage of H | close to 3.3 V (rough guide). Measured value is "measure and write" | the load is only a capacitance, so no DC flows |
| Bitstream with DRIVE changed | 2–4 lines change. 6 is the same as 8 | compared the `.fs` of `gowin_pack` |

## Verification by simulation

`sim/17-drive-strength.v` `sim/17-drive-strength-tb.v` `sim/17-drive-strength-20k.v` (a top level that uses `top_drive` as is and only inverts the button polarity) `sim/17-drive-strength-20k.cst` were run again with Verilator 5.042, Yosys 0.33, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack.
The 9K file is `sim/17-drive-strength.cst`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 0 warnings | 0 | Agrees |
| Clocks of H and L (5400 clocks) | 2700, 2700, difference between the 2 lines 0 | same | Agrees |
| 20K place-and-route (0.70+16) | LUT4 20, ALU 10, DFF 10, IOB 4, 397.14 MHz | same. Run again on 2026-12-14: 413.91 MHz (PASS at 27 MHz). The `.fs` is 1,358 lines | Agrees (the maximum frequency changes from run to run) |
| Lines of the 20K `.fs` that differ (DRIVE of `sq_24ma` compared with 4) | 6: 4, 8: 4, 12: 3, 16: 2, 24: 3, 6 and 8 differ by 0 | same (run again on 2026-12-14) | Agrees |
| 9K place-and-route (`json` of 0.70+16) | LUT4 21, ALU 10, DFF 10, 203.71 MHz | same (IOB 4) | Agrees |
| Lines of the 9K `.fs` that differ (compared with DRIVE=4) | 6: 5, 8: 5, 12: 5, 16: 3, 24: 4, 6 and 8 differ by 0 | same | Agrees |
| Rise times in Fig. 3 | 1.032 µs, 171.4 ns | same in the `check` of the scope fence | Agrees |
| Calculation of 2.2 τ | 1.03 µs, 172 ns | 2.197 × 470 ns = 1.033 µs, 2.197 × 78.3 ns = 172 ns | Agrees |

The rise times come only from calculation and the figure's model. LTspice was not run (charging one capacitor through one resistor is set by the equation). The shape of the real output has not been checked.

## Sources

Original work.

- 20K selectable strengths, V<sub>OL</sub> and V<sub>OH</sub>: Tables 2-1 and 3-11 of Gowin's [GW2AR series of FPGA Products Data Sheet (DS226)](https://cdn.gowinsemi.com.cn/DS226E.pdf) (DS226-2.7E)
- 9K selectable strengths, V<sub>OL</sub>, V<sub>OH</sub> and maximum output frequency: Tables 2-1, 3-12 and 3-18 of Gowin's [GW1NR series of FPGA Products Data Sheet (DS117)](https://cdn.gowinsemi.com.cn/DS117E.pdf)
- Place-and-route and bitstream: [nextpnr](https://github.com/YosysHQ/nextpnr), [Apicula](https://github.com/YosysHQ/apicula)
- Treatment of the AD3 oscilloscope bandwidth: the "tiers and frequencies" section of CONTRIBUTING.md (the same as 8-13)

See also: [Time constant (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/時定数)
