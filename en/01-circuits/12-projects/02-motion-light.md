---
book: circuits
chapter: 12
id: 12-2
title: Motion-Sensing Light — PIR + CdS + MOSFET
tier: 100
source: 自作
board: PF
era: 今
ja: c3235b88df1ea65319a12e0d2b4fd1343218e5bc
---

# 12-2 Motion-Sensing Light — PIR + CdS + MOSFET

Combine the PIR (motion) module of 8-6 and the same CdS darkness detection as 8-1 with an AND gate (10-1)
to make a practical motion-sensing light that "comes on when someone moves in the dark". It brings together on one board the parts learned in the chapters so far:
a sensor, logic and a MOSFET switch.
The output of the PIR module is 3.3 V, so the logic ICs are also run from a 3.3 V supply (called VL below) made with a zener diode (5-2),
to match the voltages.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/circuit/02-motion-light.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 PIR + CdS (dark) through AND to a MOSFET
parts:
  VCC5: vcc 2,2 5V
  Rz: resistor 2,2 2,4 330
  Dz: zener 2,6 2,4 3V3
  GDz: ground 2,6
  VL: vcc 5,3 3.3V
  VL: vcc 3.5,4 3.3V
  CDS1: photoresistor 5,3 5,5 l=$\mathrm{CdS}$
  R1: resistor 5,5 5,7 10k
  GR1: ground 5,7
  U1A: not 9,5 CD40106
  U3:
    type: device
    at: 8,10
    label: PIR module
    pins: [VCC, OUT, GND]
    turn: mirror
  VCC5: vcc 11,9 5V
  GPIR: ground 11,11
  U2A: and 14,7 CD4081
  Rg: resistor 16,7 18,7 220
  Rgpd: resistor 18,7 18,9 100k
  GRgpd: ground 18,9
  Q1: nmos-e 20,6.9
  GQ1: ground 20,8
  VCC5: vcc 20,2 5V
  RLED: resistor 20,2 20,4 330 l=$R_\mathrm{LED}$
  DLED: led 20,4 20,5 red l=$D_\mathrm{LED}$
wires:
  - 2,4 -- 3.5,4
  - 5,5 -- 7,5
  - 7,5 |- U1A.in
  - U1A.out -- 12,5
  - 12,5 |- U2A.a
  - U3.OUT -| 12,10
  - 12,10 |- U2A.b
  - U3.VCC -| 11,9
  - U3.GND -| 11,11
  - U2A.out -- 16,7
  - 18,7 -| Q1.G
  - Q1.S -- 20,8
  - 20,5 -- Q1.D
notes:
  - text 4,3 blue: "VL"
  - text 7,4 blue: "H when dark"
  - text 12.5,9 blue: "H on motion"
  - text 15,6 blue: "Both H, LED on"
  - text 1,13 small left: "U1A, U2A VDD (PIN 14) to VL (+3.3V), VSS (PIN 7) to GND"
  - text 1,14 small left: "Unused inputs to GND, U1 3,5,9,11,13, U2 5,6,8,9,12,13"
style:
  grid: on
  pitch: 1.2
