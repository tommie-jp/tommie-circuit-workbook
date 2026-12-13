---
book: analog-discovery
chapter: 5
id: 5-7
title: Nyquist and Nichols displays
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: c0f42153b4558eca35cc2af328ff9bdd0e63e85c
---

# 5-7 Nyquist and Nichols displays

Network can show its sweep result not only as a Bode plot (gain and phase against frequency) but also as
**Nyquist** (the locus of H(jω) on the complex plane; ω is omega) and **Nichols** (phase on the horizontal axis, gain on the vertical axis).
Sweep the same RC low-pass filter as in 5-1 and compare how the same data
looks in the three views.

## Schematic

The same circuit as in 5-1 (R1 = 1 kΩ, C1 = 100 nF).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/07-nyquist-nichols.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC low-pass filter (same as 5-1)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  R1: resistor 5,1 7,1 1k
  C1: capacitor 7,1 7,3 100n
  M2: voltmeter 9,1 9,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 7,3 -- 9,3
  - 7,1 -- 9,1
```

</details>

f<sub>c</sub> = 1 / (2πRC) ≈ 1.59 kHz (the same as 5-1; π is pi).

## Wiring diagram

The same wiring as in 5-1.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/07-nyquist-nichols.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  R1: resistor c5 c10 1k
  C1: capacitor d10 d14 100n
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- -t8 black
  - AD.2+ -- a10 blue
  - AD.2- -- -t12 black
  - a14 -- -t14 black
```

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Amplitude 1 V |
| Network | Start 100 Hz, Stop 100 kHz, Log, Steps 101, Reference: Channel 1. Switch the display to **Nyquist** and sweep, then switch to **Nichols** and look at the same data |

For both Nyquist and Nichols the sweep itself is the same as for Bode (the Start/Stop/Steps settings are shared).
**You only choose the display format** to see the same measurement in three ways.

Fig. 3 shows one point of the sweep, f<sub>c</sub> (1.59 kHz), as a time waveform on the oscilloscope. It is the point (0.5, −0.5) in Nyquist
and (−45°, −3.01 dB) in Nichols. CH2 (the voltage on C1) is 1/√2 of CH1 (Vpp 1.41 V, the input is 2.00 V), and
its peak is 1/8 period late (629 µs ÷ 8 ≈ 79 µs).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/07-nyquist-nichols.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 One point at 1.59 kHz, CH2 0.71×, 79 µs (45°) late
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.59kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 100us, range: 500mV/div}
cursors: [157us, 236us]
measure: [vpp]
```

</details>

## Values to check

Calculated values. H(jω) = 1 / (1 + jωRC).

**Nyquist (complex plane, Re and Im)**:

| Frequency | Re(H) | Im(H) | \|H\| |
| --- | --- | --- | --- |
| 15.9 Hz (0.01×f<sub>c</sub>) | +1.000 | −0.010 | 1.000 |
| 795.8 Hz (0.5×f<sub>c</sub>) | +0.800 | −0.400 | 0.894 |
| 1.59 kHz (f<sub>c</sub>) | +0.500 | −0.500 | 0.707 |
| 3.18 kHz (2×f<sub>c</sub>) | +0.200 | −0.400 | 0.447 |
| 15.9 kHz (10×f<sub>c</sub>) | +0.010 | −0.099 | 0.100 |

**Nichols (phase vs gain)**:

| Phase | Gain |
| --- | --- |
| −0.6° | −0.00 dB |
| −45.0° (f<sub>c</sub>) | −3.01 dB |
| −84.3° | −20.04 dB |
| −89.4° | −40.00 dB |

Fig. 4 is the complex plane (Nyquist) and Fig. 5 is phase and gain (Nichols). Both draw the same H(jω), and
neither has a frequency scale (match the points of the table by the readings of the marks).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/07-nyquist-nichols-1.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Nyquist, lower half circle, (0.5, −0.5) at fc
x: Real part Re(H) ratio 0..1
y: Imaginary part Im(H) ratio -0.6..0
lines:
  H(jω) ratio: -sqrt(x-x^2)
notes:
  - mark 0.2
  - mark 0.5
  - mark 0.8
  - text 0.9 -0.05ratio: low frequencies
  - text 0.1 -0.05ratio: high frequencies
```

</details>

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/07-nyquist-nichols-2.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 Nichols, fc is the single point (−45°, −3.01 dB)
x: Phase deg -90..0
y: Gain dB -40..0
lines:
  H(jω) dB: 20*log10(cos(rad(x)))
notes:
  - level -3dB
  - mark -84.3
  - mark -45
```

</details>

What it shows:

- **For a first-order low-pass filter the Nyquist locus is a half circle.** Plot Re against Im and
  the arc runs from (1, 0) to (0, 0) through the lower side (Im < 0). The center is (0.5, 0) and
  the radius 0.5, exactly a half circle. This shape is common to all first-order systems; it folds the Bode information
  "−20 dB/dec, 45° each" into one curve
- **Nichols restates Bode with phase on the horizontal axis and gain on the vertical axis.** The frequency scale
  disappears, but **where phase and gain pair up** is seen at a glance. The relation of 5-4,
  "45° at the −3 dB point", appears in Nichols as the single point (−45°, −3.01 dB)
- Neither measures new information. **They are only different ways of showing the same sweep data.**
  For judging the stability of a feedback system (phase margin, treated at the intermediate level), Nyquist and Nichols
  are sometimes easier to read

## Verification with LTspice

`sim/07-nyquist-nichols.cir` reads H(jω) of the RC low-pass filter (R1 1 kΩ, C1 100 nF, ideal components).

<details><summary>Results table</summary>

| Frequency | Value in the text (Re, Im) | LTspice | Result |
| --- | --- | --- | --- |
| 15.9 Hz (0.01 f<sub>c</sub>) | +1.000, −0.010 | +0.9999, −0.0100 | Match |
| 795.8 Hz (0.5 f<sub>c</sub>) | +0.800, −0.400 | +0.8000, −0.4000 | Match |
| 1.59 kHz (f<sub>c</sub>) | +0.500, −0.500 | +0.5000, −0.5000 | Match |
| 3.18 kHz (2 f<sub>c</sub>) | +0.200, −0.400 | +0.2000, −0.4000 | Match |
| 15.9 kHz (10 f<sub>c</sub>) | +0.010, −0.099 | +0.0099, −0.0990 | Match |

</details>

The Nichols pairs (phase, gain) also agree: −0.57° and 0.000 dB at 15.9 Hz, −84.29° and −20.04 dB at 15.9 kHz, −89.43° and −40.00 dB at 159 kHz.

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section).
