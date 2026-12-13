---
book: analog-discovery
chapter: 9
id: 9-16
title: Input-referred noise
tier: 200
source: 自作 (計器の操作は Digilent の Using the Spectrum Analyzer)
board: BB
ja: 818dbdd6cc85361c2b56eeba152c119f052867a0
---

# 9-16 Input-referred noise

Even with nothing connected to the input (the input taken to GND for AC), noise appears at the output of an amplifier.
It comes from the noise inside the op amp and the thermal noise of the resistors. Dividing the output noise by the
gain of the circuit and expressing it as **noise density referred to the input** (nV/√Hz) lets you compare circuits of
different gains with each other and with datasheet values.

e<sub>n,in</sub> = e<sub>n,out</sub> / (noise gain)

Use the same LM358 circuit with a gain of 101 as in 9-12, with its supply returned to V+ of the AD3. Read the output
noise with **Spectrum**, convert the power per bin to density, and divide by 101. The typical value in the LM358
datasheet is 40 nV/√Hz at 1 kHz, which becomes 4 µV/√Hz (µV is microvolts) at the output.
The gain is raised to 101 so that it rises above the input noise of the AD3.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/16-input-noise.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LM358 gain 101, input to GND for AC, output noise
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [V+, 2+, 2-, GND]
  U1: dip8 12,7 LM358
  R1: resistor 6,5 6,7.4 33k
  R2: resistor 6,7.4 6,9.5 22k
  Cb: capacitor 7.75,7.4 7.75,9.5 10u
  Rf: resistor 9.6,4.5 9.6,7 100k
  Rg: resistor 9.6,8 9.6,9.5 1k
  Cg: capacitor 9.6,9.5 9.6,11 10u
wires:
  - AD.V+ -| 14,3.5
  - 14,3.5 -- 14,6.6
  - 14,6.6 -- U1.V+
  - 14,3.5 -- 6,3.5
  - AD.2+ -| 9.6,4.5
  - U1.OUT1 -| 10.8,4.5
  - 10.8,4.5 -- 9.6,4.5
  - 9.6,7 -- U1.IN1-
  - 9.6,7 -- 9.6,8
  - 6,3.5 -- 6,5
  - 6,7.4 -- 7.75,7.4
  - 7.75,7.4 -- U1.IN1+
  - U1.OUT2 -- U1.IN2-
  - U1.IN2+ -| 14,11
  - U1.V- -| 10.85,11
  - AD.2- -| 3,11
  - AD.GND -| 3,11
  - 6,9.5 -- 6,11
  - 7.75,9.5 -- 7.75,11
  - 3,11 -- 6,11
  - 6,11 -- 7.75,11
  - 7.75,11 -- 9.6,11
  - 9.6,11 -- 10.85,11
  - 10.85,11 -- 14,11
style:
  pitch: 1.2
```

</details>

- The non-inverting input (+) is set to 2.0 V by R1 and R2, and Cb (10 µF) takes its AC to GND. The thermal noise of
  the divider's 13.2 kΩ (ohms) (15 nV/√Hz) is also removed by Cb above 2 Hz
- Noise gain 1 + Rf / Rg = 101. The 4.07 nV/√Hz thermal noise of Rg (1 kΩ) adds directly at the input, and the
  40.7 nV/√Hz of Rf (100 kΩ) adds at the output (0.40 nV/√Hz referred to the input)
- CH2 is on the output (1=OUT1) and GND. CH1 is not used (to measure the instrument's noise, put 1+ and 1− on GND and
  compare)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/16-input-noise.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD (9-12 layout, 8=V+ to V+)
board: half
parts:
  U1: dip8 @ e12 r180 LM358
  R1: resistor c3 c8 33k
  R2: resistor d8 d12 22k
  Cb: capacitor/electrolytic a8(+) -t8(-) 10uF v=16V
  Rf: resistor h17 h20 100k
  Rg: resistor i20 i24 1k
  Cg: capacitor/electrolytic g24(+) g27(-) 10uF v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 2+, 2-]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t4 black
  - AD.2- -- -t19 black
  - AD.2+ -- a17 gray
  - +t29 -- +b29 red
  - j15 -- +b15 red
  - a3 -- +t3 red
  - b8 -- b13 green
  - a12 -- -t12 black
  - b15 -- b17 gray
  - c14 -- c20 blue
  - e17 -- f17 gray
  - e20 -- f20 blue
  - j12 -- -b12 black
  - g13 -- g14 blue
  - j27 -- -b27 black
  - -t1 -- -b1 black
```

</details>

- From the layout of 9-12, remove W1 and CH1, and take 8=V+ to V+ of the AD3 through the bottom + rail
  (`j15 -- +b15`; the top and bottom + rails are joined at column 29)
- Keep the instrument wires short. A long CH2 wire (gray) picks up the 50/60 Hz of the mains, and lines stand up in
  the spectrum

No oscilloscope figure is included: what this exercise reads is the noise density at each frequency, and a time
waveform shows only the overall size (the RMS value). The RMS value is given as a number in "Values to check" below.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Spectrum | CH2, Range 0–5 kHz, 8192 points (1 bin 1.5625 Hz), Hann window, unit dBm, average 32 times (rough guide). Cancel the 2.0 V DC with the Offset of CH2 and make the Range fine |
| Spectrum (instrument floor) | One run with the same settings and 2+ on GND. If the circuit reads 10 dB or more above this, the instrument noise can be ignored |