```

</details>

- Fig. 1 draws the gates as logic symbols. U1A is the first gate of the CD40106 (PIN 1→2) and U2A the first gate of the CD4081
  (PIN 1, 2→3); the pin numbers on the symbols are the PIN numbers. VL is shown as a power symbol (+3.3 V),
  and symbols with the same name are connected
- Making VL (3.3 V): a simple shunt supply of Rz (330 Ω) and Dz (a 3.3 V zener)
  (the zener sits in parallel with the load and holds the voltage). Zener current = (5 V − 3.3 V) / 330 Ω
  ≈ 5.2 mA. The 40106 and 4081 are CMOS and draw only a few µA, so almost all of this current
  flows through the zener and holds the voltage
- The CD40106 (a Schmitt inverter, the IC used in 3-8) detects darkness. The divider of the CdS (on the VL side) and
  R1 (10 kΩ, on the GND side) goes through one Schmitt inverter. The darker it is
  (the higher the CdS resistance), the lower the voltage at the divider point, and the inverter output
  inverts this to H (dark = H)
- The CD4081 (AND, the IC used in 10-1) combines the two conditions. Only when both the 40106
  output (dark = H) and the PIR module output (motion = H) are present does
  the AND output go H
- The PIR module is an HC-SR501 or equivalent. Its output is fixed at 3.3 V whatever the supply voltage.
  The 40106 and 4081 run from VL (3.3 V), so the output matches their threshold
  (V<sub>IH</sub>, the lowest input voltage accepted as H). If the 40106 and 4081 were run from 5 V (VCC5),
  the 3.3 V output of the PIR would not reach V<sub>IH</sub> of CMOS running at 5 V (rough guide 3.5 V),
  and the circuit could misbehave (the pitfall of driving 5 V CMOS from a 3.3 V output)
- The AND output (H, at VL = 3.3 V) goes through Rg (220 Ω) to the gate of Q1 (2N7000).
  Rgpd (100 kΩ) is a pull-down that keeps the gate from floating.
  With 3.3 V on the gate, the 2N7000 does not turn fully on (R<sub>DS(on)</sub>, the drain-source resistance when on,
  is higher than when driven with 5 V). Even so, for the current of a night-light LED
  (calculated value about 9.1 mA) it does no real harm. But the threshold of the 2N7000 (the gate voltage at which it starts
  to turn on) varies from 0.8 to 3 V, so with a part near the upper limit the LED is dim (rough guide)
- Connect unused inputs to GND. Only 1 of the 6 gates of the 40106 and 1 of the 4 gates of the 4081
  are used. A floating CMOS input swings on its own, draws current, and can even
  oscillate (10-1). All inputs of the unused gates (PIN 3, 5, 9, 11 and 13 of the 40106; PIN 5, 6, 8,
  9, 12 and 13 of the 4081) are connected to GND (written below the drawing in Fig. 1, drawn as wires in Fig. 2). Output pins can be left
  open
- On the PIR module itself, potentiometers on its board adjust the sensitivity and the hold time (how long the output stays H after motion is detected),
  and a jumper sets retriggering (whether more motion during H extends the time)
  (module specification)

## Building it on a perfboard

It is kept as a finished project, so it is built on a perfboard rather than a breadboard.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/perfboard/02-motion-light.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  h: 1.6mm
  material: FR-4
  slots: on
title: Fig. 2 Building it on a perfboard (component side)
unused: [U1.H, U1.I, U1.J, U1.K, U1.L, U2.K, U2.L, U2.M]
points:
  PWR: a17
  GND: a1
parts:
  PIR:
    type: device
    at: m23
    label: PIR
    pins: VCC OUT GND
  Rz: resistor a17 a15 330
  Dz: zener b13 b15 3V3
  CDS1: photoresistor d15 d13
  R1: resistor d10 d7 10k
  U1: dip14 f13 CD40106
  U2: dip14 o13 CD4081
  Rg: resistor q9 q6 220
  Rgpd: resistor o6 o3 100k
  Q1: transistor s4 s5 s6 2N7000
  RLED: resistor w17 w15 330
  DLED: led w14 w12 red i=9.1mA vf=2.0V
wires:
  # Rails: 5V (row 17, red), VL 3.3V (row 15, orange), GND (row 1, black)
  - PWR -- m17 red
  - m17 -- w17 red
  - a15 -- b15 orange
  - b15 -- d15 orange
  - d15 -- f15 orange
  - f15 -- o15 orange
  - GND -- b1 black
  - b1 -- d1 black
  - d1 -- m1 black
  - m1 -- o1 black
  - o1 -- u1 black
  - u1 -- v1 black
  - v1 -- x1 black
  # Anode of Dz and bottom end of R1 to GND
  - b13 -- b1 black
  - d7 -- d1 black
  # Darkness divider (CDS1, R1) to PIN 1 of U1
  - d13 -- d10
  - d10 -- f10
  # PIN 14 (VDD) of U1 and U2 to VL
  - f15 -- f13 orange
  - o15 -- o13 orange
  # Unused inputs of U1 (40106): PIN 13, 11, 9 (top row) on row 14, PIN 3, 5 (bottom row) on row 9, joined with PIN 7 and down column M to GND
  - g13 -- g14 black
  - i13 -- i14 black
  - k13 -- k14 black
  - g14 -- i14 black
  - i14 -- k14 black
  - k14 -- m14 black
  - m14 -- m9 black
  - h10 -- h9 black
  - j10 -- j9 black
  - l10 -- l9 black
  - h9 -- j9 black
  - j9 -- l9 black
  - l9 -- m9 black
  - m9 -- m1 black
  # Unused inputs of U2 (4081): PIN 13, 12, 9, 8 (top row) on row 14, PIN 5, 6 (bottom row) on row 9, joined with PIN 7 and down column V to GND
  - p13 -- p14 black
  - q13 -- q14 black
  - t13 -- t14 black
  - u13 -- u14 black
  - p14 -- q14 black
  - q14 -- t14 black
  - t14 -- u14 black
  - u14 -- v14 black
  - v14 -- v9 black
  - s10 -- s9 black
  - t10 -- t9 black
  - u10 -- u9 black
  - s9 -- t9 black
  - t9 -- u9 black
  - u9 -- v9 black
  - v9 -- v1 black
  # PIR: VCC to the 5V rail, GND around row 18 and column X to GND on row 1, OUT to PIN 1 of U2
  - PIR.VCC -- m17 red
  - PIR.GND -- o18 black
  - o18 -- x18 black
  - x18 -- x1 black
  - PIR.OUT -- n10 green
  - n10 -- o10 green
  # PIN 2 of U1 (H when dark) → PIN 2 of U2
  - g10 -- g8 blue
  - g8 -- p8 blue
  - p8 -- p10 blue
  # PIN 3 of U2 (AND output) → Rg → gate of Q1. Rgpd pulls the gate to GND
  - q10 -- q9 yellow
  - q6 -- q5
  - q5 -- s5
  - q6 -- o6
  - o3 -- o1 black
  # Q1: source to GND, drain to the cathode of DLED
  - s4 -- u4 black
  - u4 -- u1 black
  - s6 -- w6
  - w6 -- w12
  - w15 -- w14
```

