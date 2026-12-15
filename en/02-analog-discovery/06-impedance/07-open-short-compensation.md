---
book: analog-discovery
chapter: 6
id: 6-7
title: Open / Short compensation
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: e52661a58097c882d8832a1a8a912ef3de0380ed
---

# 6-7 Open / Short compensation

6-1 to 6-6 measured with only a reference resistor, but the wiring of the breadboard itself also has
parasitics (the capacitance between columns of 8-2, the inductance of jumpers of 8-3). **Measure twice before inserting the
DUT, once with "nothing connected (Open)" and once "shorted (Short)"**, and these parasitics can be subtracted by
calculation. This exercise compares a fairly large resistor, 10 kΩ (kilohms), with and without
compensation.

## Schematic

Only the DUT position (in front of 2+/2−) is changed in three ways. The circuit itself is the same as 6-1.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/07-open-short-compensation.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 The DUT position three ways, Open, Short, measured
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 10k
  Rdut: resistor 9,3 12,3 10k l=$\mathrm{R_{DUT}}$
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 6,3
  - 6,3 -- 9,3
  - AD.2+ -| 9,3
  - AD.2- -| 12,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

- **Open**: **insert nothing** in the place of R<sub>DUT</sub> (leave the space between `9,3` and `12,3` empty)
- **Short**: replace R<sub>DUT</sub> with **one jumper wire** (a conductor between `9,3` and `12,3`)
- **Measured**: insert R<sub>DUT</sub> (10 kΩ)

## Wiring diagram

The same wiring as 6-1. Only the place of R<sub>DUT</sub> is changed in three ways: nothing inserted, one jumper, and
a 10 kΩ resistor.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/07-open-short-compensation.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 10k
  Rdut: resistor d10 d14 10k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, 1+, 1-, 2+, 2-, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- a10 green
  - AD.2+ -- b10 white [h10]
  - AD.2- -- b14 gray
  - a14 -- -t14 black
  - AD.GND -- -t17 black
```

</details>

The three ways are R<sub>DUT</sub> (columns 10–14) left empty, replaced by a jumper, and a 10 kΩ resistor.
In Open, column 14 (the 2− side) does not float: **it stays connected to GND and to 2−**, so Open is the state where
"only the two terminals of R<sub>DUT</sub> are open".

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **1 MHz**, Amplitude 1 V |
| Scope | CH1 = across Rref, CH2 = across R<sub>DUT</sub> |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |

At low frequencies the parasitics are too small to see, so the measurement is **deliberately at 1 MHz**
(much higher than the 1 kHz of 6-1 to 6-6).
The instruments are the Wavegen and Scope of the Analog Discovery 3 (as in 6-1; 1 MHz is within the 9 MHz bandwidth of the 2×15 header used directly).

The oscilloscope screen of the measurement (before compensation): R<sub>DUT</sub> = 10 kΩ inserted, the raw reading with the parasitics (C<sub>stray</sub> = 2.5 pF, L<sub>stray</sub> = 43 nH) on it.
Using Z<sub>meas</sub> = 9.88 kΩ ∠−8.9°, the current is 1 V / \|10 kΩ + Z<sub>meas</sub>\| = 50.5 µA (microamperes),
CH1 is 50.5 µA × 10 kΩ = 0.505 V and CH2 is 50.5 µA × 9.88 kΩ = 0.498 V.
The lag of CH2 behind CH1 by about 9° is the effect of the parasitic capacitance measured with Open.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/07-open-short-compensation.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Before compensation CH2 lags CH1 by 8.9°
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 1MHz 0.505V, range: 200mV/div}
ch2: {wave: sine 1MHz 0.498V phase -8.9deg, range: 200mV/div}
measure: [vpp, phase]
```

</details>

## Values to check

Calculated values. The capacitance between columns of 8-2 (**C<sub>stray</sub> ≈ 2.5 pF**) and the inductance of the
jumper of 8-3 (**L<sub>stray</sub> ≈ 43 nH**) are used as the parasitic models of the Open and Short measurements.
Calculated at 1 MHz with R<sub>DUT</sub> = 10 kΩ (the actual value).

