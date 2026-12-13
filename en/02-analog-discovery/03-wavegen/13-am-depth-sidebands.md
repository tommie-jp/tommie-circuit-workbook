---
book: analog-discovery
chapter: 3
id: 3-13
title: Modulation depth and sidebands (paired with the FFT)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: —
ja: e6e9ca01c2fefde042dc93aba118bf071fb7a008
---

# 3-13 Modulation depth and sidebands (paired with the FFT)

Change the **Depth (modulation depth m)** of the AM (amplitude modulation) made in 3-3 to 25 %, 50 % and 100 %, and read the same wave in two ways.
On the Scope, find m from the peaks and troughs of the envelope. On the Spectrum, find m from the height of the sidebands.
When both readings come back to the same m, you see that "looking in time" and "looking in frequency" are two faces of the same wave.
4-7 looked at only one point, m = 50 %, with the FFT. Here m is varied: read that the sidebands grow in proportion to m, and
that the power carried by the sidebands stays at 1/3 of the total even at m = 100 %.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/13-am-depth-sidebands.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback (W1 connected directly to 1+)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

The wiring diagram is the same as Fig. 2 of 3-3 (W1 and 1+ in the same column of the breadboard, GND and 1− to the − rail). This exercise reuses the previous wiring as it is and only adds a way of measuring, so the figure is not repeated.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Carrier Sine 100 kHz, Amplitude 1 V. AM: Modulation Sine 1 kHz, **Depth 25 % → 50 % → 100 %** |
| Scope | CH1: DC coupling, Range 500 mV/div, Time 200 µs/div. Trigger CH1 rising edge 0 V. Two cursors (envelope peak and trough). RMS in Measure |
| Spectrum | Source CH1, Start 90 kHz, Stop 110 kHz, 32768 FFT points, Window Flat-top, unit dBm (as in 4-7) |

At Depth 100 % the peak reaches 2 V. That is inside the Wavegen output range of ±5 V; the amplitude is above 1.25 V, so it comes out on the 10 Vpp range (specification).
Whether a Depth above 100 % (overmodulation) can be selected is **not verified**. Even if it can, it is not covered here.

Fig. 2 is the screen at Depth 100 %. The envelope trough falls to 0 V.
Put the cursors on the carrier crest at the modulation peak (252.5 µs) and trough (752.5 µs) (1/4 period of 100 kHz, 2.5 µs, later), and they read the envelope sizes A<sub>max</sub> and A<sub>min</sub> (X1 in Fig. 2 reads 1.99 V because the spacing of the screen points misses the carrier crest slightly. Read it as 2.00 V).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/13-am-depth-sidebands.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 Depth 100 % — envelope swings between 2 V and 0 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 1V * (1 + sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t), range: 500mV/div}
cursors: [252.5us, 752.5us]
measure: [vmax, vmin]
```

</details>

Fig. 3 is the spectrum at Depth 25 %. One sideband stands at ±1 kHz on each side, 18 dB below the carrier.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/spectrum/13-am-depth-sidebands.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Depth 25 % — sidebands 18.1 dB below the carrier
device: ad3
sweep: 90kHz-110kHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 100kHz 1V
  - sine 99kHz 0.125V
  - sine 101kHz 0.125V
markers: [100kHz, 99kHz, 101kHz]
```

</details>

## Values to check

Calculated values. Carrier amplitude A<sub>c</sub> = 1 V; the amplitude of one sideband is A<sub>c</sub> m / 2.
dBm is the value that the WaveForms Spectrum converts with 50 Ω as the reference (the AD3 input itself is high impedance, and no 50 Ω load is attached).

| Depth m | A<sub>max</sub> / A<sub>min</sub> (Scope cursors) | One sideband | Difference from carrier | Share of power in sidebands | CH1 RMS |
| --- | --- | --- | --- | --- | --- |
| 25 % | 1.25 V / 0.75 V | 0.125 V (−8.06 dBm) | −18.06 dB | 3.0 % | 0.718 V |
| 50 % | 1.50 V / 0.50 V | 0.250 V (−2.04 dBm) | −12.04 dB | 11.1 % | 0.750 V |
| 100 % | 2.00 V / 0 V | 0.500 V (+3.98 dBm) | −6.02 dB | 33.3 % | 0.866 V |

The carrier stays at 1 V (+10.00 dBm) whatever m is. There are two equations for reading m:

- **From time**: m = (A<sub>max</sub> − A<sub>min</sub>) / (A<sub>max</sub> + A<sub>min</sub>). For 25 %, (1.25 − 0.75) / 2.00 = 0.25
- **From frequency**: m = 2 × 10<sup>(sideband minus carrier in dB) / 20</sup>. For −18.06 dB, 2 × 0.125 = 0.25

What this shows:

- **The sideband amplitude is proportional to m** (in dB, it rises 6 dB each time m doubles). The carrier does not move
- The share of power in the sidebands is (m<sup>2</sup>/2) / (1 + m<sup>2</sup>/2). Even at m = 100 % it is 1/3, and the remaining 2/3 goes to the carrier, which carries no information.
  This is why AM is said to be power-inefficient, and it is the motive for DSB, which removes the carrier, and SSB, which keeps only one side
- The RMS value is (A<sub>c</sub>/√2)√(1 + m<sup>2</sup>/2). m can also be worked back from the RMS in the Scope Measure (0.866 V at m = 100 %)
- When the two readings disagree, suspect on the time side that the cursors are off the carrier crest, and on the frequency side that the Window is not Flat-top
  (with Hann the peak height can read up to about 1.4 dB low; 4-3)

## Verification with LTspice (not applicable)

Checked by the arithmetic of the modulation (the circuit only connects W1 directly to CH1). The sideband A<sub>c</sub> m / 2 is 0.125, 0.25 and 0.5 V, and the difference from the carrier 20 log(m/2) is
−18.06, −12.04 and −6.02 dB. The power into 50 Ω is (0.125/√2)<sup>2</sup> / 50 = 0.156 mW = −8.06 dBm (then −2.04 and +3.98 dBm).
The power share (m<sup>2</sup>/2) / (1 + m<sup>2</sup>/2) is 0.0303, 0.111 and 0.333, and the RMS value 0.7071 × √(1 + m<sup>2</sup>/2) = 0.718, 0.750 and 0.866 V. These agree with the table in the text.

## Sources

Original work. Instrument names and operation from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen and Spectrum sections). Output range and ranges from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
See also: [Amplitude modulation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/振幅変調)
