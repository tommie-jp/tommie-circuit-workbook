---
book: analog-discovery
chapter: 9
id: 9-5
title: THD vs output
tier: 100
source: 自作 (計器の操作は Digilent の Using the Spectrum Analyzer)
board: BB
ja: f174dbe8ba0f650d6b89d16a25689042a0ad505f
---

# 9-5 THD vs output

In 4-4 the distortion of the signal generator itself was measured as THD. Here the same idea is applied to the LM358
amplifier of 9-2 and 9-3, following **how the THD grows as the output amplitude goes up**. The distortion should grow
as the output nears the swing limit checked in 9-3 (around Vcc − 1.5 V); this experiment is the other side of the
1 dB compression point of 9-3.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/05-thd-vs-output.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LM358 non-inverting amp (as in 9-2, 9-3, gain 11)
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

Exactly the same circuit as 9-2 and 9-3. Only the amplitude changes.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/05-thd-vs-output.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (as in 9-2, 9-3)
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

The same layout as 9-2 and 9-3. Only the amplitude is changed on the Wavegen side.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Wavegen | W1: Sine, **1 kHz**, raise the amplitude step by step through 10, 50, 80 and 95 mV |
| Spectrum | Range 0–10 kHz, Flat-top window, measure the THD of CH2 (output) (the THD readout in Measurements, as in 4-4) |

Before the Spectrum screen, it helps to look at the shape of the output on the Scope. The figure overlays the outputs
for inputs of 50 mV and 95 mV, using a model that hard-clips only the upper side at 3.5 V (both at 500 mV/div).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/05-thd-vs-output.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 95 mV in (CH2) clips at 3.5 V, 50 mV (CH1) does not
time: 200us/div
trigger: ch1 rising 2.5V
ch1: {wave: sine 1kHz 550mV offset 2.5V, range: 500mV/div, position: -5div}
ch2: {wave: sine 1kHz 1.045V offset 2.5V | clip 0V 3.5V, range: 500mV/div, position: -5div}
measure: [vmax, vmin]
```

</details>

## Values to check

The small-signal region and the limit of full clipping can be pinned down by calculation. The middle is checked by
measurement.

- **Small-signal region (Vin around 10 mV)**: the LM358 datasheet gives no THD, but as a rough guide for the
  open-loop distortion of a common general-purpose op amp, estimate about 0.1% (**assumption, rough guide**). This is
  still far below the limit of 9-3 (90.9 mV), so it should stay around that
- **Limit of full clipping (the sine wave approaches a square wave)**: here the theoretical value is exact. When the
  tops of a sine wave are cut completely into a square wave, only the odd harmonics remain, at
  4 V<sub>m</sub>/(nπ (π is pi)), and THD = √(Σ (sigma) 1/n² , n=3,5,7…) = √(π²/8 − 1) ≒ **48.3%**. In practice the
  clipping is never this extreme, so the measured value should be lower

| Vin | Estimate or limit | What it shows |
| --- | --- | --- |
| 10 mV | about 0.1% (assumption, rough guide) | linear region, almost no distortion |
| 50 mV | should be a little larger than the small-signal value | a little over half the limit of 9-3 (90.9 mV), should not clip much yet |
| 80 mV | should be larger still | nearing 90.9 mV, the region where rounding of the output starts to show |
| 95 mV | should grow a lot (the absolute value needs measuring) | beyond the limit of 9-3, the output clearly levels off |
| (reference) perfect square wave | **48.3%** | the theoretical upper limit when the clipping goes all the way |

**The THD vs output graph should be nearly flat at low levels (distortion stays small) and rise sharply from a
certain output (around the 1 dB compression point of 9-3).** Watching the gain fall while raising the amplitude in
9-3 and watching the THD grow in 9-5 **look at the same phenomenon (the output stage becoming nonlinear) through two
measures (gain compression and growing distortion)**.

Running the same model (hard clipping on the upper side at 3.5 V, the assumed 0.1 % where it does not clip) in
LTspice and reading the THD gives the following shape (the 0.1 % below 90 mV is the assumed value). A real output
stage clips with a rounded edge, so the rise starts earlier and more gently than this.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/05-thd-vs-output.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 THD flat to 90.9 mV, then rising (LTspice)
x: Input amplitude mV 0..200
y: THD % log 0.01..100
lines:
  Upper hard-clip model %:
    - 10 0.1
    - 30 0.1
    - 50 0.1
    - 70 0.1
    - 80 0.1
    - 90 0.1
    - 91 0.101
    - 92 0.273
    - 93 0.56
    - 95 1.2
    - 97 1.87
    - 100 3.13
    - 105 4.9
    - 110 6.9
    - 120 10.4
    - 140 16.4
    - 200 29.2
notes:
  - mark 50
  - mark 95
```

</details>

What it shows:

- As soon as the input passes 90.9 mV the THD grows fast (about 1.2 % at 95 mV, about 7 % at 110 mV)
- Only one side clips, so even at 200 mV it is about 29 % and does not reach 48.3 % (the limit of a square wave cut
  on both sides)

## Verification with LTspice

`sim/05-thd-vs-output.cir` runs Fig. 1 with a 1 kHz sine wave and reads the THD (up to the 20th harmonic) for each input amplitude.
The op amp is a simple one-pole model (output hard-limited on the upper side at V+ − 1.5 V = 3.5 V; the typical values of the LM358 put in as an **assumption**, not measured).
Distortion before clipping is not included (below 0.01 % at 80 mV and under; the 0.1 % assumed in the text is a rough guide for the real part).

<details><summary>Results table</summary>

| Input amplitude | Fig. 4 of the text (calculated) | LTspice | Verdict |
| --- | --- | --- | --- |
| 80 mV and below | 0.1 % (assumption) | below 0.01 % | the model has no nonlinearity (the real part is around the assumed 0.1 %) |
| 95 mV | 1.2 % | 1.2 % | Agrees |
| 100 mV | 2.9 % | 3.1 % | Agrees |
| 110 mV | 6.0 % | 6.9 % | somewhat high |
| 120 mV | 8.7 % | 10.4 % | high |
| 140 mV | 13.2 % | 16.4 % | high |
| 200 mV | 21.4 % | 29.2 % | high |

</details>

Both show the sharp rise past 90.9 mV. LTspice is higher above 100 mV because the DC feedback through Cg pulls the
average, lowered by the clipping, back to 2.5 V, so the center of the waveform shifts up and more of it is cut (the
calculation in the text keeps the center fixed at 2.5 V). The points of Fig. 4 at 110 mV and above have been
corrected to the LTspice values.

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Spectrum Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-spectrum-analyzer).
The THD of full clipping is a general result derived from the Fourier series of a square wave.
