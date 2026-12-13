---
book: circuits
chapter: 14
id: 14-2
title: I/Q Mixer — Telling Whether RF Is Above or Below the LO
tier: 200
source: 自作
board: BB
ja: 11e14849d0250bd33cc32493e087b1844cb83f1c
---

# 14-2 I/Q Mixer — Telling Whether RF Is Above or Below the LO

The balanced mixer of 9-12 multiplied RF by the LO and took out the **difference frequency (IF)**.
But with a single multiplication, **you cannot tell whether RF is above or below the LO**.
With LO = 498 kHz, the IF is the same **49.8 kHz** whether RF = 547.8 kHz or 448.2 kHz.
cos is an even function, so cos(+Δωt (Δ is delta, ω is omega)) and cos(−Δωt) are the same wave, and the sign of the difference is lost.

Two mixers side by side get the sign back.

- The first mixer (U1) gets the LO as it is, and the second (U2) gets the LO **shifted by 90°**.
  The two outputs are called **I** (In-phase) and **Q** (Quadrature)
- Both are at 49.8 kHz, but **if RF is above the LO, Q is 90° ahead of I; if below, Q is 90° behind I**.
  1/4 period of 49.8 kHz is **5.02 µs**, and the shift between the two waves on the oscilloscope tells above from below
- The pair I and Q can be seen as one point turning on a plane with I horizontal and Q vertical. The point turns at 49.8 kHz, and
  **the direction it turns carries the sign of the frequency** (with the naming in this exercise, clockwise if RF is above, counterclockwise if below).
  This is the foundation of image rejection (14-3), SSB (14-4) and software radio (14-5 to 14-7)

**The 90° is made with the RC-CR network of 14-1** (R 680 Ω, C 470 pF).
The amplitudes are equal only at f<sub>c</sub> = 1/(2πRC (π is pi)) = **497.9 kHz**, so the 90° shift goes not on the RF side,
whose frequency changes, but on the **fixed LO** side. With the LO at 498 kHz, matched to f<sub>c</sub>, the two LO waves have the same amplitude (0.707 times W1) and are 90° apart.

**How I and Q are named.** In this exercise, **the one mixed with the high-pass side (+45°) of the LO is I**, and **the one mixed with the low-pass side (−45°) is Q**.
LO<sub>I</sub> = cos(ω<sub>LO</sub>t + 45°) and LO<sub>Q</sub> = cos(ω<sub>LO</sub>t − 45°), so the LO on the Q side lags the I side by 90°.
Multiplied by RF = cos(ω<sub>RF</sub>t), the difference components are, with Δω = ω<sub>RF</sub> − ω<sub>LO</sub>:

- I = ½ cos(Δωt − 45°), Q = ½ cos(Δωt + 45°)
- **RF above (Δω > 0)**: the phase of Q leads I by 90°. **Q reaches its peak 5.02 µs before I**
- **RF below (Δω < 0)**: rewritten with cos(−x) = cos(x), I = ½ cos(|Δω|t + 45°) and Q = ½ cos(|Δω|t − 45°).
  **Q is 5.02 µs behind I**

With the names the other way round, ahead and behind are also reversed. Once decided, keep the circuit and the calculation consistent.
**Plug both oscilloscope channels in the same direction** (1+ on PIN 4, 1− on PIN 5, and 2+ and 2− the same).
If only one is plugged in reversed, its wave flips by 180°, and ahead and behind appear swapped.

**The spectrum does not tell.** Looking at CH1 alone in Spectrum, a single line of the same height stands at 49.8 kHz whether RF is above or below.
The difference is only in the **phase relation** of I and Q.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/circuit/02-iq-mixer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 I/Q mixer with two SA612 (W2 is RF, W1 is LO)
parts:
  W2: sine 1,5 1,7 l=$\mathrm{W2}$
  G1: ground 1,7
  C5: capacitor 5,5 6,5 10n
  C6: capacitor 5,17 6,17 10n
  U1: ic 16,7.5 SA612
  U2: ic 16,19.5 SA612
  C7: capacitor 11,9 11,10 10n
  G2: ground 11,10
  G3: ground 16,10
  C8: capacitor 11,21 11,22 10n
  G4: ground 11,22
  G5: ground 16,22
  VCC: vcc 16,3 5V
  C9: capacitor 14,3 14,4 100n
  G6: ground 14,4
  VCC: vcc 16,15 5V
  C10: capacitor 14,15 14,16 100n
  G7: ground 14,16
  C11: capacitor 22,6 22,10 470p
  M1: voltmeter 25,6 25,10 l=$\mathrm{CH1}$
  C12: capacitor 22,18 22,22 470p
  M2: voltmeter 25,18 25,22 l=$\mathrm{CH2}$
  C3: capacitor 13,12 12,12 10n
  C1: capacitor 9,12 8,12 470p
  R2: resistor 10,12 10,13 680
  G8: ground 10,13
  R1: resistor 7,15 7,14 680
  C2: capacitor 7,15 7,16 470p
  G9: ground 7,16
  C4: capacitor 9,19 9,18 10n
  W1: sine 5,12 5,14 l=$\mathrm{W1}$
  G10: ground 5,14
