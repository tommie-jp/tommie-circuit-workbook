---
book: nanovna
chapter: 3
id: 3-2
title: Shunt Fixture
tier: 50
source: 自作
board: PF
device: H4
ja: 89ffaeb31aca3c5afb97bd205450990c6935a89d
---

# 3-2 Shunt Fixture

The series fixture of 3-1 put the part **between** CH0 and CH1. This fixture keeps CH0 and CH1
joined directly and branches the part **from the middle of that line to GND**. It is used to measure leakage current to GND
(noise-suppression parts) and the capacitance or inductance to GND.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/02-shunt-fixture.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Shunt fixture
parts:
  J1: sma 2,2 mirror
  J2: sma 8,2
  R1: resistor 4,2 4,4 100
  G1: ground 2,3
  G2: ground 8,3
  G3: ground 4,4
wires:
  - J1.1 -- 4,2 -- 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 2,1 center: CH0
  - text 8,1 center: CH1
```

</details>

- CH0–CH1 stay **joined directly**. R1 (DUT) branches from the middle of that line to GND
- Here 100 Ω is put in for now, to check that the fixture was built correctly

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/02-shunt-fixture.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Shunt fixture on a perfboard
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  R1: resistor h10 h7 100
wires:
  - a10 -- h10
  - h10 -- x10
  - h7 -- GND black
  - 09 -- b9 black
  - b9 -- GND black
  - y9 -- o9 black
  - o9 -- o7 black
  - o7 -- h7 black
```

</details>

- Row 10 runs in a straight line from J1 (CH0) to J2 (CH1). R1 branches down from h10 (to h7) and
  connects to the GND bus on row 7 (b7–o7)
- **Keep the run from the root of the branch on the center conductor (h10) to the part short**. For the same reason as in 3-1,
  a long branch becomes inductance and shifts the value at high frequency (3-6)

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (just before plugging into the SMA of the fixture) |
| Display | Log Mag of S21, Log Mag of S11 |

The **screen you should see** with 100 Ω branched to GND (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/02-shunt-fixture.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 Ideal fixture, 100 Ω as a shunt (flat)
dut:
  - shunt R 100
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 10M
  - 300M
notes:
  - text 20M -40dB: S21 −1.94 dB, S11 −13.98 dB (opposite of series 3-1)
```

</details>

## Values to check

With Z in parallel (to GND) in a 50 Ω system, S21 = 2Z / (2Z + 50) and
S11 = −50 / (2Z + 50).

| What is put in | S21 | S11 | What it shows |
| --- | --- | --- | --- |
| 100 Ω resistor | −1.94 dB | −13.98 dB | the fixture is built correctly |
| Thick copper wire (0 Ω, shorted to GND) | the smaller the better | 0 dB | a perfect short to GND. The reference that pairs with the "open" of 3-1 |
| Nothing (branch left open) | 0 dB | the smaller the better | leakage of the branch itself (the same idea as the open of the series fixture of 3-1) |

**The numbers come out the opposite way from the series fixture (3-1)**. In series, "the smaller the Z, the more passes through
(S21 approaches 0 dB)"; as a shunt, "the larger the Z, the more passes through". Remember that which
fixture you measure with reverses the direction in which S21 rises or falls with the size of the part.

## Verification with LTspice

In `sim/02-shunt-fixture.cir`, the `dut:` model of the figure was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives a coil is fixed at 1 µΩ). This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (shunt 100 Ω) | 10 MHz, 300 MHz | S21 | −1.94 dB (flat) | −1.94 dB | Agrees |
| Same | Same | S11 | −13.98 dB | −13.98 dB (33.3 Ω at the input) | Agrees |

</details>

## Sources

Original work.

See also: [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ), [Characteristic impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/特性インピーダンス)
