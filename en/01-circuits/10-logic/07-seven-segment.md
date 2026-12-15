---
book: circuits
chapter: 10
id: 10-7
title: Seven-Segment Display and Decoder (4511)
tier: 100
source: 自作
board: PF
ja: b01991e7564d974a75d43a9373c9f7abcc32125a
---

# 10-7 Seven-Segment Display and Decoder (4511)

A seven-segment LED is a display that shows digits by lighting different ones of 7 bar-shaped LEDs
(segments a to g) arranged in a figure 8. Binary numbers as they are are hard for people to read, so an IC that turns them
into digit shapes (a decoder) is placed in between.

The CD4511 is an IC that converts 0 to 9 written as 4 binary digits (BCD: one decimal digit written as 4 binary digits)
into the "shapes of 0 to 9" on a seven-segment display. Connect the outputs of the binary counter of 10-4 here
and you get a display that shows the number directly. This exercise first feeds BCD straight in with switches
to check how the decoder works on its own.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/07-seven-segment.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Converting BCD to seven segments with a CD4511
parts:
  VCC: vcc 17,1 5V
  SWA: switch 17,1 17,3 l=$\mathrm{SW}_\mathrm{A}$
  RpdA: resistor 17,3 15,3 10k
  GA: ground 15,3
  VCC: vcc 13,1 5V
  SWB: switch 13,1 13,3 l=$\mathrm{SW}_\mathrm{B}$
  RpdB: resistor 13,3 11,3 10k
  GB: ground 11,3
  VCC: vcc 9,1 5V
  SWC: switch 9,1 9,3 l=$\mathrm{SW}_\mathrm{C}$
  RpdC: resistor 9,3 7,3 10k
  GC: ground 7,3
  VCC: vcc 5,1 5V
  SWD: switch 5,1 5,3 l=$\mathrm{SW}_\mathrm{D}$
  RpdD: resistor 5,3 3,3 10k
  GD: ground 3,3
  U1: ic 20,8 CD4511B
  VCC: vcc 20,4 5V
  GU1: ground 20,11
  Ra: resistor 36,11 36,13 330
  Rb: resistor 34,11 34,13 330
  Rc: resistor 32,11 32,13 330
  Rd: resistor 30,11 30,13 330
  Re: resistor 28,11 28,13 330
  Rf: resistor 26,11 26,13 330
  Rg: resistor 24,11 24,13 330
  DS1: seg7 41,17
  GCOM: ground 38,20
wires:
  # Power: VDD (PIN 16), LT (PIN 3), BL (PIN 4) to +5V; VSS (PIN 8), LE (PIN 5) to GND
  - U1.VDD |- 19.5,4
  - U1.LT |- 20,4
  - U1.BL |- 20.5,4
  - 19.5,4 -- 20,4 -- 20.5,4
  - U1.VSS |- 20,11
  - U1.5 |- 20.5,11
  - 20,11 -- 20.5,11
  # Inputs: SWA to SWD to BCD A to D (D at the far left)
  - U1.INA -| 17,3
  - U1.INB -| 13,3
  - U1.INC -| 9,3
  - U1.IND -| 5,3
  # Outputs a to g: down through the current-limiting resistors (Ra to Rg) to DS1
  - U1.Oa -| 36,11
  - 36,13 |- DS1.a
  - U1.Ob -| 34,11
  - 34,13 |- DS1.b
  - U1.Oc -| 32,11
  - 32,13 |- DS1.c
  - U1.Od -| 30,11
  - 30,13 |- DS1.d
  - U1.Oe -| 28,11
  - 28,13 |- DS1.e
  - U1.Of -| 26,11
  - 26,13 |- DS1.f
  - U1.Og -| 24,11
  - 24,13 |- DS1.g
  - DS1.COM1 -| 38,20
  - DS1.COM2 -| 38,20
notes:
  - text 1,21 small left: "VDD is PIN 16 (+5V), VSS is PIN 8 (GND)"
  - text 1,22 small left: "LT (PIN 3) and BL (PIN 4) tied to +5V, LE (PIN 5) to GND"
style:
  grid: off
  pitch: 1.2
