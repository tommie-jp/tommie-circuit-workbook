---
book: nanovna
chapter: 6
id: 6-4
title: Insertion Loss and Return Loss (S21 and S11)
tier: 50
source: 自作
board: PF
device: H4
ja: 3074477ed17b4629e85c3599ac6c40605f0e1e24
---

# 6-4 Insertion Loss and Return Loss (S21 and S11)

The passband of a filter is not "S21 at 0 dB": in practice it always drops a little. Using the same 7th-order low-pass as 6-1
with the Q of the coils included, tell whether the drop is due to **reflection** (the part that bounces back at the input and does not enter, S11)
or to **loss** (the part that turns into heat inside the parts).

## Equations checked in this experiment

Taking the power that goes in as 1, **|S21|² + |S11|² + (the part lost) = 1**.
If the coils are lossless, |S21|² + |S11|² = 1 (power is conserved by reflection and transmission alone).
Put a series resistance (ESR = ωL (ω is omega) / Q) in each coil, and the difference becomes the part lost as heat.

The ESR of the Q = 60 coils (330 nH and 560 nH) is calculated for each frequency as **ESR = 2π (π is pi) f L / 60**
(for 330 nH at 10 MHz, ESR ≈ 0.35 Ω).

## Schematic

The same 7th-order low-pass as 6-1 (with the part numbers of the figure: C1 = C4 = 47 pF, L1 = L3 = 330 nH, C2 = C3 = 200 pF, L2 = 560 nH).
As in 6-1, 200 pF is two 100 pF in parallel.
The coils are taken to have a loss of Q = 60 (the schematic keeps the ideal symbols with the same values).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/04-insertion-return-loss.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 7th-order LC low-pass (coils assumed Q 60)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 47p
  L1: inductor 5,2 7,2 330n
  C2: capacitor 8,2 8,4 200p
  L2: inductor 9,2 11,2 560n
  C3: capacitor 12,2 12,4 200p
  L3: inductor 13,2 15,2 330n
  C4: capacitor 16,2 16,4 47p
  J2: sma 18,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 12,4
  G5: ground 16,4
  G6: ground 18,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- 9,2
  - 11,2 -- 12,2 -- 13,2
  - 15,2 -- 16,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 18,3
```

</details>

## Wiring diagram

The same fixture as 6-1 (a perfboard with two edge SMA connectors). C2 and C3 (200 pF) are each two 100 pF in parallel (C2a and C2b, C3a and C3b).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/04-insertion-return-loss.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 34x10
  slots: on
title: Fig. 2 Built on perfboard (same fixture as 6-1)
parts:
  J1: sma/female-edge e1 f0
  C1: capacitor e3 f3 47p
  L1: inductor e5 e9 330n
  C2a: capacitor e10 f10 100p
  C2b: capacitor e12 f12 100p
  L2: inductor e13 e18 560n
  C3a: capacitor e19 f19 100p
  C3b: capacitor e21 f21 100p
  L3: inductor e22 e26 330n
  C4: capacitor e28 f28 47p
  J2: sma/female-edge e34 f35
wires:
  - e1 -- e3
  - e3 -- e5
  - e9 -- e10
  - e10 -- e12
  - e12 -- e13
  - e18 -- e19
  - e19 -- e21
  - e21 -- e22
  - e26 -- e28
  - e28 -- e34
  - f0 -- f2 black
  - f2 -- h2 black
  - h2 -- h3 black
  - h3 -- f3 black
  - h3 -- h10 black
  - h10 -- f10 black
  - h10 -- h12 black
  - h12 -- f12 black
  - h12 -- h19 black
  - h19 -- f19 black
  - h19 -- h21 black
  - h21 -- f21 black
  - h21 -- h28 black
  - h28 -- f28 black
  - h28 -- h33 black
  - f35 -- f33 black
  - f33 -- h33 black
```

</details>

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–35 MHz (the passband and its edge, up to where S21 starts to fall) |
| Points | 151 |
| Calibration | SOLT |
| Display | S21 Log Mag, S11 Log Mag |

