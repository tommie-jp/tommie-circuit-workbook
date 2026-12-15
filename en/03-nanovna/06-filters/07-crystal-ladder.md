---
book: nanovna
chapter: 6
id: 6-7
title: Crystal Ladder Filter
tier: 100
source: 自作
board: PF
device: H4
ja: 1e9bbb1b7632b09133fc44283489f43ea7a33d82
---

# 6-7 Crystal Ladder Filter

The crystal measured in 4-6 was a resonator with a Q of tens of thousands that passes well only very close to fs.
Put **3 crystals** of the same frequency **in series** and join them with **shunt capacitors**,
and you get a narrow bandpass about 1 kHz wide. Because it has the shape of a ladder it is called a
**crystal ladder filter**. This is the form used in the CW (Morse) filters of radios. It is built from
three 10 MHz HC-49 crystals and two 220 pF capacitors, connected directly to the 50 Ω NanoVNA and measured.

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (a vna figure instead).

## Equations checked in this experiment

The crystal equivalent circuit uses the same typical values as 4-6 (Cm = 12 fF, Lm = 21.1 mH, Rm = 25 Ω,
Co = 4 pF, fs = 10.002 MHz) (an **assumption**; measure the real values by the method of 4-6).

- The shunt capacitor C sets how strongly two neighboring crystals are **coupled**. The smaller C,
  the stronger the coupling and the wider the band, but with 50 Ω termination the three resonances do not merge into one
  passband, and a **separate small hump** remains above it. The larger C, the narrower the band and
  the higher the loss
- With 50 Ω termination, the smallest C that merges everything into one peak without a hump is
  **220 pF** (E12). The calculated −3 dB width is **about 740 Hz** and the loss **about 5.7 dB**
- Most of the loss comes from the crystals' Rm (25 Ω × 3), because that is about the same size
  as the 50 Ω termination

| C (both the same) | −3 dB width | Passband loss | Hump outside the passband |
| --- | --- | --- | --- |
| 100 pF | 0.84 kHz | 4.1 dB | at 10.0036 MHz, 5.1 dB below the peak |
| 150 pF | 0.64 kHz | 4.5 dB | at 10.0031 MHz, 4.3 dB below the peak |
| **220 pF** | **0.74 kHz** | **5.7 dB** | **none** (a shoulder remains on the upper side) |
| 330 pF | 0.53 kHz | 7.8 dB | none |
| 470 pF | 0.37 kHz | 9.8 dB | none |

The −3 dB width at 220 pF is wider than at 150 pF because the upper shoulder (see "Values to check" below) falls
within 3 dB of the peak and is counted in the width. The width of the peak alone, without the shoulder, narrows
as C grows.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/07-crystal-ladder.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Ladder filter of 3 crystals (10 MHz, CW width)
parts:
  J1: sma 2,2 mirror CH0
  X1: crystal 3,2 5,2 10M
  C1: capacitor 6,2 6,4 220p
  X2: crystal 7,2 9,2 10M
  C2: capacitor 10,2 10,4 220p
  X3: crystal 11,2 13,2 10M
  J2: sma 15,2 CH1
  G1: ground 2,3
  G2: ground 6,4
  G3: ground 10,4
  G4: ground 15,3
wires:
  - J1.1 -- 3,2
  - 5,2 -- 6,2 -- 7,2
  - 9,2 -- 10,2 -- 11,2
  - 13,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 15,3
```

</details>

| Part | Value | Note |
| --- | --- | --- |
| X1–X3 | 10 MHz crystal (HC-49) | **same part number, same bag**. Measure fs by the method of 4-6 and pick 3 that are within 50 Hz of each other |
| C1, C2 | 220 pF | ceramic (CH or C0G characteristic), whose value does not move with temperature |

## Wiring diagram

Seen from the component side. The crystals are lined up in series on row 10, and C1 and C2 drop to row 7 (GND) below.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/07-crystal-ladder.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (2 edge SMA connectors)
parts:
  J1: sma/female-edge a10 09
  X1: crystal/hc49 c10 e10 10M
  C1: capacitor g10 g8 220p
  X2: crystal/hc49 i10 k10 10M
  C2: capacitor m10 m8 220p
  X3: crystal/hc49 o10 q10 10M
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - e10 -- g10
  - g10 -- i10
  - k10 -- m10
  - m10 -- o10
  - q10 -- x10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- g7 black
  - g7 -- g8 black
  - g7 -- m7 black
  - m7 -- m8 black
  - m7 -- t7 black
  - y9 -- t9 black
  - t9 -- t7 black
```

