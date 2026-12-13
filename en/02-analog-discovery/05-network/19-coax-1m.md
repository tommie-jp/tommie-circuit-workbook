---
book: analog-discovery
chapter: 5
id: 5-19
title: A 1 m cable up to 10 MHz
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: —
ja: 43e45d57f28516a2268b0c935270306995c0d671
---

# 5-19 A 1 m cable up to 10 MHz

The wavelength of a 10 MHz sine wave inside a coaxial cable is about 20 m (with a velocity factor of 0.66). A 1 m cable is 1/20 of the wavelength and
looks almost like "just a wire". Even so, when Network takes the ratio CH2/CH1, **the phase lags by the length of the cable**,
and with the far end left open **the gain rises slightly**. In this exercise CH1 and CH2 look at the two ends of a 1 m BNC coaxial cable,
and the propagation speed (velocity factor) is worked out from the delay. It also gives an estimate of the cable's share when measuring up to 25 MHz in 5-22.

No board is used (everything is connected with a BNC T splitter, the coaxial cable and a BNC terminator), so there is no wiring diagram.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/19-coax-1m.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 via 1 m coax to CH2, end open or 50 Ω terminated
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  G1: ground 1,3
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G2: ground 3,3
  T1: tline 4,1 8,1 50
  Rt: resistor 9,1 9,3 50 l=$\mathrm{R_t}$
  G3: ground 9,3
  M2: voltmeter 11,1 11,3 l=$\mathrm{CH2}$
  G4: ground 11,3
wires:
  - 1,1 -- 3,1
  - 3,1 -- 4,1
  - 8,1 -- 9,1
  - 9,1 -- 11,1
```

</details>

- W1, CH1 and CH2 are taken from the BNC connectors of the AD3 **BNC adapter**. Connect a BNC T splitter to the W1 output, one side to CH1,
  and on the other side a 1 m coaxial cable (50 Ω, RG-58 or similar) whose far end goes into CH2
- R<sub>t</sub> is a 50 Ω BNC terminator (a feed-through type placed just before CH2). Sweep **twice, with it removed (open) and with it attached**
- The W1 output impedance of the BNC adapter can be set to 0 Ω or 50 Ω with a jumper (AD3 specification). Use 0 Ω here.
  The ratio CH2/CH1 is taken, so the source resistance does not affect the result

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Amplitude 0.5 V, Offset 0 V (10 mA into the 50 Ω termination, below the 30 mA of Wavegen) |
| Network | Start 100 kHz, Stop 10 MHz, Log, Steps 201, Reference: Channel 1 |
| Getting the delay | From the phase reading, τ (tau) = −phase / (360° × f). Read at two points, 1 MHz and 10 MHz |

With the BNC adapter the Scope bandwidth is 30 MHz or more (9 MHz with the supplied wires). CH1 and CH2 have the same bandwidth, so
taking the ratio cancels the AD3's own roll-off (5-8).

Fig. 3 is the time waveform at 10 MHz with the 50 Ω termination (calculated). CH2 has almost the same amplitude and lags by 5.2 ns.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/19-coax-1m.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 50 Ω at 10 MHz, CH2 is 18.6° (5.2 ns) late over 1 m
time: 20ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 0.5V, range: 200mV/div}
ch2: {wave: sine 10MHz 0.511V phase -18.6deg, range: 200mV/div}
cursors: [0ns, 5.17ns]
measure: [vpp, phase]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| T1 | BNC coaxial cable | 1 m, 50 Ω (RG-58 family, velocity factor 0.66 as a rough guide) |
| R<sub>t</sub> | BNC terminator (feed-through type) | 50 Ω |
| — | BNC T splitter | 1 |
| — | Power supply | not used |
| — | Instrument | AD3 + BNC adapter, W1, Scope 1 and Scope 2 |

## Values to check

Calculated values, assuming a lossless 50 Ω cable with a delay τ = 1 m/(0.66 × 3×10⁸ m/s) = 5.05 ns (βl = 2πfτ; β is beta, π is pi; 18.2° at 10 MHz).
The input of CH2 is 1 MΩ ∥ 24 pF (AD3 specification).

| Frequency | Open (CH2 only) | Terminated in 50 Ω |
| --- | --- | --- |
| 1 MHz | +0.01 dB, 0° | 0.00 dB, −1.8° (delay 5.05 ns) |
| 10 MHz | **+0.66 dB**, 0° | +0.20 dB, **−18.6°** (delay 5.17 ns) |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/19-coax-1m.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Open end rises at 0°, terminated is flat, lags
x: Frequency Hz log 100k..10M
y:
  - Gain dB -0.2..0.8
  - Phase deg -20..2
lines:
  Open dB: -20*log10(cos(2*pi*x*5.05n)-2*pi*x*24p*50*sin(2*pi*x*5.05n))
  Terminated 50 Ω dB: -10*log10((cos(2*pi*x*5.05n)-2*pi*x*24p*50*sin(2*pi*x*5.05n))^2+sin(2*pi*x*5.05n)^2)
  Open (phase) deg: 0*x
  Terminated 50 Ω (phase) deg: -deg(atan(sin(2*pi*x*5.05n)/(cos(2*pi*x*5.05n)-2*pi*x*24p*50*sin(2*pi*x*5.05n))))
notes:
  - mark 1M
  - mark 10M
```

</details>

What it shows:

- **At an open end the voltage rises.** When the end of a lossless line is open, the voltage at the end is 1/cos(βl) times the voltage at the start (1.05 times, +0.44 dB, at 10 MHz).
  The 24 pF of CH2 makes the line look electrically a little longer, giving +0.66 dB. The phase stays near 0° (seen from the start, it is a capacitor of about 101 pF)
- **Terminated, the response is flat and the phase lags by the length.** From the 5.05 ns delay, the propagation speed is 1 m/5.05 ns = 1.98×10⁸ m/s,
  a velocity factor of 0.66. At 10 MHz the 24 pF makes it read a little longer, 5.17 ns. The delay is more reliable when taken from the phase at a low frequency (1 MHz)
- **With a 1 m cable the gain error at 10 MHz is at most 0.7 dB.** Measuring up to 25 MHz as in 5-22, βl approaches 45° and
  the rise at an open end exceeds 3 dB. The higher the frequency, the shorter the cable should be and the more the end should be terminated in 50 Ω
- The delay reading is proportional to the length. Change to 2 m and 3 m, and if the phase doubles and triples, you have confirmed it is the effect of the line length

## Verification with LTspice

`sim/19-coax-1m.cir` runs an AC analysis of Fig. 1. The line is a lossless 50 Ω with a delay of 5.05 ns, and CH2 is 1 MΩ ∥ 24 pF (an **assumption**; the loss of RG-58 is
about 0.02 dB for 1 m at 10 MHz, so it is not included). The termination was stepped between 1 GΩ (open) and 50 Ω.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Open, 1 MHz | +0.01 dB | 1.0007 times (+0.006 dB) | Match |
| Open, 10 MHz | +0.66 dB | 1.0793 times (+0.66 dB), phase 0.00° | Match |
| Terminated, phase at 1 MHz | −1.8° (5.05 ns) | a lag of 1.82° | Match |
| Terminated, 10 MHz | +0.20 dB, −18.6° | 1.0228 times (+0.20 dB), a lag of 18.61° | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The input impedance of CH2, the bandwidth of the BNC adapter and the output impedance of W1 are from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
See also: [Coaxial cable (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E5%90%8C%E8%BB%B8%E3%82%B1%E3%83%BC%E3%83%96%E3%83%AB)
