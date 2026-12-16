---
book: fpga
chapter: 8
id: 8-4
title: Blinking an LED — one round of synthesis, place-and-route and programming
tier: 50
source: 自作
board: BB
device: FPGA
ja: ae9321a56138928daf32f4da813a5ef04fe7b2ab
---

# 8-4 Blinking an LED — one round of synthesis, place-and-route and programming

> [!WARNING]
> **This exercise has not been built on hardware.** The three steps of synthesis, place-and-route and bitstream generation were run on a PC,
> but programming (`openFPGALoader`), the LED blinking and the measurement with the AD3 have not been run.
> The "Values to check" are calculated values and tool estimates, not measured values.

The `blink` written in 2-7 goes onto the Tang Nano 20K without changing a single line of Verilog.
The only change is the value passed to `CLK_HZ`: the 27 MHz of the board's oscillator.
In the WEB exercise of 2-7, Verilator only counted. Here a real LED blinks at 1 Hz.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

There are four steps before the circuit is on the FPGA.

| Step | Tool | In | Out |
| --- | --- | --- | --- |
| 1. Synthesis | yosys (`synth_gowin`) | Verilog | a netlist of LUTs and FFs (`top.json`) |
| 2. Place-and-route | nextpnr-himbaechel | the netlist and the constraints file (`top.cst`) | a netlist with places and routes fixed (`pnr.json`) |
| 3. Making the bitstream | gowin_pack (Apicula) | `pnr.json` | the configuration to write (`top.fs`) |
| 4. Programming | openFPGALoader | `top.fs` | a running FPGA |

The three steps of the title, "synthesis, place-and-route and programming", are steps 1, 2 and 4. Step 3 only turns the place-and-route result into a file.
The tools are the OSS CAD Suite installed in 8-3.

## Logic diagram

The inside of `blink` is the same as Fig. 1 of 2-7 (each time the counter counts `HALF`, `led` is inverted).
Here the figure shows the top level (`top`) that connects it to the board pins.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/04-blink-flow.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 top holds one blink and sends led to both the LED (lit by 0) and IO73

rectangle "Pin 4\n27 MHz oscillator" as CLK
rectangle "Pin 88\npush button S1 (1 when pressed)" as BTN
rectangle "blink\nCLK_HZ = 27 000 000\nBLINK_HZ = 1" as B #FFF8E1
rectangle "Pin 15\nboard LED (lit by 0)" as LED
rectangle "Pin 73 (IO73)\nbreadboard → AD3" as OUT

CLK --> B : clk
BTN --> B : rst
B --> LED : led inverted (led_n)
B --> OUT : led
@enduml
```

</details>

- The board's push button S1 gives 1 when pressed (8-2). That is the same sense as the `rst` of `blink` (reset at 1), so it goes in directly
- The board LEDs light at 0 (Sipeed's Tang Nano 20K page). So the LED gets `led` inverted
- The same `led` also goes to IO73 without inversion, and the AD3 measures it from the breadboard

## Verilog

`blink.v` is the one from 2-7 as it is (not copied here). Only the top level `top.v` is new.

```verilog
// Top level for the Tang Nano 20K. Uses the blink of 2-7 as is
module top (
    input  clk,        // pin 4. The board's 27 MHz
    input  rst,        // pin 88. Board push button S1 (1 when pressed)
    output led_n,      // pin 15. Board LED (lit by 0)
    output blink_out   // pin 73 (header position 01). Out to the breadboard, measured by the AD3
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(rst), .led(led));

    assign led_n     = ~led;
    assign blink_out = led;
endmodule
```

The pin assignment goes in the constraints file `top.cst`. How to write it is read in 8-5.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "led_n" 15;
IO_PORT "led_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "blink_out" 73;
IO_PORT "blink_out" IO_TYPE=LVCMOS33 DRIVE=8;
```

