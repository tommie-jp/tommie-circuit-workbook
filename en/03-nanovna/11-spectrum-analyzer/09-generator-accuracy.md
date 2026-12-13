---
book: nanovna
chapter: 11
id: 11-9
title: Models that double as a signal generator — accuracy of the output
tier: 200
source: 自作
board: —
device: SA
ja: 11b93c63965b0fff18afbd4b8905e15caa404a80
---

# 11-9 Models that double as a signal generator — accuracy of the output

The tinySA **can also be a signal generator**. Switch to `MODE` → `Signal Generator`, and a sine wave comes out of the RF connector that was used for receiving
(tinySA Ultra. The Basic has two connectors, LOW and HIGH). It can be used to check radios and receivers, and as the generator for a scalar measurement
like 11-8. But **whether the displayed dBm actually comes out** cannot be known without checking with another instrument.
In this exercise it is set to 1 MHz, and the voltage is read with the oscilloscope of the Analog Discovery 3 (AD3) and the power and harmonics with Spectrum (FFT),
to match against the official specification. 1 MHz is chosen because it is a frequency the AD3 can check (10 MHz or below).

## Specification (tinySA Ultra generator)

The values of the official specification (not a rough guide; they are what is being checked).

| Item | Value |
| --- | --- |
| Sine-wave frequency | 100 kHz–800 MHz (Ultra+ 900 MHz). Above that, a square wave or an output with many spurs |
| Output level | −115 to −19 dBm, in 1 dB steps |
| Level accuracy | ±2 dB from −72 to −19 dBm, up to 800 MHz. Worse below −72 dBm |
| Harmonics | Below −40 dB from the fundamental (specification page). The generator page says −35 dB at maximum output, and below −50 dB at outputs below −35 dBm |
| Modulation | AM (depth 10–100 %), FM (deviation 1–300 kHz), burst |

- The output dBm is **the power going into a 50 Ω load**. If it is not terminated in 50 Ω, the voltage changes (open, it appears 2 times, +6 dB)
- The generator page gives the output range as −123 to −18 dBm, which disagrees with the specification page (−115 to −19 dBm).
  The accuracy is guaranteed from −72 to −19 dBm, so use it within this range

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/09-generator-accuracy.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 tinySA output terminated in 50 Ω, read on 1+ of AD3
parts:
  X1:
    type: device
    at: 1,2
    label: tinySA OUT
    pins: [RF, GND]
    turn: mirror
  RT: resistor 7,2 7,4 50
  X2:
    type: device
    at: 10,2
    label: AD3 Scope
    pins: [1+, 1-]
  GX: ground 4,5
  GT: ground 7,5
  GA: ground 9,5
wires:
  - X1.RF -- 7,2
  - 7,2 -| X2.1+
  - 7,4 -- 7,5
  - X1.GND -| 4,5
  - X2.1- -| 9,5
```

</details>

- RT is a BNC **feed-through 50 Ω terminator** (a commercial product). The signal comes from the SMA of the tinySA through an SMA-BNC adapter and a coax (BNC), and
  the terminator plugs straight into 1+ of the BNC adapter of the AD3. The input of the AD3 (1 MΩ) in parallel with 50 Ω has almost no effect
- This exercise has no wiring diagram. It uses no board; it just connects commercial adapters and a terminator

## Instrument settings

The instruments are the tinySA Ultra (used as a generator) and Scope and Spectrum of the AD3.

| Instrument | Setting | Menu / screen |
| --- | --- | --- |
| tinySA (generator) | Frequency 1 MHz, level −19 → −29 → −39 dBm, no modulation, output ON | `MODE` → `Signal Generator`, `FREQ`, `LEVEL`, `LOW OUTPUT` |
| AD3 Scope | CH1, DC coupling, 20 mV/div, 200 ns/div, Average 16 times (when reading −39 dBm) | Scope |
| AD3 Spectrum | CH1, 0–5 MHz, Window Flat-top, unit dBm | Spectrum |

## Instrument screen

**The waveform you should see** across the 50 Ω terminator when −19 dBm is put out.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/scope/09-generator-accuracy.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 −19 dBm is 70.96 mVpp in 50 Ω (1 MHz)
time: 200ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 1MHz -19dBm, range: 20mV/div}
measure: [vpp, rms, freq]
```

</details>

