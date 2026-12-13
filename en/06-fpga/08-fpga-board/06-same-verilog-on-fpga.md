---
book: fpga
chapter: 8
id: 8-6
title: Running the same Verilog that ran on the Pico 2 on an FPGA
tier: 50
source: 自作 (TD4.v は Soft-FPGA-TD4 のもの。元は asfdrwe の simpleTD4、MIT ライセンス)
board: BB
device: FPGA
ja: 8f79e4913c86362113bdfdcc2756e438ed1f0e6d
---

# 8-6 Running the same Verilog that ran on the Pico 2 on an FPGA

> [!WARNING]
> **This exercise has not been built on hardware.** The values were checked by running it in Verilator, and synthesis,
> place-and-route and bitstream generation were run on a PC. Programming the board and the checks with the DIP switch, LEDs and AD3 have not been done.
> The "Values to check" are simulation values, not measured values.

In Chapter 5, the gates of 1-1 (5-4) and the 4-bit CPU TD4 (5-8) ran on the Soft-FPGA of the Pico 2.
This exercise puts **the same `gates.v`, without changing a single line,** on the Tang Nano 9K. Putting TD4's `TD4.v` on it in the same way is split off into 8-22 (8-7 uses the TD4 numbers of 8-22, so read 8-22 before 8-7).

Only the outside of the Verilog changes. On the Pico 2, the C++ main loop (`main.cpp`) read the GPIOs, passed them to the Verilog inputs,
wrote the outputs to GPIOs and ticked the clock (5-3). On the FPGA, the top-level module (`top_*.v`) and the constraints file (`*.cst`) take over that role.

| Role | Pico 2 (`main.cpp` of Soft-FPGA-TD4) | Tang Nano 9K |
| --- | --- | --- |
| Choosing the pins | arrays such as `pins[4] = {2, 3, 4, 5}` | `IO_LOC` in the constraints file (8-5) |
| Pull-up for the DIP switch | `gpio_pull_up()` | `PULL_MODE=UP` in the constraints file |
| Making ON a 1 | inverted with `!gpio_get()` | `~sw_n` in the top level |
| Clock | the main loop inverts `top->clock` and calls `sleep_ms(100)` (period 200 ms) | the `blink` of 2-7 run at 5 Hz (period 200 ms) |
| Reset | the main loop holds `reset_n` at 0 on clocks 1 and 2 | the board's push button (pin 4, 0 when pressed) goes straight to `reset_n` |
| LEDs | 4 LEDs on the breadboard | 4 of the 6 LEDs on the board (lit by 0) |

The Pico 2 column was read from `verilator-TD4/main.cpp` of [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) (the clock and reset rows are used by TD4 in 8-22).
The LEDs are the ones on the board, so only the DIP switch goes on the breadboard. The same values also go out on header pins, and the AD3 reads them.

## Verilog

`gates.v` is used as it is from 1-1 (not copied here). Only the top level is new.

### top_gates.v — the gates of 1-1

```verilog
// Top level that puts the gates of 1-1 on the Tang Nano 9K. gates.v stays as in 1-1
module top_gates (
    input  [3:2] sw_n,      // DIP switch positions 1 and 2. 0 when ON (pulled up inside the FPGA)
    output [3:0] led_n,     // board LEDs. Lit by 0
    output [3:0] out        // the same values also go out on the header. The AD3 reads them
);
    wire       a = ~sw_n[3];    // DIP position 1
    wire       b = ~sw_n[2];    // DIP position 2
    wire [3:0] y;

    gates g (.a(a), .b(b), .y_and(y[3]), .y_or(y[2]), .y_not(y[1]));
    assign y[0] = 1'b0;         // the fourth one is unused

    assign led_n = ~y;
    assign out   = y;
endmodule
```

### Constraints file

