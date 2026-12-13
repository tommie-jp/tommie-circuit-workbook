---
book: nanovna
chapter: 6
id: 6-8
title: Group Delay
tier: 100
source: 自作
board: PF
device: H4
ja: 4f3c562a0044902fc9f2f93492f4f52db863249a
---

# 6-8 Group Delay

A filter changes not only the amplitude but also the **time** a signal takes to pass through, frequency by frequency.
That time is the **group delay**. If the group delay is not even across the passband,
a signal that contains many frequencies (a pulse, a digital waveform) loses its shape even when S21 is flat.
Measure the group delay of the 5th-order Chebyshev (0.5 dB) low-pass built in 6-5,
and compare it with the calculation for a Butterworth of the same order.

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (vna figures instead).

## Equations checked in this experiment

The group delay is the slope of the S21 phase φ (phi) against frequency: **τ_g = −dφ / dω** (τ is tau, ω is omega; ω = 2πf, π is pi).
The NanoVNA finds it from the phase difference between two neighboring points. If the points are too far apart it
misses fast changes; if they are too close the phase jitter shows up large.

Here 1–50 MHz is measured with 301 points (about every 163 kHz). The group-delay peak near the cutoff is
several MHz wide, so this spacing shows its shape.

## Schematic

**The one you build is the Chebyshev** (the same perfboard as 6-5). The Butterworth (Fig. 2 of 6-5) is compared by calculation only.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/08-group-delay.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 5th-order Chebyshev 0.5 dB low-pass (as in 6-5)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 180p
  L1: inductor 5,2 7,2 330n
  C2: capacitor 8,2 8,4 270p
  L2: inductor 9,2 11,2 330n
  C3: capacitor 12,2 12,4 180p
  J2: sma 14,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 12,4
  G5: ground 14,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- 9,2
  - 11,2 -- 12,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 14,3
```

</details>

## Wiring diagram

The same perfboard as Fig. 3 of 6-5. Seen from the component side.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/08-group-delay.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 26x10
  slots: on
title: Fig. 2 Built on perfboard (as in 6-5)
parts:
  J1: sma/female-edge e1 f0
  C1: capacitor e3 f3 180p
  L1: inductor e5 e9 330n
  C2: capacitor e11 f11 270p
  L2: inductor e13 e17 330n
  C3: capacitor e19 f19 180p
  J2: sma/female-edge e26 f27
wires:
  - e1 -- e3
  - e3 -- e5
  - e9 -- e11
  - e11 -- e13
  - e17 -- e19
  - e19 -- e26
  - f0 -- f2 black
  - f2 -- h2 black
  - h2 -- h3 black
  - h3 -- f3 black
  - h3 -- h11 black
  - h11 -- f11 black
  - h11 -- h19 black
  - h19 -- f19 black
  - h19 -- h25 black
  - f27 -- f25 black
  - f25 -- h25 black
```

</details>

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–50 MHz (as in 6-5) |
| Points | 301 |
| Calibration | SOLT (Thru connects the 2 cables directly; the group delay of the Thru becomes 0 ns) |
| Display | S21 Log Mag and group delay (DELAY) |

Use the same sweep and markers (1, 10, 28 and 30 MHz) in both figures. The **expected screen** of the Chebyshev
(the one you build).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/08-group-delay-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 301
title: Fig. 3 Chebyshev — delay rises from 20 ns to 56 ns at 30 MHz
dut:
  - shunt C 180p
  - series L 330n
  - shunt C 270p
  - series L 330n
  - shunt C 180p
traces:
  - S21 logmag
  - S21 delay
markers:
  - 1M
  - 10M
  - 28M
  - 30M
```

</details>

The Butterworth (the values of Fig. 2 of 6-5, calculation only). The figure picks the scale of the group-delay panel to fit the values,
so Fig. 3 (10 ns/div) and Fig. 4 (2.5 ns/div) differ. **Compare the heights with the readout table, not the grid**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/08-group-delay-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 301
title: Fig. 4 Butterworth (calc. only) — low, gentle 26 ns peak
dut:
  - shunt C 68p
  - series L 390n
  - shunt C 220p
  - series L 390n
  - shunt C 68p
traces:
  - S21 logmag
  - S21 delay
markers:
  - 1M
  - 10M
  - 28M
  - 30M
```

</details>

## Values to check

Calculated values (lossless).

| Frequency | Chebyshev group delay | Butterworth group delay |
| --- | --- | --- |
| 1 MHz | 22.3 ns | 16.7 ns |
| 10 MHz | 20.3 ns | 17.4 ns |
| 28 MHz | 44.6 ns | 26.2 ns |
| 30 MHz | 56.1 ns (peak at 30.06 MHz) | 26.4 ns (peak at 29.3 MHz) |

- The **spread** of the group delay inside the passband (1–28 MHz) is
  20–45 ns (**about 25 ns**) for the Chebyshev and 17–26 ns (about 9 ns) for the Butterworth
- **Because the cutoff is sharper, the signal lingers longer near the cutoff**. The Chebyshev accepts
  0.5 dB of ripple to sharpen the cutoff (6-5), and in exchange its group delay swings
  widely

What it shows:

- Even if the S21 Log Mag is flat, the waveform loses its shape if the group delay is not even.
  For example, the 28 MHz component comes out 24 ns later than the 10 MHz component
- In a filter that passes pulses or digital signals, the **flatness of the group delay** is sometimes chosen over the sharpness
  of the cutoff (the shape with the flattest group delay is the Bessel; the Butterworth is
  in between)
- The measured group delay jitters a lot, because it comes from the phase difference to the next point. Before reading values,
  average them in NanoVNA-Saver (2-9)

## Verification with LTspice

`sim/08-group-delay.cir` runs the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | S21 / group delay | −0.01 dB / 22.267 ns | −0.01 dB / 22.27 ns | Agrees |
| Fig. 3 | 10 MHz | S21 / group delay | −0.47 dB / 20.297 ns | −0.47 dB / 20.30 ns | Agrees |
| Fig. 3 | 28 MHz | S21 / group delay | −0.01 dB / 44.623 ns | −0.01 dB / 44.62 ns | Agrees |
| Fig. 3 | 30 MHz | S21 / group delay | −0.68 dB / 56.149 ns | −0.68 dB / 56.16 ns | Agrees |
| Fig. 4 | 1 MHz | S21 / group delay | 0.00 dB / 16.706 ns | 0.00 dB / 16.71 ns | Agrees |
| Fig. 4 | 10 MHz | S21 / group delay | −0.02 dB / 17.381 ns | −0.02 dB / 17.38 ns | Agrees |
| Fig. 4 | 28 MHz | S21 / group delay | −1.29 dB / 26.155 ns | −1.29 dB / 26.15 ns | Agrees |
| Fig. 4 | 30 MHz | S21 / group delay | −2.20 dB / 26.345 ns | −2.20 dB / 26.35 ns | Agrees |

</details>

All 8 points agree with the figure readings.

## Sources

Original work. The g values of the 5th-order Butterworth and Chebyshev (0.5 dB) come from [standard filter design tables](https://en.wikipedia.org/wiki/Prototype_filter).

See also: [Group delay and phase delay (Wikipedia)](https://en.wikipedia.org/wiki/Group_delay_and_phase_delay)
