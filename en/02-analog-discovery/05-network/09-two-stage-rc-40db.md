---
book: analog-discovery
chapter: 5
id: 5-9
title: Two-stage RC and −40 dB/dec
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 9513807395a2258a641ddb1f142cb0fc942e2f2a
---

# 5-9 Two-stage RC and −40 dB/dec

Add one more stage to the RC low-pass filter of 5-1 (first order, −20 dB/dec) and you get a second-order low-pass filter.
Make the impedance of the second stage **10 times** that of the first so that the second stage does not load the first
much, and the result comes close to simply multiplying two low-pass filters with the same f<sub>c</sub>.
Watch −20 dB/dec turn into −40 dB/dec.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/09-two-stage-rc-40db.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two-stage RC low-pass filter
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  R1: resistor 5,1 7,1 1k
  C1: capacitor 7,1 7,3 100n
  R2: resistor 9,1 11,1 10k
  C2: capacitor 11,1 11,3 10n
  M2: voltmeter 13,1 13,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 7,3 -- 11,3 -- 13,3
  - 7,1 -- 9,1
  - 11,1 -- 13,1
```

</details>

- First stage: R1 = 1 kΩ, C1 = 100 nF → f<sub>c1</sub> = 1/(2πR1C1) ≈ 1.59 kHz (π is pi)
- Second stage: R2 = 10 kΩ, C2 = 10 nF → f<sub>c2</sub> = 1/(2πR2C2) ≈ 1.59 kHz
  (**the same f<sub>c</sub>**; chosen so that R2C2 = R1C1)
- **R2 is 10 times R1.** The input impedance of the second stage is much larger than the first stage,
  so the first stage is hardly loaded (it cannot be ignored completely, so the values to check are
  calculated with the load included)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/09-two-stage-rc-40db.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  R1: resistor c5 c10 1k
  C1: capacitor d10 d13 100n
  R2: resistor b10 b15 10k
  C2: capacitor d15 d18 10n
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- -t9 black
  - a13 -- -t13 black
  - AD.2+ -- a15 blue
  - AD.2- -- -t17 black
  - a18 -- -t18 black
```

</details>

- The exit of R1 (columns 5 to 10) is column 10 (node A). **C1 (columns 10 to 13) is the branch from node A
  down to GND**; R2 (columns 10 to 15) continues from the same column 10 straight into the second stage
  (holes in the same column are connected even in different rows). The exit of R2 is column 15 (node B),
  **C2 (columns 15 to 18) is the branch down to GND**, and 2+ (CH2) reads from the same column 15
- 1+ (CH1) is at the entrance of the first stage (column 5), and 2+ (CH2) at the exit of the second stage (column 15)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Amplitude 1 V |
| Network | Start 100 Hz, Stop 200 kHz, Log, Steps 101, Reference: Channel 1 |

Fig. 3 shows the single point at f<sub>c</sub> (1.59 kHz) of the sweep as a time waveform on the oscilloscope. The transfer function of the two stages,
H = 1 / ((1 − x²) + j2.1x) (x = f / f<sub>c</sub>, load included; the same equation as in Fig. 4), evaluated at f<sub>c</sub> (x = 1)
gives a magnitude of 1/2.1 = 0.476 (−6.44 dB) and a phase of −90°. CH2 (the voltage on C2) is 0.476 of CH1, and
its peak is 1/4 period late (629 µs ÷ 4 ≈ 157 µs).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/09-two-stage-rc-40db.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 1.59 kHz CH2 is 0.476×, 157 µs (90°) late
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.59kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | lc 1.59kHz 0.476, range: 500mV/div}
cursors: [157us, 314us]
measure: [vpp]
```

</details>

## Values to check

Calculated values, from the circuit equations including the load (the second stage drawing on the first).

| Frequency | Gain | Phase |
| --- | --- | --- |
| 159 Hz (0.1×f<sub>c</sub>) | −0.10 dB | −12.0° |
| **1.59 kHz (f<sub>c</sub>)** | **−6.44 dB** | **−90.0°** |
| 15.9 kHz (10×f<sub>c</sub>) | −40.10 dB | −168.0° |
| 159 kHz (100×f<sub>c</sub>) | −80.00 dB | −178.8° |

Fig. 4 overlays the two stages (load included) and the single stage of 5-1 in the same frame.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/09-two-stage-rc-40db.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 −40 vs −20 dB/decade, −6.44 dB and −90° at fc
x: Frequency Hz log 100..200k
y:
  - Gain dB -100..0
  - Phase deg -180..0
lines:
  2 stages gain dB: -10*log10((1-(x/1591.5)^2)^2+(2.1*x/1591.5)^2)
  1 stage (5-1) gain dB: -10*log10(1+(x/1591.5)^2)
  2 stages phase deg: -deg(atan2(2.1*x/1591.5, 1-(x/1591.5)^2))
  1 stage (5-1) phase deg: -deg(atan(x/1591.5))
notes:
  - mark 159
  - mark 1.59k
  - mark 15.9k
  - mark 159k
```

</details>

What it shows:

- **−40.1 dB at 10×f<sub>c</sub> and −80.0 dB at 100×f<sub>c</sub>: 39.9 dB down over this one
  decade.** On the high side the gain falls by almost 40 dB per decade;
  that is what "a second-order filter is −40 dB/decade" means. Exactly twice 5-1 (first order, −20 dB/dec)
- **The gain exactly at f<sub>c</sub> is slightly beyond twice the −3.01 dB of 5-1 (−6.02 dB): it is −6.44 dB.**
  Because the second stage loads the first a little, the first stage falls deeper than its own
  −3.01 dB. The numbers show that **even with R2 at 10 times R1, the effect of the load does not
  disappear completely**
- **The phase is exactly −90° at f<sub>c</sub>** (twice the −45° of a first-order filter). At high frequencies it approaches
  −180° (well above f<sub>c</sub> each of the two stages contributes −90°)

## Verification with LTspice

`sim/09-two-stage-rc-40db.cir` runs an AC analysis of Fig. 1 (R1 1 kΩ, C1 100 nF → R2 10 kΩ, C2 10 nF, ideal components, including the load of the second stage on the first).

<details><summary>Results table</summary>

| Frequency | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| 159 Hz (0.1 f<sub>c</sub>) | −0.10 dB, −12.0° | −0.104 dB, −11.98° | Match |
| 1.59 kHz (f<sub>c</sub>) | −6.44 dB, −90.0° | −6.444 dB, −90.00° | Match |
| 15.9 kHz (10 f<sub>c</sub>) | −40.10 dB, −168.0° | −40.103 dB, −168.02° | Match |
| 159 kHz (100 f<sub>c</sub>) | −80.00 dB, −178.8° | −80.000 dB, −178.80° | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section).
