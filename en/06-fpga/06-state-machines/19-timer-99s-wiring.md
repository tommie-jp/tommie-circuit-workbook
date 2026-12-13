---
book: fpga
chapter: 6
id: 6-19
title: Building the 99-second timer — two 7-segment displays driven directly and a piezo sounder
tier: 100
source: 自作
board: BB
device: PICO
ja: fee2f587e7cc7c8f40fdeb6cdef769ee1596868e
---

# 6-19 Building the 99-second timer — two 7-segment displays driven directly and a piezo sounder

> [!WARNING]
> **This exercise has not been built on hardware.** The currents are estimates and calculated values, not measured ones.

The circuit and breadboard wiring of the 99-second timer `timer99` designed in [6-7](07-timer-99s.md).
The Pico 2 program and how to measure with the AD3 Logic are in [6-17](17-timer-99s-pico.md). This exercise has no Logic figure and no instrument settings because both belong to 6-17, which measures on the Pico 2.

| Item | Decision | Reason |
| --- | --- | --- |
| Display | **two** single-digit 7-segment displays 5161AS (common cathode), **driven directly without multiplexing**. 14 GPIO pins + 14 resistors | the Pico 2 GPIO pins are enough for 2 digits. Multiplexing is 2-15 at the Intermediate tier, so this Introductory exercise does not use it |
| Power supply | USB of the Pico 2. No + supply is spread on the breadboard | the 7-segment displays and the buzzer run from the 3.3 V of the GPIO. Only the GND rails are used |

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/circuit/19-timer-99s-wiring.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 14 GPIO via 680 Ω to two 7-seg, buzzer on GP15
parts:
  U1: pico2 4,7 mirror
  PLUS: port 6.5,3.4
  SS: port 6.5,3.8
  TG: port 6.5,4.6
  TF: port 6.5,5
  TA: port 6.5,5.4
  TB: port 6.5,5.8
  OG: port 6.5,6.6
  OF: port 6.5,7
  OA: port 6.5,7.4
  OB: port 6.5,7.8
  SEC: port 6.5,10.6
  BZ: port 6.5,11
  OC: port 1.5,8.6
  OD: port 1.5,9
  OE: port 1.5,9.4
  TC: port 1.5,9.8
  TD: port 1.5,10.6
  TE: port 1.5,11
  G0: ground 1.5,4.6
  TA: port 10,1.6
  R1: resistor 10,1.6 11.5,1.6 680
  TB: port 10,2.6
  R2: resistor 10,2.6 11.5,2.6 680
  TC: port 10,3.6
  R3: resistor 10,3.6 11.5,3.6 680
  TD: port 10,4.6
  R4: resistor 10,4.6 11.5,4.6 680
  TE: port 10,5.6
  R5: resistor 10,5.6 11.5,5.6 680
  TF: port 10,6.6
  R6: resistor 10,6.6 11.5,6.6 680
  TG: port 10,7.6
  R7: resistor 10,7.6 11.5,7.6 680
  DS1: seg7 16,9 5161AS
  G1: ground 14.2,11.8
  OA: port 18,1.6
  R8: resistor 18,1.6 19.5,1.6 680
  OB: port 18,2.6
  R9: resistor 18,2.6 19.5,2.6 680
  OC: port 18,3.6
  R10: resistor 18,3.6 19.5,3.6 680
  OD: port 18,4.6
  R11: resistor 18,4.6 19.5,4.6 680
  OE: port 18,5.6
  R12: resistor 18,5.6 19.5,5.6 680
  OF: port 18,6.6
  R13: resistor 18,6.6 19.5,6.6 680
  OG: port 18,7.6
  R14: resistor 18,7.6 19.5,7.6 680
  DS2: seg7 24,9 5161AS
  G2: ground 22.2,11.8
  PLUS: port 8,14
  SW1: button 8,14 8,16 l=$\mathrm{SW1}$
  G3: ground 8,16
  SS: port 11,14
  SW2: button 11,14 11,16 l=$\mathrm{SW2}$
  G4: ground 11,16
  BZ: port 14,14
  BZ1: buzzer 14,14 14,16 l=$\mathrm{BZ1}$
  G5: ground 14,16
  AD:
    type: device
    at: 21,14.4
    label: AD3
    pins: [DIO0, DIO1, DIO2, GND]
  SEC: port 19,14
  BZ: port 19,14.4
  SS: port 19,14.8
  G6: ground 19,15.6
