---
book: fpga
chapter: 7
id: 7-18
title: Putting the SPI Master on the Pico 2 — Watching with the 74HC595 LEDs and the AD3
tier: 100
source: 自作
board: BB
device: PICO
ja: 6de01e041122436a7f85720453441e7c31cd9bbc
---

# 7-18 Putting the SPI Master on the Pico 2 — Watching with the 74HC595 LEDs and the AD3

> [!WARNING]
> **This exercise has not been built on hardware.** Writing to the Pico 2 and measuring with the 74HC595 and the AD3 have not been done.
> The "Values to check" are the simulation values of 7-4 and calculated values.

The SPI master of 7-4 (`spi_master.v` and the top level `spi_top.v`) is put on the Soft-FPGA of the Pico 2, and it sends 0x5A and 0xA5 alternately
to a 74HC595 every 0.5 seconds. The LEDs QA–QD light alternately, and Logic of the AD3 watches the 4 lines SCK, MOSI, MISO and CS.
The SPI rules, the way of connecting the 74HC595 as an SPI slave, and the Verilog are in 7-4 (not repeated here).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/18-spi-master-pico.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 GP2-GP5 to the 74HC595, read on AD3 DIO0-DIO3
parts:
  MCU: pico2 3,7 mirror
  MISO: port 6.5,4.6
  SCK: port 6.5,5
  CS: port 6.5,5.4
  MOSI: port 6.5,5.8
  U1: ic 14,7 74HC595
  MOSI: port 10.5,6.5
  SCK: port 10.5,7
  CS: port 10.5,7.5
  MISO: port 17,9
  V1: vcc 14,3 3.3V
  G1: ground 14,12
  RD: resistor 19,6.5 19,8 330
  DD: led 19,8 19,9.5 red
  GD: ground 19,9.5
  RC: resistor 21.5,6 21.5,7.5 330
  DC: led 21.5,7.5 21.5,9 red
  GC: ground 21.5,9
  RB: resistor 24,5.5 24,7 330
  DB: led 24,7 24,8.5 red
  GB: ground 24,8.5
  RA: resistor 26.5,5 26.5,6.5 330
  DA: led 26.5,6.5 26.5,8 red
  GA: ground 26.5,8
  AD:
    type: device
    at: 24,12
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, GND]
  SCK: port 22.5,11.17
  MOSI: port 22.5,11.58
  MISO: port 22.5,12
  CS: port 22.5,12.42
  G2: ground 22.5,13.4
wires:
  - MCU.GP2 |- 6.5,4.6
  - MCU.GP3 |- 6.5,5
  - MCU.GP4 |- 6.5,5.4
  - MCU.GP5 |- 6.5,5.8
  - U1.SER |- 10.5,6.5
  - U1.SRCLK |- 10.5,7
  - U1.RCLK |- 10.5,7.5
  - U1.QH' |- 17,9
  - U1.VCC |- 14,3
  - U1.SRCLR |- 14.5,3
  - 14,3 -- 14.5,3
  - U1.GND |- 14,11
  - U1.OE |- 14.5,11
  - 14.5,11 -- 14,11 -- 14,12
  - U1.QA -| 26.5,5
  - U1.QB -| 24,5.5
  - U1.QC -| 21.5,6
  - U1.QD -| 19,6.5
  - AD.DIO0 |- 22.5,11.17
  - AD.DIO1 |- 22.5,11.58
  - AD.DIO2 |- 22.5,12
  - AD.DIO3 |- 22.5,12.42
  - AD.GND |- 22.5,12.83 -- 22.5,13.4
style:
  pitch: 1.2
  grid: on
