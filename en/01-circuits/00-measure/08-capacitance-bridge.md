---
book: circuits
chapter: 0
id: 0-8
title: Capacitance Meter — Measuring with a Bridge
tier: 200
source: 自作
board: BB
era: 古
ja: 36cb5911f32459bb0cd63c570ecfd166c00eadca
---

# 0-8 Capacitance Meter — Measuring with a Bridge

The Wheatstone bridge of 1-7 balances four resistors with DC to measure an unknown resistor.
Make two of the same four arms capacitors and balance them with AC, and you can measure **the capacitance of an unknown capacitor**.
This form is called the De Sauty bridge. Before capacitance meters were built into multimeters,
capacitance was measured this way with a signal generator and headphones (the sound disappears at balance).

The condition for balance is that the left and right arms have the same divider ratio. The reference capacitor C<sub>s</sub> with resistor R<sub>1</sub>,
and the capacitor being measured C<sub>x</sub> with resistor R<sub>2</sub>, must have the same time constant.

**C<sub>s</sub> × R<sub>1</sub> = C<sub>x</sub> × R<sub>2</sub>, that is, C<sub>x</sub> = C<sub>s</sub> × R<sub>1</sub> / R<sub>2</sub>**

It depends neither on the frequency nor on the signal amplitude (both arms are the same kind of CR divider, so when the frequency changes their ratios move together).
The ratio of R<sub>1</sub> to R<sub>2</sub> is moved by the knob of one variable resistor, so the knob position itself becomes the capacitance scale.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/circuit/08-capacitance-bridge.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 De Sauty bridge, turn P1 until CH1 (P minus Q) is 0
parts:
  W1: sine 2,3 2,5 l=$\mathrm{W1}$
  G1: ground 2,5
  M2: voltmeter 4,3 4,5 l=$\mathrm{CH2}$
  G2: ground 4,5
  CS: capacitor 6,2 6,4 100n
  CX: capacitor 10,2 10,4 47n
  R1: resistor 6,4 6,6 1k
  R2: resistor 10,4 10,6 1k
  M1: voltmeter 7,4 9,4 l=$\mathrm{CH1}$
  P1: potentiometer 10,8 6,8 10k
  G3: ground 8,9
wires:
  - 2,3 -- 2,2
  - 2,2 -- 4,2
  - 4,2 -- 4,3
  - 4,2 -- 6,2
  - 6,2 -- 10,2
  - 6,4 -- 7,4
  - 9,4 -- 10,4
  - 6,6 -- 6,8
  - 10,6 -- 10,8
  - P1.w -- 8,9
notes:
  - text 5.6,4: P
  - text 10.4,4: Q
style:
  grid: on
  pitch: 1.2
```

</details>

W1 of the Wavegen feeds a 1 kHz, 2 Vpp sine wave into the top point (A). The left arm is `CS` and `R1` + the left side of `P1`,
the right arm is `CX` and `R2` + the right side of `P1`, and the wiper of `P1` is GND. CH1 is connected differentially between P (+) and Q (−) to see the difference between the two points.

- Let R<sub>a</sub> be the resistance from the wiper of `P1` to its left pin and R<sub>b</sub> to its right pin (R<sub>a</sub> + R<sub>b</sub> = 10 kΩ). Then
  R<sub>1</sub> = 1 kΩ + R<sub>a</sub> and R<sub>2</sub> = 1 kΩ + R<sub>b</sub>
- The ratio R<sub>1</sub> / R<sub>2</sub> moves from 1 k / 11 k to 11 k / 1 k, so with C<sub>s</sub> = 0.1 µF it measures
  **C<sub>x</sub> = 9.1 nF to 1.1 µF**. The 1 kΩ of `R1` and `R2` keeps the ratio from becoming 0 or infinite at the ends of the knob's travel
- Example: for C<sub>x</sub> = 47 nF the bridge balances at R<sub>1</sub> / R<sub>2</sub> = 0.47. From R<sub>1</sub> + R<sub>2</sub> = 12 kΩ,
  R<sub>1</sub> = **3.84 kΩ** and R<sub>2</sub> = **8.16 kΩ** (R<sub>a</sub> = 2.84 kΩ, R<sub>b</sub> = 7.16 kΩ)
- With the knob in the middle (R<sub>1</sub> = R<sub>2</sub> = 6 kΩ), P is 0.967 times W1 and Q is 0.871 times, and
  a difference of **0.50 Vpp** (calculated value) remains

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/breadboard/08-capacitance-bridge.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Capacitors above, resistors and P1 below
board: half
parts:
  CS: capacitor/film b3 b8 100n
  CX: capacitor/ceramic b12 b18 47n
  R1: resistor g8 g12 1k
  R2: resistor g14 g18 1k
  P1: potentiometer i12(1) i13(W) i14(3) 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 2-, 1+, 2+, 1-]
wires:
  - AD.GND -- -t1 black
  - AD.W1 -- a3 yellow
  - AD.2- -- -t5 black
  - AD.1+ -- a8 orange
  - AD.2+ -- a12 blue
  - AD.1- -- a18 green
  - d3 -- d12 yellow
  - e8 -- f8 orange
  - e18 -- f18 green
  - j13 -- -b13 black
  - -t29 -- -b29 black
```

</details>

Columns 3 and 12 of the upper block are A of Fig. 1 (the point W1 feeds; joined by the yellow wire), column 8 is P and column 18 is Q.

