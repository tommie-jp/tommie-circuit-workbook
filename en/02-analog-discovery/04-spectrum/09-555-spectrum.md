---
book: analog-discovery
chapter: 4
id: 4-9
title: Output Spectrum of the 555
tier: 100
source: 自作
board: BB
ja: cebad11f01962fc37bc663cd84dd6cfbb3bfb1d6
---

# 4-9 Output Spectrum of the 555

Look with Spectrum at the NE555 astable oscillator built for the MSO in 2-8, as it is.
In the standard astable connection of the NE555 the **duty cycle is always above 50%** (it charges through Ra + Rb
and discharges through Rb alone). Compared with the ideal square wave of 4-2 (duty cycle exactly 50%,
odd orders only), check that the 555 leaves a little of the even orders.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/09-555-spectrum.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 555 astable oscillator
parts:
  U1: ic 6,5 NE555
  VCC: vcc 2,2 5V
  Ra: resistor 2,2 2,3 1k
  Rb: resistor 2,4.5 2,6.5 10k
  Ct: capacitor 4,6.5 4,8.5 68n
  G2: ground 4,8.5
  G1: ground 6,8.5
  Ccv: capacitor 8,7 8,8.5 10n
  G3: ground 8,8.5
  AD:
    type: device
    at: 11,4
    label: Analog Discovery
    pins: [V+, 1+, 1-, GND]
  VCC: vcc 10,2 5V
  G7: ground 10,6
wires:
  - 2,2 -- 6.5,2
  - U1.VCC |- 6,2
  - U1.RESET |- 6.5,2
  - 2,3 -- 2,4.5
  - U1.DISCH -| 2,4.5
  - U1.THRES -| 4,5
  - U1.TRIG -| 4,5.5
  - 4,5 -- 4,6.5
  - 2,6.5 -- 4,6.5
  - U1.GND |- 6,8.5
  - U1.CONT |- 8,7
  - U1.OUT -| 9,5
  - 9,5 |- AD.1+
  - AD.V+ -| 10,2
  - AD.1- -| 10,6
  - AD.GND -| 10,6
style:
  grid: on
```

</details>

The same 555 circuit as 2-8 (Ra 1 kΩ (kilohm), Rb 10 kΩ, Ct 68 nF). The divider of the 4017 is not used;
CH1 (`1+`) sends OUT (pin 3) straight to Spectrum.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/09-555-spectrum.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building the 555 on a breadboard
board: half
parts:
  U1: dip8 @ e10 NE555
  Ra: resistor b7 b11 1k cap=below:-2,0
  Rb: resistor a11 a12 10k
  Ct: capacitor i9 i6 68n
  Ccv: capacitor d13 d17 10n
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, V+, 1+, 1-]
wires:
  - AD.V+ -- +t8 red
  - AD.GND -- -t3 black
  - +t1 -- +b1 red
  - -t2 -- -b2 black
  - a10 -- +t10 red
  - c12 -- c9 purple
  - d9 -- g9 purple
  - h9 -- h11 purple
  - j6 -- -b6 black
  - +t7 -- a7 red
  - c17 -- -t17 black
  - j10 -- -b10 black
  - j13 -- +b13 red
  - i12 -- i16 yellow
  - AD.1+ -- g16 orange
  - AD.1- -- -t18 black
```

</details>

This is the wiring of 2-8 with only the 4017 (U2) removed. Ra, Rb and Ct are the CR network of the oscillator, and Ccv is the usual bypass on pin 5
(CV).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable (the 555 draws a few mA, within the rough guide for USB-powered Supplies (1 W over the two rails, 200 mA at 5 V)) |
| Spectrum | Source: Channel 1. Start 0 Hz, Stop 9 kHz. Sample rate 20 kHz, 32768 FFT points. Window: Flat-top. Unit: dBm |

