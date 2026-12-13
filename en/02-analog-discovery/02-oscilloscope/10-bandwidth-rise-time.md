---
book: analog-discovery
chapter: 2
id: 2-10
title: Seeing the bandwidth difference in the rising edge of a square wave (9 / 30 MHz)
tier: 100
source: 自作
board: BB
ja: 8027c7147cb82c0da7ba9c78d874c3d9b8549617
---

# 2-10 Seeing the bandwidth difference in the rising edge of a square wave (9 / 30 MHz)

Bandwidth BW and rise time t<sub>r</sub> are linked by a commonly used rule of thumb,
**t<sub>r</sub> ≈ 0.35 / BW** (the exact derivation is in 2-24). Here this formula is used to estimate
how much the AD3's "30 MHz+ (with the BNC adapter, the standard in this textbook)" and
"9 MHz (the supplied wires without the adapter)" seen in 0-5 and 0-6 differ in the rise time of a square wave,
and the supplied-wire case is actually measured with cursors to check it
(the supplied wires are what you can test at hand even without the adapter, so that is the side measured).

This exercise looks at the relation between the instrument bandwidth (9 MHz, 30 MHz) and the rise time, so it deals with bandwidths above 3 MHz.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/10-bandwidth-rise-time.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback wiring (as in 0-3)
parts:
  W1: square 1,1 1,3 1.65
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

W1 (a 100 kHz, 0–3.3 V square wave) is wired straight to CH1. The rising edge is much shorter than the 10 µs (microsecond) period,
so one rising edge can be zoomed in on without mixing with the other edges.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/10-bandwidth-rise-time.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3, W1 to 1+ (as in 0-3)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow [h10]
  - AD.1+ -- b5 orange [h-19]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

Plug W1 and 1+ into the same column 5. GND and 1− are gathered on the top − rail. There are no parts and no power supply is used.
The connection is made with the supplied wires (straight to the header), so the side measured is 9 MHz (the supplied-wire row of the table in "Values to check").

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Square, 100 kHz, amplitude 1.65 V, offset 1.65 V (0–3.3 V) |
| Scope (CH1) | DC, Time/div 10–20 ns (one rising edge zoomed to fill the screen) |
| Cursors | Two vertical cursors in X mode, set at the heights of 10% (0.33 V) and 90% (2.97 V) |

Fig. 3 is the rising edge you should see, drawn by treating the supplied-wire path as a first-order low-pass (t<sub>r</sub> = 2.2 τ (tau) = 55 ns, τ = 25 ns).
The cursors are at 10 % (0.33 V) and 90 % (2.97 V).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/10-bandwidth-rise-time.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Cursors read 10 %→90 % as about 55 ns
time: 20ns/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 100kHz 1.65V offset 1.65V | rc 25ns, range: 500mV/div, position: -3div}
cursors: [-14.7ns, 40.3ns]
measure: [rise]
```

</details>

## Values to check

In a loopback the generator and the oscilloscope act in series, so their rise times are combined
as the root of the sum of squares (t<sub>r,total</sub> = √(t<sub>r,Wavegen</sub>² + t<sub>r,Scope</sub>²)).

| Path | Wavegen BW (−3 dB) | Scope BW (−3 dB) | t<sub>r</sub> = 0.35/BW (each) | Combined t<sub>r</sub> (calculated) |
| --- | --- | --- | --- | --- |
| BNC adapter (standard) | 12 MHz | 30 MHz+ | 29.2 ns, 11.7 ns (or less) | **about 31 ns** (or less) |
| Supplied wires (straight to the header) | 9 MHz | 9 MHz | 38.9 ns, 38.9 ns | **about 55 ns** |

The Scope with the BNC adapter is "30 MHz **or more**", so 11.7 ns and 31 ns are
values that mean "this or less (faster than this)".

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Rise time of the supplied wires read with cursors (10%→90%) | about 55 ns (calculated. A rough guide: the measurement may come out longer or shorter) | the bandwidth figure of 9 MHz translates directly into how fast the real waveform is |
| Number of samples in 55 ns at the default 100 MS/s (1 sample = 10 ns) | about 5–6 points (55 ÷ 10 = 5.5) | barely enough points to read the rising edge accurately. A faster Time/div still gives only these sample points |
| Number of points at the maximum 125 MS/s (1 sample = 8 ns) | about 7 points (55 ÷ 8 ≈ 6.9) | setting the system clock to 125 MHz in Device Options gives about 20 % more. The AD3's default clock is 100 MHz |
| Rising edge through the BNC adapter (calculated only, not measured here) | about 31 ns (or less). Just under 4 points at 125 MS/s (31 ÷ 8 ≈ 3.9) | faster than the about 55 ns of the supplied wires, but the Wavegen's own 12 MHz keeps it from reaching 0 (as discussed in 0-5). With only about 4 points it is not enough to see the shape of the rising edge in detail |
| Nyquist frequency (62.5 MHz at 125 MS/s) and input bandwidth | 30+ MHz (BNC) and 9 MHz (header) are both below Nyquist | in normal use the (analog) bandwidth trims the signal before aliasing does. Aliasing becomes a problem when the sample rate is lowered, as in 2-16 |

**The faster the rising edge, the more it lets you check the bandwidth figure from the other side.** This is the groundwork for
treating the formula tr = 0.35 / BW exactly in 2-24.

## Verification with LTspice

`sim/10-bandwidth-rise-time.cir` passes a 0–3.3 V, 100 kHz square wave through a first-order low-pass (τ = 25 ns) and through a path of two 9 MHz first-order low-passes in cascade (generator + Scope), and reads 10→90 %. The models are assumptions, **not measurements**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| First-order rising edge with τ = 25 ns | 55 ns (= 2.2 τ) | 54.9 ns | Agrees |
| Rising edge of 9 MHz × 2 stages | about 55 ns (root of the sum of squares) | 59.4 ns | 8 % longer than the root-sum-of-squares guide (the exact value for two identical poles is 3.36 τ = 59 ns) |

</details>

The combined value for the supplied wires (about 55 ns) is the root-sum-of-squares guide; the exact value for two identical 9 MHz poles in cascade is about 59 ns. Fig. 3 is drawn with a first-order τ = 25 ns (55 ns), which falls within the text's "rough guide: the measurement may come out longer or shorter". The sample counts (5.5 points in 55 ns and so on) follow from the arithmetic (55 ÷ 10 ns, 55 ÷ 8 ns).

## Sources

Original work. The bandwidth figures (Wavegen 9 MHz / 12 MHz, Scope 9 MHz / 30+ MHz), the maximum sample rate of
125 MS/s and the default system clock of 100 MHz are from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
and
[Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the section Adjustable System Clock Frequency).
tr ≈ 0.35 / BW is an approximation often used in textbooks that links the bandwidth to the rise time of the
step response.