wires:
  - 1,5 -- 3,5
  - 3,5 -- 5,5
  - 3,5 -- 3,17
  - 3,17 -- 5,17
  - 6,5 -- 13,5
  - U1.IN_A -| 13,5
  - 6,17 -- 13,17
  - U2.IN_A -| 13,17
  - U1.IN_B -| 11,9
  - U2.IN_B -| 11,21
  - U1.GND |- 16,10
  - U2.GND |- 16,22
  - U1.VCC |- 16,3
  - 16,3 -- 14,3
  - U2.VCC |- 16,15
  - 16,15 -- 14,15
  - U1.OUT_A -| 19,6
  - 19,6 -- 22,6
  - 22,6 -- 25,6
  - U1.OUT_B -| 20,10
  - 20,10 -- 22,10
  - 22,10 -- 25,10
  - U2.OUT_A -| 19,18
  - 19,18 -- 22,18
  - 22,18 -- 25,18
  - U2.OUT_B -| 20,22
  - 20,22 -- 22,22
  - 22,22 -- 25,22
  - U1.OSC_B -| 13,12
  - 12,12 -- 10,12
  - 10,12 -- 9,12
  - 7,12 -- 8,12
  - 5,12 -- 7,12
  - 7,12 -- 7,14
  - 7,15 -- 9,15
  - 9,15 -- 9,18
  - 9,19 -- 9,23
  - 9,23 -- 13,23
  - U2.OSC_B -| 13,23
notes:
  - text 10,11 small center: LO_I +45°
  - text 9.5,14.5 small center: LO_Q -45°
  - text 26,8 small center: I
  - text 26,20 small center: Q
style:
  pitch: 1
