---
book: nanovna
chapter: 3
id: 3-10
title: Commercial Test Boards Compared with a Homemade Fixture
tier: 100
source: 自作
board: PF
device: H4
ja: b7c0812c667b29e48c0c812f75f5d09e69717e15
---

# 3-10 Commercial Test Boards Compared with a Homemade Fixture

Around the NanoVNA, practice boards are sold under names such as "RF Demo Kit" or "test board": one board that carries a thru,
Open / Short / Load, an attenuator and filters side by side.
Compared with the homemade perfboard fixtures (3-1 to 3-6), **where do they differ, and how far can they be used the same way**?
Check it with the thru. What is on the board differs from product to product, so look at the printing on your board and its manual.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## What differs

| | Homemade (perfboard, the thru of 3-6) | Commercial test board |
| --- | --- | --- |
| Line | One wire run over the holes. GND is only one wire on the next row | A **microstrip** of set width (a line aimed at 50 Ω) on a board whose back is all GND |
| SMA | Edge SMA soldered to the edge | Edge SMA for boards, with GND close around the pin |
| Behavior at high frequency | The line looks like an **inductance** (52 nH in 3-6) | The line looks like a **transmission line** (it has delay, but little reflection) |
| Rebuilding | Quick. You can plug in any part to measure | Not possible. You can measure only what is on it |

**Looks like a transmission line** means that the characteristic impedance of the line is close to 50 Ω, so its length only becomes delay (phase rotation)
and it gives almost no reflection. Delay can be removed with port extension (3-7), but the reflection of an inductance
cannot (it needs the de-embedding of 3-8).

## Schematic

The two thrus are drawn side by side as models (equivalent circuits).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/10-commercial-test-board.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Thru equivalents (top homemade, bottom commercial)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 6,2 52n
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
  J3: sma 2,5 mirror CH0
  T1: tline 4,5 6,5 50
  J4: sma 8,5 CH1
  G3: ground 2,6
  G4: ground 8,6
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
  - J3.1 -- 4,5
  - 6,5 -- J4.1
  - J3.2 -- 2,6
  - J4.2 -- 8,6
notes:
  - text 5,1 center: "Homemade (3-6), line is an inductance"
  - text 5,4 center: "Commercial, 50 Ω microstrip"
```

</details>

- L1 (52 nH) is the parasitic inductance of the homemade thru, estimated in 3-6 from the empirical formula of 8-3
- T1 is the thru line of the commercial board. It is assumed to be a 3 cm FR-4 microstrip (VF 0.55, the table of 1-10).
  0.5 nH is assumed to remain at each joint between an SMA pin and the line (estimate)

## Wiring diagram

The homemade side uses the thru fixture of 3-6 as it is (the full width of a 5×7 cm perfboard, 23 holes between the center conductors). The commercial board
is not a perfboard, so it is not drawn (find the thru section from the printing on the board).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/10-commercial-test-board.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Homemade thru fixture (same as Fig. 2 of 3-6)
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
wires:
  - a10 -- x10
  - 09 -- y9 black
```

</details>

Fig. 2 is the homemade thru fixture (seen from the component side, the same as Fig. 2 of 3-6).

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | SOLT, at the end of the cables (do not calibrate with the Open / Short / Load of the commercial board: if you calibrate with one of the things being compared, you cannot compare them) |
| Display | S11 Log Mag and S21 phase |

**1. Homemade thru** — the screen you should see (the same model as 3-6).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/10-commercial-test-board-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 Homemade thru — S11 is −3.1 dB at 300 MHz
dut:
  - series R 0 esl 52.1n
traces:
  - S11 logmag
  - S21 phase 20deg
markers:
  - 100M
  - 300M
```

</details>

**2. Thru of the commercial test board** — with the same settings.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/10-commercial-test-board-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 4 Commercial thru — S11 stays low, delay turns phase
dut:
  - series L 0.5n
  - line 50 3cm vf 0.55
  - series L 0.5n
traces:
  - S11 logmag
  - S21 phase 10deg
markers:
  - 100M
  - 300M
```

</details>

## Values to check

Calculated values (from the models).

| Frequency | Homemade S11 (Fig. 3) | Commercial S11 (Fig. 4) | Homemade S21 phase | Commercial S21 phase |
| --- | --- | --- | --- | --- |
| 100 MHz | −10.1 dB | −44.1 dB | −18.1° | −6.9° |
| 300 MHz | −3.1 dB | −35.1 dB | −44.5° | −20.7° |

- **The reflection (S11) of the commercial board is more than 30 dB lower.** In the homemade fixture the 52 nH of the 23-hole wire becomes
  reflection as it is; in the commercial board only the small inductance of the joints remains
- **The phase turns further in the homemade fixture, but for a different reason.** The commercial phase is the delay of the line (0.18 ns
  for 3 cm) and turns in a straight line in proportion to frequency. It is not a defect: port extension (3-7) removes it.
  The homemade phase comes from the reactance of 52 nH, not from delay. It is not proportional to frequency
  (at 3 times the frequency it goes from −18.1° to −44.5°, about 2.5 times), and it comes paired with the S11 reflection, so port extension
  cannot remove it (it needs the de-embedding of 3-8). Fig. 3 and Fig. 4 both use the same 45°/division frame, and
  in both the phase stays under one division
- The homemade fixture passes the −20 dB guide for S11 at about 31 MHz (3-6). At 300 MHz it is −3.1 dB and
  cannot be used as a fixture. On the commercial board that limit extends above 300 MHz.
  **Use the homemade fixture, where you can plug in any part (up to HF), and the commercial board with its clean line (VHF and above)**
  according to what you measure and at what frequency
- The Load and Open / Short of the commercial board can also be compared by the same procedure as the homemade 3-4 (how close they come
  to the center, the right end and the left end of the Smith chart)

## Verification with LTspice

In `sim/10-commercial-test-board.cir`, the `dut:` models of the figures were run through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (homemade, 52.1 nH) | 100 MHz | S11 / S21 phase | −10.1 dB / −18.1° | −10.14 dB / −18.1° | Agrees |
| Fig. 3 | 300 MHz | S11 / S21 phase | −3.1 dB / −44.5° | −3.09 dB / −44.5° | Agrees |
| Fig. 4 (commercial, 0.5 nH + 3 cm, VF 0.55 + 0.5 nH) | 100 MHz | S11 / S21 phase | −44.1 dB / −6.9° | −44.10 dB / −6.9° | Agrees |
| Fig. 4 | 300 MHz | S11 / S21 phase | −35.1 dB / −20.7° | −35.05 dB / −20.7° | Agrees |

</details>

## Sources

Original work. What is on a commercial test board differs from product to product, so these are not the values of a particular product:
the models compare a microstrip line with a perfboard wire.

See also: [Characteristic impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/特性インピーダンス), [Impedance matching (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インピーダンス整合)
