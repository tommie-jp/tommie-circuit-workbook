---
book: circuits
chapter: 9
id: 9-12
title: Balanced Mixer
tier: 200
board: BB
source: 自作
ja: 8d88af19a1f5c924288007ba7b9e677de5c3d479
---

# 9-12 Balanced Mixer

A **mixer** multiplies two signals and makes their **sum and difference frequencies**.
A superheterodyne (9-10) mixes the wanted radio wave (RF) with the local oscillator (LO) and
takes out the difference, the intermediate frequency (IF). Because the product is sin a × sin b = ½{cos(a−b) − cos(a+b)},
the output of an ideal multiplier holds **only f<sub>RF</sub> − f<sub>LO</sub> and f<sub>RF</sub> + f<sub>LO</sub>**, and the original LO and RF do not appear.
In this exercise you build a "balanced mixer", close to that ideal, with a single IC, and check on the Analog Discovery spectrum that only the sum and difference stand up.

A **single-diode mixer**, which mixes with one diode, can be seen as a switch that the LO opens and closes.
It passes (LO + RF) only while it is open, so the ½ term of the switching function s(t) = ½ + (2/π (π is pi))cos ω<sub>LO</sub>t (ω is omega) − …
**passes the LO and the RF straight through at half their size**. The unwanted LO is much larger than the wanted IF (1/π).

A **balanced mixer** **inverts the sign** of the RF with the polarity of the LO (it makes s(t) ±1 instead of 0/1).
A ±1 square wave has no DC term (½), so **no RF appears** at the output. The circuit is built symmetrically, and
the current that the LO makes flows equally in the 2 outputs (it cancels when you take the difference), so **no LO appears either**. A mixer that cancels both the LO and the RF
is called a **double-balanced mixer (DBM)**.

- A DBM built from diodes is a **diode ring**: 4 Schottky diodes in a ring, with the LO and RF fed in through 2 wideband
  transformers with center taps, and the IF taken from the 2 center points. It uses only passive parts, so it **loses signal**.
  Even with ideal switches each sideband is 2/π times the RF, **−3.9 dB** (conversion loss). Real ones lose about **6–7 dB** through the resistance of the diodes and
  the loss of the transformers
- This exercise uses the **SA612 (NE612)**, a **Gilbert cell** IC that does the same job with transistors.
  The upper 4 transistors in pairs switch the direction of the RF current with the LO (the same as the switches of the diode ring), and
  the current is turned back into a voltage across 1.5 kΩ loads, so instead of a loss there is **gain** (conversion gain about 17 dB, the typical value in the datasheet).
  You can build it at 5 V without winding transformers
- The frequencies are ones the Analog Discovery (AD) can make: **LO = 1 MHz (W1), RF = 1.1 MHz (W2)**.
  The IF is **1.1 − 1.0 = 0.1 MHz (100 kHz)** and **1.1 + 1.0 = 2.1 MHz**

What you look at is the frequency components, so the figure is a spectrum screen rather than an oscilloscope.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/12-balanced-mixer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 SA612 balanced mixer (W2 is RF, W1 is LO)
parts:
  W2: sine 3,5 3,7 l=$\mathrm{W2}$
  G1: ground 3,7
  C1: capacitor 5,5 6,5 10n
  U1: ic 10,7.5 SA612
  C2: capacitor 5,9 5,10 10n
  G2: ground 5,10
  C3: capacitor 5,12 4,12 10n
  W1: sine 3,12 3,14 l=$\mathrm{W1}$
  G4: ground 3,14
  G3: ground 10,10
  VCC: vcc 10,3 5V
  C6: capacitor 8,3 8,4 100n
  G6: ground 8,4
  C4: capacitor 14,5 15,5 100n
  C5: capacitor 14,10 15,10 100n
  M1: voltmeter 17,5 17,10 l=$\mathrm{CH1}$
  M2: voltmeter 20,5 20,10 l=$\mathrm{CH2}$
  G5: ground 20,10
wires:
  - 3,5 -- 5,5
  - 6,5 -- 7,5
  - U1.IN_A -| 7,5
  - U1.IN_B -| 5,9
  - U1.OSC_B -| 7,12
  - 7,12 -- 5,12
  - 3,12 -- 4,12
  - U1.GND |- 10,10
  - U1.VCC |- 10,3
  - 10,3 -- 8,3
  - U1.OUT_A -| 13,5
  - 13,5 -- 14,5
  - U1.OUT_B -| 14,10
  - 15,5 -- 17,5
  - 15,10 -- 17,10
  - 17,5 -- 20,5
style:
  pitch: 1