wires:
  - U1.GP0 -- 6.5,3.4
  - U1.GP1 -- 6.5,3.8
  - U1.GP2 -- 6.5,4.6
  - U1.GP3 -- 6.5,5
  - U1.GP4 -- 6.5,5.4
  - U1.GP5 -- 6.5,5.8
  - U1.GP6 -- 6.5,6.6
  - U1.GP7 -- 6.5,7
  - U1.GP8 -- 6.5,7.4
  - U1.GP9 -- 6.5,7.8
  - U1.GP14 -- 6.5,10.6
  - U1.GP15 -- 6.5,11
  - U1.GP21 -- 1.5,8.6
  - U1.GP20 -- 1.5,9
  - U1.GP19 -- 1.5,9.4
  - U1.GP18 -- 1.5,9.8
  - U1.GP17 -- 1.5,10.6
  - U1.GP16 -- 1.5,11
  - U1.GND38 -| 1.5,4.6
  - 11.5,1.6 -- 14.6,1.6 -- 14.6,7.4 -| DS1.a
  - 11.5,2.6 -- 14.4,2.6 -- 14.4,7.8 -| DS1.b
  - 11.5,3.6 -- 14.2,3.6 -- 14.2,8.2 -| DS1.c
  - 11.5,4.6 -- 14,4.6 -- 14,8.6 -| DS1.d
  - 11.5,5.6 -- 13.8,5.6 -- 13.8,9 -| DS1.e
  - 11.5,6.6 -- 13.6,6.6 -- 13.6,9.4 -| DS1.f
  - 11.5,7.6 -- 13.4,7.6 -- 13.4,9.8 -| DS1.g
  - DS1.COM1 -- 14.2,10.6 -- 14.2,11.8
  - DS1.COM2 -- 14.2,11
  - 19.5,1.6 -- 22.6,1.6 -- 22.6,7.4 -| DS2.a
  - 19.5,2.6 -- 22.4,2.6 -- 22.4,7.8 -| DS2.b
  - 19.5,3.6 -- 22.2,3.6 -- 22.2,8.2 -| DS2.c
  - 19.5,4.6 -- 22,4.6 -- 22,8.6 -| DS2.d
  - 19.5,5.6 -- 21.8,5.6 -- 21.8,9 -| DS2.e
  - 19.5,6.6 -- 21.6,6.6 -- 21.6,9.4 -| DS2.f
  - 19.5,7.6 -- 21.4,7.6 -- 21.4,9.8 -| DS2.g
  - DS2.COM1 -- 22.2,10.6 -- 22.2,11.8
  - DS2.COM2 -- 22.2,11
  - AD.DIO0 -| 19,14
  - AD.DIO1 -| 19,14.4
  - AD.DIO2 -| 19,14.8
  - AD.GND -| 19,15.2 -- 19,15.6
style:
  pitch: 1.2
  grid: on
