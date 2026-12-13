---
book: nanovna
chapter: 1
id: 1-5
title: Why calibrate at the end of the cable (reference plane)
tier: 50
source: 自作
board: —
device: H4
ja: 5d87515945efc61511bf9cb8c057c2cb2342525e
---

# 1-5 Why calibrate at the end of the cable (reference plane)

The place where the calibration was done is called the **reference plane**. Add a cable beyond the calibrated place and
the phase rotates by that cable, so **you can no longer read the true value of the DUT**.
The reference plane is not "the connector of the NanoVNA" but "the place where the standards were connected".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/circuit/05-reference-plane.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 An Open at the end of a 30 cm cable
parts:
  M1:
    type: device
    at: 2,3.12
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  J1: sma 9,3
  G1: ground 9,4
wires:
  - M1.CH0 -- J1.1
  - J1.2 -- 9,4
notes:
  - text 5,2 blue center: 30 cm cable (vf 0.66)
  - text 9,2 blue center: Open (at the end)
```

</details>

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it is a calibration procedure, and there is no circuit to build (the standards go on the end of the cable).

| Item | Value |
| --- | --- |
| Range | 50 MHz–150 MHz, 101 points (read the marker at 100 MHz) |
| Calibration | SOLT at the connector of the NanoVNA (before the cable) |
| Display | S11 phase, S11 Smith chart |

**With the reference plane at the connector of the NanoVNA** (calibrated before adding the cable),
the Open shows the ideal phase of 0°.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/05-reference-plane-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50M-150M 101
title: Fig. 2 Open, plane at the connector — 0° (right edge)
dut: open
traces:
  - S11 phase
  - S11 smith
markers:
  - 100M
notes:
  - text 55M 60deg: stays at 0° with the plane at the connector
```

</details>

**The same Open placed at the end of a 30 cm cable** (measured without moving the reference plane).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/05-reference-plane-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50M-150M 101
title: Fig. 3 Open 30 cm away — turns −109° if plane stays
dut:
  - line 50 30cm vf 0.66
  - open
traces:
  - S11 phase
  - S11 smith
markers:
  - 100M
notes:
  - text 55M -20deg: rotated by the cable, more at higher frequency
```

</details>

- Fig. 2 shows a phase of 0°, exactly at the right edge of the Smith chart
- In Fig. 3 the phase at 100 MHz rotates by as much as **−109.17°**, and on the Smith chart it appears as a point
  away from the right edge (0.0 Ω − j35.6 Ω). The amount of rotation is proportional to the frequency:
  about −55° at 50 MHz and about −164° at 150 MHz (the phase line falls to the right). **The same Open standard
  turns into a different value just by adding a cable**
- To move the reference plane out to the end of the cable, **redo the calibration with that 30 cm cable
  connected** (port extension is another way. 1-10)

## Values to check

| Reference plane | Phase of the Open at 100 MHz | Position on the Smith chart |
| --- | --- | --- |
| connector of the NanoVNA (no cable) | 0.00° | right edge (ideal) |
| 30 cm away (moved by the cable) | −109.17° | a point rotated away from the right edge |

**Calibration is the work of deciding "where zero is".** If the place where you connect a fixture or DUT differs from
the place you calibrated, that difference becomes measurement error as it is.

## Verification with LTspice

In `sim/05-reference-plane.cir`, the `dut:` model of the figure was put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 (Open) | 100 MHz | S11 phase | 0.00° | 0.0° | Agrees |
| Fig. 3 (Open at the end of 30 cm, VF 0.66) | 100 MHz | S11 phase | −109.17° | −109.2° | Agrees |
| same | 100 MHz | Z | 0.0 Ω − j35.6 Ω | 0.0 Ω − j35.56 Ω | Agrees |
| same | 50 MHz / 150 MHz | S11 phase | about −55° / about −164° | −54.6° / −163.7° | Agrees |

</details>

## Sources

Original work.

References: [Electrical length (Wikipedia)](https://en.wikipedia.org/wiki/Electrical_length), [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