Some versions of the WaveForms Spectrum have a unit that shows noise in V/√Hz (rough guide; differs by version). If
not, convert from dBm with the formula below.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/spectrum/16-input-noise.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Output noise floor −91 dBm per bin (calc.)
device: ad3
sweep: 0-5kHz
samples: 8192
window: hann
unit: dBm
ref: -70dBm
floor: -91dBm
markers: [1kHz]
```

</details>

Fig. 3 shows calculated values with the output noise density taken as white noise of 4.06 µV/√Hz. The equivalent
noise bandwidth of the Hann window is 1.5 bins = 2.34 Hz, so the noise in one bin is
4.06 µV/√Hz × √2.34 Hz = 6.22 µV<sub>rms</sub>, which is −91.1 dBm as power in 50 Ω. On the real circuit, lines at
50/60 Hz and its multiples ride on it.

**Formula to convert dBm to density**: e<sub>n,out</sub> = √(50 Ω × 1 mW × 10<sup>(reading/10)</sup> / ENBW).
ENBW = 1.5 × bin width (Hann). Changing the window or the number of points changes the dBm reading, but not the density
converted with this formula.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp | LM358 (the second amplifier is a follower) |
| R1, R2 | Resistor (1/4 W) | 33 kΩ, 22 kΩ |
| Cb | Electrolytic capacitor | 10 µF |
| Rf, Rg | Resistor (1/4 W) | 100 kΩ, 1 kΩ (metal film; carbon film tends to add extra noise from the current) |
| Cg | Electrolytic capacitor | 10 µF |
| — | Power supply | V+ of the Analog Discovery (5 V) |

## Values to check

Calculated values. Voltage noise of the LM358 40 nV/√Hz (typical value in the datasheet, 1 kHz), room temperature
27 °C (4kT = 1.66 × 10<sup>−20</sup> J). Current noise is not in the datasheet and is left out (rough guide).

| Item | Calculated value | What it shows |
| --- | --- | --- |
| Input-referred noise density (1 kHz) | √(40<sup>2</sup> + 4.07<sup>2</sup> + 0.40<sup>2</sup>) = 40.2 nV/√Hz | the op amp is most of it. Rg adds only about 1 % |
| Output noise density (1 kHz) | 4.06 µV/√Hz | 101 times |
| Spectrum reading in one bin | −91.1 dBm | Fig. 3 |
| Output RMS value (10 Hz–10 kHz) | 0.36 mV<sub>rms</sub> | includes the fall of the noise gain at 9.9 kHz. Can be compared with the AC RMS of the Scope |
| Input-referred at 10 Hz | about 55 nV/√Hz (rough guide) | 1/f noise. The LM358B graph in the datasheet gives about 55 at 10 Hz and about 40 above 100 Hz |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/16-input-noise.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Input noise 40 nV/√Hz at 1 kHz, rising 1/f (guide)
x: Frequency Hz log 10..10k
y: Noise density nV/√Hz 0..100
lines:
  Input-referred nV/√Hz: sqrt(40^2*(1+8.9/x) + 4.07^2)
  Output ÷ 101 nV/√Hz: sqrt(40^2*(1+8.9/x) + 4.07^2)/sqrt(1+(x/9.9k)^2)
notes:
  - mark 10
  - mark 1k
```

</details>

- The rise at low frequencies is 1/f noise. The figure is a rough guide that fits the noise graph of the LM358B in the
  datasheet (V<sub>S</sub> = 36 V) to a formula with "a corner frequency of 9 Hz"; your LM358 may differ
- The line of the output divided by 101 falls before 9.9 kHz because of the bandwidth of the circuit (GBW 1 MHz ÷ 101).
  Refer to the input only within the bandwidth
- With Rg at 10 Ω and Rf at 1 kΩ, the gain is the same and the resistor noise is 1/10. But this is a heavy load for the
  op amp output (the output limit of 9-3)

## Verification with LTspice

`sim/16-input-noise.cir` runs a noise analysis (.noise) of Fig. 1. The op amp is the same general model as 9-2 and has
no noise, so **the 40 nV/√Hz is put in as the thermal noise of a 96.6 kΩ resistor in series with the non-inverting
input** (a resistor that carries no current). 1/f noise and current noise are not included. It is an assumption, not a
measured value.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Output noise density at 100 Hz, 1 kHz | 4.06 µV/√Hz | 4.01, 4.04 µV/√Hz | Agrees |
| Output noise density at 9.9 kHz | 2.87 µV/√Hz (−3 dB) | 2.87 µV/√Hz | Agrees |
| Output RMS value (10 Hz–10 kHz) | 0.36 mV<sub>rms</sub> | 0.359 mV<sub>rms</sub> | Agrees |

</details>

The −91.1 dBm per bin and the formula converting dBm to density were checked by calculation in Python (out of scope
for LTspice).

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Spectrum Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-spectrum-analyzer).
The noise of the LM358 (the typical value at 1 kHz and the Input Voltage Noise Spectral Density vs Frequency graph of the LM358B) is from TI's [LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf).
Reference: [Thermal noise (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/熱雑音)
