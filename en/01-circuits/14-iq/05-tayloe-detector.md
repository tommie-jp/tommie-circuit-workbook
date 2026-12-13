---
book: circuits
chapter: 14
id: 14-5
title: Tayloe Detector — Turning I/Q into Audio with a 74HC4052 (Direct Conversion)
tier: 200
source: 自作
board: BB
era: 今
ja: e82fca0daef2c70e31c68c1f07a9beaf35c72abd
---

# 14-5 Tayloe Detector — Turning I/Q into Audio with a 74HC4052 (Direct Conversion)

14-2 used two SA612s and made I and Q with two mixers whose LOs were shifted by 90°.
This exercise makes the same I and Q with **one analog switch and four capacitors**.
The circuit is called the **Tayloe detector** (Dan Tayloe's patent, 2001), and it was used as the front end of early SDRs such as the SoftRock.

Here the difference between the LO and the RF is made close to 0, and I and Q come out **directly at audio frequency**.
Because no intermediate frequency (IF) is used, this is called **direct conversion** (zero IF).

**How it works.** RF enters the common terminal AN of the 4-channel analog switch 74HC4052 through the resistor R1.
One LO period is split into four, and for each quarter period one of the four capacitors (C1–C4) is connected to AN.

- While connected, a capacitor charges through R1 toward the **average** of the RF over that quarter period.
  While disconnected, it holds its voltage
- If the RF has the same frequency as the LO, each capacitor picks up the same phase of the RF every time.
  The four capacitors settle at the values at 0°, 90°, 180° and 270°, which are DC
- If the RF is off from the LO by Δf (delta f), the phase that is picked up turns at a rate of Δf turns per second. The capacitor voltages
  move as a **sine wave at Δf**. This is the difference frequency: **the switch acts as a multiplier (mixer) and the capacitors as a low-pass filter**
- The difference between the 0° and 180° capacitors is **I**, and the difference between 90° and 270° is **Q**.
  Taking the difference cancels the 2.5 V bias and any swing that rides equally on all four, and doubles the amplitude

**Making the 4-phase LO with a 74HC74.** Turning the four switches in sequence needs square waves shifted by 90° each.
The RC-CR network of 14-1 only makes a 90° shift for a sine wave, so here it is done digitally.
W1 of the AD3 outputs a **1.992 MHz** square wave (0–5 V), and the two D flip-flops of a 74HC74 are made into a
**Johnson counter** (D of FF1 ← /Q of FF2, D of FF2 ← Q of FF1, common clock) that divides it by 4.

- The 74HC74 copies D to Q on the rising edge of CLK. Starting from Q1, Q2 = 0, 0,
  (Q1, Q2) cycles **00 → 10 → 11 → 01 → 00** with each clock (FF1 copies /Q2, and FF2 copies Q1)
- Q1 and Q2 are both **498 kHz, 50 % duty** square waves, and Q2 lags Q1 by one clock (502 ns, a quarter LO period = 90°)
- Connect **S0 ← Q1, S1 ← Q2**. (S1, S0) cycles 00 → 01 → 11 → 10, and
  the channel number (2·S1 + S0) goes **0 → 1 → 3 → 2**. The capacitors are connected in the order **A0 → A1 → A3 → A2**,
  and these are 0°, 90°, 180° and 270°
- So **I = A0 − A3, Q = A1 − A2**. Pairing them in number order as A0 − A2 and A1 − A3
  gives the differences of 0° and 270° and of 90° and 180°, which are not I and Q
- In this order only one select line changes per step (Gray code order). Since two lines never change at once,
  no other channel is connected for an instant at the moment of switching

**Frequencies.** LO = 1.992 MHz ÷ 4 = **498 kHz**. The RF is W2 at **499 kHz** (1 kHz above the LO).
I and Q become a **1 kHz tone**. W1 and W2 are made from the same clock inside the AD3, so the difference is exactly 1.000 kHz.

- **With W2 = 499 kHz, Q leads I by 90°; with 497 kHz it lags by 90°** (90° of 1 kHz is 250 µs (microseconds)).
  With I alone (one mixer), both are the same 1 kHz and cannot be told apart. This is the same story as 14-2;
  the IF of 14-2 (49.8 kHz) has become audio here
- With W2 at exactly 498.000 kHz the difference is 0, and I and Q are **DC** (zero IF). The values depend on the phase relation between W2 and the LO;
  changing the phase of W2 moves the pair of I and Q around a circle. Depending on which state the 74HC74 starts in at power-on,
  the phase reference shifts in steps of 90°

**Gain and low-pass corner.** Calculated values and LTspice (switch model, on-resistance R<sub>on</sub> 80 Ω (ohms)).

- Each capacitor picks up the average over a quarter period (90°), so a sine amplitude is multiplied by sin(π/4 (pi)) ÷ (π/4) = **0.900**.
  Taking the difference doubles it, for **1.80** in total
- Each capacitor is connected to R1 only a quarter of the time, so the time constant stretches by 4.
  The low-pass corner is f<sub>c</sub> = 1 ÷ (2π · 4 · (R1 + R<sub>on</sub>) · C) = 1 ÷ (2π · 4 · 1080 Ω · 10 nF) **≈ 3.7 kHz**
- With W2 at an amplitude of 0.25 V (0.5 Vpp), I and Q at 1 kHz are **each 0.434 V<sub>p</sub> (0.87 Vpp)**.
  That is **1.74 times (+4.8 dB)** the input, 1.80 lowered by the low-pass corner (0.965 at 1 kHz) (LTspice)
- At Δf = 4 kHz (W2 = 502 kHz) they are 0.305 V<sub>p</sub> (−3.1 dB), and at 10 kHz (508 kHz) 0.156 V<sub>p</sub> (LTspice).
  Above the audio band you want to receive, these capacitors alone attenuate the signal

**RF bias.** The 74HC4052 runs from a single 5 V supply (VEE and GND at 0 V), so the voltage at AN is kept within 0–5 V.
Adding an **offset of 2.5 V** to W2 so that it swings 2.25–2.75 V means no bias parts are needed. The four capacitors also charge to 2.5 V,
and since I and Q are differences, the 2.5 V cancels.

- **The B side is not used.** Tie BN (PIN 3) to GND and leave B0–B3 (PIN 1, 2, 4, 5) open.
  The B-side switch moves with the same S0 and S1 as the A side and only connects one open pin to GND, so nothing happens.
  These are not logic inputs, so leaving them floating does not risk a wandering input. E (PIN 6, active low) and VEE (PIN 7) also go to GND
- Tie 1CLR, 1PRE, 2CLR and 2PRE of the 74HC74 (active low) to 5 V, and leave the unused /1Q open
- The highest frequency on the breadboard is W1 at 1.992 MHz, within the breadboard range of this book (3 MHz or less).
  Keep the W1 wire and the CLK wires of the 74HC74 short

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/circuit/05-tayloe-detector.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Tayloe detector (74HC74 4-phase LO, 74HC4052 to 4 Cs)
parts:
  VCC: vcc 6,5 5V
  U1: ic 8,8 74HC74
  G2: ground 8,10
  W1: square 3.5,10 3.5,12 l=$\mathrm{W1}$
  G1: ground 3.5,12
  U2: ic 32,8 74HC4052
  VCC: vcc 32,4 5V
  G3: ground 31,12
  G11: ground 35.5,10
  C2: capacitor 17,12 17,14 10n
  G4: ground 17,14
  C3: capacitor 20,12 20,14 10n
  G5: ground 20,14
  C4: capacitor 23,12 23,14 10n
  G6: ground 23,14
  C1: capacitor 26,12 26,14 10n
  G7: ground 26,14
  M2: voltmeter 20,10 23,10 l=$\mathrm{CH2}$
  M1: voltmeter 20,16 23,16 l=$\mathrm{CH1}$
  R1: resistor 36,8 38,8 1k
  W2: sine 39,8 39,10 l=$\mathrm{W2}$
  G8: ground 39,10
  VCC: vcc 3,18 5V
  C5: capacitor 3,18 3,20 100n
  G9: ground 3,20
  VCC: vcc 7,18 5V
  C6: capacitor 7,18 7,20 100n
  G10: ground 7,20
wires:
  - 6,5 -- 9,5
  - 7,5 |- U1.VCC
  - 7.5,5 |- U1.1PRE
  - 8,5 |- U1.1CLR
  - 8.5,5 |- U1.2PRE
  - 9,5 |- U1.2CLR
  - U1.GND |- 8,10
  - U1.1CLK -| 3.5,8
  - 3.5,8 -- 3.5,9
  - U1.2CLK -| 3.5,9
  - 3.5,9 -- 3.5,10
  - U1./2Q -| 11,9
  - 11,9 -- 11,14 -- 1,14 -- 1,7.5
  - 1,7.5 -| U1.1D
  - U1.1Q -| 11.5,7.5
  - 11.5,7.5 -- 13,7.5
  - 13,7.5 -- 13,20
  - 11.5,7.5 -- 11.5,2 -- 2,2 -- 2,8.5
  - 2,8.5 -| U1.2D
  - U1.2Q -| 12,8.5
  - 12,8.5 -- 12,21
  - 13,20 -| U2.S0
  - 12,21 -| U2.S1
  - U2.VCC |- 32,4
  - 31,12 |- U2.GND
  - U2.VEE |- 31.5,12
  - U2.E |- 32,12
  - 31,12 -- 32,12
  - U2.BN -| 35.5,10
  - U2.A0 -| 17,6.5
  - 17,6.5 -- 17,11
  - 17,11 -- 17,12
  - U2.A1 -| 20,7
  - 20,7 -- 20,10
  - 20,10 -- 20,12
  - U2.A2 -| 23,7.5
  - 23,7.5 -- 23,10
  - 23,10 -- 23,12
  - U2.A3 -| 26,8
  - 26,8 -- 26,11
  - 26,11 -- 26,12
  - 17,11 -- 15.5,11 -- 15.5,16 -- 20,16
  - 23,16 -- 28,16 -- 28,11 -- 26,11
  - U2.AN -| 36,8
  - 38,8 -- 39,8
notes:
  - text 4,11 small left: 1.992 MHz
  - text 40,9 small left: 499 kHz
  - text 5,21 small center: Bypass (C5 for U1, C6 for U2)
  - text 22,19.5 small center: LO 0° (S0)
  - text 22,22 small center: LO 90° (S1)
  - text 21.5,18 small center: CH1 is I (A0 - A3), CH2 is Q (A1 - A2)
style:
  pitch: 1
```

</details>

`+5V` in Fig. 1 is the AD3 power output V+ (5 V in Supplies). The 74HC74 and 74HC4052 together draw less than 1 mA.

- **The left is the 4-phase LO**. W1 (1.992 MHz) goes to 1CLK and 2CLK of U1 (74HC74). 1Q (PIN 5) goes to S0 and 2D,
  2Q (PIN 9) goes to S1, and /2Q (PIN 8) returns to 1D. The two feedback wires go around the top and bottom of the box,
  so wires cross in two places (a crossing without a dot is not connected)
- **The right is the Tayloe detector**. U2 (74HC4052) is drawn as a box with its pins arranged by function (channels A0–A3 and B0–B3 on the left,
  the commons AN and BN on the right, GND, VEE, E, S0 and S1 at the bottom). This box cannot be mirrored, and the common AN is on the right, so
  **the RF enters from the right and flows to the capacitors on the left**. W2 (499 kHz) goes through R1 (1 kΩ) to AN (PIN 13).
  C2, C3, C4 and C1 (10 nF) go from A0 (PIN 12), A1 (PIN 14), A2 (PIN 15) and A3 (PIN 11) to GND.
  GND, VEE, E and BN go to GND
- The two LO lines enter S0 and S1 from below
- **CH1 is differential**, with 1+ on A0 and 1− on A3 (I). **CH2 is also differential**, with 2+ on A1 and 2− on A2 (Q).
  The Scope inputs of the AD3 are differential to begin with (as in 9-12), so no circuit is needed to take the difference
- C5 and C6 are the bypass capacitors for the supplies of U1 and U2. Plug each one in next to the VCC and GND of its IC

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/breadboard/05-tayloe-detector.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (74HC4052 left, 74HC74 right)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, W2, 2-, 2+, 1+, 1-, DIO1, W1, DIO2, DIO0]
  U2: dip16 @ e13 74HC4052
  U1: dip14 @ e22 74HC74
  R1: resistor c8 c12 1k
  C4: capacitor/ceramic a14 -t14 10n
  C3: capacitor/ceramic a15 -t15 10n
  C2: capacitor/ceramic a17 -t17 10n
  C1: capacitor/ceramic a18 -t18 10n
  C6: capacitor/ceramic +t11 -t11 100n
  C5: capacitor/ceramic +b29 -b29 100n
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t4 -- +b4 red
  - -t5 -- -b5 black
  - a13 -- +t13 red
  - j15 -- -b15 black
  - j18 -- -b18 black
  - j19 -- -b19 black
  - j20 -- -b20 black
  - a22 -- +t22 red
  - a23 -- +t23 red
  - a26 -- +t26 red
  - j22 -- +b22 red
  - j25 -- +b25 red
  - j28 -- -b28 black
  - AD.W2 -- b8 yellow
  - d12 -- d16 yellow
  - AD.2- -- c14 blue [h3]
  - AD.2+ -- c15 purple [h35]
  - AD.1+ -- c17 orange [v24, h59]
  - AD.1- -- d18 white [h29]
  - AD.W1 -- a25 green
  - AD.DIO0 -- a30 gray
  - AD.DIO1 -- a21 gray
  - AD.DIO2 -- a27 gray
  - b25 -- b30 green
  - d30 -- g30 green
  - i30 -- i24 green
  - g26 -- g21 brown
  - f21 -- e21 brown
  - b21 -- b24 brown
  - d21 -- d19 brown
  - c27 -- c20 pink
  - c28 -- c29 yellow
  - d29 -- g29 yellow
  - h29 -- h23 yellow
style:
  text-size: 8
```

</details>

- U2 (74HC4052) straddles the gap in columns 13–20, and U1 (74HC74) in columns 22–28 (notch on the left, PIN 1 at the lower left).
  The top row of U2 is, from the left, VCC, A2, A1, AN, A0, A3, S0, S1, and the bottom row is B0, B2, BN, B3, B1, E, VEE, GND
- **Power**: V+ of the AD3 (red) goes to the top + rail and GND (black) to the top − rail. The top and bottom rails are joined by red and black wires at columns 4 and 5.
  VCC of U2 (a13) and VCC, 2CLR and 2PRE of U1 (a22, a23, a26) go to the top + rail; 1CLR and 1PRE of U1 (j22, j25) go to the bottom + rail.
  BN, E, VEE and GND of U2 (j15, j18, j19, j20) and GND of U1 (j28) go to the bottom − rail
- **C1–C4** (10 nF) plug in directly from row a of the A3, A0, A1 and A2 columns to the top − rail (a18, a17, a15, a14).
  C6 goes between the top rails (column 11), and C5 between the bottom rails (column 29)
- **RF (W2, yellow)**: plug it into b8, go through R1 (c8 to c12), and reach the AN column (column 16) by the yellow wire d12 to d16
- **LO**: plug W1 (green) into a25 (the 2CLK column). Bring it down to the 1CLK column (column 24) by the green wires b25 to b30 → d30 to g30 → i30 to i24.
  From 1Q (g26) a brown wire goes to column 21, crosses the gap, and from column 21 at the top goes to 2D (b21 to b24) and S0 (d21 to d19).
  From 2Q (c27) a pink wire goes to S1 (c20). /2Q goes to 1D (column 23) by the yellow wires c28 to c29 → d29 to g29 → h29 to h23
- **Scope**: plug 1+ (orange) into c17 (A0), 1− (white) into d18 (A3), 2+ (purple) into c15 (A1) and 2− (blue) into c14 (A2).
  So that they do not run over the capacitors, the wires come down between columns and enter from the side
- **Logic**: plug DIO0 (gray) into a30 (CLK), DIO1 into a21 (S0) and DIO2 into a27 (S1).
  The DIO of the AD3 is 3.3 V logic and tolerates 5 V inputs (per the specification), so the 5 V outputs of the 74HC can be viewed directly

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | D flip-flop ×2 | 74HC74, DIP14 |
| U2 | 4-channel analog multiplexer ×2 | 74HC4052, DIP16 |
| R1 | Resistor | 1 kΩ |
| C1–C4 | Ceramic capacitor (holds the samples) | 10 nF (103). The better the four capacitances match, the better the I and Q amplitudes match. Choose C0G (NP0) parts or four from the same bag |
| C5, C6 | Ceramic capacitor (supply bypass) | 100 nF (104) |
| — | Signal source, instruments, power supply | Analog Discovery 3 (W1, W2, Scope, Logic, V+ 5 V) |

- The on-resistance of the 74HC4052 is a few tens of ohms at 5 V (typical value in the datasheet). The calculation takes it as 80 Ω. It is small compared with the 1 kΩ of R1, so
  variation between parts moves the low-pass corner by only a few percent

## Instrument settings

Only the Analog Discovery 3 is used. Wavegen can make both the clock at 4 times the LO (1.992 MHz) and the RF (499 kHz),
and I and Q are a 1 kHz tone, so Scope shows them directly. The order of the 4 phases is viewed with Logic.

| Item | Setting |
| --- | --- |
| Supplies | V+ = 5 V (V− is not used) |
| Wavegen W1 (4 times the LO) | Square, 1.992 MHz, amplitude 2.5 V, offset 2.5 V (0–5 V), duty 50 % |
| Wavegen W2 (RF) | Sine, 499 kHz, amplitude 0.25 V (0.5 Vpp), offset 2.5 V |
| Scope | CH1 = 1+ on A0, 1− on A3 (I). CH2 = 2+ on A1, 2− on A2 (Q). Both 200 mV/div, DC coupling. Time base 200 µs/div, trigger on the rising edge of CH1 at 0 V |
| Scope (XY) | Set the display to XY. X = CH1 (I), Y = CH2 (Q) |
| Logic | DIO0 = CLK, DIO1 = S0, DIO2 = S1. Sample rate 100 MHz, time base 400 ns/div, trigger on the rising edge of DIO0. Show the bus of DIO2 and DIO1 in decimal |

- At 5 V the 74HC needs 3.15 V or more for an input H (datasheet). That is why W1 is a 0–5 V square wave
- The Scope inputs are connected to GND through about 1 MΩ. That is 1000 times larger than R1 (1 kΩ), which charges the capacitors, so I and Q hardly change
- The 2.5 V bias rides equally on both differential wires, so it does not appear on the screen even with DC coupling

## Instrument screen

Calculated values (amplitude from LTspice, 0.434 V<sub>p</sub>). The I and Q traces carry steps of a few mV from the 498 kHz switching, but they are not visible at this scale (about 5 mVpp calculated).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/05-tayloe-detector-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 W2 at 499 kHz — Q leads I by 250 µs
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 434mV, range: 200mV/div}
ch2: {wave: sine 1kHz 434mV phase 90deg, range: 200mV/div}
cursors: [-250us, 0]
measure: [vpp, freq, phase]
```

</details>

- In Fig. 3, CH1 = I and CH2 = Q. Q crosses 0 V upward a quarter period (250 µs) earlier than I (cursor X1). Phase is +90.0° (leading)
- Both amplitudes are 0.868 Vpp (0.434 V<sub>p</sub>), 1.74 times the 0.5 Vpp of W2

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/05-tayloe-detector-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 XY view (W2 at 499 kHz) — circle of radius 0.434 V
view: xy
ch1: {wave: sine 1kHz 434mV, range: 200mV/div}
ch2: {wave: sine 1kHz 434mV phase 90deg, range: 200mV/div}
xy: ch1 ch2
```

