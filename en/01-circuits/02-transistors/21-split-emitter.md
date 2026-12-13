---
book: circuits
chapter: 2
id: 2-21
title: Splitting the Emitter Resistor — Setting Bias and Gain Separately
tier: 100
source: 自作
board: BB
ja: b4e5ea1b6fa48cff523135029c182cfd837362d6
---

# 2-21 Splitting the Emitter Resistor — Setting Bias and Gain Separately

The common-emitter amplifier of 2-3 had a gain of about 79 times with the emitter resistor `RE` fully bypassed by `CE`, and about 2.2 times with `CE` removed.
79 times is too large, so the input can only be a few mV, and 2.2 times is too small. This exercise **sets a gain in between by a ratio of resistors**.
The emitter resistor is split in two: `RE1` (100 Ω) is left unbypassed, and only `RE2` (910 Ω) is bypassed by `CE`.

- **DC** is set by `RE1 + RE2` = 1.01 kΩ. That is the same 1 kΩ as in 2-3, so the operating point (about 0.93 mA) does not change from 2-3
- **AC** sees only `RE1`. The gain is −RC / (RE1 + re), **the ratio of RC 2.2 kΩ to 128 Ω (RE1 plus re of about 28 Ω)**, about 17 times

In other words, the bias (DC) is set by `RE2` and the gain (AC) by `RE1`, **separately**. In home-built radio and in audio alike,
the emitter of a single-stage amplifier usually has this form. Setting the gain by a ratio of resistors gives the following three things.

1. **The gain can be read from a calculation**. `RC` and `RE1` are the values of the resistors you bought, and they do not move with the unit-to-unit spread of the transistor (hFE) or with temperature.
   The remaining re (= 26 mV / Ie) moves with temperature and current, but the larger `RE1` is compared with re, the less it matters
   (with `RE1` at 100 Ω, re is 20 %; at 220 Ω, 10 %. Sweeping hFE from 120 to 400 in LTspice moves the gain by only 1 %)
2. **Distortion goes down**. `RE1` works as negative feedback (the output current comes back to the input and reduces the base-emitter voltage),
   and the distortion compared at the same output amplitude is about a third of that with full bypass (rough guide 1 / (1 + gm × RE1) ≈ 1/4.6; 1/3 in LTspice)
3. **The input impedance goes up**. The resistance seen from the base is β (beta) × (re + RE1) ≈ 150 × 128 Ω ≈ 19 kΩ,
   4 to 5 times that with full bypass (β × re ≈ 4.2 kΩ). It does not load the previous stage (a microphone, for example)

In this exercise only the emitter of the same circuit as 2-3 is split, and we check with the oscilloscope that a 20 mVpp sine wave comes out about 17 times larger (340 mVpp) and inverted.
That it does not distort even at a 1 Vpp output can be seen by looking at the second harmonic on the spectrum of the Analog Discovery 3 (AD3).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/21-split-emitter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Emitter split into RE1 and RE2 (CE bypasses RE2 only)
parts:
  VCC: vcc 6,2 5V
  R1: resistor 6,2 6,5 20k
  R2: resistor 6,5 6,7 10k
  G2: ground 6,7
  RC: resistor 8,2 8,4 2.2k
  Q1: npn 8,5
  CIN: capacitor 6,5 4,5 1u
  W1: sine 2,5 2,7 l=$\mathrm{W1}$
  M2: voltmeter 4,5 4,7 l=$\mathrm{CH2}$
  G4: ground 4,7
  RE1: resistor 8,7 8,9 100
  RE2: resistor 8,9 8,11 910
  G3: ground 8,11
  CE: ecap 10,9 10,11 100u
  COUT: capacitor 9,4 11,4 1u
  OUT: port 11,4
  M1: voltmeter 12,4 12,6 l=$\mathrm{CH1}$
  G5: ground 12,6
wires:
  - 6,2 -- 8,2
  - 2,5 -- 4,5
  - 2,7 -- 4,7
  - 11,4 -- 12,4
  - 6,5 -- Q1.B
  - 8,4 -- Q1.C
  - 8,4 -- 9,4
  - Q1.E -- 8,7
  - 8,9 -- 10,9
  - 8,11 -- 10,11
style:
  grid: on
  pitch: 1.2
