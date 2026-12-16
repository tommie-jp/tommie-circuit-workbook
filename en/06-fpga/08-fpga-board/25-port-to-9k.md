---
book: fpga
chapter: 8
id: 8-25
title: Changing boards — moving the 20K blinker to the 9K. The same Verilog, with only the device, the constraints file and the button polarity changed
tier: 100
source: 自作
board: BB
device: FPGA
ja: 355e817102fc490ce9381e3ad40a2d91e1cbb162
---

# 8-25 Changing boards — moving the 20K blinker to the 9K. The same Verilog, with only the device, the constraints file and the button polarity changed

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passed Verilator lint, the blinking and the reset were checked in a simulation on a PC,
> and synthesis, place-and-route and bitstream generation were run on a PC for both the 9K and the 20K. Programming and the LED blinking have not been checked.
> The "Values to check" are calculated values and tool estimates, not measured values.

The figures and procedures of this book are written for the Tang Nano 20K (8-2). The smaller model, the **Tang Nano 9K**, has 0.42 times the LUTs of the 20K, has PSRAM instead of SDRAM inside the package, and costs about 60 % as much (8-2).
When you move a circuit that ran on the 20K to the 9K, **the circuit itself (`blink.v`) does not change by a single line.** Only these three things change.

1. **The device name** — the name given to the four steps: synthesis, place-and-route, bitstream generation and programming
2. **The constraints file** — the pin numbers of the clock, the button and the LED
3. **The button polarity** — the 9K button gives 0 when pressed (the 20K gives 1 when pressed). The top level `top.v` absorbs it

The subject is the LED blinker of 8-4. Get 8-4 working on the 20K before reading this. Moving a circuit written for the 9K to the 20K changes the same three things the other way round.
Every folded "Building it with the Tang Nano 9K" section of the other exercises is the result of changing these three things.

There is no Analog Discovery 3 and no Logic figure (the `top` sends nothing to the header and is watched only with the board LED. The blink period is measured as in 8-4).
The wiring diagram shows the 9K plugged into a breadboard so that it can also run on batteries (Fig. 2).

## Differences between the 20K and the 9K

| Item | Tang Nano 20K | Tang Nano 9K |
| --- | --- | --- |
| FPGA | GW2AR-LV18QN88C8/I7 | GW1NR-LV9QN88PC6/I5 |
| LUT4, flip-flops | 20,736, 15,552 | 8,640, 6,480 |
| Block RAM | 828 kbit (46 blocks) | 468 kbit (26 blocks) |
| Memory inside the package | SDRAM 64 Mbit | PSRAM 64 Mbit |
| Clock (27 MHz) | pin 4 | **pin 52** |
| Board LEDs (6, lit by 0) | pins 15, 16, 17, 18, 19, 20 | **pins 10, 11, 13, 14, 15, 16** |
| Push buttons | pin 88 (S1), pin 87 (S2). 1 when pressed | **pin 4 (S1), pin 3 (S2). 0 when pressed** |
| USB serial (FPGA → PC, PC → FPGA) | pin 69, pin 70 | pin 17, pin 18 |
| Header pin voltage | all 3.3 V (BANK0, 1, 3, 5, 6 in the pinout diagram) | 3.3 V. **But BANK3 (IO79–IO86 and others) is 1.8 V** |
| Programmer chip | BL616 | BL702 |

