---
book: nanovna
chapter: 8
id: 8-5
title: Stability (K Factor)
tier: 100
source: 自作
board: PF
device: H4
ja: 5ea63c4c045a5788a153fd759a65d4585ffe1262
---

# 8-5 Stability (K Factor)

From the four S-parameters of the transistor measured in 8-4, calculate the **stability factor K**.
K says in one number "whether it stays out of oscillation whatever passive impedance (antenna, filter, cable) is
connected to the input and output". The NanoVNA does not display K directly, so
**read the four S-parameters with markers or save them as Touchstone, and calculate by hand (in Python)**.

The bare transistor of 8-4 has **K < 1 at low frequencies** (conditionally stable).
Adding one 270 Ω resistor at the output turns it into K > 1. This shows that the collector resistor Rc (270 Ω) of 8-1
not only set the gain but **also served to stabilize it**.

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (vna figures instead).

## Equations checked in this experiment

**K = (1 − |S11|² − |S22|² + |Δ|²) / (2 |S12 S21|)**, **Δ (delta) = S11 S22 − S12 S21**

**If K > 1 and |Δ| < 1, it is unconditionally stable** (it does not oscillate with any passive termination).
At frequencies where K < 1, some termination at the input or the output can make it oscillate (even if it does not
oscillate while measured with 50 Ω, it may oscillate when an antenna or a resonant circuit is connected).

The S-parameters need **both magnitude and phase** (Δ is a subtraction of complex numbers). dB alone cannot
calculate it.

Two main causes lower K: **S22 is almost 1** (the collector Z is high and the output
reflects almost everything), and **S21 is large**. Adding 270 Ω in parallel at the output
lowers |S22| from 0.97 to 0.67 while S21 drops only 1.5 dB, so K rises a lot.

## Schematic

The same fixture as Fig. 1 of 8-4, with RST (270 Ω) added from beyond the output DC block (C2) to GND.
There is no DC beyond C2, so no DC flows through RST (the operating point is the same as 8-4).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/05-stability-k-factor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RST (270 Ω) added to the output of the 8-4 fixture
parts:
  BAT: battery 1,1 1,7 5 l=$\mathrm{BAT}$
  Cd: capacitor 2,1 2,3 10u
  J1: sma 3,5 mirror CH0
  C1: capacitor 4,5 5,5 0.1u
  RB: resistor 6,1 6,3 200k
  L1: inductor 6,3 6,5 100u
  Q1: npn 8,5
  Rs: resistor 10,1 10,2 100
  L2: inductor 10,2 10,4 100u
  C2: capacitor 11,4 12,4 0.1u
  RST: resistor 13,4 13,6 270
  J2: sma 15,4 CH1
  GBAT: ground 1,7
  GCd: ground 2,3
  GJ1: ground 3,6
  GQ1: ground 8,7
  GRST: ground 13,6
  GJ2: ground 15,5
wires:
  - 1,1 -- 2,1 -- 6,1 -- 10,1
  - J1.1 -- 4,5
  - J1.2 -- 3,6
  - 5,5 -- 6,5 -- Q1.B
  - Q1.E |- 8,7
  - Q1.C |- 10,4
  - 10,4 -- 11,4
  - 12,4 -- 13,4 -- 15,4 -- J2.1
  - J2.2 -- 15,5
