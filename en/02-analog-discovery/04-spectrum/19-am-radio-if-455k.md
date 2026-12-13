---
book: analog-discovery
chapter: 4
id: 4-19
title: Looking at the 455 kHz IF of an AM Radio
tier: 200
source: 自作 (フィルタの規格は Murata CERAFIL のカタログ Cat.No.P05E-16 の CFULA455KE4A-B0)
board: BB
ja: 08f0de486fce88bafda28980d0f25538477c02fb
---

# 4-19 Looking at the 455 kHz IF of an AM Radio

A superheterodyne AM radio (9-10 of the circuits book) moves the received station to an **intermediate frequency (IF) of 455 kHz** and then passes
only that station through a ceramic filter. The IF signal is an AM wave, "a 455 kHz carrier with sidebands at ± the audio frequency", and the neighboring station comes 9 kHz away
(Japanese medium wave is spaced every 9 kHz). This exercise takes out only the IF stage, makes the IF AM wave with W1 and the neighboring station with W2, passes them through a ceramic filter,
and checks with **the spectra before (CH1) and after (CH2) the filter** that "the station passes and the neighbor drops" (selectivity).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/19-am-radio-if-455k.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 455 kHz AM (W1), neighbor (W2), ceramic filter
parts:
  V1: sine 1,2 1,4 l=$\mathrm{W1}$
  G1: ground 1,4
  R1: resistor 1,2 3,2 3k
  V2: sine 1,6 1,8 l=$\mathrm{W2}$
  G2: ground 1,8
  R2: resistor 1,6 3,6 3k
  M1: voltmeter 4,5 4,7 l=$\mathrm{CH1}$
  G3: ground 4,7
  U1: ceramic-filter 7,4 SFU455B
  G4: ground 7,6
  R3: resistor 10,5 10,7 1.5k
  G5: ground 10,7
  M2: voltmeter 12,5 12,7 l=$\mathrm{CH2}$
  G6: ground 12,7
wires:
  - 3,2 -- 3,4
  - 3,6 -- 3,4
  - 3,4 -- 4,4
  - 4,4 -- U1.IN
  - 4,4 -- 4,5
  - U1.GND -- 7,6
  - U1.OUT -- 10,4
  - 10,4 -- 10,5
  - 10,4 -- 12,4 -- 12,5
```

</details>

- Adding W1 and W2 through 3 kΩ each makes the source resistance seen by the filter 3 kΩ ∥ 3 kΩ = 1.5 kΩ (Ω is ohm). R3 at the output is also 1.5 kΩ,
  matching the specified termination of a 455 kHz ceramic filter (1.5 kΩ in and out)
- In the passband, the filter input also looks like 1.5 kΩ. The voltage at CH1 is half (the termination) of half (the summing) of the open-circuit W, 0.25 V for W at 1 V
- The 455 kHz and 464 kHz from the Wavegen of the AD3 are below 3 MHz and within the range of a breadboard

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/19-am-radio-if-455k.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (bottom half only)
board: half
parts:
  U1: sip3 @ f12 SFU455B
  R1: resistor g5 g12 3k
  R2: resistor i12 i20 3k
  R3: resistor g14 g18 1.5k
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [W1, 1+, 2+, W2, GND, 1-, 2-]
wires:
  - AD.W1 -- j5 yellow
  - AD.1+ -- j12 orange
  - AD.2+ -- j14 blue
  - AD.W2 -- j20 green
  - AD.GND -- -b22 black
  - AD.1- -- -b24 black
  - AD.2- -- -b26 black
  - j13 -- -b13 black
  - j18 -- -b18 black
```

</details>

- U1 (SFU455B) goes into columns 12–14 in the order `IN` `GND` `OUT`. Check the pin order in the documents for the part number before inserting it
- W1 (yellow) goes from column 5 through R1 to column 12 (IN), and W2 (green) from column 20 through R2 to column 12. CH1 (1+, orange) is at column 12
- R3 goes from column 14 (OUT) to column 18, and column 18 to the bottom − rail. CH2 (2+, blue) is at column 14. Column 13 (GND) also goes to the − rail

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Carrier Sine **455 kHz**, Amplitude 1 V. AM: Modulation Sine 1 kHz, Depth 50% (3-3). W2: Sine **464 kHz**, Amplitude 1 V (the carrier of the neighboring station) |
| Scope | CH1: 200 mV/div, CH2: 100 mV/div. Time 200 µs/div (microseconds). Trigger: CH1 |
| Spectrum | Source: Channel 1, then Channel 2. **Start 449 kHz, Stop 469 kHz**, 32768 FFT points, Window: Flat-top. Unit: dBm |

The filter values are calculated from the specifications of the CFULA455KE4A-B0 (center 455 ± 1.5 kHz, 6 dB width ±7.5 kHz or more, 40 dB width ±15 kHz or less, insertion loss 6.0 dB or less).
**The bandwidth and input/output impedance of the SFU455B could not be confirmed from documents, so they are assumed to be similar** (confirm by measuring the ratio of CH1 to CH2 on the real circuit).
The attenuation at 464 kHz (9 kHz from the center) was estimated at **12.8 dB** by joining the two specified points (6 dB at 7.5 kHz, 40 dB at 15 kHz) with a straight line in dB (a rough guide).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/19-am-radio-if-455k-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Before the filter (CH1), both stations level
device: ad3
sweep: 449kHz-469kHz
samples: 32768
window: flattop
unit: dBm
ref: 10dBm
signal:
  - sine 455kHz 0.25V
  - sine 454kHz 0.0625V
  - sine 456kHz 0.0625V
  - sine 464kHz 0.25V
