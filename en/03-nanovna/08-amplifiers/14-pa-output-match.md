---
book: nanovna
chapter: 8
id: 8-14
title: Output Matching of a Low-Power Power Amplifier
tier: 200
source: 自作。2SC3355 の定格は NEC (現 Renesas) のデータシート
board: CB
device: H4
ja: 73996ec3a7471ea9ff482f347c5265d91fdca374
---

# 8-14 Output Matching of a Low-Power Power Amplifier

> **The values come from equations and LTspice (ideal lossless parts), not from measurement on hardware.**

In a **power amplifier** such as the final stage of a transmitter, a **matching network transforms** the 50 Ω antenna so that the collector of the transistor sees "the resistance that lets it deliver the power wanted"
(the load-line resistance). Matching in a small-signal amplifier (8-1 to 8-5) is for reducing reflection, but output matching in a power amplifier is
**for setting the power that the supply voltage can deliver**, and the target resistance is not 50 Ω.
This exercise considers a 2SC3355 stage that delivers about 100 mW (+20 dBm) at 144 MHz from 5 V, and builds an L network that shows the collector **100 Ω**
on a copper-clad board. **A 100 Ω resistor is fitted in place of the transistor**, and the VNA looks in from the output SMA to check that it matches 50 Ω.

## Equations checked in this experiment

**Load-line resistance**: the collector voltage swings from near 0 V (the saturation V<sub>CE(sat)</sub>, about 0.5 V) to near 2 V<sub>CC</sub> (the supply comes in through a choke, so
the center is V<sub>CC</sub>). To deliver a power P with an amplitude V<sub>p</sub> = V<sub>CC</sub> − V<sub>CE(sat)</sub> = 4.5 V,

R<sub>L</sub> = V<sub>p</sub>² / (2 P) = 4.5² / (2 × 0.1 W) ≈ **100 Ω**

Run in class A, the collector current must be V<sub>p</sub> / R<sub>L</sub> = 45 mA or more. With an idle current of 50 mA, the transistor dissipation is
5 V × 50 mA = 250 mW, within the maximum of the 2SC3355 (600 mW, I<sub>C</sub> 100 mA).

**L network (100 Ω → 50 Ω, 144 MHz)**: Q = √(100 / 50 − 1) = 1. A parallel susceptance of 1 / (Q × 100) = 0.01 S (siemens) on the collector side,
and a series reactance of Q × 50 = 50 Ω on the 50 Ω side.

- Series L2: 50 Ω / (2π (π is pi) × 144 MHz) = 55 nH → **56 nH** (E12)
- Parallel C: 0.01 S / (2π × 144 MHz) = 11.1 pF. **The choke L1 that brings in the supply (330 nH, 299 Ω at 144 MHz)** comes in parallel here
  and subtracts −0.0033 S, so C2 is the 0.0133 S worth: **14.8 pF → 15 pF** (E12)
- C3 (1 nF) blocks DC (1.1 Ω at 144 MHz)

This network is a low-pass form (series L, parallel C), so it also lowers the second and third harmonics of the collector a little. But Q = 1 is not enough, and a real transmitter
puts a low-pass filter (6-1) after it.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/14-pa-output-match.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Output matching network (RD 100 Ω in place of Q1)
parts:
  RD: resistor 3,4 3,6 100
  C2: capacitor 5,4 5,6 15p
  L1: inductor 7,2 7,4 330n
  VCC: vcc 7,1 5V
  C4: capacitor 9,1 9,2 1n
  L2: inductor 8,4 10,4 56n
  C3: capacitor 11,4 12,4 1n
  J1: sma 14,4 CH0
  G1: ground 3,6
  G2: ground 5,6
  G3: ground 9,2
  G4: ground 14,5
wires:
  - 3,4 -- 5,4 -- 7,4 -- 8,4
  - 7,1 -- 7,2
  - 7,1 -- 9,1
  - 10,4 -- 11,4
  - 12,4 -- J1.1
  - J1.2 -- 14,5
notes:
  - text 3.2,3.6 small left: Q1 collector here
```

</details>

- RD is a 100 Ω fitted **only for the measurement**. In the real circuit the collector of the 2SC3355 comes here (emitter to GND, base from the previous stage)
- L1 is the choke (it brings 5 V to the collector), and C4 drops that 5 V end to GND at high frequency. For the measurement the 5 V need not be connected
  (C4 grounds it for AC, so the screen is the same)
- In normal use the signal flows from the left (collector) to the right (output). The VNA looks in the opposite direction, from the output J1

## Wiring diagram

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/copper/14-pa-output-match.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
title: Fig. 2 Output match, Manhattan build on copper-clad board
board:
  size: 50x30mm
  ground: front
style:
  back: off
copper:
  COL: pad 15,15 4x4mm
  M: pad 30,15 4x4mm
  S1: pad 47.5,15 5x2mm
  VCC: pad 15,5 4x4mm
parts:
  J1: sma right 15 CH0
  RD: resistor COL 15,24 100
  C2: capacitor COL 8,22 15p
  L1: inductor COL VCC 330n
  C4: capacitor VCC 24,5 1n
  L2: inductor COL M 56n
  C3: capacitor M S1 1n
notes:
  - text 6,13: Q1 C
```

</details>

- The front of a single-sided copper-clad board (50 mm × 30 mm) is GND, and islands (4 mm square) are glued on. COL is the collector island, and the collector pin of Q1 (2SC3355, TO-92) is
  soldered here. **For the measurement, Q1 is not fitted: fit RD (100 Ω) from the COL island to the GND on the front, with short pins**
