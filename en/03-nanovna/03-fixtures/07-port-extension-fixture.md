---
book: nanovna
chapter: 3
id: 3-7
title: Removing the Electrical Length of a Fixture with Port Extension
tier: 100
source: 自作
board: PF
device: H4
ja: 96fc91098ffb6533378f79f331e9ae8b23128d63
---

# 3-7 Removing the Electrical Length of a Fixture with Port Extension

Calibration removes the errors up to the cable end (just before plugging into the SMA of the fixture). The **length of the wire**
from the SMA of the fixture to the part stays outside the calibration, and rotates the point on the Smith chart with frequency.
In 1-10 the cable end was left open and the port extension (electrical length) was set. This exercise uses the same
procedure on the **fixture**. Set the delay with the fixture without the part (open), then plug in the part, and
the value reads the same as if the fixture's wire were not there.

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (vna figures instead).

## Schematic

A one-port fixture that drops the part to GND. The wire from the SMA to the part (T1) is the electrical length
that the port extension removes.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/07-port-extension-fixture.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 One-port fixture (SMA-to-part wire is the length)
parts:
  J1: sma 2,2 mirror CH0
  T1: tline 3,2 5,2 50
  R1: resistor 6,2 6,4 100
  G1: ground 2,3
  G2: ground 6,4
wires:
  - J1.1 -- 3,2
  - 5,2 -- 6,2
  - J1.2 -- 2,3
notes:
  - text 4,1 center: "Fixture wire 3 cm"
```

</details>

- R1 is the part being measured (DUT). Here a known 100 Ω is used to check the procedure
- T1 is not a part: it draws **the length inside the SMA and the wire from the center conductor to R1** together
  as a transmission line (an equivalent circuit). The length is estimated at about 1 cm inside the SMA and about 2 cm for the wire on the perfboard,
  3 cm in all

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/07-port-extension-fixture.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 One-port fixture
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  R1: resistor i10 i7 100
wires:
  - a10 -- i10
  - 09 -- b9 black
  - b9 -- GND black
  - GND -- i7 black
```

</details>

- The wire a10–i10 (8 holes, about 2 cm) is the electrical length on the perfboard. With the pins of R1 pulled out it is
  "the fixture open"; with a thick wire joining i10 and i7 in place of R1 it is "the fixture shorted"
- GND is gathered on row 7 and connected from the recessed arm of the SMA (09) (same as 3-1)

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | SOL (one port, so no Thru: Open / Short / Load). At the cable end (just before plugging into the SMA of the fixture) |
| Display | Smith chart and group delay of S11 |
| Model assumption | The fixture's wire is taken as a 50 Ω, 3 cm transmission line with VF 0.7 (round-trip delay 0.286 ns) |

**1. The fixture without the part (open)** — the screen you should see before applying the port extension.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/07-port-extension-fixture-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 The empty fixture is open yet runs round the rim
dut:
  - line 50 3cm vf 0.7
  - open
traces:
  - S11 smith
  - S11 delay
markers:
  - 100M
  - 300M
notes:
  - text 20M 0.4ns: put the round trip 0.286 ns into E-DELAY
```

</details>

**2. The fixture with 100 Ω plugged in** — read without the port extension, the value is off by the fixture's wire.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/07-port-extension-fixture-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 4 100 Ω via fixture, 82.5 Ω − j31.7 Ω at 300 MHz
dut:
  - line 50 3cm vf 0.7
  - series R 100
  - short
traces:
  - S11 smith
  - S11 delay
markers:
  - 100M
  - 300M
notes:
  - text 20M 0.4ns: the same 0.286 ns as the open
```

</details>

**3. After applying the port extension** — it returns to the single point of 100 Ω, as if the fixture's wire were not there.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/07-port-extension-fixture-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 5 After port extension, one point at 100 Ω (delay 0)
dut:
  - series R 100
  - short
traces:
  - S11 smith
  - S11 delay
markers:
  - 100M
  - 300M
notes:
  - text 20M 0.1ns: the fixture delay is gone, 0
