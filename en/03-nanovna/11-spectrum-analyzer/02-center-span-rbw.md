---
book: nanovna
chapter: 11
id: 11-2
title: Center, span, RBW and reference level
tier: 100
source: 自作
board: —
device: SA
ja: c18b2e0206f512eb442dab6d144d998ffad0485e
---

# 11-2 Center, span, RBW and reference level

Four words decide the screen of a spectrum analyzer. **Center frequency and span** (or start and stop)
set the horizontal axis, **RBW** sets "how close a neighboring signal can be and still be told apart", and the **reference level**
sets the top of the vertical axis. Using one sine wave made with the Wavegen of the Analog Discovery
as the subject, first check how to set the horizontal and vertical axes, then change RBW and watch the noise floor
move.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/02-center-span-rbw.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Wavegen 1 MHz sine through a resistor into the tinySA
parts:
  X1:
    type: device
    at: 1,2
    label: Analog Discovery
    pins: [W1, GND]
    turn: mirror
  R1: resistor 5,2 7,2 1k
  X2:
    type: device
    at: 9,2
    label: tinySA
    pins: [RF, GND]
  GA: ground 4,4
  GM: ground 8,4
wires:
  - X1.W1 -| 5,2
  - 7,2 -| X2.RF
  - X1.GND -| 4,4
  - X2.GND -| 8,4
```

</details>

- Set W1 to a 1 MHz sine wave with an amplitude of 1 V<sub>p</sub>. With R1 (1 kΩ) in series
  down into the 50 Ω input of the tinySA, the load seen by the Wavegen is 1 kΩ + 50 Ω ≈ 1.05 kΩ,
  and the current that flows is 1 V ÷ 1.05 kΩ ≈ 0.95 mA. **This is small enough compared with the guaranteed drive current of the Wavegen, 10 mA
  (README)**, so this alone keeps it safe. There is no need to add a
  pad (attenuator) as in 0-3. The rule of 0-3 is **put an attenuator in only when the signal level is
  close to the input limit**
- The voltage reaching the tinySA is 1 V × 50/(1000+50) ≈ 47.6 mV<sub>p</sub>. As power into 50 Ω
  this is **about −16.4 dBm** (calculated value). It is more than 16 dB below the input limit of the tinySA Ultra (11-1, about
  +0 dBm with automatic attenuation), so it is safe

## Wiring diagram

There is only one 1 kΩ resistor at 1 MHz, so it may be built on a breadboard (3 MHz or below).
Connect cables to W1 and GND of the Wavegen of the AD3, and to RF and GND of the tinySA.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/breadboard/02-center-span-rbw.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 R1 on a breadboard (W1 to the tinySA)
board: half
parts:
  R1: resistor b5 b10 1k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1]
  SA:
    type: device
    at: top
    label: tinySA
    pins: [RF, GND]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow
  - SA.RF -- a10 orange
  - SA.GND -- -t12 black
```

</details>

- The current through the breadboard is about 0.95 mA, within the range of a breadboard (200 mA per hole)
- **Connect ground first**, and when disconnecting, remove it last

## Instrument settings

The instrument is the tinySA Ultra. The signal source is the Wavegen W1 of the Analog Discovery 3 (AD3) (a 1 MHz sine wave with an amplitude of 1 V), and the oscilloscope is not used (an exercise that looks at frequency).

General names and the corresponding menus of the tinySA Ultra (assuming TinySA4 firmware).

| General name | Value | tinySA Ultra menu |
| --- | --- | --- |
| Center frequency (Center) | 1 MHz | `FREQUENCY` → `CENTER` |
| Span (Span) | 200 kHz | `FREQUENCY` → `SPAN` |
| RBW | 100 kHz → 10 kHz (compare the two) | `FREQUENCY` → `RBW` |
| Reference level (Ref Level) | 0 dBm, SCALE/DIV 10 dB/div | `LEVEL` → `REF LEVEL`, `LEVEL` → `SCALE/DIV` |
| Input attenuator | 0 dB (automatic is fine) | `LEVEL` → `ATTENUATE` |

Instead of center and span, start and stop (`FREQUENCY` → `START` / `STOP`) can set the same
range. 900 kHz–1.1 MHz (Start/Stop) and 1 MHz, 200 kHz
(Center/Span) give the same screen.

## Values to check

Calculated values. The change of the noise floor when RBW changes follows the relation common to swept spectrum analyzers,
**making RBW 1/n lowers the noise floor by 10 log₁₀(n) dB**
(the narrower the RBW band, the less thermal noise power falls into it).

| Setting | How it looks (calculated value, theory) | What it shows |
| --- | --- | --- |
| Level of the 1 MHz signal | about −16.4 dBm (calculated value from the schematic. For the measured value, record the reading of your own tinySA) | If center and span are right, the peak of the signal stands in the middle of the screen |
| RBW 100 kHz → 10 kHz (1/10) | The noise floor drops by 10 log₁₀(10) = **10 dB**. The height of the signal peak hardly changes | The narrower the RBW, the easier small signals are to see (the main subject of 11-3) |
| Sweep time when RBW is made 1/10 | As a rough guide it grows **about 100 times** (a swept analyzer roughly follows sweep time ∝ span / RBW². For the actual value of the tinySA, read the display on the screen) | The trade-off that higher resolution is slower |
| Lowering the reference level to −20 dBm | The signal peak moves toward the top of the screen (only the vertical axis is fitted to the signal; the measured value itself does not change) | The reference level is a setting for readability and has no effect on the signal level |

## Verification with LTspice

`sim/02-center-span-rbw.cir` solved Fig. 1 (the 1 MHz, 1 V amplitude of the Wavegen brought down through 1 kΩ into the 50 Ω of the tinySA). The source is an ideal voltage source (not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Voltage reaching the tinySA | about 47.6 mV<sub>p</sub> | 47.6 mV (−26.44 dB re 1 V) | Agrees |
| Power | about −16.4 dBm | V² / (2 × 50 Ω) = 22.7 µW = −16.4 dBm | Agrees |
| Wavegen current | about 0.95 mA | 0.95 mA | Agrees |

</details>

The noise floor 10 log₁₀ 10 = 10 dB when RBW is made 1/10, and the sweep time about 100 times longer (∝ 1/RBW²), agree by arithmetic. The actual value of the noise floor is a property of the instrument and outside the scope of SPICE.

## Sources

Original work. The menu names of the tinySA Ultra are from the official wiki,
[Frequency menu](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.FREQ) and
[Level menu](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.LEVEL) (checked on 2026-09-27).
The names of the Wavegen and the rough guide to its drive current are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).