```

</details>

## Wiring diagram

Just add one RST to Fig. 2 of 8-4. **Removing RST returns it to the perfboard of 8-4**, so
"without" and "with" can be measured one after the other on the same perfboard.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/05-stability-k-factor.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 RST added to the 8-4 perfboard (i19 to row m)
parts:
  J1: sma/female-edge a10 09
  BAT: battery d16 a16 5
  Cd: capacitor e15 e14 10u
  C1: capacitor c10 e10 100n
  RB: resistor g16 g13 200k
  L1: inductor h13 h10 100u
  Q1: transistor l9 k9 j9
  Rs: resistor n16 n13 100
  L2: inductor m13 m10 100u
  C2: capacitor o10 q10 100n
  RST: resistor s10 s7 270
  J2: sma/female-edge x10 y9
wires:
  - d16 -- e16 red
  - e16 -- g16 red
  - g16 -- n16 red
  - e15 -- e16 red
  - a16 -- a14 black
  - a14 -- a11 black
  - a11 -- 011 black
  - e14 -- a14 black
  - a10 -- c10
  - e10 -- h10
  - h10 -- j10
  - j10 -- j9
  - g13 -- h13
  - k10 -- k9
  - k10 -- m10
  - m13 -- n13
  - m10 -- o10
  - q10 -- s10
  - s10 -- x10
  - s7 -- s6 black
  - 09 -- b9 black
  - b9 -- b6 black
  - b6 -- l6 black
  - l6 -- s6 black
  - s6 -- u6 black
  - l9 -- l6 black
  - y9 -- u9 black
  - u9 -- u6 black
```

</details>

- Run RST by the shortest path from the exit of C2 (i19) to the GND line (row m). If it is long, an inductance appears in series
  with RST at high frequencies and it works less well

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz to 150 MHz (as in 8-4; 1–10 MHz to look closely where K < 1) |
| Points | 150 |
| Calibration | as in 8-4 (20 dB pad on CH0, SOLT at the end of the pad) |
| Order of measurement | front: S11 and S21 → **turn the perfboard around** (J2 on CH0, J1 on CH1): S22 and S12 → add RST and repeat the same two |
| Display | front: Log Mag and phase of S11 and S21. Reverse: \|Z\| and Smith of S11 (= S22) |

Save the four sweeps as `.s1p` / `.s2p` and combine them as follows to get K
(saving with NanoVNA-Saver is in 2-4 and 2-5).

```python
import numpy as np

def k_factor(s11, s21, s12, s22):
    """Return K and |Δ| from the four complex S-parameters"""
    delta = s11 * s22 - s12 * s21
    k = (1 - abs(s11)**2 - abs(s22)**2 + abs(delta)**2) / (2 * abs(s12 * s21))
    return k, abs(delta)
```

When turned around, S11 becomes S22 and S21 becomes S12. Take care **not to change the calibration between front and reverse**
(measure twice with the same calibration), and to line up the frequency points of both.

The screen you should see for **the output side seen turned around** (S22). The collector Z moves a lot with
frequency, so here it is drawn with **an equivalent circuit fitted to the value at 3 MHz** (3.3 kΩ ∥ 25 pF),
and only the 3 MHz marker is read.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/05-stability-k-factor-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 2M-5M 31
title: Fig. 3 S22, no RST — |Z| 1.8 kΩ, on the rim (3 MHz fit)
dut:
  - shunt R 3k3
  - shunt C 25p
  - open
traces:
  - S11 z
  - S11 smith
markers:
  - 3M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/05-stability-k-factor-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 2M-5M 31
title: Fig. 4 S22 with RST 270 Ω — |Z| 248 Ω, inside the rim
dut:
  - shunt R 270
  - shunt R 3k3
  - shunt C 25p
  - open
traces:
  - S11 z
  - S11 smith
markers:
  - 3M