Drawing the output as an ideal square wave of 0–5 V with a duty cycle of 52.4% gives the following.
The line at 0 Hz is the DC component (average 2.62 V).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/09-555-spectrum.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Duty off 50%, even orders stay near −2 dBm
device: ad3
sweep: 0-9kHz
samples: 32768
window: flattop
unit: dBm
ref: 33dBm
signal: pulse 1008Hz 2.5V offset 2.5V duty 52.4%
markers: [1008Hz, 2016Hz, 3024Hz, 4032Hz]
```

</details>

Seen on the time axis, the same output is Fig. 4. The period is 1 / 1008 Hz ≈ 992 µs (microseconds), the High time is 992 µs × 0.524 ≈ 520 µs,
and Low is 472 µs. High is slightly longer, and this is the source of the even orders.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/09-555-spectrum.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 555 output — period 992 µs, duty 52.4 %
time: 200us/div
trigger: ch1 rising 2.5V
ch1: {wave: pulse 1008Hz 2.5V offset 2.5V duty 52.4%, range: 1V/div}
cursors: [10us, 530us]
measure: [freq, avg, vpp]
```

</details>

## Values to check

Calculated values. As in 2-8, f = 1.44 / ((Ra + 2Rb) × Ct) ≈ **1008 Hz**, and the
duty cycle D = (Ra + Rb) / (Ra + 2Rb) = 11/21 ≈ **52.4%**. The output is taken as an ideal square wave of
0 to Vcc (5 V) (in practice it stays a few hundred mV inside, a rough guide). The amplitude of the nth harmonic of a rectangular wave
from 0 to A is (2A/nπ (π is pi))×|sin(nπD)|.

| Order n | Frequency | Amplitude (0-peak) | dBm |
| --- | --- | --- | --- |
| 1 | 1008 Hz | 3.174 V | +20.03 dBm |
| 2 | 2017 Hz | 0.237 V | −2.50 dBm |
| 3 | 3025 Hz | 1.034 V | +10.29 dBm |
| 4 | 4034 Hz | 0.235 V | −2.59 dBm |
| 5 | 5042 Hz | 0.593 V | +5.46 dBm |
| 6 | 6050 Hz | 0.230 V | −2.76 dBm |
| 7 | 7059 Hz | 0.394 V | +1.91 dBm |

For reference: DC average = Vcc×D ≈ 2.62 V (you can check it with the Average of Scope, the same idea as 3-1).

What it shows:

- **The ideal square wave of 4-2 (duty cycle 50%) had zero even orders, but the 555 has a duty cycle of
  52.4% (2.4 points off 50%), so the even orders do not vanish completely.**
  The 2nd, 4th and 6th orders are all about 0.23–0.24 V, nearly equal
- There is a reason for this evenness. The amplitude of an even order n ≈ (2A/nπ)×sin(nπ(D−0.5)) can be approximated
  by sin(x) ≈ x while n(D−0.5) is small, n cancels, and it becomes
  **2A(D−0.5) ≈ 0.238 V, a value that does not depend on n**. As long as the duty cycle is off 50%,
  the even orders stay at this height
- The odd orders (1, 3, 5, 7) are large, as in the ideal square wave, and fall as the order goes up.
  **From the presence of even orders you can judge "whether the duty cycle is exactly 50%" from
  Spectrum alone** (you can confirm it together with the duty-cycle measurement of Scope in 2-2)

## Verification with LTspice (not applicable)

The NE555 is an IC, so the output was checked by arithmetic as an ideal square wave of 0–5 V with a duty cycle of 11 / 21 = 52.4 %. The amplitude of the nth order is (2 A / n π) |sin(n π D)| (recalculated in Python).

<details><summary>Results table</summary>

| n | Amplitude | dBm | Text |
| --- | --- | --- | --- |
| 1 | 3.174 V | +20.03 | Agrees |
| 2 | 0.237 V | −2.50 | Agrees |
| 3 | 1.034 V | +10.29 | Agrees |
| 4 | 0.235 V | −2.59 | the −2.60 in the table in the text was corrected to −2.59 |
| 5 | 0.593 V | +5.46 | Agrees |
| 6 | 0.230 V | −2.76 | Agrees |
| 7 | 0.394 V | +1.91 | Agrees |

</details>

The frequency is f = 1.44 / (21 kΩ × 68 nF) = 1008 Hz (1010 Hz with the exact 1.4427). DC average 5 × 0.524 = 2.62 V.

## Sources

Original work. The Fourier series of a rectangular wave (amplitude (2A/nπ)|sin(nπD)|) is the standard derivation found in
signal-processing textbooks. The formula for the 555 oscillation is the same one used in 2-8.

Reference: [Fourier series (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/フーリエ級数), [TI NE555 datasheet](https://www.ti.com/lit/ds/symlink/ne555.pdf), [WaveForms Spectrum Analyzer (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-spectrum-analyzer)
