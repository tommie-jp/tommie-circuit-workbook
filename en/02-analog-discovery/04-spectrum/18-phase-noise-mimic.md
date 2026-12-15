---
book: analog-discovery
chapter: 4
id: 4-18
title: Imitating Phase Noise (Spreading Skirts)
tier: 200
source: 自作 (回路は回路の教科書 3-13 と同じ)
board: BB
ja: be1915ea83a68990431332467cb494382b36867b
---

# 4-18 Imitating Phase Noise (Spreading Skirts)

Seen in a spectrum, the line of a real oscillator circuit is not a single needle: a **skirt** spreads out at its base. This is because the frequency wanders slightly (the phase jitters),
and this skirt is called **phase noise**. The wander is small, and seeing it directly with the Spectrum of the AD3 is hard. So **deliberately shake** pin 5 (CONT) of the 555 VCO of 3-13 of the circuits book
with W1 and see what a frequency wander becomes in the spectrum.

1. Set W1 to DC 3.0 V: a thin line stands at 826 Hz (Fig. 4)
2. Add a 20 Hz sine of amplitude 20 mV to W1: sidebands stand ±20 Hz on both sides of the line (Fig. 5). This is frequency modulation (FM)
3. Set W1 to Noise: wobbles of many frequencies overlap, and the sidebands join into a **skirt**. This is the imitation of phase noise

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/18-phase-noise-mimic.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 555 VCO (W1 drives pin 5 CONT, values of 3-13)
parts:
  VCC: vcc 4,1 5V
  Ra: resistor 4,2 4,4.5 10k
  Rb: resistor 4,4.5 4,6.5 10k
  C1: capacitor 5,6.5 5,9 68n
  G1: ground 5,9
  U1: ic 7,5 NE555
  G3: ground 7,9
  W1: vsource 9,7 9,9 l=$\mathrm{W1}$
  G4: ground 9,9
  M1: voltmeter 11,6 11,8 l=$\mathrm{CH1}$
  G5: ground 11,8
wires:
  - 4,1 -- 4,2
  - 4,1 -- 7,1
  - 7,1 -- 7.5,1
  - U1.8 |- 7,1
  - U1.4 |- 7.5,1
  - U1.7 -| 4,4.5
  - U1.6 -| 5,5
  - U1.2 -| 5,5.5
  - 5,5 -- 5,6.5
  - 4,6.5 -- 5,6.5
  - U1.1 |- 7,9
  - U1.5 |- 7.5,7
  - 7.5,7 -- 9,7
  - U1.3 -| 11,5
  - 11,5 -- 11,6
```

</details>

The same values as 3-13 (Ra and Rb 10 kΩ (Ω is ohm), C1 68 nF). CH1 is on pin 3 (OUT). The voltage V<sub>c</sub> on pin 5 sets the two thresholds (V<sub>c</sub> and V<sub>c</sub>/2),
so shaking V<sub>c</sub> shakes the frequency.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/18-phase-noise-mimic.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 As in Fig. 2 of 3-13, without the piezo and CH2
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 (Supplies 5V, W1)
    pins: [V+, GND, W1]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 1-]
  U1: dip8 @ e10 NE555
  Ra: resistor b7 b11 10k
  Rb: resistor a11 a15 10k
  C1: capacitor i5 i9 68n
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - +t1 -- +b1 red
  - -t1 -- -b1 black
  - +t7 -- a7 red
  - +t10 -- a10 red
  - c15 -- c12 orange
  - d12 -- d9 orange
  - e9 -- f9 orange
  - g9 -- g11 orange
  - j5 -- -b5 black
  - j10 -- -b10 black
  - i13 -- +b13 red
  - d13 -- d17 yellow
  - AD.W1 -- a17 yellow
  - SC.1+ -- j12 blue
  - SC.1- -- -b14 black
```

</details>