| Measurement | Parasitic used in the calculation | Result |
| --- | --- | --- |
| Open (Z<sub>open</sub>) | C<sub>stray</sub> = 2.5 pF | Z<sub>open</sub> = 1/(2πfC) (π is pi) ≈ −j63.7 kΩ |
| Short (Z<sub>short</sub>) | L<sub>stray</sub> = 43 nH | Z<sub>short</sub> = 2πfL ≈ +j0.27 Ω (almost 0) |
| Before compensation (raw reading) | Z<sub>meas</sub> = Z<sub>short</sub> + (R<sub>DUT</sub> ∥ Z<sub>open</sub>) | \|Z<sub>meas</sub>\| ≈ 9.88 kΩ, phase ≈ −8.9° |
| **After compensation** | Z<sub>DUT</sub> = (Z<sub>meas</sub> − Z<sub>short</sub>) × Z<sub>open</sub> / (Z<sub>open</sub> − (Z<sub>meas</sub> − Z<sub>short</sub>)) | **10.00 kΩ, phase 0.0°** (back to the original 10 kΩ) |

The same calculation plotted against frequency shows the effect of compensation growing with frequency (Fig. 4).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/07-open-short-compensation.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 At 1 MHz raw is 9.88 kΩ, −8.9°, compensated 10 kΩ, 0°
x: Frequency Hz log 10k..10M
y:
  - Impedance kΩ 0..11
  - Phase deg -90..10
lines:
  "Raw |Z| kΩ": sqrt((10/(1+(2*pi*x*10k*2.5p)^2))^2 + (2*pi*x*43n/1k - 10*(2*pi*x*10k*2.5p)/(1+(2*pi*x*10k*2.5p)^2))^2)
  "Compensated |Z| kΩ": 10 + 0*x
  Raw phase deg: deg(atan2(2*pi*x*43n - 10k*(2*pi*x*10k*2.5p)/(1+(2*pi*x*10k*2.5p)^2), 10k/(1+(2*pi*x*10k*2.5p)^2)))
  Compensated phase deg: 0*x
notes:
  - mark 1M
```

</details>

What it shows:

- **Without compensation, what should be a plain resistor looks like "something with a phase of about 8.9°".**
  It is really a pure resistance, R<sub>DUT</sub> = 10 kΩ, but the parallel parasitic capacitance measured with Open
  can no longer be ignored at 1 MHz, and the apparent \|Z\| also comes out slightly low at 9.88 kΩ
- **Open (parallel leakage) and Short (series leads) act in opposite ways.** With a large R<sub>DUT</sub>
  (10 kΩ in this exercise) the Open parasitic dominates and the Short parasitic (0.27 Ω) can be
  almost ignored. With a small R<sub>DUT</sub> (tens to hundreds of Ω, as in 6-3) it is the other way round:
  the Short parasitic matters more
- **This Open/Short idea is the same as the calibration (Open, Short, Load) of a VNA (NanoVNA, LiteVNA64 and others)**.
  Measuring the parasitics of the test fixture itself first and subtracting them is a basic idea
  common to all measurement

## Verification with LTspice

`sim/07-open-short-compensation.cir` solves the circuit at 1 MHz with L<sub>stray</sub> 43 nH in series with Rref 10 kΩ and C<sub>stray</sub> 2.5 pF in parallel with R<sub>DUT</sub> 10 kΩ (the parasitics are the assumptions in the text, **not measurements**).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| \|Z<sub>meas</sub>\| before compensation | 9.88 kΩ | 9.88 kΩ | agrees |
| Phase before compensation | −8.9° | −8.9° | agrees |
| CH1 (across Rref) | 0.505 V | 0.504 V | agrees |
| CH2 | 0.498 V | 0.498 V | agrees |
| Z<sub>open</sub> = 1 / (2πfC) | −j63.7 kΩ | (equation) 63.66 kΩ | agrees |
| Z<sub>short</sub> = 2πfL | +j0.27 Ω | (equation) 0.270 Ω | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section). The Open/Short compensation equation Z<sub>DUT</sub> = (Z<sub>meas</sub> − Z<sub>short</sub>) ×
Z<sub>open</sub> / (Z<sub>open</sub> − (Z<sub>meas</sub> − Z<sub>short</sub>)) is the two-terminal compensation equation
commonly used in LCR meters (checked by the author). The parasitic values reuse the assumed values of 8-2 and 8-3.