Pins 4 (clock) and 15 (LED) use the same numbers and notation as the Sipeed example (`led/blink_leds/src/blink_leds.cst` of TangNano-20K-example),
and pin 88 (button) with `PULL_MODE=DOWN` the same as `hdmi/src/hdmi.cst` of the same examples (8-25).
While the button is not pressed, a resistor inside the FPGA pulls the pin to 0. With `PULL_MODE=UP` it would read 1 = reset even when not pressed.

```bash
# bash on WSL2
verilator --lint-only -Wall top.v blink.v
```

The lint gives 0 warnings.

## 1. Synthesis

```bash
# bash on WSL2
yosys -p "read_verilog top.v blink.v; synth_gowin -family gw2a -top top -json top.json; stat"
```

`-family gw2a` makes synthesis use the cell table of the 20K's FPGA family (GW2A). Without it, synthesis uses the table of the 9K's family (GW1N) (8-25).

The circuit's cells, taken from the `stat` table (yosys 0.70+16 from OSS CAD Suite).

| Cell | Count | What it is |
| --- | --- | --- |
| DFFR, DFFRE | 24 + 1 | flip-flops. The 24-bit counter `cnt` and `led` |
| ALU | 24 | the dedicated carry circuit. The 24 bits of `cnt + 1` |
| LUT1, LUT4 | 7 + 8 | combinational logic such as the comparison `cnt == LAST` |
| MUX2_LUT5, MUX2_LUT6 | 4 + 1 | selectors that combine LUTs to make functions of more than 4 inputs (8-1) |
| IBUF, OBUF | 2 + 2 | buffers of the input and output pins |

Ubuntu's yosys 0.33 (`/usr/bin/yosys`) did not accept `-family gw2a` (`Unknown option`). Synthesis for the 20K needs a newer version.
**The synthesis result changes with the tool version.** Synthesized for the 9K's family, the same 0.70+16 gives LUT1 8, and 0.33 differs further with LUT1 12, MUX2_LUT7 1 and so on (the 9K subsection at the end of the exercise). When you write numbers, add the version.

## 2. Place-and-route

```bash
# bash on WSL2
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
```

- `--device` is the model number of the Tang Nano 20K's FPGA. `--vopt family=GW2A-18C` passes the family separately (the command for the Tang Nano 20K in Apicula's `examples/Makefile`)
- `--freq 27` makes it check that the logic is fast enough for a 27 MHz clock. Without it, it checks at 12 MHz

Near the end of the output come the amounts used and the estimate of the maximum clock frequency. An excerpt of the result here (nextpnr 0.11.1-63, synthesized with yosys 0.70+16).

```text
Info:                   IOB:       4/    384     1%
Info:                  LUT4:      41/  20736     0%
Info:                   ALU:      26/  15552     0%
Info:                   DFF:      25/  15552     0%
Info: Max frequency for clock 'u.clk': 295.07 MHz (PASS at 27.00 MHz)
```

- `PASS at 27.00 MHz` means that at 27 MHz the signals arrive within one clock. It is an estimate after routing, with a maximum of about 295 MHz
- The 41 LUT4s are more than in the synthesis table (LUT1 + LUT4 = 15). nextpnr counts differently from synthesis. Which ones are used for what is read in 8-8
- Place-and-route does not always give the same result. The estimate of the maximum frequency can change when you run it again

## 3. Making the bitstream

```bash
# bash on WSL2
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

This makes `top.fs`. Here it was a text file of 4,618,782 bytes (a string of `0` and `1`).
All three settings of 8-1 (the LUT tables, how the FFs are used and the routing switches) are in it.
`.fs` holds the whole configuration of the FPGA, so its size is set by the size of the FPGA, not by the circuit (2,069,320 bytes on the 9K. 8-25).

## 4. Programming

```bash
# bash on WSL2
openFPGALoader -b tangnano20k top.fs
```

**Not run.** This command writes to the SRAM inside the FPGA. It writes quickly, but the circuit is lost when the power goes off.
To keep it with the power off, write to flash. How to write the Tang Nano 20K's flash (`-f` or `--external-flash`) is **not verified**. What was found is in en/06-fpga/08-fpga-board/12-sram-vs-flash.md (8-12).
While trying things out, write to SRAM, and write to flash once the circuit to keep is decided.

After programming, the board LED blinks once a second. It stops while the push button S1 on pin 88 is held (during reset `led` is 0, so the LED stays off).

## Schematic

The connection is the same as in 8-3. This exercise measures only IO73. IO74 is used in 8-5.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/04-blink-flow-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 DIO0 reads IO73 blinking, wired as in 8-3
parts:
  AD:
    type: device
    at: 4,4
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5
  G2: ground 10.5,5
wires:
  - AD.DIO0 -- U1.IO73
  - AD.DIO1 -- U1.IO74
  - AD.GND -| 5.5,5
  - U1.GND39 -| 10.5,5
```

