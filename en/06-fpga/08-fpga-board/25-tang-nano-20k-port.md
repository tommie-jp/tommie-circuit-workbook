---
book: fpga
chapter: 8
id: 8-25
title: Moving to the Tang Nano 20K — the same Verilog, with only the device, the constraints file and the button polarity changed
tier: 100
source: 自作
board: BB
device: FPGA
ja: 85ba119509deacf6561f0a198eee8ec91dc129d3
---

# 8-25 Moving to the Tang Nano 20K — the same Verilog, with only the device, the constraints file and the button polarity changed

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passed Verilator lint, the blinking and the reset were checked in a simulation on a PC,
> and synthesis, place-and-route and bitstream generation were run on a PC. Programming and the LED blinking have not been checked.
> The "Values to check" are calculated values and tool estimates, not measured values.

The figures and procedures of this book are written for the Tang Nano 9K. The larger model, the **Tang Nano 20K**, has 2.4 times the LUTs and has SDRAM inside the package (8-2).
When you move a circuit that ran on the 9K to the 20K, **the circuit itself (`blink.v`) does not change by a single line.** Only these three things change.

1. **The device name** — the name given to the four steps: synthesis, place-and-route, bitstream generation and programming
2. **The constraints file** — the pin numbers of the clock, the button and the LED
3. **The button polarity** — the 20K button gives 1 when pressed (the 9K gives 0 when pressed). The top level `top.v` absorbs it

The subject is the LED blinker of 8-4. Get 8-4 working on the 9K before reading this.

There is no Analog Discovery 3 and no Logic figure (the 20K `top` sends nothing to the header and is watched only with the board LED. The blink period is measured as in 8-4).
The wiring diagram shows the 20K plugged into a breadboard so that it can also run on batteries (Fig. 2).

## Differences between the 9K and the 20K

| Item | Tang Nano 9K | Tang Nano 20K |
| --- | --- | --- |
| FPGA | GW1NR-LV9QN88PC6/I5 | GW2AR-LV18QN88C8/I7 |
| LUT4, flip-flops | 8,640, 6,480 | 20,736, 15,552 |
| Block RAM | 468 kbit | 828 kbit (46 blocks) |
| Memory inside the package | PSRAM 64 Mbit | SDRAM 64 Mbit |
| Clock (27 MHz) | pin 52 | **pin 4** |
| Board LEDs (6, lit by 0) | pins 10, 11, 13, 14, 15, 16 | **pins 15, 16, 17, 18, 19, 20** |
| Push buttons | pin 4 (S1), pin 3 (S2). **0 when pressed** | pin 88 (S1), pin 87 (S2). **1 when pressed** |
| USB serial (FPGA → PC, PC → FPGA) | pin 17, pin 18 | pin 69, pin 70 |
| Header pin voltage | 3.3 V. But BANK3 (IO79–IO86 and others) is 1.8 V | **all 3.3 V** (BANK0, 1, 3, 5, 6 in the pinout diagram) |
| Programmer chip | BL702 | BL616 |

- **The same number has a different role.** Pin 4 is a button on the 9K and the clock on the 20K. Pins 15 and 16 are LEDs on both, but different ones in the row. With the 9K constraints file as it is, place-and-route passes but the circuit does not work
- The 20K button polarity was read from the Sipeed example, which takes it with `PULL_MODE=DOWN` and uses `~I_rst` as the reset (active at 0). No sentence in the Sipeed documents saying "1 when pressed" has been found
- On neither board do you put 5 V on a pin (0-3)
- Of the 20K's header pins, pin 3 (IO75) is the BL616's boot select (BOOT), and pins 28 (IO86) and 38 (IO76) also go to the BL616, so this book does not use them (8-2). Pins 4 (IO85) and 37 (IO80) also go to the TF card, and pins 21 (IO52) and 22 (IO53) to the HDMI EDID lines (pulled up on the board), so these are not used either. When you pick free pins while moving a 9K circuit, leave these 7 out

## Verilog

`blink.v` is the one from 2-7 as it is (not copied here). The top level `top.v` is the one from 8-4 with the button inversion (`~rst_n`) removed.

```verilog
// Top level for the Tang Nano 20K. Uses the blink of 2-7 as is. Only the button polarity differs from 8-4 (9K)
module top (
    input  clk,        // pin 4. The board's 27 MHz
    input  rst,        // pin 88. Board push button S1 (1 when pressed)
    output led_n       // pin 15. Board LED (lit by 0)
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(rst), .led(led));

    assign led_n = ~led;
endmodule
```

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/25-tang-nano-20k-port.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The 20K top. The button gives 1 when pressed, so it goes to rst without a NOT

