---
book: analog-discovery
chapter: 4
id: 4-20
title: Frequency Response of a Microphone (Pink Noise)
tier: 200
source: 自作 (マイクアンプは 4-10、スピーカーの鳴らし方は 3-9 と同じ)
board: BB
ja: fa3e74c4025e9d2b8315e19153bf2b614bb090ed
---

# 4-20 Frequency Response of a Microphone (Pink Noise)

Play **pink noise** from a speaker, pick it up with a microphone (the microphone amplifier of 4-10), and see at once with Spectrum how much of each frequency arrives.
Pink noise is noise with **the same power in every octave**, and its power density falls as 1/f. FFT bins have a constant width,
so on the screen it looks like **a downward slope of −10 dB/dec (−3 dB/oct)**.

What you measure is the combined response of "speaker + room + microphone + microphone amplifier". Capture W1 itself (CH2) and the output of the microphone amplifier (CH1) at the same time,
read **CH1 − CH2 (dB)** at each frequency, and the slope of the pink noise cancels, leaving only the combined response.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/20-mic-pink-noise.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 pink noise to a speaker, mic amp (4-10) picks up
parts:
  VCC: vcc 1,1 5V
  R1: resistor 1,1 3,1 2.2k
  MK1: mic 3,1 5,1
  G1: ground 5,1
  C1: capacitor 3,1 3,4 1u
  VCC: vcc 1,4 5V
  R2: resistor 1,4 3,4 100k
  Q1: npn 5,6
  VCC: vcc 7,3 5V
  RC: resistor 7,3 7,5 470
  G2: ground 5,8
  C2: capacitor 7,5 9,5 1u
  M1: voltmeter 9,5 9,8 l=$\mathrm{CH1}$
  G3: ground 9,8
  VW: sine 1,11 1,13 l=$\mathrm{W1}$
  MW: voltmeter 3,11 3,13 l=$\mathrm{CH2}$
  RS: resistor 5,11 7,11 150
  SPK: speaker 7,11 9,11
  GW: ground 1,13
wires:
  - 3,4 |- Q1.B
  - Q1.C |- 7,5
  - Q1.E |- 5,8
  - 1,11 -- 3,11 -- 5,11
  - 1,13 -- 3,13 -- 9,13
  - 9,11 -- 9,13
notes:
  - text 8,9.8 blue: sound (about 2 cm)
```

</details>

- The top is the microphone amplifier (the same as Fig. 1 of 4-10). Q1 raises the sound of MK1 about 15 times (LTspice) and sends it to CH1
- The bottom is the speaker (the same as Fig. 1 of 3-9). W1 drives the 8 Ω speaker through RS, 150 Ω (Ω is ohm), and CH2 reads W1 itself
- Point MK1 at the front of the speaker, about 2 cm away. Changing the distance and direction between them also changes the response, so fix them with tape before comparing

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/20-mic-pink-noise.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Top mic amp (4-10), bottom speaker (3-9)
board: half
parts:
  R1: resistor b2 b5 2.2k
  MK1: mic e5 e8
  C1: capacitor c5 c10 1u
  R2: resistor +t10 b10 100k
  Q1: transistor e10(B) e12(C) e14(E) 2SC1815
  RC: resistor +t16 b16 470
  C2: capacitor d16 d21 1u
  RS: resistor h20 h24 150
  SPK: speaker i24 i28
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1+, 1-]
  WG:
    type: device
    at: bottom
    label: AD3 (W1, CH2)
    pins: [2+, W1, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t12 black
  - a2 -- +t2 red
  - a8 -- -t8 black
  - a14 -- -t14 black
  - c12 -- c16 green
  - AD.1+ -- b21 yellow
  - AD.1- -- -t23 black
  - -t30 -- -b30 black
  - WG.W1 -- j20 yellow
  - WG.2+ -- i20 orange
  - WG.2- -- -b22 black
  - j28 -- -b28 black
```

</details>

