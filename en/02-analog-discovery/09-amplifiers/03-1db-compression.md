---
book: analog-discovery
chapter: 9
id: 9-3
title: 1 dB compression point
tier: 100
source: 自作 (計器の操作は Digilent の Using the Waveform Generator と Using the Oscilloscope)
board: BB
ja: 97332cede40d11ebfcfc7ea130fbd3ea5eaa7c98
---

# 9-3 1 dB compression point

Measure the same LM358 non-inverting amplifier (gain 11) as in 9-2, this time **raising the amplitude step by
step**. How the gain falls is not set by a theoretical formula alone (it is set by the nonlinearity of the output
stage), so the main point of this experiment is **to find by measurement the point where the gain is 1 dB down**.
Only the upper limit that theory can give ("beyond this it is impossible": the limit of the output swing) is
calculated first.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/03-1db-compression.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LM358 non-inverting amp (same as 9-2, gain 11)
parts:
  AD:
    type: device
    at: 2,6
    label: Analog Discovery
    pins: [2+, V+, W1, 1+, 1-, 2-, GND]
    turn: mirror
  R1: resistor 11,3 11,5 100k
  R2: resistor 11,5 11,7 100k
  Cin: capacitor 6,5 8,5 1u
  U1: opamp 14,5.35 +up LM358
  Rf: resistor 17,7 13,7 10k
  Rg: resistor 13,7 13,9 1k
  Cg: capacitor 13,9 13,11 10u
  G1: ground 13,11
  G2: ground 11,7
  G3: ground 5,8
wires:
  - AD.V+ -| 5,3
  - 5,3 -- 11,3
  - AD.W1 -| 6,5
  - 8,5 -- 9,5 -- 11,5
  - AD.1+ -| 9,5
  - 11,5 -| U1.+
  - U1.- -| 13,7
  - U1.out -| 17,7
  - AD.2+ -| 4,2
  - 4,2 -- 18,2 -- 18,7
  - 17,7 -- 18,7
  - AD.GND -| 4,8
  - AD.2- -| 5,8
  - AD.1- -| 6,8
  - 4,8 -- 5,8 -- 6,8
style:
  pitch: 1.2
spice:
  U1: vp=5 vn=0
```

</details>

Exactly the same circuit as 9-2 (AC gain = 1 + Rf/Rg = 11). Only the amplitude changes, measured many times.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/03-1db-compression.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (layout as in 9-2)
board: half
parts:
  U1: dip8 @ e12 r180 LM358
  Cin: capacitor/ceramic a5 a8 1u
  R1: resistor c3 c8 100k
  R2: resistor d8 d12 100k
  Rf: resistor h17 h20 10k
  Rg: resistor i20 i24 1k
  Cg: capacitor/electrolytic g24(+) g27(-) 10uF v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, V+, GND, 1-, 1+, 2+, 2-]
wires:
  - AD.V+ -- +t7 red
  - AD.GND -- -t9 black
  - AD.W1 -- b5 yellow
  - AD.1+ -- a13 orange
  - AD.1- -- -t10 black
  - AD.2+ -- a17 gray
  - AD.2- -- -t19 black
  - a3 -- +t3 red
  - b8 -- b13 orange
  - a12 -- -t12 black
  - b15 -- b17 gray
  - c14 -- c20 green
  - e17 -- f17 gray
  - e20 -- f20 green
  - j12 -- -b12 black
  - g13 -- g14 green
  - j15 -- +b15 red
  - j27 -- -b27 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
```

</details>

The same layout as 9-2. Use the breadboard of 9-2 as it is and change only the amplitude on the Wavegen side.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Wavegen | W1: Sine, **1 kHz** (low, to avoid the effect of the slew rate), raise the amplitude step by step through 10, 20, 40, 60, 80, 90 and 100 mV |
| Scope | CH1 = input (bias point), CH2 = output. Measure the Amplitude of each and calculate the gain (dB) each time |

The instruments are the Supplies of the Analog Discovery 3 (+5 V; the LM358 draws a few mA, within the rough guide
for the USB-powered Supplies (1 W over the two rails, 200 mA at 5 V)), Wavegen and Scope.