```

</details>

Fig. 1 is the same circuit as Fig. 1 of 2-3, with the 1 kΩ in the emitter split into `RE1` (100 Ω) and `RE2` (910 Ω), and `CE` placed in parallel
with `RE2` only. The power supply is V+ of the Analog Discovery (5 V), the input goes from W1 to `CIN`, CH2 reads the input and CH1 the output.

- DC: the divider `R1`/`R2` puts the base at about 1.63 V and the emitter at about 0.93 V. Ie = 0.93 V / 1.01 kΩ ≈ **0.92 mA**,
  and the collector is at 5 − 0.92 mA × 2.2 kΩ ≈ **3.0 V** (the same as 2-3. `CE` does not pass DC, so DC sees `RE1 + RE2`)
- AC: `CE` (100 µF) is 1.6 Ω at 1 kHz, so `RE2` is as good as absent. From the emitter to GND there is `RE1` in series with
  the transistor's internal re = 26 mV / 0.92 mA ≈ **28 Ω**
- Voltage gain: Av = −RC / (RE1 + re) = −2200 / 128 ≈ **−17 times** (inverting). Input 20 mVpp → output about 340 mVpp
- With `RE1` at 0 (full bypass, 2-3) it is −2200 / 28 ≈ −79 times, and with `CE` removed (`RE1 + RE2` remains) −2200 / 1038 ≈ −2.1 times.
  **The value of `RE1` can put it anywhere in between**
- The size of re comes from the slope of the relation between the base-emitter voltage and the current (the exponential curve seen in 2-2),
  and it is proportional to absolute temperature (+10 % from 27 °C to 57 °C). With full bypass the gain moves by the full 10 %,
  but in this circuit only 28 Ω of the 128 Ω moves, so it is about 2 % (estimate)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/21-split-emitter.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Emitter split into RE1, RE2 (CH1 from lower block)
# 5V from V+ of the AD to the top + rail, top − rail = GND. The bottom − rail is joined to the top − rail and used as the GND of CH1
board: half
parts:
  R1: resistor b3 b9 20k
  R2: resistor c9 c13 10k
  RC: resistor b15 b20 2.2k
  Q1: transistor e19(B) e20(C) e21(E) 2SC1815 cap=below
  CIN: capacitor/film d5 d9 1uF
  RE1: resistor b21 b24 100
  RE2: resistor a24 -t24 910 cap=left
  CE: capacitor/electrolytic c24(+) c27(-) 100uF v=16V
  COUT: capacitor/film g20 g27 1uF
  AD:
    type: device
    at: top
    label: Analog Discovery (Supplies, W1, CH2)
    pins: [V+, GND, 2+, W1, 2-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery (CH1)
    pins: [1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.2+ -- a4 blue
  - e4 -- e5 blue
  - AD.W1 -- a5 yellow
  - AD.2- -- -t7 black
  - +t3 -- a3 red
  - a13 -- -t13 black
  - e9 -- d19 orange [v10]
  - +t15 -- a15 red
  - a27 -- -t27 black
  - c20 -- f20 orange
  - AD1.1+ -- j27 orange
  - AD1.1- -- -b28 black
  - -t30 -- -b30 black
```

</details>

Fig. 2 has the same layout as Fig. 2 of 2-3, with changes from the emitter (column 21) onward and in how the output is taken. The 5 V comes from V+ of the Analog Discovery (red) to the top + rail
(set V+ to 5 V in the Supplies tool of WaveForms).

- **Emitter (column 21)**: in 2-3 `RE` stood vertically to the − rail, but here `RE1` lies horizontally (`b21`–`b24`) and crosses to column 24
- **Column 24 is where the emitter resistor splits**: `RE2` stands vertically to the − rail, and the + side of `CE` goes into the same column. The − side of `CE` (column 27) goes to the − rail
- **The output is taken from the lower block**: columns 21–27 of the upper block are used by the emitter parts, so an orange wire carries the collector (column 20) to
  column 20 of the lower block, and `COUT` (`g20`–`g27`) sits below. The 1+ of CH1 is at `j27` and the 1− on the bottom − rail.
  **Join the bottom − rail to the top − rail with a black wire (column 30)** (the top and bottom rails are separate)
- Everything else (base column 9, input column 5) is as in 2-3

**If you have the breadboard built for 2-3**, just pull out `RE` (1 kΩ), insert `RE1` and `RE2`, move `CE` to column 24 and move `COUT` to the lower block, and you have this exercise.

## Viewing on the oscilloscope

