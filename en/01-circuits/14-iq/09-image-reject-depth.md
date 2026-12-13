---
book: circuits
chapter: 14
id: 14-9
title: Depth of Image Rejection — Reading the Suppression on Spectrum and Trimming with VR1
tier: 200
board: BB
source: 自作
era: 古
ja: 577653a7c7ac2aff1324eb37cdea9c74788870d1
---

# 14-9 Depth of Image Rejection — Reading the Suppression on Spectrum and Trimming with VR1

14-3 built the front end of a receiver that cancels the image (547.8 kHz, above the LO) by the phasing method (Hartley), and watched the output shrink on the oscilloscope.
This exercise keeps the same board and reads **how much was cancelled (the image rejection ratio)** in dB with the Spectrum of the Analog Discovery 3.
How well it cancels depends on how well the parts match, so the trimmer VR1 trims the gain of the Q side, and you check how deep the rejection goes.

The schematic, the wiring diagram and the Analog Discovery 3 connections are as in Fig. 1 and Fig. 2 of 14-3 (this exercise uses the same board as the previous one and only adds a way of measuring, so they are not repeated).
The oscilloscope screens are also the same as Fig. 3 and Fig. 4 of 14-3.

## The depth depends on how well the parts match

The depth of the cancellation depends on how well the two paths match in amplitude and phase. With ideal parts it drops by 85 dB or more (86 dB in LTspice, 95 dB from the network equations). Real parts are off in three ways.

- **The difference in conversion gain between the two SA612s**. An amplitude difference of only 5 % limits the residue to 32 dB down (20 log(2/0.05)).
  The input resistor of the Q side is **91 kΩ (kilohms) + a 20 kΩ trimmer (VR1)**, which trims the gain of the Q side over a range of about ±10 %
- **The spread of the parts in the two 90° networks (680 Ω and 470 pF for the LO, 6.8 kΩ and 470 pF for the IF)**. A phase error of only 3° limits it to 32 dB
- A calculation with the R and C of the networks spread uniformly (20,000 runs) gives a median of 46 dB (41 dB at the worst 10 %) with ±1 % parts,
  **a median of 32 dB (27 dB) with ±5 %**, and 26 dB (21 dB) with ±10 %. Ceramic capacitors are often ±5 %, so expect **about 25–35 dB**
- VR1 corrects only the amplitude; the phase error remains. With ±5 % networks and the amplitude trimmed out completely, the median is 37 dB (30 dB at the worst 10 %)
  (calculated value). To cancel more deeply, select ±1 % parts, or make one of the 6.8 kΩ resistors of the IF network 6.2 kΩ + a 1 kΩ trimmer and trim the phase as well

## Instrument settings

Only the Analog Discovery 3 is used. Supplies, W1 and W2 are as in 14-3; the output (CH2, 2− on VREF) is viewed on Spectrum.

| Item | Setting |
| --- | --- |
| Supplies | V+ = 5 V (V− not used) |
| Wavegen W1 (LO) | Sine, 498 kHz, amplitude 0.25 V (0.5 Vpp), offset 0 V |
| Wavegen W2 (RF) | Sine, switch between 448.2 kHz (below the LO) and 547.8 kHz (above the LO). Amplitude 10 mV (as in 9-12), offset 0 V |
| Spectrum | CH2. Start 0 Hz, stop 1.25 MHz, FFT 16384 points, Flat Top window, vertical axis dBm (50 Ω), Top 3 dBm, 20 dB/div |

- The resolution of Spectrum is 1.25 MHz × 2.56 ÷ 16384 = 195 Hz. 49.8 kHz, the sums 946.2 kHz and 1045.8 kHz, and the LO leakage at 498 kHz all fit
- **How to trim VR1**: set W2 to 547.8 kHz (the side to cancel) and turn VR1 until marker 1 (49.8 kHz) of Spectrum is at its lowest.
  Then set W2 back to 448.2 kHz and check that 49.8 kHz rises
- Set the frequencies of W1 and W2 to the 0.1 kHz digit. Away from 49.8 kHz the amplitudes of the IF network do not match and the rejection gets shallower
  (the phase difference of the network stays 90°, but the amplitudes differ by about 2 % for a 1 kHz offset)

## Instrument screen

The numbers are calculated values (rough guide). The estimate of the output size is the same as in the instrument screen of 14-3: 66.9 mV<sub>p</sub> (−13.5 dBm) with W2 = 448.2 kHz.
For 547.8 kHz it is drawn at 2.1 mV, assuming a 30 dB drop with ±5 % parts.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/spectrum/09-image-reject-depth-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 1 W2 at 448.2 kHz — the 49.8 kHz line rises
device: ad3
sweep: 0-1.25MHz
samples: 16384
window: flattop
unit: dBm
ref: 3dBm
scale: 20dB
signal:
  - sine 49.8kHz 66.9mV
  - sine 498kHz 2mV
  - sine 946.2kHz 3.8mV
