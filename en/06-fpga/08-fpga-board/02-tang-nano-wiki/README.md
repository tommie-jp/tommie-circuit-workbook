---
title: "Side note: a guide to the Sipeed wiki — what is on the Tang Nano 20K and 9K, and checking the power pins"
ja: e1d50d3d978210677ae9cac355a1624446bd852e
---

# Side note: a guide to the Sipeed wiki — what is on the Tang Nano 20K and 9K, and checking the power pins

A side note to [8-2 Recommended FPGA boards](../02-recommended-boards.md). It is not an exercise, so it does not appear in the contents or the progress table.

The primary source on the Tang Nano is the Sipeed wiki, which exists only in English and Chinese (checked on 2026-12-15).
This page rewrites what the following three pages say in the words and figures of this book. It is not a translation, so see the original pages for the details.

| Original page | What it covers |
| --- | --- |
| [Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) | specifications, pinout diagram, documents such as the schematic, troubleshooting |
| [Tang Nano 20K Unbox](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html) | factory behavior, the terminal of the programmer chip (BL616), steps to turn it into a game console |
| [Tang Nano 9K](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) | specifications, pinout diagram, getting started, cautions for use |

> [!WARNING]
> **The measurements of Fig. 3 to Fig. 6 have not been done on hardware.** The voltages are values from the documents and rough guides.

## 1. What is on the Tang Nano 20K

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/02-tang-nano-wiki/plantuml/README-1.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 What is on the Tang Nano 20K, and the FPGA pins it connects to

rectangle "USB-C" as USB
rectangle "BL616\nprogrammer and USB serial" as BL #E8F0FE
rectangle "MS5351\n3 clocks" as MS #E8F0FE
rectangle "27 MHz oscillator" as X #E8F0FE
rectangle "Buttons S1, S2" as KEY #E8F0FE
rectangle "FPGA GW2AR-18\n(64 Mbit SDRAM inside)" as F #FFF8E1
rectangle "6 LEDs" as LED #E6F4EA
rectangle "RGB LED (WS2812)" as RGB #E6F4EA
rectangle "Audio amplifier (MAX98357A)" as AMP #E6F4EA
rectangle "HDMI connector" as HDMI #E6F4EA
rectangle "40-pin RGB LCD connector" as LCD #E6F4EA
rectangle "TF card slot" as TF #E6F4EA
rectangle "64 Mbit flash" as FL #E6F4EA

USB --> BL
BL --> F : JTAG, UART (pins 69, 70)
BL --> MS : sets the frequency
MS --> F : pins 10, 11, 13
X --> F : pin 4
KEY --> F : pins 88, 87
F --> LED : pins 15–20
F --> RGB : pin 79
F --> AMP : pins 51, 54, 55, 56
F --> HDMI
F --> LCD
F --> TF
F --> FL
@enduml
```

</details>

| Item | Role and cautions | Exercises that use it |
| --- | --- | --- |
| BL616 | programming the FPGA from USB (JTAG), and USB serial. It also sets the frequencies of the MS5351 | 8-3, 8-26 |
| 64 Mbit flash | holds a design that stays after the power is switched off | 8-12, 15-6 |
| 64 Mbit SDRAM | inside the package of the FPGA | 15-3 |
| MS5351 | makes 3 clocks separate from the crystal. The frequency can be changed without reprogramming the FPGA | 15-9 |
| 6 LEDs, 2 buttons | the LEDs light on 0. The buttons read 1 when pressed (8-2) | 8-3, 8-4 |
| RGB LED (WS2812) | the color is sent over 1 wire | 15-1 |
| Audio amplifier (MAX98357A) | receives I2S and drives a speaker from the 2 pads in the middle of the board | 15-10 |
| HDMI, RGB LCD, TF card | many of the connector lines are shared with header pins (section 3 below) | 8-19, 15-5, 15-7 |

The LUT and block RAM counts are in the tables of 8-2 and 8-25. The board measures 22.55 × 54.04 mm.

## 2. What is on the Tang Nano 9K

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/02-tang-nano-wiki/plantuml/README-2.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 2 What is on the Tang Nano 9K, and the FPGA pins it connects to

rectangle "USB-C" as USB
rectangle "BL702\nprogrammer and USB serial" as BL #E8F0FE
rectangle "27 MHz oscillator" as X #E8F0FE
rectangle "Buttons S1, S2" as KEY #E8F0FE
rectangle "FPGA GW1NR-9\n(64 Mbit PSRAM inside)" as F #FFF8E1
rectangle "6 LEDs" as LED #E6F4EA
rectangle "HDMI connector" as HDMI #E6F4EA
rectangle "40-pin RGB LCD connector" as LCD #E6F4EA
rectangle "SPI LCD connector" as SLCD #E6F4EA
rectangle "TF card slot" as TF #E6F4EA
rectangle "32 Mbit flash" as FL #E6F4EA

USB --> BL
BL --> F : JTAG, UART (pins 17, 18)
X --> F : pin 52
KEY --> F : pins 4, 3
F --> LED : pins 10, 11, 13–16
F --> HDMI : pins 68–75
F --> LCD
F --> SLCD : pins 48, 49, 76, 77
F --> TF : pins 36–39
F --> FL
@enduml
```

