---
book: nanovna
chapter: 7
id: 7-25
title: RFID 13.56 MHz loop
tier: 200
source: 自作
board: PF
device: H4
ja: 2a51add5ce649de61b7d45214f0da1232459ca3c
---

# 7-25 RFID 13.56 MHz loop

A device that reads transit IC cards and NFC tags (a reader) couples to the tag by a magnetic field through a 13.56 MHz **loop** (a ring of wire wound a few turns).
The wavelength is as long as 22 m, and a palm-sized loop radiates almost nothing. The loop acts as a **coil**: it
delivers a magnetic field to the tag and couples with the tag's coil like a transformer.

The transmitter circuit of a reader assumes 50 Ω, so a **matching network** is needed to make the loop (a 1 µH coil with a small loss) look like
50 Ω at 13.56 MHz. Here two capacitors, a series C1 and a parallel C2, do the matching, and a
**damping resistor** R1 that lowers the Q (quality factor) secures the bandwidth through which the tag's reply (sidebands) passes.

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **X<sub>L</sub> = ωL = 2πfL** | Reactance of the loop. 85.2 Ω for L = 1.0 µH at 13.56 MHz. ω (omega) is the angular frequency, π (pi) the ratio of circumference to diameter |
| **Q = ωL / (R<sub>loss</sub> + R1)** | Q of the loop. 170 with only the loss R<sub>loss</sub> = 0.5 Ω, 22.4 with R1 = 3.3 Ω added |
| **B = f / Q** | Rough guide to the 3 dB bandwidth. 605 kHz at Q 22.4 |
| **f<sub>sc</sub> = f / 16 = 847.5 kHz** | The subcarrier an ISO/IEC 14443 tag uses for its reply. The sidebands stand at 13.56 ± 0.85 MHz |
| **C2 raises R, C1 cancels X** | The parallel C2 lifts the small series R (3.8 Ω) up to 50 Ω, and the series C1 cancels the remaining inductive part (the same idea as the L network matching of 7-4) |

The Q of a reader loop is usually held to about 20–30 (rough guide). Left at Q 170, the bandwidth is only 80 kHz,
which cuts off the sidebands of the tag's reply. R1 is the part for this: it throws away a little power to buy bandwidth.

## Schematic

The loop L1 is stretched outside the board, and its two ends are soldered to the board. R<sub>loss</sub> (0.5 Ω) is the loss of the loop wire, not a part.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/25-rfid-13mhz-loop.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 13.56 MHz loop, matching (C1, C2) and damping R1
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 3,2 5,2 39p
  C2: capacitor 6,2 6,4 100p
  R1: resistor 7,2 9,2 3.3
  L1: inductor 10,2 10,4 1u l=$L_1$
  G1: ground 2,3
  G2: ground 6,4
  G3: ground 10,4
wires:
  - J1.1 -- 3,2
  - 5,2 -- 6,2 -- 7,2
  - 9,2 -- 10,2
  - J1.2 -- 2,3
notes:
  - text 11.2,3 left: loop (incl. 0.5 Ω loss)
```

</details>

## Parts

| Part | Value | Note |
| --- | --- | --- |
| C1 | 39 pF | ceramic (C0G / NP0), leaded. The calculated 38.4 pF rounded to E12 |
| C2 | 100 pF | ceramic (C0G / NP0), leaded |
| R1 | 3.3 Ω | 1/4 W carbon film. Damping resistor |
| L1 | 1.0 µH (rough guide) | loop. 1 mm enameled wire wound 3 turns into a 6 cm × 6 cm square (rough guide; measure it first after winding) |
| J1 | SMA (female, edge) | to CH0 of the NanoVNA |
| Board | 7×5 cm (24 × 18 holes), 1.6 mm FR-4 | only three parts. 13.56 MHz exceeds the range of the board (10 MHz), but in this book edge-SMA fixtures with wires cut to a few mm are built on perfboard up to 300 MHz (preface) |

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/perfboard/25-rfid-13mhz-loop.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Perfboard (part side), loop ends at L1
parts:
  J1: sma/female-edge a10 09
  C1: capacitor e10 h10 39p
  C2: capacitor j11 j14 100p
  R1: resistor k10 n10 3.3
  L1: inductor q10 q13 1u
wires:
  - a10 -- e10
  - h10 -- j10
  - j10 -- k10
  - j10 -- j11
  - n10 -- q10
  - 011 -- b11 black
  - b11 -- b15 black
  - b15 -- j15 black
  - j14 -- j15 black
  - j15 -- q15 black
  - q13 -- q15 black
```

</details>

- At the place of L1 (q10 and q13), insert the two ends of the loop wire and solder them. The loop sticks out to the right of the board
- GND is gathered into one black wire on row 15, joining the outer conductor of J1, C2 and the return of the loop
- C1 and C2 span 4 holes (an address difference of 3)

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 12.8 MHz–14.3 MHz |
| Points | 301 (every 5 kHz) |
| Calibration | SOLT (at the end of the CH0 coax) |
| Display | S11 Smith chart and SWR |
| Placement | No metal, IC cards or smartphones within 20 cm of the loop (they couple and shift the resonance) |

**First measure the loop alone**: Before fitting the parts, attach the two ends of the loop directly to the center and outer conductor of J1 and read X at 13.56 MHz.
L = X / (2π × 13.56 MHz); X = 85.2 Ω gives 1.00 µH. If L differs, recalculate C1 and C2 (the last item of the values to check).

