---
book: fpga
chapter: 8
id: 8-4
title: Blinking an LED — one round of synthesis, place-and-route and programming
tier: 50
source: 自作
board: BB
device: FPGA
ja: d17d47570ce68c474da17f390a8b234c9c0eded9
---

# 8-4 Blinking an LED — one round of synthesis, place-and-route and programming

> [!WARNING]
> **This exercise has not been built on hardware.** The three steps of synthesis, place-and-route and bitstream generation were run on a PC,
> but programming (`openFPGALoader`), the LED blinking and the measurement with the AD3 have not been run.
> The "Values to check" are calculated values and tool estimates, not measured values.

The `blink` written in 2-7 goes onto the Tang Nano 9K without changing a single line of Verilog.
The only change is the value passed to `CLK_HZ`: the 27 MHz of the board's oscillator.
In the WEB exercise of 2-7, Verilator only counted. Here a real LED blinks at 1 Hz.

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
title Fig. 1 top holds one blink and sends led to both the LED (lit by 0) and IO38

rectangle "Pin 52\n27 MHz oscillator" as CLK
rectangle "Pin 4\npush button (0 when pressed)" as BTN
rectangle "blink\nCLK_HZ = 27 000 000\nBLINK_HZ = 1" as B #FFF8E1
rectangle "NOT" as INV #E6F4EA
rectangle "Pin 10\nboard LED (lit by 0)" as LED
rectangle "Pin 38 (IO38)\nbreadboard → AD3" as OUT