</details>

There are 4 main differences from the 20K.

- It has no MS5351, WS2812 or audio amplifier
- It has a connector for an SPI LCD
- The memory in the package is PSRAM, not SDRAM (15-2)
- The buttons are the other way round and read 0 when pressed. S1 is pin 4 and S2 is pin 3 (on old versions the printing may be swapped; 8-25)

The wiki gives 3 uses for the 9K: trying Verilog circuits, carrying a CPU such as a RISC-V and using it as a microcontroller, and doing both on one board.
This book covers the first in Chapter 8 and the second in Chapter 11.

## 3. What to know before you connect anything

These are the cautions of the wiki, rearranged to fit the exercises of this book.

| What to do | Why |
| --- | --- |
| Do not apply more than the pin voltage. Every header pin of the 20K is 3.3 V. **IO79–IO86 of the 9K are 1.8 V** | more than that destroys the board (0-3) |
| Before touching the board, touch metal to discharge the static electricity of your body | static electricity destroys parts |
| Keep water and metal off the board while it is running | they short the pads of the parts |
| Match the pin 1 marks of the flat LCD cable and push it straight in, all the way | if it is shifted, it connects to the neighboring pins |
| Do not use the pins with a JTAG, MODE or DONE role as ordinary inputs and outputs | these pins are used for programming and startup |
| **Do not use IO68–IO75 of the 9K if other pins are free** | they share the HDMI lines and sometimes do not work as expected |

In the schematic shown on the wiki, IO68–IO75 of the 9K go through a 100 nF capacitor to a line pulled up to 3.3 V by a 49.9 Ω resistor.
Because of the capacitor, the pins can still output a steady 0 or 1, but at each edge it is the same as having a load of about 50 Ω connected (read from the schematic, not measured).

The header pins to avoid on the 20K (FPGA pin numbers 52, 53, 75, 76, 80, 85, 86) are in 8-2.

## 4. Measuring the power pins with the AD3

Before connecting parts, measure whether the power pins of the header have the voltages you expect. Nothing has to be programmed into the FPGA; the factory state will do.
If you have miscounted by one column, you find out here.

Power comes in through USB-C. USB brings in the 5 V that is the default of this book, and the board makes 3.3 V from it.
Only DC values are read, so there is no oscilloscope figure.

### Schematic and wiring diagram for the 20K

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/02-tang-nano-wiki/circuit/README-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 AD3 Scope measures 5V and 3V3 of the Tang Nano 20K
parts:
  U1: tang-nano-20k 8,6
  AD:
    type: device
    at: 13,4.25
    label: AD3 Scope
    pins: ["1+", GND, "1-", "2-", "2+"]
  G1: ground 10,4.9
wires:
  - U1.5V -- AD.1+
  - U1.GND39 -- 10,4
  - 10,4 -- 11.5,4
  - 11.5,4 -- AD.GND
  - 10,4 -- 10,4.9
  - 11.5,4 -- 11.5,4.25
  - 11.5,4.25 -- AD.1-
  - AD.2- -| 11.5,4.25
  - AD.2+ -| 11,7.5
  - U1.3V3_25 -- 11,7.5
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/02-tang-nano-wiki/breadboard/README-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 20K 5V and 3V3 (columns 10, 25), USB power
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  AD:
    type: device
    at: top
    label: AD3 Scope
    pins: ["1+", GND, "1-", "2-", "2+"]