- **The same number has a different role.** Pin 4 is the clock on the 20K and a button on the 9K. Pins 15 and 16 are LEDs on both, but different ones in the row. With the 20K constraints file as it is, place-and-route passes but the circuit does not work
- The 9K button gives 0 when pressed (taken the same way as in the 9K section of 8-4). The 20K button polarity was read from the Sipeed example, which takes it with `PULL_MODE=DOWN` and uses `~I_rst` as the reset (active at 0). No sentence in the Sipeed documents saying "1 when pressed" has been found
- **On old versions of the 9K, the printed S1 and S2 may be swapped.** The revision table of the Sipeed schematic says "2022/10/23 Fixed the silkscreen of S1 and S2". If pressing S1 does nothing, try S2
- The right-hand header row of the 9K (`IO79`–`IO86`) is 1.8 V. Do not move pins that drove 3.3 V circuits on the 20K to these 8 (0-3)
- On neither board do you put 5 V on a pin (0-3)
- When you pick free pins while moving a 9K circuit to the 20K, leave out 7 pins of the 20K. IO75 (position 03) is the BL616's boot select (BOOT), and IO86 (position 28) and 38 (IO76) also go to the BL616. IO85 (position 04) and 37 (IO80) also go to the TF card, and IO52 (position 21) and 22 (IO53) to the HDMI EDID lines (pulled up on the board) (8-2). IO26 (position 11) goes to GND through 5.1 kΩ on the board, so do not pick it for a pull-up input (8-2)

## Verilog

`blink.v` is the one from 2-7 as it is (not copied here). The top level `top.v` of the 20K fed the button straight into `rst`.

```verilog
// Top level for the Tang Nano 20K (before the move). Uses the blink of 2-7 as is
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

The `top.v` of the 9K takes the button as `rst_n` (0 when pressed) and inverts it (`~rst_n`) before feeding it to `rst` of `blink`. `blink` is instantiated as before.

```verilog
// Top level for the Tang Nano 9K. Uses the blink of 2-7 as is. Only the button polarity and the pin numbers differ from the 20K top.v
module top (
    input  clk,        // pin 52. The board's 27 MHz
    input  rst_n,      // pin 4. Board push button S1 (0 when pressed)
    output led_n       // pin 10. Board LED (lit by 0)
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(~rst_n), .led(led));

    assign led_n = ~led;
endmodule
```

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/25-port-to-9k.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The 9K top. The button gives 0 when pressed, so it goes through a NOT before rst

rectangle "pin 52\n27 MHz oscillator" as CLK
rectangle "pin 4\npush button S1 (0 when pressed)" as BTN
rectangle "NOT" as INV #E6F4EA
rectangle "blink\nCLK_HZ = 27 000 000\nBLINK_HZ = 1" as B #FFF8E1
rectangle "pin 10\nboard LED (lit by 0)" as LED

CLK --> B : clk
BTN --> INV : rst_n
INV --> B : rst
B --> LED : led inverted (led_n)
@enduml
```

</details>

The constraints files. First the 20K (before the move), then the 9K.

```text
# 20K top.cst (before the move)
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "led_n" 15;
IO_PORT "led_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

```text
# 9K top.cst
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "led_n" 10;
IO_PORT "led_n" PULL_MODE=UP DRIVE=8;
```

- The 9K button uses `PULL_MODE=UP`. While it is not pressed, a resistor inside the FPGA holds the pin at 1. With the 20K's `PULL_MODE=DOWN` it stays at 0 = reset even when not pressed
- The `rst_n` and `led_n` lines of the 9K are written the same way as in the 9K section of 8-4 (no `IO_TYPE`)
- lint (`verilator --lint-only -Wall -Wno-DECLFILENAME top.v blink.v`) gives 0 warnings for both the 9K and the 20K

## The four steps

Side by side with the four steps of 8-4. Only the device name changes; the number of steps and the tools are the same.

| Step | 20K (8-4) | 9K |
| --- | --- | --- |
| 1. Synthesis | `synth_gowin -family gw2a -top top` | `synth_gowin -top top` |
| 2. Place-and-route | `--device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C` | `--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C` |
| 3. Bitstream | `gowin_pack -d GW2A-18C` | `gowin_pack -d GW1N-9C` |
| 4. Programming | `openFPGALoader -b tangnano20k` | `openFPGALoader -b tangnano9k` |

```bash
# bash on WSL2
yosys -p "read_verilog top.v blink.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