```

</details>

The `+5V` in Fig. 1 is the AD power supply output V+ (5 V in Supplies). The SA612 works from 4.5 to 8 V and draws about 2.4 mA (typical value in the datasheet).

- **RF (W2)** goes through C1 to PIN 1 (IN_A). PIN 2 (IN_B) is dropped to GND for AC only by C2 (feeding from one side).
  The input resistance is about 1.5 kΩ. At 1.1 MHz, C1 (10 nF) is 14 Ω, so the W2 voltage goes in almost unchanged
- **LO (W1)** goes through C3 to PIN 6 (the base of the oscillator transistor). The built-in oscillator circuit is not used:
  the LO is injected from outside, and the datasheet asks for **200 mVpp or more**. W1 has an amplitude of 0.2 V (0.4 Vpp). PIN 7 is left open
- The **outputs** are the 2 pins PIN 4 (OUT_A) and PIN 5 (OUT_B). Both are pulled up to VCC by internal 1.5 kΩ resistors, and their DC is about 4 V.
  C4 and C5 block the DC and pass the signal to the AD scope
- **CH1 is differential** (1+ on the OUT_A side, 1− on the OUT_B side). The AD scope inputs are differential to begin with, so you can see the difference of the 2 pins, the balanced output, directly.
  **CH2 is OUT_A only** (2− on GND). It is compared with the single-ended output, which is not balanced
- **The IF appears at a single output too**. The currents of OUT_A and OUT_B take 2 paths that swap each time the LO switches.
  The IF component, multiplied by the RF, moves in **opposite directions (out of phase)**: when A rises, B falls.
  On the other hand, the LO leakage (1 MHz) and the swing at twice the LO (2 MHz) can ride on both as components that move **in the same direction (in phase)** in A and B.
  Looking at one side only, both appear mixed together
- **Taking the difference**, the out-of-phase component (IF) adds up in A − B and doubles (+6 dB), and the in-phase components cancel in the subtraction.
  Removing the unwanted in-phase swing and leaving only the IF is what balance means. Put CH1 (differential) and CH2 (OUT_A only) side by side to see this difference
- What was checked: in a simple Gilbert cell built from 2SC1815s (LTspice, LO 1 MHz and RF 1.1 MHz, deck `sim/12-balanced-mixer.cir`,
  "Verification with LTspice" below), the IF at 100 kHz and 2.1 MHz appeared out of phase in A and B and doubled in A − B.
  The 2 MHz swing and the LO leakage were in phase in A and B and almost vanished to 0 in A − B.
  It is not the inside of the SA612 itself, so measure the size of the in-phase part on the real part (the numbers are rough guides)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/12-balanced-mixer.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on a breadboard (AD W1, W2, CH1, CH2)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W2, V+, GND, W1, 1-, 1+, 2+, 2-]
  U1: dip8 @ e15 SA612
  C6: capacitor/ceramic c12 c15 100n
  C3: capacitor/ceramic a17 a21 10n
  C5: capacitor/ceramic d18 d24 100n
  C1: capacitor/ceramic i9 i15 10n
  C2: capacitor/ceramic j16 -b16 10n
  C4: capacitor/ceramic h18 h25 100n
wires:
  - AD.V+ -- +t11 red
  - AD.GND -- -t13 black
  - +t15 -- a15 red
  - a12 -- -t12 black
  - AD.W2 -- a9 yellow
  - e9 -- f9 yellow
  - AD.W1 -- b21 green
  - j17 -- -b17 black
  - f25 -- e25 orange
  - d25 -- d27 orange
  - AD.1- -- a24 blue
  - AD.1+ -- a25 orange
  - AD.2+ -- a27 purple
  - AD.2- -- -t28 black
  - -t30 -- -b30 black
```

</details>

- U1 (SA612) sits across the gap in columns 15 to 18 (notch on the left, PIN 1 at the lower left, f15). The lower row is PIN 1 to 4 (columns 15 to 18), the upper row is PIN 8 to 5 (columns 15 to 18)
- **Power supply**: V+ of the AD (red) to the top + rail, GND (black) to the top − rail. A red wire from the + rail to a15 (PIN 8).
  C6 sits between the column of PIN 8 (c15) and column 12 (c12), and column 12 goes to the − rail with a black wire. The top and bottom − rails are linked at column 30