Built in the same holes as Fig. 2 of 3-13, with R3, the piezo speaker SP and the CH2 wires removed. W1 (yellow) goes from column 17 to pin 5 (column 13), and CH1 (blue) is on pin 3 (`j12`).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |
| Wavegen | 1: W1 DC 3.0 V. 2: W1 Sine 20 Hz, Amplitude 20 mV, Offset 3.0 V. 3: W1 Noise, Amplitude 20 mV, Offset 3.0 V (a rough guide) |
| Scope | CH1: DC, 1 V/div, Time 500 µs/div (microseconds), Trigger: rising edge of CH1 at 1.8 V |
| Spectrum | Source: Channel 1. **Start 766 Hz, Stop 886 Hz** (±60 Hz around 826 Hz), 8192 FFT points, Window: Flat-top (reads the line heights correctly. Even with the Flat-top RBW of about 1.0 Hz, 20 Hz can be separated, 4-3 and 4-11). Unit: dBm. To separate 20 Hz, make the bin width finer than 1 Hz (4-11) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/18-phase-noise-mimic.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Pin 5 at 3.0 V, pin 3 is 826 Hz, 62% High
time: 500us/div
trigger: ch1 rising 1.8V
ch1: {wave: pulse 826Hz 1.7V offset 1.8V duty 61.7%, range: 1V/div, position: -3div}
cursors: [0, 1.211ms]
measure: [freq, duty]
```

</details>

Fig. 3 is the expected waveform drawn with the frequency and High fraction from LTspice (the same as Fig. 3 of 3-13). Even when W1 shakes at 20 Hz, the Scope screen shows a wobble of only 0.8% of the period.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/18-phase-noise-mimic-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 W1 at DC 3.0 V, one thin line at 826 Hz
device: ad3
sweep: 766Hz-886Hz
samples: 8192
window: flattop
unit: dBm
ref: 20dBm
signal: sine 826Hz 2.02V
markers: [826Hz, 806Hz, 846Hz]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/18-phase-noise-mimic-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 5 Add 20 Hz 20 mV, sidebands at ±20 Hz, −15.5 dBc
device: ad3
sweep: 766Hz-886Hz
samples: 8192
window: flattop
unit: dBm
ref: 20dBm
signal:
  - sine 826Hz 1.965V
  - sine 806Hz 0.328V
  - sine 846Hz 0.328V
  - sine 786Hz 0.0272V
  - sine 866Hz 0.0272V
markers: [826Hz, 806Hz, 846Hz, 866Hz]
```

</details>

Figs. 4 and 5 draw only the fundamental of the square wave on pin 3 (the harmonics, from 1652 Hz up, are off the screen). The sample rate of the figures is Stop × 2.56 = 2268 Hz (a rough guide),
giving a bin width of 0.28 Hz and a capture time of 3.6 s. On the real instrument, read the values from the screen.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | timer IC | NE555 |
| Ra, Rb | resistor | 10 kΩ |
| C1 | film capacitor | 68 nF (683) |
| — | power supply | 5 V (V+ of the Supplies of the AD3) |
| — | signal source | Wavegen W1 of the AD3 (to pin 5. As in 3-13, it overrides the internal divider on pin 5) |

## Values to check

Calculated values and LTspice. The VCO slope K<sub>v</sub> was found from the frequency difference with pin 5 at 2.9 V and 3.1 V.
The FM sidebands are set by the Bessel functions J<sub>n</sub>(β) of the modulation index β (beta) = (frequency deviation Δf (Δ is delta)) ÷ (shaking frequency f<sub>m</sub>).