</details>

- The perfboard is a 5×7 cm perfboard placed landscape, 24 columns × 18 rows (with pads to the edge, 1.6 mm thick
  FR-4). The addresses follow the printing on the board: letters are columns (A to X from the left), numbers are rows (1 to 18 from the bottom). Rather than standing the DIP14s
  upright, both are laid side by side lengthwise, the wires that gather the unused inputs run above (row 14) and below (row 9) the DIPs,
  and the wires down to GND are limited to one column just right of each of U1 and U2 (columns M and V), so it fits on 5×7 cm.
  The output stage (Rg, Rgpd, Q1) sits below U2
- The view is from the component side. One rail each runs for 5 V (PWR) along row 17 (red), VL (3.3 V) along row 15 (orange) and GND along
  row 1 at the bottom (black), and the parts are fed vertically from them. The supply comes in at a17 and a1 at the left end.
  The top row, row 18, is kept free to carry the GND of the PIR round to row 1
- Rz (a17 to a15) runs from the 5 V rail to the VL rail, and Dz (b13 to b15, cathode up) runs from VL down
  column B to GND. This makes VL (3.3 V), which row 15 distributes to PIN 14 of U1 and U2 (f13 and o13) and
  to CDS1 (d15 to d13). From the bottom end of CDS1, d13, the wire goes down column D and splits at d10 to R1 (d10 to d7, GND at the bottom) and
  PIN 1 of U1 (f10)
- A DIP14 is arranged as "PIN 14 to 8 on the anchor row and PIN 1 to 7 three rows below" (the perfboard
  rule for DIPs). U1 (anchor f13) has PIN 14=f13, PIN 8=l13, PIN 1=f10, PIN 7=l10.
  U2 (anchor o13) has PIN 14=o13, PIN 8=u13, PIN 1=o10, PIN 7=u10
- PIN 2 of U1 (H when dark, g10) is carried by a blue wire to the right along row 8 and up column P to PIN 2 of U2 (p10).
  The OUT of the PIR (green) comes down to n10 and goes to PIN 1 of U2 at the next hole, o10
- The PIR sits off the perfboard (above, `m23`), and its 3 cable wires come straight down into holes:
  VCC to m17 (the 5 V rail), OUT to n10, and GND from o18 to the right along row 18 to x18, then down column X to x1 and the GND on row 1.
  GND goes around outside the right ends of the 5 V and VL rails, so the power rails do not cross each other (the pin order VCC, OUT, GND was chosen to suit the figure; check the real order on the PIR board)
- Unused inputs go to GND by black wires. PIN 13, 11 and 9 of U1 (g13, i13, k13) are gathered on row 14, PIN 3 and 5
  (h10, j10) and PIN 7 (l10) on row 9; the right end of row 14 (m14) and the right end of row 9 (m9) are joined by column M
  and taken down to row 1. PIN 13, 12, 9 and 8 of U2 (p13, q13, t13, u13) are gathered on row 14, PIN 5 and 6
  (s10, t10) and PIN 7 (u10) on row 9, and taken down to row 1 by column V. Nothing is connected to the output pins (PIN 4, 6, 8,
  10 and 12 of U1; PIN 4, 10 and 11 of U2) (they are deliberately unused, so they are listed in `unused:`)
