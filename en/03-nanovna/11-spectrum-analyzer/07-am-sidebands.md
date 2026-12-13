---
book: nanovna
chapter: 11
id: 11-7
title: Sidebands of AM modulation
tier: 200
source: 自作
board: BB
device: SA
ja: 70654032a5f53a52f0d4fc9a6e9da2ecf039554c
---

# 11-7 Sidebands of AM modulation

9-29 of the circuits book looked at the AM modulator of 9-7 of the same book (1 kHz audio mixed into the supply of a 555, carrier 686 kHz) on the
tinySA, and confirmed that sidebands stand at ±1 kHz on both sides of the carrier. This exercise goes further:
**read the modulation depth m from the height of the sidebands**. Make m deeper, from 0.08 to 0.3, watch the sidebands rise,
and confirm that **sidebands with the same dBc** also stand on both sides of the third harmonic (2058 kHz).
The same formula as 4-7 of the Analog Discovery book (the AM spectrum seen with an FFT analyzer) is used with a swept analyzer.

This exercise has no schematic or wiring diagram. The circuit is Fig. 1 of 9-7 of the circuits book, the connection of the tinySA (through Rsa 10 kΩ and
Csa 0.01 µF) is Fig. 1 of 9-29 of the same book as it is, and the breadboard is also used as it is.

This exercise looks at the spectrum on the tinySA, so it does not use an oscilloscope figure.

## Equations checked in this experiment

Swinging the amplitude of the carrier A cos ω<sub>c</sub>t (ω (omega), the angular frequency) by m with the audio cos ω<sub>m</sub>t gives

A (1 + m cos ω<sub>m</sub>t) cos ω<sub>c</sub>t = A cos ω<sub>c</sub>t + (mA/2) cos (ω<sub>c</sub> − ω<sub>m</sub>)t + (mA/2) cos (ω<sub>c</sub> + ω<sub>m</sub>)t

so the amplitude of one sideband is **m/2 times** that of the carrier. In dB,
**sideband − carrier = 20 log₁₀ (m/2)**, and read the other way, **m = 2 × 10<sup>(difference/20)</sup>**.

| m | Sideband − carrier (dBc) | Power of the two sidebands ÷ power of the carrier |
| --- | --- | --- |
| 0.05 | −32.0 | 0.1 % |
| 0.08 (9-29) | −28.0 | 0.3 % |
| 0.1 | −26.0 | 0.5 % |
| 0.3 (this exercise) | −16.5 | 4.5 % |
| 0.5 | −12.0 | 12.5 % |
| 1.0 | −6.0 | 50 % |

- The power of the two sidebands together is m²/2. Even at m = 1 only 1/3 of the whole carries the audio (the reason AM is inefficient)
- The output of the 555 is a square wave, so the same envelope (1 + m cos ω<sub>m</sub>t) is also applied to the third and fifth harmonics.
  **On both sides of a harmonic of any order, sidebands with the same dBc** stand at ±1 kHz

## Making the modulation deeper

m of 9-7 of the circuits book is the swing at PIN 8 ÷ the DC at PIN 8 (about 4.4 V). In the audio path of 9-29, 0.702 times the
amplitude set on the generator (output 50 Ω) reaches PIN 8 (1 kHz).

| Generator amplitude (1 kHz) | Swing at PIN 8 | m |
| --- | --- | --- |
| 0.5 V (9-29) | 0.35 V | 0.08 |
| 1.88 V | 1.32 V | 0.30 |

- At m = 0.3, PIN 8 swings between 3.1 and 5.7 V. This is above the lower supply limit of the TLC555 (2 V), and
  the generator current is about 6 mA (calculated value)
- Making m deeper than 0.5, the H of the 555 no longer rises as far as the supply where the voltage at PIN 8 has dropped, and
  the envelope distorts (rough guide). If sidebands at ±2 kHz (second-order distortion) start to appear, it is too deep

## Instrument settings

The instrument is the tinySA Ultra. The audio comes from the generator of 9-29 (W1 of the Analog Discovery 3 also works. Its output is 0 Ω, so
the swing at PIN 8 comes out about 15 % larger, 9-29). The oscilloscope is used only to look at the audio path of Fig. 2 of 9-29.

| General name | Value | tinySA Ultra menu |
| --- | --- | --- |
| Center and span | 686 kHz, 10 kHz (Fig. 1); 2058 kHz, 10 kHz (Fig. 2) | `FREQUENCY` → `CENTER` / `SPAN` |
| Points | 101 (1 point = 100 Hz. The ±1 kHz sidebands fall right on points) | `DISPLAY` → `SWEEP POINTS` |
| RBW | 200 Hz (well narrower than the 1 kHz sideband spacing) | `FREQUENCY` → `RBW` |
| Input attenuator | **20 dB (manual)** | `LEVEL` → `ATTENUATE` |
| Reference level | −20 dBm (Fig. 1), −30 dBm (Fig. 2) | `LEVEL` → `REF LEVEL` |
| AM measurement | Enter carrier 686 kHz, modulation 1 kHz (it changes several settings at once, so set the values above back afterwards) | `MEASURE` → `AM` |

- **Why the attenuator is set to 20 dB**: the internal AGC of the tinySA (automatic gain that widens the range of detection) cannot
  follow the fast swings of AM, and many lines that are not real may appear. The official description says
  "keep carrier − internal attenuation below −45 dBm". The carrier is about −27.1 dBm, so put in
  18 dB or more; a round 20 dB. The reading is corrected for the attenuation, so it does not change
