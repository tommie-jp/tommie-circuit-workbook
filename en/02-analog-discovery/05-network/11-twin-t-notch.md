---
book: analog-discovery
chapter: 5
id: 5-11
title: Twin-T notch
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 654a1ef16d0e31daf7aceedcc1d818dbd7a42c8d
---

# 5-11 Twin-T notch

The **twin-T** is just a passive circuit of an R-R-2C tee and a C-C-R/2 tee in parallel, yet it is a
**notch (band-stop) filter** that removes one single frequency almost completely.
Look with Network at a shape unlike the low-pass and high-pass filters of 5-1 to 5-9: "only one valley".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/11-twin-t-notch.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Twin-T notch
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  Gv: ground 1,3
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  Gm1: ground 3,3
  R1: resistor 5,1 9,1 10k
  R2: resistor 9,1 13,1 10k
  C3: capacitor 9,1 9,3 20n l=$\mathrm{2C}$
  Gc3: ground 9,3
  C1: capacitor 5,5 9,5 10n
  C2: capacitor 9,5 13,5 10n
  R3: resistor 9,5 9,7 5k
  Gr3: ground 9,7
  M2: voltmeter 15,1 15,3 l=$\mathrm{CH2}$
  Gm2: ground 15,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 5,1 -- 5,5
  - 13,1 -- 13,5
  - 13,1 -- 15,1
```

</details>

- **Upper tee (R, R and 2C)**: R1 and R2 (10 kΩ each) run in series from input to output, and from the midpoint
  (`9,1`) 2C (C3 = 20 nF) goes down to GND
- **Lower tee (C, C and R/2)**: C1 and C2 (10 nF each) run in series from input to output, and from the midpoint
  (`9,5`) R/2 (R3 = 5 kΩ) goes down to GND. The input (x = 5) and the output (x = 13) are shared by the upper and lower
  branches (the vertical wires `5,1 -- 5,5` and `13,1 -- 13,5`)
- Notch frequency **f₀ = 1/(2πRC) = 1/(2π × 10 kΩ × 10 nF) ≈ 1.59 kHz** (π is pi)
  (the parts were chosen to give the same f<sub>c</sub> as 5-1)
- **The shunt elements swap kinds**: this is the key to the twin-T. The midpoint of the resistor tee
  goes down through a **capacitor** (2C), and the midpoint of the capacitor tee through a **resistor** (R/2).
  With the same kind (2R, C/2) the upper tee would be a divider of resistors only and the lower tee
  a divider of capacitors only, and there would be no valley
- Make 20 nF from two 10 nF in parallel and 5 kΩ from two 10 kΩ in parallel, and the ratios to C and R
  are exactly twice and half (substituting the E-series 22 nF and 4.7 kΩ shifts f₀ and the depth of the valley)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/11-twin-t-notch.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: full
parts:
  R1: resistor c5 c12 10k
  R2: resistor b12 b20 10k
  C3a: capacitor d12 d14 10n
  C3b: capacitor a12 -t12 10n
  C1: capacitor h5 h12 10n
  C2: capacitor g12 g20 10n
  R3a: resistor i12 i16 10k
  R3b: resistor j12 -b12 10k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.GND -- -t9 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [v10, h-20, v116]
  - AD.1- -- -t13 black
  - AD.2+ -- a20 blue
  - AD.2- -- -t22 black
  - e5 -- f5 yellow
  - e20 -- f20 blue
  - a14 -- -t14 black
  - j16 -- -b16 black
  - -t1 -- -b1 black
```

</details>

- **Upper branch (upper block)**: R1 (columns 5 to 12, row c) → node A (column 12) → R2 (columns 12 to 20, row b).
  From node A, C3 (2C = 20 nF) goes to the top − rail (AD.GND). C3 is two 10 nF in parallel:
  C3a (columns 12 to 14, row d) and C3b, standing upright between a12 and the − rail
- **Lower branch (lower block)**: C1 (columns 5 to 12, row h) → node B (column 12) → C2 (columns 12 to 20, row g).
  From node B, R3 (R/2 = 5 kΩ) goes to the bottom − rail. R3 is two 10 kΩ in parallel: R3a (columns 12 to 16, row i) and
  R3b, standing upright between j12 and the − rail. The bottom − rail is joined to the top − rail (AD.GND)
  by the black wire at column 1 (`-t1 -- -b1`)
- The input (column 5) and the output (column 20) join the upper and lower blocks with short wires across the gap
  (`e5 -- f5` and `e20 -- f20`), so the left ends of R1 and C1 and the right ends of R2 and C2 are shared.
  Node A (the midpoint of the Rs) and node B (the midpoint of the Cs) are in the same column 12, but **they are in
  separate upper and lower blocks cut apart by the gap**, so they are not connected to each other

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Amplitude 1 V |
| Network | Start 150 Hz, Stop 15 kHz, Log, Steps 201 (more points because the valley is narrow), Reference: Channel 1 |

