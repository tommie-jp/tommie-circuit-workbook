---
book: analog-discovery
chapter: 2
id: 2-24
title: Working back to bandwidth from rise time (tr = 0.35 / BW)
tier: 200
source: 自作
board: —
ja: 0e528e6d5042a60c8c26b6472b089adaf59f9af8
---

# 2-24 Working back to bandwidth from rise time (tr = 0.35 / BW)

In 2-10 the rule of thumb **t<sub>r</sub> ≈ 0.35 / BW** was used to estimate the rise time t<sub>r</sub> of a square wave
from the bandwidth BW. Here you do the reverse: measure t<sub>r</sub> on the oscilloscope and **calculate the bandwidth of
the path from t<sub>r</sub>**. To do so, first derive where the number 0.35 comes from and how far it can be trusted, then
measure t<sub>r</sub> of the path from the AD3 Wavegen to Scope connected by BNC and work back to the bandwidth. Finally,
use the equation that subtracts the instrument's share from t<sub>r</sub> of the circuit you want to measure (the device under test, DUT).

This exercise uses no board (the BNC of W1 is simply connected straight to the BNC of CH1 with a coaxial cable, and there
is no circuit to build), so no wiring diagram is given.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/24-rise-time-bandwidth.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Equivalent circuit (W1 to CH1 as 1st-order low-pass)
parts:
  W1: square 2,2 2,4 1.65 l=$\mathrm{W1}$
  G1: ground 2,4
  R: resistor 2,2 5,2 l=$R_{\mathrm{eq}}$
  C: capacitor 5,2 5,4 l=$C_{\mathrm{eq}}$
  G2: ground 5,4
  M1: voltmeter 7,2 7,4 l=$\mathrm{CH1}$
  G3: ground 7,4
wires:
  - 5,2 -- 7,2
```

</details>

W1 is a 100 kHz square wave from 0 to 3.3 V (the 1.65 V in the figure is the amplitude, and the offset is also 1.65 V).
The rise is a few tens of ns against a period of 10 µs, so you can zoom in on a single rising edge and read it. Fig. 1
represents the Wavegen output, the coaxial cable and the Scope input together as a low-pass of one resistor R<sub>eq</sub>
and one capacitor C<sub>eq</sub> (time constant τ (tau) = R<sub>eq</sub>C<sub>eq</sub>) (an **equivalent circuit**, not something built from parts).

### Where 0.35 comes from (first-order low-pass)

Put a step (0→1) into a first-order low-pass, and the output is v(t) = 1 − e<sup>−t/τ</sup>. The times at which it reaches 10 % and 90 % are

- t<sub>10</sub> = τ ln(1/0.9) = 0.105 τ
- t<sub>90</sub> = τ ln 10 = 2.303 τ
- t<sub>r</sub> = t<sub>90</sub> − t<sub>10</sub> = τ ln 9 = **2.197 τ**

On the other hand, the −3 dB bandwidth of the same circuit is BW = 1/(2πτ) (π (pi)). Multiply the two and τ cancels:

**t<sub>r</sub> × BW = ln 9 / (2π) = 0.3497**

0.35 is "a number that holds exactly for a first-order low-pass", not an approximation.

### For paths that are not first order

A real path is not necessarily first order. Fig. 3 lines up the step responses of three low-passes with the bandwidth set to 10 MHz.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/graph/24-rise-time-bandwidth.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 Three 10 MHz low-passes, 10–90 % in 34–35 ns
x: Time ns 0..100
y: Response % 0..110
lines:
  1st order (RC) %: 100*(1-exp(-62.83M*x*1n))
  Two equal poles %: 100*(1-exp(-97.63M*x*1n)*(1+97.63M*x*1n))
  2nd-order Butterworth %: 100*(1-exp(-44.43M*x*1n)*(cos(44.43M*x*1n)+sin(44.43M*x*1n)))
notes:
  - level 10%
  - level 90%
  - mark 1.68
  - mark 5.45
  - mark 8.05
  - mark 36.65
  - mark 39.84
  - mark 42.23
```

</details>

| Low-pass shape | Time of 10 % | Time of 90 % | t<sub>r</sub> | t<sub>r</sub> × BW | Overshoot |
| --- | --- | --- | --- | --- | --- |
| first order (RC) | 1.68 ns | 36.65 ns | 34.97 ns | 0.350 | none |
| two equal poles (two RC stages separated by a buffer) | 5.45 ns | 39.84 ns | 34.39 ns | 0.344 | none |
| second-order Butterworth (ζ (zeta) = 0.707) | 8.05 ns | 42.23 ns | 34.19 ns | 0.342 | 4.3 % |

A different shape delays the start of the rise (more delay), but the 10→90 % width hardly changes. For a path with no or
small overshoot it stays within **0.34 to 0.35**. For an oscilloscope whose response cuts off sharply at the band edge (a
sharp shoulder), it is said to be 0.4 to 0.45 (rough guide). In that case working back with 0.35 underestimates the bandwidth by 20 to 30 %.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Connection | Coaxial cable (about 50 cm) from the W1 BNC of the BNC adapter to the CH1 BNC |
| Wavegen (W1) | Square wave, 100 kHz, amplitude 1.65 V, offset 1.65 V |
| Scope (CH1) | DC, 500 mV/div, Time 10 ns/div, Trigger rising edge of CH1 at 1.65 V, fastest sampling (for 125 MS/s set the system clock to 125 MHz; 2-10) |
| Averaging | Average 16 times (2-14). Keeps the noise of each capture from shaking the 10 % and 90 % points |
| How to read | Rise Time in Measurements, or put vertical cursors on the points at 10 % (0.33 V) and 90 % (2.97 V) height and read the time difference |

