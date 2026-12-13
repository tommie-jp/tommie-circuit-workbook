---
book: nanovna
chapter: 4
id: 4-23
title: Inductance of a wirewound resistor
tier: 200
source: 自作
board: PF
device: H4
ja: 95a70c6b68b52bbab2db649d4c1bfce62126a69d
---

# 4-23 Inductance of a wirewound resistor

Many low-value power resistors (cement resistors, enameled resistors) are **wirewound** inside.
Resistance wire is wound dozens of times around a ceramic core, so the part is a **coil** as well as a resistor.
The ESL (series inductance) of the metal film resistor in 4-1 was 15 nH, but in a wirewound resistor it is
in the µH range. Insert a wirewound and a metal film resistor of the same 10 Ω into the same series fixture as 4-1, and read
**the frequency where X (reactance) catches up with R** and the **self-resonance** caused by the capacitance of the winding.

The models (equivalent circuits) used in this exercise are as follows. The values are typical estimates and vary a lot with the part and the winding (rough guides).

| Resistor | Equivalent circuit | Frequency where X = R, f<sub>c</sub> = R / (2πL) (π, pi) | Self-resonance 1 / (2π√(LC<sub>p</sub>)) |
| --- | --- | --- | --- |
| Wirewound (cement 5 W) 10 Ω | R 10 Ω + L 1 µH, with C<sub>p</sub> 5 pF in parallel across the whole | 1.59 MHz | 71.2 MHz |
| Metal film (1/4 W) 10 Ω | R 10 Ω + L 15 nH (the same ESL as 4-1) | 106 MHz | (outside the sweep) |

Above f<sub>c</sub>, a wirewound resistor behaves as "a coil with a resistor attached".
This is why a wirewound resistor must not be used as a current-sense resistor, a dummy load, or the emitter resistor of a high-frequency amplifier.

This exercise looks at S parameters, so it has no AD3 figure and no oscilloscope figure (the figures are VNA screens).

## Schematic

Insert the resistor R1 under test into the series fixture of 4-1. Plug the Short of the calibration kit into the SMA on the CH1 side,
and read the impedance of R1 alone, seen from CH0, from S11 (the same one-port measurement as 4-1).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/23-wirewound-resistor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Wirewound resistor in the series fixture, end shorted
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 10
  J2: sma 8,2 Short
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

The same board as the series fixture of 3-1. A wirewound resistor has a long body (about 22 mm for a 5 W cement resistor), so
lay it flat in the 3 cm between the SMA connectors, and cut and bend the pins short to the holes. The body in the figure is drawn at the size of a 1/2 W resistor
(the fence has no 5 W body shape. The real body fits between f10 and s10).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/23-wirewound-resistor.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 A 5 W cement (wirewound) resistor laid in the fixture
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  R1: resistor/half f10 s10 10
wires:
  - a10 -- f10
  - s10 -- x10
  - 09 -- y9 black
```

</details>

Measure twice, swapping R1 between the wirewound 10 Ω and the metal film 10 Ω. The metal film resistor fits in 4 holes (f10–i10), but
inserting it in the same holes makes the pin lengths the same and the comparison easier.

## Parts

| Part | Value | Reason, caution |
| --- | --- | --- |
| R1 (wirewound) | 10 Ω 5 W cement resistor | one that is wirewound inside (check the construction drawing in the datasheet. High-value parts may be metal oxide film). L 1 µH and C<sub>p</sub> 5 pF are rough guides |
| R1 (for comparison) | 10 Ω 1/4 W metal film resistor | a resistor of the same shape as in 4-1 |
| J1, J2 | edge-mount SMA (female) | the same as 3-1 |

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure.

| Item | Value |
| --- | --- |
| Range | 50 kHz–20 MHz (to read f<sub>c</sub>), 1 MHz–150 MHz (to see the self-resonance) |
| Points | 301 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable ends (the fixture's SMA connectors). Calibrate again when you change the range (1-4) |
| Display | R and X of S11 (Ω). \|Z\| for the self-resonance |

**Wirewound 10 Ω** — the screen you should see. At 1.59 MHz X catches up with R, and above that X becomes many times R.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/23-wirewound-resistor-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-20M 301
title: Fig. 3 Wirewound 10 Ω — X = R at 1.59 MHz, 6R at 10 MHz
dut:
  - series R 10 esl 1u cp 5p
  - short
traces:
  - S11 r
  - S11 x
markers:
  - 1.59M
  - 10M
expect:
  - match: S11 R
    why: a figure that shows R staying at almost 10 Ω
```

</details>

