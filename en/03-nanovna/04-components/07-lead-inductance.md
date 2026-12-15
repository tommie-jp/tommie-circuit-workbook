---
book: nanovna
chapter: 4
id: 4-7
title: Inductance of 1 cm of Wire
tier: 50
source: 自作
board: PF
device: H4
ja: f7323d858af87907fa42dcd043b4cbedd18cefd6
---

# 4-7 Inductance of 1 cm of Wire

Not only the value of a part: **the plain wire used to plug a part in** has inductance too.
Redo the "put in a thick copper wire" experiment mentioned in the explanation of the through fixture of 3-1, and read the
inductance of a bare copper wire 0.5 mm in diameter and 1 cm long (about as thick as the pins of a part)
itself.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/07-lead-inductance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 1 cm of bare copper wire in the series fixture
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 4,2 -- 6,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,2.7 center: "1 cm bare copper wire"
```

</details>

No part is placed; the connection is just a wire.

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/07-lead-inductance.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Series fixture joined with bare copper wire
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
wires:
  - a10 -- f10
  - f10 -- i10 yellow
  - i10 -- x10
  - 09 -- y9 black
```

</details>

Bridge f10–i10 (3 holes, about 0.76 cm at a 2.54 mm pitch) with bare copper wire. This is almost the same as the pin length of R1 in 3-1,
and it checks **"what is really added when you plug in a part"** with the part itself
removed.

The inductance of a straight wire can be estimated with the approximation L ≈ (µ₀l / 2π)(ln(2l/r) − 0.75) (π is pi).
For a copper wire 0.5 mm in diameter (0.25 mm radius) and 1 cm long, L ≈ 7 nH (here the estimate uses a round 1 cm.
For the actual 0.76 cm it is about 5 nH).

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 10 MHz–1.5 GHz |
| Points | 301 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | X (Ω) of S11. End in a short to make it a one-port Z measurement |

The screen you should see (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/07-lead-inductance.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-1500M 301
title: Fig. 3 X of 1 cm bare wire (L ≈ 7 nH) rises with frequency
dut:
  - series L 7n
  - short
traces:
  - S11 x
markers:
  - 10M
  - 100M
  - 500M
  - 1G
notes:
  - text 100M 60Ω: even a plain wire is 44 Ω at 1 GHz
```

</details>

## Values to check

Calculated values. X = ωL (ω is omega), R ≈ 0 (the resistance of the bare copper wire is negligibly small).

| Frequency | X |
| --- | --- |
| 10 MHz | 0.44 Ω |
| 100 MHz | 4.40 Ω |
| 500 MHz | 22.0 Ω |
| 1 GHz | 44.0 Ω |

What this shows:

- **Even "a plain wire" has a reactance of as much as 44 Ω at 1 GHz.** When a 100 Ω resistor was plugged in in 3-1
  and the value drifted as the frequency rose, before the ESL of the resistor
  there is first this inductance of the pins
- When plugging a part into the fixture, **the shorter the pins, the closer to the true value**. Much of the ESL
  estimated in 4-1 to 4-6 is close to the value of this bare copper wire (7 nH/cm) scaled
  by the pin length
- Put the other way, **once you remember this figure of 7 nH/cm**, you can guess whether the ESL of another part
  comes from its pins or from the structure of the part itself (winding or grooves)

## Verification with LTspice

In `sim/07-lead-inductance.cir`, the `dut:` model of the figure was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 10 MHz | X | 0.4 Ω | 0.44 Ω | Agrees |
| Fig. 3 | 100 MHz | X | 4.4 Ω | 4.4 Ω | Agrees |
| Fig. 3 | 500 MHz | X | 22.0 Ω | 22.0 Ω | Agrees |
| Fig. 3 | 1 GHz | X | 44.0 Ω | 44.0 Ω | Agrees |

</details>

All 4 points agree with the figure readings.

## Sources

Original work.

See also: [Inductor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インダクタ), [Electrical impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インピーダンス)