markers: [49.8k, 498k, 946.2k]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/spectrum/09-image-reject-depth-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 W2 at 547.8 kHz — 49.8 kHz drops about 30 dB
device: ad3
sweep: 0-1.25MHz
samples: 16384
window: flattop
unit: dBm
ref: 3dBm
scale: 20dB
signal:
  - sine 49.8kHz 2.1mV
  - sine 498kHz 2mV
  - sine 1045.8kHz 3.8mV
markers: [49.8k, 498k, 1045.8k]
```

</details>

- Fig. 1 and Fig. 2 use the same scale (Top 3 dBm, 20 dB/div). At 10 dB/div the highest line of Fig. 2 would be squashed 4 divisions below the top
- Marker 1 (49.8 kHz) drops **from −13.5 dBm to −43.6 dBm, about 30 dB**. This is the image rejection ratio (a rough guide for ±5 % parts; 85 dB or more with ideal parts)
- Marker 2 (498 kHz) is the LO leakage, and marker 3 is the sum (448.2 + 498 = 946.2 kHz, 547.8 + 498 = 1045.8 kHz).
  The output is single-ended (PIN 4), so the LO leakage is not cancelled and remains (as on CH2 in 9-12). These are a **rough guide** that allows for the drop from the 470 pF on PIN 4 and the bandwidth of U4B (a GBW of about 1 MHz divided by a noise gain of 3, about 330 kHz);
  check the size on the real circuit. Neither changes much when W2 is switched
- In the superheterodyne of 9-10, a 49.8 kHz IF filter placed here would remove markers 2 and 3. Only the image at marker 1 would remain, and the circuit of 14-3 cancels it by phase

## Values to check

Calculated values. The suppression in dB comes from a calculation with spread network parts and from the LTspice model.

| What to check | Expected value |
| --- | --- |
| Output with W2 = 448.2 kHz (below the LO) (marker 1) | 49.8 kHz, −13.5 dBm (66.9 mV<sub>p</sub>, rough guide) |
| Output with W2 = 547.8 kHz (above the LO) (marker 1) | 49.8 kHz, −43.6 dBm. **25–35 dB** lower than with 448.2 kHz (rough guide for ±5 % parts) |
| After trimming the Q-side amplitude with VR1 | about 37 dB lower at the median (±5 % networks; the phase error remains). Around 46 dB with ±1 % parts |
| Ideal parts (LTspice) | 85 dB or more lower (LTspice 86 dB, network equations 95 dB) |
| Only the gains of the two SA612s differ by 5 % | limited to 32 dB |
| Only the phase of a network is off by 3° | limited to 32 dB |
| LO leakage (marker 2) and sum (marker 3) | size hardly changes when W2 is switched (rough guide) |

## Verification with LTspice

The deck is the same as in 14-3, `sim/03-image-reject-hartley.cir` (transient analysis; the model assumptions are in "Verification with LTspice" of 14-3).
LTspice was run with `reltol = 1e-6` (with the default 1e-3, numerical error caps the figure for deep cancellation near 70 dB).

<details><summary>Results table</summary>

| What to check | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Image rejection with ideal parts | 59 dB | 86 dB (LTspice, numerical floor), 95 dB from the equations | Corrected (below) |
| Gain of U2 differs by 5 % | 32 dB (20 log(2 / 0.05)) | 32.3 dB | Agrees |
| C16 of the IF network +5 % | (not in the text) | 35.1 dB | Reference |

</details>

- **"59 dB with ideal parts" was wrong**: the 100 kΩ load of the summing stage sits symmetrically on the I side (R3 and C14) and the Q side (C16 and R4), so the cancellation holds even with the load (95 dB from the equations, 86 dB in LTspice with `reltol = 1e-6`).
  59 dB was taken to be a numerical cap from the default tolerance, and the text was corrected to **"85 dB or more with ideal parts"**. The real suppression is set at about 25–35 dB by the spread of the parts, so the conclusion does not change

## Sources

Original work. Image rejection by the phasing method (shifting I and Q by 90° and adding them) follows the idea of R. V. L. Hartley's US patent [US 1,666,206](https://patents.google.com/patent/US1666206A/en) (1928).
The suppression in dB is a calculated value from a calculation with spread R and C in the networks and from an LTspice model that replaces the multiplication with an equation.