```

</details>

- Instead of drawn wires, **ports with the same name (a white circle and a name) are connected**. `TA` from GP4 of U1 connects to `TA` on the left of R1
- The 7 ports starting with `T` are a–g of the tens place (DS1), and the 7 starting with `O` are a–g of the ones place (DS2). Both are listed top to bottom in the order a–g
- The 7-segment displays are common cathode. COM1 and COM2 (common pins connected inside) go to GND, and the GPIO of a segment to be lit is set to 1 (3.3 V). dp is not used
- The push buttons go from GP0 ("+", SW1) and GP1 ("start/stop", SW2) to GND. The GPIO pins are pulled up inside the Pico 2 (6-2). Released they read 1, pressed they read 0
- The piezo sounder BZ1 is connected directly between GP15 and GND. It has no polarity
- `SEC` on GP14 is a mark that is 1 only in the first half of each second during `RUN`. It is brought out to measure the 1 second with the AD3 (not used for the display)
- The AD3 only reads `SEC` with DIO0, `BZ` with DIO1 and `SS` (the start/stop button) with DIO2. It puts nothing out

## Parts

| Part | Value or part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | runs the Soft-FPGA. Powered from USB |
| DS1, DS2 | 5161AS (0.56-inch single-digit 7-segment display, common cathode, red) | 2 | DS1 is the tens place, DS2 the ones place |
| R1–R14 | 680 Ω, E24, 1/4 W | 14 | set the current of each segment. R1–R7 are a–g of DS1, R8–R14 a–g of DS2 |
| SW1, SW2 | tactile switch (4 pins) | 2 | SW1 is "+", SW2 is "start/stop" |
| BZ1 | piezo sounder, Murata PKM13EPYH4000-A0 (Akizuki Denshi P-04118) | 1 | passive type (no oscillator circuit). Resonance 4.0 kHz |
| — | breadboard (full, 63 columns) | 1 | |
| — | jumper wires | about 45 | |
| AD | Analog Discovery 3 | 1 | measures 3 lines with Logic |

The supply is **3.3 V** (the Pico 2 GPIO), not the book's default 5 V, because 5 V on a Pico 2 pin damages it (0-3).

### Piezo sounder

The PKM13EPYH4000-A0 resonates at 4.0 kHz, and 500 Hz is off resonance. **The sound is quieter than when driven at 4 kHz** (how much quieter has not been measured).
When the same Verilog is put on a real FPGA in Chapter 8, the clock is fast enough for `TONE_HZ = 4000`, and it can be driven at resonance
(at 27 MHz it toggles every 3375 clocks for 4.000 kHz. The lint also gives 0 warnings with `-GCLK_HZ=27000000 -GTONE_HZ=4000`).

| Value of the PKM13EPYH4000-A0 | Datasheet value |
| --- | --- |
| Drive | no oscillator circuit (External Drive). The circuit makes the sound frequency |
| Resonant frequency | 4.0 kHz |
| Sound pressure | 70 dB or more (±1.5 V<sub>o-p</sub> = 3 V<sub>p-p</sub>, 4.0 kHz square wave, 10 cm) |
| Capacitance | 5.5 nF ±30 % |
| Maximum input | ±15 V<sub>o-p</sub> |

The 0 / 3.3 V square wave of a GPIO pin is 3.3 V<sub>p-p</sub>, within the maximum input. The average current is C × V × 2f:
at 500 Hz, 5.5 nF × 3.3 V × 1000 /s ≈ 18 µA, and even at 4 kHz it is 0.15 mA (calculated values).

### Choosing the segment resistor (680 Ω)

The current of one segment is (GPIO H voltage − LED forward voltage) / R. Taking the GPIO H as 3.3 V and the forward voltage of the red 5161AS as 1.8–2.0 V (an estimate:
the 5161AS datasheet value has not been checked. The current is a few mA, so it is taken lower than the value at 20 mA):

| R (E24) | Current of one segment | Total when all 14 are lit for "88" |
| --- | --- | --- |
| 330 Ω | (3.3 − 2.0) / 330 = 3.9 mA to (3.3 − 1.8) / 330 = 4.5 mA | 55–64 mA |
| 470 Ω | 2.8–3.2 mA | 39–45 mA |
| **680 Ω** | **1.9–2.2 mA** | **27–31 mA** |

**680 Ω was chosen.** This exercise does not multiplex, so 14 segments stay lit at the same time. Unlike the clock of 12-4 (only one of 4 digits is lit at a time),
the total GPIO current counts in full. The RP2040 datasheet limits the total current of all GPIO pins to 50 mA, so the same figure is taken as a rough guide for the RP2350 (Pico 2) too
(the value in the RP2350 documents has not been checked), and 680 Ω, which keeps the total at about half of that, was chosen. Even at around 2 mA per segment, the brightness is expected to be readable indoors (an estimate).
If it is too dim, it can be lowered to 470 Ω, but the total then approaches the 50 mA guide. The current of one segment is within the default GPIO drive strength (4 mA).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/breadboard/19-timer-99s-wiring.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Pico 2 via 680 Ω to two 7-seg displays, USB power
board: full
parts:
  MCU: pico2 @ h26
  SW2: button @ e9
  SW1: button @ e13
  BZ1: buzzer f53 e53 cap=above:0.65,-0.1
  R5: resistor e16 f16 680 cap=above:0,-0.5
  R4: resistor e17 f17 680 cap=above:0,3.4
  R3: resistor e18 f18 680 cap=above:0,0.45
  R2: resistor e19 f19 680 cap=above:0,4.5
  R1: resistor e20 f20 680 cap=above:0,-0.5
  R6: resistor e21 f21 680 cap=above:0,3.4
  R7: resistor e22 f22 680 cap=above:0,0.45
  R12: resistor e46 f46 680 cap=above:0.9,-0.7
  R11: resistor e47 f47 680 cap=above:0,-0.1
  R10: resistor e48 f48 680 cap=above:0,0.5
  R9: resistor e49 f49 680 cap=above:0.5,-0.7
  R8: resistor e50 f50 680 cap=above:0,-0.1
  R13: resistor e51 f51 680 cap=above:0,0.5
  R14: resistor e52 f52 680 cap=above:0.1,-0.7
  DS1: seg7 @ d1
  DS2: seg7 @ d59
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO2, GND, DIO1, DIO0]
wires:
  - a3 -- -t3 black
  - j3 -- -b3 black
  - a61 -- -t61 black
  - j61 -- -b61 black
  - a9 -- -t9 black
  - a13 -- -t13 black
  - a28 -- -t28 black
  - a53 -- -t53 black
  - -t63 -- -b63 black
  - i26 -- i15 brown [v6]
  - i27 -- i11 brown [v14]
  - j29 -- j22 orange [v6]
  - j30 -- j21 orange [v12]
  - j31 -- j20 orange [v18]
  - j32 -- j19 orange [v24]
  - b42 -- a18 orange [v-2, h-390, v-26]
  - b44 -- a17 orange [v-7, h-410, v-29]
  - b45 -- a16 orange [v-12, h-410, v-32]
  - a39 -- a48 blue [v-24]
  - a40 -- a47 blue [v-16]
  - a41 -- a46 blue [v-8]
  - j37 -- j49 blue [v6]
  - j36 -- j50 blue [v12]
  - j35 -- j51 blue [v18]
  - j34 -- j52 blue [v24]
  - i45 -- i53 gray [v6]
  - i44 -- i54 green [v14]
  - g46 -- i59 white [v-10, h230, v56]
  - g48 -- i62 white [v10, h170, v44]
  - h47 -- j60 white [v10, h170, v42]
  - c49 -- b63 white [v-6]
  - b50 -- b62 white [v6]
  - a51 -- a60 white [v6]
  - b52 -- b59 white [v-6]
  - a20 -- a4 yellow [v7]
  - b19 -- b5 yellow [v-7]
  - b21 -- b2 yellow [v6]
  - c22 -- b1 yellow [v-6]
  - h17 -- i2 yellow [v-10, h-210, v36]
  - h16 -- i1 yellow [v10, h-170, v24]
  - j18 -- j4 yellow [v6, h-150, v-16, h-40, v16]
  - AD.DIO2 -- j9 purple
  - AD.DIO1 -- j53 green
  - AD.DIO0 -- j54 green
  - AD.GND -- -b40 black
```