```

</details>

`+5V` in Fig. 1 is the power output V+ of the AD3 (5 V in Supplies). The SA612 works from 4.5 to 8 V and draws about 2.4 mA each (typical value in the datasheet).
Two draw about 5 mA, which Supplies can provide.

- **RF (W2, upper left)** splits one wire into two and enters PIN 1 (IN_A) of U1 and U2 through C5 and C6 (10 nF).
  PIN 2 (IN_B) goes down to GND for AC only through C7 and C8. This is two sets of the same use as in 9-12.
  PIN 1 is not combined through one C so that the DC bias of the inputs of the two ICs is not joined
- **LO (W1, left)** is split into two by the RC-CR network of 14-1. On the high-pass side C1 (470 pF) is in series and R2 (680 Ω) goes to GND — this is **LO<sub>I</sub> (+45°)**.
  On the low-pass side R1 (680 Ω) is in series and C2 (470 pF) goes to GND — this is **LO<sub>Q</sub> (−45°)**.
  Each enters PIN 6 of U1 and U2 through C3 and C4 (10 nF). At 498 kHz, 10 nF is 32 Ω and has almost no effect on the network
- In the figure RF and LO come in from the left, and the outputs leave on the right of each IC. The SA612 has IN_A, IN_B and OSC_B on its left side from the top, so
  RF is brought in from above the IC and the LO from below. The LO<sub>Q</sub> wire to U2 crosses the RF wire to U2 at one point
  (a crossing without a dot, not connected)
- W1 has an amplitude of 0.25 V (0.5 Vpp). The network output is 0.707 times, **0.354 Vpp**, which meets the
  **200 mVpp or more** that the datasheet requires for an external LO. Connecting PIN 6 to the network output lowers the amplitude a little, but both drop by the same amount
  (calculated with a 10 kΩ load, both go from 0.707 to 0.683). The phase difference stays 90°
- The output resistance of the AD3 Wavegen is nearly 0 Ω, so the network is driven directly by the voltage of W1. This is the only condition for the network's phase difference to be 90°
  (if the source has resistance, the two branches share it and the phase breaks down)
- **The outputs** are PIN 4 (OUT_A) and PIN 5 (OUT_B) of each IC. They are pulled up to VCC by internal 1.5 kΩ, and a 3 kΩ source is seen between the two.
  Putting **C11 and C12 (470 pF)** across them gives a low-pass corner of 1/(2π × 3 kΩ × 470 pF) ≈ **113 kHz**.
  The 49.8 kHz IF drops only to 0.915 times (−0.8 dB), while the sum components (1045.8 kHz or 946.2 kHz) drop to about 0.11 times (−19 dB).
  **The same value goes on both mixers**, so the phase shift (−24° at 49.8 kHz) is also the same in both, and the 90° between I and Q is kept
- **CH1 is PIN 4 − PIN 5 of U1 (I), CH2 is PIN 4 − PIN 5 of U2 (Q)**. The Scope inputs of the AD3 are differential to begin with, so
  the balanced outputs can be measured as they are. Unlike 9-12, no DC-blocking C is inserted. PIN 4 and PIN 5 are both at about 4 V,
  and viewed differentially the DC almost cancels (only the difference in make of the two remains). The AD3 inputs accept up to ±25 V
- Leave PIN 7 (emitter of the oscillator) open. It is not used, since the LO is fed in from outside

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/breadboard/02-iq-mixer.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard, U1 (I) left, U2 (Q) right
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W2, V+, GND, 1-, 1+, W1, 2-, 2+]
  U1: dip8 @ e4 SA612
  U2: dip8 @ e22 SA612
  C9: capacitor/ceramic +t3 -t3 100n
  C10: capacitor/ceramic +t28 -t28 100n
  C3: capacitor/ceramic c9 c12 10n
  R2: resistor b12 -t12 680
  C1: capacitor/ceramic d12 d15 470p
  R1: resistor c15 c19 680
  C2: capacitor/ceramic b19 -t19 470p
  C4: capacitor/ceramic d19 d21 10n
  C11: capacitor/ceramic b7 b8 470p
  C12: capacitor/ceramic b25 b26 470p
  C5: capacitor/ceramic g1 g4 10n
  C6: capacitor/ceramic g19 g22 10n
  C7: capacitor/ceramic j5 -b5 10n
  C8: capacitor/ceramic j23 -b23 10n
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t2 black
  - -t30 -- -b30 black
  - +t4 -- a4 red
  - +t22 -- a22 red
  - j6 -- -b6 black
  - j24 -- -b24 black
  - AD.W2 -- f1 yellow
  - i1 -- i19 yellow
  - AD.W1 -- a15 green
  - d6 -- d9 green
  - c21 -- c24 green
  - h7 -- h8 orange
  - f8 -- e8 orange
  - h25 -- h26 purple
  - f26 -- e26 purple
  - AD.1- -- a7 blue
  - AD.1+ -- a8 orange
  - AD.2- -- a25 blue
  - AD.2+ -- a26 purple
```

</details>

- U1 straddles the gap at columns 4 to 7, and U2 at columns 22 to 25 (notch on the left, PIN 1 at the lower left). On both, the lower row is PIN 1 to 4 and the upper row PIN 8 to 5.
  The body shows the pin numbers and names
- **Power**: V+ of the AD3 (red) to column 2 of the top + rail, GND (black) to column 2 of the top − rail.
  PIN 8 (VCC) goes from columns 4 and 22 to the + rail by red wires. The bypass capacitors C9 and C10 (100 nF) plug straight into the top + and − rails right beside the ICs.
  PIN 3 (GND) goes from columns 6 and 24 to the bottom − rail by black wires. The top and bottom − rails are joined by a black wire at column 30
- **LO (green)**: plug W1 of the AD3 into column 15. Column 15 is the network input. Column 12, after C1 (columns 12 to 15), is **LO<sub>I</sub>**,
  and R2 (680 Ω) stands from column 12 to the top − rail. Column 19, after R1 (columns 15 to 19), is **LO<sub>Q</sub>**, and C2 (470 pF) stands from column 19 to the − rail.
  LO<sub>I</sub> goes through C3 (columns 9 to 12) and a green wire (column 9 → 6) to PIN 6 of U1, and LO<sub>Q</sub> through C4 (columns 19 to 21) and a green wire (column 21 → 24) to PIN 6 of U2