```

</details>

- The point of Fig. 3 is **just inside the rim** of the Smith chart (|Γ (gamma)| ≈ 0.97, SWR 66). It returns the wave arriving at the output
  almost unchanged. **This is what pulls K below 1**. In an SWR or Log Mag frame it sticks to the top
  and cannot be read, so look at it in the |Z| frame (logarithmic)
- In Fig. 4 the 270 Ω in parallel gives 246 Ω − j29 Ω (|Γ| ≈ 0.67, SWR 5.0). It has moved away from the rim
- The equivalent circuits are fitted only at 3 MHz. For S22 at other frequencies, see the table below (calculated values of the hybrid-π (pi)
  model). S21 cannot be drawn because there is no element with gain (as in 8-4)

## Values to check

Calculated values (the hybrid-π model of 8-4, 50 Ω at input and output).

| Frequency | K (no RST) | \|Δ\| (without) | S22 (without) | K (RST 270 Ω) | \|Δ\| (with) | S22 (with) | S21 (without → with) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 MHz | **0.25** | 0.90 | −0.07 dB | 4.08 | 0.62 | −3.32 dB | 23.5 → 22.0 dB |
| 3 MHz | **0.66** | 0.79 | −0.25 dB | 3.97 | 0.54 | −3.52 dB | 22.3 → 20.9 dB |
| 4.6 MHz | **1.00** | 0.68 | −0.42 dB | 5.17 | 0.47 | −3.69 dB | 21.0 → 19.5 dB |
| 10 MHz | 2.16 | 0.41 | −0.72 dB | 10.1 | 0.28 | −4.01 dB | 16.7 → 15.2 dB |
| 30 MHz | 6.47 | 0.15 | −0.89 dB | 29.4 | 0.10 | −4.18 dB | 8.0 → 6.5 dB |

- **Without RST, K < 1 below 4.6 MHz** (conditionally stable). |Δ| is below 1 everywhere
- Adding RST 270 Ω gives **K > 3 over the whole range** (unconditionally stable). The gain lost in exchange is 1.5 dB
- K grows as the frequency rises. S21 falls while S12 stops around −45 dB, so
  the denominator |S12 S21| gets smaller
- If the measured f<sub>T</sub> is higher than 80 MHz, S21 starts to fall later, and the range of K < 1 extends to
  higher frequencies than in the table. **Judge by the K calculated from the four values you measured yourself, not by the numbers in the table**

## Verification with LTspice

`sim/05-stability-k-factor.cir` puts the `dut:` models of the figures through an LTspice AC analysis (50 Ω source and 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 3 MHz | \|Z\| | 1.78 kΩ | 1.78 k Ω | Agrees |
| Fig. 4 | 3 MHz | \|Z\| | 247.9 Ω | 247.9 Ω | Agrees |

Both points agree with the figure readings.

The K, |Δ|, S22 and S21 of the table were checked by solving the same hybrid-π two-port as 8-4 (`sim/04-bias-tee-transistor-hybrid-pi.cir`, bias tees ideal) with LTspice and computing K and Δ from the four (complex) S-parameters. RST is the 270 Ω on the output side. It is not a measurement.

| Frequency | K without (text) | K without (LTspice) | K with (text) | K with (LTspice) | S22 without → with (LTspice) | S21 without → with (LTspice) | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 MHz | 0.25 | 0.25 | 4.08 | 4.09 | −0.07 → −3.33 dB | 23.5 → 22.0 dB | Agrees |
| 3 MHz | 0.66 | 0.66 | 3.97 | 3.97 | −0.25 → −3.52 dB | 22.3 → 20.8 dB | Agrees (S21 differs by 0.1 dB) |
| 4.6 MHz | 1.00 | 1.00 | 5.17 | 5.17 | −0.42 → −3.69 dB | 21.0 → 19.5 dB | Agrees |
| 10 MHz | 2.16 | 2.16 | 10.1 | 10.08 | −0.72 → −4.01 dB | 16.6 → 15.2 dB | Agrees |
| 30 MHz | 6.47 | 6.47 | 29.4 | 29.42 | −0.88 → −4.18 dB | 8.0 → 6.5 dB | Agrees |

|Δ| (without 0.90, 0.79, 0.68, 0.41, 0.15; with 0.62, 0.54, 0.47, 0.28, 0.10) also agreed. The 3 MHz readings of the `dut:` of Fig. 3 and Fig. 4 (|Z| 1.8 kΩ, 248 Ω) are in the automatic comparison table above.

</details>

## Sources

Original work. The equations of the stability factor K (Rollett's stability factor) and Δ are from standard RF circuit textbooks.

See also: [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ)