</details>

- From the left: DS1 (tens place), SW2, SW1, 7 resistors (for DS1), the Pico 2, 7 resistors (for DS2), BZ1, DS2 (ones place). The Pico 2 is in the middle, with the tens place on the left and the ones place on the right
- The Pico 2 goes in at `@ h26` with its USB to the left. In the lower row of pins (row h), pin 1 GP0 is in column 26 and pin 20 GP15 in column 45. In the upper row (row c), pin 21 GP16 is in column 45 and pin 38 GND in column 28. Wires are taken from rows a and b and rows i and j, outside the board
- The push buttons cross the gap. SW1 ("+", columns 13–15) from GP0 and SW2 ("start/stop", columns 9–11) from GP1 each get a brown wire running between rows i and j to the column of the right pin. From the upper side (columns 13 and 9), a black wire goes to the upper − rail
- The 14 resistors stand vertically across the gap. The upper and lower blocks are separate nets, so one side connects to the Pico 2 and the other to a 7-segment display
  - Tens place (left). The 3 resistors in columns 16–18 (R5, R4, R3 from the left) are for the **lower pins** (e, d, c) of the display. Orange wires run left between rows a and b from the upper row of the Pico 2 (GP16–GP18), step up one level to the left of the Pico 2 and enter the upper side of the resistors. From the lower side of the resistors, yellow wires in rows g–j go to the lower pins of DS1
  - The 4 resistors in columns 19–22 (R2, R1, R6, R7 from the left) are for the **upper pins** (b, a, f, g) of the display. Orange wires below row j from the lower row of the Pico 2 (GP2–GP5) enter the lower side of the resistors. From the upper side, yellow wires between rows a and c pass over the push buttons to the upper pins of DS1
  - Ones place (right). The 3 resistors in columns 46–48 (R12, R11, R10 from the left) are for the lower pins (e, d, c). Blue wires above row a from the upper row of the Pico 2 (GP19–GP21) go to the upper side of the resistors. From the lower side, white wires in rows f–j go to the lower pins of DS2
  - The 4 resistors in columns 49–52 (R9, R8, R13, R14 from the left) are for the upper pins (b, a, f, g). Blue wires below row j from the lower row of the Pico 2 (GP6–GP9) go to the lower side of the resistors. From the upper side, white wires between rows a and c go to the upper pins of DS2