wires:
  - AD.1+ -- a10 orange
  - a11 -- -t11 black
  - AD.GND -- -t13 black
  - AD.1- -- -t15 black
  - AD.2- -- -t17 black
  - AD.2+ -- a25 blue
```

</details>

### Schematic and wiring diagram for the 9K

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/02-tang-nano-wiki/circuit/README-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 5 AD3 Scope measures 5V and 3V3 of the Tang Nano 9K
parts:
  U1: tang-nano-9k 8,6
  AD:
    type: device
    at: 13,8
    label: AD3 Scope
    pins: ["1+", GND, "1-", "2-", "2+"]
  G1: ground 10.5,8.1
wires:
  - U1.5V -- AD.1+
  - U1.GND -| 10,7.75
  - 10,7.75 -- 10.5,7.75
  - 10.5,7.75 -- 11.5,7.75
  - 11.5,7.75 -- AD.GND
  - 10.5,7.75 -- 10.5,8.1
  - 11.5,7.75 -- 11.5,8
  - 11.5,8 -- AD.1-
  - AD.2- -| 11.5,8
  - AD.2+ -| 11,9
  - U1.3V3 -- 11,9
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/02-tang-nano-wiki/breadboard/README-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 6 9K 5V and 3V3 (columns 21, 27), USB power
board: half
parts:
  U1: tang-nano-9k @ b4
  W1:
    type: usb-cable
    from: U1.USB
  AD:
    type: device
    at: top
    label: AD3 Scope
    pins: ["1+", GND, "1-", "2-", "2+"]
wires:
  - AD.1+ -- a21 orange
  - a26 -- -t26 black
  - AD.GND -- -t23 black
  - AD.1- -- -t24 black
  - AD.2- -- -t25 black
  - AD.2+ -- a27 blue
```

</details>

### Parts and connections

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Tang Nano 20K or 9K | 1 | The board being measured |
| — | Breadboard (half, 30 columns) | 1 | Insert the 20K from `b10` or the 9K from `b4`, across the gap |
| — | Jumper wire | 1 | GND to the upper − rail |
| W1 | USB-C cable | 1 | Power from the PC. The PC is left out of the figures |
| AD | Analog Discovery 3 | 1 | Reads DC on the 2 channels of Scope |

- Orange is `5V`, blue is `3V3` and black is GND. These wires are for measuring, so red is not used even for `5V` and `3V3`
- **Make the connections with USB unplugged, check them, and only then plug USB in.** If the wire of the `5V` pin touches the next hole, it can destroy the board
- Next to `5V` on the 20K (column 11) is GND. Next to `3V3` on the 9K (column 26) is GND too. A wire end that touches the next hole makes a short circuit, so check the column number again before inserting it

### Instrument settings

| Item | Value |
| --- | --- |
| Instrument | Voltmeter of WaveForms (read the DC row) |
| Channel 1 | 1+ = `5V`, 1− = GND |
| Channel 2 | 2+ = `3V3`, 2− = GND |

### Values to check

The ( ) after a hole is the place on the pinout diagram of the wiki. 70, 48 and 72 are FPGA pin numbers,
not the numbers beside the pin names in Fig. 4 and Fig. 6 (the header positions: 01–40 in Fig. 4, 01–48 in Fig. 6). The header positions are not printed on the board.

| Pin | Hole on the 20K | Hole on the 9K | Value | Basis |
| --- | --- | --- | --- | --- |
| `5V` | a10 (the end on the USB-C side. GND is next to it) | a21 (between 70 and 48) | about 5 V | the 5 V of USB. It drops a little in the port and the cable |
| `3V3` | a25 (between GND and 72) | a27 (the end on the HDMI side. GND is next to it) | about 3.3 V | made by the power supply on the board |

- If both are 0 V, look at the cable and the USB port. If only `5V` is there and `3V3` is not, unplug USB at once
- If the values are swapped, the board is in the wrong column or the wrong way round

## 5. What you can try on a 20K as it comes from the factory

