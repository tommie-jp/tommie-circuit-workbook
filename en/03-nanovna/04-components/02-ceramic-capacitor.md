---
book: nanovna
chapter: 4
id: 4-2
title: SRF and ESL of a Ceramic Capacitor
tier: 50
source: 自作
board: PF
device: H4
ja: c0da02df5cdc466382e5369284cc28461777721f
---

# 4-2 SRF and ESL of a Ceramic Capacitor

At low frequencies a capacitor behaves according to its capacitance, but because of the small inductance (ESL)
of its pins and electrodes it looks like a coil above a certain frequency.
The frequency at which the capacitance and the inductance cancel and |Z| is at its minimum is the **self-resonant frequency
(SRF)**. A 0.1 µF multilayer ceramic capacitor is plugged into the series fixture of 3-1 to check this.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/02-ceramic-capacitor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A ceramic capacitor in the series fixture
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 6,2 100n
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

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/02-ceramic-capacitor.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Multilayer ceramic capacitor in the series fixture
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/ceramic f10 i10 100n
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

Use a multilayer ceramic part with pins (radial type), and cut the pins down to a few mm before
plugging it in. The shorter the pins, the smaller the ESL. Here, including the short pins and the wiring to the holes of the board,
the ESL is estimated at ≈ 2 nH and the ESR at ≈ 0.05 Ω (rough guide).

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 401 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | \|Z\| of S11 (logarithmic). End in a short to make it a one-port Z measurement |

The screen you should see (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/02-ceramic-capacitor-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 401
title: Fig. 3 |Z| of 0.1 µF ceramic — dip at SRF 11.25 MHz
dut:
  - series C 100n esr 0.05 esl 2n
  - short
traces:
  - S11 z
markers:
  - 1M
  - 11.25M
  - 100M
notes:
  - text 60M 0.2Ω: dip floor 0.05 Ω (ESR) is below the 0.1 Ω frame
```

</details>

Widen the region near the SRF (5–17.5 MHz), overlay X on |Z| and look on a linear scale.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/02-ceramic-capacitor-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 5M-17.5M 401
title: Fig. 4 Near the SRF — X crosses 0, |Z| falls to the ESR
dut:
  - series C 100n esr 0.05 esl 2n
  - short
traces:
  - S11 z
  - S11 x
markers:
  - 11.25M
notes:
  - text 9M -0.15Ω: at the SRF X is 0 and |Z| is the ESR (0.05 Ω)
```

</details>

## Values to check

Calculated values. SRF = 1 / (2π√(ESL·C)) (π is pi).

| Frequency | \|Z\| | Dominant component |
| --- | --- | --- |
| 1 MHz | 1.58 Ω | capacitive (1 / ωC (ω is omega)) |
| 11.25 MHz (SRF) | 0.05 Ω | ESR only (the dip) |
| 100 MHz | 1.24 Ω | inductive (ωL) |

What this shows:

- Below the SRF, |Z| falls in **inverse proportion** to frequency (capacitive), and above the SRF it
  rises in **proportion** to frequency (inductive). The depth of the dip is the ESR
- **0.1 µF is a capacitance "for low frequencies"**. At frequencies above the SRF (about 11 MHz) it
  no longer works as a capacitor and behaves as a coil. If you want decoupling to work up to
  higher frequencies, add a smaller capacitance (with the same ESL, the SRF rises as
  1/√C) — checked in 4-8
- The pins of the fixture are included in this ESL too. **The shorter the pins of the part being measured, the closer to the true value**
  (the same caution as in 3-1)

## Verification with LTspice

In `sim/02-ceramic-capacitor.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | \|Z\| | 1.6 Ω | 1.58 Ω | Agrees |
| Fig. 3 | 11.25 MHz | \|Z\| | 0.1 Ω | 0.05 Ω (the 0.1 Ω in the figure is display rounding) | Agrees |
| Fig. 3 | 100 MHz | \|Z\| | 1.2 Ω | 1.24 Ω | Agrees |
| Fig. 4 | 11.25 MHz | \|Z\| / X | 0.1 Ω / 0.0 Ω | 0.05 Ω / 0.00 Ω (the 0.1 Ω in the figure is display rounding) | Agrees |

</details>

All 4 points agree with the figure readings.

## Sources

Original work.

See also: [Ceramic capacitor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/セラミックコンデンサ), [Equivalent series resistance (Wikipedia)](https://en.wikipedia.org/wiki/Equivalent_series_resistance)
