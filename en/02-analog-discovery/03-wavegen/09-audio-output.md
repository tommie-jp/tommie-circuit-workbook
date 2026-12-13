---
book: analog-discovery
chapter: 3
id: 3-9
title: Making sound (audio output)
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: c419856eb6138f1ad14f81a25ce6b69ddc92a29c
---

# 3-9 Making sound (audio output)

W1 can put out waveforms in the audible range (20 Hz–20 kHz) as they are, so connecting a small speaker
makes sound. The AD3 W1 is close to an ideal voltage source (3-5). Connected directly to an 8 Ω speaker, it would exceed
the current it can deliver without distortion (30 mA), so put a **current-limiting resistor** in series.
This is the simplest "make a sound" experiment, without an amplifier (such as the LM386 of Chapter 9).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/09-audio-output.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Driving a speaker through a current-limiting resistor
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  R1: resistor 5,1 7,1 150
  SPK: speaker 7,1 9,1
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 9,3
  - 9,1 -- 9,3
```

</details>

Put R1 and the speaker in series and connect them to W1 and GND.
CH1 reads the W1 output (across R1 + the speaker) as it is.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/09-audio-output.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 R1 and the speaker in series with W1
board: half
parts:
  R1: resistor c6 c10 150
  SPK: speaker d10 d14
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a6 yellow [h20, v106]
  - AD.1+ -- b6 orange [h-10, v126]
  - a14 -- -t14 black
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 → R1 (150 Ω) → speaker → GND, in series in that order. CH1 (1+, 1−) reads between the W1 output and GND.
Insert a small speaker with wires attached. If its wires are too thick to insert, connect it to the end of R1 and GND with alligator clips. The power supply (Supplies) is not used: the W1 output alone drives the speaker.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **440 Hz** (the note A, A4), Amplitude 1 V, Offset 0 V |
| Scope | CH1: DC coupled, Range 500 mV/div, Time/div 500 µs/div (one period of 440 Hz fits on the screen) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/09-audio-output.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 One period of 440 Hz is 2.273 ms
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 440Hz 1V, range: 500mV/div}
cursors: [0, 2.273ms]
measure: [vpp, freq, period]
```

</details>

## Values to check

Calculated values. The speaker is 8 Ω and R1 = 150 Ω (158 Ω in total).

| Measure | Expected value (calculated) | What it shows |
| --- | --- | --- |
| Peak current | 6.33 mA (= 1 V ÷ 158 Ω) | below the 30 mA the AD3 can deliver without distortion, so safe (about 1/5) |
| RMS current | 4.48 mA (= 6.33 mA ÷ √2) | the RMS current |
| Power in the speaker | about 160 µW (= RMS current² × 8 Ω) | most of the voltage drops across R1, so the sound is very quiet (this is not an amplifier) |

Examples of the periods of musical notes (change the Sine Frequency to these values):

| Note | Frequency | Period |
| --- | --- | --- |
| A3 | 220 Hz | 4.545 ms |
| A4 | 440 Hz | 2.273 ms |
| A5 | 880 Hz | 1.136 ms |

What this shows:

- **Without R1 nothing breaks, but it is out of specification.** Connected directly to 8 Ω, an Amplitude of 1 V
  asks for 125 mA: about 4 times the 30 mA it can deliver without distortion, and more than 3 times the 40 mA
  hardware cutoff (the waveform is flattened or cut off, the same thing as in 3-5)
- 160 µW is just audible in a quiet room and does not make a loud sound.
  **To make it louder, do not remove R1: put an amplifier such as the LM386 of Chapter 9 (9-14)
  in between.** That is the proper way to raise the volume while keeping the current limited
- With the 3-2 Sweep at Start 20 Hz and Stop 20 kHz, you can hear the audible range from top to bottom
  through the speaker (neither the low end nor the high end comes out cleanly from this small speaker,
  because of the frequency response of the speaker itself)

## Verification with LTspice (not applicable)

Checked with the arithmetic of the series resistor and the speaker. Total 150 + 8 = 158 Ω, peak current 1 V / 158 Ω = 6.33 mA, RMS 6.33 / √2 = 4.48 mA, power in the speaker (4.48 mA)² × 8 Ω = 160 µW. Without R1, 1 V / 8 Ω = 125 mA is 4.2 times 30 mA. The periods are 1 / 440 = 2.273 ms, 1 / 220 = 4.545 ms, 1 / 880 = 1.136 ms. These agree with the values in the text.

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section). The W1 output impedance (0 Ω) and the current it can deliver without distortion (30 mA) are from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Wavegen section), the values checked in 3-5.
