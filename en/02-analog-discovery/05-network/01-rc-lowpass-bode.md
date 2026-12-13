---
book: analog-discovery
chapter: 5
id: 5-1
title: Bode plot of an RC low-pass filter
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 8b01a24dfd07c9d1d7cb3ca9e5017c45bc5498fb
---

# 5-1 Bode plot of an RC low-pass filter

**Network** is the instrument that sweeps the frequency of W1 automatically, measures the gain and phase of CH2
(response) against CH1 (reference), and draws a Bode plot. In 3-2 you followed Sweep by hand; from here on,
Network does it. Check the textbook shape of a single RC low-pass filter.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/01-rc-lowpass-bode.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC low-pass filter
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

R1 = 1 kΩ, C1 = 100 nF → **f<sub>c</sub> = 1 / (2πRC) ≈ 1.59 kHz** (π is pi).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/01-rc-lowpass-bode.svg)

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
| Wavegen | W1: Amplitude 1 V (Network sweeps it automatically) |
| Network | Start 100 Hz, Stop 100 kHz, **Log**, Steps 101, Reference: Channel 1, display: Bode (gain in dB, phase in deg) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/01-rc-lowpass-bode.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 10 kHz CH2 is 0.16 of CH1, 81° late
time: 20us/div
trigger: ch1 rising 0V
ch1: {wave: sine 10kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 100us, range: 500mV/div}
cursors: [25us, 47.5us]
measure: [vpp]
```

</details>

Fig. 3 shows, as a time waveform on the oscilloscope, the single point at 10 kHz that Network measures during its sweep.
The Vpp of CH2 is 0.31 V (0.157 times the 2.00 V input = −16.07 dB), and the 22.5 µs between the cursors is
a delay of 81° of the 100 µs period (−81.0°). The Network table gives this ratio and delay for each frequency automatically.

## Values to check

Calculated values. Gain (dB) = 20 log₁₀ (1 / √(1 + (f/f<sub>c</sub>)²)),
phase = −arctan(f / f<sub>c</sub>).

| Frequency | Gain | Phase |
| --- | --- | --- |
| 100 Hz | −0.02 dB (almost 0 dB) | −3.6° |
| 1.59 kHz (f<sub>c</sub>) | −3.01 dB | −45.0° |
| 10 kHz | −16.07 dB | −81.0° |
| 100 kHz | −35.96 dB | −89.1° |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/01-rc-lowpass-bode.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 RC low-pass Bode plot, −3 dB and −45° at 1.59 kHz
x: Frequency Hz log 100..100k
y:
  - Gain dB
  - Phase deg
lines:
  Gain dB: 20*log10(1/sqrt(1+(x/1.59k)^2))
  Phase deg: -deg(atan(x/1.59k))
notes:
  - level -3dB
  - level -45deg
  - mark 100
  - mark 1.59k
  - mark 10k
  - mark 100k
```

</details>

What it shows:

- **Above f<sub>c</sub> the gain falls at −20 dB/decade.** Check with the cursors that it is
  −16 dB at 10 kHz (about 6.3 times f<sub>c</sub>) and −36 dB at 100 kHz (about 63 times): about 20 dB less
  for every factor of 10
- **The phase is exactly −45° at f<sub>c</sub>**, and approaches 0° at low frequencies and
  −90° at high frequencies. The −3 dB point and the −45° point at the same frequency are the mark of a first-order low-pass filter
  (read in detail in 5-4)
- W1 puts out Amplitude 1 V at 100 kHz without trouble (the Wavegen bandwidth is 9 MHz without the BNC adapter and
  12 MHz with it; see 3-15). The breadboard parasitics (8-4) are still
  small at this frequency

## Verification with LTspice

`sim/01-rc-lowpass-bode.cir` runs an AC analysis of Fig. 1 (R1 1 kΩ, C1 100 nF, ideal components).

<details><summary>Results table</summary>

| Frequency | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| 100 Hz | −0.02 dB, −3.6° | −0.017 dB, −3.60° | Match |
| 1.59 kHz (f<sub>c</sub>) | −3.01 dB, −45.0° | −3.010 dB, −45.00° | Match |
| 10 kHz | −16.07 dB, −81.0° | −16.072 dB, −80.96° | Match |
| 100 kHz | −35.96 dB, −89.1° | −35.965 dB, −89.09° | Match |
| −3 dB point | 1.59 kHz | 1591.5 Hz | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section).