**Metal film 10 Ω** — the same sweep. X does not reach 2 Ω even at 20 MHz.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/23-wirewound-resistor-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-20M 301
title: Fig. 4 Metal film 10 Ω — X 0.9 Ω at 10 MHz (1/10 scale)
dut:
  - series R 10 esl 15n
  - short
traces:
  - S11 r
  - S11 x
markers:
  - 1.59M
  - 10M
```

</details>

**Self-resonance of the wirewound 10 Ω** — the capacitance between turns C<sub>p</sub> and L resonate in parallel, and \|Z\| peaks.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/23-wirewound-resistor-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-150M 301
title: Fig. 5 Wirewound 10 Ω self-resonance — |Z| peaks at 71.2 MHz
dut:
  - series R 10 esl 1u cp 5p
  - short
traces:
  - S11 z
markers:
  - 10M
  - 71.2M
  - 140M
```

</details>

## Values to check

Calculated values (from the models above). Read L at the frequency f<sub>c</sub> as L = X / (2πf).

| Frequency | R / X of the wirewound 10 Ω | R / X of the metal film 10 Ω | How to read it |
| --- | --- | --- | --- |
| 1.59 MHz | 10.0 Ω / 10.0 Ω | 10.0 Ω / 0.15 Ω | for the wirewound, X = R (phase 45°). L = 10.0 / (2π × 1.59 MHz) = 1.0 µH |
| 10 MHz | 10.4 Ω / 64.1 Ω | 10.0 Ω / 0.94 Ω | the \|Z\| of the wirewound is 64.9 Ω, 6.5 times the nominal value |

| Frequency | \|Z\| of the wirewound 10 Ω | How to read it |
| --- | --- | --- |
| 10 MHz | 64.9 Ω | still on the coil side (X is +) |
| 71.2 MHz | about 20 kΩ | self-resonance. \|Z\| ≈ (2πf L)² / R = 20 kΩ |
| 140 MHz | 307 Ω | on the C<sub>p</sub> side (X is −). Here the wirewound resistor is a capacitor |

What it shows:

- **A wirewound resistor cannot be used as a resistor above 1.6 MHz.** At 10 MHz its \|Z\| becomes 65 Ω, and
  as a current-sense resistor its reading would turn into 6.5 times the true value. A metal film resistor is off by only 0.4% even at 10 MHz
- The lower the value, the lower f<sub>c</sub> = R / (2πL). With the same winding, X wins from 160 kHz for 1 Ω and from 16 kHz
  for 0.1 Ω. This is why spikes appear in the waveform when a wirewound resistor is used for current sensing in a switching power supply
- A "non-inductive" wirewound resistor (wound back and forth so the magnetic fluxes cancel) has an L at least one order of magnitude smaller.
  Measure a part named "non-inductive" in the same fixture to see the difference
- The self-resonance peak (about 20 kΩ) puts S11 too close to 1 for the NanoVNA's reflection measurement to read it accurately.
  Read the **frequency** of the peak, and treat its height only as a rough guide ("how far to trust it" in 3-6)

## Verification with LTspice

`sim/23-wirewound-resistor.cir` runs the `dut:` model of each figure through an LTspice AC analysis (CH0 driven from a 50 Ω source, the end shorted.
Z seen from CH0 = 50·V(n0) / (Vs − V(n0))). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1.59 MHz | R / X | 10.0 Ω / 10.0 Ω | 10.01 Ω / 9.99 Ω | Agrees |
| Fig. 3 | 10 MHz | R / X | 10.4 Ω / 64.1 Ω | 10.41 Ω / 64.06 Ω | Agrees |
| Fig. 4 | 1.59 MHz | R / X | 10.0 Ω / 0.1 Ω | 10.00 Ω / 0.15 Ω | Agrees |
| Fig. 4 | 10 MHz | R / X | 10.0 Ω / 0.9 Ω | 10.00 Ω / 0.94 Ω | Agrees |
| Fig. 5 | 10 MHz | \|Z\| | 64.9 Ω | 64.9 Ω (10.41 + j64.06) | Agrees |
| Fig. 5 | 71.2 MHz | \|Z\| | 20.00 kΩ | 20.00 kΩ (R 19.97 kΩ, \|X\| 1.04 kΩ) | Agrees |
| Fig. 5 | 140 MHz | \|Z\| | 306.6 Ω | 306.6 Ω (R 1.21 Ω, \|X\| 306.6 Ω) | Agrees |

</details>

All 7 points agree with the figure readings. The sign of X at 140 MHz in Fig. 5 (− = capacitive) is read from the model equations (the sign was not checked in the LTspice .meas output).

## Sources

Original work.

See also: [Resistor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/抵抗器), [Resistor, wire-wound (Wikipedia)](https://en.wikipedia.org/wiki/Resistor#Wire_wound)
