---
book: analog-discovery
chapter: 3
id: 3-15
title: Output bandwidth (12 MHz) — what a 10 MHz square wave looks like
tier: 200
source: 自作 (帯域の数値は Digilent の Analog Discovery 3 の公式仕様)
board: —
ja: f54d5f29dbec0fbb41856ac1f24b3404d65d7170
---

# 3-15 Output bandwidth (12 MHz) — what a 10 MHz square wave looks like

You can type a 10 MHz Square into the Wavegen Frequency. But the wave that comes out is not square.
The bandwidth of the AD3 Wavegen is **12 MHz (−3 dB)** with the BNC adapter (9 MHz with the supplied wires alone),
so the 3rd and 5th harmonics that make a square wave (30 MHz, 50 MHz) hardly get through, and the shape is a fundamental sine with a little harmonic on top.
Pass a 1 MHz square wave and a 10 MHz sine through the same path, compare, and decide with numbers "up to what frequency it can be used as a square wave".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/15-output-bandwidth-10mhz-square.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback (W1 to 1+, BNC adapter and coax)
parts:
  V1: square 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

No wiring diagram. Connect the W1 BNC and the CH1 BNC of the BNC adapter with one coaxial cable of about 50 cm; no board is used (with the supplied wires it is the same as Fig. 2 of 3-3).
Set the W1 output jumper of the BNC adapter to the 0 Ω side (as in 0-6), and leave CH1 at 1 MΩ, unterminated. The cable is short, so reflections are ignored (rough guide).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: **Square 10 MHz** → **Square 1 MHz** → **Sine 10 MHz**, Amplitude 1 V, Offset 0 V |
| Scope | CH1: DC coupling, Range 500 mV/div, Time 20 ns/div (200 ns/div for 1 MHz). Trigger CH1 rising edge 0 V. Peak2Peak, Rise Time and Frequency in Measure |

The path has two stages, W1 (12 MHz) and the Scope (30 MHz with the BNC adapter), and the figures assume each is a first-order low-pass
(time constant τ (tau) = 1/(2π (pi) × 12 MHz) = 13.3 ns and 1/(2π × 30 MHz) = 5.3 ns). The idea is the same as in 0-6; on real hardware the corners break down in a more complex way.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/15-output-bandwidth-10mhz-square-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 10 MHz Square (CH1) 1.85 Vpp, Sine (CH2) 1.46 Vpp
time: 20ns/div
trigger: ch1 rising 0V
ch1: {wave: square 10MHz 1V | rc 13.26ns | rc 5.305ns, range: 500mV/div}
ch2: {wave: sine 10MHz 1V | rc 13.26ns | rc 5.305ns, range: 500mV/div}
measure: [vpp, rise, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/15-output-bandwidth-10mhz-square-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 1 MHz Square has sharp corners, rise about 33 ns
time: 200ns/div
trigger: ch1 rising 0V
ch1: {wave: square 1MHz 1V | rc 13.26ns | rc 5.305ns, range: 500mV/div}
measure: [vpp, rise]
```

</details>

## Values to check

Calculated values (model of two first-order low-pass stages). The Fourier series of a square wave of amplitude 1 V is (4/π)(sin ωt (omega) + sin 3ωt / 3 + sin 5ωt / 5 + …);
multiply each component by the path gain and add them up to get the shape.

| Component (10 MHz square wave) | Original amplitude | Path gain | Amplitude out |
| --- | --- | --- | --- |
| Fundamental 10 MHz | 1.273 V | 0.729 | 0.928 V |
| 3rd harmonic 30 MHz | 0.424 V | 0.263 | 0.112 V |
| 5th harmonic 50 MHz | 0.255 V | 0.120 | 0.031 V |

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Vpp of the 10 MHz Square | 1.85 V (93 % of 2.00 V) | the delayed 3rd harmonic 0.112 V rides on the fundamental 0.928 V. A "shark fin" shape with the peak leaning back (Fig. 2) |
| Its rise (10 → 90 %) | about 29 ns | 60 % of the 50 ns half period is the rise, and almost no flat part is left |
| Vpp of the 10 MHz Sine | 1.46 V (gain 0.729 = −2.7 dB) | a sine has no harmonics, so the gain shows as it is |
| Vpp of the 1 MHz Square | 2.00 V | the 500 ns half period is nearly 40 times τ. The wave settles before the next step comes |
| Rise of the 1 MHz Square | about 33 ns | close to the path rise time √(29.2<sup>2</sup> + 11.7<sup>2</sup>) ≈ 31 ns (2-10, 2-24) |
| −3 dB of the whole path | about 10.6 MHz | W1's 12 MHz and the Scope's 30 MHz combined, lower than 12 MHz |

What this shows:

- **The upper limit for use as a square wave is the frequency at which the rise time fits within about 10 % of the half period**; here it is the reciprocal of 31 ns × 10 × 2, about 1.6 MHz
  (a rough way of deciding. Relaxing 10 % to 20 % gives about 3 MHz). Treat the 10 MHz Square not as a square wave but as a 10 MHz sine with a little harmonic on top
- Besides the bandwidth, the speed of the Wavegen has an upper limit of **slew rate 400 V/µs (micro)** (specification, 10 V step). The step at Amplitude 1 V (2 V) has
  the bandwidth-limited slope 2 V / 13.3 ns ≈ 150 V/µs, inside the limit, but at Amplitude 5 V (10 Vpp) the bandwidth slope would be 750 V/µs,
  so the slew rate takes over and the rise becomes a straight line of 25 ns or more (**not verified**)
- Sampling is 125 MS/s, so one period of 10 MHz has only 12.5 points. How the corners are placed on the points (whether they jitter from period to period) is not published and is **not verified**.
  It is worth looking at the jitter of the corners with Persistence (2-7)
- With the supplied wires alone (9 MHz for both W1 and the Scope) the −3 dB of the path drops to about 5.8 MHz (0-5), and the 10 MHz Square becomes an even smaller sine

## Verification with LTspice

`sim/15-output-bandwidth-10mhz.cir` (transient analysis) and `sim/15-output-bandwidth-10mhz-ac.cir` (AC analysis) pass a square wave and a sine of amplitude 1 V through a model of
first-order low-pass filters of −3 dB 12 MHz and 30 MHz stacked in two stages with a buffer. The model is an assumption, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Vpp of the 10 MHz Square | 1.85 V | 1.851 V | Match |
| Rise of the 10 MHz Square | about 29 ns | 28.8 ns | Match |
| Gain at 10 MHz (Vpp of the Sine) | 0.729 (1.46 V) | 0.7288 | Match |
| Gain at 30 MHz and 50 MHz | 0.263, 0.120 | 0.2626, 0.1201 | Match |
| Vpp and rise of the 1 MHz Square | 2.00 V, about 33 ns | 2.000 V, 32.7 ns | Match |
| −3 dB of the whole path | about 10.6 MHz | 10.59 MHz | Match |

</details>

## Sources

Original work. Bandwidth and slew rate from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(Bandwidth and Slew Rate of the Arbitrary Waveform Generator, two columns with and without the BNC adapter). Instrument names and operation from the
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).
See also: [Square wave (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/矩形波)