```

</details>

- SWA to SWD are BCD A (LSB, ones place) to D (MSB, eights place). Open gives 0, closed gives 1
  (the pull-down resistors set the input to 0 V when the switch is open)
- LT̄ (PIN 3) and BĪ (PIN 4) are tied to +5 V. Both are active-low (10-2) test pins:
  pulling LT̄ to GND lights all segments (lamp test), and pulling BĪ to GND blanks them all.
  They are not used here, so they are disabled
- LE (PIN 5) is tied to GND. While LE = 0, the present BCD goes straight to the display (transparent).
  Setting LE to H freezes the display as it is at that moment (a latch, 10-2). The D flip-flop of 10-5
  takes in a value only at the instant of the rising edge of the clock; LE differs in that it stays
  transparent the whole time it is L
- When the BCD is 10 to 15 (1010 to 1111), the 4511 lights no segment
  (it blanks the display as an invalid code). This is a property peculiar to the 4511, which is made only for showing digits
- The outputs (PIN 9 to 15, segments a to g) source current in the direction that lights a segment when H. So DS1 is
  a common-cathode part (one with the cathodes of all segment LEDs gathered on the shared pins COM1 and COM2),
  and COM goes to GND. A common-anode part (the anodes are shared) is the other way round and does not light
- Each segment is an LED, so, like the LED of 1-1, it needs a resistor that sets the current.
  One resistor, Ra to Rg (330 Ω), is put in series with each output (the 7 in the middle of Fig. 1). If the resistors
  are left out and the segments are connected directly, only the inside of the 4511's outputs sets the current, and excessive current flows through both
  the segments and the 4511
- The output of the 4511 when H is a little less than 1 V below the 5 V supply. Typical datasheet values are
  4.25 V at 5 mA and 4.10 V at 10 mA on a 5 V supply, so V<sub>OH</sub> ≈ 4.2 V is used here.
  The forward voltage V<sub>F</sub> of a segment is about 2.0 V for a red seven-segment display (check it in the datasheet of
  the part you use). The current of one segment is
  I = (V<sub>OH</sub> − V<sub>F</sub>) / R = (4.2 V − 2.0 V) / 330 Ω ≈ 6.7 mA (calculated value).
  This is within 5 to 10 mA. Even an estimate at 5 V, assuming the output does not drop,
  gives (5 V − 2.0 V) / 330 Ω ≈ 9.1 mA, which does not exceed 10 mA. 330 Ω is an E24 value
- The current is largest when "8" is shown and all 7 segments are lit:
  7 × 6.7 mA ≈ 47 mA (7 × 9.1 mA ≈ 64 mA even when estimated at 5 V). Adding the 4 pull-down resistors
  (0.5 mA each when closed) still gives less than 70 mA. There is also plenty of margin to the 4511's
  limit of 25 mA per output. How the current is handled on the board is described with Fig. 2

## Wiring diagram

There are 7 outputs (a to g), and on a breadboard the wires overlap and cannot be followed. With this much wiring, the circuit is built on a perfboard.
The 7 wires to the seven-segment display have their pins in the opposite order to U1, so as they are, crossings cannot be avoided.
The current is about 50 mA (about 0.25 W at 5 V), which is within the guide for Supplies of the AD3 on USB power (1 W for both rails, 200 mA at 5 V).
However, the only instrument in this exercise is a multimeter, and no AD3 instrument is used. So the power comes from a separate 5 V source (a USB adapter), and the AD3 is not in the figure.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/perfboard/07-seven-segment.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
unused: [DS1.dp]
title: Fig. 2 On a perfboard (both sides, USB adapter power)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  back: on
parts:
  PSU:
    type: device
    at: c-1
    label: 5V USB adapter
    pins: [+5V, GND]
  U1: dip16 s17 r90 CD4511B
  DS1: seg7 z15
  Rf: resistor t16 v16 330
  Rg: resistor w15 y15 330
  Ra: resistor t14 v14 330
  Rb: resistor w13 y13 330
  Rc: resistor t12 v12 330
  Rd: resistor w11 y11 330
  Re: resistor t10 v10 330
  SWB: switch c21 f21
  RpdB: resistor g21 g18 10k
  SWC: switch n15 k15
  RpdC: resistor k14 h14 10k
  SWD: switch c12 f12
  RpdD: resistor f11 f8 10k
  SWA: switch c6 f6
  RpdA: resistor f5 f2 10k
notes:
  - text aa17: DS1 5161AS
wires:
  # Power (+ on column C at the left edge and row 25 at the top, GND on row 2 at the bottom)
  - PSU.+5V -- c2 red
  - c2 -- c6 red
  - c6 -- c12 red
  - c12 -- c21 red
  - c21 -- c25 red
  - c25 -- n25 red
  - n25 -- s25 red
  - s25 -- s17 red
  - n25 -- n15 red
  - n15 -- p15 red
  - p15 -- p14 red
  - PSU.GND -- d2 black
  - d2 -- f2 black
  - f2 -- g2 black
  - g2 -- p2 black
  - p2 -- ab2 black
  - ab2 -- ae2 black
  - ae16 -- ae2 black
  - ab16 -- ae16 black
  - ab15 -- ab16 black
  - ab9 -- ab2 black
  # LE and VSS to GND
  - p13 -- h13 black
  - h13 -- g13 black
  - g13 -- g8 black
  - g8 -- g2 black
  - p10 -- p2 black
  - g18 -- g13 black
  - h14 -- h13 black
  - f8 -- g8 black
  # Inputs
  - f21 -- g21 gray
  - g21 -- m21 gray
  - m21 -- m17 gray
  - m17 -- p17 gray
  - p16 -- k16 pink
  - k16 -- k15 pink
  - k15 -- k14 pink
  - "f12 -- p12 #00aaaa"
  - "f12 -- f11 #00aaaa"
  - "p11 -- h11 #c8a000"
  - "h11 -- h6 #c8a000"
  - "h6 -- f6 #c8a000"
  - "f6 -- f5 #c8a000"
  # Outputs
  - s16 -- t16 yellow
  - s15 -- w15 orange
  - s14 -- t14 green
  - s13 -- w13 blue
  - s12 -- t12 purple
  - s11 -- w11 brown
  - s10 -- t10 white
  - v16 -- aa16 yellow
  - aa16 -- aa15 yellow
  - y15 -- z15 orange
  - v14 -- ac14 green
  - ac14 -- ac15 green
  - y13 -- ad13 blue
  - ad13 -- ad15 blue
  - v12 -- ac12 purple
  - ac12 -- ac9 purple
  - y11 -- aa11 brown
  - aa11 -- aa9 brown
  - v10 -- y10 white
  - y10 -- y9 white
  - y9 -- z9 white
```

