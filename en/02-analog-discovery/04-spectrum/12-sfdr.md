---
book: analog-discovery
chapter: 4
id: 4-12
title: SFDR
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: —
ja: 6aaf45a2e4a3a87e742a2a1a8a324ff4b51ce729
---

# 4-12 SFDR

**SFDR (Spurious-Free Dynamic Range)** is the difference, in dB, between the fundamental and the
highest unwanted line on the screen (a spur). The spur may be a harmonic or a line that is not a harmonic.
Where the THD of 4-4 adds all the harmonics together, SFDR looks only at **the single worst line**.
When you hunt for a small signal next to a large one (such as the intermodulation of 4-14), it is the border below which "a line cannot be told apart from one made by the measuring setup".
This exercise measures the sine of W1 as it is, reads SFDR in two ways, dBc and dBFS, and checks that **narrowing the band you look at makes you misread SFDR as better**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/12-sfdr.svg)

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

No wiring diagram is given. No board is used: W1 and 1+ are simply joined directly with the supplied wires (GND and 1− to GND), connected the same way as Fig. 2 of 0-3.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, 1000 Hz, Amplitude 1 V |
| Scope | Range of CH1 on the ±2.5 V side (the side chosen automatically for a 1 V signal, 4-1) |
| Spectrum | Source: Channel 1. **Start 0 Hz, Stop 20 kHz**, 8192 FFT points. Window: Flat-top (reads the line heights correctly, 4-3). Unit: dBm. If SFDR can be chosen as a Marker measurement, choose it (if not, put Markers on the fundamental and the highest spur and read the difference) |

The spurs of Figs. 2 and 3 (the heights of the 2nd to 5th harmonics) and the floor of −100 dBm are **examples placed for the explanation** (assumptions), not values of the real instrument.
They were chosen to fall within the rough guide for THD in 4-4 (0.1–1%). In a measurement, read them with Markers and fill in the "Measured" column of the table.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/12-sfdr-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 SFDR to the highest spur (3rd), 60 dBc (example)
device: ad3
sweep: 0-20kHz
samples: 8192
window: flattop
unit: dBm
ref: 20dBm
scale: 15dB
floor: -100dBm
signal:
  - sine 1kHz 1V
  - sine 2kHz 0.5mV
  - sine 3kHz 1mV
  - sine 4kHz 0.1mV
  - sine 5kHz 0.178mV
markers: [1kHz, 3kHz, 2kHz, 5kHz]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/12-sfdr-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Stop 2.5 kHz hides the 3rd, misread 66 dBc (example)
device: ad3
sweep: 0-2.5kHz
samples: 8192
window: flattop
unit: dBm
ref: 20dBm
scale: 15dB
floor: -100dBm
signal:
  - sine 1kHz 1V
  - sine 2kHz 0.5mV
  - sine 3kHz 1mV
  - sine 4kHz 0.1mV
  - sine 5kHz 0.178mV
markers: [1kHz, 2kHz]
```

</details>

Fig. 3 is the same signal as Fig. 2 with only Stop changed. Lines at 3 kHz and above do not come onto the screen. On the real instrument, lowering Stop also lowers the sample rate, and higher orders may alias and appear at other frequencies (2-16).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/12-sfdr.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 W1 in time, no spur visible on the 1 V sine
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

The 1 mV of the 3rd order is 0.1% of the 1 V amplitude, less than one pixel on a 500 mV/div screen.

## Values to check

Calculated values. dBc is dB with the fundamental (carrier) as 0, and dBFS is dB with the full scale of Scope (a ±2.5 V sine, +17.96 dBm) as 0.
The spur heights are the example of Fig. 2.

| Line | Frequency | Amplitude (0-peak, example) | dBm | dBc | Measured |
| --- | --- | --- | --- | --- | --- |
| fundamental | 1 kHz | 1 V | +10.00 dBm | 0 dBc | |
| 2nd order | 2 kHz | 0.5 mV | −56.02 dBm | −66.0 dBc | |
| 3rd order (highest spur) | 3 kHz | 1 mV | −50.00 dBm | −60.0 dBc | |
| 4th order | 4 kHz | 0.1 mV | −70.00 dBm | −80.0 dBc | |
| 5th order | 5 kHz | 0.178 mV | −64.99 dBm | −75.0 dBc | |

| Quantity | Value | Calculation |
| --- | --- | --- |
| SFDR (dBc) | 60.0 dBc | +10.00 − (−50.00) |
| dBFS of the fundamental | −7.96 dBFS | 20 log (1 V ÷ 2.5 V) |
| SFDR (dBFS) | 67.96 dBFS | +17.96 − (−50.00). From full scale to the highest spur |
| reading in Fig. 3 | 66.0 dBc | only the 2nd order is on the screen (misreading) |
| THD (same example) | 0.114% (−58.9 dB) | √(0.5² + 1² + 0.1² + 0.178²) mV ÷ 1 V |
| upper limit set by noise | 110 dB | difference between the fundamental +10 dBm and the floor −100 dBm (per bin) |

What it shows:

- **SFDR is set by the single highest line.** In Fig. 2 it is the 3rd order. THD (−58.9 dB) adds all the harmonics, so it is a slightly worse number than SFDR (60 dBc)
- **dBc and dBFS differ by 7.96 dB.** dBc is "relative to the present signal", and dBFS is "relative to the full scale of Scope".
  When you compare SFDR numbers from documents, check which reference they use
- **A narrow band makes you misread SFDR as better** (Fig. 3). Use a Stop that includes at least the 5th order (5 kHz). To include spurs that are not harmonics
  (leakage of the USB power supply and clocks) as well, widen Stop at least once and look at the whole
- SFDR is set well before the floor (the upper limit of 110 dB set by noise). Averaging (4-5) lowers only the floor; spurs are periodic, so averaging does not lower them.
  Improving SFDR needs not averaging but a lower-distortion signal source (passing it through a filter)

## Verification with LTspice (not applicable)

Checked by dB arithmetic. The circuit is a single wire, not a subject for SPICE. A sine of amplitude A is 10 log ((A/√2)² ÷ 50 Ω (ohms) ÷ 1 mW) dBm.
1 V → +10.00 dBm, 1 mV → −50.00 dBm, 0.5 mV → −56.02 dBm, 0.178 mV → −64.99 dBm, 2.5 V → +17.96 dBm.
SFDR = 10.00 + 50.00 = 60.0 dBc, and in dBFS 17.96 + 50.00 = 67.96 dBFS. THD = √(0.25 + 1 + 0.01 + 0.0317) mV = 1.137 mV → 0.114%, −58.9 dB.
The Marker readings of Fig. 2 (+10.00, −50.00, −56.02, −64.99 dBm) came out as the same numbers.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Spectrum section). The definitions of SFDR, dBc and dBFS are the standard ones found in textbooks on A/D and D/A conversion.

Reference: [Spurious-free dynamic range (Wikipedia)](https://en.wikipedia.org/wiki/Spurious-free_dynamic_range)