- DS1 goes into columns 1–5 and DS2 into columns 59–63, both in rows d and h (two rows 6 holes apart). The holes under the body cannot be used, so wires are taken from rows a–c for the upper pins and from rows i and j for the lower pins. COM2 (upper middle) goes to the upper − rail and COM1 (lower middle) to the lower − rail
- The piezo sounder BZ1 crosses the gap at column 53 (the lower pin is GP15, the upper pin GND). A gray wire runs from GP15 (column 45) between rows i and j to the column of the lower pin, and a black wire from the column of the upper pin to the upper − rail
- Wire colors: black is GND only. Orange and yellow are the tens place (orange Pico 2 → resistor, yellow resistor → DS1), blue and white the ones place (blue Pico 2 → resistor, white resistor → DS2). Brown is the buttons, gray the buzzer, green and purple the wires to the AD3. Red is not used (no + supply is spread on the breadboard)
- DIO0 of the AD3 (green) goes to column 54, DIO1 (green) to column 53 of the lower pin of BZ1, and DIO2 (purple) to column 9 of the left pin of SW2 (the same net as GP1), all in row j. GND goes to the lower − rail. The upper and lower − rails are joined at the right end (column 63)
- Column 54 is brought out from GP14 (column 44) with a green wire. Plugging directly into the column of GP14 from below would cross the blue wires running right under the Pico 2, so a green wire running between rows i and j brings it out to the right of the resistors
- Power comes from the USB of the Pico 2. The current through the breadboard is 31 mA or less in total for the 7-segment displays (an estimate), and the signals are 500 Hz or slower, within the limits of a breadboard (3 MHz or less)

## Values to check

Estimates and calculated values. Not measured on hardware. Add the measured values to the table.

| What to look at | Design or calculated value | Where it came from | Hardware (measure and fill in) |
| --- | --- | --- | --- |
| current of one segment | 1.9–2.2 mA (estimate) | calculation of "the segment resistor" | |
| total of the 7-segment displays ("88") | 27–31 mA (estimate) | (same) | |
| average buzzer current (500 Hz) | about 18 µA (calculated) | C × V × 2f | |
| buzzer loudness | quieter than at 4 kHz (how much has not been measured) | because it is off resonance | |

The segment current is found by measuring the voltage across a 680 Ω resistor with a multimeter and dividing by 680 Ω. For the loudness, listen to 500 Hz and 4 kHz (Chapter 8) at the same distance and compare.

## Verification by simulation (including items out of scope)

The circuit was checked by calculation (the behavior of the Verilog is the test of 6-7).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| resistor current and total (1.9–2.2 mA and 27–31 mA at 680 Ω) | as in the table | (3.3 − 2.0)/680 = 1.91 mA, (3.3 − 1.8)/680 = 2.21 mA, ×14 = 26.8–30.9 mA | Agrees as a calculated value |
| average buzzer current | about 18 µA at 500 Hz | 5.5 nF × 3.3 V × 1000 /s = 18 µA | Agrees as a calculated value |

What could not be checked:

- lighting the 7-segment displays, the buzzer sound, and measuring the currents
- the specification of the piezo sounder (Murata datasheet) and the forward voltage of the 5161AS. The text also says these were not checked

## Sources

Original work.

- Drive, resonant frequency, sound pressure, capacitance and maximum input of the PKM13EPYH4000-A0: Murata's Product Search Data Sheet (2024-05-28). Akizuki Denshi [order code P-04118](https://akizukidenshi.com/catalog/g/g104118/)
- Pinout of the 5161AS: the table of `seg7` (`5161as`) of tommie-fence (e, d, COM, c, dp, b, a, COM, f, g)
- The rough guide of 50 mA for the total GPIO current is the value in Raspberry Pi's [RP2040 datasheet](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf). The RP2350 value has not been checked
