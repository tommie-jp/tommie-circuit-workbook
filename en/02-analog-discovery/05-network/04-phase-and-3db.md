---
book: analog-discovery
chapter: 5
id: 5-4
title: Reading the phase and the −3 dB point
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 591b89ae61fd76be453d309edf85eb176d7f1a18
---

# 5-4 Reading the phase and the −3 dB point

The Network Bode plot normally shows gain and phase on top of each other. **In a first-order filter the phase is
shifted by exactly 45° at the point where the gain has fallen by 3 dB**: a fixed relation.
Practice putting a cursor on the −3 dB point and reading the phase there.

## Schematic

The same RC low-pass filter as in 5-1, with other values for a different f<sub>c</sub>.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/04-phase-and-3db.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC low-pass filter (R1 2.2 kΩ, C1 47 nF)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  R1: resistor 5,1 7,1 2k2
  C1: capacitor 7,1 7,3 47n
  M2: voltmeter 9,1 9,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 7,3 -- 9,3
  - 7,1 -- 9,1
```

</details>

f<sub>c</sub> = 1 / (2π × 2.2 kΩ × 47 nF) ≈ **1.539 kHz** (π is pi).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/04-phase-and-3db.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  R1: resistor c5 c10 2k2
  C1: capacitor d10 d14 47n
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
| Network | Start 100 Hz, Stop 20 kHz, Log, Steps 101, display: gain (dB) and phase (deg) overlaid. Set three cursors (0.1×f<sub>c</sub>, f<sub>c</sub>, 10×f<sub>c</sub>) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/04-phase-and-3db.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 1539 Hz CH2 is 0.71 of CH1, 81 µs (45°) late
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.5392kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 103.4us, range: 500mV/div}
cursors: [162us, 243us]
measure: [vpp]
```

</details>

Fig. 3 shows the single −3 dB point as a time waveform on the oscilloscope (calculated). The Vpp of CH2 is 1.41 V (0.71 of the 2.00 V input = −3.01 dB).
The 81 µs between the cursors is 1/8 of the 650 µs period, a lag of 45°: the −3 dB of the gain and the −45° of the phase happen at the same frequency.

## Values to check

Calculated values. Phase = −arctan(f / f<sub>c</sub>).

| Cursor position | Frequency | Gain | Phase |
| --- | --- | --- | --- |
| 0.1 × f<sub>c</sub> | 153.9 Hz | −0.04 dB (almost 0) | −5.7° |
| **1 × f<sub>c</sub> (−3 dB point)** | **1539.2 Hz** | **−3.01 dB** | **−45.0°** |
| 10 × f<sub>c</sub> | 15.39 kHz | −20.04 dB | −84.3° |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/04-phase-and-3db.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 The −3 dB and −45° lines cross the curves at 1539 Hz
x: Frequency Hz log 100..20k
y:
  - Gain dB
  - Phase deg
lines:
  Gain dB: 20*log10(1/sqrt(1+(x/1539.2)^2))
  Phase deg: -deg(atan(x/1539.2))
notes:
  - level -3dB
  - level -45deg
  - mark 153.9
  - mark 1539.2
  - mark 15.39k
```

</details>

What it shows:

- **Put the gain cursor on the −3 dB line, and that frequency is f<sub>c</sub>.** Put the phase
  cursor at the same frequency, and it almost always points near **45°**:
  this is the practical way to find the −3 dB point of a first-order filter
- **For every factor of 10 away, the phase moves 39–40° from 45° toward 0° or 90°**
  (−5.7° at 0.1×f<sub>c</sub>, −84.3° at 10×f<sub>c</sub>; it only approaches exactly 0° and −90°
  and never reaches them)
- The f<sub>c</sub> differs from 5-1 (f<sub>c</sub> ≈ 1.59 kHz) on purpose: to check that
  **changing the part values does not change the relation that the −3 dB point and the 45° point coincide**

## Verification with LTspice

`sim/04-phase-and-3db.cir` runs an AC analysis of Fig. 1 (R1 2.2 kΩ, C1 47 nF, ideal components).

<details><summary>Results table</summary>

| Frequency | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| 0.1 × f<sub>c</sub> (153.9 Hz) | −0.04 dB, −5.7° | −0.043 dB, −5.71° | Match |
| f<sub>c</sub> (1539.2 Hz) | −3.01 dB, −45.0° | −3.010 dB, −45.00° | Match |
| 10 × f<sub>c</sub> (15.39 kHz) | −20.04 dB, −84.3° | −20.043 dB, −84.29° | Match |
| −3 dB point | 1539 Hz | 1539.2 Hz | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section).