CLK --> B : clk
BTN --> INV : rst_n
INV --> B : rst
B --> LED : led inverted (led_n)
B --> OUT : led
@enduml
```

</details>

- The board's push button gives 0 when pressed, so it goes through a NOT to match the `rst` of `blink` (reset at 1)
- The board LEDs light at 0. The Sipeed example (`9K_LED_project.cst` and `LED.v`) puts 0 into just one of the 6 bits at reset to light one LED. So the LED gets `led` inverted
- The same `led` also goes to IO38 without inversion, and the AD3 measures it from the breadboard

## Verilog

`blink.v` is the one from 2-7 as it is (not copied here). Only the top level `top.v` is new.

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

The pin assignment goes in the constraints file `top.cst`. How to write it is read in 8-5.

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

Pins 52 (clock), 4 (button) and 10 (LED) use the same numbers and notation as the Sipeed example (`led/src/9K_LED_project.cst` of TangNano-9K-example).

```bash
# bash on WSL2
verilator --lint-only -Wall top.v blink.v
```

The lint gives 0 warnings.

## 1. Synthesis

```bash
# bash on WSL2
yosys -p "read_verilog top.v blink.v; synth_gowin -top top -json top.json; stat"
```

The circuit's cells, taken from the `stat` table (yosys 0.33, run as `/usr/bin/yosys`).

| Cell | Count | What it is |
| --- | --- | --- |
| DFFR, DFFRE | 24 + 1 | flip-flops. The 24-bit counter `cnt` and `led` |
| ALU | 24 | the dedicated carry circuit. The 24 bits of `cnt + 1` |
| LUT1, LUT4 | 12 + 8 | combinational logic such as the comparison `cnt == LAST` |
| MUX2_LUT5, MUX2_LUT6, MUX2_LUT7 | 6 + 3 + 1 | selectors that combine LUTs to make functions of more than 4 inputs (8-1) |
| IBUF, OBUF | 2 + 2 | buffers of the input and output pins |

With yosys 0.69 from OSS CAD Suite, LUT1 drops slightly to 8, MUX2_LUT5 to 4 and MUX2_LUT6 to 1,
and MUX2_LUT7 disappears (the numbers of FFs and ALUs are the same). **The synthesis result changes with the tool version.** When you write numbers, add the version.

## 2. Place-and-route

```bash
# bash on WSL2
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
```

- `--device` is the model number of the Tang Nano 9K's FPGA. `--vopt family=GW1N-9C` passes the family separately, for parts whose model number does not include the trailing C
  (the command for the Tang Nano 9K in the Apicula README)
- `--freq 27` makes it check that the logic is fast enough for a 27 MHz clock. Without it, it checks at 12 MHz

Near the end of the output come the amounts used and the estimate of the maximum clock frequency. An excerpt of the result here (nextpnr 0.11.1-54).

```text
Info:                   IOB:       4/    276     1%
Info:                  LUT4:      46/   8640     0%
Info:                   ALU:      26/   6480     0%
Info:                   DFF:      25/   6480     0%
Info: Max frequency for clock 'u.clk': 150.31 MHz (PASS at 27.00 MHz)
```

- `PASS at 27.00 MHz` means that at 27 MHz the signals arrive within one clock. It is an estimate after routing, with a maximum of about 150 MHz
- The 46 LUT4s are more than in the synthesis table (LUT1 + LUT4 = 20). nextpnr counts differently from synthesis. Which ones are used for what is read in 8-8
- Place-and-route does not always give the same result. The estimate of the maximum frequency can change when you run it again

## 3. Making the bitstream

```bash
# bash on WSL2
gowin_pack -d GW1N-9C -o top.fs pnr.json
```

This makes `top.fs`. Here it was a text file of 2,069,320 bytes (a string of `0` and `1`).
All three settings of 8-1 (the LUT tables, how the FFs are used and the routing switches) are in it.
A warning says it is slow without `numpy`, but the result does not change.

## 4. Programming

```bash
# bash on WSL2
openFPGALoader -b tangnano9k top.fs
```

**Not run.** This command writes to the SRAM inside the FPGA. It writes quickly, but the circuit is lost when the power goes off.
To keep it with the power off, write to flash. Whether `-f` works as it is on the Tang Nano 9K is **not verified**. What was found is in en/06-fpga/08-fpga-board/12-sram-vs-flash.md (8-12).
While trying things out, write to SRAM, and write to flash once the circuit to keep is decided.

After programming, the board LED blinks once a second. It stops while the push button on pin 4 is held (during reset `led` is 0, so the LED stays off).

## Schematic

The connection is the same as in 8-3. This exercise measures only IO38. IO37 is used in 8-5.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/04-blink-flow.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 DIO0 reads IO38 blinking, wired as in 8-3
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

The board LED (pin 10), the clock (pin 52) and the push button (pin 4) are connected to the FPGA on the board and do not appear on the header.

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | The FPGA board. Power and programming from USB-C (after programming it can also run on batteries) |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | 8 | 3 for GND, 2 for DIO, 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |
| AD | Analog Discovery 3 | 1 | Logic measures IO38 |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/04-blink-flow-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Wired as in 8-3, IO38 (j1) to DIO0, battery-ready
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
  D1: schottky c28 c31 1N5819 cap=below:1,0
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a28 red
  - BAT.- -- -t29 black
  - a31 -- +t31 red
  - +t18 -- a18 red
  - a23 -- -t23 black
  - -t32 -- -b32 black
  - AD.GND -- -b29 black
  - AD.DIO0 -- j1 green
  - AD.DIO1 -- j2 yellow
```

</details>

- The placement and wire colors are the same as in 8-3. IO38 is pin 1, in column 1 of the lower row (j1)
- The battery wiring is the same as "Running on batteries" in 8-3. D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Programming needs USB-C, so the batteries are for blinking away from the PC after programming. Whether it runs on power fed into the `5V` pin has not been checked
- The only current is the very small one into the DIO input of the AD3. The signal is 1 Hz, within the range of the breadboard (3 MHz or below)

### Building it with the Tang Nano 20K

The placement of the 20K and the battery wiring are the same as Fig. 3 of 8-3. `blink_out` goes to pin 1 (IO73, i10), the same header pin as IO38 on the 9K.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/04-blink-flow-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 With the 20K, blink_out on pin 1 (IO73)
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

The pins changed from the 9K. The numbers of the on-board items are from the table in 8-25.

| Signal | 9K | 20K | Where it changes |
| --- | --- | --- | --- |
| `clk` (27 MHz) | pin 52 | pin 4 | on the board |
| Button | pin 4 (S1, 0 when pressed). Port name `rst_n` | pin 88 (S1, **1 when pressed**). Name `rst` | on the board. `top.v` changes too |
| `led_n` | pin 10 | pin 15 | on the board |
| `blink_out` | pin 38 (header pin 1, j1) | pin 73 (header pin 1, i10) | header |

The 20K `top.v` drops the button inversion, as in 8-25 (make it `input rst` and pass `.rst(rst)`). The other lines are the same. The lines that change in the constraints file are these.