- The noise floor at RBW 200 Hz and 20 dB attenuation is about −103.8 dBm (converted from −102 dBm @ 30 kHz, 11-2)
- With a narrow RBW the sweep is slow (several seconds per sweep). If the sidebands look unsteady, use averaging in `TRACE` → `CALC`

## Instrument screen

**The screen you should see** at m = 0.3 (calculated values).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/07-am-sidebands-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 1 Sidebands at m 0.3 are 16.5 dB down (686 ± 1 kHz)
device: tinysa-ultra
unit: dBm
center: 686kHz
span: 10kHz
points: 101
rbw: 200Hz
atten: 20dB
ref: -20dBm
signal:
  - sine 686kHz -27.1dBm
  - sine 685kHz -43.6dBm
  - sine 687kHz -43.6dBm
markers: [686k, 685k, 687k]
```

</details>

- Marker 1 is the carrier, 2 and 3 are the lower and upper sidebands. The two are the same height (the sign of AM that swings only the amplitude.
  If the heights differ, the frequency is swinging too = FM is mixed in)
- Compared with Fig. 4 of 9-29 (m = 0.08, sidebands −55.1 dBm), only the sidebands rise by 11.5 dB, and the carrier does not change

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/07-am-sidebands-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 Same −16.5 dBc sidebands around 2058 kHz (x3)
device: tinysa-ultra
unit: dBm
center: 2058kHz
span: 10kHz
points: 101
rbw: 200Hz
atten: 20dB
ref: -30dBm
signal:
  - sine 2058kHz -36.8dBm
  - sine 2057kHz -53.3dBm
  - sine 2059kHz -53.3dBm
markers: [2058k, 2057k, 2059k]
```

</details>

- The sideband spacing does not triple; it stays ±1 kHz (set by the audio frequency). The dBc is the same too
- This also tells it apart from FM, where the sideband spacing triples (4-8 of the Analog Discovery book)

## Values to check

Calculated values (LTspice. The carrier height is the same as in 9-29, received in 50 Ω through 10 kΩ + 0.01 µF).

| What to check | m = 0.08 (generator 0.5 V) | m = 0.3 (generator 1.88 V) |
| --- | --- | --- |
| Carrier 686 kHz | −27.1 dBm | −27.1 dBm (does not change) |
| Sidebands 685, 687 kHz | −55.1 dBm (−28.0 dBc) | −43.6 dBm (−16.5 dBc) |
| Third harmonic 2058 kHz | −36.8 dBm | −36.8 dBm |
| Its sidebands 2057, 2059 kHz | −64.8 dBm (−28.0 dBc) | −53.3 dBm (−16.5 dBc) |
| m worked back from the sideband difference | 2 × 10<sup>(−28.0/20)</sup> = 0.080 | 2 × 10<sup>(−16.5/20)</sup> = 0.30 |

What it shows:

- **m can be read from the dBc of the sidebands**. Match the m worked back from the measured difference against the swing at PIN 8 ÷ DC read on the oscilloscope
  (Fig. 2 of 9-29). If they do not agree, measure the DC at PIN 8 (assumed 4.4 V) again with a multimeter
- The carrier height is the same for both values of m. Only the sidebands carry the audio information
- The Spectrum of the Analog Discovery (FFT analyzer, 4-7) can also see 686 kHz. The difference from a swept analyzer is that an FFT analyzer
  sees all the lines at once in one capture, so it copes well with the wobble of the modulation, while a swept analyzer is slow per sweep when the RBW is narrowed
  but can look up to 800 MHz with the same procedure (11-1)

## Verification with LTspice

`sim/07-am-sidebands.cir` took the square wave at PIN 3 (686 kHz, duty cycle 52 %, High = 4.4 V × (1 + m sin 2π·1 kHz·t), π (pi)),
received it in 50 Ω through Rsa and Csa, and read orders 685–687 and 2057–2059 with `.four` (fundamental 1 kHz, up to order 2060).
Taking the High of the 555 output as the voltage at PIN 8 is an assumption (the CMOS output of the TLC555). m takes two values, 0.08 and 0.3.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Carrier 686 kHz | −27.1 dBm | −27.13 dBm (same for both m) | Agrees |
| Sidebands (m = 0.08) | −55.1 dBm | −55.09 dBm | Agrees |
| Sidebands (m = 0.3) | −43.6 dBm | −43.61 dBm | Agrees |
| Third harmonic 2058 kHz | −36.8 dBm | −36.81 dBm | Agrees |
| Its sidebands (m = 0.08 / 0.3) | −64.8 / −53.3 dBm | −64.77 / −53.29 dBm | Agrees |
| Lines at ±2 kHz (684, 688 kHz) | Do not appear | −168 dBm or below (the level of numerical error) | Agrees |

</details>

The relation between generator amplitude and m (0.702 times, m = 0.30 at 1.88 V) and the noise floor (−103.8 dBm) agree by arithmetic.
That the AGC of the tinySA is upset by AM (official description) is a property of the instrument, outside the scope of SPICE.

## Sources

Original work. The circuit is 9-7 of the circuits book, and the connection of the tinySA and the divider of the audio path are 9-29. The AM formula is the same as
4-7 and 3-13 of the Analog Discovery book. The rule for the attenuation when looking at AM on the tinySA (carrier − attenuation < −45 dBm) is from the
[official AM page](https://tinysa.org/wiki/pmwiki.php?n=Main.AMModulation), and `MEASURE` → `AM` from the
[official Measure menu page](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.MEASURE) (checked on 2026-11-14).
The supply range of the TLC555 is from the [TI datasheet](https://www.ti.com/lit/ds/symlink/tlc555.pdf).