- PIN 3 of U2 (AND output, q10) goes by a yellow wire to the top end of Rg (q9 to q6). From the bottom end of Rg (q6), row 5 carries it to the right to
  the gate of Q1 (s5), and from the same q6, row 6 goes to the left through Rgpd (o6 to o3) to
  GND on row 1
- Q1 (2N7000) stands with S, G, D in a vertical line (s4, s5, s6; S, G, D from the bottom). The source exits to the right on row 4 and
  goes down column U to GND; the drain is carried to the right along row 6 and up column W to the cathode of DLED (w12). The anode of DLED
  (w14) goes through RLED (w17 to w15) to the 5 V rail.
  Note: **verify on the real part. The onsemi 2007 edition drawing shows S G D, while the 2022 edition table shows D G S. The pin names in the figures of this book follow the 2007 edition (S G D). Check the real part with a multimeter**
- The remaining crossings are all places where a signal wire crosses a power branch with insulated wire. The blue wire (PIN 2 of U1) crosses the GND on column M, the drain wire of Q1 crosses
  the GND on column V, and the OUT of the PIR (green) crosses the 5 V rail on row 17 and the VL rail on row 15. The first two arise because the wires that gather the unused inputs of U1 and U2
  to GND lie beyond the output pins; the OUT crossing arises because the PIR cable comes down from above into the middle of the board

## Values to check

Calculated values. VCC5 = 5 V (USB power). Measure voltages against GND with the multimeter on a DC voltage range.
No oscilloscope figure is included. What you check are DC voltages for each state, LED on or off, and the PIR output only becomes 3.3 V while it detects motion (the hold time is set by the potentiometer on the PIR board), so multimeter readings are enough. As a finished project it is powered by 5 V from a USB adapter, and the Analog Discovery 3 is not connected.
Make it dark by covering the CdS with your hand.

| Measure | Expected value |
| --- | --- |
| VL (zener voltage) | About 3.3 V (calculated value) |
| Zener current | About 5.2 mA ((5 V − 3.3 V) / 330 Ω) |
| Bright, nobody moving | LED off (40106 output L) |
| Dark, nobody moving | LED off (PIR-side input of the 4081 is L) |
| Dark, someone moving | LED on (both H) |
| Current in DLED | About 9.1 mA ((5 V − 2.0 V) / 330 Ω, red LED, calculated value) |

## Verification with LTspice

`sim/02-motion-light.cir` solves the simple shunt supply of Fig. 1 (R<sub>z</sub> and a 3.3 V zener) and the output stage (R<sub>g</sub>, R<sub>gpd</sub>, Q1, R<sub>LED</sub>, D<sub>LED</sub>).
The zener is a substitute for a 3.3 V part (BV = 3.25 V, assumed to give about 3.3 V at 5 mA rather than at 20 mA), Q1 is a substitute for the 2N7000 (the same as in 02-transistors/sim,
with V<sub>GS(th)</sub> swept over 1, 2.1 and 3 V), and the H level of the AND is taken as VL. These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| VL | about 3.3 V | 3.37 V | Agrees (depends on the model assumption) |
| Zener current | about 5.2 mA | 4.9 mA | Agrees (with VL at 3.37 V it drops to (5 − 3.37) / 330 Ω; at exactly 3.3 V it is 5.15 mA) |
| LED current (V<sub>GS(th)</sub> 2.1 V, gate 3.3 V) | about 9.1 mA | 8.86 mA (0.07 V across D-S) | Agrees (the text uses arithmetic with 0 V across D-S) |
| LED current (V<sub>GS(th)</sub> 1 V) | — | 8.96 mA | Agrees |
| LED current (V<sub>GS(th)</sub> 3 V, a part at the upper limit) | dim | 6.6 mA (0.83 V across D-S) | Agrees (about 30 % dimmer) |

</details>

The threshold of the 40106 that detects darkness has no data for a 3.3 V supply and is not modeled (out of scope). The CdS divider is the same arithmetic as in 11-3
(1.65 V at 10 kΩ indoors).

## Sources

Original work.

See also: [TI CD40106B datasheet](https://www.ti.com/lit/ds/symlink/cd40106b.pdf), [Motion sensor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/人感センサー), [Photoconductive cell (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/光導電セル)
