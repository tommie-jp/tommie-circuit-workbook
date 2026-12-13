---
book: analog-discovery
chapter: 7
id: 7-11
title: Driving a 74HC595 to light a 7-segment display
tier: 200
source: 自作 (計器の操作は WaveForms のヘルプの Protocol の SPI の節)
board: BB
ja: 7143e4b2d742be22fc76abff889135b81cc295b5
---

# 7-11 Driving a 74HC595 to light a 7-segment display

In 10-6 of the circuit book, bits were sent to a 74HC595 with buttons, and in 11-6 with the SPI of a Pico 2. Here
**no microcontroller is used: one byte is sent from the SPI (master) of the AD3 Protocol tool**. The circuit is the same as 11-6,
with three DIO pins and Supplies of the AD3 connected in place of the Pico 2.
What is new is **using the SPI Select line as the latch (RCLK) of the 74HC595**, and watching the lines with Logic of the same AD3
to confirm that "1 byte = 8 clocks + 1 latch". It also serves as a tool to check the display board on its own before writing any software.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/11-shift-register-7seg.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 One byte from the AD3 Protocol (SPI) lights the 7-seg
parts:
  AD:
    type: device
    at: 3,4.5
    label: Analog Discovery 3
    pins: [V+, DIO0, DIO1, DIO2, GND]
    turn: mirror
  V33: vcc 5.5,1.5 3.3V
  G4: ground 5.5,7.5
  U2: ic 9,5 74HC595
  V33: vcc 9,1 3.3V
  C1: capacitor 7.5,1.5 7.5,2.5 100n
  G0: ground 7.5,2.5
  G1: ground 9,7.75
  G2: ground 9.5,7.75
  Ra: resistor 11,3 12.5,3 l=$R_a$
  Rb: resistor 11,3.5 12.5,3.5 l=$R_b$
  Rc: resistor 11,4 12.5,4 l=$R_c$
  Rd: resistor 11,4.5 12.5,4.5 l=$R_d$
  Re: resistor 11,5 12.5,5 l=$R_e$
  Rf: resistor 11,5.5 12.5,5.5 l=$R_f$
  Rg: resistor 11,6 12.5,6 l=$R_g$
  DS1:
    type: device
    at: 17,5
    label: 5161AS
    pins: [e, g, f, a, b, c, d, COM]
  G3: ground 15.5,7
wires:
  - AD.V+ -| 5.5,1.5
  - AD.GND -| 5.5,7.5
  - U2.QA -| 11,3
  - U2.QB -| 11,3.5
  - U2.QC -| 11,4
  - U2.QD -| 11,4.5
  - U2.QE -| 11,5
  - U2.QF -| 11,5.5
  - U2.QG -| 11,6
  - 12.5,3 -- 15.25,3 -- 15.25,4.25 -- DS1.e
  - 12.5,3.5 -- 15,3.5 -- 15,4.5 -- DS1.g
  - 12.5,4 -- 14.75,4 -- 14.75,4.75 -- DS1.f
  - 12.5,4.5 -- 14.5,4.5 -- 14.5,5 -- DS1.a
  - 12.5,5 -- 14.25,5 -- 14.25,5.25 -- DS1.b
  - 12.5,5.5 -- DS1.c
  - 12.5,6 -- 14.25,6 -- 14.25,5.75 -- DS1.d
  - DS1.COM -| 15.5,7
  - U2.VCC |- 9,1.5
  - 9,1.5 -- 9,1
  - 7.5,1.5 -- 9,1.5
  - U2.SRCLR |- 9.5,1.5
  - 9,1.5 -- 9.5,1.5
  - U2.GND |- 9,7.75
  - U2.OE |- 9.5,7.75
  - AD.DIO0 -| 7,4.5
  - U2.SER -| 7,4.5
  - AD.DIO1 -| 6.5,5
  - U2.SRCLK -| 6.5,5
  - AD.DIO2 -| 6,5.5
  - U2.RCLK -| 6,5.5
notes:
  - text 11.75,6.6: Ra-Rg are all 470Ω
style:
  grid: on