markers: [455kHz, 454kHz, 456kHz, 464kHz]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/19-am-radio-if-455k-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 After (CH2), station −6 dB, neighbor 12.8 dB lower
device: ad3
sweep: 449kHz-469kHz
samples: 32768
window: flattop
unit: dBm
ref: 10dBm
signal:
  - sine 455kHz 0.125V
  - sine 454kHz 0.03125V
  - sine 456kHz 0.03125V
  - sine 464kHz 0.0286V
markers: [455kHz, 454kHz, 456kHz, 464kHz]
```

</details>

The height of 464 kHz in Fig. 3 is a rough guide that assumes the filter input is 1.5 kΩ outside the passband too (if not, the height changes). Fig. 4 takes the insertion loss as the specified maximum of 6 dB.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/19-am-radio-if-455k.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 CH1 beats at 9 kHz, CH2 is nearly the 1 kHz AM
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: "= 0.25V * (1 + 0.5 * cos(2 * pi * 1kHz * t)) * cos(2 * pi * 455kHz * t) + 0.25V * cos(2 * pi * 464kHz * t)", range: 200mV/div}
ch2: {wave: "= 0.125V * (1 + 0.5 * cos(2 * pi * 1kHz * t)) * cos(2 * pi * 455kHz * t) + 0.0286V * cos(2 * pi * 464kHz * t)", range: 100mV/div}
measure: [vpp]
```

</details>

CH2 is drawn at half the scale of CH1 (100 mV/div). The envelope of CH1 swings widely with the beat against the neighboring station (9 kHz), and the 1 kHz of the AM cannot be read. On CH2 the 1 kHz envelope (the AM of 3-3) appears nearly as it is,
with a small 9 kHz wobble remaining.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | 455 kHz ceramic filter | SFU455B (Murata). A CFULA455KE4A also works. Input and output assumed to be 1.5 kΩ |
| R1, R2 | resistor (adds the two signals; in parallel they are the 1.5 kΩ source) | 3 kΩ |
| R3 | resistor (output termination) | 1.5 kΩ |
| — | signal sources and instrument | W1 and W2 of the AD3 (amplitude 1 V. The current is 0.3 mA or less), Scope 1+ and 2+ |

## Values to check

Calculated values. The passband values at CH1 are "amplitude of W × 1/2 (summing) × 1/2 (termination)", and CH2 multiplies these by the insertion loss of 6 dB (an assumption) and, outside the band, by the filter attenuation.

| Line | Frequency | CH1 (before) | CH2 (after) | CH1 → CH2 |
| --- | --- | --- | --- | --- |
| carrier | 455 kHz | 0.25 V (−2.04 dBm) | 0.125 V (−8.06 dBm) | −6.0 dB (insertion loss) |
| sidebands | 454, 456 kHz | 62.5 mV (−14.08 dBm) | 31.3 mV (−20.10 dBm) | −6.0 dB |
| neighboring station | 464 kHz | 0.25 V (−2.04 dBm, rough guide) | 28.6 mV (−20.9 dBm, rough guide) | −18.8 dB (6.0 + 12.8) |
| difference between the neighbor and the wanted station | — | 0 dB | 12.8 dB | selectivity of the filter (rough guide) |

What it shows:

- **The IF AM wave is made of a carrier and sidebands at ± the audio frequency.** The audio band (±1 kHz) is inside the filter passband (±7.5 kHz), so it passes without changing shape
- **A single filter drops the station 9 kHz away by only a little over 10 dB** (rough guide). A radio uses two or three IF stages (the IF transformers also narrow the band)
  to build about 30 dB of selectivity in all. Narrow the band too much and the high audio (the outer part of the sidebands) is cut instead
- Raise the modulation from 1 kHz to 5 kHz or 7 kHz and the sidebands approach the shoulder of the filter and start to fall. That AM radio audio tops out at about 5 kHz is set by
  the station spacing (9 kHz) and the width of this filter
- If you have the radio of 9-10 of the circuits book, look at the secondary of its IF transformer on CH1 with the same settings, and the carrier of the received station stands at 455 kHz

## Verification with LTspice

`sim/19-if-455k-terminations.cir` solves with .ac a circuit that adds W1 and W2 through 3 kΩ each and replaces the filter input with its passband 1.5 kΩ.
There is no SPICE model of the ceramic filter itself, so the filter attenuation is arithmetic from the specified values (a rough guide) and was not checked with LTspice.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice or arithmetic | Verdict |
| --- | --- | --- | --- |
| carrier at CH1 (W1 1 V) | 0.25 V | 0.2498 V (LTspice, including the 1 MΩ of CH1) | Agrees |
| source resistance seen by the filter | 1.5 kΩ | 3 kΩ ∥ 3 kΩ = 1.5 kΩ (arithmetic) | Agrees |
| sidebands (depth 50%) | 1/4 of the carrier | 0.5 ÷ 2 = 0.25 (arithmetic, 4-7) | Agrees |
| attenuation at 464 kHz | 12.8 dB (rough guide) | 6 + (40 − 6) × (9 − 7.5) ÷ (15 − 7.5) = 12.8 dB (arithmetic) | Agrees (an estimate joining the specified points with a straight line) |

</details>

## Sources

Original work. The filter values are from Murata's CERAFIL catalog (Cat.No.P05E-16, CFULA455KE4A-B0), the same as 6-12 of the NanoVNA book.
The place of the IF stage follows 9-10 of the circuits book (superheterodyne).

Reference: [Superheterodyne receiver (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スーパーヘテロダイン受信機), [Medium wave broadcasting (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/中波放送)
