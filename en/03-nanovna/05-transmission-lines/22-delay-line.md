---
book: nanovna
chapter: 5
id: 5-22
title: A delay line seen through group delay
tier: 200
source: 自作
board: —
device: H4
ja: b741e1845ff9fc61a1298984ac23866725258748
---

# 5-22 A delay line seen through group delay

A part that delays a signal by a set time is a **delay line**. The simplest delay line is a coaxial cable of a set
length (used to show what comes before an oscilloscope trigger, to line up the timing of two signals, and so on).
5-1 read the length with TDR; here the transit time is read directly from the **group delay** of S21.

This exercise compares a 5 m 50 Ω (ohm) cable with the same 5 m of **75 Ω** TV cable (the case where a cable at hand is used in place of a delay line).
It shows that putting 75 Ω into a 50 Ω system adds **ripple** to the group delay.

## Equations checked in this experiment

- Group delay τ (tau) = −dφ / dω (φ (phi) is the phase of S21, ω (omega) = 2π (pi) f). For a lossless line, τ = l / (vf × c)
- For 5 m and vf 0.66, **τ = 25.27 ns**. The phase lags by 360° × τ × 1 MHz = **9.10°** per 1 MHz and makes one full turn every 39.6 MHz
- With a 75 Ω line between 50 Ω ends, the reflections at both ends (Γ (gamma) = ±0.2) travel back and forth inside the line, and the group delay
  swings between **τ (1 + Γ²) / (1 − Γ²) = 27.38 ns** (at frequencies where the line is a whole multiple of λ (lambda)/2) and
  **τ (1 − Γ²) / (1 + Γ²) = 23.33 ns** (odd multiples of λ/4). The period of the swing is 1 / (2 × τ) = 19.79 MHz

The NanoVNA gets group delay by dividing **the phase difference between two adjacent points** by their frequency difference. If the phase turns
by 180° or more between two points, the difference is misread. **Make the point spacing Δf (delta) finer than 1 / (2 × τ)** (finer than 19.8 MHz for 5 m).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/22-delay-line.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 5 m cable, CH0 to CH1 (50 Ω or 75 Ω)
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 4,2 7,2 Z0 l=$\mathrm{TL}_1$
  J2: sma 9,2 CH1
  G1: ground 2,3
  G2: ground 9,3
wires:
  - J1.1 -- 4,2
  - 7,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 9,3
notes:
  - text 5.5,2.7 center: 5 m, 50 Ω or 75 Ω
```

</details>

- TL1 is RG-58 equivalent (50 Ω) or a TV cable such as `3C-2V` (75 Ω). Both have a velocity factor around 0.66 (polyethylene)
- The 75 Ω cable has F-type or similar connectors, so put adapters to SMA on both ends. The length of the adapters (a few cm) also adds to the delay

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures the cable itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 1 MHz–301 MHz |
| Points | 301 (1 MHz steps. The phase turns 9.1° per point, well below 180°) |
| Calibration | SOLT, at the ends of the CH0 and CH1 cables (where TL1 plugs in) |
| Display | S21 group delay (5 ns/div) and phase |

The screen you should see for the 50 Ω 5 m cable (ideal model, loss ignored).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/22-delay-line-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-301M 301
title: Fig. 2 50 Ω 5 m — delay 25.27 ns flat, phase cycle 39.6 MHz
dut:
  - line 50 5m vf 0.66
traces:
  - S21 delay 5ns
  - S21 phase
markers:
  - 50M
  - 150M
  - 250M
```

</details>

The 75 Ω 5 m cable. Only the group delay is shown. The markers are at a peak (138.5 MHz) and a valley (148.4 MHz) of the swing.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/22-delay-line-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-301M 301
title: Fig. 3 75 Ω 5 m — group delay ripples 23.33–27.38 ns
dut:
  - line 75 5m vf 0.66
traces:
  - S21 delay 5ns
markers:
  - 138.5M
  - 148.4M
```

</details>

## Values to check

Calculated values (lossless line).

| Item | Fig. 2 (50 Ω) | Fig. 3 (75 Ω) |
| --- | --- | --- |
| Group delay | **25.27 ns** (at every frequency) | peak **27.37 ns** (138.5 MHz), valley **23.33 ns** (148.4 MHz) |
| Phase at 50 MHz | −94.86° | — |
| Period of the swing | none | 19.79 MHz |

- The group delay in Fig. 2 is flat. **The same line delays every frequency by the same time**. This is the condition for using it
  as a delay line (the phase is proportional to frequency). 25.27 ns × vf × c = 5.00 m converts it back to length
- The phase wraps at ±180°, so the phase plot alone makes the size of the delay hard to read. **Group delay does not wrap**
- Fig. 3 is a 75 Ω line in a 50 Ω system. The average is 25.27 ns, but a reading at one point is off by ±2 ns.
  **If it swings with a 19.8 MHz period, suspect a mismatch at both ends**. The period of the swing gives the length of the line, and its size gives Γ
- In a real cable, loss weakens the reflections going back and forth, so the swing gets smaller at higher frequencies. The NanoVNA group delay is a difference of two points, so
  it is also sensitive to noise. Use averaging and read the average over several points (the same caution applies to the group delay of the filters in 6-8)
- Measuring a long delay line (τ = 253 ns for 50 m) with the same 1 MHz steps turns the phase by 91° per point. At 100 m it is 182°,
  past 180°, and the group delay can no longer be read. **The longer the line, the finer the sweep**

## Verification with LTspice

`sim/22-delay-line.cir` runs the `dut:` model of the figures through an LTspice AC analysis (50 Ω source and 50 Ω termination, lossless T element). The group delay was found by reading the phase of S21 at two points ±25 kHz from the marker frequency and dividing the difference by 50 kHz (the same method as the NanoVNA). This compares ideal models with each other, not measurements.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 (50 Ω) | 50 MHz | group delay | 25.27 ns | 25.270 ns | Agrees |
| Fig. 2 | 50 MHz | phase | −94.86° | −94.86° | Agrees |
| Fig. 3 (75 Ω) | 138.5 MHz | group delay (peak) | 27.37 ns | 27.376 ns | Agrees |
| Fig. 3 | 148.4 MHz | group delay (valley) | 23.33 ns | 23.326 ns | Agrees |

</details>

.meas returns values as magnitudes, so 1000 was added to the phase to keep its sign and subtracted after reading. At 138.5 MHz the phase wraps near 180°, so
the difference was taken on the phase of −S21 (shifted by 180°). Arithmetic from the peak and valley equation τ (1 ± Γ²) / (1 ∓ Γ²) gives 27.38 ns and 23.33 ns. The reading of Fig. 3 (27.366 ns) is 0.01 ns below the equation (apparently because the renderer computes group delay from phase differences. The table follows the figure reading, 27.37 ns).

## Sources

Original work.

See also: [Group delay and phase delay (Wikipedia)](https://en.wikipedia.org/wiki/Group_delay_and_phase_delay), [Analog delay line (Wikipedia)](https://en.wikipedia.org/wiki/Analog_delay_line)
