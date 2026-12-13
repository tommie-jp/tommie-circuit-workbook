---
book: analog-discovery
chapter: 3
id: 3-2
title: Following a frequency sweep (Sweep) on the oscilloscope
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 2a4211170b3f615b1969b4546279fe2f76f38194
---

# 3-2 Following a frequency sweep (Sweep) on the oscilloscope

The **Sweep** function of Wavegen changes the frequency of W1 automatically over time (a chirp).
Pass it through an RC low-pass filter and watch on Scope: as the frequency rises, the output amplitude
shrinks, and you see it **on the time axis as it happens**. This experiment follows by hand what the network
analyzer of Chapter 5 does automatically.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/02-sweep.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC low-pass (followed with Sweep)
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

- R1 (1 kΩ) and C1 (100 nF) give **f<sub>c</sub> = 1 / (2πRC) ≈ 1.59 kHz** (π is pi)
- CH1 is the input (W1 itself) and CH2 is across C1 (the output). During the sweep the amplitude of CH2
  shrinks past f<sub>c</sub>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/02-sweep.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3
board: half
parts:
  R1: resistor c6 c10 1k
  C1: capacitor c15 c20 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-, 2+, 2-]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a6 yellow
  - AD.1+ -- b6 orange
  - AD.1- -- -t8 black
  - b10 -- b15 green
  - AD.2+ -- a15 blue
  - AD.2- -- -t18 black
  - a20 -- -t20 black
```

</details>

- Column 6 is the input (W1 and CH1). A green jumper joins columns 10 and 15 to put R1 and C1 in series, and
  column 20 is the GND side of C1. CH2 (2+) plugs into column 15 (the top of C1 = the output)
- The − sides of CH1 and CH2 (1−, 2−) and the AD GND share the same blue rail

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, Amplitude 1 V, Offset 0 V. Sweep: Start 100 Hz, Stop 20 kHz, Time 1 s, Type **Log**, Repeat: Run once |
| Scope | Time/div 100 ms/div (10 div make 1 s, so one sweep fits on the screen). CH1 and CH2 both Range 500 mV/div. Trigger: the Wavegen Sync output (synchronized to the start of the sweep) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/02-sweep.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Mid-sweep (1.59 kHz), CH2 is 0.71 × CH1, 45° late
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.59kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 100us, range: 500mV/div}
cursors: [157us, 236us]
measure: [vpp]
```

</details>

Fig. 3 takes one point in the middle of the sweep (f<sub>c</sub> = 1.59 kHz, about 0.52 s into the sweep) and shows it
as the steady-state response of the RC. During the sweep the screen is a 1 s band in which the frequency changes every cycle,
so to read a single cycle you freeze it at one frequency like this. CH2 is
1/√2 ≈ 0.71 times CH1 (Vpp 1.41 V), and the 79 µs between the cursors is 1/8 of the 629 µs period = a 45° lag.

## Values to check

Calculated values. Gain (dB) = 20 log₁₀ (amplitude of CH2 ÷ amplitude of CH1). The sweep is Log, so
the frequency at time t is f(t) = 100 Hz × (20 kHz / 100 Hz)^(t / 1 s).

| Time | Frequency | Gain | Vpp of CH2 (CH1 stays at 2 V) |
| --- | --- | --- | --- |
| 0 s (start of the sweep) | 100 Hz | −0.02 dB (almost 0) | 2.00 V (no attenuation) |
| 0.52 s (middle of the sweep) | 1.59 kHz (f<sub>c</sub>) | −3.01 dB | 1.41 V (1/√2, the corner) |
| 1 s (end of the sweep) | 20 kHz | −22.0 dB | 0.16 V (hardly visible) |

Plot the Vpp of CH2 against the time in the sweep and you get the envelope (outline) seen on the Scope screen.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/graph/02-sweep.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 CH2 Vpp falls to 1.41 V mid-sweep (0.52 s)
x: Time s 0..1
y: Amplitude V 0..2.2
lines:
  CH1 Vpp V: 2
  CH2 Vpp V: 2/sqrt(1+(100*exp(5.2983*x)/1592)^2)
notes:
  - mark 0.522
  - mark 1
```

</details>

What it shows:

- **In the first half of the sweep (low frequencies) CH2 almost lies on top of CH1**. The two start to part a little
  before f<sub>c</sub> and CH2 shrinks quickly after f<sub>c</sub>. Start and Stop were chosen so that, with a Log sweep, the corner
  lands about in the middle of the time axis (the geometric mean
  √(100 Hz × 20 kHz) ≈ 1.41 kHz is close to f<sub>c</sub>)
- Match Time/div to the sweep Time (1 s) and one sweep fills the screen. If they do not match, the waveform
  is cut off part way or several sweeps overlap and are hard to read
- With a Linear sweep instead of Log on the same RC, the change at low frequencies is over in an instant
  and the corner is hard to see (most of the sweep time is spent on the high-frequency side)

## Verification with LTspice

`sim/02-sweep.cir` feeds a chirp f(t) = 100 Hz × 200<sup>t</sup> (1 s) into R1 1 kΩ and C1 100 nF and reads the peak of the output during the sweep (ideal components, transient analysis).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| CH2 at the start of the sweep (100 Hz) | amplitude 1.00 V (Vpp 2.00 V) | 0.998 V | Match |
| CH2 in the middle of the sweep (0.52 s, about 1.59 kHz) | 0.71 times (Vpp 1.41 V) | 0.72 times (Vpp 1.45 V) | Match (a value taken while the frequency moves, 2 % above the steady state) |
| CH2 at the end of the sweep (20 kHz) | Vpp 0.16 V (−22.0 dB) | amplitude 0.081 V (Vpp 0.16 V) | Match |
| Time of f<sub>c</sub> | 0.52 s | ln(1591.5 / 100) / ln 200 = 0.522 s | Match |

</details>

The steady-state gains (−0.02, −3.01, −22.0 dB) are those of the same circuit as 5-1 and agree with `05-network/sim/01-rc-lowpass-bode.cir` (−0.017, −3.010 dB).

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section).