```

</details>

- Terminals with the same name (an open circle and a name) are connected (drawn the same way as 6-2). MISO is the line from QH' of the 74HC595 back to GP2 of the Pico 2
- SRCLR (pin 10) of the 74HC595 is fixed at +3.3 V so it never clears. OE (pin 13) is fixed at GND so the outputs are always driven (the same as 10-6)
- There are 4 LEDs, QA–QD. QE–QH are left open. An LED lights when its output is 1 (3.3 V)
- The AD3 only reads the 4 lines on DIO0–DIO3 and drives nothing. Power comes from the USB of the Pico 2, and the 74HC595 is also at 3.3 V (0-3)

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | runs the Soft-FPGA. Powered from USB |
| U2 | 74HC595 (SN74HC595N or similar, 16-pin DIP) | 1 | SPI slave |
| D1–D4 | 5 mm red LED | 4 | shows QA–QD |
| R1–R4 | 330 Ω (E24), 1/4 W | 4 | sets the LED current |
| — | breadboard (full, 63 columns) | 1 | |
| — | jumper wires | about 15 | |
| AD | Analog Discovery 3 | 1 | measures the 4 lines with Logic |

- The supply is **3.3 V**, not the book's default of 5 V, so that 5 V never goes into a Pico 2 pin (0-3). The datasheet supply range of the 74HC595 is 2 V to 6 V, so it runs at 3.3 V
- The LED current is (3.3 V − 2.0 V) ÷ 330 Ω ≈ 3.9 mA (calculated value, with the forward voltage of the red LED taken as 2.0 V). The output current rating of the 74HC595 (±6 mA) is the value at 5 V,
  so it is expected to stay within it at 3.3 V, but there is no guaranteed value in the table; check on hardware
- The Pico 2 output (VOH min 2.62 V, IOVDD = 3.3 V) exceeds the 74HC595 input (VIH is 1.5 V at 2 V and 3.15 V = 0.7 × VCC at 4.5 V; estimated at around 2.3 V at 3.3 V).
  The QH' output rises close to VCC = 3.3 V and can go into the Pico 2 input (VIH min 2 V)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/breadboard/18-spi-master-pico.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Pico 2 GP2-GP5 to the 74HC595, read on AD3 DIO0-DIO3
board: full
parts:
  MCU: pico2 @ h5
  U1: dip16 @ e30 r180 74HC595
  RA: resistor h40 h43 330
  DA: led j43(A) -b43(K) red cap=right i=3.9mA vf=2.0V
  RB: resistor d40 d43 330
  DB: led a43(A) -t43(K) red cap=right i=3.9mA vf=2.0V
  RC: resistor d44 d47 330
  DC: led a47(A) -t47(K) red cap=right i=3.9mA vf=2.0V
  RD: resistor d48 d51 330
  DD: led a51(A) -t51(K) red cap=right i=3.9mA vf=2.0V
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO2, DIO0, DIO3, DIO1, GND]
wires:
  - a9 -- +t9 red
  - +t63 -- +b63 red
  - -t63 -- -b63 black
  - a7 -- -t7 black
  - j8 -- i30 blue [v12, h10, v88, h400, v-110]
  - j9 -- i32 green [v12, h10, v80, h360, v-122]
  - j10 -- h33 orange [v12, h10, v72, h320, v-134]
  - j11 -- g35 yellow [v12, h10, v64, h280, v-146]
  - j37 -- +b37 red
  - j31 -- +b31 red
  - j34 -- -b34 black
  - a30 -- -t30 black
  - g36 -- g40 purple
  - a37 -- a40 purple
  - b36 -- b44 purple
  - c35 -- c48 purple
  - AD.DIO2 -- j30 blue
  - AD.DIO0 -- j32 green
  - AD.DIO3 -- j33 orange
  - AD.DIO1 -- j35 yellow
  - AD.GND -- -b39 black
```

</details>

- The Pico 2 plugs in at `@ h5` with its USB to the left (the same as 0-4). On the lower row (row h), pin 4 GP2 is in column 8, pin 5 GP3 in column 9, pin 6 GP4 in column 10 and pin 7 GP5 in column 11. On the upper row (row c), pin 36 3V3 is in column 9 and pin 38 GND in column 7
- The 74HC595 straddles the gap at `@ e30 r180` with its notch to the right. On the lower row (row f) are pin 9 QH' (column 30), pin 10 SRCLR (column 31), pin 11 SRCLK (column 32), pin 12 RCLK (column 33), pin 13 OE (column 34), pin 14 SER (column 35), pin 15 QA (column 36) and pin 16 VCC (column 37),
  and on the upper row (row e) pin 8 GND (column 30) to pin 1 QB (column 37)
- Signal wires (from the lower row of the Pico 2 to the lower row of the 74HC595): GP2 → QH' blue, GP3 → SRCLK green, GP4 → RCLK orange, GP5 → SER yellow.
  The wires leave row j of the Pico 2 toward the bottom of the breadboard, come up into the lower half to the right of columns 25–28, and run right between the rows (`i30`, `i32`, `h33`, `g35`).
  The AD3 wires have the same colors and go into row j of the same columns on the 74HC595 side (`j30`, `j32`, `j33`, `j35`). The AD3 GND goes to column 39 of the bottom − rail
- Power: red from 3V3 (column 9) to the top + rail. VCC (column 37) and SRCLR (column 31) of the 74HC595 go to the bottom + rail with short red wires. GND: pin 38 of the Pico 2 (column 7) and pin 8 of the 74HC595 (column 30) to the top − rail, and OE (column 34) to the bottom − rail, in black. The top and bottom rails are joined at the right end (column 63)
- QA (column 36) goes by a purple wire on row g to the 330 Ω resistor in column 40 (row h). QB (column 37) on row a, QC (column 36) on row b and QD (column 35) on row c go by purple wires to the 330 Ω resistors in columns 40, 44 and 48 on the upper row (row d).
  An LED stands from the right end of each resistor (column 43 on the lower half for QA; columns 43, 47 and 51 on the upper half for QB–QD) to a − rail (QA to the bottom − rail, QB–QD to the top − rail). The long lead (anode) goes in the resistor column and the short lead (cathode) in the − rail
- The current through the 4 LEDs is 16 mA or less (calculated value). The signal is 19 kHz, within the range of the breadboard (3 MHz or below)

## Pico 2 pin assignment