</details>

The board LED (pin 15), the clock (pin 4) and the push button (pin 88) are connected to the FPGA on the board and do not appear on the header.

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | The FPGA board. Power and programming from USB-C (after programming it can also run on batteries) |
| — | Breadboard (half, 30 columns) | 1 | |
| — | Jumper wires | 8 | 3 for GND, 2 for DIO, 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |
| AD | Analog Discovery 3 | 1 | Logic measures IO73 |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/04-blink-flow-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Wired as in 8-3, IO73 (i10) to DIO0, battery-ready
board: half
parts:
  U1: tang-nano-20k @ b10 blink=0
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
    pins: [DIO0, DIO1, GND]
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
```

</details>

- Among the board LEDs, number 0 with the dotted rays is the one that blinks (`led_n`, pin 15). The dark ones, 1 to 5, are not used in this exercise
- The placement and wire colors are the same as in 8-3. IO73 is position 01, in column 10 of the lower row (i10)
- The battery wiring is the same as "Running on batteries" in 8-3. D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Programming needs USB-C, so the batteries are for blinking away from the PC after programming. Whether it runs on power fed into the `5V` pin has not been checked
- The only current is the very small one into the DIO input of the AD3. The signal is 1 Hz, within the range of the breadboard (3 MHz or below)

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin table, top.v and constraints file, commands and results for the 9K (Fig. 5, Fig. 6)</summary>

The placement of the 9K and the battery wiring are the same as Fig. 4 of 8-3. `blink_out` goes to IO38 (position 01, j10), the same header pin as IO73 on the 20K. The blinking LED is number 0 (pin 10).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/04-blink-flow-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 5 With the 9K, AD3 DIO0 reads IO38 blinking
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,4.8
  G2: ground 10.5,9
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.DIO1 -| 5.5,3.48
  - U1.IO37 |- 5.5,3.48
  - AD.GND -| 3.5,4.8
  - U1.GND -| 10.5,9
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/04-blink-flow-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 6 With the Tang Nano 9K, IO38 (j10) to DIO0
board: full
parts:
  U1: tang-nano-9k @ b10 blink=0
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
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b14 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
```

</details>

The pins that change from the 20K. The numbers of the on-board items are from the table in 8-25.

| Signal | 20K | 9K | Where it changes |
| --- | --- | --- | --- |
| `clk` (27 MHz) | pin 4 | pin 52 | on the board |
| Button | pin 88 (S1, 1 when pressed). Port name `rst` | pin 4 (S1, **0 when pressed**). Name `rst_n` | on the board. `top.v` changes too |
| `led_n` | pin 15 | pin 10 | on the board |
| `blink_out` | pin 73 (header position 01, i10) | pin 38 (header position 01, j10) | header |

The 9K button gives 0 when pressed, so `top.v` sends it through a NOT to match the `rst` of `blink`. The other lines are the same.

```verilog
// Top level for the Tang Nano 9K. Uses the blink of 2-7 as is
module top (
    input  clk,        // pin 52. The board's 27 MHz
    input  rst_n,      // pin 4. Board push button (0 when pressed)
    output led_n,      // pin 10. Board LED (lit by 0)
    output blink_out   // pin 38. Out to the breadboard, measured by the AD3
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(~rst_n), .led(led));

    assign led_n     = ~led;
    assign blink_out = led;
endmodule
```