```

</details>

- DIO0 = SER (pin 14, data), DIO1 = SRCLK (pin 11, shift clock), DIO2 = RCLK (pin 12, latch). They are the
  DQ0 (MOSI), Clock and Select of the Protocol SPI. Select goes L only while sending and returns to H at the end. **On this rising edge the 8 bits are copied to the outputs**
- Set V+ of Supplies to 3.3 V. The H of the DIO pins is 3.3 V, so running the 74HC595 at 3.3 V too keeps it safely above the lower limit
  of the input H (0.7 × V<sub>CC</sub> = 2.31 V). At 5 V the lower limit becomes 3.5 V, which a 3.3 V H does not reach (7-15)
- OE (pin 13) is tied to GND and SRCLR (pin 10) to 3.3 V. C1 (0.1 µF) decouples the power supply
- The 7-segment display is a common-cathode 5161AS. The segment assignment is the same as 11-6 (QA = e, QB = g, QC = f, QD = a, QE = b, QF = c, QG = d,
  the order that keeps the wires short on the breadboard). One 470 Ω resistor per segment

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/11-shift-register-7seg.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard (74HC595 reversed, all from AD3)
board: full
parts:
  U1: dip16 @ e30 r180 74HC595
  C1: capacitor i34 i37 100n
  DS1: seg7 @ e44
  Re: resistor a34 a48 470 cap=above
  Rd: resistor b35 b47 470 cap=left
  Rc: resistor c36 c45 470 cap=left
  Rb: resistor d37 d44 470 cap=left
  Ra: resistor j36 j44 470
  Rg: resistor e51 f51 470
  Rf: resistor e52 f52 470
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, GND, DIO2, DIO1, DIO0]
wires:
  - AD.V+ -- +b20 red
  - AD.GND -- -b22 black
  - -t62 -- -b62 black
  - +t63 -- +b63 red
  - a30 -- -t30 black
  - j37 -- +b37 red
  - j31 -- +b31 red
  - j34 -- -b34 black
  - AD.DIO0 -- h35 yellow
  - AD.DIO1 -- i32 green
  - AD.DIO2 -- h33 blue
  - a32 -- a51 white
  - a33 -- a52 orange
  - j51 -- j45 white
  - j52 -- j47 orange
  - j46 -- -b46 black
```

</details>