```text
IO_LOC "clk" 4;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "led_n" 15;
IO_LOC "blink_out" 73;
```

Synthesis, place-and-route and bitstream generation passed with the 20K commands of 8-25 (`-family gw2a`, `GW2AR-LV18QN88C8/I7`, `GW2A-18C`) ("Verification by simulation" below). Programming has not been run.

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
title: Fig. 5 IO38, 1 s period, H and L 0.5 s each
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
| Maximum clock frequency | 150.31 MHz (nextpnr estimate) | place-and-route output |
| Amount used | LUT4 46, ALU 26, DFF 25, IOB 4 (as nextpnr counts) | place-and-route output |
| Size of `top.fs` | 2,069,320 bytes | gowin_pack output |

Measure the period once with Logic and add ΔX. Any departure from 1.000 s is the error (ppm) of the board's 27 MHz oscillator.
A 1 s period measured at 1 kS/s can only be read in 1 ms steps, so seeing the error in ppm needs the long measurements of 5-12 and 12-4.

## Verification by simulation (including items out of scope)

The `top.v` of the text and the `blink.v` of 2-7 were run again with Verilator 5.042, Yosys 0.33, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack.
The files are `sim/04-blink-flow.v` `sim/04-blink-flow-blink.v` `sim/04-blink-flow-tb.v` (a test that runs 2.3 s at 27 MHz and prints the transitions of `blink_out`).
The 20K files are `sim/04-blink-flow-20k.v` and `sim/04-blink-flow-20k.cst` (3 of the 4 steps of 8-25).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `top.v` and `blink.v`) | 0 warnings | 0 | Agrees |
| Blink period | 1.000 s, width of H 0.500 s | inverts every 0.5 s (1.000026 s, from rounding the half period of the test clock to 18.5185 ns) | Agrees |
| `led_n` | inverse of `blink_out` | inverted | Agrees |
| Synthesis cells (0.33) | DFFR 24, DFFRE 1, ALU 24, LUT1 12, LUT4 8, MUX2_LUT5/6/7 6, 3, 1, IBUF 2, OBUF 2 | same | Agrees |
| Synthesis cells (0.70+16) | with 0.69, LUT1 8, MUX2_LUT5 4, MUX2_LUT6 1, no MUX2_LUT7 (FFs and ALUs the same) | LUT1 8, LUT4 8, MUX2_LUT5 4, MUX2_LUT6 1, no MUX2_LUT7. FFs and ALUs the same | Agrees |
| nextpnr usage (`top.json` of 0.33) | LUT4 46, ALU 26, DFF 25, IOB 4 | same | Agrees |
| Maximum frequency (`top.json` of 0.33) | 150.31 MHz (PASS at 27 MHz) | 150.31 MHz | Agrees |
| nextpnr usage (`top.json` of 0.70+16) | (not stated) | LUT4 42, ALU 26, DFF 25, IOB 4 | Agrees (LUT4 46 → 42 with the version) |
| Maximum frequency (`top.json` of 0.70+16) | (not stated) | 170.97 MHz (PASS at 27 MHz) | Close (version difference. The placement seed also moves it by a few MHz) |
| Size of `top.fs` | 2,069,320 bytes | 2,069,320 bytes (same with both versions) | Agrees |
| 20K (`sim/04-blink-flow-20k.v` and `.cst`, 0.70+16) | (not stated) | place-and-route passed. LUT4 41, ALU 26, DFF 25, IOB 4, maximum frequency 295.07 MHz (PASS at 27 MHz), `blink_out` at `X39Y0/IOBA`, `.fs` 4,618,782 bytes | Passes (programming not run) |

Numbers not checked: programming and the AD3 measurement (they need the hardware).

## Sources

Original work.

- Commands (`--device` and `--vopt family` of nextpnr, `-d GW1N-9C` of gowin_pack): the Tang Nano 9K section of the [Apicula](https://github.com/YosysHQ/apicula) README
- Numbers of the clock (pin 52), button (pin 4) and LED (pin 10), and how to write the constraints: `led/src/9K_LED_project.cst` and `led/src/LED.v` of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
- Writing to SRAM or flash with openFPGALoader (`-f`): `--help` of [openFPGALoader](https://github.com/trabucayre/openFPGALoader)
