---
book: nanovna
chapter: 4
id: 4-1
title: The |Z| of Resistors (Carbon and Metal Film)
tier: 50
source: 自作
board: PF
device: H4
ja: 0c6c4b464c6791baad98f53e365e90cb81086e07
---

# 4-1 The |Z| of Resistors (Carbon and Metal Film)

It is easy to think "a resistor is a resistor", but at high frequencies the small inductance (ESL) of the
pins and of the resistive element itself makes the value drift away from the resistance. Here two kinds of
100 Ω resistor built in different ways — **metal film** and **carbon film** — are plugged in turn into the
series fixture made in 3-1, and the difference is observed.

To trim a metal film resistor to a precise value, a spiral groove is often cut into the resistive element (trimming)
to fine-tune the value, and this becomes a small coil. Carbon film resistors are grooved too, but
here we assume a part with few turns in the groove, so the effect is small. Here, including the pins, the metal film is
estimated at ESL ≈ 15 nH and the carbon film at ESL ≈ 6 nH (estimates of typical values, not measured.
The real difference changes with the individual part and the pin length).

## Schematic

The series fixture of 3-1 is used as it is. The resistor to be measured is plugged in at the position of R1.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/01-resistor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A resistor in the series fixture
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 100
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/01-resistor.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Series fixture on perfboard (same as 3-1)
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  R1: resistor f10 i10 100
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

Swap R1 between a 100 Ω metal film and a 100 Ω carbon film resistor, and measure twice.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–1.5 GHz (the full upper limit of the H4) |
| Points | 301 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | R and X (Ω) of S11. End in a short to make it a one-port Z measurement |

Do not wire the SMA on the CH1 side; plug the Short of the calibration kit into it instead
(in the fence model this is written as `short` at the end). The impedance of R1 alone,
Z = R + jωL (ω is omega), is read directly from S11.

Metal film (ESL 15 nH) — the screen you should see.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/01-resistor-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-1500M 301
title: Fig. 3 Metal film 100 Ω (ESL 15 nH) — R flat, X rises
dut:
  - series R 100 esl 15n
  - short
traces:
  - S11 r
  - S11 x
markers:
  - 300M
  - 1G
  - 1.4G
notes:
  - text 50M 140Ω: at 1 GHz |Z| is 137.4 Ω (+37% from nominal)
```

</details>

Carbon film (ESL 6 nH) — the screen you should see.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/01-resistor-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-1500M 301
title: Fig. 4 Carbon film 100 Ω (ESL 6 nH) — X rises 40% as much
dut:
  - series R 100 esl 6n
  - short
traces:
  - S11 r
  - S11 x
markers:
  - 300M
  - 1G
  - 1.4G
notes:
  - text 50M 140Ω: at 1 GHz |Z| is 106.9 Ω (+7% from nominal)
```

</details>

## Values to check

Calculated values. |Z| = √(R² + X²), X = ωL.

| Frequency | \|Z\| of metal film (ESL 15 nH) | \|Z\| of carbon film (ESL 6 nH) |
| --- | --- | --- |
| 300 MHz | 103.9 Ω | 100.6 Ω |
| 1 GHz | 137.4 Ω | 106.9 Ω |
| 1.4 GHz | 165.6 Ω | 113.1 Ω |

What this shows:

- **R (the real part) stays almost constant at 100 Ω for both.** What shifts is X (the imaginary part) —
  the inductive reactance due to the ESL
- **At 1 GHz the metal film is off its nominal value by as much as 37%**, while the carbon film is off by about 7%.
  In experiments up to the VHF band you need not worry, but in the UHF band (300 MHz and up) the kind of resistor
  starts to matter too
- The limit of the fixture itself (the leakage between the SMAs seen in 3-1) and the ESL of the resistor itself are separate causes.
  Both shift |Z| at high frequencies

## Verification with LTspice

In `sim/01-resistor.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 300 MHz | R / X | 100.0 Ω / 28.3 Ω | 100.0 Ω / 28.3 Ω | Agrees |
| Fig. 3 | 1 GHz | R / X | 100.0 Ω / 94.2 Ω | 100.0 Ω / 94.2 Ω | Agrees |
| Fig. 3 | 1.4 GHz | R / X | 100.0 Ω / 131.9 Ω | 100.0 Ω / 131.9 Ω | Agrees |
| Fig. 4 | 300 MHz | R / X | 100.0 Ω / 11.3 Ω | 100.0 Ω / 11.3 Ω | Agrees |
| Fig. 4 | 1 GHz | R / X | 100.0 Ω / 37.7 Ω | 100.0 Ω / 37.7 Ω | Agrees |
| Fig. 4 | 1.4 GHz | R / X | 100.0 Ω / 52.8 Ω | 100.0 Ω / 52.8 Ω | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

Original work.

See also: [Resistor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/抵抗器), [Parasitic capacitance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/寄生容量)
