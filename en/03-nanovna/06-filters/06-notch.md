---
book: nanovna
chapter: 6
id: 6-6
title: Notch
tier: 50
source: 自作
board: PF
device: H4
ja: d4e76abcb0b5da18c37d8dba669f362866e8c11d
---

# 6-6 Notch

A notch (band-stop) filter leaves the signal path as it is and pulls down **one point only**, deeply.
One series-resonant LC in **shunt** is all it takes. At the resonant frequency the impedance of that branch
is almost 0, and the signal escapes to ground. Here the target is 98 MHz, as a representative of the FM broadcast band.

## Equations checked in this experiment

A series LC resonates at **f₀ = 1 / (2π√(LC))** (π is pi).
With L = 47 nH and C = 56 pF, f₀ = 1 / (2π√(47n × 56p)) ≈ **98.1 MHz**
(both are real values of the E24 series).

The depth of the notch is set by the Q of the coil. For a coil with Q = 50 the ESR at resonance is
**ESR = 2π f₀ L / Q ≈ 0.58 Ω**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/06-notch.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Notch with a series resonance in shunt
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 4,4 47n
  C1: capacitor 4,4 4,6 56p
  J2: sma 6,2 CH1
  G1: ground 2,3
  G2: ground 4,6
  G3: ground 6,3
wires:
  - J1.1 -- 4,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 6,3
```

</details>

- J1 and J2 are connected straight through (thru). The only addition is the series-resonant branch of L1 and C1, dropping from 4,2 to ground

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/06-notch.svg)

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
  L1: inductor h10 h8 47n
  C1: capacitor h7 h5 56p
  J2: sma/female-edge x10 y9
wires:
  - a10 -- h10
  - h10 -- x10
  - h8 -- h7
  - h5 -- h3
  - 09 -- b9 black
  - b9 -- b3 black
  - y9 -- n9 black
  - n9 -- n3 black
  - b3 -- h3 black
  - h3 -- n3 black
```

</details>

- L1 and C1 run down from row 10 (the signal) two steps each (rows 8, 7 and 5) and drop to the GND bus on row 3

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–200 MHz |
| Points | 201 |
| Calibration | SOLT |
| Display | S21 Log Mag |

The **expected screen** with coil Q = 50 (ESR 0.58 Ω) included.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/06-notch.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-200M 201
title: Fig. 3 98 MHz notch S21 (coil Q 50) — FM band down 12 dB+
dut:
  - shunt C 56p esl 47n esr 0.58
traces:
  - S21 logmag
markers:
  - 88M
  - 98.1M
  - 108M
  - 144M
notes:
  - band 88M 108M: FM broadcast band
```

</details>

- The bottom of the notch is about **−32.9 dB** (98.1 MHz). Even at the edges of the FM broadcast band (88–108 MHz)
  it is down −12 to −13 dB. With only one stage the skirts are wide
- At 144 MHz (the 2 m band) it comes back to −3.5 dB. To narrow the skirts, keep the same f₀ and
  make L larger and C smaller (the reactance changes faster around resonance, and the notch gets narrower)

## Values to check

Calculated values.

| Frequency | S21 | What it shows |
| --- | --- | --- |
| 1 MHz | about 0 dB | passband (far from the notch) |
| 88 MHz | −12.4 dB | lower edge of the FM band |
| 98.1 MHz | −32.9 dB | bottom of the notch (resonant frequency) |
| 108 MHz | −13.4 dB | upper edge of the FM band |
| 144 MHz | −3.5 dB | 2 m band. Still down by more than 1 dB (the wide skirts of one stage) |

With a lossless coil (Q → ∞) the bottom would approach −∞ dB in theory (complete rejection), but
a real part always has ESR, so **the depth of the bottom is limited by Q**.

## Verification with LTspice

`sim/06-notch.cir` runs the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 88 MHz | S21 | −12.38 dB | −12.38 dB | Agrees |
| Fig. 3 | 98.1 MHz | S21 | −32.89 dB | −32.89 dB | Agrees |
| Fig. 3 | 108 MHz | S21 | −13.38 dB | −13.38 dB | Agrees |
| Fig. 3 | 144 MHz | S21 | −3.54 dB | −3.54 dB | Agrees |

</details>

All 4 points agree with the figure readings.

## Sources

Original work.

See also: [Band-stop filter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ノッチフィルタ), [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ)