</details>

- With I horizontal and Q vertical, the amplitudes are equal and 90° apart, so the trace is a **circle** (the same as the Lissajous figure of 2-5).
  The point goes around the circle 1000 times a second
- At 499 kHz and 497 kHz it turns in opposite directions, but on a still screen they look like the same circle. Check the direction on the time screens of Fig. 3 and Fig. 5
- If the circle is squashed into an ellipse, the capacitances of C1–C4 or the wire lengths do not match among the four

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/05-tayloe-detector-3.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 W2 at 497 kHz — Q lags I by 250 µs
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 434mV, range: 200mV/div}
ch2: {wave: sine 1kHz 434mV phase -90deg, range: 200mV/div}
cursors: [0, 250us]
measure: [vpp, freq, phase]
```

</details>

- Fig. 5 is Fig. 3 with only W2 changed to 497 kHz. Only the position of Q differs: it lags I by 250 µs (cursor X2). Phase is −90.0°
- This difference in sign tells whether the RF is above (499 kHz) or below (497 kHz) the LO

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/logic/05-tayloe-detector.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 6 4 phases of the 74HC74 — CH (S1 S0) cycles 1 3 2 0
device: ad3
time: 400ns/div
sample: 100MHz
signals:
  CLK: dio0 clock 1.992MHz
  S: dio1..dio2 counter on CLK rising sequence 1 3 2 0 repeat
buses:
  CH: S1 S0 dec
cursors: [125ns, 2133ns]
trigger: CLK rising at 0s
```