rectangle "pin 4\n27 MHz oscillator" as CLK
rectangle "pin 88\npush button S1 (1 when pressed)" as BTN
rectangle "blink\nCLK_HZ = 27 000 000\nBLINK_HZ = 1" as B #FFF8E1
rectangle "pin 15\nboard LED (lit by 0)" as LED

CLK --> B : clk
BTN --> B : rst
B --> LED : led inverted (led_n)
@enduml
```

</details>

The constraints file `top.cst`.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "led_n" 15;
IO_PORT "led_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

- Set the button to `PULL_MODE=DOWN`. While it is not pressed, a resistor inside the FPGA pulls the pin to 0 (as in the Sipeed example). With the 9K setting `PULL_MODE=UP`, the pin stays at 1 = reset even when the button is not pressed
- Lint (`verilator --lint-only -Wall top.v blink.v`) gives 0 warnings

## The four steps

Side by side with the four steps of 8-4. Only the device name changes. The number of steps and the tools are the same.

| Step | 9K (8-4) | 20K |
| --- | --- | --- |
| 1. Synthesis | `synth_gowin -top top` | `synth_gowin -family gw2a -top top` |
| 2. Place-and-route | `--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C` | `--device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C` |
| 3. Bitstream | `gowin_pack -d GW1N-9C` | `gowin_pack -d GW2A-18C` |
| 4. Programming | `openFPGALoader -b tangnano9k` | `openFPGALoader -b tangnano20k` |

```bash
# bash on WSL2
yosys -p "read_verilog top.v blink.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

- `-family gw2a` makes synthesis use the cell table of the GW2A family. Without it, synthesis uses the table of the 9K family (GW1N)
- Programming (line 4) has **not been run**. `tangnano20k` was confirmed to be in `openFPGALoader --list-boards`.
  The Sipeed page says to update the firmware of the board's programmer chip if programming fails

Place-and-route output (nextpnr-himbaechel 0.11.1-63, synthesis with Yosys 0.70+16).

```text
Info:                   IOB:       3/    384     0%
Info:                  LUT4:      40/  20736     0%
Info:                   ALU:      26/  15552     0%
Info:                   DFF:      25/  15552     0%
Info:                 BSRAM:       0/     46     0%
Info: Max frequency for clock 'u.clk': 303.49 MHz (PASS at 27.00 MHz)
```

## Wiring diagram

The two header rows of the 20K are 8 pitches apart, so plug it into rows b and h (Fig. 2 of 8-3). Plug it in from column 10 and leave columns 1–9 on the left for the batteries and the diode.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/25-tang-nano-20k-port.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Tang Nano 20K in rows b and h, also runs on batteries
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
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- The battery wiring is the same as Fig. 2 of 8-3 (D<sub>1</sub> blocks reverse current when USB and the batteries are connected at the same time. Whether the board runs when powered from `5V` has not been verified).
  `5V` is pin 40 (column 10) and `GND` is pin 39 (column 11), in different places from the 9K
- This exercise watches only the board LED, so nothing connects to the header signal pins. Programming needs a USB-C cable

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Programmed over USB-C. Powered from USB-C or the batteries |
| — | Breadboard (half, 30 columns) | 1 | |
| — | Jumper wire | 5 | 3 for battery + and 2 for GND |
| — | USB-C cable (one that carries data) | 1 | between the PC and the board |
| BAT | 3 AA batteries and a battery holder (4.5 V) | 1 | power supply when running away from the PC. Its leads plug into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | stops the 5 V of USB from flowing into the batteries |

## Values to check

Calculated values and tool estimates. Not measured on hardware. The right column is the 9K value from 8-4 (same tool versions).

| Item | 20K | 9K (8-4) |
| --- | --- | --- |
| Blink period | 1.000 s (calculated. `blink` and 27 MHz are the same) | 1.000 s |
| While button S1 is pressed | the LED stays off (`rst` = 1 gives `led` = 0) | same (the polarity is matched in `top.v`) |
| Synthesized cells (flip-flops, ALU) | DFFR 24, DFFRE 1, ALU 24 | same |
| Resources used (nextpnr) | LUT4 40, ALU 26, DFF 25, IOB 3 | LUT4 42, ALU 26, DFF 25, IOB 4 |
| Device capacity (denominator) | LUT4 20,736, DFF 15,552, IOB 384 | LUT4 8,640, DFF 6,480, IOB 276 |
| Maximum clock frequency (estimate) | 303.49 MHz | 170.97 MHz |
| Size of `top.fs` | 4,618,782 bytes | 2,069,320 bytes |

