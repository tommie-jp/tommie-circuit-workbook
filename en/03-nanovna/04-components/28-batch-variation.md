---
book: nanovna
chapter: 4
id: 4-28
title: Variation across 10 parts (a batch)
tier: 200
source: 自作
board: PF
device: H4
ja: 8cc4b19f46fc4d3e7bc7d2d997bc499e720e275c
---

# 4-28 Variation across 10 parts (a batch)

Part values have a **tolerance**. For a 100 pF ±5% capacitor (code J), the promise is that the value of each part is somewhere
between 95 and 105 pF. Measure 10 parts from the same bag one after another in the same fixture, and you find how widely the values are scattered
(the variation) and whether they are within the tolerance.

To read the variation, you first need to know **the scatter of the measurement itself**. If the scatter from removing and re-inserting the same part 10 times
is about the same as the scatter across 10 parts, what you see is the difference in insertion, not in the parts.
In this exercise, a C0G (a dielectric whose value does not move with temperature, 4-21) 100 pF is measured at 10 MHz in the series fixture of 4-1, and from

1. re-inserting the same part 10 times (the scatter of the measurement, σ<sub>m</sub>)
2. measuring 10 parts once each (the total scatter, σ)

the scatter of the parts alone is worked out as σ<sub>p</sub> = √(σ² − σ<sub>m</sub>²). σ (sigma) is the standard deviation.
Repeating the sweep and save for 10 parts by hand is tedious, so 10-3 leaves it to NanoVNA-Saver and a script. Here you go through it once by hand.

This exercise looks at S parameters, so it has no AD3 figure and no oscilloscope figure (the figures are VNA screens).

## Schematic

Insert C1 into the series fixture of 4-1, and plug the Short of the calibration kit into the SMA on the CH1 side (making it one-port to read the Z of C1).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/28-batch-variation.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Capacitor in the series fixture, end shorted
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 6,2 100p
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

The same board as 4-1. Insert C1 into f10–i10.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/28-batch-variation.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 100 pF in the fixture (swap the 10 parts in turn)
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/ceramic f10 i10 100p
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

- Soldering for each swap changes the pin length. **First cut the pins of all 10 parts to the same length (5 mm from the body)**,
  solder round-pin sockets (taken from a broken-up IC socket) at f10 and i10, and insert the parts there
- Also keep the body orientation the same (marking toward you). The orientation slightly changes the capacitance to the fixture's wiring

## Parts

| Part | Value | Reason, caution |
| --- | --- | --- |
| C1 | 10 of 100 pF ±5% (J), C0G multilayer ceramic (leaded) | take them from the same bag (the same lot). Mark each part (1–10) to tell them apart |
| Socket | 2 pins of a round-pin IC socket | swapping does not change the pin length |

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure.

| Item | Value |
| --- | --- |
| Range | 5 MHz–15 MHz |
| Points | 101 (every 0.1 MHz) |
| Calibration | SOLT. Open / Short / Load / Thru at the cable ends (the fixture's SMA connectors). **Do not recalibrate until all 10 parts are measured** |
| Display | \|Z\| of S11 and Smith. Fix the marker at 10 MHz and write down X from the Smith reading |
| Averaging | NanoVNA averaging (or Averaging in NanoVNA-Saver, 2-9) 4 times, to steady the reading |

10 MHz is chosen because there the X of 100 pF is −159 Ω, not too far from 50 Ω (so the reflection reading is reliable), and the effect of ESL is small.

100 pF (ESL 5 nH) — the screen you should see.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/28-batch-variation.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 5M-15M 101
title: Fig. 3 100 pF (C0G) at 10 MHz — X = −158.8 Ω
dut:
  - series C 100p esl 5n
  - short
traces:
  - S11 z
  - S11 smith
markers:
  - 10M
```

</details>

Convert the X you read to capacitance: C = −1 / (2πf X) (π, pi). At 10 MHz, C [pF] = 15,915.5 / (−X [Ω]). The 5 nH ESL shifts X by
+0.31 Ω and makes the read C 0.2% larger, but all 10 parts shift by the same amount, so it **does not affect the variation**.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/graph/28-batch-variation.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 C from X at 10 MHz — ±5% (J) is −167.2 to −151.3 Ω
x: Capacitance pF 90..110
y: Reactance Ω -180..-140
lines:
  X Ω: 0.314 - 15915.5/x
notes:
  - band 95 105: ±5%
  - mark 95
  - mark 100
  - mark 105
```

</details>

## Values to check

Calculated values (model).

| C1 | X at 10 MHz | C read from X |
| --- | --- | --- |
| 95 pF (−5%) | −167.2 Ω | 95.2 pF |
| 100 pF (nominal) | −158.8 Ω | 100.2 pF |
| 105 pF (+5%) | −151.3 Ω | 105.2 pF |

**Record table** (fill in as you measure. Below is a sample layout with no numbers in it):

| No. | X at 10 MHz | C |
| --- | --- | --- |
| 1 | | |
| … | | |
| 10 | | |
| Mean C̄ | | |
| Standard deviation σ | | |

The mean and standard deviation are C̄ = (1/n) Σ C<sub>i</sub> (Σ, sigma) and σ = √((1/(n − 1)) Σ (C<sub>i</sub> − C̄)²) (n = 10).
Work out σ<sub>m</sub> with the same equations from the values of the same part re-inserted 10 times.

What it shows:

- The ±5% range is 16 Ω in X (−167.2 to −151.3 Ω). The Smith reading shows 0.1 Ω, so the reading is fine enough
- **If σ<sub>m</sub> is less than half of σ**, most of the variation you see belongs to the parts (σ<sub>p</sub> is 87% of σ or more).
  If σ<sub>m</sub> is larger, re-seat the socket contacts and even out the pin lengths, then measure again
- A tolerance is a promise that "all parts fall within it", and the distribution of 10 parts is not necessarily normal. 10 parts are not enough to see the shape of the
  distribution, so read which way the mean is off from the nominal value and how large σ is
- Writing down 10 X values one by one also lets in the reader's mistakes. 10-3 saves Touchstone files and
  extracts the 10 MHz values with a script

## Verification with LTspice

`sim/28-batch-variation.cir` runs the `dut:` model of Fig. 3, and the models changed to 95 pF and 105 pF, through an LTspice AC analysis
(CH0 driven from a 50 Ω source, the end shorted. Z seen from CH0 = 50·V(n0) / (Vs − V(n0))). The line of Fig. 4 was checked by arithmetic on the equation.
This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure or table | Frequency | Item | Value in the figure or table | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (100 pF) | 10 MHz | R / \|X\| | 0.0 Ω / 158.8 Ω | 0.0 Ω / 158.84 Ω | Agrees |
| Table (95 pF) | 10 MHz | \|X\| | 167.2 Ω | 167.22 Ω | Agrees |
| Table (105 pF) | 10 MHz | \|X\| | 151.3 Ω | 151.26 Ω | Agrees |
| Fig. 4 | 95 / 100 / 105 pF | X | −167 / −159 / −151 Ω | (arithmetic) 0.314 − 15,915.5 / C gives −167.2 / −158.8 / −151.3 Ω | Agrees |

</details>

All 4 points agree. The LTspice .meas output does not show the sign of X, so the magnitudes were compared (the sign is −, because it is a capacitor).

## Sources

Original work.

See also: [Capacitor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/コンデンサ), [Standard deviation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/標準偏差)