- The parts are placed as in Fig. 2 of 11-6 of the circuit book. Insert the 74HC595 (U1) at e30 **with the notch to the right** (`r180`).
  The bottom row, from the left, is pin 9 (QH'), SRCLR, SRCLK, RCLK, OE, SER, QA, pin 16 (VCC)
- Place the AD3 below the breadboard in place of the Pico 2. V+ (red) goes to the bottom + rail and GND (black) to the bottom − rail.
  DIO1 (green) goes to the SRCLK column (`i32`), DIO2 (blue) to the RCLK column (`h33`) and DIO0 (yellow) to the SER column (`h35`)
- The top and bottom rails are joined at the right end (columns 62 and 63). COM at the bottom of the 7-segment display (column 46) goes to the − rail
- The AD3 pins are in an order in which no wires cross (it differs from the real order)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, turn Master Enable on |
| Protocol | SPI. Select = DIO2 (Active Low), Clock = DIO1, DQ0 = DIO0. Frequency 1 MHz, Polarity 0, Phase 0 (mode 0), First bit = MSB. Send 8 bits, `0x7A`, with Write |
| Logic | Turn on **Debug with Logic Analyzer** in Protocol, then show DIO0–DIO2. Rate 10 MS/s, trigger on the falling edge of DIO2 |

Protocol runs by borrowing the resources of Patterns and Logic, so Patterns and Logic are Busy while it is in use.
With **Debug with Logic Analyzer** on, Logic can show the lines (meanwhile Protocol only sends and does not receive; this exercise only sends, so that is no problem).
What we look at is only whether each level is 0 or 1 and the order, so the figure is a logic analyzer screen rather than an oscilloscope screen.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/logic/11-shift-register-7seg.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Digit 3 (0x7A) — CS rising latches the 74HC595
device: ad3
time: 1us/div
start: -1us
sample: 10MHz
signals:
  CS:   dio2 edges -1us=1 0s=0 8.5us=1
  SCLK: dio1 pattern 01010101010101010 bit 500ns from 0s
  MOSI: dio0 pattern 01111010 bit 1us from 0s
cursors: [1.75us, 5.75us]
trigger: CS falling at 0s
```

</details>

Fig. 3 is an ideal screen made by calculation, not a measurement. SCLK rises 8 times, at 0.5 µs, 1.5 µs, ..., 7.5 µs (1 MHz),
and MOSI changes to the next bit before each rising edge (mode 0). The values read at the rising edges are, from the most significant, 0, 1, 1, 1, 1, 0, 1, 0 (= 0x7A).
X1 (the 2nd bit) is 1 and X2 (the 6th bit) is 0. **On the rising edge of CS (8.5 µs) RCLK goes up, and only then does the display change.**
According to the help, the Select of the Protocol SPI is driven by software, so the time between CS and the clock differs slightly every time. The 0.5 µs in Fig. 3 is a value to show the shape.
The latch depends only on the rising edge after the clocks, so the display does not change if this interval shifts.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 (U2 in Fig. 1) | Shift register | 74HC595 (DIP-16, used at 3.3 V) |
| DS1 | 7-segment LED | 5161AS (red, common cathode) |
| Ra–Rg | Resistor (1/4 W) | 470 Ω × 7 |
| C1 | Ceramic capacitor | 0.1 µF (104) |
| — | Power supply, signal source, instrument | Analog Discovery 3 (Supplies 3.3 V, Protocol, Logic) |

The current is about 2.5 mA per segment, and about 17 mA for the digit 8 (7 segments) (LTspice below). V+ of Supplies delivers 3.3 V × 17 mA ≈ 57 mW,
within the rough guide for Supplies on USB power (1 W for the two rails). There is also ample margin to the 74HC595 ratings (±35 mA per output, ±70 mA on the VCC and GND pins).

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Display after sending `0x7A` | the digit 3 (a, b, c, d, g) | the assignment of bits to segments is right |
| Number of SCLK rising edges in Logic | 8 per transmission | 1 byte = 8 clocks |
| Length of one bit | 1 µs (1 MHz) | as set by the Protocol Frequency |
| Rising edge of CS (DIO2) | once per transmission, after the 8th clock | RCLK goes up here and the display switches |
| Between the display before and after sending | no intermediate values appear | shifting and latching are separate (10-6) |
| Send `0x7A` with First bit set to LSB | the order 0101 1110 appears, giving a different shape | the first bit goes to QH |

The values for 0–9 are the same as the table of 11-6 (`0x7D 0x30 0x5B 0x7A 0x36 0x6E 0x6F 0x38 0x7F 0x7E`). Put them into Write of Protocol in turn and send them, and the display changes one at a time.

**Narrowing it down when nothing lights**: (1) With V+ of Supplies on, set DIO0–2 to Switch in Static I/O and send one bit at a time by hand
(the same procedure as 10-6). If it lights now, the wiring is right; suspect the SPI settings. (2) If it does not light, check with Logic whether the rising edge of DIO2 arrives;
(3) if it does, check COM of the 7-segment display and the resistor columns. If all segments light, check that OE and SRCLR are tied.

## Verification with LTspice

`sim/11-shift-register-7seg.cir` solves one output of a 74HC595 at 3.3 V → 470 Ω → segment, with 5 segments (the digit 3) and 7 (the digit 8).
The 74HC595 output is a 3.3 V source with a 50 Ω internal resistance, the power line is 5 Ω, and the LED is the same assumed model as 11-6 of the circuit book. Not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Current per segment (digit 3) | about 2.5 mA | 2.51 mA | agrees |
| Total (digit 3, 5 segments) | — | 12.5 mA (41 mW) | — |
| Current per segment (digit 8) | about 2.5 mA | 2.46 mA (Vf 1.93 V) | agrees |
| Total (digit 8, 7 segments) | about 17 mA | 17.3 mA | agrees |
| Supplies power (digit 8) | about 57 mW | 57 mW | agrees (within the 1 W rough guide) |

</details>

The SPI order was checked by arithmetic. Sending 0x7A = 0111 1010 from the most significant bit, after 8 shifts QA = 0 (e), QB = 1 (g), QC = 0 (f), QD = 1 (a),
QE = 1 (b), QF = 1 (c), QG = 1 (d), so a, b, c, d and g light (the digit 3). 8 bits at 1 MHz take 8 µs, which matches the 16 transitions (8 rising edges) of SCLK in Fig. 3.

## Sources

Original work. Instrument names and operation from the WaveForms help (the SPI section of Protocol, and Logic) and Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer).

See also: [Texas Instruments SN74HC595 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf), [Shift register (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/シフトレジスタ)