- **RF (yellow)**: plug W2 of the AD3 into the lower half of column 1 (f1). C5 (columns 1 to 4) goes to PIN 1 of U1. A yellow wire (i1 to i19) crosses to column 19, and C6 (columns 19 to 22) goes to PIN 1 of U2.
  PIN 2 goes down to the bottom − rail through C7 and C8 (10 nF)
- **Output (I)**: move PIN 4 of U1 (lower column 7) to column 8 with an orange wire, and bring it up to upper column 8 with an orange wire across the gap (f8 to e8).
  Upper column 7 is PIN 5 and column 8 is PIN 4, and C11 (470 pF) goes across them. Plug 1− of CH1 (blue) into column 7 and 1+ (orange) into column 8
- **Output (Q)**: U2 has the same form, with PIN 4 brought up to column 26 by a purple wire. C12 goes across columns 25 and 26; plug 2− of CH2 (blue) into column 25 and 2+ (purple) into column 26
- The highest frequency is the sum of LO and RF, about 1 MHz, within the breadboard's 3 MHz range.
  The stray capacitance between columns is a few pF compared with the 470 pF of the network, so plug the network parts close together and short

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, U2 | double-balanced mixer IC | SA612A (NE612A), DIP8 ×2. U1 is I, U2 is Q |
| R1, R2 | resistor (RC-CR network) | 680 Ω. ±1 % metal film keeps the two amplitudes and the 90° well matched |
| C1, C2 | ceramic capacitor (RC-CR network, NP0/C0G) | 470 pF (471) |
| C3, C4 | ceramic capacitor (LO coupling) | 10 nF (103) |
| C5, C6 | ceramic capacitor (RF coupling) | 10 nF (103) |
| C7, C8 | ceramic capacitor (PIN 2 to GND for AC) | 10 nF (103) |
| C9, C10 | ceramic capacitor (power supply bypass) | 100 nF (104) |
| C11, C12 | ceramic capacitor (removes the sum components, NP0/C0G) | 470 pF (471). Use the same type and tolerance for both |
| — | signal source, instrument, power supply | Analog Discovery 3 (W1, W2, 2 channels of Scope, V+ 5 V) |

## Instrument settings

Only the Analog Discovery 3 is used. LO and RF are below 1 MHz, so the 2 channels of Wavegen can make them,
and the 49.8 kHz output is viewed on the 2 channels of Scope (differential). W1 and W2 share the same clock, so
the 49.8 kHz difference does not wander, and the picture stands still.

| Item | Setting |
| --- | --- |
| Supplies | V+ = 5 V (V− not used) |
| Wavegen W1 (LO) | Sine, 498 kHz, amplitude 0.25 V (0.5 Vpp), offset 0 V |
| Wavegen W2 (RF) | Sine, switch between **547.8 kHz** (above the LO) and **448.2 kHz** (below the LO). Amplitude 10 mV, offset 0 V |
| Scope | CH1 = 1+ on PIN 4 of U1, 1− on PIN 5 of U1. CH2 = 2+ on PIN 4 of U2, 2− on PIN 5 of U2. Both 50 mV/div, 5 µs/div. Trigger on the rising edge of CH1 at 0 V |
| Scope (XY) | Set View to XY, with CH1 horizontal and CH2 vertical |

- The W2 amplitude of 10 mV is the same as in 9-12. The SA612 input starts to saturate at a few tens of mV
- View the two at **the same scale** (50 mV/div). A difference in amplitude is also part of the I/Q mismatch
- 183 mVpp at 50 mV/div is about 3.7 divisions. At 20 mV/div it runs off the screen

## Instrument screen

Calculated values (amplitude is a rough guide). From the conversion gain of 17 dB in 9-12 (7.08 times, one output side, per sideband),
the differential IF is estimated at 10 mV × 7.08 × 2 = 142 mV<sub>p</sub>. In this exercise the LO is 0.707 times through the network,
so the switching of the SA612 is assumed to become shallower and the gain to drop by the same factor, ×0.707, and the low-pass of C11 and C12 gives a further ×0.915:

142 mV × 0.707 × 0.915 ≈ **91.6 mV<sub>p</sub>, 183 mVpp** (rough guide)