How to build it is in 5-3 and 5-7 (the model is `verilator-TD4/main.cpp` in [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | changed 0 → 1 and evaluated by a timer interrupt **every 13 µs (microseconds)** (5-7) |
| `rst` | (no pin) | — | 1 for the first clock after start-up only |
| `miso` | GP2 | input | no pull-up (the 74HC595 drives 0 and 1) |
| `sck` | GP3 | output | 0 right after start-up |
| `cs_n` | GP4 | output | 1 right after start-up |
| `mosi` | GP5 | output | |
| `ok` | GP25 | output | the LED on the Pico 2 board |

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0 = SCK, DIO1 = MOSI, DIO2 = MISO, DIO3 = CS. The DIO are 3.3 V. Connect the grounds together (0-4) |
| Time base | 50 µs/div (500 µs over 10 divisions. One transfer is 429 µs). Sampling 1 MS/s (52 samples per SCK period) |
| Trigger | falling edge of DIO3 (CS). Show 50 µs before the trigger |
| Protocol | SPI. Select = DIO3, Clock = DIO0, Data (MOSI) = DIO1, Data (MISO) = DIO2. Mode 0 (CPOL = 0, CPHA = 0), MSB first, 8 bits. The procedure is Digilent's [Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer) |

## Expected Logic screen

The edge times of the simulation of 7-4 (the `edge` lines) are copied as they are (the 2nd transfer. The falling edge of CS is taken as 0 s).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/18-spi-master-pico.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 2nd transfer, MOSI 0xA5, MISO the previous 0x5A
device: ad3
time: 50us/div
start: -50us
sample: 1MHz
signals:
  SCK:  dio0 edges -50us=0 26us=1 52us=0 78us=1 104us=0 130us=1 156us=0 182us=1 208us=0 234us=1 260us=0 286us=1 312us=0 338us=1 364us=0 390us=1 416us=0
  MOSI: dio1 edges -50us=0 0s=1 52us=0 104us=1 156us=0 260us=1 312us=0 364us=1
  MISO: dio2 edges -50us=0 26us=1 78us=0 130us=1 234us=0 286us=1 338us=0 390us=1
  CS:   dio3 edges -50us=1 0s=0 429us=1
cursors: [25us, 389us]
trigger: CS falling at 0s
```

</details>

- At 0 s CS drops to 0, and MOSI outputs the MSB of 0xA5, a 1. SCK has its first rising edge 26 µs later
- 0xA5 = 1010 0101 is sent MSB first, so MOSI at each rising edge of SCK is 1, 0, 1, 0, 0, 1, 0, 1
- MISO changes at each rising edge of SCK. Lining up the values just before the rising edges gives 0, 1, 0, 1, 1, 0, 1, 0 = 0x5A, the character sent before
- X1 (25 µs) is just before the first rising edge, with MOSI = 1 and MISO = 0. X2 (389 µs) is just before the 8th rising edge, with MOSI = 1 (LSB) and MISO = 0 (LSB of 0x5A)
- At 429 µs CS returns to 1. On this rising edge 0xA5 is copied to the outputs QA–QH of the 74HC595
- The delay of the 74HC595 (13 ns typical) cannot be seen at this scale. In the simulated figure, SCK and MISO change at the same time

## Values to check

Simulation values of 7-4 and calculated values. Not measured on hardware. Read with the Logic cursors and add the results to the table.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| period of SCK | 52 µs (4 clocks × 13 µs) | |
| frequency of SCK | 19.23 kHz (calculated value) | |
| time CS is 0 in one transfer | 429 µs | |
| number of SCK rising edges | 8 | |
| MOSI | 0x5A and 0xA5 alternately | |
| MISO | the character sent before (from the 2nd transfer on) | |
| LEDs QA–QD | 0, 1, 0, 1 for 0x5A; 1, 0, 1, 0 for 0xA5 | |
| LED current | about 3.9 mA (calculated value) | |
| GP25 (ok) | 1 from after the 2nd transfer | |
| Protocol SPI decoding | MOSI 0xA5, MISO 0x5A | |

Common problems on hardware are mixing up the SCK mode (setting the AD3 to mode 1 when meaning mode 0 gives values shifted by 1 bit) and
forgetting the common GND.

## Verification by simulation

With Verilator 5.042, `sim/04-spi-master.v` `sim/04-spi-master-top.v` `sim/04-spi-master-tb.v` of 7-4 were run, and the `edge` lines were compared with Fig. 3.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| Fig. 3 (SCK, MOSI, MISO, CS of the 2nd transfer) | edges in 26 µs steps | same times, same values | Agrees |

The delays of the 74HC595 and the LED currents need hardware and have not been checked.

## Sources

Original work. The function, pins, voltage range, clock limit and typical delays of the 74HC595 were read from the tables of the Texas Instruments
[SN54HC595, SN74HC595 datasheet (SCLS041J, 2021-10)](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf).
The input and output voltages of the Pico 2 (RP2350) follow 14.9.4 (VIH and VOH at IOVDD = 3.3 V) of the
[RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf).
The SPI terms are the ones in general use. How to use the Protocol of the AD3: Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer).
The circuit that connects the 74HC595 to LEDs is en/01-circuits/10-logic/06-shift-register.md.
