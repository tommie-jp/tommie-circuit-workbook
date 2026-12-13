---
book: analog-discovery
chapter: 5
id: 5-2
title: RC high-pass filter
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 5b445810670fb4e09e12e59dc480bce38a538259
---

# 5-2 RC high-pass filter

Use the same R and C as in 5-1, but take the output **across R** instead of across C, and you get a high-pass filter
that cuts low frequencies. Check with the Network Bode plot that the same parts give the opposite behavior.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/02-rc-highpass.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC high-pass filter
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  C1: capacitor 5,1 7,1 100n
  R1: resistor 7,1 7,3 1k
  M2: voltmeter 9,1 9,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 7,3 -- 9,3
  - 7,1 -- 9,1
```

</details>

C1 = 100 nF, R1 = 1 kΩ → f<sub>c</sub> is the same as in 5-1, **≈ 1.59 kHz**
(for a series RC, f<sub>c</sub> = 1/(2πRC) does not depend on the order of R and C; π is pi).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/02-rc-highpass.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  C1: capacitor c5 c10 100n
  R1: resistor d10 d14 1k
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

The layout is that of 5-1 with R1 and C1 swapped. **Build it by swapping the parts on the 5-1 breadboard.**

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Amplitude 1 V |
| Network | Start 100 Hz, Stop 100 kHz, Log, Steps 101, Reference: Channel 1 |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/02-rc-highpass.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 1.59 kHz CH2 (across R) is 0.71 of CH1, 45° ahead
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.59kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | hp 100us, range: 500mV/div}
cursors: [79us, 157us]
measure: [vpp]
```

</details>

Fig. 3 shows the single point at f<sub>c</sub> as a time waveform on the oscilloscope. The Vpp of CH2 is 1.41 V (1/√2 of the 2.00 V input = −3.01 dB).
The peak of CH2 (79 µs) comes 79 µs before the peak of CH1 (157 µs): 1/8 of the 629 µs period, a lead of 45°.
The low-pass filter of 5-1 lags at the same point.

## Values to check

Calculated values. Gain (dB) = 20 log₁₀ ((f/f<sub>c</sub>) / √(1 + (f/f<sub>c</sub>)²)),
phase = +arctan(f<sub>c</sub> / f).

| Frequency | Gain | Phase |
| --- | --- | --- |
| 100 Hz | −24.05 dB | +86.4° |
| 1.59 kHz (f<sub>c</sub>) | −3.01 dB | +45.0° |
| 10 kHz | −0.11 dB (almost 0 dB) | +9.0° |
| 100 kHz | −0.001 dB (almost 0 dB) | +0.9° |

Fig. 4 overlays the low-pass filter of 5-1 in the same frame.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/02-rc-highpass.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 HP and LP mirror at 1.59 kHz, −3 dB and ±45°
x: Frequency Hz log 100..100k
y:
  - Gain dB
  - Phase deg
lines:
  High-pass gain dB: 20*log10((x/1.59k)/sqrt(1+(x/1.59k)^2))
  Low-pass (5-1) gain dB: 20*log10(1/sqrt(1+(x/1.59k)^2))
  High-pass phase deg: deg(atan(1.59k/x))
  Low-pass (5-1) phase deg: -deg(atan(x/1.59k))
notes:
  - level -3dB
  - mark 100
  - mark 1.59k
  - mark 10k
  - mark 100k
```

</details>

What it shows:

- **5-1 (low-pass) and 5-2 (high-pass) are mirror images about f<sub>c</sub>.**
  The low-pass filter falls at high frequencies; the high-pass filter falls at low frequencies.
  Exactly at f<sub>c</sub> both are −3.01 dB, and the phases have opposite signs and the same size
  (±45°)
- **The sign of the phase is opposite to the low-pass filter (+, a lead).** A high-pass filter leads the input
  at low frequencies; check the sign rule in "reading the phase" in 5-4
- The gain is almost 0 dB (fully passed) at 100 kHz because the frequency has risen to about 63 times
  f<sub>c</sub>, and the impedance of C1 has become small enough compared with R1

## Verification with LTspice

`sim/02-rc-highpass.cir` runs an AC analysis of Fig. 1 (C1 100 nF, R1 1 kΩ, ideal components).

<details><summary>Results table</summary>

| Frequency | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| 100 Hz | −24.05 dB, +86.4° | −24.054 dB, +86.41° | Match |
| 1.59 kHz (f<sub>c</sub>) | −3.01 dB, +45.0° | −3.011 dB, +45.00° | Match |
| 10 kHz | −0.11 dB, +9.0° | −0.109 dB, +9.04° | Match |
| 100 kHz | −0.001 dB, +0.9° | −0.0011 dB, +0.91° | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section).
