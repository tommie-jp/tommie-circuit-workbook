---
book: nanovna
chapter: 8
id: 8-13
title: S11 of a Diode Detector
tier: 200
source: 自作。1N5711 の値は STMicroelectronics のデータシート
board: PF
device: H4
ja: 48067e909f0caed454d0bac38736e5df3c46a0ae
---

# 8-13 S11 of a Diode Detector

> **The values come from LTspice and equations, not from measurement on hardware.** The diode model (series resistance 25 Ω and so on) and the
> 6 nH inductance of the pins and the board are assumptions.

The simplest circuit that turns RF power into a DC voltage is the **diode detector** (one Schottky diode and a capacitor). It is used in RF power meters,
AGC and the readout of SWR meters. A diode passes almost no current at small signals, so **as it is, its input is nearly open (S11 ≈ 0 dB)**, and
it reflects most of the power that arrives. So **51 Ω in parallel** is placed at the input to match it to the 50 Ω system.
In this exercise the NanoVNA measures how S11 changes with and without that 51 Ω, and reads **the upper frequency limit at which the detector works as a 50 Ω load**.

## Equations checked in this experiment

The diode is a 1N5711 (Schottky, DO-35). Its junction capacitance at 0 V is **2 pF maximum** (1 MHz, datasheet).

- **Small-signal resistance of the diode** R<sub>j</sub> = n V<sub>T</sub> / I<sub>S</sub>. In an unbiased detector I<sub>S</sub> is small, so R<sub>j</sub> is MΩ or more, and
  all that the input sees is **the junction capacitance C<sub>j</sub> (2 pF), the pin inductance and the series resistance**. C1 (1 nF) drops the output to GND for AC, so
  the far side of C<sub>j</sub> can be taken as GND
- **Without the 51 Ω**: the input is a 2 pF capacitance (80 kΩ at 1 MHz, 265 Ω at 300 MHz). S11 is close to 0 dB, and on the Smith chart it turns little by little from the right end (open)
  downward (capacitive)
- **With the 51 Ω**: at low frequency it is just the 51 Ω in parallel, so **S11 = (51 − 50) / (51 + 50) → −40 dB**. As the frequency rises, C<sub>j</sub> acts in parallel with the 51 Ω
  and S11 rises. Where it goes above −20 dB (SWR 1.22) is **the rough guide to the upper limit of this detector**, about 300 MHz

**It changes with the input power**: the values above are small-signal values (around 0 V). With the CH0 output (below 0 dBm, 0-3) applied, the diode rectifies a little,
C1 charges, an average current flows and R<sub>j</sub> falls. Without the 51 Ω this change shows in the S11 reading (with the 51 Ω it is hidden).
On a model whose output can be lowered, lower it for the measurement.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/13-diode-detector-s11.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Schottky diode detector (51 Ω termination at input)
parts:
  J1: sma 2,3 mirror CH0
  R1: resistor 4,3 4,5 51
  D1: schottky 5,3 7,3 1N5711
  C1: capacitor 8,3 8,5 1n
  RL: resistor 10,3 10,5 10k
  OUT: port 12,3 out
  G1: ground 2,4
  G2: ground 4,5
  G3: ground 8,5
  G4: ground 10,5
wires:
  - J1.1 -- 4,3 -- 5,3
  - 7,3 -- 8,3 -- 10,3 -- 12,3
  - J1.2 -- 2,4
```

</details>

- R1 (51 Ω) is the input termination. **Without it, the detector is nearly open as seen from the 50 Ω system** (Fig. 4 below)
- The anode of D1 is the input and the cathode the output. On the positive half cycle C1 charges and a positive DC voltage appears at OUT
- C1 (1 nF) and RL (10 kΩ) are the output filter and the discharge path. The time constant is 10 µs
- Read the DC at OUT with a multimeter (this exercise looks only at S11)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/13-diode-detector-s11.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  h: 1.6mm
  material: FR-4
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (part side, 1 edge SMA)
parts:
  J1: sma/female-edge a10 09
  R1: resistor c10 c7 51
  D1: diode e10 h10 1N5711
  C1: capacitor j10 j7 1n
  RL: resistor l10 l7 10k
wires:
  - a10 -- c10
  - c10 -- e10
  - h10 -- j10
  - j10 -- l10
  - l10 -- n10
  - 09 -- b9 black
  - b9 -- b5 black
  - b5 -- c5 black
  - c5 -- j5 black
  - j5 -- l5 black
  - l5 -- n5 black
  - c7 -- c5 black
  - j7 -- j5 black
  - l7 -- l5 black
notes:
  - mark n10 yellow
  - text n11 red large bold center: OUT
  - mark n5 yellow
  - text n4 red large bold center: GND
```

</details>