- Without `-family`, `synth_gowin` synthesizes with the cell table of the 9K family (GW1N). Remove the `-family gw2a` that was written for the 20K
- Programming (line 4) has **not been run**. It was checked that `openFPGALoader --list-boards` has `tangnano9k` (v1.1.1)

Place-and-route output (nextpnr-himbaechel 0.11.1-179, synthesis with Yosys 0.70+16).

```text
Info:                   IOB:       3/     71     4%
Info:                  LUT4:      41/   8640     0%
Info:                   ALU:      26/   6480     0%
Info:                   DFF:      25/   6480     0%
Info:                 BSRAM:       0/     26     0%
Info: Max frequency for clock 'u.clk': 147.41 MHz (PASS at 27.00 MHz)
```

## Wiring diagram

The two header rows of the 9K are 9 pitches apart, so plug it into rows b and i (Fig. 4 of 8-3). The board is 24 columns long, so use a full (63-column) breadboard, plug it in from column 10, and put the batteries and the diode in columns 1–9 on the left.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/25-port-to-9k.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Tang Nano 9K in rows b and i, also runs on batteries
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Battery 4.5V (3×AA)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - -t32 -- a32 black
```

</details>

- The battery wiring is the same as Fig. 4 of 8-3 (D<sub>1</sub> blocks reverse current when USB and the batteries are connected at the same time. Whether it runs when fed into `5V` has not been checked).
  `5V` is position 31 (column 27) and `GND` is position 26 (column 32), in different places from the 20K
- If the rails of your breadboard are split in the middle, bridge the gap in the upper − rail with a wire
- This exercise watches only the board LED, so nothing is connected to the header signal pins. Programming needs the USB-C cable

| Part | Value / type | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | FPGA board. Programmed over USB-C. Powered by USB-C or the batteries |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | 3 | 2 for battery + and 1 for GND |
| — | USB-C cable (one that carries data) | 1 | PC to board |
| BAT | 3 AA cells and a battery box (4.5 V) | 1 | Power for running away from the PC. Its leads plug into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries |

## Values to check

Calculated values and tool estimates, not measured on hardware. The left column is the 20K before the move (the same tool versions).

| Item | 20K (before the move) | 9K |
| --- | --- | --- |
| Blink period | 1.000 s (calculated) | 1.000 s (`blink` and 27 MHz are the same) |
| While button S1 is held | The LED stays off (`rst` = 1 gives `led` = 0) | Same (the polarity is matched in `top.v`) |
| Synthesized cells (FF, ALU) | DFFR 24, DFFRE 1, ALU 24 | Same |
| Used (nextpnr) | LUT4 40, ALU 26, DFF 25, IOB 3 | LUT4 41, ALU 26, DFF 25, IOB 3 |
| Capacity (denominator) | LUT4 20,736, DFF 15,552, IOB 66 | LUT4 8,640, DFF 6,480, IOB 71 |
| Maximum clock frequency (estimate) | 301.02 MHz | 147.41 MHz |
| Size of `top.fs` | 4,618,824 bytes | 2,069,362 bytes |

- **The circuit is the same, so the FF and ALU counts are the same.** The one extra LUT4 is the NOT that inverts the button on the 9K
- **The estimated maximum frequency of the 9K is about half that of the 20K.** The speed grade at the end of the part number differs (C8/I7 for the 20K, C6/I5 for the 9K). The same Verilog runs at different speeds on different FPGAs. Both are well above 27 MHz
- **The `.fs` is 0.45 times as large.** The `.fs` writes every setting of the FPGA, so its size is set by the size of the device, not by the circuit (8-4)

Once programmed, the board LED (the one on pin 10) blinks once a second and stays off while S1 is held.

## Verification by simulation

With Icarus Verilog 14.0, Verilator 5.053, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29), the two `top.v` files of the text and the `blink.v` of 2-7 were run (2026-12-15).
The files are `sim/25-port-to-9k.v`, `sim/25-port-to-9k.cst` and `sim/25-port-to-9k-tb.v` for the 9K, and `sim/25-port-to-9k-20k.v`, `sim/25-port-to-9k-20k.cst` and `sim/25-port-to-9k-20k-tb.v` for the 20K
(a test that runs 3.2 s at 27 MHz and holds the button for 0.3 s from 1.7 s). `blink.v` is `sim/04-blink-flow-blink.v`.

| Item | Number in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 0 warnings | 0 for both the 9K and the 20K | Matched |
| Blink period (9K) | 1.000 s | `led_n` toggles every 0.5 s (1.000026 s, from rounding the half period of the test clock) | Matched |
| While the button is held (9K) | The LED stays off | `led_n` = 1 (off) at 1.7 s, and it lights 0.5 s after release at 2.0 s | Matched |
| Synthesized cells (9K) | DFFR 24, DFFRE 1, ALU 24 | Same (plus LUT1 6, LUT2 1, LUT4 8, MUX2_LUT5 3, IBUF 2, OBUF 1) | Matched |
| nextpnr usage (9K) | LUT4 41, ALU 26, DFF 25, IOB 3, BSRAM 0 | Same | Matched |
| Maximum frequency (9K) | 147.41 MHz (PASS at 27 MHz) | 147.41 MHz (moves with each placement) | Matched |
| `gowin_pack` (9K) | 2,069,362 bytes | 2,069,362 bytes | Matched |
| 20K usage, frequency, `.fs` | LUT4 40, IOB 3, 301.02 MHz, 4,618,824 bytes | Same | Matched |

Not checked: programming, the LED blinking, the button polarity (hardware needed). If the button polarity is reversed on hardware, remove the NOT from `top.v` (add one on the 20K).

## Sources

Original work. `blink` is the original in 2-7.

- 20K specifications (FPGA part number, LUT and flip-flop counts, block RAM, SDRAM, BL616, LEDs lit by 0): Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 9K specifications (FPGA part number, LUT and flip-flop counts, PSRAM, BL702, the 1.8 V bank): Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- Pin numbers and how to write the constraints: in Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example),
  `led/blink_leds/src/blink_leds.cst` (clock, LED), `hdmi/src/hdmi.cst` and `hdmi/src/video_top.v` (button, `PULL_MODE=DOWN`, `~I_rst`), `uart/src/top.cst` (USB serial). The 9K pin numbers are from the 9K section of 8-4 and the table of 8-2
- The 9K button connections (S1 = pin 4, S2 = pin 3) and the record of the silkscreen fix: pages 1 and 2 of the [Sipeed schematic of the Tang Nano 9K (3674)](https://dl.sipeed.com/fileList/TANG/Nano%209K/2_Schematic/Tang_nano_9K_3674_schematics.pdf). The net names (such as `PIN3_IOT2A_BUTTON_S1_1V8`) keep the old labels, so S1 and S2 look swapped there. A report of the same connections on a current board: [nanopynq issue #59](https://github.com/fabricgate/nanopynq/issues/59)
- Header bank voltages: the legends of the pinout diagrams on the two pages above
- 20K IO75 (position 03) going to the BL616's GPIO_2 (`BL616_BOOT`), IO86 (position 28) and 38 (IO76) also going to the BL616, IO85 (position 04) and 37 (IO80) going to the TF card, and IO52 (position 21) and 22 (IO53) going to the HDMI EDID lines: [Sipeed's Tang Nano 20K schematic (v3921)](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic)
- Commands (`-family gw2a`, `--device`, `--vopt family=…`, `gowin_pack -d …`): `examples/Makefile` in [Apicula](https://github.com/YosysHQ/apicula)
- Board names for programming (`tangnano9k`, `tangnano20k`): `doc/boards.yml` in [openFPGALoader](https://github.com/trabucayre/openFPGALoader)
