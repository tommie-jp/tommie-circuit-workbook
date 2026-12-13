---
book: circuits
chapter: 9
id: 9-29
title: Measuring AM Modulation — the Audio Path and the Sidebands on a Spectrum Analyzer
tier: 100
source: 自作
board: BB
ja: 0837b346e179f59bbd81a09e284f0501d0690a2b
---

# 9-29 Measuring AM Modulation — the Audio Path and the Sidebands on a Spectrum Analyzer

An exercise that measures the AM modulator built in 9-7 (audio mixed into the supply of a 555) as it is.
Look on the oscilloscope at the voltage divider the audio goes through on its way from the signal generator to PIN 8, and look at the modulated carrier on a spectrum analyzer
as lines in frequency. The audio of Fig. 2 becomes, on the frequency axis, 2 sidebands on either side of the carrier.

No schematic and no Analog Discovery 3 figure are included (this exercise uses the same board and signal generator as 9-7 and adds only the way to measure. The circuit is Fig. 1 of 9-7).

> [!WARNING]
> As in 9-7, keep the output within the range of a **very-low-power radio station under the Japanese Radio Act** (322 MHz or below, field strength 500 µV/m or less at a distance of 3 m,
> Article 6 of the Enforcement Regulations for the Radio Act). **Do not extend the wire loop or amplify after it**.

## The audio path

- **Assumed audio source (V1)**: the function generator of 0-6 set to **a 1 kHz sine wave,
  amplitude 0.5 V** (the value shown on the generator). 1 kHz is the standard test tone,
  is within the audio band an AM radio passes (up to a few kHz), and lets a spectrum analyzer show the sidebands (the lines on either side of the carrier, seen in 9-4) apart from
  the carrier (center 686 kHz, span 10 kHz). If you want to feed in voice or music,
  the earphone output of a smartphone or the output of a microphone amplifier also works (with the load condition of the next item)
- **Impedance of the audio source**: many function generators have a 50 Ω resistor
  at their output (as in 9-1). The calculation uses that **50 Ω**; with a generator whose output resistance is almost 0 Ω
  (such as W1 of the Analog Discovery), the swing at PIN 8 comes out about 15 % larger.
  The load seen from V1 is Cmod (about 159 Ω at 1 kHz) in series with Rmod (220 Ω; VCC is the same as
  GND for AC), **about 270 Ω at 1 kHz** (ignoring the current the 555 itself draws). The swing reaching PIN 8 is 220/√((50+220)² + 159²) ≈ **0.70 times** V1 (0.5 V → about 0.35 V).
  About 270 Ω is heavy for a line output that assumes a load of 10 kΩ or more, but the earphone output of a smartphone that can
  drive 32 Ω earphones (its amplitude is about 1 V at most, so the modulation depth goes up to about 20 %), or
  the output of an op-amp microphone amplifier (even an LM358 can supply about 10 mA), can drive up to an amplitude of about 2 V
- **The divider changes with the audio frequency**: Cmod and (50 + 220) Ω form a high-pass whose −3 dB point is
  about 590 Hz (1/(2π (π is pi)×270 Ω×1 µF)). What is 0.70 times at 1 kHz becomes 0.37 times at 300 Hz and
  0.14 times at 100 Hz, so a voice sounds like a telephone with thin bass. To pass
  lower sounds, make Cmod 10 µF (electrolytic). The −3 dB point drops to about 59 Hz and the divider at 1 kHz rises to
  0.81 times, so read the PIN 8 swing in the tables below as 1.16 times larger

## Wiring diagram

Add Rsa and Csa, which reduce the input to the spectrum analyzer, to the board of Fig. 2 of 9-7. They are not needed when looking only with the oscilloscope.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/29-am-modulation-measure.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 1 Spectrum analyzer via 10 kΩ and 0.01 µF
board: half
parts:
  GEN:
    type: device
    at: top
    label: Signal generator 1kHz 0.5V
    pins: [GND, OUT]
  PS:
    type: device
    at: top
    label: Power supply 5V
    pins: [+5V, GND]
  SA:
    type: device
    at: bottom
    label: Spectrum analyzer (tinySA)
    pins: [IN, GND]
  ANT:
    type: device
    at: bottom
    label: Wire loop
    pins: ["1"]
  U555: dip8 @ e20 TLC555
  Rmod: resistor b16 b12 220
  Cmod: capacitor/ceramic d10 d16 1u
  R1: resistor c16 c21 1k
  R2: resistor a21 a25 10k
  C1: capacitor/ceramic d25 d29 100p
  Cant: capacitor/ceramic i22 i27 100p
  Rsa: resistor i19 i14 10k
  Csa: capacitor/ceramic f14 f10 0.01u
wires:
  - GEN.OUT -- a10 green
  - GEN.GND -- -t8 black
  - PS.+5V -- +t3 red
  - PS.GND -- -t4 black
  - +t12 -- a12 red
  - a20 -- a16 orange
  - e16 -- f16 orange
  - g23 -- g16 orange
  - c22 -- c25 blue
  - e25 -- f25 blue
  - h21 -- h25 blue
  - a29 -- -t29 black
  - h20 -- h13 black
  - j13 -- -b13 black
  - ANT.1 -- j27 yellow
  - -t30 -- -b30 black
  - j22 -- j19 purple
  - SA.IN -- h10 purple
  - SA.GND -- -b12 black
