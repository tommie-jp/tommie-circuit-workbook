---
book: nanovna
chapter: 11
id: 11-8
title: Filter transmission with a signal generator + spectrum analyzer (scalar)
tier: 200
source: 自作
board: PF
device: SA
ja: f0a63f06d029141fec2e2478c0c40dad9be57643
---

# 11-8 Filter transmission with a signal generator + spectrum analyzer (scalar)

Before VNAs, the transmission of a filter was examined by **putting in one frequency from a signal generator and measuring the size of what came out
on the receiving side**, repeated frequency by frequency. The phase is unknown; only the size (scalar) is known.
In this exercise the 7th-order LC low-pass of 6-1 (cutoff 28.4 MHz) is measured with CH0 of the NanoVNA as the generator and the
tinySA as the receiver, and compared with S21 of 6-1 (the vector value measured with the VNA).

The tinySA Ultra can also put out a signal itself (11-9), but its output and input are the same RF connector, so
one unit cannot serve as both generator and receiver. A separate generator is needed.

This exercise has no schematic or wiring diagram. The filter uses Fig. 1 (schematic) and Fig. 2 (perfboard,
edge SMA) of 6-1 as they are; just connect CH0 of the NanoVNA to J1 and RF of the tinySA to J2 with cables.

## How to measure

1. **Take a reference with a through**: remove the filter and join the CH0 cable and the tinySA cable directly with an SMA adapter
   (female-female). Call the power the tinySA reads P0. The output of the generator changes a little with
   frequency, so either take P0 at every frequency you measure, or let `TRACE` → `NORMALIZE` memorize a reference trace
   (the screen then shows the value with the memorized trace subtracted)
2. **Put the filter in**: record the power P read at the same frequency. **S21 [dB] = P − P0**
3. **Step the frequency**: step CH0 of the NanoVNA one point at a time (CW, Start = Stop). With the tinySA set to
   `TRACE` → `CALC` → `MAX HOLD`, each line put out stays on the screen, and **joining the tops of the lines gives
   the transmission** (Fig. 1)

- **Set the input attenuator of the tinySA to 10 dB (manual)**. The input of the tinySA Ultra is 50 Ω only when
  the internal attenuation is 10 dB or more (official specification). The filter is designed on the assumption that both ends are terminated in 50 Ω
  (6-1, 6-21), and if the termination departs from 50 Ω the passband ripples. The reading is corrected for the attenuation
- **The harmonics of the generator need not worry you**. The output of CH0 is close to a square wave and has odd harmonics (11-4).
  For example, putting out 10 MHz also puts a line at 30 MHz. But the spectrum analyzer measures by selecting a frequency, so
  the 30 MHz line does not enter the 10 MHz reading. The 30 MHz line stays in MAX HOLD, but it goes through the same filter, so
  it is always lower than the line when 30 MHz is put out as the fundamental, and the line joining the tops is not spoiled.
  **Measuring with a power meter that does not select frequency (diode detection) would add the power of the harmonics too**
- A **tracking generator** is a mechanism that automatically does this "move the frequency of the generator with the sweep of the spectrum analyzer".
  Some benchtop spectrum analyzers have one built in (11-1), and the tinySA can do the same with PC software,
  using a second tinySA as the generator. The manual MAX HOLD work is the same thing turned by hand one point at a time

## Instrument settings

The instrument is the tinySA Ultra, and the generator is the NanoVNA (CW). The AD3 and the oscilloscope are not used (above 10 MHz).

| General name | Value | tinySA Ultra menu |
| --- | --- | --- |
| Start and stop | 1 MHz–90.8 MHz, 450 points (1 point = 0.2 MHz. The measured frequencies fall right on points) | `FREQUENCY` → `START` / `STOP`, `DISPLAY` → `SWEEP POINTS` |
| RBW | 100 kHz | `FREQUENCY` → `RBW` |
| Input attenuator | 10 dB (manual) | `LEVEL` → `ATTENUATE` |
| Reference level | −10 dBm (the through P0 is 1 division below the top) | `LEVEL` → `REF LEVEL` |
| Hold | MAX HOLD | `TRACE` → `CALC` → `MAX HOLD` |

Put out from the NanoVNA in CW, in order, 5, 10, 15, 20, 25, 28.4, 30, 35, 40, 45, 50, 60, 70, 80, 90 MHz
(at each point wait until the tinySA has completed at least one sweep).

## Instrument screen

