---
book: analog-discovery
chapter: 4
id: 4-2
title: Harmonics of a Square Wave (Odd Orders)
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: b3196dc4cb1d6113a2e49ed4c87229039ec310a0
---

# 4-2 Harmonics of a Square Wave (Odd Orders)

Written as a Fourier series, an ideal square wave (duty cycle 50%) has **only odd-order harmonics**,
and the amplitude of the nth order falls as 1/n of the fundamental. Look at the Square of W1 with Spectrum and check
that the levels of orders 1, 3, 5, 7 and 9 line up as calculated.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/02-square-harmonics.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback (W1 straight to 1+)
parts:
  V1: square 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/02-square-harmonics.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (W1 straight to 1+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ just go into column 5 and are joined inside the column. GND and 1− go together on the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Square, **1000 Hz**, Amplitude 1 V, Offset 0 V, Duty 50% |
| Spectrum | Source: Channel 1. **Start 0 Hz, Stop 20 kHz** (fits the 9th order at 9000 Hz with room to spare). Window: Flat-top (to read the amplitude of each order correctly). Unit: dBm |

Stop is set to 20 kHz, well above 9000 Hz, to keep the 9th-order peak away from the right edge of the screen
and to show that the 11th and higher orders keep lining up. The harmonics of a square wave go on without end
(11th, 13th, ...), so whatever Stop you choose, harmonics remain outside the screen.

The screen looks like this. The odd-order peaks line up, falling as 1/n, and nothing appears at the even orders (ideal).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/02-square-harmonics.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Only odd-order peaks, falling as 1/n
device: ad3
sweep: 0-20kHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal: square 1kHz 1V
markers: [1kHz, 3kHz, 5kHz, 9kHz]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/02-square-harmonics.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 A ±1 V square, not 0 to 2 V (Vpp 2.00 V)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: square 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

Fig. 4 is the same signal seen as a time waveform on Scope. The square-cornered waveform is made of odd-order harmonics added together.

## Values to check

Calculated values. For an ideal square wave of amplitude A = 1 V (duty cycle 50%), the
**peak amplitude of the nth harmonic (n odd) is (4/π (π is pi)) × A / n**. dBm is power in 50 Ω (ohms) (from RMS value = peak / √2, P = V<sub>rms</sub>² / 50 Ω).

| Order n | Frequency | Peak amplitude | dBm | Difference from the fundamental |
| --- | --- | --- | --- | --- |
| 1 (fundamental) | 1000 Hz | 1.273 V | +12.10 dBm | 0 dB (reference) |
| 3 | 3000 Hz | 0.424 V | +2.56 dBm | −9.54 dB |
| 5 | 5000 Hz | 0.255 V | −1.88 dBm | −13.98 dB |
| 7 | 7000 Hz | 0.182 V | −4.80 dBm | −16.90 dB |
| 9 | 9000 Hz | 0.141 V | −6.99 dBm | −19.08 dB |
| 2, 4, 6, 8 (even orders) | 2000–8000 Hz | (0 in the ideal case) | buried in the noise floor | does not appear if the duty cycle is exactly 50% |

What it shows:

- **The difference from the fundamental matches 20 log₁₀(1/n) dB exactly** (−9.54 dB at n = 3,
  −13.98 dB at n = 5, ...). This form holds for any amplitude and frequency, so when you
  see a square wave, check this pattern first
- **If even orders are visible, the duty cycle is off 50%.** Shift the Duty of Wavegen
  to 55% or so and measure again, and you can see the 2nd and 4th orders come up
- The fundamental amplitude 1.273 V is **larger** than the amplitude 1 V of the original square wave. A square wave
  has fuller shoulders than a sine wave of the same amplitude, and the fundamental component is larger by those shoulders
  (4/π ≈ 1.273 times). In power, the fundamental is 81% (8/π²) of the whole and the rest is harmonics

## Verification with LTspice (not applicable)

Checked by harmonic arithmetic. The nth order of a ±1 V square wave is (4 / π) / n [V]. The fundamental 1.273 V has an RMS value of 0.900 V, which in 50 Ω is 16.2 mW = +12.10 dBm. The following orders subtract 20 log(1 / n): 3rd +2.56 dBm (−9.54 dB), 5th −1.88 dBm (−13.98 dB), 7th −4.80 dBm, 9th −6.99 dBm. The power ratio of the fundamental is 8 / π² = 81 %. This agrees with the table in the text.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Spectrum section).