| Item | Value | Calculation |
| --- | --- | --- |
| frequency with pin 5 at 3.0 V | 825.9 Hz (LTspice) | the same as the 0.83 kHz in the table of 3-13 |
| VCO slope K<sub>v</sub> | −330 Hz/V | (793.2 − 859.1) Hz ÷ 0.2 V (LTspice, 2.9 V and 3.1 V) |
| frequency deviation Δf (W1 20 mV) | ±6.6 Hz | 330 Hz/V × 20 mV |
| modulation index β | 0.33 | 6.6 Hz ÷ 20 Hz |
| fundamental amplitude (no modulation) | 2.02 V (+16.11 dBm) | 1st order of a 0.1–3.5 V, 62% square wave: (2 × 3.4 V ÷ π (pi)) × sin(0.617π) |
| carrier (826 Hz) | 1.965 V (+15.87 dBm) | 2.02 V × J<sub>0</sub>(0.33) = 2.02 × 0.973 |
| 1st sidebands (806, 846 Hz) | 0.328 V (+0.32 dBm), −15.5 dBc | 2.02 V × J<sub>1</sub>(0.33) = 2.02 × 0.163 |
| 2nd sidebands (786, 866 Hz) | 27 mV (−21.3 dBm), −37.2 dBc | 2.02 V × J<sub>2</sub>(0.33) = 2.02 × 0.0135 |

What it shows:

- **A frequency wander becomes sidebands on both sides of the line.** While the wobble is small (β small), only the 1st sidebands stand out, with a height of β/2 (−15.5 dBc is β = 0.33).
  Double the wobble to 40 mV and the sidebands rise by about 6 dB
- **When the wobble is noise, the sidebands become continuous and form a skirt.** The Noise of W1 is an overlap of wobbles of many f<sub>m</sub>, each making sidebands at ±f<sub>m</sub>.
  The width of the skirt is set by "the frequency deviation" and "the speed of the wobble", and raising the Noise amplitude of W1 lifts the skirt (the shape is a rough guide; it depends on the bandwidth of the W1 Noise)
- The phase noise of a real oscillator circuit arises when noise from the power supply and the components shakes what sets the frequency (for a 555, the threshold on pin 5 and the charging current of C1).
  That is why adding a capacitor to pin 5 (Cc of 3-2 in the Circuits book, 10 nF) to quiet pin 5 makes the skirt narrower
- The skirt is a matter **close to the line**, so to see it make the RBW narrow (4-11) and the capture long. Here a 3.6 s capture was used to separate 20 Hz

## Verification with LTspice

`sim/18-555-vco-slope.cir` measures the frequency with pin 5 at 2.9, 3.0 and 3.1 V, and `sim/18-555-vco-fm.cir` feeds pin 5 with 3.0 V + 20 mV at 20 Hz, runs a 1 s transient analysis,
and takes the FFT of the output (Hann, 1 Hz steps. The lines fall on the 1 Hz bins, so the window error is small). The NE555 is the same behavioral model as 3-13 (an assumption, not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| frequency with pin 5 at 2.9 / 3.0 / 3.1 V | 859 / 826 / 793 Hz | 859.1 / 825.9 / 793.2 Hz | Agrees |
| High fraction (3.0 V) | 62% | 61.7% | Agrees |
| 1st sideband (806 Hz) | −15.5 dBc | −15.7 dBc | Agrees |
| 1st sideband (846 Hz) | −15.5 dBc | −15.2 dBc | Agrees |
| 2nd sidebands | −37.2 dBc | −45 to −60 dBc (different on the left and right) | Does not agree. Because the pin 5 voltage and the frequency are not linear (Fig. 4 of 3-13) and the High fraction shakes too (amplitude modulation), the small lines depart from the ideal FM formula. The 2nd order in the table in the text is the ideal FM value |

</details>

The carrier height in LTspice is 1.80 V (+15.1 dBm), 0.8 dB lower than the calculated 1.965 V (because of the rounding of the model's output stage; a rough guide).

## Sources

Original work. The circuit is the same as 3-13 of the circuits book (VCO — pin 5 of the 555). The Bessel-function formula for FM sidebands is the standard derivation found in communications engineering textbooks.

See also: [Phase noise (Wikipedia)](https://en.wikipedia.org/wiki/Phase_noise), [TI NE555 datasheet](https://www.ti.com/lit/ds/symlink/ne555.pdf)