Fig. 3 shows one point just before the valley, 0.9 × f₀ = 1.432 kHz, as a time waveform on the oscilloscope.
The magnitude of H(0.9 f₀) is 0.0527 (−25.6 dB) and the phase −87.0°, so CH2 drops to 0.0527 V, about 1/19 of CH1
(amplitude 1 V), and its peak is nearly 1/4 period late. Exactly at f₀, CH2 is ideally a flat line at 0 V
(on real hardware some tens of mV remain because of part tolerances).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/11-twin-t-notch.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Before the valley (1.432 kHz), CH2 is 1/19 of CH1
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.432kHz 1V, range: 500mV/div}
ch2: {wave: = 0.0527V * sin(2 * pi * 1.432kHz * t - 1.5184), range: 500mV/div}
measure: [vpp, freq]
```

</details>

## Values to check

Calculated values. The transfer function from the circuit equations is
H(jω) = (1 − (ωRC)²) / (1 − (ωRC)² + 4jωRC) (ω is omega).

| Frequency | Gain | Phase |
| --- | --- | --- |
| 159 Hz (0.1×f₀) | −0.66 dB | −22.0° |
| 1.43 kHz (0.9×f₀) | −25.6 dB | −87.0° |
| **1.59 kHz (f₀)** | **ideally −∞ (a deep valley)** | flips from around ±90° on either side of the valley |
| 1.75 kHz (1.1×f₀) | −26.4 dB | +87.3° |
| 15.9 kHz (10×f₀) | −0.66 dB | +22.0° |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/11-twin-t-notch.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Deep valley at 1.59 kHz, phase jumps −90° to +90°
x: Frequency Hz log 150..15k
y:
  - Gain dB -50..0
  - Phase deg -90..90
lines:
  Gain dB: -10*log10(1+16*(x/1591.5)^2/(1-(x/1591.5)^2)^2)
  Phase deg: -deg(atan(4*(x/1591.5)/(1-(x/1591.5)^2)))
notes:
  - mark 159
  - mark 1.432k
  - mark 1.751k
  - mark 15.9k
```

</details>

What it shows:

- **Across f₀ the gain suddenly falls deep and comes back again.** Unlike a low-pass or high-pass filter,
  where "from there on it stays down", **it falls at one point only and recovers at once**: that is
  the shape of a notch. The measured depth of the valley is set by the accuracy of the parts (the spread of R and C); even with 1%
  parts, about −30 to −40 dB is a rough guide (it does not reach the theoretical −∞)
- **Below the valley (f < f₀) and above it (f > f₀) the phase has opposite signs.** Below, it lags
  the input (− side); above, it leads (+ side); the sign changes exactly at f₀.
  The same phase reversal appears in the self-resonance (SRF) of 6-4
- **The shape is symmetric about f₀.** 0.1×f₀ and 10×f₀, and 0.9×f₀ and 1.1×f₀, give
  the same gain (−0.66 dB, and −25.6 / −26.4 dB, nearly symmetric). The part ratios of the twin-T,
  R-R-2C and C-C-R/2, create this symmetry

## Verification with LTspice

`sim/11-twin-t-notch.cir` solves Fig. 1 (R 10 kΩ ×2, 2C 20 nF, C 10 nF ×2, R/2 5 kΩ, ideal components). The calculation in the text has no load, so it reads both the unloaded case (the values in the table) and the case with the CH2 input of 1 MΩ ∥ 24 pF attached.

<details><summary>Results table</summary>

| Frequency | Value in the text | LTspice (no load) | LTspice (1 MΩ ∥ 24 pF) | Result |
| --- | --- | --- | --- | --- |
| 159 Hz (0.1 f₀) | −0.66 dB, −22.0° | −0.657 dB, −22.0° | −0.81 dB, −21.7° | Match (the input load lowers it by 0.15 dB) |
| 1.43 kHz (0.9 f₀) | −25.6 dB, −87.0° | −25.56 dB, −87.0° | −25.62 dB, −86.7° | Match |
| 1.75 kHz (1.1 f₀) | −26.4 dB, +87.3° | −26.44 dB, +87.3° | −26.49 dB, +87.5° | Match |
| 15.9 kHz (10 f₀) | −0.66 dB, +22.0° | −0.657 dB, +22.0° | −0.70 dB, +22.0° | Match |
| Depth of the valley | ideally −∞ | about −84 dB (a grid of 400 points/decade does not land on f₀) | about −84 dB | Match (on real hardware −30 to −40 dB because of part tolerances) |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The transfer function of the twin-T is derived from the circuit equations (checked by the author).