</details>

- The perfboard is a 7×9 cm board (1.6 mm FR-4) laid sideways. On a 5×7 cm board, once the outer row of holes and the power strips are kept free, the 4 input sets and the 7 output wires cannot be placed far enough apart for the wires not to overlap.
  The addresses follow the board's printing: letters are columns (A to AE from the left; the edge copper is 0 on the left and AF on the right), and numbers are rows (1 to 26 from the bottom).
  From the left, the inputs (switches and 10 kΩ), U1, Ra to Rg and DS1 are placed in that order, so the signal flows from left to right
- U1 (CD4511B) stands vertically with the notch at the top. Column P on the left is PIN 1 (INB, P17) to PIN 8 (VSS, P10) from the top, and column S on the right is PIN 16 (VDD, S17) to PIN 9 (Oe, S10) from the top
- The power comes from the 5 V USB adapter at the lower left. +5 V (red) climbs column C at the left edge from C2 to C25, runs right along row 25, and comes down column S to VDD (S17).
  From N25 on the way, it runs down column N to N15 and is distributed to LT and BL (P15, P14). The + side of the switches is column C for SWB, SWD and SWA (C21, C12, C6), and the bottom end of column N (N15) for SWC
- GND (black) is row 2 at the bottom (D2 to AE2). LE (P13) runs left along row 13 to G13 and goes down column G to G2. VSS (P10) goes down column P to P2.
  For the lower pins of the pull-downs, RpdB (G18) joins column G down to G13, RpdC (H14) joins H13, RpdD (F8) joins G8, and RpdA (F2) is inserted straight into row 2.
  COM2 of DS1 (AB15) goes out from AB16 to the right along row 16 and down column AE, and COM1 (AB9) goes down column AB; both reach row 2
- The input switches are placed along the left edge, and colored wires carry the signal from the node between each switch and its 10 kΩ to the inputs of U1.
  Gray (INB) runs from the node of SWB (C21 to F21) along row 21 to M21, down column M to M17 and to P17 (RpdB is G21 to G18).
  Pink (INC) runs from the node K15 of SWC (K15 to N15) through K16 and along row 16 to P16 (RpdC is K14 to H14).
  Light blue (IND) runs from the node F12 of SWD (C12 to F12) along row 12 to P12 (RpdD is F11 to F8).
  Gold (INA) runs from the node F6 of SWA (C6 to F6) to H6, up column H to H11 and along row 11 to P11 (RpdA is F5 to F2)