notes:
  - circle j22
  - circle h10
  - circle -b12
```

</details>

- What is added to Fig. 2 of 9-7 is Rsa (i14 to i19), Csa (f10 to f14), the purple wire (j19 to j22) and the 2 wires of the spectrum analyzer. The red circles are the holes where wires connect
  (the PIN 3 pickup j22, the input h10, and the − rail for GND). Rsa (10 kΩ) and Csa (0.01 µF) make the square wave of PIN 3 small and block the DC before passing it to the input.
  **Do not connect PIN 3 directly to the input**
- Feed 5 V into the top red rail (V+ of the AD3 Supplies is fine, as in 9-7). It reaches the supply of the 555 (PIN 8) through Rmod (220 Ω)
- Remove the oscilloscope probe (Fig. 3 of 9-7) before connecting. Both use j22 of PIN 3

## Parts

Add the following 2 parts to the parts of 9-7.

| Symbol | Part | Value |
| --- | --- | --- |
| Rsa | Resistor (reduces the input to the spectrum analyzer. Only when measuring) | 10 kΩ |
| Csa | Ceramic capacitor (blocks DC at the spectrum analyzer input. Only when measuring) | 0.01 µF |

## Instrument settings

Examine it with an oscilloscope (2 channels) and a spectrum analyzer (such as the tinySA).
Take the ground of both from the − rail. The oscilloscope is connected as in Fig. 3 of 9-7, with the probes moved to the holes below.

| Item | Setting |
| --- | --- |
| Audio (generator terminal) | Free hole in column 10 on the generator side of Cmod (c10). DC coupling |
| PIN 8 (supply of the 555) | Free hole in column 16 (j16). AC coupling to see only the audio wobble |
| Looking at the audio (Fig. 2) | CH1 audio, CH2 PIN 8. Both 200 mV/div, 200 µs/div, trigger on the rising edge of CH1 |
| Connecting the spectrum analyzer | From the free hole of PIN 3 (j22) through **10 kΩ (Rsa) and 0.01 µF (Csa) in series** to the input (50 Ω) (Fig. 1. j22 → the wire to j19 → Rsa → Csa → h10). What reaches the input is about −27 dBm for the carrier (calculated value), well within the input limit. **Do not connect PIN 3 directly to the input** (a 4–5 V square wave exceeds the input limit) |
| Spectrum analyzer sweep | For the unmodulated harmonics: start 100 kHz, stop 4 MHz. For the sidebands: center 686 kHz, span 10 kHz, RBW 300 Hz or less (the tinySA Ultra goes down to 200 Hz) |

- With a spectrum analyzer whose RBW cannot be made well below 1 kHz, set V1 to 10 kHz:
  the sidebands sit 10 kHz from the carrier and are easier to tell apart (the Cmod divider eases, so the PIN 8 swing
  rises to 0.5 V × 0.81 ≈ 0.41 V)

## Values to check

Calculated values. VCC = 5 V, V1 is a generator with a 50 Ω output, and the DC at PIN 8 is about 4.4 V (the schematic item of 9-7).

### Viewing on the oscilloscope

Set V1 to 1 kHz, 0.5 V, and look at the audio on its way to PIN 8.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/29-am-modulation-measure.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 Audio path, generator (CH1), PIN 8 (CH2, AC)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.43V, range: 200mV/div}
ch2: {wave: sine 1kHz 0.35V phase 36deg, range: 200mV/div}
measure: [vpp, freq, phase]
```

</details>

- The generator terminal (CH1) is not 0.5 V but **about 0.43 V** (0.86 Vpp). Because current flows into the load (about 270 Ω),
  some is dropped across the 50 Ω inside the generator
- PIN 8 (CH2) is 0.81 times the terminal (0.35 V), and **leads in phase by 36°**. It is the divider of Cmod (159 Ω) and Rmod (220 Ω),
  and the current through a capacitor leads the voltage (tan⁻¹(159/220) ≈ 36°)
- On real hardware, CH2 carries a thick fine wobble at 686 kHz (about 0.2 V) (table below). The figure shows only the audio component

| What to check | Expected value |
| --- | --- |
| Generator terminal with V1 at 1 kHz, 0.5 V | 1 kHz sine wave, amplitude about 0.43 V (dropped across the 50 Ω of the generator. Fig. 2) |
| PIN 8 (CH2) with V1 at 1 kHz, 0.5 V | 1 kHz sine wave, amplitude about 0.35 V (0.5 V × 0.70. The divider of the 159 Ω of Cmod and the 50 Ω of the generator + 220 Ω of Rmod). Leads the terminal in phase by 36° (Fig. 2). On top of it rides a fine wobble at 686 kHz of about 0.2 V (because the ripple of about 4.4 mA through R1 is dropped through Cmod across the 50 Ω of the generator. With a 0 Ω output generator it hardly appears) |

### Viewing on the spectrum analyzer

