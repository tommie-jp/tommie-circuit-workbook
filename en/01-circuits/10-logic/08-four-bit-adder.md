---
book: circuits
chapter: 10
id: 10-8
title: 4-Bit Adder (74HC283)
tier: 100
source: 自作
ja: 3d41cc250fedba564a552265a0c2e7a2145ad3ef
---

# 10-8 4-Bit Adder (74HC283)

Chaining 4 of the full adders of 10-3 (built by hand from XOR + AND + OR) gives a 4-bit adder.
The 74HC283 puts that into one IC. It computes A (4 bits) + B (4 bits) + the carry input C0 in a single chip,
including the propagation of the carry. With 4 bits it can add two numbers from 0 to 15.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/08-four-bit-adder.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Adding two 4-bit numbers with a 74HC283
parts:
  U1: ic 14,10 CD74HC283
  VCC: vcc 14,6 5V
  GU1: ground 14,13
  GC0: ground 11.5,12
  VCC: vcc 3,2 5V
  SA1: switch 3,2 6,2 l=$\mathrm{A1}$
  RA1: resistor 6,2 6,3 10k l=$R_\mathrm{A1}$
  GA1: ground 6,3
  VCC: vcc 3,4 5V
  SB1: switch 3,4 6,4 l=$\mathrm{B1}$
  RB1: resistor 6,4 6,5 10k l=$R_\mathrm{B1}$
  GB1: ground 6,5
  VCC: vcc 3,6 5V
  SA2: switch 3,6 6,6 l=$\mathrm{A2}$
  RA2: resistor 6,6 6,7 10k l=$R_\mathrm{A2}$
  GA2: ground 6,7
  VCC: vcc 3,8 5V
  SB2: switch 3,8 6,8 l=$\mathrm{B2}$
  RB2: resistor 6,8 6,9 10k l=$R_\mathrm{B2}$
  GB2: ground 6,9
  VCC: vcc 3,10 5V
  SA3: switch 3,10 6,10 l=$\mathrm{A3}$
  RA3: resistor 6,10 6,11 10k l=$R_\mathrm{A3}$
  GA3: ground 6,11
  VCC: vcc 3,12 5V
  SB3: switch 3,12 6,12 l=$\mathrm{B3}$
  RB3: resistor 6,12 6,13 10k l=$R_\mathrm{B3}$
  GB3: ground 6,13
  VCC: vcc 3,14 5V
  SA4: switch 3,14 6,14 l=$\mathrm{A4}$
  RA4: resistor 6,14 6,15 10k l=$R_\mathrm{A4}$
  GA4: ground 6,15
  VCC: vcc 3,16 5V
  SB4: switch 3,16 6,16 l=$\mathrm{B4}$
  RB4: resistor 6,16 6,17 10k l=$R_\mathrm{B4}$
  GB4: ground 6,17
  RS1: resistor 26,13 26,14 330 l=$R_\mathrm{S1}$
  DS1: led 26,14 26,15 red l=$D_\mathrm{S1}$
  GS1: ground 26,15
  RS2: resistor 23.5,13 23.5,14 330 l=$R_\mathrm{S2}$
  DS2: led 23.5,14 23.5,15 red l=$D_\mathrm{S2}$
  GS2: ground 23.5,15
  RS3: resistor 21,13 21,14 330 l=$R_\mathrm{S3}$
  DS3: led 21,14 21,15 red l=$D_\mathrm{S3}$
  GS3: ground 21,15
  RS4: resistor 18.5,13 18.5,14 330 l=$R_\mathrm{S4}$
  DS4: led 18.5,14 18.5,15 red l=$D_\mathrm{S4}$
  GS4: ground 18.5,15
  RC4: resistor 16,13 16,14 330 l=$R_\mathrm{C4}$
  DC4: led 16,14 16,15 red l=$D_\mathrm{C4}$
  GC4: ground 16,15