- **Put R1 right next to the center pin of the SMA (column c), with short pins.** If the wire from here to the SMA is long, it becomes a line in front of the 51 Ω, and S11 breaks down at the upper frequencies
- The cathode of D1 (striped side) is at h10. Cut the diode pins short too (about 6–8 nH per 1 cm of pin as a rough guide)
- The GND strip is row 5. Bring it down from the SMA arm (`09`) by the shortest path
- The yellow dots are where the multimeter goes (OUT and GND). They are not wired permanently

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| D1 | Schottky diode (DO-35) | 1N5711 (70 V, junction capacitance 2 pF or less) |
| R1 | resistor (1/4 W) | 51 Ω |
| C1 | multilayer ceramic capacitor | 1 nF (102) |
| RL | resistor (1/4 W) | 10 kΩ |
| J1 | SMA connector (edge mount) | — |

## Sweep settings

The instrument is a VNA (NanoVNA-H4, the same with the LiteVNA64). Only one port (S11) is used; CH1 is not used. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz (up to the rough upper limit of the perfboard fixture, 3-6) |
| Points | 201 |
| Calibration | SOL (Open, Short, Load) at the end of the CH0 cable |
| Display | S11 Log Mag and Smith |
| Order | Measure with R1 fitted (Fig. 3), then with R1 removed (Fig. 4) |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/13-diode-detector-s11-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 201
title: Fig. 3 With R1 (51 Ω), 100 MHz −30 dB, 300 MHz −20 dB
dut:
  - shunt R 51
  - shunt C 2p esr 25 esl 6n
  - open
traces:
  - S11 logmag
  - S11 smith
markers:
  - 1M
  - 100M
  - 300M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/13-diode-detector-s11-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 201
title: Fig. 4 Without R1, nearly open (−0.3 dB at 300 MHz)
dut:
  - shunt C 2p esr 25 esl 6n
  - open
traces:
  - S11 logmag 0.1dB
  - S11 smith
markers:
  - 1M
  - 100M
  - 300M
```

</details>

- In Fig. 3 the Smith point starts right next to the center and moves downward (capacitive) with frequency. In Fig. 4 it turns downward along the outer circle from the right end (open)
- S11 in Fig. 4 does not reach 0 dB and is −0.3 dB at 300 MHz because the series resistance of the diode (assumed 25 Ω) absorbs a little power

## Values to check

Calculated values (LTspice and the figure readings, both from the same model).

| Frequency | S11 (with R1) | S11 (without R1) |
| --- | --- | --- |
| 1 MHz | −40.1 dB | −0.00 dB |
| 100 MHz | −29.6 dB | −0.03 dB |
| 300 MHz | −20.3 dB (48.3 − j9.4 Ω) | −0.32 dB (25 − j254 Ω) |

- **With R1, S11 goes above −20 dB at 300 MHz.** To use it above this, change the diode to one with a smaller C<sub>j</sub>, or remove the pins by building on a copper-clad board
- In Fig. 4, if S11 falls slightly when the CH0 output is raised (R<sub>j</sub> falls through rectification), that is evidence the diode is working. In Fig. 3 it does not change
- Working back from the −j254 Ω without R1 at 300 MHz gives a capacitance of 2.1 pF (C<sub>j</sub> 2 pF plus the pins). If the measured value is larger, add the stray capacitance of the board (4-16)

## Verification with LTspice

`sim/13-diode-detector-s11.cir` puts Fig. 1 through `.ac` (a 2 V, 50 Ω source makes the incident wave 1, and S11 = V(in) − 1). R1 was run two ways: 51 Ω, and
1 GΩ, the same as removing it. The 1N5711 model (I<sub>S</sub> 0.2 nA, series resistance 25 Ω, C<sub>JO</sub> 2 pF) and the 6 nH of the pins are assumptions. This is not a measurement.

<details><summary>Results table</summary>

| Item | Figure reading (check) | LTspice | Verdict |
| --- | --- | --- | --- |
| S11, with R1, 1 MHz | −40.08 dB (Fig. 3) | −40.08 dB | Agrees |
| S11, with R1, 100 MHz | −29.63 dB (Fig. 3) | −29.64 dB | Agrees |
| S11, with R1, 300 MHz | −20.26 dB, 48.2 − j9.4 Ω (Fig. 3) | −20.28 dB, 48.3 − j9.4 Ω | Agrees |
| S11, without R1, 300 MHz | −0.32 dB, 25.0 − j253.9 Ω (Fig. 4) | −0.32 dB, 25.0 − j254 Ω | Agrees |

</details>

## Sources

- [STMicroelectronics, 1N5711 datasheet (2001)](https://web.archive.org/web/20201019161825/https://www.st.com/resource/en/datasheet/1n5711.pdf) (Internet Archive copy):
  reverse breakdown voltage 70 V, V<sub>F</sub> 0.41 V or less (1 mA), junction capacitance 2 pF or less (0 V, 1 MHz)

See also: [Detector (radio) (Wikipedia)](https://en.wikipedia.org/wiki/Detector_(radio))
