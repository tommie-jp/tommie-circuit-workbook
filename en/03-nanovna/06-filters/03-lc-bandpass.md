---
book: nanovna
chapter: 6
id: 6-3
title: LC Band-Pass
tier: 50
source: 自作
board: PF
device: H4
ja: cac6b6313e5848ba532487b9c95896f74ba73abf
---

# 6-3 LC Band-Pass

Replace the elements of a low-pass with **parallel resonances** and **series resonances**, and you get
a band-pass that passes only one band. Three resonators (shunt, series, shunt) aim at a center of 21 MHz
and a fractional bandwidth of 10% (bandwidth 2.1 MHz).

## Equations checked in this experiment

Apply the band-pass transformation to a 3rd-order Butterworth (g1 = g3 = 1, g2 = 2).
With the fractional bandwidth Δ (delta) = bandwidth / center frequency:

Shunt side (the capacitors of the LPF): **C = g / (2π (π is pi) f₀ R Δ)**, **L = R Δ / (2π f₀ g)**
(parallel resonance, resonant at f₀)

Series side (the coils of the LPF): **L = g R / (2π f₀ Δ)**, **C = Δ / (2π f₀ R g)**
(series resonance, resonant at f₀)

Calculated values at f₀ = 21 MHz, Δ = 0.10, R = 50 Ω: shunt L = 37.9 nH, C = 1516 pF,
series L = 7.58 µH, C = 7.58 pF. Rounded to the E12 series they become
shunt L = 39 nH, C = 1500 pF, series L = 6.8 µH, C = 8.2 pF.
Because of the rounding the resonances are not exactly at 21 MHz — the shunt side resonates at 20.8 MHz
and the series side at 21.3 MHz.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/03-lc-bandpass.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 3-resonator band-pass (shunt-series-shunt)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 4,4 39n
  C1: capacitor 7,2 7,4 1500p
  L2: inductor 9,2 11,2 6.8u
  C2: capacitor 11,2 13,2 8.2p
  L3: inductor 16,2 16,4 39n
  C3: capacitor 19,2 19,4 1500p
  J2: sma 21,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 7,4
  G4: ground 16,4
  G5: ground 19,4
  G6: ground 21,3
wires:
  - J1.1 -- 4,2 -- 7,2 -- 9,2
  - 13,2 -- 16,2 -- 19,2 -- 21,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 21,3
```

</details>

- L1 and C1 in parallel are the input shunt resonator, L3 and C3 the output shunt resonator (both
  resonate in parallel at 21 MHz, and only there their high impedance keeps the signal from going to ground)
- L2 and C2 are a series resonator in series with the signal path (resonant in series at 21 MHz, and only there
  the impedance is almost 0, so it passes)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/03-lc-bandpass.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (2 edge SMA connectors)
parts:
  J1: sma/female-edge a10 09
  L1: inductor c10 c8 39n
  C1: capacitor e10 e8 1500p
  L2: inductor h10 l10 6.8u
  C2: capacitor n10 p10 8.2p
  L3: inductor r10 r8 39n
  C3: capacitor t10 t8 1500p
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - c10 -- e10
  - e10 -- h10
  - l10 -- n10
  - p10 -- r10
  - r10 -- t10
  - t10 -- x10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- c7 black
  - c7 -- c8 black
  - c7 -- e7 black
  - e7 -- e8 black
  - e7 -- r7 black
  - r7 -- r8 black
  - r7 -- t7 black
  - t7 -- t8 black
  - t7 -- w7 black
  - y9 -- w9 black
  - w9 -- w7 black
```

</details>

- L1/C1 and L3/C3 are each joined into one wire in row k and then go down to the GND bus (row l)
  (two elements go to ground in parallel from the same node)

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–60 MHz |
| Points | 301 |
| Calibration | SOLT |
| Display | S21 Log Mag (S11 is not shown: it moves only within about 2 MHz inside the band and becomes a spike in a 1–60 MHz sweep) |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/03-lc-bandpass-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-60M 301
title: Fig. 3 Band-pass, 1–60 MHz — outside the passband
dut:
  - shunt L 39n
  - shunt C 1500p
  - series L 6.8u
  - series C 8.2p
  - shunt L 39n
  - shunt C 1500p
traces:
  - S21 logmag
markers:
  - 21.91M
  - 40M
```

</details>

To see inside the passband, narrow the sweep to 16–26 MHz (about 5 times the bandwidth).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/03-lc-bandpass-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 16M-26M 201
title: Fig. 4 S21, 16–26 MHz — shaded −3 dB band (2.27 MHz)
dut:
  - shunt L 39n
  - shunt C 1500p
  - series L 6.8u
  - series C 8.2p
  - shunt L 39n
  - shunt C 1500p
traces:
  - S21 logmag
markers:
  - 20.04M
  - 21.22M
  - 21.91M
  - 22.3M
notes:
  - band 20.04M 22.3M
```

</details>

- With the rounded values the peak is at **about 21.91 MHz** (almost 0 dB). The −3 dB band is
  about 20.04 MHz–22.30 MHz (bandwidth about 2.27 MHz, fractional bandwidth about 11%. Calculated values)
- The resonance of the two shunt resonators (20.8 MHz) and that of the series resonator (21.3 MHz)
  are pulled apart by the E12 rounding, and a small dip appears inside the passband (21.22 MHz) (read in the next section)

## Values to check

Calculated values (lossless).

| Frequency | S21 (calculated) | What it shows |
| --- | --- | --- |
| 1 MHz | −138.1 dB | stopband (lower side) |
| 20.04 MHz | −3.0 dB | lower edge of the passband (−3 dB) |
| 21.22 MHz | −0.89 dB | inside the passband. The dip made by the two resonant frequencies being apart |
| 21.91 MHz | about 0 dB | peak of the passband |
| 22.30 MHz | −2.95 dB | upper edge of the passband (−3 dB) |
| 40 MHz | −67.3 dB | stopband (upper side) |

With the E12 rounding the resonators do not resonate at exactly one point as the theory says, so a small dip
of about 0.9 dB appears inside the passband. This is not a design mistake but a rounding error of the parts.

## Verification with LTspice

`sim/03-lc-bandpass.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice puts on a coil is fixed at 1 µΩ).
This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 21.91 MHz | S21 | 0.00 dB | 0.00 dB | Agrees |
| Fig. 3 | 40 MHz | S21 | −67.28 dB | −67.28 dB | Agrees |
| Fig. 4 | 20.04 MHz | S21 | −3.00 dB | −3.00 dB | Agrees |
| Fig. 4 | 21.22 MHz | S21 | −0.89 dB | −0.89 dB | Agrees |
| Fig. 4 | 21.91 MHz | S21 | 0.00 dB | 0.00 dB | Agrees |
| Fig. 4 | 22.3 MHz | S21 | −2.95 dB | −2.95 dB | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

Original work. The equations of the band-pass transformation come from [standard filter design tables](https://en.wikipedia.org/wiki/Prototype_filter).