The **screen you should see** for the built circuit.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/25-rfid-13mhz-loop-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 12.8M-14.3M 301
title: Fig. 3 SWR 1.08 at 13.56 MHz, SWR 2 width 13.32–13.76 MHz
dut:
  - series C 39p
  - shunt C 100p
  - series R 3.3
  - series L 1u esr 0.5
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 13.32M
  - 13.56M
  - 13.76M
```

</details>

The **screen you should see** with R1 replaced by a 0 Ω wire (no damping).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/25-rfid-13mhz-loop-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 12.8M-14.3M 301
title: Fig. 4 Without R1 no match to 50 Ω — SWR 7.81 at 13.56 MHz
dut:
  - series C 39p
  - shunt C 100p
  - series L 1u esr 0.5
  - short
traces:
  - S11 smith
  - S11 swr 10
markers:
  - 13.32M
  - 13.56M
  - 13.76M
```

</details>

- In Fig. 3 the Smith point passes right next to the center at 13.56 MHz. The SWR dip is at 13.54 MHz
- In Fig. 4 the point passes near the r = 0.13 circle and does not reach the center (the SWR scale is 10 per division; at the 1 per division of Fig. 3 it would go off the top). The matching network was calculated for 3.8 Ω including R1, so
  **R1 is not only for bandwidth but also part of the match**

## Values to check

Calculated values (L1 = 1.0 µH and R<sub>loss</sub> = 0.5 Ω are rough guides).

| Frequency | Z in Fig. 3 (with R1) | SWR in Fig. 3 | Z in Fig. 4 (without R1) | SWR in Fig. 4 |
| --- | --- | --- | --- | --- |
| 13.32 MHz | 41.9 − j31.4 Ω | 2.00 | 5.6 − j27.1 Ω | 11.63 |
| 13.56 MHz | 49.9 + j4.0 Ω | 1.08 | 6.7 + j9.8 Ω | 7.81 |
| 13.76 MHz | 58.6 + j38.2 Ω | 2.03 | 7.8 + j45.7 Ω | 11.77 |

- **The SWR 2 width is 13.32–13.76 MHz (434 kHz)**. The subcarrier sidebands (12.71 MHz and 14.41 MHz) fall outside SWR 2, but
  in a reader the sidebands are received by the receiving circuit, so this width is enough for the match on the sending side (rough guide).
  If the bandwidth is not enough, make R1 larger (Q ≈ 16 with 4.7 Ω; recalculate C1 and C2 for it)
- If the dip moves away from 13.56 MHz, adjust **the dip frequency with C2 and the dip depth with C1** (the parallel C2 moves the resonance, and the series C1
  moves the point along the R circle toward the center). For the adjustment, add a trimmer of about 10 pF in parallel with C2
- How to choose C when the measured L differs from 1.0 µH (calculated values): for L = 0.8 µH, C2 = 125 pF and C1 = 48 pF;
  for L = 1.2 µH, C2 = 83 pF and C1 = 32 pF (the total R is kept at the same 3.8 Ω)
- This exercise only measures with the small output of the VNA. To drive this loop with a high-power transmitter circuit and make a reader,
  procedures under the Radio Act (high-frequency equipment) may be required

## Reading the tag resonance

Placing an NFC tag over a small loop and reading the parallel resonance of the tag, through the coupling of the two coils, as a peak of R in S11 is split out into [side note: reading the tag resonance with the 7-25 loop (in Japanese)](../../../03-nanovna/07-antennas/25-rfid-tag-resonance/README.md). For an NTAG213 (input capacitance 50 pF) the resonance is about 14.2 MHz, a little above 13.56 MHz (calculated).

## Verification with LTspice

`sim/25-rfid-13mhz-loop.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source, with the end of the one-port model shorted;
the loss of the loop is 0.5 Ω in series with L; the default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 13.32 MHz | SWR / R / \|X\| | 2.00 / 41.9 Ω / 31.4 Ω | 2.00 / 41.9 Ω / 31.4 Ω | Agrees |
| Fig. 3 | 13.56 MHz | SWR / R / \|X\| | 1.08 / 49.9 Ω / 4.0 Ω | 1.08 / 49.9 Ω / 4.0 Ω | Agrees |
| Fig. 3 | 13.76 MHz | SWR / R / \|X\| | 2.03 / 58.6 Ω / 38.2 Ω | 2.03 / 58.6 Ω / 38.2 Ω | Agrees |
| Fig. 4 | 13.32 MHz | SWR / R / \|X\| | 11.63 / 5.6 Ω / 27.1 Ω | 11.63 / 5.6 Ω / 27.1 Ω | Agrees |
| Fig. 4 | 13.56 MHz | SWR / R / \|X\| | 7.81 / 6.7 Ω / 9.8 Ω | 7.81 / 6.7 Ω / 9.8 Ω | Agrees |
| Fig. 4 | 13.76 MHz | SWR / R / \|X\| | 11.77 / 7.8 Ω / 45.7 Ω | 11.77 / 7.8 Ω / 45.7 Ω | Agrees |

</details>

All 6 points agree with the figure readings. The sign of X from `.meas` cannot be trusted, so X was compared by magnitude.

## Sources

Original work. The 13.56 MHz proximity IC card scheme and the subcarrier (f / 16) are from ISO/IEC 14443. The construction of matching
the loop with two capacitors and lowering the Q with a resistor is the form found in the antenna design guides of reader IC manufacturers,
redrawn as a 50 Ω single-ended form. The values are chosen for this exercise.

See also: [ISO/IEC 14443 (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ISO/IEC_14443), [RFID (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/RFID)