- The outputs through Ra to Rg each run right, one row each, from the right-hand column of U1. So that the text of adjacent rows does not overlap, Rf, Ra, Rc, Re and Rg, Rb, Rd are staggered in two columns.
  The wires are drawn in the colors of the real insulation (f yellow, g orange, a green, b blue, c purple, d brown, e white)
- DS1 is a 5161AS (common cathode). The upper row (row 15) is g, f, COM2, a, b from the left (Z15 to AD15), and the lower row (row 9) is e, d, COM1, c, dp from the left (Z9 to AD9). dp is not used (it is listed in `unused:` to remove it from the ERC "not connected" report)
- DS1 has pins only in its upper and lower rows, and the holes between are empty. The 4 wires a, b, c and d run under DS1 on the solder side
  to the pins a and b in the upper row and c and d in the lower row. f, g and e run outside DS1
- Every crossing is a place where a signal wire crosses a power branch with insulated wire. Gray (INB) and pink (INC) cross the + on column N (the branch to LT and BL),
  and light blue (IND) and gold (INA) cross the GND on column G (the wire from LE).
  LT and BL (+) and LE (GND) sit between the input pins, so with this pin order the input wires have to cross these two
- The current through the perfboard is at most about 47 mA for the 7 segments (the estimate from the schematic) plus about 2 mA in the pull-downs, about 50 mA in total
  (7 × 9.1 mA ≈ 64 mA even when estimated at 5 V). This is well within the perfboard limits (500 mA per wire or land, 2 A for the whole perfboard).
  Use a USB adapter rated at 500 mA or more

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | BCD → seven-segment decoder | CD4511 (DIP-16) |
| DS1 | seven-segment LED (red, common cathode) | 5161AS or similar. V<sub>F</sub> about 2.0 V |
| Ra to Rg | resistor (1/4 W), segment current limiting | 330 Ω × 7 |
| RpdA to RpdD | resistor (1/4 W), pull-down | 10 kΩ × 4 |
| SWA to SWD | slide switch or toggle switch | 4 |
| — | power supply | 5 V USB adapter (500 mA or more). The only instrument is a multimeter and the AD3 is not used, so the power also comes from a USB adapter |

## Instrument settings

The only instrument is a multimeter. The power supply is a 5 V USB adapter, and the AD3 is not used (it has no instrument role here).
A circuit that turns the BCD set by switches into seven-segment shapes does not move in time,
and the display is decided by the input combination, so no oscilloscope or logic analyzer screen is included (what you look at is the shape on the display and the voltage measured with the multimeter).
With the multimeter on its DC voltage range, measure across a resistor such as Ra.

## Values to check

| D C B A | Decimal | Display |
| --- | --- | --- |
| 0 0 0 0 | 0 | **0** |
| 0 0 0 1 | 1 | **1** |
| 0 1 0 0 | 4 | **4** |
| 1 0 0 1 | 9 | **9** |
| 1 0 1 0 | 10 | **blank** (invalid code) |
| 1 1 1 1 | 15 | **blank** (invalid code) |

A closed switch is 1. Up to decimal 9 the usual digit shapes appear; at 10 and above all segments go out.
Measuring across the resistor (such as Ra) of a lit segment with the multimeter on its DC voltage range gives about 2.2 V,
and dividing by 330 Ω gives about 6.7 mA (calculated value).
If LE is disconnected from GND and reconnected to +5 V before the BCD is changed, the display stays unchanged
(it holds the previous value).

## Verification with LTspice

The decoding of the CD4511 (BCD → seven segments) is outside what SPICE handles and follows the truth table in the datasheet. Only the output stage is placed in `sim/07-seven-segment.cir` (an assumed output resistance of 100 Ω and an assumed LED model; not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Across the resistor (330 Ω) of a lit segment | about 2.2 V | 2.31 V | Agrees (moves by about 10 % with the assumed output resistance) |
| Segment current | about 6.7 mA | 7.0 mA | Agrees |

</details>

## Sources

Original work.

See also: [TI CD4511B datasheet](https://www.ti.com/lit/ds/symlink/cd4511b.pdf), [Seven-segment display (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/7セグメントディスプレイ), [Decoder (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/デコーダ)
