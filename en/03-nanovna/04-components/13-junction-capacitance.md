---
book: nanovna
chapter: 4
id: 4-13
title: Junction Capacitance of Diodes
tier: 100
source: 自作
board: PF
device: H4
ja: be330943756e188b8a08aac842633d0725dc3cf2
---

# 4-13 Junction Capacitance of Diodes

Even a diode that is not a varicap (4-9) has a **junction capacitance** under reverse voltage. A rectifier
diode has a wide junction to carry a lot of current, and its capacitance is correspondingly large. This capacitance sets
how fast it can rectify at high frequencies or switch. With the same fixture as 4-9, measure and compare the rectifier **1N4007** and
the Schottky **1N5819** at the same **reverse voltage of 4 V** as the datasheet.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## Schematic

The fixture of 4-9 with the varicap replaced by a diode and the bias supply changed to 5 V.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/13-junction-capacitance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Diode with 4 V reverse, in the series fixture
parts:
  J1: sma 2,5 mirror CH0
  C1: capacitor 3,5 5,5 100n
  D1: diode 8,5 6,5 1N4007
  C2: capacitor 9,5 11,5 100n
  J2: sma 12,5 CH1
  R1: resistor 6,3 6,5 100k
  R2: resistor 8,3 8,5 100k
  VR1: potentiometer 8,2 4,2 l=$\mathrm{VR}_1$
  V1: vsource 4,1 8,1 5
  G1: ground 2,6
  G2: ground 12,6
wires:
  - J1.1 -- 3,5
  - 5,5 -- 6,5
  - 8,5 -- 9,5
  - 11,5 -- J2.1
  - J1.2 -- 2,6
  - J2.2 -- 12,6
  - 6,3 |- VR1.w
  - 8,3 -- 8,2
  - 4,2 -- 4,1
  - 8,2 -- 8,1
notes:
  - text 5,2.3 center: 10 kΩ
```

</details>

- D1 has its **cathode on the CH0 side (left)**. R1 connects + to the cathode and R2 connects − to the anode,
  applying a reverse voltage. Set it to 4.0 V with VR1 (measure between the two pins of D1 with a multimeter)
- C1 and C2 (100 nF) keep DC out of the ports of the NanoVNA (same as 4-9)
- The power supply is USB 5 V. Taken from the USB of a PC, the − may connect to the GND of the NanoVNA, but
  that only fixes the R2 side at 0 V and does not change the voltage across D1

## Wiring diagram

Replace D1 on the perfboard of 4-9 and change the battery to USB 5 V.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/13-junction-capacitance.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Diode and bias in the series fixture
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/ceramic b10 d10 100n
  D1: diode/do41 i10 f10 1N4007
  C2: capacitor/ceramic k10 m10 100n
  R1: resistor f13 f11 100k
  R2: resistor i13 i11 100k
  VR1: potentiometer/trimmer b14 c13 d14 10k
  V1:
    type: device
    at: h22
    label: USB 5V
    pins: + -
wires:
  - a10 -- b10
  - d10 -- f10
  - i10 -- k10
  - m10 -- x10
  - f10 -- f11
  - i10 -- i11
  - c13 -- f13
  - d14 -- i14
  - i14 -- i13
  - V1.+ -- h18 red
  - h18 -- b18 red
  - b18 -- b14 red
  - V1.- -- i18 blue
  - i18 -- i14 blue
  - 09 -- y9 black
```

</details>

- Point the stripe (cathode) of D1 to f10 (left). When you change to the 1N5819, keep the stripe on the left too
- **Bend the pins of D1 to the width f10–i10, and keep them short**. The pin length becomes inductance, and
  with a part of large capacitance such as the 1N5819 a series resonance appears below 300 MHz (Fig. 5)

| Part | Value | Reason / caution |
| --- | --- | --- |
| D1 | swap between 1N4007 (rectifier) and 1N5819 (Schottky) | typical junction capacitance (4 V, 1 MHz): 15 pF for the 1N4007, 110 pF for the 1N5819 (Vishay datasheets) |
| C1, C2 | 100 nF | block the DC |
| R1, R2 | 100 kΩ | apply the DC and do not pass high frequency |
| VR1 | 10 kΩ (trimmer potentiometer) | makes 4.0 V |
| Power supply | 5 V (USB) | |

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz (for the capacitance of the 1N5819 only, also 1 MHz–50 MHz. Fig. 4) |
| Points | 201 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | Log Mag and phase of S21 (for the series resonance, Log Mag of S11 and phase of S21. Fig. 5) |
| Model assumptions | the pins of D1 and the lines of the fixture are taken as 7 nH (the 1 cm of 4-7) |

