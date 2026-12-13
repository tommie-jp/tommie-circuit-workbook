---
book: analog-discovery
chapter: 3
id: 3-1
title: Sine, square, triangle, sawtooth, DC, amplitude and offset
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 692c4baf683bd169dfc32269d25b83c212a505fe
---

# 3-1 Sine, square, triangle, sawtooth, DC, amplitude and offset

Put out the five basic waveforms from W1 of **Wavegen** (the waveform generator) one after another — Sine, Square, Triangle,
Ramp Up (sawtooth) and DC — and read them on Scope. **Amplitude is the one-sided swing from the offset
(0-peak)**, not the Vpp you read on the screen. Mix the two up and the amplitudes in the FFT and network analyzer
chapters later on stop agreeing with the calculation.

## Schematic

A **loopback**: W1 goes straight to 1+. No parts go on the breadboard (wiring in Fig. 2).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/01-basic-waveforms.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback (W1 straight to 1+)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

- V1 stands for W1, which switches between waveforms (the figure uses the sine symbol, but in practice you choose
  Sine / Square / Triangle / Ramp Up / DC on the Wavegen screen)
- 1− goes to GND, and the GND of W1 (black) goes to the same GND. **Without a common GND the
  reading floats** (the topic of 0-1)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/01-basic-waveforms.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 straight to 1+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ just plug into column 5 and connect inside the column. GND and 1− share the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Frequency 1 kHz, **Amplitude 2 V**, **Offset 0.5 V**. Switch Function in the order Sine → Square → Triangle → Ramp Up → DC |
| Scope | CH1: DC coupling, Range 1 V/div. Show Maximum, Minimum, Average and RMS in Measure |

**Amplitude 2 V** means "±2 V from the offset". Together with Offset 0.5 V,
every waveform swings **between +2.5 V and −1.5 V** (Vpp = 2 × Amplitude = 4 V).
Only DC ignores Amplitude: the Offset value itself is the output.

Read Sine and Ramp Up with the same settings: the shapes differ, but the maximum, minimum and average land in the same places.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/01-basic-waveforms-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Sine, +2.5 V to −1.5 V, mean is Offset 0.5 V
time: 200us/div
trigger: ch1 rising 0.5V
ch1: {wave: sine 1kHz 2V offset 0.5V, range: 1V/div}
measure: [vmax, vmin, vpp, avg]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/01-basic-waveforms-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Ramp Up has the same max, min and mean as Sine
time: 200us/div
trigger: ch1 rising 0.5V
ch1: {wave: sawtooth 1kHz 2V offset 0.5V, range: 1V/div}
measure: [vmax, vmin, vpp, avg]
```

</details>

## Values to check

Calculated values. The RMS column is the RMS value of the AC component only (with Average taken away).

| Waveform | Maximum | Minimum | Vpp | Average | RMS (AC component) |
| --- | --- | --- | --- | --- | --- |
| Sine | 2.5 V | −1.5 V | 4.0 V | 0.5 V | 1.414 V (= 2/√2) |
| Square (50%) | 2.5 V | −1.5 V | 4.0 V | 0.5 V | 2.000 V (= 2) |
| Triangle | 2.5 V | −1.5 V | 4.0 V | 0.5 V | 1.155 V (= 2/√3) |
| Ramp Up (sawtooth) | 2.5 V | −1.5 V | 4.0 V | 0.5 V | 1.155 V (= 2/√3) |
| DC | 0.5 V | 0.5 V | 0 V | 0.5 V | 0 V |

What it shows:

- **The maximum, minimum and Vpp are the same for every waveform** (Amplitude and Offset alone decide them).
  What differs is the **shape** of the waveform, and that changes the RMS (the RMS value, the quantity that sets power)
- Square has the largest RMS (it always sits at full swing), Sine is next, and Triangle and Ramp Up are the smallest.
  Triangle and Ramp Up have the same RMS (both swing in straight lines and spend the same share of time at each voltage)
- **Average equals Offset for every waveform**. Every waveform has equal areas above and below Offset, so
  the DC component is set by Offset alone

## Verification with LTspice (not applicable)

Checked by arithmetic on the waveform statistics. With amplitude 2 V and offset 0.5 V: maximum 2.5 V, minimum −1.5 V, Vpp 4.0 V, average 0.5 V. The RMS of the AC component is 2 / √2 = 1.414 V for the sine wave, 2 V for the square wave and 2 / √3 = 1.155 V for the triangle and sawtooth waves. These agree with the table in the text.

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section).