`td4.cst` (for TD4). `gates.cst` keeps only the `sw_n[3]` `sw_n[2]` `led_n` `out` lines of it.

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "sw_n[3]" 51;
IO_PORT "sw_n[3]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "sw_n[2]" 53;
IO_PORT "sw_n[2]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "sw_n[1]" 54;
IO_PORT "sw_n[1]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "sw_n[0]" 55;
IO_PORT "sw_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 10;
IO_PORT "led_n[0]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 11;
IO_PORT "led_n[1]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[2]" 13;
IO_PORT "led_n[2]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[3]" 14;
IO_PORT "led_n[3]" PULL_MODE=UP DRIVE=8;
IO_LOC "out[3]" 38;
IO_PORT "out[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out[2]" 37;
IO_PORT "out[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out[1]" 36;
IO_PORT "out[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out[0]" 39;
IO_PORT "out[0]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "td4_clk" 25;
IO_PORT "td4_clk" IO_TYPE=LVCMOS33 DRIVE=8;
```

- The DIP switch is on pins 17–20 (IO51, IO53, IO54, IO55). They are pulled up inside the FPGA; turning a position ON pulls it to GND and makes it 0
- The board LEDs are pins 10, 11, 13 and 14, the same as `led[0]`–`led[3]` in Sipeed's example
- The AD3 reads header pins 1–5 (IO38, IO37, IO36, IO39, IO25). All are 3.3 V pins

### lint

```bash
# bash on WSL2
verilator --lint-only -Wall top_gates.v gates.v
```

`top_gates.v` and `gates.v` give 0 warnings.

## Run it (simulation)

Look at `out` for the 4 combinations of DIP positions 1 and 2.

```verilog
// Look at out (AND, OR, NOT, 0) for the 4 combinations of DIP positions 1 and 2
module tb_gates;
    reg  [3:2] sw_n;
    wire [3:0] led_n;
    wire [3:0] out;
    integer i;

    top_gates u (.sw_n(sw_n), .led_n(led_n), .out(out));

    initial begin
        for (i = 0; i < 4; i = i + 1) begin
            sw_n = ~i[1:0];           // turn ON the DIP positions whose bit of i is 1
            #1 $display("DIP1=%b DIP2=%b  out=%b (AND OR NOT 0)  led_n=%b", i[1], i[0], out, led_n);
        end
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_gates tb_gates.v top_gates.v gates.v
./obj_dir/Vtb_gates
```

```text
DIP1=0 DIP2=0  out=0010 (AND OR NOT 0)  led_n=1101
DIP1=0 DIP2=1  out=0110 (AND OR NOT 0)  led_n=1001
DIP1=1 DIP2=0  out=0100 (AND OR NOT 0)  led_n=1011
DIP1=1 DIP2=1  out=1100 (AND OR NOT 0)  led_n=0011
```

This is the same as the truth table of 1-1 (the NOT in `out[1]` looks only at DIP position 1). `led_n` is the inverse of `out`, and the LEDs for the 1 bits light.

## Synthesis and place-and-route

The same 3 steps as 8-4 were run (yosys 0.33, nextpnr 0.11.1-54, gowin_pack. The top level is `top_gates` and the constraints are `gates.cst`. The board was not programmed).
Synthesis gives LUT1 × 1 and LUT2 × 4, with 0 FFs. There is no clock, so nextpnr gives no estimate of the maximum frequency.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/06-same-verilog-on-fpga.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 DIP switch grounds FPGA pins, AD3 reads 5 signals
parts:
  AD:
    type: device
    at: 1,4.6
    label: AD3
    pins: [DIO3, DIO2, DIO1, DIO0, DIO4, GND]
    turn: mirror
  U1: tang-nano-9k 10,6
  G1: ground 3.2,6.6
  G2: ground 12.5,9
  DIP1: port 7.5,7.08
  DIP2: port 7.5,7.32
  DIP3: port 7.5,7.56
  DIP4: port 7.5,7.8
  SW1: dip-switch4 5,8.8
  DIP1: port 3,8.42
  DIP2: port 3,8.67
  DIP3: port 3,8.92
  DIP4: port 3,9.17
  G3: ground 6.5,10
wires:
  - AD.DIO3 -| 4.5,3.24
  - U1.IO38 |- 4.5,3.24
  - AD.DIO2 -| 5,3.48
  - U1.IO37 |- 5,3.48
  - AD.DIO1 -| 5.5,3.72
  - U1.IO36 |- 5.5,3.72
  - AD.DIO0 -| 6,3.96
  - U1.IO39 |- 6,3.96
  - AD.DIO4 -| 6.5,4.2
  - U1.IO25 |- 6.5,4.2
  - AD.GND -| 3.2,6.6
  - U1.GND |- 12.5,8.52 -- 12.5,9
  - U1.IO51 |- 7.5,7.08
  - U1.IO53 |- 7.5,7.32
  - U1.IO54 |- 7.5,7.56
  - U1.IO55 |- 7.5,7.8
  - SW1.A1 |- 3,8.42
  - SW1.A2 |- 3,8.67
  - SW1.A3 |- 3,8.92
  - SW1.A4 |- 3,9.17
  - SW1.B1 -| 6.5,10
  - SW1.B2 -| 6.5,10
  - SW1.B3 -| 6.5,10
  - SW1.B4 -| 6.5,10
```

</details>