- **The circuit is the same, so the flip-flop and ALU counts are the same.** One IOB fewer, because the 20K `top` has no `blink_out` going to the breadboard
- **The maximum-frequency estimate is 1.8 times higher on the 20K.** The speed grade at the end of the part number differs (C6/I5 on the 9K, C8/I7 on the 20K). The same Verilog runs at a different speed depending on the FPGA it is placed on
- **The `.fs` is 2.2 times larger.** The `.fs` holds every setting of the FPGA, so its size is set by the device capacity, not by the circuit (8-4)

After programming, the board LED (the one on pin 15) blinks once a second and stays off while S1 is pressed.

## Verification by simulation

`top.v` from the text and `blink.v` from 2-7 were run with Icarus Verilog 12.0, Verilator 5.042, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3).
The files are `sim/25-tang-nano-20k-port-top.v`, `sim/25-tang-nano-20k-port.cst` and `sim/25-tang-nano-20k-port-tb.v`
(a test that runs 3.2 s at 27 MHz and holds `rst` at 1 for 0.3 s from 1.7 s). `blink.v` is `sim/04-blink-flow-blink.v`.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Lint (`-Wall`) | 0 warnings | 0 | Agrees |
| Blink period | 1.000 s | `led_n` toggles every 0.5 s (1.000026 s, from rounding the half period of the test clock) | Agrees |
| While the button is pressed | the LED stays off | `led_n` = 1 (off) at 1.7 s, and it lights 0.5 s after release at 2.0 s | Agrees |
| Synthesized cells | DFFR 24, DFFRE 1, ALU 24 | same (plus LUT1 5, LUT2 1, LUT4 8, MUX2_LUT5 3, IBUF 2, OBUF 1) | Agrees |
| nextpnr resources used | LUT4 40, ALU 26, DFF 25, IOB 3, BSRAM 0 | same | Agrees |
| Maximum frequency | 303.49 MHz (PASS at 27 MHz) | 303.49 MHz (changes with each placement) | Agrees |
| `gowin_pack` | 4,618,782 bytes | 4,618,782 bytes | Agrees |
| openFPGALoader board list | has `tangnano20k` | has the line `tangnano20k ft2232` (v1.1.1) | Agrees |

What has not been checked: programming, the LED blinking and the button polarity (they need hardware). If the button polarity turns out reversed on hardware, add one NOT to `top.v`.

## Sources

Original work. `blink` is the original in 2-7.

- 20K specifications (FPGA part number, LUT and flip-flop counts, block RAM, SDRAM, BL616, LEDs lit by 0): Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- Pin numbers and how to write the constraints: in Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example),
  `led/blink_leds/src/blink_leds.cst` (clock, LED), `hdmi/src/hdmi.cst` and `hdmi/src/video_top.v` (button, `PULL_MODE=DOWN`, `~I_rst`), `uart/src/top.cst` (USB serial)
- Header bank voltages: the legend of the pinout diagram (`tang_nano_20k_pinlabel.png`) on the page above
- Header pin 3 (IO75) going to the BL616's GPIO_2 (`BL616_BOOT`: 10 kΩ to GND, pulled to 3.3 V through 10 kΩ by the UPDATE button), and pins 28 (IO86) and 38 (IO76) also going to the BL616: [Sipeed's Tang Nano 20K schematic (v3921)](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic)
- Pins 4 (IO85) and 37 (IO80) of the 20K going to D1 and D2 of the TF card slot (`PIN85_SDIO_D1` and so on), and pins 21 (IO52) and 22 (IO53) going to the HDMI EDID lines (`PIN52_EDID_DAT`, `PIN53_EDID_CLK`, pulled up on the board): the same schematic
- Commands (`-family gw2a`, `--device`, `--vopt family=GW2A-18C`, `gowin_pack -d GW2A-18C`): `examples/Makefile` in [Apicula](https://github.com/YosysHQ/apicula)
- Board name for programming (`tangnano20k`): `doc/boards.yml` in [openFPGALoader](https://github.com/trabucayre/openFPGALoader)