Set W1 to a 1 kHz, 20 mVpp sine wave. Show CH2 (input) at 5 mV/div and CH1 (output) at 50 mV/div side by side (the scales differ by 10 times).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/21-split-emitter.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input (CH2), output (CH1) about 17 times, inverted
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: sine 1kHz 340mVpp phase -180deg, range: 50mV/div}
ch2: {wave: sine 1kHz 20mVpp, range: 5mV/div}
measure: [vpp, freq, phase]
```

</details>

CH1 in Fig. 3 is about 340 mVpp, about 17 times CH2 (20 mVpp). Where CH2 has a peak, CH1 has a trough (phase 180°).
Even with twice the input of 2-3 (10 mVpp → 790 mVpp), the output is less than half, because the gain is held down by the ratio of resistors.

**Comparing distortion**: raise W1 to 59 mVpp and the output becomes about 1 Vpp. Looking at CH1 in the Spectrum tool of WaveForms,
a 2 kHz second harmonic appears beside the 1 kHz fundamental. In this circuit its height is about −36 dB relative to the fundamental (distortion factor 1.7 %).
Getting the same 1 Vpp (input 12.7 mVpp) from the fully bypassed circuit of 2-3 gives about −25 dB (5.3 %), which shows that the negative feedback of `RE1` cuts the distortion to a third
(both are LTspice calculated values; see "Verification with LTspice" below).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 20 kΩ |
| R2 | Resistor (1/4 W) | 10 kΩ |
| RC | Resistor (1/4 W) | 2.2 kΩ |
| RE1 | Resistor (1/4 W) | 100 Ω (not bypassed; sets the gain) |
| RE2 | Resistor (1/4 W) | 910 Ω (bypassed by CE; sets the DC operating point) |
| CIN, COUT | Film capacitor | 1 µF |
| CE | Electrolytic capacitor | 100 µF |
| Q1 | NPN transistor | 2SC1815 |
| — | Power supply | V+ of the Analog Discovery (5 V) |

## Values to check

Measure the DC voltages with W1 stopped, on the DC voltage range of a multimeter, against GND.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Base voltage | about 1.6 to 1.7 V | as the divider calculation says (the same as 2-3) |
| Emitter voltage (top of RE1) | about 0.93 V | 0.6 to 0.7 V below the base. DC is set by RE1 + RE2, the same as 2-3 |
| Voltage across RE1 | about 0.09 V | 0.92 mA × 100 Ω. The DC through RE1 |
| Collector voltage | about 3.0 V | the operating point is the same as 2-3 |
| Output (CH1) with a 20 mVpp (1 kHz) input | about 340 mVpp, opposite in phase to the input | gain about 17 times = −RC / (RE1 + re) |
| Output with a 59 mVpp input | about 1 Vpp, second harmonic about −36 dB relative to the fundamental | distortion factor about 1.7 %. A third of the 1 Vpp with full bypass (about 5.3 %) |

## Verification with LTspice

The AC gain of Fig. 1 was read with `sim/21-split-emitter.cir`, the operating point with `sim/21-split-emitter-op.cir`,
and the distortion factor at a 1 Vpp output with `sim/21-split-emitter-thd.cir`. Q1 is the same 2SC1815 substitute model as in 2-3
(an assumption made from the rough guides of hFE 250 and f<sub>T</sub> around 45 MHz, not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Base voltage | about 1.63 V | 1.64 V | Match |
| Emitter voltage | about 0.93 V | 1.00 V | Close (the model's V<sub>BE</sub> is 0.64 V; the text estimated with 0.7 V. The same offset as 2-3) |
| Collector voltage | about 3.0 V | 2.83 V | Close (I<sub>C</sub> is a little high at 0.99 mA) |
| Voltage gain (1 kHz) | about −17 times | 17.0 times (24.6 dB), phase 177.6° | Match |
| Gain with hFE at 120, 250 and 400 | does not move | 16.9 to 17.1 times (1.6 % difference) | Match (the gain is set by the ratio of resistors) |
| Distortion factor (output 1 Vpp, RE1 100 Ω) | about 1.7 % | 1.74 % | The value in the text is the LTspice reading (table below) |

The distortion factor was read by taking an FFT of the last 8 cycles of the `.tran` (52 to 60 ms) and comparing the 2nd to 5th harmonics with the 1 kHz fundamental.

| Circuit | Input | Output | Distortion factor (THD) | Second harmonic |
| --- | --- | --- | --- | --- |
| This exercise (RE1 100 Ω, RE2 910 Ω) | 59 mVpp | 0.98 Vpp | 1.74 % | −36.4 dB (3rd −41.3 dB) |
| Full bypass of 2-3 (RE 1 kΩ, fully bypassed by CE) | 12.7 mVpp | 0.97 Vpp | 5.33 % | −25.5 dB (3rd −46.1 dB) |

</details>

The negative feedback of `RE1` cut the distortion to a third (5.33 % / 1.74 % ≈ 3.1). It is smaller than the rough-guide factor 1 + gm × RE1 = 1 + 100 / 28 ≈ 4.6 because
the model's base resistance (r<sub>bb′</sub> 50 Ω) and the signal source sit in series and weaken the feedback a little.

## Sources

Original work. The circuit of 2-3 with only the emitter split.

See also: [Common-emitter circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/エミッタ接地回路), [Common emitter (Wikipedia)](https://en.wikipedia.org/wiki/Common_emitter) (section on emitter degeneration)