- C2 goes from COL to the GND on the front, with the shortest pins. If the pins of C2 are long, their series inductance makes C2 look larger and the match moves down
- L2 (56 nH) and L1 (330 nH) are drawn as leaded parts, but chip inductors (2012) or hand-wound air-core coils are fine too. A 330 nH chip has its self-resonance
  at a few hundred MHz, so check in its documentation that it is well above 144 MHz (rough guide)
- The wavelength at 144 MHz is 2 m, and the distance between islands (15 mm) is about 3° of electrical length. At this frequency the circuit can be built with Manhattan islands (3-11)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN RF transistor (TO-92) | 2SC3355 (V<sub>CEO</sub> 12 V, I<sub>C</sub> 100 mA, 600 mW, f<sub>T</sub> 6.5 GHz). Not fitted for the measurement |
| RD | resistor (1/4 W, pins cut to about 3 mm) | 100 Ω (only for the measurement, in place of Q1) |
| C2 | ceramic capacitor (C0G) | 15 pF |
| C3, C4 | ceramic capacitor | 1 nF (102) |
| L1 | inductor (choke) | 330 nH |
| L2 | inductor | 56 nH |
| J1 | SMA connector (edge mount) | — |
| — | power supply | 5 V (only when running with Q1 fitted, about 50 mA) |

## Sweep settings

The instrument is a VNA (NanoVNA-H4, the same with the LiteVNA64). Only one port (S11) is used. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 50–300 MHz |
| Points | 201 |
| Calibration | SOL at the end of the CH0 cable |
| Display | S11 Log Mag and Smith |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/14-pa-output-match.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50M-300M 201
title: Fig. 3 S11 at output (100 Ω for Q1), 50 Ω at 144 MHz
dut:
  - series C 1n
  - series L 56n
  - shunt C 15p
  - shunt L 330n
  - shunt R 100
  - open
traces:
  - S11 logmag
  - S11 smith
markers:
  - 100M
  - 144M
  - 160M
notes:
  - band 144M 146M: 2 m band
```

</details>

- **At 144 MHz S11 is about −38 dB**, and the Smith point is at the center. It is below −20 dB from about 128 to 157 MHz
- At 100 MHz it is −12 dB, to the right of the center on the Smith chart (the higher-resistance side). As the frequency rises the point passes through the center and leaves toward the upper left (inductive)

## Values to check

Calculated values (LTspice and the figure readings).

| Frequency | S11 (RD 100 Ω) | S11 (with C<sub>ob</sub> 1 pF of Q1 added) |
| --- | --- | --- |
| 100 MHz | −12.1 dB | −12.8 dB |
| 130 MHz | −21.3 dB | −24.2 dB |
| 144 MHz | −38.9 dB (49.0 − j0.4 Ω; Fig. 3 gives −38.5 dB) | −25.1 dB |
| 160 MHz | −18.3 dB | −15.4 dB |

- **If the dip has moved below 144 MHz, there is too much parallel capacitance** (the pins of C2, the stray capacitance of the island). Change C2 to 12 pF or make the island smaller
- Fitting Q1 adds its output capacitance C<sub>ob</sub> (datasheet typical 0.65 pF, maximum 1 pF, at 10 V) to C2, and the dip falls to 138 MHz
  (for 1 pF, LTspice). Make C2 1 pF smaller to bring it back. At 5 V, C<sub>ob</sub> is a little larger than the 10 V value (junction capacitance increases as the voltage falls)
- Changing RD from 100 Ω to 82 Ω or 120 Ω and measuring makes the dip shallower, about −20 dB. **The match is set by the resistance value** (changing the load-line resistance also changes the power that can be delivered)
- To measure S21 (gain) while delivering power with Q1 fitted, **put a 30 dB attenuator between the output and CH1** (do not put +20 dBm into CH1, 0-3)

## Verification with LTspice

`sim/14-pa-output-match.cir` puts Fig. 1 through `.ac` from the output J1 (a 2 V, 50 Ω source makes the incident wave 1, and S11 = V(o) − 1; the coils are lossless).
C<sub>ob</sub> of Q1 was run two ways, 0 and 1 pF. This is not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| S11 (144 MHz) | −38.47 dB in Fig. 3 (48.9 − j0.4 Ω) | −38.90 dB (48.95 − j0.43 Ω) | Agrees (the difference is the 1.1 Ω of C4, not included in the figure's model) |
| S11 (100 MHz, 160 MHz) | −12.13 dB, −18.23 dB in Fig. 3 | −12.09 dB, −18.26 dB | Agrees |
| dip with C<sub>ob</sub> 1 pF | moves down | −30.0 dB at 137.7 MHz | Agrees |
| load-line resistance | 100 Ω (equation) | — | Equation only (the transistor is not modeled) |

</details>

## Sources

- [NEC, 2SC3355 datasheet (P10355EJ3V1DS00)](https://static.chipdip.ru/lib/225/DOC000225164.pdf): V<sub>CEO</sub> 12 V, I<sub>C</sub> 100 mA, P<sub>T</sub> 600 mW,
  f<sub>T</sub> 6.5 GHz, C<sub>ob</sub> 0.65 pF (typical), pin order B, E, C

See also: [Impedance matching (Wikipedia)](https://en.wikipedia.org/wiki/Impedance_matching), [Power amplifier classes (Wikipedia)](https://en.wikipedia.org/wiki/Power_amplifier_classes)