</details>

- If you connect the crystal cases (metal cans), connect them to GND. If the cases of the input and output crystals
  are close, the signal jumps over the crystals through the capacitance, and the stopband gets shallower

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 10.000 MHz–10.005 MHz (5 kHz wide, about 7 times the −3 dB width) |
| Points | 201 (every 25 Hz) |
| Calibration | SOLT. Calibrate **with this range and this number of points** (1-4) |
| Display | S21 Log Mag |

Crystal experiments need a narrow sweep (4-6). The expected screen (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/07-crystal-ladder.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10.000M-10.005M 201
title: Fig. 3 3-crystal ladder — −3 dB width 740 Hz, loss 5.7 dB
dut:
  - series C 12f esl 21.1m esr 25 cp 4p
  - shunt C 220p
  - series C 12f esl 21.1m esr 25 cp 4p
  - shunt C 220p
  - series C 12f esl 21.1m esr 25 cp 4p
traces:
  - S21 logmag
markers:
  - 10.00201M
  - 10.00224M
  - 10.00275M
  - 10.0035M
notes:
  - band 10.00201M 10.00275M
```

</details>

## Values to check

Calculated values (from the equivalent-circuit assumption above). The frequencies in the readout table are rounded
to the 1 kHz digit, so read the frequencies from this table. The center tick of the figure's horizontal axis (10.003 MHz) is also 10.0025 MHz rounded.

| Marker | Frequency | S21 | Meaning |
| --- | --- | --- | --- |
| 1 | 10.00201 MHz | −8.80 dB | lower edge of the passband (−3 dB from the peak) |
| 2 | 10.00224 MHz | **−5.74 dB** | peak |
| 3 | 10.00275 MHz | −8.72 dB | upper edge of the passband |
| 4 | 10.0035 MHz | −36.58 dB | upper stopband (about 1.3 kHz from the peak) |

| Item | Value |
| --- | --- |
| −3 dB width | about 740 Hz (10.00201–10.00275 MHz) |
| −20 dB width | about 1.6 kHz (10.00154–10.00316 MHz) |
| Lower skirt (10.000 MHz, 2.2 kHz below the peak) | −50.9 dB |
| Upper skirt (10.005 MHz, 2.8 kHz above the peak) | −62.4 dB |

- The center of the passband is a little above the fs of a single crystal (10.002 MHz), because the shunt C
  combines with the crystals and shifts the resonance
- On the upper side of the peak (around 10.0027 MHz) a **shoulder** 2.7 dB below the peak remains. One of the three
  resonances does not spread out enough with 50 Ω termination

What it shows:

- **A filter narrower than 1 kHz from just 3 crystals and 2 capacitors**.
  Getting the same width with LC (6-3) is impossible, because the coils' Q is not high enough
- The bandwidth and shape are set by the shunt C and the **termination impedance**. At 50 Ω,
  making it wider than 1 kHz splits off the hump, and the peak does not become flat either. To make it flat at the 2.4 kHz
  for SSB, raise the termination to a few hundred ohms (matching is in 6-21)
- If the crystals' fs values are not matched, the passband ripples. **Selecting the parts before building**
  is the most important step of a crystal filter

## Verification with LTspice

`sim/07-crystal-ladder.cir` runs the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 10.002 MHz | S21 | −8.80 dB | −8.81 dB | Agrees |
| Fig. 3 | 10.0022 MHz | S21 | −5.74 dB | −5.76 dB | Agrees |
| Fig. 3 | 10.0028 MHz | S21 | −8.72 dB | −8.75 dB | Agrees |
| Fig. 3 | 10.0035 MHz | S21 | −36.58 dB | −36.58 dB | Agrees |

</details>

All 4 points agree with the figure readings.

## Sources

Original work. The crystal equivalent circuit uses the typical values of 4-6.

See also: [Crystal oscillator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/水晶振動子), [Crystal filter (Wikipedia)](https://en.wikipedia.org/wiki/Crystal_filter)