The constraints file. Pins 52 (clock), 4 (button) and 10 (LED) use the same numbers and notation as the Sipeed example (`led/src/9K_LED_project.cst` of TangNano-9K-example).

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "led_n" 10;
IO_PORT "led_n" PULL_MODE=UP DRIVE=8;
IO_LOC "blink_out" 38;
IO_PORT "blink_out" IO_TYPE=LVCMOS33 DRIVE=8;
```

In the four steps the device names change (8-25).

```bash
# bash on WSL2
yosys -p "read_verilog top.v blink.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

- `--vopt family=GW1N-9C` passes the family separately, for parts whose model number does not include the trailing C (the command for the Tang Nano 9K in the Apicula README)
- Synthesis cells (yosys 0.33): DFFR 24, DFFRE 1, ALU 24, LUT1 12, LUT4 8, MUX2_LUT5 6, MUX2_LUT6 3, MUX2_LUT7 1, IBUF 2, OBUF 2.
  With yosys 0.70+16: LUT1 8, MUX2_LUT5 4, MUX2_LUT6 1 and no MUX2_LUT7 (the numbers of FFs and ALUs are the same)
- Place-and-route (nextpnr 0.11.1-54, synthesized with 0.33): IOB 4/276, LUT4 46/8640, ALU 26/6480, DFF 25/6480, maximum frequency 150.31 MHz (PASS at 27 MHz)
- `top.fs` is 2,069,320 bytes. A warning says it is slow without `numpy`, but the result does not change
- Programming (`-b tangnano9k`) has **not been run**. Whether `-f` works as it is on the Tang Nano 9K is also **not verified** (8-12)
- `IO79`–`IO86` (BANK3) in the right row of the 9K are 1.8 V, so they are not used for measured lines (0-3). IO38 and IO37 are 3.3 V

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0. The DIO is 3.3 V. Share GND (0-4) |
| Time base | 250 ms/div (2.5 s window). Show 250 ms before the trigger |
| Sampling | 1 kS/s. Much faster than the fastest change to watch (an inversion every 0.5 s) |
| Trigger | rising edge of DIO0 |

## Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/04-blink-flow.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 IO73, 1 s period, H and L 0.5 s each
device: ad3
time: 250ms/div
start: -250ms
sample: 1kHz
signals:
  blink_out: dio0 clock 1Hz