The top half uses the same holes as Fig. 2 of 4-10, and the bottom half adds RS (columns 20–24) and the speaker (columns 24–28). W1 (yellow) and CH2 (2+, orange) are at column 20.
GND joins the top and bottom − rails at column 30. If the speaker leads cannot be inserted, use alligator clips (3-9).
No oscilloscope figure is given: a noise waveform cannot be drawn as an ideal figure, and all the values read in this exercise are in the spectrum.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable (the microphone amplifier only) |
| Wavegen | W1: Custom (3-4), the CSV below (4096 points of periodic pink noise). Frequency 5 Hz (48.8 µs (microseconds) per point, 20.48 kS/s), Amplitude 4 V |
| Scope | CH1 and CH2: DC. Trigger: synchronized to Wavegen (the pink noise is periodic, so averaging lines up its shape) |
| Spectrum | Source: Channel 1 and Channel 2. Start 0 Hz, Stop 10 kHz, 8192 FFT points, Window: Flat-top. Unit: dBm. Set the trace to average (about 16 times) (the name differs between versions, a rough guide) |

Make the pink-noise CSV with Python (numpy) on a PC. Multiply the amplitude of each frequency of white noise by 1/√f (1/f in power) and set everything above 10 kHz to 0.
The 4096 points repeat at a Frequency of 5 Hz, so the content of W1 is "periodic noise": lines every 5 Hz up to 10 kHz.

```python
# make 4096 points of periodic pink noise (CSV, 1 column)
import numpy as np
N = 4096                      # points per period
rng = np.random.default_rng(1)
k = np.arange(N // 2 + 1)     # frequency index (number of waves per period)
amp = np.zeros(k.size)
amp[1:] = 1 / np.sqrt(k[1:])  # power goes as 1/f (pink)
amp[k > 2000] = 0             # band up to index 2000 (10 kHz at Frequency 5 Hz)
X = amp * np.exp(2j * np.pi * rng.random(k.size))
x = np.fft.irfft(X, N)
x = x / np.max(np.abs(x))     # scale the maximum to 1 (Amplitude sets the size)
np.savetxt("pink4096.csv", x, fmt="%.6f")
print(np.sqrt(np.mean(x**2)))
```

At the maximum of an Amplitude of 4 V, the current through RS and the speaker is 4 V ÷ 158 Ω = 25 mA (within the 30 mA that W1 can deliver without distortion, 3-9).
The RMS value of the noise is 0.27 times the maximum, 1.08 V, giving an RMS current of 6.8 mA and a speaker power of about 0.37 mW (calculated values).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/20-mic-pink-noise.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 W1 (CH2) pink noise, −10 dB per decade (calc.)
device: ad3
sweep: 0-10kHz
samples: 8192
window: flattop
unit: dBm
ref: 10dBm
scale: 5dB
data: 20-pink-drive.csv Calculated
markers: [100Hz, 1kHz, 8kHz]
```

</details>

Fig. 3 is the calculated reading when the CSV above is put out on W1 and averaged 16 times with 8192 points of Flat-top (`20-pink-drive.csv`, legend "Calculated". Not measured values).
The lines every 5 Hz are packed more finely than the RBW (11.8 Hz), so they look like a flat band. The height of each line scatters by about ±1 dB (M1 to M3).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| MK1 | electret condenser microphone (2 terminals, the same as 4-10) | — |
| R1, R2, RC | resistor | 2.2 kΩ, 100 kΩ, 470 Ω |
| C1, C2 | film or ceramic capacitor | 1 µF (µ is micro) |
| Q1 | NPN transistor | 2SC1815 |
| RS | resistor (sets the speaker current) | 150 Ω |
| SPK | small speaker | 8 Ω |
| — | power supply | 5 V (V+ of the Supplies of the AD3, about 4.6 mA for the microphone amplifier) |

## Values to check

Calculated values. The height of the pink noise on CH2 is the average of the band in Fig. 3 (the bins within ±10% of the center).

| Frequency | CH2 (W1) | Difference from 100 Hz | Pink-noise theory |
| --- | --- | --- | --- |
| 100 Hz | −5.1 dBm | 0 | — |
| 1 kHz | −14.7 dBm | −9.6 dB | −10 dB (1/10 for 10 times) |
| 8 kHz | −25.1 dBm | −20.0 dB | −19.0 dB (80 times) |

It falls about 1 dB more than the theory at 8 kHz because W1 puts the signal out as steps of 48.8 µs per point (the higher the frequency, the more the averaging over a step weakens it) and because of the scatter of the averaging.

Expected shape of CH1 − CH2 (with 1 kHz as 0 dB). The microphone amplifier is from LTspice, and the speaker is an assumption (the low resonance f<sub>0</sub> of a small speaker taken as 300 Hz,
with a second-order drop below it). The microphone is taken as flat from 20 Hz to 16 kHz (the assumption of 4-10).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/graph/20-mic-pink-noise.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Expected CH1 − CH2, low end drops (speaker, mic amp)
x: Frequency Hz log 20..10k
y: Gain relative to 1 kHz dB -30..5
lines:
  Mic amp dB: 20 * log10((x / 57) / sqrt(1 + (x / 57)^2))
  Speaker (assumed) dB: 20 * log10((x / 300)^2 / sqrt((1 - (x / 300)^2)^2 + (x / 300)^2)) - 0.37
  Total dB: 20 * log10((x / 57) / sqrt(1 + (x / 57)^2)) + 20 * log10((x / 300)^2 / sqrt((1 - (x / 300)^2)^2 + (x / 300)^2)) - 0.37
notes:
  - mark 100
  - mark 300
  - level -3dB
```