If the LO is large enough and the switching stays deep, the ×0.707 does not apply, and it is about 130 mV<sub>p</sub>.
The gain also varies between parts, so **the size is a rough guide; the phase relation is the point**.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/02-iq-mixer-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 W2 547.8 kHz (above LO) — Q leads I by 1/4 period
time: 5us/div
trigger: ch1 rising 0V
ch1: {wave: sine 49.8kHz 91.6mV, range: 50mV/div}
ch2: {wave: sine 49.8kHz 91.6mV phase 90deg, range: 50mV/div}
cursors: [-5.02us, 0]
measure: [vpp, freq, phase]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/02-iq-mixer-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 W2 448.2 kHz (below LO) — Q lags I by 1/4 period
time: 5us/div
trigger: ch1 rising 0V
ch1: {wave: sine 49.8kHz 91.6mV, range: 50mV/div}
ch2: {wave: sine 49.8kHz 91.6mV phase -90deg, range: 50mV/div}
cursors: [0, 5.02us]
measure: [vpp, freq, phase]
```

</details>

- Fig. 3 and Fig. 4 have the same scale (50 mV/div, 5 µs/div, trigger on the rising edge of CH1); only W2 is changed
- **Fig. 3 (above)**: CH2 (Q) crosses 0 V going up 5.02 µs earlier than CH1 (I). With cursor X1 on the rising 0 V of Q and X2 on that of I,
  ΔX = **5.02 µs**. Phase in Measurements is **+90°** for CH2 (leading CH1)
- **Fig. 4 (below)**: Q crosses 5.02 µs after I. Phase is **−90°**
- Frequency and amplitude are the same in Fig. 3 and Fig. 4, so **one wave alone cannot tell them apart**
- On the real circuit, a fine ripple of the sum components (about 1 MHz) of about 11 to 12 mV<sub>p</sub> remains on top of the 49.8 kHz (−19 dB with C11 and C12, rough guide).
  It is small at the 0 V crossings where the shift is read, so it does not affect the phase reading

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/02-iq-mixer-3.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 XY — I and Q make a circle (same above or below)
view: xy
ch1: {wave: sine 49.8kHz 91.6mV, range: 50mV/div}
ch2: {wave: sine 49.8kHz 91.6mV phase 90deg, range: 50mV/div}
xy: ch1 ch2
```

</details>

- Drawn with I horizontal and Q vertical, two waves of equal amplitude 90° apart make a **circle** (the same as Fig. 3 of 02-analog-discovery/02-oscilloscope/05-xy-lissajous.md).
  If the network amplitudes differ it becomes an ellipse, and if the angle moves from 90° a tilted ellipse, so it serves as a check that I/Q are matched
- The point goes round the circle clockwise if RF is above (I = cos, Q = −sin), counterclockwise if below. **A still picture does not show the direction**, so
  Fig. 5 is the same circle above or below. Read the sign on the time waveforms of Fig. 3 and Fig. 4
- To see the direction by eye, set W2 very close to the LO, at **498.0005 kHz** (IF 0.5 Hz). The point turns slowly, once every 2 seconds
  (with W2 at 497.9995 kHz it turns the other way). The differential inputs measure from DC, so even 0.5 Hz is visible

## Values to check

Calculated values (amplitude is a rough guide).

| What to check | Expected value |
| --- | --- |
| IF frequency (CH1, CH2) | 49.8 kHz. The same whether W2 is 547.8 kHz or 448.2 kHz |
| IF amplitude (differential) | about 183 mVpp (rough guide. 91.6 mV<sub>p</sub> estimated with a shallow LO, about 130 mV<sub>p</sub> if deep). Nearly the same on CH1 and CH2 |
| Shift between Q and I with W2 = 547.8 kHz (above) | Q **5.02 µs ahead** (Phase +90°, Fig. 3) |
| Shift between Q and I with W2 = 448.2 kHz (below) | Q **5.02 µs behind** (Phase −90°, Fig. 4) |
| XY (Fig. 5) | circle. Amplitude ratio 1:1 (because the network amplitudes are equal at 498 kHz) |
| LO at the network outputs (before each PIN 6) | 0.354 Vpp, difference between the two 90.0° (the same network as 14-1) |
| Low-pass corner of C11 and C12 | 1/(2π × 3 kΩ × 470 pF) ≈ 113 kHz. IF ×0.915, sum components ×0.11 |
| Plug one of the two channels in reversed | the wave flips by 180°, and ahead and behind appear swapped (above and below are mistaken) |
| W1 at 300 kHz, W2 at 349.8 kHz (LO off the network f<sub>c</sub>) | the network amplitudes become 0.856 : 0.516, and XY changes from a circle to an ellipse with aligned axes. The phase difference stays 90° (14-1) |
| Spectrum of one mixer only (9-12) | one line of the same height at 49.8 kHz, above or below. Above and below cannot be told |

