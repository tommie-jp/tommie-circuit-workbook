---
book: nanovna
chapter: 4
id: 4-8
title: Decoupling in Parallel (0.1 µF + 10 µF)
tier: 50
source: 自作
board: PF
device: H4
ja: 3e347f58a456519ff7c699b2c09aea5ecf62f5d2
---

# 4-8 Decoupling in Parallel (0.1 µF + 10 µF)

Power supply decoupling is made from the combination "a large capacitance (stores charge) + a small capacitance (works up to high frequencies)".
Here a **parallel (shunt) fixture** that drops a large 10 µF and a small 0.1 µF to GND is used,
and the combined impedance seen from the power line is measured.
Unlike the series fixture of 3-1, CH0 and CH1 stay directly connected and the parts drop to GND —
a perfboard built on the same idea as the parallel fixture of 3-2.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/08-decoupling.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two capacitors in the parallel fixture
parts:
  J1: sma 2,2 mirror CH0
  C1: ecap 4,2 4,4 10u
  C2: capacitor 6,2 6,4 100n
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 6,4
  G4: ground 8,3
wires:
  - J1.1 -- 4,2 -- 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
```

</details>

The CH0-CH1 line is unbroken, and C1 (10 µF) and C2 (0.1 µF) each drop to GND.
From S21 (the transmission), the combined impedance of the parts dropped to GND is found
(the **shunt-through method**. It measures much smaller impedances than
inserting one resistor in series).

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/08-decoupling.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Electrolytic + ceramic in the parallel fixture
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/electrolytic f10 f7 10u v=16V
  C2: capacitor/ceramic k10 k7 100n
wires:
  - a10 -- f10
  - f10 -- k10
  - k10 -- x10
  - 09 -- b9 black
  - b9 -- GND black
  - GND -- f7 black
  - f7 -- k7 black
  - k7 -- o7 black
  - o7 -- o9 black
  - o9 -- y9 black
```

</details>

Row 10 is the direct CH0-CH1 line and row 7 is the GND bus. C1 and C2 both drop
vertically from row 10 to row 7. The electrolytic capacitor C1 has polarity (the f10 side is +).

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 100 kHz–100 MHz |
| Points | 401 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | Log Mag of S21. Pass through to CH1 (shunt-through method) |

The screen you should see (ideal model). When two low-ESR capacitors are put in parallel,
an **anti-resonance** peak forms between their SRFs.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/08-decoupling-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100k-100M 401
title: Fig. 3 10 µF + 0.1 µF shunt — 2 dips, peak under 20 MHz
dut:
  - shunt C 10u esr 0.01 esl 3n
  - shunt C 100n esr 0.02 esl 1n
traces:
  - S21 logmag
markers:
  - 919k
  - 8M
  - 15.9M
notes:
  - band 100k 20M: widened in Fig. 4
```

</details>

Widen 100 kHz–20 MHz, where the two SRFs and the anti-resonance peak are.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/08-decoupling-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100k-20M 401
title: Fig. 4 Widened to 100 kHz–20 MHz — anti-resonance peak
dut:
  - shunt C 10u esr 0.01 esl 3n
  - shunt C 100n esr 0.02 esl 1n
traces:
  - S21 logmag
markers:
  - 919k
  - 8M
  - 15.9M
notes:
  - text 1M -15dB: at 8 MHz |Z| is 75 times that at the 10 µF SRF
```

</details>

## Values to check

Calculated values. Parallel combination Z = Z₁∥Z₂ (Z₁ = the 10 µF side, Z₂ = the 0.1 µF side).

| Frequency | Combined \|Z\| | S21 | Dominant part |
| --- | --- | --- | --- |
| 919 kHz (SRF of 10 µF) | 0.010 Ω | −68.0 dB | the 10 µF works well |
| 8.0 MHz (anti-resonance peak) | 0.746 Ω | −30.8 dB | both work only halfway, so it gets worse |
| 15.9 MHz (SRF of 0.1 µF) | 0.020 Ω | −62.0 dB | the 0.1 µF works well |

What this shows:

- **Between the two SRFs (here around 8 MHz) an "anti-resonance" peak forms that is worse than either part alone.**
  The |Z| at 8 MHz (0.746 Ω) is as much as 75 times the |Z| of the 10 µF alone at its SRF (0.010 Ω)
  — they were put in parallel, yet at this frequency alone you lose
- The cause is that near 8 MHz the 10 µF side is **inductive** (X > 0) and the 0.1 µF side is **capacitive**
  (X < 0), so the imaginary parts of 1/Z (the susceptances) almost cancel. The remaining real part of 1/Z (the conductance) is
  smaller the lower the ESR, and the combined |Z| is larger by that much. The lower the ESR of the parts
  combined, the deeper and sharper this peak
- The remedy is to push the peak frequency out of the range in use, or to blunt the peak on purpose
  (give one of them some ESR, do not set the values too far apart). This caution matters
  when designing together with the circuits book

## Verification with LTspice

In `sim/08-decoupling.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 919 kHz | S21 | −67.96 dB | −67.96 dB | Agrees |
| Fig. 3 | 8 MHz | S21 | −30.76 dB | −30.76 dB | Agrees |
| Fig. 3 | 15.9 MHz | S21 | −61.98 dB | −61.98 dB | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work.

See also: [Bypass capacitor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バイパスコンデンサ), [Decoupling capacitor (Wikipedia)](https://en.wikipedia.org/wiki/Decoupling_capacitor)
