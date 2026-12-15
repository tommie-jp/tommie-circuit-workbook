---
book: nanovna
chapter: 3
id: 3-1
title: Series Fixture — Putting a Part Between CH0 and CH1
tier: 50
source: 自作
board: PF
device: H4
ja: 90c1cbb309114089ad331e60f001a09d3f8a2798
---

# 3-1 Series Fixture — Putting a Part Between CH0 and CH1

A fixture for putting one part **in series between CH0 and CH1** and measuring the amount that passes through (S21) and the amount that bounces back
(S11). Two edge SMA connectors sit at the two ends of a perfboard.
It is reused in the chapter on parts (Chapter 4) and the chapter on filters (Chapter 6).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/01-series-fixture.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Series fixture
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

- R1 is the part measured (DUT). Here a 100 Ω resistor is put in to check that the fixture was built correctly
- The shells (GND) of the two SMA connectors are joined on the fixture. If they are not, the GND return path
  goes around the outside of the cables and the values go wrong

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/01-series-fixture.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Two edge SMA connectors on a perfboard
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

- Solder the recessed arms (GND) of the edge SMA to the copper at the edge of the perfboard, and pass the center conductor through a hole of the perfboard
- **Keep the wire from the center conductor to the part as short as possible**. A long wire becomes that much
  inductance, and the value shifts at high frequency (how far it can be trusted is measured in 3-6)
- GND runs as one wire along row 9 right beside the signal wire and joins the recessed arms (09–y9) of both SMA connectors.
  This keeps the return path as long as the signal wire
- Because the SMA connectors sit at the two ends of a 5×7 cm perfboard, the wire is 5 holes (1.27 cm) on the left, a10–f10, and
  15 holes (3.81 cm) on the right, i10–x10, so left and right are not symmetric. Estimated with the empirical formula of 8-3,
  the whole wire of 23 holes in a straight line, pins included, is about 52 nH. Split by length, the left is about 11 nH and
  the right about 34 nH, together about +j85 Ω at 300 MHz. How to subtract this, and how to handle
  the lack of symmetry, is calculated in 3-8

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (just before plugging into the SMA of the fixture) |
| Display | Log Mag of S21, Log Mag and Smith chart of S11 |

The **screen you should see** with 100 Ω put in (dashed lines calculated from the ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/01-series-fixture.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 Ideal fixture, 100 Ω in series (flat at −6.02 dB)
dut: series R 100
traces:
  - S21 logmag
  - S11 logmag
  - S11 smith
markers:
  - 10M
  - 300M
notes:
  - text 20M -20dB: S21 and S11 overlap at −6.02 dB
```

</details>

- S21 and S11 overlap, both at −6.02 dB. On the Smith chart it is the single point r = 3 (150 Ω) on the real axis
- After measuring, save a Touchstone file (`.s2p`) with NanoVNA-Saver, put it next to this file, and
  add `data: <file name>.s2p` to the fence: **the measurement is overlaid as a solid line**
  (the readings table also shows the measured values). Where it leaves the dashed line toward 300 MHz is the limit of the fixture

## Values to check

With Z in series in a 50 Ω system, S21 = 2·50 / (2·50 + Z) and S11 = Z / (2·50 + Z).

| What is put in | S21 | S11 | What it shows |
| --- | --- | --- | --- |
| 100 Ω resistor | −6.0 dB | −6.0 dB | the fixture is built correctly (it is enough if it agrees at low frequency) |
| Thick copper wire (0 Ω) | 0 dB | the smaller the better | the loss and reflection of the fixture alone. The same as the thru fixture of 3-3 |
| Nothing (open) | the smaller the better | 0 dB | leakage between the SMA connectors (through capacitance, it grows with frequency) |

As the frequency rises, the 100 Ω value moves away from −6.0 dB. That is the limit of the fixture and
the part's pins, and 3-6 measures that frequency.

## Verification with LTspice

In `sim/01-series-fixture.cir`, the `dut:` model of the figure was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives a coil is fixed at 1 µΩ). This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (series 100 Ω) | 10 MHz, 300 MHz | S21 / S11 | −6.02 dB / −6.02 dB | −6.02 dB / −6.02 dB | Agrees |
| Same | Same | Smith | r = 3 (150 Ω) | 150.0 Ω + j0.0 Ω | Agrees |
| 0 Ω (thick copper wire) | 10 MHz | S21 / S11 | 0 dB / below the detection limit | 0.00 dB / below the detection limit | Agrees |

</details>

The text's "about 11 nH on the left and about 34 nH on the right, about +j85 Ω at 300 MHz" also agrees: (11.3 + 34.0) nH × 2π (π is pi) × 300 MHz = 85.4 Ω (arithmetic).

## Sources

Original work.

See also: [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ), [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
