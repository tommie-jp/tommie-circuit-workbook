---
book: nanovna
chapter: 4
id: 4-9
title: C vs Voltage of a Varicap
tier: 100
source: 自作
board: PF
device: H4
ja: 87067d5f77fabbb708ccdd5c81117f1150a9a232
---

# 4-9 C vs Voltage of a Varicap

A varicap (variable-capacitance diode) is a diode whose junction capacitance changes with the voltage applied in reverse.
In radio tuning and VCOs it moves the frequency by voltage instead of a variable capacitor (the part that replaces the variable capacitor of 7-5
with a voltage). A **reverse DC voltage** is applied to a 1SV149 for AM while S21 is measured with the
series fixture of 3-1, and the capacitance is read at each voltage.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## Schematic

Put **DC-blocking capacitors (C1, C2)** and the varicap D1 in the middle of the series fixture.
The DC is applied only across D1, through R1 and R2 (100 kΩ).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/09-varicap.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Varicap with reverse DC, in the series fixture
parts:
  J1: sma 2,5 mirror CH0
  C1: capacitor 3,5 5,5 100n
  D1: varicap 8,5 6,5 1SV149
  C2: capacitor 9,5 11,5 100n
  J2: sma 12,5 CH1
  R1: resistor 6,3 6,5 100k
  R2: resistor 8,3 8,5 100k
  VR1: potentiometer 8,2 4,2 l=$\mathrm{VR}_1$
  BT1: battery 4,1 8,1 9 l=$\mathrm{BT}_1$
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

- D1 has its **cathode on the CH0 side (left)**. R1 connects + to the cathode and R2 connects − to the anode, so
  a reverse voltage (cathode higher) is applied. VR1 sets the voltage from 0 to 9 V
- **C1 and C2 block the DC**, so that no DC is applied to the ports of the NanoVNA. 100 nF is only
  1.6 Ω at 1 MHz and has almost no effect on the measured value
- The battery is not connected to GND (it floats). Only the difference across D1 needs to be set, and GND does not have to be
  run over the signal line
- R1 and R2 (100 kΩ) look open at high frequency and have almost no effect on the 50 Ω of the fixture

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/09-varicap.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Varicap and bias in the series fixture
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/ceramic b10 d10 100n
  D1: varicap i10 f10 1SV149
  C2: capacitor/ceramic k10 m10 100n
  R1: resistor f13 f11 100k
  R2: resistor i13 i11 100k
  VR1: potentiometer/trimmer b14 c13 d14 10k
  BT1:
    type: device
    at: h22
    label: Batt 9V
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
  - BT1.+ -- h18 red
  - h18 -- b18 red
  - b18 -- b14 red
  - BT1.- -- i18 blue
  - i18 -- i14 blue
  - 09 -- y9 black
```

</details>

- The signal goes straight along row 10. The bias comes down from above (rows 11 to 14) through R1 and R2 to both pins of D1
- The − of the battery (blue) is not GND. It goes to VR1 and R2 without connecting to the GND of row 9
- Check on the outline drawing of the datasheet which pin of the 1SV149 is the cathode before plugging it in
- Set the voltage by measuring between the two pins of D1 (f10 and i10) with a multimeter. Do not rely on the scale of VR1
- Turning VR1 all the way gives 9 V. The maximum reverse voltage of the 1SV149 is 15 V (datasheet), so 9 V is
  within range. The table goes up to 8 V to match the capacitance-ratio points of the datasheet (1 V and 8 V)

| Part | Value | Reason / caution |
| --- | --- | --- |
| D1 | 1SV149 (varicap for AM) | maximum reverse voltage 15 V. 435–540 pF at 1 V, capacitance ratio C(1 V) / C(8 V) of 15 or more (datasheet). The calculations below take 485 pF at 1 V and 25 pF at 8 V (rough guide) |
| C1, C2 | 100 nF (multilayer ceramic) | block the DC |
| R1, R2 | 100 kΩ | apply the DC and do not pass high frequency |
| VR1 | 10 kΩ (trimmer potentiometer) | makes 0–9 V |
| Power supply | **9 V battery — to swing up to the 8 V point of the datasheet** | the power supply of this book is set at 5 V, but at 5 V the reverse voltage reaches only 5 V and the capacitance ratio of the datasheet (1 V and 8 V) cannot be checked |

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 50 kHz–5 MHz |
| Points | 201 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | Log Mag and phase of S21. Pass through to CH1 (series fixture) |

The screen you should see at **1 V** (ideal model including C1 and C2).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/09-varicap-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-5M 201
title: Fig. 3 1 V (485 pF) — S21 is −10.8 dB at 1 MHz
dut:
  - series C 100n
  - series C 485p
  - series C 100n
traces:
  - S21 logmag
  - S21 phase
markers:
  - 1M
```