wires:
  - U1.VCC |- 14,6
  - U1.GND |- 14,13
  # C0 (CIN) is tied to GND
  - U1.CIN -| 11.5,12
  - U1.A0 -| 11,2
  - 11,2 -- 6,2
  - U1.B0 -| 10.5,4
  - 10.5,4 -- 6,4
  - U1.A1 -| 10,6
  - 10,6 -- 6,6
  - U1.B1 -| 9.5,8
  - 9.5,8 -- 6,8
  - U1.A2 -| 6,10
  - U1.B2 -| 10,12
  - 10,12 -- 6,12
  - U1.A3 -| 10.5,14
  - 10.5,14 -- 6,14
  - U1.B3 -| 11,16
  - 11,16 -- 6,16
  - U1.S0 -| 26,13
  - U1.S1 -| 23.5,13
  - U1.S2 -| 21,13
  - U1.S3 -| 18.5,13
  - U1.COUT -| 16,13
notes:
  - text 16,16 blue center: C4
  - text 18.5,16 blue center: Sum4
  - text 21,16 blue center: Sum3
  - text 23.5,16 blue center: Sum2
  - text 26,16 blue center: Sum1
  - text 1,18 small left: "Box pins count from 0 (A0 is A1 in the text, S0 is Sum1)"
style:
  grid: on
  pitch: 1.2
```

</details>

- A1 to A4 (PIN 5, 3, 14, 12) and B1 to B4 (PIN 6, 2, 15, 11) are the 4-bit numbers
  A and B (1 is the lowest digit). Open switch gives 0, closed gives 1
- C0 (PIN 7, the carry input) is tied to GND (0). Replace it with a switch to try
  "a carry from the digit below" (the same role as Cin in 10-3)
- Σ1 to Σ4 (Σ is sigma) (PIN 4, 1, 13, 10; Sum1 to Sum4 in Fig. 1) are the sum, and C4 (PIN 9) is the carry output from the top digit.
  An answer of 16 or more, which Σ alone cannot show, appears on C4
- The pin names inside the IC box in Fig. 1 count from 0 (A0 to A3, B0 to B3, S0 to S3, CIN, COUT),
  so their numbers are one off from the names in the text (which count from 1, as in the datasheet).
  For example, A1 in the text is "05 A0" in the box. Match them by PIN number
- The answer is the same as chaining 4 stages of the full adder of 10-3 (ripple carry). Inside the IC,
  a circuit that computes the carries in advance (carry lookahead) makes it fast, and no carry wiring is needed outside

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/breadboard/08-four-bit-adder.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard, 74HC283 (DIO0-7 in, DIO8-12 read)
board: full
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, DIO9, DIO5, DIO1, DIO6, DIO2, DIO10, DIO3, DIO7, DIO11, DIO12, DIO0, DIO4, DIO8]
  U1: dip16 @ e30 74HC283
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t2 -- -b2 black
  - a30 -- +t30 red
  - j36 -- -b36 black
  - j37 -- -b37 black
  - g32 -- g28 yellow
  - g28 -- a28 yellow
  - h31 -- h27 yellow
  - h27 -- a27 yellow
  - i30 -- i26 yellow
  - i26 -- a26 yellow
  - g34 -- g39 yellow
  - g39 -- a39 yellow
  - h35 -- h40 yellow
  - h40 -- a40 yellow
  - i33 -- i41 yellow
  - i41 -- a41 yellow
  - AD.DIO9 -- a26 green [v45, h163]
  - AD.DIO5 -- a27 blue [v39, h139]
  - AD.DIO1 -- a28 blue [v33, h114]
  - AD.DIO6 -- a31 blue [v27, h130]
  - AD.DIO2 -- a32 blue [v21, h105]
  - AD.DIO10 -- a33 green [v15, h81]
  - AD.DIO3 -- a34 blue [v9, h56]
  - AD.DIO7 -- a35 blue [v3, h32]
  - AD.DIO11 -- a36 green
  - AD.DIO12 -- a37 green
  - AD.DIO0 -- a39 blue
  - AD.DIO4 -- a40 blue
  - AD.DIO8 -- a41 green
```