</details>

- On each rising edge of CLK (1.992 MHz), the bus CH made of S1 and S0 (= the number of the connected channel) cycles **1 → 3 → 2 → 0**.
  That is the order A1 → A3 → A2 → A0, and from the rising edge at the left end of the figure, 4 states make one LO period
- S0 and S1 are both 498 kHz with 50 % duty, and S1 lags S0 by one clock (502 ns)
- The cursors are placed in the middle of the same state (CH = 1), one period apart. ΔX = **2.008 µs**, and 1/ΔX = **498.0 kHz** is the LO frequency
- The figure puts the rising edge of CLK at t = 0 and draws the state changes without the delay of the 74HC74 (a few tens of ns).
  Which state it starts in at power-on is not fixed. All that matters is that it cycles through the 4 states in the same order

## Values to check

Calculated values and LTspice (switch model with R<sub>on</sub> 80 Ω, W2 at an amplitude of 0.25 V).

| What to check | Expected value |
| --- | --- |
| LO frequency (1/ΔX in Logic) | 498.0 kHz (1.992 MHz ÷ 4). S0 and S1 have 50 % duty, and S1 lags by 502 ns |
| Order of the 4 phases (CH in Logic) | 0 → 1 → 3 → 2 → 0 … (A0 → A1 → A3 → A2) |
| Frequency of I and Q (W2 = 499 kHz) | 1.000 kHz |
| Amplitude of I and Q (1 kHz) | each 0.434 V<sub>p</sub> (0.868 Vpp). 1.74 times the input (+4.8 dB). LTspice |
| Time difference between Q and I (W2 = 499 kHz) | Q leads by 250 µs (+90°) |
| Time difference between Q and I (W2 = 497 kHz) | Q lags by 250 µs (−90°). Same amplitude |
| XY view | circle of radius 0.434 V |
| W2 = 502 kHz (Δf 4 kHz) | 4 kHz, 0.305 V<sub>p</sub> (−3.1 dB from 1 kHz). LTspice |
| W2 = 508 kHz (Δf 10 kHz) | 10 kHz, 0.156 V<sub>p</sub>. LTspice |
| Low-pass corner | 1 ÷ (2π · 4 · 1080 Ω · 10 nF) ≈ 3.7 kHz (calculated value) |
| W2 = 498.000 kHz | I and Q become DC (zero IF). Changing the phase of W2 moves the XY point around a circle of radius 0.45 V (calculated value) |
| W2 stopped (offset 2.5 V only) | I and Q are 0 V |
| Paired as A0 − A2 and A1 − A3 (wrong) | the phase difference between the two is not 90° (they show the difference of 0° and 270° and of 90° and 180°) |