The 20K comes with an SoC called LiteX (a CPU and the circuits around it) already programmed. When you switch it on, the LEDs light in turn, and opening the serial port at 115 200 bps gives a terminal.
The steps and the output on hardware are in steps 1 and 3 of [8-3](../03-tang-nano-20k-first-test.md), and the memory test is in [the side note of 8-3](../03-litex-bios/README.md).

The wiki introduces one more terminal. It belongs not to the FPGA but to **the programmer chip, the BL616**. Getting into it was checked on a 20K at hand (2026-12-15).

1. With the same serial port open, type `Ctrl+x`, `Ctrl+c` and Enter in that order (in the VS Code Serial Monitor, send them in hexadecimal; see [the side note of 15-9](../../15-tang-nano/09-ms5351-clock/README.md))
2. Type a command. Type part of it and the terminal completes the rest

| Command | What it does |
| --- | --- |
| `pll_clk` | shows and changes the clocks of the MS5351. How to use it is in [15-9](../../15-tang-nano/09-ms5351-clock.md) |
| `choose uart` | connects the BL616 and the FPGA by UART. This is the initial state, and it is also what you type to return to the FPGA's terminal |
| `choose spi` | connects the BL616 and the FPGA by SPI. The BL616 becomes the receiving side. The factory circuit has nothing to try with it |

### Turning it into a game console

The 20K can also carry [NESTang](https://github.com/nand2mario/nestang), a Famicom-compatible circuit, and be used as a game console. This book does not cover it.
The steps are in [the Unbox page of the wiki](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html) and in [Sipeed's example](https://github.com/sipeed/TangNano-20K-example/tree/main/nestang).

## 6. Troubleshooting

These are the "Questions" of the wiki, in the order to try them (from the 20K page).

| Symptom | What to try |
| --- | --- |
| The PC does not find the programmer chip | connect directly to the PC, not through a USB hub → change the cable → try another PC → update the firmware of the BL616. On WSL2, do step 3 of 8-3 first |
| The serial port does not work (Windows) | reinstall the FTDI driver |
| The serial characters stay garbled, or the real speed is 4 times the setting | update the firmware of the BL616 |
| openFPGALoader does not work | update the firmware of the BL616 |

How to update the firmware of the BL616 is on the page [Update debugger](https://wiki.sipeed.com/hardware/en/tang/common-doc/update_debugger.html).
On the 20K, hold down the button marked `UPDATE` while plugging in USB to enter the update mode.
This rewrites the programmer chip itself, so do it **only when nothing else fixes the problem**.

## 7. Where the documents are

| Document | 20K | 9K |
| --- | --- | --- |
| Schematic | [2_Schematic](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic) | [2_Schematic](https://dl.sipeed.com/shareURL/TANG/Nano%209K/2_Schematic) |
| All documents (datasheets, dimension drawings, 3D) | [Nano_20K](https://dl.sipeed.com/shareURL/TANG/Nano_20K) | [Nano 9K](https://dl.sipeed.com/shareURL/TANG/Nano%209K) |
| Steps to blink an LED | [led on the wiki](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/led.html) (8-4 in this book) | [led on the wiki](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/examples/led.html) (8-25 in this book) |
| Steps for an RGB LCD | 15-5 of this book | [rgb_screen on the wiki](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/examples/rgb_screen.html) |
| Installing the manufacturer's tool (Gowin EDA) | [Install the IDE](https://wiki.sipeed.com/hardware/en/tang/common-doc/get_started/install-the-ide.html) | same page |
| Frequently asked questions | [Tang Questions](https://wiki.sipeed.com/hardware/en/tang/common-doc/questions.html) | same page |

## Sources

Original work. The figures were drawn from scratch, without using the figures and photos of the wiki.

- Specifications, what is on the boards, cautions and troubleshooting: [Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html), [Tang Nano 20K Unbox](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html) and [Tang Nano 9K](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) on the Sipeed wiki (read on 2026-12-15)
- Pin numbers: the pinout diagrams on the same pages, and the values of 8-2 and 15-9
- The 49.9 Ω and 100 nF on the HDMI lines of the 9K: the part of the schematic at the end of the Tang Nano 9K page
- The `UPDATE` button: [Update debugger](https://wiki.sipeed.com/hardware/en/tang/common-doc/update_debugger.html)