</details>

What it shows:

- **The downward slope of pink noise is a property of the signal, not of the thing measured.** Looking at CH1 alone, the high frequencies seem weak, but subtracting CH2 cancels it
- Pink noise is used because enough power goes into the low frequencies too (with white noise, 90% of the power goes into 1–10 kHz and the band around 100 Hz is nearly empty).
  Seen on a logarithmic frequency scale, every octave holds the same power
- In the expectation (Fig. 4), it drops about 20 dB at 100 Hz. A small speaker cannot produce low sounds, so to measure the low end of the microphone you need to **know the speaker response separately**
  (for example, make the same measurement with a microphone of known response and subtract). What this measurement can state is the response of the "speaker + microphone" pair
- Reflections in the room produce fine bumps above a few kHz. The closer the microphone, the more the direct sound wins and the smaller the bumps (a rough guide)
- Periodic pink noise is lines every 5 Hz, so averaging with Scope synchronized to Wavegen (4-5) can also be used. For ordinary (non-periodic) pink noise, use only the averaging of Spectrum

## Verification with LTspice

`sim/20-mic-pink-noise.cir` solves the frequency response of the microphone amplifier (the upper circuit of Fig. 1) with .ac (MK1 is the same Thévenin equivalent as 4-10, and Q1 is a model assuming h<sub>FE</sub> = 100).
The speaker and the sound path are not in SPICE (the assumed line of Fig. 4). The pink-noise heights were checked by numerical calculation (the Python above and a calculation of the FFT reading).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice or numerical calculation | Verdict |
| --- | --- | --- | --- |
| microphone amplifier gain (1 kHz) | about 15 times | 15.14 times (LTspice) | Agrees |
| drop at 57 Hz | −3 dB | 10.96 ÷ 15.14 → −2.8 dB (LTspice) | Agrees |
| drop at 20 Hz | −9.6 dB (Fig. 4) | 5.22 ÷ 15.14 → −9.2 dB (LTspice) | Agrees |
| slope of the pink noise (100 Hz → 1 kHz) | −10 dB | −9.6 dB (numerical calculation) | Agrees |
| RMS value of the noise ÷ maximum | 0.27 | 0.270 (numerical calculation) | Agrees |

</details>

## Sources

Original work. The microphone amplifier is the same as 4-10, and the way of driving the speaker the same as 3-9. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Custom section of Wavegen and the Spectrum section).

Reference: [Pink noise (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ピンクノイズ)