</details>

At **8 V** (same settings). The capacitance is smaller, so much less passes.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/09-varicap-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-5M 201
title: Fig. 4 8 V (25 pF) — S21 is −36.1 dB at 1 MHz
dut:
  - series C 100n
  - series C 25p
  - series C 100n
traces:
  - S21 logmag
  - S21 phase 2deg at 90deg
markers:
  - 1M
```

</details>

## Values to check

In the series fixture, S21 = 100 / (100 + Z). If Z = 1 / (jωC) (ω is omega), then from the |S21| you read,

```text
C = 1 / (2π f × 100 × √(1/|S21|² − 1))
```

gives the capacitance (|S21| is the ratio converted from dB. −10.8 dB is 0.289). The 3.2 Ω of C1 and C2 (at 1 MHz) is
also in Z, so the C of this formula comes out about 1 % smaller (485 pF → 480 pF).

| Reverse voltage | C (rough guide) | X at 1 MHz | S21 at 1 MHz (calculated value) | Phase (calculated value) |
| --- | --- | --- | --- | --- |
| 1 V | 485 pF | −328 Ω | −10.8 dB | +73.2° |
| 8 V | 25 pF | −6.37 kΩ | −36.1 dB | +89.1° |

Measure the voltages in between to fill in the table, and plot C against the voltage.

| Reverse voltage | 1 V | 2 V | 3 V | 4 V | 5 V | 6 V | 8 V |
| --- | --- | --- | --- | --- | --- | --- | --- |
| S21 at 1 MHz (measure) | | | | | | | |
| C (calculate) | | | | | | | |

What this shows:

- **Between 1 V and 8 V the capacitance changes by a factor of about 19** (with the rough-guide values. The datasheet guarantees 15 or more). A varicap for AM is made with a large ratio so that one medium-wave
  coil can cover 530–1600 kHz (3 times in frequency = 9 times in capacitance)
- The phase at 8 V (Fig. 4) stays around +89°. The capacitance is small, and even at 5 MHz X is much larger than
  100 Ω, so the flat phase line of Fig. 4 is as intended (a line to compare with Fig. 3 at 1 V)
- The capacitance does not change uniformly: it changes faster at low voltages. Compare the curve of the datasheet
  with the table you measured yourself
- The output of the NanoVNA is small (0-3), but near 0 V the high-frequency swing drives the diode slightly
  into the forward direction, and the capacitance reading wobbles. **Start the table at 1 V**

## Verification with LTspice

In `sim/09-varicap.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | S21 / S21 phase | −10.78 dB / 73.21° | −10.78 dB / 73.2° | Agrees |
| Fig. 4 | 1 MHz | S21 / S21 phase | −36.08 dB / 89.10° | −36.08 dB / 89.1° | Agrees |

</details>

Both points agree with the figure readings.

## Sources

Original work. The maximum reverse voltage of the 1SV149 (15 V), the range of the capacitance at 1 V (435–540 pF) and the capacitance ratio (15 or more) are from the Toshiba
datasheet. The 485 pF and 25 pF used in the calculations are rough-guide values chosen from within that range.

See also: [Varicap (Wikipedia)](https://en.wikipedia.org/wiki/Varicap)