The screen when the same signal is viewed with Spectrum of the AD3. The harmonics are drawn at the upper limit of the specification (−35 dBc at maximum output)
(**a rough guide to the upper limit**. The real ones only need to be lower than this).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/09-generator-accuracy.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Fundamental −19 dBm, harmonic limit guide (−35 dBc)
device: ad3
sweep: 0-5MHz
samples: 32768
window: flattop
unit: dBm
ref: -10dBm
signal:
  - sine 1MHz -19dBm
  - sine 2MHz -54dBm
  - sine 3MHz -54dBm
markers: [1M, 2M, 3M]
```

</details>

## Values to check

Calculated values. A sine wave of P [dBm] in 50 Ω has V<sub>p</sub> = √(2 × 50 Ω × P). ±2 dB is 0.794–1.259 times in voltage.

| tinySA setting | Across 50 Ω (calculated value) | Range within ±2 dB (Vpp) |
| --- | --- | --- |
| −19 dBm | 35.48 mV<sub>p</sub> = 70.96 mVpp (25.09 mV rms) | 56.4–89.3 mVpp |
| −29 dBm | 11.22 mV<sub>p</sub> = 22.44 mVpp | 17.8–28.3 mVpp |
| −39 dBm | 3.55 mV<sub>p</sub> = 7.10 mVpp | 5.6–8.9 mVpp |

| What to check | Expected value |
| --- | --- |
| Fundamental on Spectrum (1 MHz) | −19 dBm ± 2 dB |
| Second and third harmonics | Below −54 dBm (−35 dBc) |
| Lowering the setting in 10 dB steps | The reading also drops in 10 dB steps (on the oscilloscope, by 1/√10 = 0.316 times each) |

What it shows:

- **The oscilloscope reaches down to about −39 dBm (7 mVpp)**. Below that the signal is buried in the noise of the AD3 (one step of 0.3 mV on the ±2.5 V input range).
  With Spectrum (FFT) the noise is spread over frequency, so −59 and −79 dBm can still be read as the same 1 MHz line,
  and whether it drops in 10 dB steps (the accuracy of the attenuator steps) can be followed down below −72 dBm
- **Remove the 50 Ω terminator and it reads about +6 dB high** (141.9 mVpp). The output of the generator is "the value when fed into 50 Ω";
  if the input of a receiver is not 50 Ω, the displayed dBm is not what goes into that input
- If it does not agree, suspect the connection first (terminator, loose adapters) rather than `EXT GAIN` (correction for outside attenuation and gain).
  If the deviation is more than 2 dB and constant, redo `LEVEL CAL` in `CONFIG` (calibration referenced to the CAL output)

### Checking by receiving on a radio

Set the generator to `MOD` → `AM` (1 kHz, depth 30 %) and tune it to a frequency of a medium-wave radio (for example, 1 MHz).
Connect a small loop of a few turns to the RF connector and bring it near the bar antenna of the radio, and a 1 kHz tone is heard.
Lower the level in 10 dB steps and compare the level at which the tone sinks into the noise to compare the sensitivity of two radios.
For the FM broadcast band use `MOD` → `FM` (deviation 75 kHz, 1 kHz). The radio wave from the loop is weak and the output is −19 dBm or less, but
**use it right next to the radio, and do not connect an antenna or an amplifier** (within the range of a very-low-power radio station).

## Verification with LTspice

`sim/09-generator-level.cir` received a source with 50 Ω output resistance (open-circuit voltage 70.96 mV<sub>p</sub>, which puts −19 dBm into 50 Ω) with
the 50 Ω terminator and the input of the AD3 (1 MΩ, 30 pF. The capacitance is an assumption), and read the voltage at 1 MHz.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Across the terminator (−19 dBm) | 35.48 mV<sub>p</sub> | −29.0005 dBV = 35.48 mV<sub>p</sub> | Agrees |
| Effect of the AD3 input (with and without 30 pF) | Almost no effect | Difference 0.0001 dB | Agrees |

</details>

The voltages for −29 and −39 dBm, the ±2 dB ranges and the 2 times (+6.02 dB) with the terminator removed are arithmetic.
The level accuracy and harmonics of the generator are properties of the instrument (specification values), outside the scope of SPICE.

## Sources

Original work. The range, accuracy, harmonics and modulation of the generator are from the
[tinySA Ultra specification](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification) and the
[Signal Generator page](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.SignalGenerator),
that the output comes out of the RF connector from the [technical description](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.TechnicalDescription),
and the menu names from the [menu tree](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.MenuTree) (all checked on 2026-11-14).
The dBm of Spectrum of the AD3 (referenced to 50 Ω) is from 4-1 of the Analog Discovery book.