</details>

- **This figure replaces the 8 switches and 5 LED sets of the schematic with the DIO of the AD3**. Lining up 8 switches, 8 pull-downs and 5 LED sets on the breadboard makes the wiring too tangled to follow.
  With Patterns (inputs) and Logic (outputs) on the AD3, the same inputs are sent exactly in a fixed order and the results can be read on a time axis. If you want to build it with switches and LEDs, connect the pins as in Fig. 1
- U1 (74HC283) occupies columns 30 to 37. The notch is on the left, PIN 1 (Σ2, S1 in the box) is at the left end of the lower row (row f, column 30), and PIN 16 (VCC) at the left end of the upper row
- The power supply is Supplies on the AD3. V+ (red) is set to 3.3 V, and GND (black) goes to GND. VCC (PIN 16) goes to the top + rail (3.3 V), and GND (PIN 8) and C0 (PIN 7, CIN in the box) to the GND at the bottom
- DIO0 to 3 (blue) of the AD3 are the inputs A1 to A4, and DIO4 to 7 (blue) are B1 to B4. DIO8 to 11 (green) read the outputs Σ1 to Σ4, and DIO12 (green) reads C4.
  The pins of the lower block (PIN 1 to 6) are led by yellow wires to free columns on the left and right, carried up and connected to the DIO of the AD3
- The pin names in the box count from 0 (A0 is A1 in the text), so DIO0 of the AD3 = A1 in the text = PIN 5 of U1. The lane names A0 to A3 in the logic figure (Fig. 3) count the same way
- The current through the breadboard is only the few µA of the 74HC283 itself and the DIO inputs, a few mA at most. This is well within the guide for Supplies of the AD3 on USB power (1 W for both rails, 200 mA at 5 V) and within the breadboard limits (200 mA per hole, 500 mA for the whole breadboard).
  The DIO output of the AD3 is at most 3.3 V (check the specification of your model).
  In table 5.4 of the TI datasheet (CD54HC283 / CD74HC283, SCHS176E), the minimum of V<sub>IH</sub>, the voltage an input reads as H, is
  3.15 V at V<sub>CC</sub> = 4.5 V and 4.2 V at 6 V (25 °C). There is no 5 V column, but 5 V lies between 4.5 V and 6 V, so the value is higher than 3.15 V,
  and an H of 3.3 V is not enough. **A 74HC283 on 5 V does not work reliably from a 3.3 V DIO**.
  So in Fig. 2, V+ of Supplies on the AD3 is lowered to 3.3 V and the 74HC283 runs on 3.3 V (the supply range of the HC type is 2 to 6 V).
  There is no 3.3 V column in the table either, but the value lies between 1.5 V at 2 V and 3.15 V at 4.5 V (it can be estimated as 0.7 times V<sub>CC</sub>, about 2.3 V), so the 3.3 V H of the DIO is well above V<sub>IH</sub> (estimate).
  The DIO also has no trouble reading the outputs of the 74HC283 (H is about 3.3 V).
  The switch version of Fig. 1 can stay at 5 V, because its inputs rise to the same voltage as the supply.

## Instrument settings

The instruments are Supplies (the power supply), Patterns (the signal source for the inputs A and B) and Logic (to watch the outputs Σ and C4) on the AD3. Addition is a circuit whose answer is decided by each of the 4 input combinations,
and the waveform in time has no meaning in itself, so a logic analyzer screen is used rather than an oscilloscope, lining up the input and output bits.