- **RF (W2, yellow)**: insert it at a9 and go down to column 9 of the lower half with the yellow wire e9 to f9. C1 (i9 to i15) takes it to PIN 1
- **PIN 2**: C2 is inserted directly between j16 and the bottom − rail, which drops it to GND for AC only. **PIN 3** (GND) goes from j17 to the bottom − rail with a black wire
- **LO (W1, green)**: insert it at b21. C3 (a17 to a21) takes it to PIN 6 (top of column 17)
- **OUT_B (PIN 5)**: through C5 (d18 to d24) to column 24. Insert 1− of CH1 (blue) at a24
- **OUT_A (PIN 4)**: through C4 (h18 to h25) to column 25 of the lower half, then up to column 25 of the upper half with the orange wire f25 to e25.
  Insert 1+ of CH1 (orange) at a25, and insert 2+ of CH2 (purple) at column 27, branched off with the orange wire d25 to d27. 2− (black) goes to the top − rail
- CH1 (1+ and 1−) shows the differential output, CH2 (2+ and GND) the single-ended output

## Instrument settings

Use only the Analog Discovery. The frequencies are 2.5 MHz or less, so W1 and W2 can make the LO and RF, and Spectrum (FFT) can show the sum and difference.

| Item | Setting |
| --- | --- |
| Supplies | V+ = 5 V (V− not used) |
| Wavegen W1 (LO) | Sine, 1 MHz, amplitude 0.2 V, offset 0 V |
| Wavegen W2 (RF) | Sine, 1.1 MHz, amplitude 10 mV, offset 0 V |
| Scope | CH1 = 1+ on the far end of C4, 1− on the far end of C5 (differential). CH2 = 2+ on the far end of C4, 2− on GND. Both at a fine scale of 500 mV/div or less |
| Spectrum | start 0 Hz, stop 2.5 MHz, FFT 8192 points, Flat Top window, vertical axis dBm (50 Ω). Channel CH1 (then CH2) |

- The RF is kept small at 10 mV because the SA612 input starts to saturate at a few tens of mV (distortion increases the third-order products)
- The sampling rate is 2.5 MHz × 2.56 = 6.4 MHz and the resolution is 6.4 MHz ÷ 8192 ≈ 0.78 kHz. The lines at 100 kHz and 1.0 / 1.1 MHz are well separated

## Instrument screen

Calculated values. The conversion gain is taken as 17 dB (7.08 times, single-ended output, per sideband).
The IF at OUT_A is 10 mV × 7.08 = 70.8 mV<sub>p</sub>, and the differential output (CH1) is twice that, **142 mV = −7.0 dBm** (expressed as RMS).
The LO and RF leakage change with the build and the wiring, so the figure draws them at rough guide values (LO 2 mV, RF 1 mV).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/spectrum/12-balanced-mixer.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Differential output (CH1) — sum and difference only
device: ad3
sweep: 0-2.5MHz
samples: 8192
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 100kHz 141.6mV
  - sine 2.1MHz 141.6mV
  - sine 1.9MHz 37.9mV
  - sine 1MHz 2mV
  - sine 1.1MHz 1mV