The levels are values at the input (50 Ω) when picked off through 10 kΩ + 0.01 µF.
What reaches the input is about 1/200 (50 Ω ÷ 10 kΩ) of the square wave of PIN 3 (±2.2 V), a square wave with a peak of about 10.9 mV.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/spectrum/29-am-modulation-measure-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Unmodulated harmonics (100 kHz to 4 MHz)
device: tinysa-ultra
unit: dBm
sweep: 100k-4M 450
rbw: 10kHz
ref: -20dBm
signal: square 686kHz 10.9mV duty 52%
markers: [686k, 1372k, 2058k, 3430k]
```

</details>

- The markers are 1 = fundamental (686 kHz), 2 = 2nd, 3 = 3rd, 4 = 5th (3430 kHz). None is placed on the 4th (2744 kHz)
- Because it is a square wave, the odd harmonics (3rd, 5th) are large and fall off as 1/n. Because the duty is slightly off
  50 %, the even harmonics (2nd 1372 kHz, 4th 2744 kHz) also appear, small
- The 2nd (1372 kHz) is inside the AM broadcast band. A radio also picks it up weakly

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/spectrum/29-am-modulation-measure-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 Sidebands, 1 kHz 0.5 V mod (686 kHz, 10 kHz span)
device: tinysa-ultra
unit: dBm
center: 686kHz
span: 10kHz
rbw: 200Hz
points: 450
ref: -20dBm
signal:
  - sine 686kHz -27.1dBm
  - sine 685kHz -55.1dBm
  - sine 687kHz -55.1dBm
markers: [peak, 685k, 687k]
```

</details>

- Sidebands stand at ±1 kHz (the audio frequency) on either side of the carrier. The size of a sideband is m/2 = 0.04 times the carrier (−28 dB)
- The audio seen in Fig. 2 becomes these 2 sidebands on the frequency axis. Changing the audio frequency changes the spacing of the sidebands,
  and changing the amplitude changes their height

| What to check | Expected value |
| --- | --- |
| Unmodulated carrier | A line at 686 kHz, about −27 dBm |
| Unmodulated harmonics (100 kHz to 4 MHz) | The 3rd (2058 kHz) about −10 dB below the carrier, the 5th (3430 kHz) about −14 dB. The duty is close to 50 %, so the even harmonics (2nd at 1372 kHz, 4th at 2744 kHz) are small, about −24 dB (Fig. 3) |
| Frequency of the 2nd harmonic | 1372 kHz is inside the AM broadcast band. Tuning a radio to around 1372 kHz, it is heard weakly |
| V1 at 1 kHz, 0.5 V (span 10 kHz) | Sidebands at 685 kHz and 687 kHz, about −55 dBm. About −28 dB below the carrier (sideband size m/2 = 0.04. Fig. 4) |
| Double the amplitude of V1 | The sidebands rise by about 6 dB. The size of the carrier does not change |

## Verification with LTspice

`sim/07-am-modulation.cir` (AC analysis) was run on the audio path (output 50 Ω of V1 → Cmod 1 µF → PIN 8, pulled up to VCC by Rmod 220 Ω; VCC is GND for AC).
The consumption of the 555 itself was modeled as a 1.9 kΩ resistor, 4.5 V divided by the DC of about 2.4 mA (an assumption, not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Generator terminal (1 kHz, V1 = 0.5 V) | About 0.43 V | 0.433 V | Agrees |
| PIN 8 swing (1 kHz) | 0.35 V (0.5 V × 0.70), 0.81 times the terminal | 0.351 V (0.335 V with the consumption of the 555 included) | Agrees |
| PIN 8 phase (relative to the terminal) | Leads by 36° | Leads V1 by 30.5°; relative to the terminal (after the drop across 50 Ω from V1), tan⁻¹(159/220) = 36° | Agrees |
| −3 dB frequency | About 590 Hz | 603 Hz (grid in 2 % steps) | Agrees |
| Divider at 300 Hz and 100 Hz | 0.37 times and 0.14 times (0.70 times at 1 kHz) | 0.37 times and 0.14 times (ratio to 0.5 V) | Agrees |

</details>

The spectrum analyzer values were checked with a Fourier series in python: a square wave with H = 4.4 V and duty 52 %, received at 50 Ω through 10 kΩ + 0.01 µF, gives the fundamental at −27.1 dBm,
the 2nd at −24.0 dB, the 3rd at −9.7 dB and the 5th at −14.4 dB (relative to the fundamental). The sidebands are m/2 = 0.04 times (−28 dB). All agree with the values in the text. Verdict: agrees (the text is not changed).

## Sources

Original work. The technical standard for very-low-power radio stations under the Radio Act is from Article 6 of the Enforcement Regulations for the Radio Act, Ministry of Internal Affairs and Communications.
The 50 Ω output resistance of the function generator is the same assumption as in 9-1, and the output impedance (0 Ω) of the Wavegen of the Analog Discovery 3
is from the Digilent specification.
Reference: [TLC555 datasheet (Texas Instruments, SLFS043K)](https://www.ti.com/lit/ds/symlink/tlc555.pdf)