| Item | Value |
| --- | --- |
| Supplies | V+ at 3.3 V (so that the H of the DIO exceeds V<sub>IH</sub> of the 74HC283, as explained above), turn on Master Enable |
| Patterns | Send DIO0 to 3 (A1 to A4) and DIO4 to 7 (B1 to B4) in order as Custom numbers, every 0.5 s. A = 5, 9, 9, B = 3, 1, 9 |
| Logic | Show DIO0 to 12. Group A (DIO0 to 3), B (DIO4 to 7) and Σ (DIO8 to 11) into decimal buses. Sampling 1 kHz, time 150 ms/div (1.5 s in all) |
| Cursors | X1 = 0.25 s (5 + 3), X2 = 1.25 s (9 + 9) |

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/logic/08-four-bit-adder.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Sums 8, 10, 2, C4 is 1 only for 9+9 (calc.)
device: ad3
time: 150ms/div
sample: 1kHz
signals:
  CLK: dio15 clock 2Hz
  A: dio0..dio3 counter on CLK rising sequence 5 9 9
  B: dio4..dio7 counter on CLK rising sequence 3 1 9
  S: dio8..dio11 counter on CLK rising sequence 8 10 2
  C4: dio12 edges 0s=0 1s=1 1.5s=0
buses:
  A: A3..A0 dec
  B: B3..B0 dec
  Sum: S3..S0 dec
cursors: [0.25s, 1.25s]
trigger: CLK rising at 0s
```

</details>

- Fig. 3 is an ideal shape made by calculation, not a measurement. C0 is tied to GND, so it shows 3 cases (rows 1 to 3 of the table in "Values to check" below). Try row 4 (C0 = 1) by disconnecting C0 from GND and reconnecting it to the power supply (+)
- At X1 (0.25 s), A = 5, B = 3, Σ = 8 and C4 = 0. At X2 (1.25 s), A = 9, B = 9, Σ = 2 and C4 = 1. 18 − 16 = 2 remains on Σ, and the 16 appears on C4
- Lanes S0 to S3 correspond to Σ1 to Σ4, and A0 to A3 to A1 to A4. CLK is a marker that shows where the 3 changes fall, and is not connected to the breadboard (it is the internal clock of Patterns)

## Values to check

A closed switch is 1. Σ1 to Σ4 and C4 are 1 when their LEDs (DS1 to DS4, DC4) are lit.

| A (4 bits) | B (4 bits) | C0 | Sum (decimal) | Σ4Σ3Σ2Σ1 | C4 |
| --- | --- | --- | --- | --- | --- |
| 0101 (5) | 0011 (3) | 0 | 8 | 1000 | 0 |
| 1001 (9) | 0001 (1) | 0 | 10 | 1010 | 0 |
| 1001 (9) | 1001 (9) | 0 | 18 | 0010 | **1** |
| 0111 (7) | 0001 (1) | 1 | 9 | 1001 | 0 |

Row 3 (9+9=18) is an answer that 4 bits (0 to 15) cannot show: only 18−16=2 remains on Σ,
and the 16 that overflowed appears on C4. Row 4 is an example with C0 set to 1: 1 is added to 7+1, giving 9
(disconnect C0 from GND and reconnect it to the power supply (+)).

## Verification with LTspice

The inside of the 74HC283 is outside what SPICE handles, so the arithmetic of the addition, S = (A + B + C0) mod 16 and C4 = (A + B + C0) ≥ 16, was computed by .meas in `sim/08-four-bit-adder.cir` and checked.

<details><summary>Results table</summary>

| A | B | C0 | Sum (text) | Sum (arithmetic) | Σ (text) | Σ (arithmetic) | C4 (text / arithmetic) | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 5 | 3 | 0 | 8 | 8 | 1000 | 1000 | 0 / 0 | Agrees |
| 9 | 1 | 0 | 10 | 10 | 1010 | 1010 | 0 / 0 | Agrees |
| 9 | 9 | 0 | 18 | 18 | 0010 | 0010 (2) | 1 / 1 | Agrees |
| 7 | 1 | 1 | 9 | 9 | 1001 | 1001 | 0 / 0 | Agrees |

</details>

## Sources

Original work.

See also: [TI CD74HC283 datasheet](https://www.ti.com/lit/ds/symlink/cd74hc283.pdf), [Adder (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/加算器)