The **expected screen** with an ESR (Q = 60) in each coil.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/04-insertion-return-loss.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-35M 151
title: Fig. 3 Passband S21, S11 (coil Q 60) — S11 rises near edge
dut:
  - shunt C 47p
  - series L 330n esr 0.35
  - shunt C 200p
  - series L 560n esr 0.59
  - shunt C 200p
  - series L 330n esr 0.35
  - shunt C 47p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 10M
  - 20M
  - 25M
```

</details>

- The ESR is a simplification: the value at 10 MHz (2π × 10 MHz × L / 60) is held constant as a representative value.
  In reality it grows in proportion to frequency (the table of values to check is recalculated for each frequency)
- Even in the passband S21 does not reach 0 dB. What is missing is the sum of S11 (reflection) and the part
  that turns into heat in the coils

## Values to check

Calculated values. The ESR is recalculated at each frequency as ωL/60 (the fence figure is simplified
with the representative value at 10 MHz, so the numbers in this table are more accurate).

| Frequency | S21 | S11 | \|S21\|² + \|S11\|² | Part turned into heat |
| --- | --- | --- | --- | --- |
| 1 MHz | −0.01 dB | −56.0 dB | 0.9974 | 0.26 % |
| 10 MHz | −0.12 dB | −41.4 dB | 0.9736 | 2.64 % |
| 20 MHz | −0.34 dB | −19.0 dB | 0.9375 | 6.25 % |
| 25 MHz | −1.23 dB | −8.2 dB | 0.9036 | 9.64 % |
| 30 MHz | −5.32 dB | −2.3 dB | 0.8787 | 12.13 % |

- Low in the passband (1 MHz) both reflection and loss are tiny, and almost everything passes
- The closer to the cutoff, the more **both reflection and loss increase** — reflection increases because
  the reactances of the elements start to depart from 50 Ω, and loss increases because the current through the coils
  (and the power lost in the ESR) increases
- The insertion loss (the measured S21 in dB) alone does not tell whether the cause is reflection or loss.
  Look at S11 at the same time, and estimate the loss from how far \|S21\|² + \|S11\|² falls short of 1

## Verification with LTspice

`sim/04-insertion-return-loss.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice puts on a coil is fixed at 1 µΩ).
This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | S21 / S11 | −0.11 dB / −37.91 dB | −0.11 dB / −37.91 dB | Agrees |
| Fig. 3 | 10 MHz | S21 / S11 | −0.12 dB / −41.29 dB | −0.12 dB / −41.29 dB | Agrees |
| Fig. 3 | 20 MHz | S21 / S11 | −0.20 dB / −18.90 dB | −0.20 dB / −18.90 dB | Agrees |
| Fig. 3 | 25 MHz | S21 / S11 | −0.97 dB / −7.98 dB | −0.97 dB / −7.98 dB | Agrees |

All 4 points agree with the figure readings.

The table above compares with the `dut:` of the figure (ESR fixed at the 10 MHz value); the "Values to check" table in the text takes the ESR again as ωL/60 at each frequency.
That table was also solved again in LTspice with the same circuit and the ESR set to ωL/60 at each frequency.

| Frequency | S21 (table in the text) | S21 (LTspice) | S11 (table in the text) | S11 (LTspice) | Verdict |
| --- | --- | --- | --- | --- | --- |
| 1 MHz | −0.01 dB | −0.01 dB | −56.0 dB | −56.0 dB | Agrees |
| 10 MHz | −0.12 dB | −0.12 dB | −41.4 dB | −41.4 dB | Agrees |
| 20 MHz | −0.34 dB | −0.34 dB | −19.0 dB | −19.0 dB | Agrees |
| 25 MHz | −1.23 dB | −1.23 dB | −8.2 dB | −8.2 dB | Agrees |
| 30 MHz | −5.32 dB | −5.32 dB | −2.3 dB | −2.3 dB | Agrees |

</details>

## Sources

Original work.

See also: [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ), [Insertion loss (Wikipedia)](https://en.wikipedia.org/wiki/Insertion_loss), [Return loss (Wikipedia)](https://en.wikipedia.org/wiki/Return_loss)