## Verification with LTspice

The deck is `sim/05-tayloe-detector.cir` (transient analysis). **The 74HC4052 is a voltage-controlled switch model (on-resistance 80 Ω, switching gap 0.2 ns), an assumption, not a measurement**.
The (S1, S0) order 00 → 01 → 11 → 10 is modeled by control that opens A0 → A1 → A3 → A2 in turn for a quarter period each, and I = A0 − A3 and Q = A1 − A2 were read. W2 is 0.25 V<sub>p</sub> on 2.5 V, R1 is 1 kΩ and C1–C4 are 10 nF.

<details><summary>Results table</summary>

| What to check | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Amplitude of I and Q (W2 = 499 kHz) | 0.434 V<sub>p</sub> (1.74 times) | 0.432 V<sub>p</sub> (1.73 times), I and Q the same | Agrees (0.4 % difference) |
| Which leads, Q or I (499 kHz) | Q leads by 90° | Q − I = +90.0° | Agrees |
| Which leads, Q or I (497 kHz) | Q lags by 90° | Q − I = −90.0°, same amplitude | Agrees |
| W2 = 502 kHz (Δf 4 kHz) | 0.305 V<sub>p</sub> | 0.303 V<sub>p</sub> | Agrees |
| W2 = 508 kHz (Δf 10 kHz) | 0.156 V<sub>p</sub> | 0.155 V<sub>p</sub> | Agrees |
| Switching steps (498 kHz component of I) | about 5 mVpp | 3–5 mVpp | Agrees |
| Gain 1.80 and low-pass corner 3.7 kHz | 1.80 × 0.965 = 1.74 times | 1.73 times | Agrees |