- Instead of being joined by lines, **terminals with the same name (an open circle and a name) are connected to each other**. `DIP1` on pin 17 (IO51) of U1 connects to `DIP1` on A1 of SW1
- Position k of the DIP switch is the contact between `Ak` and `Bk`. The B side is tied together to GND. The pull-up resistors are inside the FPGA (`PULL_MODE=UP`), so the figure has no resistors
- DIP positions 3 and 4 and `td4_clk` (IO25 → DIO4) are used by TD4 in 8-22. This exercise looks only at positions 1 and 2 and `out`
- Not in the figure: the board LEDs (pins 10, 11, 13, 14), the 27 MHz clock (pin 52) and the push button (pin 4) are connected to the FPGA on the board

## Parts

| Symbol | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | FPGA board. Power and programming over USB-C (after programming it can also run on batteries). The LEDs on the board are used |
| SW1 | 4-position DIP switch (2.54 mm pitch, 8 pins) | 1 | TD4 inputs (gates uses only positions 1 and 2) |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | about 19 | including the 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | Power supply for running away from the PC (8-3). Its leads go into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |
| AD | Analog Discovery 3 | 1 | Reads `out` and `td4_clk` with Logic |

The power supply is **3.3 V** (the FPGA pins), not the book's default 5 V. 5 V on an FPGA pin destroys it (0-3).
Only the battery voltage (about 4.2 V, calculated value) comes to the + rail of the breadboard, and it goes into the board's `5V` pin. The DIP switch only pulls FPGA pins to GND and is not connected to the + rail.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/06-same-verilog-on-fpga-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 DIP switch on row j, AD3 on header 1-5, battery OK
board: full
parts:
  U1: tang-nano-9k @ b1
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c34 c37 1N5819 cap=below:1,0
  SW1: dip-switch4 @ e28 r180
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO2, DIO1, DIO0, DIO4, GND]
wires:
  - BAT.+ -- a34 red
  - BAT.- -- -t39 black
  - a37 -- +t37 red
  - +t18 -- a18 red
  - a23 -- -t23 black
  - -t33 -- -b33 black
  - a28 -- -t28 black
  - a29 -- -t29 black
  - a30 -- -t30 black
  - a31 -- -t31 black
  - j17 -- j31 yellow [v24]
  - j18 -- j30 orange [v17]
  - j19 -- j29 yellow [v10]
  - j20 -- j28 orange [v3]
  - AD.DIO3 -- j1 green
  - AD.DIO2 -- j2 green
  - AD.DIO1 -- j3 green
  - AD.DIO0 -- j4 green
  - AD.DIO4 -- j5 purple
  - AD.GND -- -b10 black
```

</details>

- The Tang Nano 9K sits as in 8-3 (`@ b1`). The DIP switch goes across the gap in columns 28–31. Positions 1–4 (the A side) are the lower row
- Yellow and orange wires alternate from FPGA pins 17–20 to the lower row (A). The upper row (B) goes from row a down to the upper − rail
- The upper − rail connects to GND (pin 26) at a23. It is joined to the lower − rail at column 33. The AD3 GND goes to the lower − rail
- Wire colors: black is GND only. Yellow and orange are the DIP switch, green is DIO0–DIO3 of the AD3, purple is the TD4 clock. Red is only the + from the batteries to the board's `5V`
- On a full 63-column breadboard whose rails are split in the middle, bridge the split with a wire (Fig. 2 uses both − and + beyond column 33)
- It does not fit on a half (30-column) breadboard. The Tang Nano 9K covers up to column 26, so the 4 columns of the DIP switch do not fit
- The only current is the FPGA's internal pull-up current, one per DIP position that is ON, which is very small. The signal is 5 Hz, within the limits of the breadboard (3 MHz or less)
- The battery wiring is the same as "Running on batteries" in 8-3. D<sub>1</sub> is to the right of the DIP switch in columns 34–37 (`c34` is the anode, `c37` the cathode).
  It blocks reverse current when USB and the batteries are connected at the same time. Whether the board runs when powered through the `5V` pin has not been checked

### Building it with the Tang Nano 20K

The placement and battery wiring are the same as Fig. 3 of 8-3 (`@ b10`, batteries in columns 1–9 on the left). The AD3 connects to header pins 1–5 (`i10`–`i14`), the same as on the 9K.
The DIP switch is wired from the same holes in columns 17–20 as on the 9K, but on the 20K those are header pins 8–11 (IO27, IO28, IO25, IO26).
The 20K board covers up to near column 30, so the DIP switch was moved to columns 32–35.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/06-same-verilog-on-fpga-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Built with the 20K, DIP switch to pins 8-11
board: full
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
  SW1: dip-switch4 @ e32 r180
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO2, DIO1, DIO0, DIO4, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t36 -- -b36 black
  - a32 -- -t32 black
  - a33 -- -t33 black
  - a34 -- -t34 black
  - a35 -- -t35 black
  - j17 -- j35 yellow [v24]
  - j18 -- j34 orange [v17]
  - j19 -- j33 yellow [v10]
  - j20 -- j32 orange [v3]
  - AD.DIO3 -- i10 green
  - AD.DIO2 -- i11 green
  - AD.DIO1 -- i12 green
  - AD.DIO0 -- i13 green
  - AD.DIO4 -- i14 purple
  - AD.GND -- -b16 black
```