Fig. 3 shows the screen with the amplitude at 100 mV, above the 90.9 mV limit. CH1 (input) carries 100 mV on the
2.5 V bias. The AC part of the output is 100 mV × 11 = 1.1 V, but the upper side levels off at 3.5 V
(2.5 V + 1.0 V). The figure cuts the top with an ideal straight line; **on real hardware it levels off with a
rounded shape** (3.5 V is a typical value). The lower side swings to 2.5 − 1.1 = 1.4 V and is not cut.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/03-1db-compression.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 100 mV in, the output top clips at 3.5 V
time: 500us/div
trigger: ch1 rising 2.5V
ch1: {wave: sine 1kHz 0.1V offset 2.5V, range: 50mV/div, position: -50div}
ch2: {wave: ch1 | offset -2.5V | gain 11 | offset 2.5V | clip 0V 3.5V, range: 1V/div, position: -2.5div}
measure: [vmax, vmin]
```

</details>

CH2 in Fig. 3 reads Vmax 3.50 V and Vmin 1.40 V. CH1 and CH2 have different vertical scales (50 mV/div and
1 V/div), so do not compare their heights directly.

## Values to check

The small-signal gain is the 11 times (20.83 dB) checked in 9-2. The gain 1 dB lower is 9.80 times (19.83 dB) —
**the input amplitude that gives this gain is the 1 dB compression point**.

The LM358 runs on a single supply (Vcc = 5 V, bias 2.5 V), and by the typical values of the datasheet the upper side
of the output swings only to about Vcc − 1.5 V (**typical value**; the lower side swings close to GND, an asymmetric
limit common in single-supply op amps). The headroom on the upper side is only 3.5 − 2.5 = 1.0 V, so **the limiting
input amplitude extrapolated at the small-signal gain** is 1.0 V / 11 ≒ **90.9 mV**.

| Input amplitude | Gain of the small-signal model (reference) | Actual gain |
| --- | --- | --- |
| 10–40 mV | 20.83 dB (should be constant) | nearly 20.83 dB (linear region) |
| 60–80 mV | 20.83 dB (should be constant) | should start to fall as it nears the 90.9 mV limit |
| around 90 mV | 20.83 dB (calculated value) | **in practice the output nears the upper limit (3.5 V), so lower than this** |

**90.9 mV is the upper limit beyond which the small-signal model cannot explain the result, not the 1 dB
compression point itself.** Real compression happens as the output stage rounds off nonlinearly, so the gain is
1 dB down first at an amplitude somewhat smaller than 90.9 mV. Raise the amplitude step by step, calculate the gain,
and the first amplitude where it falls below 19.8 dB is the measured 1 dB compression point.

The graph (Fig. 4) draws the two lines that can be calculated in advance (the output extended at the small-signal
gain and the upper limit of 1.0 V). The measured points come before the crossing of these two lines and round away
from the upper line.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/03-1db-compression.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Small-signal line meets the 1.0 V limit at 90.9 mV in
x: Input amplitude mV 0..120
y: Upper output swing V 0..1.4
lines:
  Small signal x11 V: 11*x/1000
  Upper limit V: 1.0 + 0*x
notes:
  - mark 90.9
  - band 60 90.9: where it should start to fall
```

</details>

What it shows:

- At an input of 90.9 mV, the ×11 line reaches the upper limit (3.5 − 2.5 = 1.0 V)
- The 1 dB compression point lies to the left of this crossing (by the table above it should start falling at
  60–80 mV). Where exactly is decided by measurement

## Verification with LTspice

`sim/03-1db-compression.cir` runs Fig. 1 with a 1 kHz sine wave, sweeping the input amplitude from 10 to 140 mV, and reads the gain of the fundamental.
The op amp is a simple one-pole model (GBW 1 MHz, SR 0.3 V/µs (µ is micro), output limited on the upper side at V+ − 1.5 V = 3.5 V; the typical values of the LM358 put in as an **assumption**, not measured).
The model is a straight line until it reaches 3.5 V and is cut when it does. **The rounding of a real output stage is not included**.

<details><summary>Results table</summary>

| Input amplitude | Value in the text | LTspice gain | Verdict |
| --- | --- | --- | --- |
| 10–80 mV | 20.83 dB | 20.81 dB | Agrees |
| 90.9 mV | the output reaches the 1.0 V limit | 20.81 dB (just reaches it) | Agrees |
| 100 mV | beyond the limit, clipped | 20.65 dB | Agrees |
| 110 mV, 120 mV | — | 20.36 dB, 20.03 dB | — |
| 140 mV | — | 19.33 dB | — |
| 1 dB compression point (19.8 dB) | before 90.9 mV | about 125 mV (beyond 90.9 mV) | Does not agree: with a hard-clipping model it lands beyond the limit |

</details>

The text's "90.9 mV is the limit" agrees. On the other hand, **the 1 dB compression point appearing before the
limit** applies when a real output stage starts rounding before the limit, and this simple model cannot check it
(the cut is hard, so after clipping starts the input has to rise by about another 40 % before the gain is 1 dB down).
Read it as the text puts it: whether the point comes before the limit is decided by measurement. Note also that when
the output clips, the capacitor-coupled feedback (Cg) pulls the average back to 2.5 V, so the center of the clipped
waveform shifts up and the gain falls more than a calculation that clips only one side at the same input.

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Waveform Generator](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator)
and
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
The typical output swing of the LM358 is from the manufacturer's datasheet.