</details>

- The 4 phases of the 74HC74 (00 → 10 → 11 → 01), (S1, S0) = 00 → 01 → 11 → 10 and channels 0 → 1 → 3 → 2 were checked by tracing by hand from the D flip-flop equations (D1 = /Q2, D2 = Q1). The logic is not in LTspice (the control is ideal pulses)
- That the circle breaks down if even one of the four capacitances differs was not run in LTspice (it rests on the explanation in the text)

## Sources

Original work. The Tayloe detector takes the form of Dan Tayloe's US patent [6,230,000](https://patents.google.com/patent/US6230000B1/en) (2001), moved to frequencies the AD3 can handle.
The pinout of the 74HC4052 (PIN 13 = AN, PIN 12, 14, 15, 11 = A0–A3, PIN 10, 9 = S0, S1, PIN 6 = E) and its on-resistance,
the truth table of the 74HC74 (D to Q on the rising edge of CLK, CLR and PRE active low) and the input H voltage (3.15 V or more at 5 V)
come from the [74HC4052](https://www.ti.com/lit/ds/symlink/cd74hc4052.pdf) and [74HC74](https://www.ti.com/lit/ds/symlink/sn74hc74.pdf) datasheets of the manufacturers. The amplitudes and the low-pass corner are calculated values from LTspice with a model of four switches and 1 kΩ, 10 nF,
and from the average over a quarter period (sin(π/4) ÷ (π/4)).