Fig. 2 draws the rise expected from the values of 2-10 (Wavegen 12 MHz, Scope 30 MHz or more), about 31 ns, as a first-order low-pass with τ = 14.3 ns.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/24-rise-time-bandwidth.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 Rise of W1→CH1 over BNC (about 31 ns, 10–90 %)
time: 10ns/div
trigger: ch1 rising 1.65V at -3div
ch1: {wave: square 100kHz 1.65V offset 1.65V | rc 14.3ns, range: 500mV/div, position: -3div}
cursors: [-8.4ns, 23.0ns]
measure: [rise, vmax, vmin]
```

</details>

The cursors are at the points at 10 % height (0.33 V) and 90 % height (2.97 V). Even at 125 MS/s one sample is 8 ns, so
only about four points fall on a 31 ns rise. WaveForms interpolates between samples to draw the line, so the cursors can
be placed on the line, but expect the reading to wander by 1 to 2 ns (rough guide).

## Values to check

### 1. Working back to the bandwidth of the path

Calculated values and examples of readings. **BW = 0.35 / t<sub>r</sub>**.

| t<sub>r</sub> read (example) | BW worked back | What it shows |
| --- | --- | --- |
| 31 ns | 11.3 MHz | the combined bandwidth of Wavegen (12 MHz) and Scope (30 MHz or more), decided mostly by the slower one (Wavegen) |
| 35 ns | 10.0 MHz | when the coaxial cable is long, or the Wavegen output setting has slowed it |
| 55 ns (supplied wires, 2-10) | 6.4 MHz | the combination of the supplied-wire path (9 MHz and 9 MHz) |

When two things that decide the bandwidth are in series in the path, their rise times combine as the square root of the
sum of squares (t<sub>r,total</sub> = √(t<sub>r1</sub><sup>2</sup> + t<sub>r2</sub><sup>2</sup>)). The 30 MHz of Scope is
t<sub>r</sub> = 0.35 / 30 MHz = 11.7 ns, so if you read 31 ns, the Wavegen side is √(31<sup>2</sup> − 11.7<sup>2</sup>) = 28.7 ns,
a bandwidth of 0.35 / 28.7 ns = 12.2 MHz. This agrees with the specified 12 MHz.

### 2. Getting the bandwidth of the DUT by subtracting the instrument's share

From t<sub>r,read</sub> read with the DUT inserted, subtract t<sub>r,inst</sub> of the instrument alone (here 31 ns):
**t<sub>r,DUT</sub> = √(t<sub>r,read</sub><sup>2</sup> − t<sub>r,inst</sub><sup>2</sup>)**. Calculated values.

| True bandwidth of the DUT | t<sub>r</sub> of the DUT | t<sub>r</sub> you read | BW worked back without subtracting | BW worked back after subtracting |
| --- | --- | --- | --- | --- |
| 1.59 MHz (RC 1 kΩ, 100 pF) | 220 ns | 222 ns | 1.57 MHz (−1 %) | 1.59 MHz |
| 5 MHz | 70 ns | 76.6 ns | 4.57 MHz (−9 %) | 5.0 MHz |
| 10 MHz | 35 ns | 46.8 ns | 7.48 MHz (−25 %) | 10.0 MHz |

**If t<sub>r</sub> of the DUT is more than 3 times that of the instrument, the error is about 5 % even without subtracting**
(at 3 times, √(1 + 1/9) = 1.054). A faster DUT needs the subtraction, and for a DUT about as fast as the instrument, small
errors in the reading have a large effect, so the result cannot be trusted. The square-root-of-sum-of-squares equation
itself is also a rough guide: when two equal poles overlap, as in 2-10, it comes out about 8 % shorter than the exact value.

## Verification with LTspice

`sim/24-rise-bw-tran.cir` (10→90 % of the step response) and `sim/24-rise-bw-ac.cir` (the −3 dB frequency) solve the three
low-passes set to a 10 MHz bandwidth and the equivalent of the AD3 path (first order, τ = 14.3 ns). The elements are ideal,
and the AD3 path is assumed to be first order.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| t<sub>r</sub> and bandwidth of the first order | 34.97 ns, 10 MHz (product 0.350) | 34.98 ns, 10.00 MHz | Agrees |
| t<sub>r</sub> of two equal poles | 34.39 ns (product 0.344) | 34.39 ns (bandwidth 10.00 MHz) | Agrees |
| t<sub>r</sub> and overshoot of the second-order Butterworth | 34.19 ns (product 0.342), 4.3 % | 34.19 ns, 4.32 % (bandwidth 10.00 MHz) | Agrees |
| equivalent of the AD3 path (τ = 14.3 ns) | t<sub>r</sub> 31.4 ns, BW 11.1 to 11.3 MHz | 31.42 ns, 11.13 MHz | Agrees (0.35 / 31.42 ns = 11.14 MHz) |

</details>

The Rise reading of Fig. 2 (31.19 ns) is slightly shorter than 31.4 ns because the figure reads from the sample points. The numbers in table 2 (222 ns, 46.8 ns and so on) are square-root-of-sum-of-squares arithmetic.

## Sources

Original work. The bandwidth figures are from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf), as in 2-10.

See also: [Rise time (Wikipedia)](https://en.wikipedia.org/wiki/Rise_time), [Butterworth filter (Wikipedia)](https://en.wikipedia.org/wiki/Butterworth_filter)
