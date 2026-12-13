---
book: etc
chapter: 7
id: 7-9
title: Practicing the measurement of unwanted emissions — no radio waves, 3 signal generators standing in for a transmitter, measured with the tinySA
tier: 300
source: 自作
board: —
ja: 53672358acb035cf2cdde5fe5032a28d9d127001
---

# 7-9 Practicing the measurement of unwanted emissions — no radio waves, 3 signal generators standing in for a transmitter, measured with the tinySA

Besides the intended frequency, a transmitter puts out **unwanted emissions** (harmonics, and components spreading right next to the carrier). There are rules on their strength, and
a home-built transmitter has to be measured and checked by its builder. In this exercise, before building a transmitter, **only the measurement** is practiced.
3 signal generators you have stand in for a transmitter, connected directly to the tinySA Ultra by coaxial cable. No transmitter is used and only instruments are connected by cable, so this is not an experiment that emits radio waves.

The procedure follows the JARD (Japan Amateur Radio Development Association) document "Measuring amateur radio equipment — spurious emissions and unwanted emissions".
The document uses a bench spectrum analyzer and a 7.1 MHz, 100 W transceiver as its example, so it is reinterpreted for the tinySA Ultra and a small transmitter.
**The reinterpreted parts are not measurements as in the document.** There are several reports online of receiving a JARD warranty with screens measured on a tinySA Ultra (listed in [7-1](01-rules.md)), but
it is not an officially approved instrument, so there is no promise that the values of this exercise will pass as documents for the procedure.
What you learn here is a procedure for "checking your own transmitter yourself", and the same procedure is applied to the real transmitter in 7-10 (planned).

This exercise has not been measured on hardware. The numbers below are **values you should see**, derived from specifications and calculation.

No new board is built. The boards of earlier exercises (table below) are only connected by cable, so the schematics and wiring diagrams point to the figures of those exercises.
What is looked at is frequency components, so spectrum analyzer screens (spectrum) are drawn instead of oscilloscope figures.

## The rules — what to measure, and how far

