---
book: nanovna
chapter: 3
id: 3-3
title: Thru Fixture — S21 of the Fixture Alone
tier: 50
source: 自作
board: PF
device: H4
ja: ff48e1425909d3161c48824ac46b9a235a4de642
---

# 3-3 Thru Fixture — S21 of the Fixture Alone

A fixture with no part, **only a perfboard and two edge SMA connectors**. It is 3-1 (series fixture) and
3-2 (shunt fixture) with the DUT removed, and it is the reference for measuring **the loss and reflection of the fixture itself**.
Its role is the same as the Thru of calibration (1-3), but this one is for seeing
the loss "through the fixture".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/03-thru-fixture.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Thru fixture
parts:
  J1: sma 2,2 mirror
  J2: sma 8,2
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 8,2
  - J2.1 -- 8,2
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 2,1 center: CH0
  - text 8,1 center: CH1
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/03-thru-fixture.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Thru fixture on a perfboard
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
wires:
  - a10 -- x10
  - 09 -- y9 black
```

</details>

- Just join the center conductor of J1 to the center conductor of J2 with one wire along row i
- The length of this one wire becomes, as it is, **the parasitic inductance that only the fixture has**
  (measured in 3-6)
- GND joins the recessed arms of J1 and J2 (j0–j25) into one along row j right beside the signal wire.
  This keeps the return path as long as the signal wire

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (just before plugging into the SMA of the fixture) |
| Display | Log Mag of S21, Log Mag of S11 |

The screen when the fixture alone is seen as an ideal model (a 0 Ω thru).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/03-thru-fixture.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 Ideal fixture is flat (measured shift is its limit)
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 300M
notes:
  - text 20M -40dB: ideal is flat (S21 0 dB, S11 −∞ below the frame)
```

</details>

## Values to check

| Measure | Expected value (ideal) | What it shows |
| --- | --- | --- |
| S21 of the fixture alone | 0 dB | the reference that the fixture itself has no loss |
| S11 of the fixture alone | below the detection limit | the reference that the fixture itself has no reflection |
| Difference from the measurement | shift from 0 dB | **the limit of the fixture itself** (3-6 decides the frequency) |

**With the measurement of this fixture as the reference, the fixture's share can be subtracted from the DUT values
measured in 3-1 and 3-2** (de-embedding, 3-8). First learn what the reference fixture alone
looks like.

## Verification with LTspice (not applicable)

This exercise states the ideal values of the fixture alone, and there is no circuit to calculate. The 0 Ω thru of Fig. 3 was solved at 1 MHz and 300 MHz in `sim/03-thru-fixture.cir`. S21 is 0.00 dB and S11 is below the detection limit, which agrees with the figure. The limit of the fixture (the parasitic inductance) was checked in `sim/06-fixture-limit.cir` of 3-6.

## Sources

Original work.

See also: [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ), [Characteristic impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/特性インピーダンス)