markers: [100k, 1M, 1.1M, 2.1M]
```

</details>

- In Fig. 3, 100 kHz (difference, marker 1) and 2.1 MHz (sum, marker 4) stand at the same height. This is the evidence of multiplication
- 1.9 MHz is 3 × LO − RF (3 − 1.1 = 1.9 MHz). The switch driven by the LO is close to a square wave,
  so the RF is also multiplied by its third harmonic (1/3). About −18.4 dBm (11.7 dB below the IF). An ideal square wave would give 1/3 (−16.5 dBm), but the simple LTspice model gives about 1/4 of the IF. The figure uses the LTspice value
- 1 MHz (LO, marker 2) and 1.1 MHz (RF, marker 3) are **37–43 dB below** the IF (rough guide). The better the balance, the lower they are
- In a superheterodyne, an IF filter (a ceramic filter or an LC filter) follows this and passes only 100 kHz

## Values to check

Calculated values (the leakage is a rough guide).

| What to check | Expected value |
| --- | --- |
| IF frequencies | difference 100 kHz, sum 2.1 MHz (setting W2 to 1.12 MHz moves them to 120 kHz and 2.12 MHz) |
| 100 kHz and 2.1 MHz at the differential output (CH1) | both about −7.0 dBm (142 mV<sub>p</sub>. 14 times the 10 mV of the RF, +23 dB) |
| 1.9 MHz (3 × LO − RF) at the differential output (CH1) | about −18 dBm (about 1/4 of the IF. An ideal square wave gives 1/3, −16.5 dBm) |
| LO (1 MHz) and RF (1.1 MHz) at the differential output (CH1) | about −44 dBm and −50 dBm (rough guide). 37–43 dB below the IF (the simple model is symmetric and gives less than this) |
| 100 kHz at the single-ended output (CH2, OUT_A) | about −13.0 dBm (70.8 mV<sub>p</sub>). 6 dB below the differential output |
| LO (1 MHz) and twice the LO (2 MHz) at the single-ended output (CH2) | the in-phase swing stays on one side, so they should be larger than at the differential output (CH1) (check the size on the real part). Compare with CH1 to see the effect of the balance |
| Double the W2 amplitude (20 mV) | the IF rises 6 dB (proportional to the RF). The LO leakage does not change |
| Stop W1 | the IF disappears (nothing to multiply by). Only the RF leakage remains |
| Comparison: diode ring (passive) | each sideband is −3.9 dB of the RF (ideal, 2/π), −6 to −7 dB in real parts |
| Comparison: single diode (ideal switch) | the LO and RF pass at ½ (−6 dB), the IF is 1/π (−10 dB). The LO is larger than the IF |

## Verification with LTspice

The deck is `sim/12-balanced-mixer.cir`. It is a simple Gilbert cell made of an RF differential pair running on a 2.4 mA constant current (emitter resistors 40 Ω), 4 transistors in pairs switched by the LO,
and 2 loads of 1.5 kΩ. The transistors are the same substitute 2SC1815 model as in 9-25
(IS = 2 × 10<sup>−14</sup>, BF = 250, VAF = 100, RB = 30 Ω, CJE = 8 pF, CJC = 2 pF, TF = 2 ns).
The LO is 1 MHz, 0.2 V (peak value) and the RF is 1.1 MHz, 10 mV (peak value). 100 µs of a transient analysis (20 to 120 µs) was split into the components at each frequency and read.
The inside of the SA612 is not published, so the emitter resistors are an assumption made from a rough guide placed so that the conversion gain comes close to 17 dB, not a measured value.

<details><summary>Results table</summary>

| Item | Calculated value in the text | LTspice (peak value) | Verdict |
| --- | --- | --- | --- |
| 100 kHz at the single-ended output (A) | 70.8 mV | 72.9 mV (gain 7.3 times, 17.3 dB) | Agrees |
| 100 kHz and 2.1 MHz at the differential output (A − B) | 142 mV (−7.0 dBm) | 145.9 mV and 143.9 mV (−6.7 dBm) | Agrees |
| Phase of the IF in A and B | opposite | 180° | Agrees |
| 1.9 MHz (3 × LO − RF) at the differential output | about −16.5 dBm (1/3, ideal square wave) | 37.9 mV (−18.4 dBm, 11.7 dB below the IF) | Close (about 1/4 of the IF). Fig. 3 is drawn with the LTspice value |
| LO leakage (1 MHz) | differential about −44 dBm (rough guide) | single-ended 2.05 mV (−43.8 dBm), differential 0.00 mV | Close for the single-ended output. The model is perfectly symmetric, so the differential output is 0 |
| RF leakage (1.1 MHz) | differential about −50 dBm (rough guide) | single-ended 0.2 mV, differential 0.19 mV | Smaller than the rough guide (the model is symmetric and leaks little) |
| 2 MHz swing | in phase on A and B | 17.2 mV on each side (in phase), differential 0.00 mV. About 1/4 of the IF | Agrees (the "about 1/12 of the IF" of the old version came from a different model. With a gain of 17 dB it is about 1/4) |

</details>

The SA612 conversion gain of 17 dB and the 1.5 kΩ input and output are typical values in the datasheet, and the size of the leakage on a real part changes with the build, so they are out of scope for LTspice
(check them by measuring). The −3.9 dB of the diode ring and the −6 dB and −10 dB of the single diode are calculated values from the Fourier series of the switching function
(2/π ≈ −3.9 dB, 1/2 = −6.0 dB, 1/π = −9.9 dB), and no simulation was run.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | double-balanced mixer IC | SA612A (NE612A), DIP8 |
| C1, C2, C3 | ceramic capacitor (coupling and bypass) | 10 nF |
| C4, C5 | ceramic capacitor (blocks the output DC) | 100 nF |
| C6 | ceramic capacitor (supply bypass) | 100 nF |
| — | signal sources, instruments, power supply | Analog Discovery (W1 and W2, Scope, Spectrum, V+ 5 V) |

## Sources

Original work. The SA612A pin order (PIN 1 and 2 = RF input, 3 = GND, 4 and 5 = output, 6 and 7 = oscillator, 8 = VCC),
the supply voltage of 4.5 to 8 V, the input and output resistance of 1.5 kΩ, the conversion gain (typical 17 dB) and the external LO of 200 mVpp or more
are from the NXP SA612A datasheet and application note AN1983. The conversion loss of the diode ring (ideal 3.9 dB) is
a calculated value from the Fourier series of the switching function.

Reference: [Frequency mixer (Wikipedia)](https://en.wikipedia.org/wiki/Frequency_mixer), [ミキサ (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ミキサ)
