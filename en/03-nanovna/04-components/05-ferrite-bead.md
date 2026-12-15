---
book: nanovna
chapter: 4
id: 4-5
title: Ferrite Bead — Where R and X Cross
tier: 50
source: 自作
board: PF
device: H4
ja: a596698cd9a1ca7bec39be7c456fc758856ea11a
---

# 4-5 Ferrite Bead — Where R and X Cross

A ferrite bead is a part that **absorbs noise as heat**, and to do so it behaves like a coil at low frequencies
(X is large) and like a resistor at high frequencies (R is large).
A ferrite bead with pins is plugged into the series fixture of 3-1 to see R and X change places.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/05-ferrite-bead.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A ferrite bead in the series fixture
parts:
  J1: sma 2,2 mirror CH0
  FB1: ferrite-bead 4,2 6,2 l=$\mathrm{FB}_1$
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 4,2.7 center: Ferrite bead
```

</details>

The ferrite bead is drawn as a filled box symbol.

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/05-ferrite-bead.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 A ferrite bead in the series fixture on perfboard
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  FB1: ferrite-bead f10 i10 200R@164M
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
notes:
  - text v10: SMA short plug on J2
```

</details>

- Use a **ferrite bead with pins (axial)**. A surface-mount (SMD)
  bead cannot be plugged into the holes of a perfboard. Bend the pins to a span of 4 holes (f10–i10) and plug it in
- Fit an **SMA short plug** to J2. This drops the far end of the bead to GND, so that the Z of the part is read
  as a one-port (S11) seen from CH0. Do not connect it to CH1

## Model

Think in terms of the equivalent circuit often given in ferrite bead datasheets: a DC resistance Rdc in series with
a parallel L, R and C.

- **L (470 nH)**: its action as a coil at low frequencies
- **R (200 Ω)**: the loss of the core material, the part that turns noise into heat. Because it is in parallel with L, the higher the frequency and
  the larger the reactance of L, the more current goes through R, and the loss shows
- **C (2 pF)**: the capacitance between the winding and the electrodes. It resonates with L (164 MHz), and above that the bead is capacitive
- **Rdc (0.3 Ω)**: the DC resistance

The values are a rough guide assuming a bead with pins of about 180 Ω at 100 MHz.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–900 MHz |
| Points | 401 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | R and X (Ω) of S11. End in a short to make it a one-port Z measurement |

The screen you should see (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/05-ferrite-bead-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-900M 401
title: Fig. 3 Bead (Rdc + L∥R∥C) — R peaks at 164 MHz, X + to −
dut:
  - series L 470n esr 0.3 rp 200 cp 2p
  - short
traces:
  - S11 r
  - S11 x
markers:
  - 59M
  - 164M
  - 457M
```

</details>

Widen the view around 59 MHz, where R overtakes X, and 164 MHz, the peak of R.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/05-ferrite-bead-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 20M-200M 401
title: Fig. 4 Widened to 20–200 MHz — R overtakes X at 59 MHz
dut:
  - series L 470n esr 0.3 rp 200 cp 2p
  - short
traces:
  - S11 r
  - S11 x
markers:
  - 59M
  - 100M
  - 164M
```

</details>

## Values to check

Calculated values (model: Rdc 0.3 Ω + (470 nH ∥ 200 Ω ∥ 2 pF)).

| Frequency | R | X | Which dominates |
| --- | --- | --- | --- |
| 10 MHz | 4.6 Ω | 28.9 Ω | X (inductive) |
| 59 MHz (first crossing) | 100 Ω | 99.8 Ω | same size |
| 100 MHz | 169 Ω | 72.0 Ω | R (resistive) |
| 164 MHz (resonance, peak of R) | 200 Ω | 0.2 Ω | R (resistive) |
| 300 MHz | 156 Ω | −82.6 Ω | R (resistive) |
| 457 MHz (second crossing) | 100 Ω | −100 Ω | same size |
| 900 MHz | 34.6 Ω | −75.6 Ω | \|X\| (capacitive) |

What this shows:

- It works **as a coil at low frequencies and as a resistor above 59 MHz**. R is large in the band where you want to stop noise
  (tens to hundreds of MHz) because the parallel R (the loss of the core material) takes effect.
  The noise is not reflected but becomes heat
- **At 164 MHz, X crosses 0 and R peaks (200 Ω).** This is the resonance of L and C,
  and here Z is almost R alone. The "impedance at 100 MHz" in a datasheet is
  often a value on the skirt of this peak
- **At 457 MHz, |X| exceeds R again** (the second crossing). X is negative, that is, capacitive, and
  above this the bead works less well. In Fig. 3, X is on the negative side, so the two lines
  appear not to cross. Read it by comparing |X| with R
- In a real bead the loss of the core material changes with frequency, so the height and position of the peak depart from the model.
  Overlay the measured Touchstone with `data:` and look at the difference

## Verification with LTspice

In `sim/05-ferrite-bead.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 59 MHz | R / X | 100.0 Ω / 99.8 Ω | 100.0 Ω / 99.8 Ω | Agrees |
| Fig. 3 | 164 MHz | R / X | 199.9 Ω / 0.2 Ω | 199.9 Ω / 0.157 Ω | Agrees |
| Fig. 3 | 457 MHz | R / X | 100.0 Ω / −100.0 Ω | 100.0 Ω / −100.0 Ω | Agrees |
| Fig. 4 | 59 MHz | R / X | 100.0 Ω / 99.8 Ω | 100.0 Ω / 99.8 Ω | Agrees |
| Fig. 4 | 100 MHz | R / X | 169.2 Ω / 72.0 Ω | 169.2 Ω / 72.0 Ω | Agrees |
| Fig. 4 | 164 MHz | R / X | 199.9 Ω / 0.2 Ω | 199.9 Ω / 0.157 Ω | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

Original work.

See also: [Ferrite bead (Wikipedia)](https://en.wikipedia.org/wiki/Ferrite_bead), [Ferrite (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/フェライト)