## Verification with LTspice

The decks are `sim/02-iq-mixer-lo.cir` (the LO network, AC analysis), `sim/02-iq-mixer-c11.cir` (the output C11, AC analysis) and `sim/02-iq-mixer.cir` (the whole I/Q mixer, transient analysis).
**The SA612 is a multiplier model, an assumption, not measured**: the peak of the differential IF is taken as 142 mV × (LO peak ÷ 0.25 V) (the rough guide of the 17 dB conversion gain in 9-12), the output as 1.5 kΩ × 2, and the PIN 6 input as 10 kΩ.
Which wave is ahead and the effect of the network and C11 are values set by the circuit; the size of the IF remains a rough guide that depends on the model's assumption.

<details><summary>Results table</summary>

| What was checked | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| LO at the network outputs (498 kHz, no load) | 0.354 Vpp, difference 90.0° | 0.3536 Vpp, 0.3535 Vpp, 90.0° | Agrees |
| Network outputs at 300 kHz and 800 kHz (I : Q, W1 at 0.5 Vpp) | at 300 kHz 0.516 : 0.856 times 0.5 = 0.258 : 0.428, at 800 kHz 0.849 : 0.528 times 0.5 = 0.425 : 0.264 (14-1), difference 90° | 0.258 : 0.428 Vpp at 300 kHz, 0.4245 : 0.2642 Vpp at 800 kHz, both 90.0° | Agrees |
| Network outputs with a 10 kΩ load | 0.707 → 0.683 | 0.3417 Vpp (÷ 0.5 Vpp = 0.683), the same for both, 90.0° | Agrees |
| Low-pass corner of C11 (3 kΩ, 470 pF) | 113 kHz | 0.707 times at 113 kHz | Agrees |
| 49.8 kHz IF through C11 | 0.915 times, phase −24° | 0.915 times, −23.8° | Agrees |
| Sum components (946.2 k, 1045.8 kHz) | about 0.11 times | 0.119 times, 0.107 times | Agrees |
| Q and I with W2 = 547.8 kHz (above the LO) | Q 5.02 µs ahead (Phase +90°) | Q − I = +90.0° | Agrees |
| Q and I with W2 = 448.2 kHz (below the LO) | Q 5.02 µs behind (Phase −90°) | Q − I = −90.0° | Agrees |
| IF amplitude | about 183 mVpp (91.6 mV<sub>p</sub>, rough guide) | 177.6 mVpp (88.8 mV<sub>p</sub>), difference between I and Q 0.05 % | Within the rough guide (below) |

</details>

- The difference in IF size (183 → 177.6 mVpp, 3 %) is because the estimate took the LO network output as 0.707 times, while LTspice includes the drop to 0.683 times from the 10 kΩ load of PIN 6.
  The input resistance of PIN 6 has not been checked on a real part, so the number is left as a rough guide and not changed. The phase relation does not depend on the load
- "The network's 90° is 90.0° at 300 k, 498 k and 800 kHz" was rechecked with `sim/01-rc-cr-quadrature.cir` and the two AC analyses above

## Sources

Original work. The pinout of the SA612A (PIN 1 and 2 = RF input, 3 = GND, 4 and 5 = outputs, 6 and 7 = oscillator, 8 = VCC),
the supply voltage of 4.5 to 8 V, the internal output resistance of 1.5 kΩ, the conversion gain (typical 17 dB) and the external LO of 200 mVpp or more
come from the NXP SA612A datasheet and application note AN1983. The phase difference and amplitudes of the RC-CR network and which of I and Q is ahead are
calculated values from the network equations and the trigonometry of multiplication (90.0° at 300 k, 498 k and 800 kHz was checked with LTspice).
The size of the IF is a rough guide from the estimate in 9-12 and has not been measured.

Reference: [I/Q data (Wikipedia)](https://en.wikipedia.org/wiki/I/Q_data), [Image frequency (Wikipedia)](https://en.wikipedia.org/wiki/Image_frequency)