```

</details>

## Procedure for applying the port extension

Use the same operation as 1-10 (on the H4, DISPLAY → SCALE → E-DELAY; ELECTRICAL DELAY in the original firmware)
on the fixture instead of the cable.

1. Remove R1 from the fixture (open). As in Fig. 3, the open at the right end appears to rotate clockwise
2. Enter the round-trip delay into E-DELAY. For this model it is **0.286 ns**. On the real fixture, read the
   group delay of S11 and start from that value
3. Change the value little by little until the Smith point **shrinks to a single point at the right end**. If the rotation speeds up, the sign is reversed
4. Short i10 and i7 with a thick wire and confirm it shrinks to a single point at the left end. Remove the shorting wire and plug in R1
5. If it returns to the single point of 100 Ω as in Fig. 5, the electrical length of the fixture has been removed

The port extension removes **only the delay of the wire (the phase rotation)**. The wire on the perfboard is not a 50 Ω transmission line
(it is a single wire away from the GND on row 7), so that deviation and what the inductance of the wire leaves behind
are not removed. To remove these too, use de-embedding (3-8), which measures the S-parameters of the fixture and subtracts them.

## Values to check

Calculated values. Round-trip delay 2τ (τ is tau) = 2 × 3 cm / (0.7 × c) = 0.286 ns.

| Frequency | Open (Fig. 3) | 100 Ω with the fixture (Fig. 4) | After port extension (Fig. 5) |
| --- | --- | --- | --- |
| 100 MHz | 0.0 Ω − j555.2 Ω (phase −10.3°) | 97.6 Ω − j13.1 Ω | 100.0 Ω + j0.0 Ω |
| 300 MHz | 0.0 Ω − j181.0 Ω (phase −30.9°) | 82.5 Ω − j31.7 Ω | 100.0 Ω + j0.0 Ω |
| Group delay | 0.286 ns | 0.286 ns | 0 ns |

- **Though open, it rotates 30.9° at 300 MHz and looks like a capacitance of −j181 Ω.** This is the electrical length of the fixture.
  The angle of rotation is proportional to frequency, and the group delay is a constant 0.286 ns regardless of frequency
- Read with the fixture, 100 Ω looks capacitive at 300 MHz, 82.5 Ω − j31.7 Ω. **This is not the value of the part
  but the fixture's wire**. The phase rotation is the same angle as the open (the magnitude of Γ (gamma) stays 1/3; only its direction rotates),
  so the delay set with the open works on the part as it is
- On the real fixture, a small deviation remains at high frequencies even after the port extension. What remains is the inductance of the fixture's wire
  and its deviation from 50 Ω, the same thing as the fixture limit seen in 3-6

## Verification with LTspice

In `sim/07-port-extension-fixture.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives a coil is fixed at 1 µΩ). This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (open) | 100 MHz | Phase / Z | −10.3° / 0.0 Ω − j555.2 Ω | −10.3° / −j555.2 Ω | Agrees |
| Fig. 3 | 300 MHz | Phase / Z | −30.9° / 0.0 Ω − j181.0 Ω | −30.9° / −j181.0 Ω | Agrees |
| Fig. 4 (100 Ω with the fixture) | 100 MHz | Z | 97.6 Ω − j13.1 Ω | 97.64 Ω − j13.09 Ω | Agrees |
| Fig. 4 | 300 MHz | Z | 82.5 Ω − j31.7 Ω | 82.47 Ω − j31.74 Ω | Agrees |
| Fig. 5 (after port extension) | 100 MHz, 300 MHz | Z | 100.0 Ω + j0.0 Ω | 100.00 Ω + j0.00 Ω | Agrees |

</details>

The round-trip delay 2 × 3 cm ÷ (0.7 × c) = 0.286 ns also agrees (arithmetic).

## Sources

Original work.

See also: [Electrical length (Wikipedia)](https://en.wikipedia.org/wiki/Electrical_length), [scikit-rf Documentation](https://scikit-rf.readthedocs.io/en/latest/)