**The screen you should see** with P0 set to −20 dBm (calculated values. The figure draws only the lines of the fundamentals).
P0 changes with the model of the generator and with frequency (0-3), so replace it with your own through reading.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/08-scalar-filter.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 1 Line tops trace the 6-1 response (MAX HOLD)
device: tinysa-ultra
unit: dBm
sweep: 1M-90.8M 450
rbw: 100kHz
atten: 10dB
ref: -10dBm
hold:
  - sine 5MHz -20dBm
  - sine 10MHz -20dBm
  - sine 15MHz -20dBm
  - sine 20MHz -20.06dBm
  - sine 25MHz -20.79dBm
  - sine 28.4MHz -22.98dBm
  - sine 30MHz -24.76dBm
  - sine 35MHz -32.03dBm
  - sine 40MHz -39.55dBm
  - sine 45MHz -46.44dBm
  - sine 50MHz -52.69dBm
  - sine 60MHz -63.59dBm
  - sine 70MHz -72.87dBm
  - sine 80MHz -80.93dBm
  - sine 90MHz -88.05dBm
markers: [20M, 28.4M, 40M, 80M]
```

</details>

- The noise floor is about −86.8 dBm at RBW 100 kHz and 10 dB attenuation (converted from −102 dBm @ 30 kHz, 11-2).
  The 90 MHz line (−88.1 dBm) only just shows its top above the floor, and its value cannot be read. The 80 MHz marker reads −79.92 dBm, 1 dB above the signal, because
  the noise power of the floor (−86.8 dBm) adds to the power of the signal. When a signal is less than 10 dB above the floor, the reading floats up like this
- Between the lines the trace drops to the floor. The finer the points of the generator, the denser the lines, and the closer their tops come to a curve

## Values to check

Calculated values (the ideal model of 6-1. tinySA reading = P0 + S21, P0 = −20 dBm).

| Frequency | S21 (value of 6-1) | tinySA reading | What it shows |
| --- | --- | --- | --- |
| 20 MHz | −0.06 dB | −20.06 dBm | Passband. Almost the same as the through |
| 28.4 MHz | −2.98 dB | −22.98 dBm | Cutoff (−3 dB) |
| 40 MHz | −19.55 dB | −39.55 dBm | The steep fall of the 7th order |
| 80 MHz | −60.93 dB | −79.92 dBm | The signal (−80.93 dBm) is 5.8 dB above the floor; the floor's power is added and it reads 1 dB high. Close to the lowest readable level |
| 90 MHz | −68.05 dB | (−88.1 dBm, below the floor) | The floor only rises by about 2 dB, and it cannot be read |

What it shows:

- **The depth that can be read (dynamic range) is P0 − noise floor**, about 67 dB with these settings.
  The VNA of 6-1 could draw down to −74 dB at 100 MHz. To gain depth, narrow the RBW (10 dB per 1/10) or
  raise P0 (within the input limit of the tinySA)
- **What it cannot tell**: phase, group delay (6-8) and reflection (S11). A scalar measurement gives only the size.
  Small ripples in the passband can raise suspicion of a disturbed termination, but separating the causes needs the VNA (6-4, 6-21)
- The real readings are expected to be about 0.5 dB lower in the passband and the cutoff 1–1.5 MHz lower, as in the "comparison with parasitic components" of 6-1.
  If they agree with S21 of the VNA to the order of a dB, this procedure is measuring the transmission

## Verification with LTspice

`sim/08-scalar-filter.cir` read |S21| of the same ideal model as 6-1 (50 Ω source and 50 Ω termination) at
15 points and added P0 = −20 dBm to get the tinySA reading.

<details><summary>Results table</summary>

| Frequency | Value in the text (S21) | LTspice | Result |
| --- | --- | --- | --- |
| 20 MHz | −0.06 dB | −0.06 dB | Agrees (same as Fig. 3 of 6-1) |
| 28.4 MHz | −2.98 dB | −2.98 dB | Agrees |
| 40 MHz | −19.55 dB | −19.55 dB | Agrees |
| 80 MHz | −60.93 dB | −60.93 dB | Agrees |
| 90 MHz | −68.05 dB | −68.05 dB | Agrees |

</details>

The remaining 10 points of Fig. 1 (5–15, 25, 30, 35, 45, 50, 60, 70 MHz) are also written as the values of the same calculation.
The noise floor (−86.8 dBm), the dynamic range (about 67 dB) and the 80 MHz reading (−79.92 dBm, the sum of the powers of −80.93 dBm and −86.77 dBm) are arithmetic. P0 of the generator is an assumption, not measured.

## Sources

Original work. The filter is 6-1. The input condition of the tinySA Ultra (50 Ω with 10 dB or more attenuation) is from the
[official specification](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification), `NORMALIZE` and `CALC` from the
[official Trace menu page](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.TRACE), and that the output and input are the same RF connector from the
[official technical description](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.TechnicalDescription) (checked on 2026-11-14).