- **Upper block**: `CS` (film, 0.1 µF) from column 3 to column 8, and the `CX` being measured from column 12 to column 18. 2+ of CH2 is on column 12 (A)
- **Carrying P and Q down**: column 8 (P) goes to the lower block with the orange wire and column 18 (Q) with the green wire. 1+ of CH1 is on P and **1− on Q** (this is a differential measurement, so 1− is not taken to GND, and its wire is not black either)
- **Lower block**: `R1` from column 8 to column 12, `R2` from column 18 to column 14. Plug the three pins of `P1` (a trimmer potentiometer) into columns 12, 13 and 14, and take the wiper (column 13) to the lower − rail
- The upper and lower − rails are joined at column 29. No DC supply is used (Supplies stay off)

To measure another capacitor, replace only `CX` (columns 12 to 18). When measuring an electrolytic capacitor, put + on column 12 (the A side)
(in this circuit there is no DC across it, so the polarity is only a marker).

## Instrument settings

The instruments are the AD3 Wavegen and Scope. The difference in amplitude of a 1 kHz sine wave is what you look at, so use the Scope, which shows the time waveform
(1 kHz is also audible. Instead of the old headphones, the balance is read from the amplitude of CH1).

| Item | Value |
| --- | --- |
| Wavegen W1 | Sine wave, 1 kHz, amplitude 1 V (2 Vpp), offset 0 V |
| Scope CH1 | 1+ on P, 1− on Q (differential). Start at 100 mV/div and go down to 10 mV/div near balance |
| Scope CH2 | 2+ on A, 2− on GND. 500 mV/div |
| Time | 200 µs/div (two periods of 1 kHz) |
| Trigger | CH2 rising, 0 V |

The current from W1 is about 0.2 mA, within the roughly 10 mA of W1.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/scope/08-capacitance-bridge.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Knob centered, P−Q (CH1) still 0.50 Vpp
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: sine 1kHz 504mVpp phase -45.7deg, range: 100mV/div}
ch2: {wave: sine 1kHz 2Vpp, range: 500mV/div}
measure: [vpp, freq, phase]
```

</details>

Fig. 3 is with the knob in the middle (R<sub>1</sub> = R<sub>2</sub> = 6 kΩ) and `CX` at 47 nF (CH1 is magnified at 5 times the scale of CH2). Turn `P1` to find where the amplitude of CH1 is smallest.
At balance CH1 becomes almost flat (0 V for an ideal capacitor).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| CS | Film capacitor (reference) | 0.1 µF (104). Tolerance within ±5 %. This sets most of the error of the capacitance reading |
| CX | Capacitor being measured | Example: multilayer ceramic 47 nF (473). Anything from 9.1 nF to 1.1 µF |
| R1, R2 | Resistor (1/4 W) | 1 kΩ |
| P1 | Trimmer potentiometer (B taper) | 10 kΩ (B10K) |
| — | Signal | W1 of the AD3 (1 kHz, 2 Vpp) |

## Values to check

After balancing, stop W1, pull out `P1`, and measure R<sub>a</sub> (between the pins in columns 12 and 13) and R<sub>b</sub> (columns 13 and 14) with a multimeter.
Work out the capacitance from C<sub>x</sub> = 0.1 µF × (1 kΩ + R<sub>a</sub>) / (1 kΩ + R<sub>b</sub>).

| Measure | Expected value (calculated for CX = 47 nF) | What it shows |
| --- | --- | --- |
| CH1 with the knob in the middle | 0.50 Vpp, 46° behind W1 | A difference remains when the bridge is not balanced |
| CH1 at balance | almost 0 (flat at 10 mV/div) | Here C<sub>s</sub>R<sub>1</sub> = C<sub>x</sub>R<sub>2</sub> |
| CH1 with R<sub>a</sub> moved 100 Ω from balance | about 27 mVpp | A shift of 100 Ω (about 1.2 % in capacitance) can be read. The sharpness of the balance |
| R<sub>a</sub>, R<sub>b</sub> (multimeter) | 2.84 kΩ, 7.16 kΩ | |
| Calculated C<sub>x</sub> | 0.1 µF × 3.84 k / 8.16 k = 47 nF | Whether it is within the marked value and the part tolerance (±10 % for X7R ceramic) |

**Changing the frequency to 500 Hz or 2 kHz does not move the balance point** (the frequency does not appear in the condition for balance).
If it does move, `CX` has losses (dielectric loss or leakage current) and cannot be treated as a pure capacitor.
In that case CH1 does not go down to 0 but stops at a shallow dip. With electrolytic capacitors this dip often does not get deep.

## Verification with LTspice

`sim/08-capacitance-bridge.cir` takes C<sub>x</sub> = 47 nF in Fig. 1, sets R<sub>a</sub> to three values, the middle (5 kΩ), balance (2.837 kΩ) and
balance + 100 Ω (2.937 kΩ), and reads the magnitude and phase of P − Q with a 1 kHz .ac analysis.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| P − Q in the middle | 0.50 Vpp, −46° | 0.504 Vpp. P leads by +14.9° and Q by +29.4°; the difference is −45.7° | Match |
| P − Q at balance | almost 0 | 0.07 mVpp (what is left after rounding R<sub>a</sub> to three digits) | Match |
| Balance + 100 Ω | about 27 mVpp | 26.9 mVpp | Match |
| Frequency dependence of the balance (500 Hz, 2 kHz) | no change | 0.10 mVpp, 0.04 mVpp (still balanced in both) | Match |

</details>

The phase of the difference is built from the phases and magnitudes (0.967, 0.871) of P and Q. The magnitude of P − Q in the middle changes with frequency,
0.70 Vpp at 500 Hz and 0.29 Vpp at 2 kHz, but the balance point does not move.

## Sources

Original work.

See also: [Bridge circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ブリッジ回路), [Lessons in Electric Circuits Vol. II Chapter 12, AC bridge circuits](https://www.ibiblio.org/kuphaldt/electricCircuits/AC/AC_12.html)