</details>

| Signal | 9K | 20K | Where it changes |
| --- | --- | --- | --- |
| `out[3]`–`out[0]` | pins 38, 37, 36, 39 (header pins 1–4) | pins 73, 74, 75, 85 (header pins 1–4) | header |
| `td4_clk` | pin 25 (header pin 5) | pin 77 (header pin 5) | header |
| `sw_n[3]`–`sw_n[0]` | pins 51, 53, 54, 55 (header pins 17–20) | pins 27, 28, 25, 26 (header pins 8–11) | header |
| `led_n[0]`–`led_n[3]` | pins 10, 11, 13, 14 | pins 15, 16, 17, 18 | on the board |
| `clk`, button (TD4 only) | pin 52, pin 4 (0 when pressed) | pin 4, pin 88 (**1 when pressed**) | on the board |

- Where the 9K has pins 17–20, the 20K has IO19, IO18, 3V3 and GND. Plugged in as it is, the DIP switch would connect the power supply, so the pins were moved
- Header pins 6 and 7 (IO15, IO16) and 15–18 (IO17, IO20, IO19, IO18) of the 20K are the same pins as the board LEDs (8-25).
  Used for outgoing signals or the DIP switch, they would light the LEDs too, so they were avoided
- The 20K version of `gates.cst` is as follows (the `IO_PORT` lines are the same as for the 9K). The TD4 `clk` and button lines are covered in 8-22, together with changing the button's direction

```text
IO_LOC "sw_n[3]" 27;
IO_LOC "sw_n[2]" 28;
IO_LOC "led_n[0]" 15;
IO_LOC "led_n[1]" 16;
IO_LOC "led_n[2]" 17;
IO_LOC "led_n[3]" 18;
IO_LOC "out[3]" 73;
IO_LOC "out[2]" 74;
IO_LOC "out[1]" 75;
IO_LOC "out[0]" 85;
```

`top_gates.v` uses neither the button nor the clock, so not a single line changes on the 20K either. Synthesis, place-and-route and bitstream generation were run with the 20K commands of 8-25 (table below. The board was not programmed).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0–DIO4. DIO is 3.3 V. Use a common GND (0-4) |
| Bus | Build `OUT` from DIO3 (MSB) to DIO0 (LSB) and show it in binary |

The gate circuit does not change with time, so no Logic figure is drawn. Move the DIP switch and check that `out` and the LEDs follow the simulation table above.

## Values to check

Simulation values. Not measured on hardware.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Gate `out` | with DIP 1 and 2 at ON, ON: 1100; ON, OFF: 0100; OFF, ON: 0110; OFF, OFF: 0010 | gate simulation |
| Verilog lines changed from the Pico 2 | 0 lines (`gates.v`) | the code as written |

## Verification by simulation (including items out of scope)

`top_gates.v` and `tb_gates.v` from the text were run again with Verilator 5.042, Yosys 0.33, Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63.
`gates.v` was the one from 1-1. The files are `sim/06-same-verilog-on-fpga-gates.v` and `sim/06-same-verilog-on-fpga-gates-tb.v`
(the TD4 part is in 8-22).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`top_gates.v`, `-Wall`) | 0 warnings | 0 | Agrees |
| 4 gate combinations | out = 0010, 0110, 0100, 1100; led_n is the inverse | same | Agrees |
| synthesis `top_gates` | LUT1 × 1, LUT2 × 4, FF 0 | same | Agrees |
| nextpnr `top_gates` | no clock | `No Fmax available; no interior timing paths found`. LUT4 5, IOB 10 (with both versions) | Agrees |
| 20K (`sim/06-same-verilog-on-fpga-gates-20k.cst`, 0.70+16) | (not stated) | place-and-route and bitstream generation passed. LUT4 5, IOB 10, `No Fmax available` | Passed (the board was not programmed) |

Not verified: measurements of the DIP switch, LEDs and AD3 on real hardware.

## Sources

Original work.

- How it runs on the Pico 2: `verilator-TD4/main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)
- Board LEDs (pins 10, 11, 13, 14), clock (pin 52), push button (pin 4): `led/src/9K_LED_project.cst` of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
