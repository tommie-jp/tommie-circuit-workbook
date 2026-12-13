---
book: circuits
chapter: 14
id: 14-10
title: Selectivity of the I/Q MW Radio — Seeing the Adjacent Station with the Front Tuning and the I Spectrum
tier: 300
source: 自作
board: BB
era: 今
ja: db22444218712891435bc8b7c8c1ac92e308a81d
---

# 14-10 Selectivity of the I/Q MW Radio — Seeing the Adjacent Station with the Front Tuning and the I Spectrum

This exercise keeps the board of the I/Q medium wave (MW) radio built in 14-7, with the program of 14-8 (`iqradio.c`) still written to the Pico 2,
and uses the Spectrum of the Analog Discovery 3 to see **how far a station 9 kHz away drops**.
With the spectrum of I alone, it checks how the roles differ between the tuning of the bar antenna (polyvaricon) and station selection by I/Q and calculation.

The schematic, the wiring diagram and the Analog Discovery 3 connections are as in Fig. 1 to Fig. 6 of 14-7 (this exercise uses the same board as the previous one and only adds a way of measuring, so they are not repeated).
The oscilloscope screens are the same as Fig. 8 to Fig. 10 of 14-7.

## The front tuning and station selection have different roles

The tuning of the bar antenna (polyvaricon) is a front tuning that **does not select a station but only passes the neighborhood**. With a Q of 50 (rough guide),
the width at 594 kHz is 594 ÷ 50 ≈ 12 kHz, and a station 9 kHz away drops by only about 5 dB. It is still needed because
the Tayloe detector switches with a square wave, so **stations at 3 times the LO (1785 kHz) and 5 times the LO also come down, at 1/3 and 1/5 of their size**.
The tuning drops them. Stations are selected by I/Q and calculation, and the adjacent stations (±9 kHz) are dropped by the low-pass filter of the calculation (±4 kHz).

## Instrument settings

Only the Analog Discovery 3 is used as the instrument. The power, Logic and Scope are as in "AD3 settings" of 14-7; here W2 and Spectrum are added.

| Item | Setting |
| --- | --- |
| Wavegen W1 (test station) | Sine, 594 kHz, amplitude until the radius of the I circle is 0.2 V (as in 14-7). Modulation AM (Sine 400 Hz, 30 %) |
| Wavegen W2 (adjacent station) | Sine, 603 kHz, amplitude the same as W1 |
| Polyvaricon | where the I circle is largest (tuned to 594 kHz) |
| Spectrum (Fig. 1) | CH1 (I), 0–10 kHz, 8192 points (resolution 3.1 Hz), Flat Top window, vertical axis dBm (50 Ω (ohms)), Top 23 dBm |

## Instrument screen

The figure shows calculated values (ideal). W1 makes the station at 594 kHz, and the LO is 595.000 kHz (Δf (delta) = −1.000 kHz). The size of I is assumed to be set to 0.2 V<sub>p</sub> (as in 14-7).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/spectrum/10-iq-mw-radio-selectivity.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 1 I spectrum — station at 1 kHz, neighbor at 8 kHz
device: ad3
sweep: 0-10kHz
samples: 8192
window: flattop
unit: dBm
ref: 23dBm
signal:
  - dc 1.65V
  - sine 1kHz 200mV
  - sine 600Hz 30mV
  - sine 1.4kHz 30mV
  - sine 8kHz 83mV
markers: [1kHz, 600Hz, 1.4kHz, 8kHz]
```

</details>

- Fig. 1 is the spectrum of I alone. 1 kHz (marker 1) is the carrier of the station, and 600 Hz and 1.4 kHz (markers 2 and 3) are the sidebands of the 400 Hz AM
- 8 kHz (marker 4) is the adjacent station (603 kHz from W2). It is +8 kHz from the LO and has dropped a little through the tank (−5.1 dB, rough guide for Q 50) and the 9 kHz corner of the Tayloe detector (−2.5 dB).
  **With I alone, a station at 587 kHz (8 kHz below the LO) also appears at the same 8 kHz and cannot be told apart**. A calculation that uses both I and Q (rotating back and a complex low-pass filter)
  can separate above from below and keep only the 594 kHz station
- The line at 0 Hz is the DC of I (1.65 V). The program subtracts it first
- The screen when receiving broadcasts changes with the number and strength of the stations (not yet measured)

## Values to check

Calculated values. The size of I is the value set with W1, and the Q of the tank is a rough guide.

| What to check | Expected value |
| --- | --- |
| Spectrum of I (Fig. 1) | 1 kHz −4.0 dBm, 600 Hz and 1.4 kHz −20.5 dBm, adjacent station (8 kHz) −11.6 dBm |
| Drop of the adjacent station (603 kHz) in the tank | −5.1 dB (rough guide for Q 50). A further −2.5 dB from the 9 kHz corner of the Tayloe detector |

**Comparison: the superheterodyne of 9-10 and the time-signal receiver of 05-etc.** 9-10 brought the signal down to a 455 kHz IF and selected the station with IFTs.
This exercise brings it down close to 0 Hz, and the station is selected by the low-pass filter of the calculation. If you receive in this exercise the same station as
05-etc/02-radio-clock/02-radio.md (an MW radio with a 2SC1815 that picks up the NHK time signal), you can compare by ear the selectivity (how much the adjacent station mixes in) and the difference in loudness between strong and weak stations (how well the AGC works).

## Verification with LTspice

The deck is `sim/07-tank.cir` (tuning of the bar antenna, AC analysis). The model assumptions are as in "Verification with LTspice" of 14-7.

<details><summary>Results table</summary>

| What to check | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Tuned to 594 kHz, Q 50, at 603 kHz | −5.1 dB | −5.13 dB | Agrees |

</details>

- The amplitudes in Fig. 1 (−4.0 dBm from 200 mV, −20.5 dBm for the 30 mV sidebands, −11.6 dBm for 83 mV) agree with the arithmetic that multiplies the tuning above (−5.1 dB) and the corner of the Tayloe detector (−2.5 dB)
- **Not applicable**: the actual Q of the polyvaricon and the screen when receiving broadcasts (which changes with the number and strength of the stations) depend on the real circuit and cannot be checked by circuit calculation

## Sources

Original work. The circuit is the same as in 14-7. The Tayloe detector is in the form presented by D. Tayloe (2001) ([US patent 6,230,000](https://patents.google.com/patent/US6230000B1/en)). The drop of the tank and the sizes in the I spectrum are calculated values, and the tuning comes from an AC analysis in LTspice.