The screen you should see with the **1N4007 (15 pF)**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/13-junction-capacitance-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 201
title: Fig. 3 1N4007 (15 pF) — S21 is −20.6 dB at 10 MHz
dut:
  - series C 100n
  - series C 15p esl 7n
  - series C 100n
traces:
  - S21 logmag
  - S21 phase
markers:
  - 10M
  - 106M
```

</details>

With the **1N5819 (110 pF)**. Its capacitance is larger, so it passes from lower frequencies, and in a 1–300 MHz sweep
the rise of S21 is squashed into the left end, below 10 MHz. **Split it into a figure for reading the capacitance and a figure for seeing the resonance of the pins**.
First, at 1–50 MHz, read the S21 at 10 MHz and the 14.5 MHz where X = 100 Ω.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/13-junction-capacitance-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 201
title: Fig. 4 1N5819 (110 pF) — −4.9 dB at 10 MHz (1–50 MHz)
dut:
  - series C 100n
  - series C 110p esl 7n
  - series C 100n
traces:
  - S21 logmag
  - S21 phase
markers:
  - 10M
  - 14.5M
```

</details>

Next, at the same 1–300 MHz as Fig. 3, look at the series resonance with the 7 nH of the pins (181 MHz). The magnitude of S21
stays almost at 0 dB around here and does not move, so look at it with **the dip of S11 (the reflection returning to CH0) and the phase of S21**.
When the Z of D1 approaches 0 at resonance, CH0 sees only the 50 Ω of CH1 and S11 drops deeply.
The phase crosses 0° and above that is − (a coil).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/13-junction-capacitance-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 201
title: Fig. 5 1N5819 resonance — S11 dip, phase 0° at 181 MHz
dut:
  - series C 100n
  - series C 110p esl 7n
  - series C 100n
traces:
  - S11 logmag
  - S21 phase
markers:
  - 10M
  - 181M
```

</details>

## Values to check

Calculated values. The capacitance is read with the same formula as 4-9, C = 1 / (2π f × 100 × √(1/|S21|² − 1)) (π is pi),
at a low frequency (10 MHz) where the L of the pins has no effect.

| Diode | C (4 V, typical) | S21 at 10 MHz | Phase at 10 MHz | X = 100 Ω from the capacitance alone | Series resonance (with 7 nH) |
| --- | --- | --- | --- | --- | --- |
| 1N4007 | 15 pF | −20.6 dB | +84.6° | 106 MHz (S21 is −2.8 dB, above −3 dB by the L of the pins) | 491 MHz (outside the sweep) |
| 1N5819 | 110 pF | −4.9 dB | +55.3° | 14.5 MHz (S21 is −3.0 dB. Fig. 4) | 181 MHz (S11 dip −65.9 dB, phase 0°. Fig. 5) |

What this shows:

- **Even a rectifier diode has 15 pF, and the Schottky 1N5819 has as much as 110 pF.**
  The small-signal 1N4148 is 4 pF or less even at 0 V in its datasheet. This difference is why small-signal diodes with small junctions
  are used for high-frequency detection and switching
- The 1N5819 **looks like a coil** above 181 MHz (the phase in Fig. 5 goes from + to −). The larger the capacitance of a
  part, the lower the frequency at which the effect of the pin length comes down (the same as the ceramic capacitor of 4-2)
- Measuring at 1 V, 2 V and so on shows the capacitance changing, though not as much as the varicap of 4-9.
  Compare with the curve of the datasheet (Typical Junction Capacitance)

## Verification with LTspice

In `sim/13-junction-capacitance.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 10 MHz | S21 / S21 phase | −20.55 dB / 84.62° | −20.55 dB / 84.6° | Agrees |
| Fig. 3 | 106 MHz | S21 / S21 phase | −2.81 dB / 43.67° | −2.81 dB / 43.7° | Agrees |
| Fig. 4 | 10 MHz | S21 / S21 phase | −4.90 dB / 55.33° | −4.90 dB / 55.3° | Agrees |
| Fig. 4 | 14.5 MHz | S21 / S21 phase | −2.98 dB / 44.82° | −2.98 dB / 44.8° | Agrees |
| Fig. 5 | 10 MHz | S11 / S21 phase | −1.70 dB / 55.33° | −1.70 dB / 55.3° | Agrees |
| Fig. 5 | 181 MHz | S11 / S21 phase | −65.93 dB / 0.03° | −65.93 dB / 0.0° | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

Original work. The typical junction capacitances are from the Vishay datasheets ([1N4001 to 1N4007](https://www.vishay.com/docs/88503/1n4001.pdf): 15 pF at 4.0 V and 1 MHz;
[1N5817 to 1N5819](https://www.vishay.com/docs/88525/1n5817.pdf): 110 pF for the 1N5819 under the same conditions; [1N4148](https://www.vishay.com/docs/81857/1n4148.pdf): 4 pF or less at 0 V and 1 MHz).