cursors: [250ms, 1250ms]
trigger: blink_out rising at 0s
```

</details>

Two cursors sit in the middle of H (250 ms after the rising edge), one period apart. ΔX (delta X) is one period, and 1/ΔX is the blink frequency.

## Values to check

Calculated values and tool estimates. Not measured on hardware.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Blink period (ΔX) | 1.000 s (calculated value) | `HALF` = 13 500 000 clocks × 2 ÷ 27 MHz (2-7) |
| Blink frequency (1/ΔX) | 1.000 Hz (calculated value) | same |
| Width of H | 0.500 s (calculated value) | same |
| Maximum clock frequency | 295.07 MHz (nextpnr estimate) | place-and-route output |
| Amount used | LUT4 41, ALU 26, DFF 25, IOB 4 (as nextpnr counts) | place-and-route output |
| Size of `top.fs` | 4,618,782 bytes | gowin_pack output |

Measure the period once with Logic and add ΔX. Any departure from 1.000 s is the error (ppm) of the board's 27 MHz oscillator.
A 1 s period measured at 1 kS/s can only be read in 1 ms steps, so seeing the error in ppm needs the long measurements of 5-12 and 12-4.

## Verification by simulation (including items out of scope)

The `top.v` of the text and the `blink.v` of 2-7 were run again with Icarus Verilog 14.0 (devel), Verilator 5.042, Verilator 5.053, Yosys 0.33, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack.
The 20K files are `sim/04-blink-flow-20k.v` `sim/04-blink-flow-20k.cst` `sim/04-blink-flow-20k-tb.v` (a test that runs 2.3 s at 27 MHz and prints the transitions of `blink_out`).
The 9K files are `sim/04-blink-flow.v` `sim/04-blink-flow.cst` `sim/04-blink-flow-tb.v`. `blink.v` is `sim/04-blink-flow-blink.v` for both.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, 20K `top.v` and `blink.v`, Verilator 5.053) | 0 warnings | 0 | Agrees |
| Blink period (20K) | 1.000 s, width of H 0.500 s | inverts every 0.5 s (1.000026 s, from rounding the half period of the test clock to 18.5185 ns) | Agrees |
| `led_n` (20K) | inverse of `blink_out` | inverted | Agrees |
| Synthesis cells (20K, 0.70+16) | DFFR 24, DFFRE 1, ALU 24, LUT1 7, LUT4 8, MUX2_LUT5 4, MUX2_LUT6 1, IBUF 2, OBUF 2 | same | Agrees |
| Synthesis (20K, 0.33) | does not accept `-family gw2a` | `Command syntax error: Unknown option` | Agrees |
| nextpnr usage (20K) | LUT4 41, ALU 26, DFF 25, IOB 4 | same. `blink_out` at `X39Y0/IOBA` | Agrees |
| Maximum frequency (20K) | 295.07 MHz (PASS at 27 MHz) | 295.07 MHz | Agrees |
| Size of `top.fs` (20K) | 4,618,782 bytes | 4,618,782 bytes | Agrees |
| lint (`-Wall`, 9K `top.v`, Verilator 5.042) | 0 warnings | 0 | Agrees |
| Blink period (9K) | 1.000 s | 1.000026 s (as above) | Agrees |
| Synthesis cells (9K, 0.33) | DFFR 24, DFFRE 1, ALU 24, LUT1 12, LUT4 8, MUX2_LUT5/6/7 6, 3, 1, IBUF 2, OBUF 2 | same | Agrees |
| Synthesis cells (9K, 0.70+16) | LUT1 8, MUX2_LUT5 4, MUX2_LUT6 1, no MUX2_LUT7 (FFs and ALUs the same) | same | Agrees |
| nextpnr usage (9K, `top.json` of 0.33) | LUT4 46, ALU 26, DFF 25, IOB 4 | same | Agrees |
| Maximum frequency (9K, `top.json` of 0.33) | 150.31 MHz (PASS at 27 MHz) | 150.31 MHz | Agrees |
| nextpnr usage (9K, `top.json` of 0.70+16) | (not stated) | LUT4 42, ALU 26, DFF 25, IOB 4, maximum frequency 170.97 MHz | Agrees (version difference. The placement seed also moves it by a few MHz) |
| Size of `top.fs` (9K) | 2,069,320 bytes | 2,069,320 bytes (same with both versions) | Agrees |

Numbers not checked: programming and the AD3 measurement (they need the hardware).

## Sources

Original work.

- 20K commands (`-family gw2a`, `--device`, `--vopt family=GW2A-18C`, `gowin_pack -d GW2A-18C`): `examples/Makefile` of [Apicula](https://github.com/YosysHQ/apicula)
- 9K commands (`--device` and `--vopt family` of nextpnr, `-d GW1N-9C` of gowin_pack): the Tang Nano 9K section of the same [Apicula](https://github.com/YosysHQ/apicula) README
- Numbers of the 20K clock (pin 4), LED (pin 15) and button (pin 88, `PULL_MODE=DOWN`), and how to write the constraints: `led/blink_leds/src/blink_leds.cst` and `hdmi/src/hdmi.cst` of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example)
- The 20K LEDs light at 0: Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- Numbers of the 9K clock (pin 52), button (pin 4) and LED (pin 10), and how to write the constraints: `led/src/9K_LED_project.cst` and `led/src/LED.v` of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
- Writing to SRAM or flash with openFPGALoader (`-f`): `--help` of [openFPGALoader](https://github.com/trabucayre/openFPGALoader)