The limits are in Appended Table No. 3 of the [Regulations for Radio Equipment (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000018).
Amateur stations of 30 MHz or below are item 41, with 3 classes of antenna power.

| Antenna power | Spurious emissions in the out-of-band domain | Unwanted emissions in the spurious domain |
| --- | --- | --- |
| above 5 W | 50 mW or less, and 40 dB below the mean power of the fundamental frequency | 50 mW or less, and 50 dB below the peak envelope power of the fundamental frequency |
| above 1 W up to 5 W | same as above | 50 µW or less |
| **1 W or less** | **100 µW or less (−10 dBm)** | **50 µW or less (−13 dBm)** |

- The transmitter of chapter 7 (a few tens of mW to 0.3 W) is "1 W or less". **The limits are absolute powers**, with no condition as a ratio to the carrier (dBc)
- The out-of-band domain is measured **unmodulated**, and the spurious domain **with modulation**. Unwanted emissions of amateur stations of 30 MHz or below are looked at in peak envelope power (Appended Table No. 3, note 1)
- **The boundary between the out-of-band domain and the spurious domain**, above 150 kHz up to 30 MHz with a necessary bandwidth narrower than 4 kHz, is ±10 kHz from the center (Appended Table No. 3, note 2(3)).
  CW (A1A) has an occupied bandwidth of 0.5 kHz, so **from outside ±250 Hz to ±10 kHz is the out-of-band domain**, and beyond that the spurious domain (Table 1 of the JARD document)
- **The range to measure in the spurious domain** is 9 kHz–1 GHz for a transmit frequency of 100 MHz or below (Table 4 of the JARD document). Search the whole range, not just around the harmonics
- **The reference bandwidth** (the RBW of the spectrum analyzer) is 1 kHz above 9 kHz up to 150 kHz, 10 kHz up to 30 MHz, and 100 kHz up to 1 GHz (Appended Table No. 3, note 2(2))
- **The modulation for CW** is keying at 25 baud (Table 5 of the JARD document). 25 baud is a 40 ms dot; a series of dots has a period of 80 ms (12.5 Hz), and the speed corresponds to 30 WPM

The rules on licenses and warranty, and the other technical standards (frequency tolerance, power), are covered in [7-1](01-rules.md).

## The 3 signal generators standing in for a transmitter

Imagine **measuring a 0.32 W (+25 dBm) transmitter through a 45 dB attenuator**. After the attenuator it is −20 dBm, exactly the output of the generators.
If you tell the tinySA "there is a 45 dB attenuator outside" (−45 in `EXT GAIN`), the screen shows the transmitter output directly, and the −10 dBm and −13 dBm of the table above apply as they are.
This is practice for the document's step "enter the attenuation in Reference Offset".

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/07-ham-transmitter/plantuml/09-spurious-practice.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
skinparam packageStyle rectangle

package "The real thing (7-10, planned)" as P0 {
  rectangle "Transmitter\n0.32 W (+25 dBm)" as TX #FDECEA
  rectangle "Attenuator\n45 dB" as ATT #FFF8E1
}
package "Practice (this exercise)" as P1 {
  rectangle "A: generator of a 2nd tinySA\n7.1 MHz sine −20 dBm" as GA #E8F0FE
  rectangle "B: NanoVNA CH0 (CW)\n7.1 MHz square" as GB #E8F0FE
  rectangle "20 dB pad\n(03-nanovna 0-3)" as PAD #FFF8E1
  rectangle "Low-pass filter\n(03-nanovna 6-17, in / out)" as LPF #E6F4EA
  rectangle "C: AD3 W1\n7.1 MHz sine + 1 kΩ" as GC #E8F0FE
}
rectangle "tinySA Ultra\nRF input about −20 dBm\nreads +25 dBm with EXT GAIN" as SA #F3E5F5

TX --> ATT
ATT --> SA
GA --> SA
GB --> PAD
PAD --> LPF
LPF --> SA
GC --> SA
@enduml
```

</details>

| Stand-in | Signal generator | How to connect (figures of earlier exercises) | Role |
| --- | --- | --- | --- |
| A | the generator of a 2nd tinySA Ultra. A 7.1 MHz, −20 dBm sine wave | directly by SMA cable | a transmitter with few harmonics. BURST can also give 25-baud keying |
| B | CH0 of a NanoVNA (a LiteVNA64 also works). 7.1 MHz in CW | the 20 dB pad of Figs. 1 and 2 of [03-nanovna 11-4](../../03-nanovna/11-spectrum-analyzer/04-nanovna-output.md). After it, put in or take out the low-pass filter of [6-17](../../03-nanovna/06-filters/17-qrp-harmonic-lpf.md) | a final stage full of harmonics, and the effect of the filter |
| C | Wavegen W1 of the Analog Discovery 3 (AD3). A 7.1 MHz sine wave of 1 V<sub>p</sub> amplitude | Figs. 1 and 2 of [11-2](../../03-nanovna/11-spectrum-analyzer/02-center-span-rbw.md) (1 kΩ in series) | a transmitter with peaks at places that are not harmonics (images of the D/A conversion) |

- **A**: the generator's specification is a sine wave of 100 kHz–800 MHz, −115 to −19 dBm, accuracy ±2 dB. The harmonics are "below −40 dB" on the specification page and "−35 dB near maximum output" on the generator page.
  −20 dBm is near the maximum, so it is **borderline** against the limit (corresponding to −38 dBc). Whether it passes cannot be known without measuring
- **B**: CH0 of the NanoVNA-H4 is close to the square wave of the Si5351 ([11-4](../../03-nanovna/11-spectrum-analyzer/04-nanovna-output.md)). The maker publishes no output value, and
  [N8DMT's measurement](https://qsl.net/n8dmt/nanovna-h4-source-power/index.html) gives about −9 dBm at 50 MHz. After the pad it is around −29 dBm (rough guide).
  The waveform and level of the LiteVNA64 could not be checked, so look at the screen first
- **C**: dropping the 1 V<sub>p</sub> of W1 into 50 Ω through 1 kΩ gives 47.6 mV<sub>p</sub>, −16.4 dBm. W1 makes its wave with a D/A converter, so
  **images appear at 117.9 MHz and 132.1 MHz**, the sampling frequency (nominal 125 MS/s) ± 7.1 MHz. With only the zero-order-hold sinc they are −24.5 dBc and −25.4 dBc;
  how far the filter after it lowers them cannot be estimated from published values. It is practice in looking for **peaks that are not integer multiples of 7.1 MHz**
- Every generator's output is below −4 dBm, within the input limit of the tinySA Ultra (+6 dBm at 0 dB attenuation, 0 dBm or below recommended).
  A real transmitter is different. Feeding 0.32 W in directly destroys it ([11-1](../../03-nanovna/11-spectrum-analyzer/01-kinds-and-safety.md))
- Connecting both the generator and the spectrum analyzer to a PC by USB makes a ground loop that disturbs the reading of small signals (an official caution). Run the tinySA on its battery

## Instrument settings

The instrument is the tinySA Ultra. The settings of the document, and how they translate to the tinySA Ultra.

| Step | JARD document (bench spectrum analyzer) | tinySA Ultra | Menu |
| --- | --- | --- | --- |
| Input level | +10 dBm or less with an external attenuator, internal attenuation about 30 dB | **around −20 dBm** with an external attenuator, internal attenuation 10 dB (manual) | `LEVEL` → `ATTENUATE` |
| Attenuation correction | the attenuation in Reference Offset | an attenuator is a **negative value** (−45 for 45 dB) | `LEVEL` → `EXT GAIN` |
| Detection | Positive Peak | no menu to choose it. When the RBW is narrower than the point spacing, measurement points are added automatically and their maximum becomes one point (official FAQ) | — |
| Carrier power | read the peak at 0 Hz span | same (zero span, [11-11](../../03-nanovna/11-spectrum-analyzer/11-zero-span.md)). The figure of this exercise is drawn at 100 kHz span | `FREQUENCY` → `ZERO SPAN` |
| Out-of-band domain | span 20 kHz, **RBW 10 Hz** | span 20 kHz, **RBW 200 Hz (minimum)** | `FREQUENCY` → `RBW` |
| Spurious domain | MAX HOLD with modulation, RBW at the reference bandwidth | same. The range is split into the 5 steps of the table below | `TRACE` → `CALC` → `MAX HOLD` |

- The document's "+10 dBm or less" is a value for bench models. The tinySA Ultra measures best below −25 dBm, and for harmonics the fundamental should be −20 dBm or less (the official Harmonic measurement page)
- **RBW 10 Hz cannot be selected.** The Ministry's measurement method (sources below) gives the resolution bandwidth for the out-of-band domain as "from 10 Hz to about 1 kHz", so 200 Hz is within range, but
  the area right next to the carrier can no longer be seen (Fig. 3 below). Write the RBW used in the record

The spurious domain cannot be measured in one sweep. It is split into 5 steps by reference bandwidth and the range of the tinySA Ultra.

| Step | Range | RBW | Instrument |
| --- | --- | --- | --- |
| 1 | 9 kHz–100 kHz | 1 kHz | **Spectrum of the AD3** (the lower limit of the tinySA Ultra is 100 kHz) |
| 2 | 100 kHz–150 kHz | 1 kHz | tinySA Ultra |
| 3 | 150 kHz–30 MHz (excluding carrier ±10 kHz) | 10 kHz | tinySA Ultra |
| 4 | 30 MHz–800 MHz | 100 kHz | tinySA Ultra |
| 5 | 800 MHz–1 GHz | 100 kHz | Ultra mode of the tinySA Ultra (`CONFIG` → `MORE` → `ENABLE ULTRA`). Images appear, so leave `SPUR REMOVAL` on automatic ([11-10](../../03-nanovna/11-spectrum-analyzer/10-spurs-and-images.md)) |

For step 1, instead of the tinySA, connect 1+ of the AD3 terminated in 50 Ω, and look at 9 kHz–100 kHz on the Spectrum. The AD3 has no `EXT GAIN`, so add 45 dB to the reading by hand.
Set the sampling to a rate at which the 7.1 MHz carrier does not alias (20 MS/s or more).

### Keying (modulation for the spurious domain)

| Generator | How to make 25 baud |
| --- | --- |
| A | `BURST` modulation with period 80 ms, on 40 ms, continuous |
| B | not possible (measure it continuous; it is no practice for MAX HOLD) |
| C | set the Wavegen AM to a 12.5 Hz square modulating wave at 100 % depth. The peak doubles, so lower the amplitude to 0.5 V<sub>p</sub> |

With the real transmitter, the keyer of 7-8 (planned) sends a continuous series of dots. A keyed signal reads differently on every sweep, so use MAX HOLD and sweep 10 times or more.

## Procedure and the screens you should see

The figures are screens after `EXT GAIN` is entered, and the vertical axis is dBm converted to the transmitter output. The floor rises by the same amount, so the model is set to `generic` and the floor is written in
(the tinySA Ultra floor −102 dBm + 10 log<sub>10</sub>(RBW ÷ 30 kHz) + internal attenuation + external attenuation).
All 4 are set to REF 40 dBm and 12 dB per division (the +25 dBm of the carrier comes a little over 1 division below the top, and the floor of Fig. 2 still fits on the screen).

### 1. Carrier power (stand-in A, unmodulated)

Set the generator to 7.1 MHz, −20 dBm, and the `EXT GAIN` of the spectrum analyzer to −45. Read the peak and record it. This is the reference for the ratios (dBc) later.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/07-ham-transmitter/spectrum/09-spurious-practice-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 1 Carrier — reads +25 dBm (0.32 W) at EXT GAIN −45
device: generic
unit: dBm
center: 7.1MHz
span: 100kHz
points: 450
rbw: 1kHz
ref: 40dBm
scale: 12dB
floor: -61.8dBm
signal: sine 7.1MHz 25dBm
markers: [peak]
```

</details>

The outputs of B and C are not fixed, so first set `EXT GAIN` to 0 and read the carrier, then enter **reading − 25** in `EXT GAIN` (−54 for −29 dBm).

### 2. Out-of-band domain (unmodulated)

Still unmodulated, set the span to 20 kHz and the RBW to 200 Hz. Look for any component above −10 dBm from outside ±250 Hz to ±10 kHz.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/07-ham-transmitter/spectrum/09-spurious-practice-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 Out-of-band — ±250 Hz edge hidden at RBW 200 Hz
device: generic
unit: dBm
center: 7.1MHz
span: 20kHz
points: 450
rbw: 200Hz
ref: 40dBm
scale: 12dB
floor: -68.8dBm
signal: sine 7.1MHz 25dBm
markers:
  - 7.1M
  - 7.10025M: Out-of-band inner edge
  - 7.101M
  - 7.11M: Spurious boundary
```

</details>

In Fig. 2, the ±250 Hz edge is hidden in the skirt of the carrier.
The width of the peak on the screen is **not the spread of the transmitter but the shape of the RBW filter**. Even in Fig. 2, drawn with an ideal filter, the reading at ±250 Hz is +6.9 dBm, above the −10 dBm limit, and
the inner edge of the out-of-band domain cannot be judged. In the figure it drops to the floor at ±1 kHz, but the skirt of real hardware is wider than this because of the filter shape and the noise of the local oscillator. So **first measure the skirt with stand-in A (a clean sine wave), and compare it overlaid with the screen of the transmitter**.
Where it bulges beyond the screen of A is what the transmitter put out.

### 3. Spurious domain (keyed, MAX HOLD)

Apply keying, set MAX HOLD and sweep steps 2–5 in turn. Look for peaks above −13 dBm, and record the frequency and value of any peak found.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/07-ham-transmitter/spectrum/09-spurious-practice-3.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Stand-in A, step 3 — 2nd, 3rd at −40 dBc are −15 dBm
device: generic
unit: dBm
sweep: 0.15M-30M 450
rbw: 10kHz
ref: 40dBm
scale: 12dB
floor: -51.8dBm
signal:
  - sine 7.1MHz 25dBm
  - sine 14.2MHz -15dBm
  - sine 21.3MHz -15dBm
markers: [7.1M, 14.2M, 21.3M]
```

</details>

In Fig. 3, the 2nd and 3rd harmonics are −15 dBm if they are at the −40 dBc of the specification.
The range of step 3 (150 kHz–30 MHz) is set by the division of the reference bandwidth, so space is left to the right of the 3rd harmonic (21.3 MHz).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/07-ham-transmitter/spectrum/09-spurious-practice-4.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 Stand-in B, no filter, step 4 — odd harmonics
device: generic
unit: dBm
sweep: 30M-800M 450
rbw: 100kHz
ref: 40dBm
scale: 12dB
floor: -42.8dBm
signal: square 7.1MHz 22.9dBm
markers: [35.5M, 49.7M, 788.1M]
```

</details>

Fig. 4 is drawn with an ideal square wave (odd harmonics at 1/n); they line up all the way to 800 MHz. Even the 111th harmonic near 800 MHz (788.1 MHz) is −15.9 dBm, only 2.9 dB from the −13 dBm limit.
The real CH0 has a finite rise time, and the high orders fall faster than this. Even so, **the harmonics continue above 30 MHz**, which shows that steps 4 and 5 cannot be skipped.

### 4. Checking whether a peak is real

If you find a peak close to −13 dBm, increase the internal attenuation by 10 dB and measure again. If the reading does not change, the peak is at the input;
if it drops, the peak is made inside the spectrum analyzer ([11-10](../../03-nanovna/11-spectrum-analyzer/10-spurs-and-images.md)). A peak that remains with the generator stopped is inside the spectrum analyzer, or a radio wave picked up from outside.

## Values to check

Readings after the carrier is set to +25.0 dBm (calculated and specified values, not measurements). The verdict uses the "1 W or less" limits.

| Stand-in | Where | Value you should see | Limit | Verdict |
| --- | --- | --- | --- | --- |
| A | carrier 7.1 MHz | +25.0 dBm (generator accuracy ±2 dB) | — | reference |
| A | out-of-band domain ±1 to ±10 kHz | nothing down to the floor (−68.8 dBm) | −10 dBm | expected to comply |
| A | 14.2 MHz, 21.3 MHz | −15 dBm (−40 dBc of the specification page) to −10 dBm (−35 dBc of the generator page) | −13 dBm | **cannot be known without measuring** |
| B, no filter | 21.3 MHz (3rd) | +15.5 dBm (−9.5 dBc) | −13 dBm | does not comply |
| B, no filter | 35.5 MHz (5th), 49.7 MHz (7th) | +11.0 dBm, +8.1 dBm | −13 dBm | does not comply |
| B, with filter | 21.3 MHz (3rd) | −35.1 dBm (−60.1 dBc) | −13 dBm | complies |
| B, with filter | 35.5 MHz (5th) | −62.7 dBm (invisible below the floor of −42.8 dBm) | −13 dBm | complies |
| C | 117.9 MHz, 132.1 MHz (images) | no estimate (with only the sinc, +0.5 dBm and −0.4 dBm, lowered by the filter) | −13 dBm | decide by measuring |

What it shows:

- **The limits are absolute values, so the smaller the transmitter's output, the easier it is in dBc.** At 0.32 W, −13 dBm corresponds to −38 dBc, and at 50 mW (+17 dBm) −30 dBc is enough.
  Applying the −50 dBc of the "above 5 W" class as it is gives too strict a verdict
- First check that **the floor is well below the limit**. The floor of step 4 is −41.8 dBm (stand-in A), 28.8 dB below −13 dBm.
  Adding external attenuation raises the floor by the same amount, so keep the attenuation to where "the tinySA input is around −20 dBm"
- The low-pass filter lowers the 3rd harmonic by 50.7 dB and turns non-compliance into compliance. Even harmonics (14.2 MHz and so on) are absent from an ideal square wave, but appear when the duty cycle departs from 50 %.
  What remains at the 2nd harmonic with the filter is the original 2nd harmonic − 31.1 dB
- The attenuation of a real filter is shallower than calculated because of coupling between the coils (6-17). Even with 22 dB of calculated margin, measure to check

## Record table

The items of the document's "sample measurement results", arranged for home-built equipment. Fill the blanks with measured values.

| Item | What to write |
| --- | --- |
| Equipment under test | name (give home-built equipment one yourself), serial number ("none" if there is none) |
| Measured by, date | |
| Frequency, rated output, emission type | 7.1 MHz, 0.32 W, A1A |
| Carrier power | measured value [dBm] |
| Instrument | model, serial number, calibration (write "no calibration" for the tinySA Ultra), firmware version |
| External attenuator | attenuation [dB] and the value of `EXT GAIN` |

| Domain | Modulation | Measured frequency [MHz] | RBW | Measured value [dBm] | Ratio to carrier [dBc] | Limit | Complies |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Out-of-band domain | unmodulated | | 200 Hz | | | −10 dBm | |
| Spurious domain | A1A 25 baud | | | | | −13 dBm | |

- For the spurious domain, write **the single largest emission** with its frequency (the Ministry's measurement method). Also save the screen of each step
  (how to capture them on a PC is in [11-13](../../03-nanovna/11-spectrum-analyzer/13-pc-logging.md))
- Note under the table where it departs from the document (RBW 200 Hz, detection, 9 kHz–100 kHz measured with the AD3)

## Verification with LTspice (not applicable)

There is no new circuit, and the numbers were checked by arithmetic (`sim/09-spurious-practice.py`).

<details><summary>Results table</summary>

| Item | Value in the text | Arithmetic | Verdict |
| --- | --- | --- | --- |
| 100 µW, 50 µW | −10 dBm, −13 dBm | −10.0, −13.0 dBm | agrees |
| Power of +25 dBm, and the limits as ratios | 0.32 W, −35 dBc, −38 dBc | 0.316 W, −35.0, −38.0 dBc | agrees |
| W1 of the AD3 (1 V<sub>p</sub>, 1 kΩ) | 47.6 mV<sub>p</sub>, −16.4 dBm | 47.6 mV<sub>p</sub>, −16.4 dBm | agrees |
| 25 baud | dot 40 ms, 12.5 Hz, 30 WPM | 40 ms, 12.5 Hz, 30 WPM | agrees |
| 3rd, 5th, 7th harmonics of the square wave | +15.5, +11.0, +8.1 dBm | +15.46, +11.02, +8.10 dBm | agrees |
| 111th harmonic of the square wave (788.1 MHz) and its margin to the limit | −15.9 dBm, 2.9 dB | −15.91 dBm, 2.9 dB | agrees |
| 3rd and 5th after the filter | −35.1, −62.7 dBm | −35.11, −62.66 dBm | agrees |
| Floor (Figs. 1–4) | −61.8, −68.8, −51.8, −42.8 dBm | same | agrees |
| Sinc of the D/A images | −24.5, −25.4 dBc | −24.5, −25.4 dB | agrees |

</details>

The attenuation of the low-pass filter at 21.3 MHz (−50.72 dB) is the same value as `sim/17-qrp-harmonic-lpf.cir` (LTspice) of 6-17. The value at 35.5 MHz (−73.84 dB) was solved numerically with the same model.
The harmonics of the generator, the distortion inside the spectrum analyzer and the filter after the D/A conversion are properties of the instruments, outside the scope of SPICE.

## Sources

Original work. The measurement procedure follows, in my own words, JARD's [Measuring amateur radio equipment — spurious emissions and unwanted emissions (in Japanese)](https://www.jard.or.jp/warranty/kihondata/spurious_measurement_method.pdf)
(made on 2019-04-25). The limits, reference bandwidths and domain boundaries are from Appended Table No. 3 of the [Regulations for Radio Equipment (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000018), and
the measurement method from the appended table "Methods of measuring the strength of spurious emissions or unwanted emissions" of the public notice on the Ministry of Internal Affairs and Communications' Radio Use website
(read on 2026-12-09; it later began refusing automated access, so no link is given).
The values of the tinySA Ultra are from the official wiki pages for the [specification](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification),
[generator](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.SignalGenerator), [modulation](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.MODULATION),
[LEVEL (EXT GAIN)](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.LEVEL), [CALC (MAX HOLD)](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.CALC),
[limitations](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Limitations) and [Harmonic measurement](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.IMD)
(all checked on 2026-12-09).
