---
book: circuits
chapter: 6
id: 6-3
title: Homemade transformer — measuring the turns ratio
tier: 100
board: BB
source: 自作
era: 古
ja: 9b39a6e4bb2aa63d27ee2b1daf646bea68f175ef
---

# 6-3 Homemade transformer — measuring the turns ratio

6-1 used a ready-made transformer, but a transformer is really nothing more than two coils wound on the same iron core
(or magnetic material). You wind enameled wire yourself on a ferrite toroidal core (a doughnut-shaped magnetic core, taken
from a junk switching power supply or sold for noise suppression), and check with your own hands that the voltage ratio
follows the number of turns you wound. The transformer wound for the Joule thief of 5-5 is made the same way.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/circuit/03-diy-transformer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Checking the turns ratio with a homemade transformer
parts:
  V1: sine 2,1.25 2,2.75 2
  T1: transformer 4,2 15t-45t
  G1: ground 2,2.75
  VM1: voltmeter 6,1.25 6,2.75
wires:
  - 2,1.25 -| T1.A1
  - 2,2.75 -| T1.A2
  - T1.B1 -| 6,1.25
  - T1.B2 -| 6,2.75
style:
  grid: on
  pitch: 1.2
```

</details>

- Wind 15 turns on the primary (A1-A2) and 45 turns on the secondary (B1-B2). Unlike an iron core, a ferrite core works
  well at high frequencies, so do not use the mains frequency. Feed the primary with a 5 kHz sine wave of 2 V amplitude
  from a function generator (such as Wavegen of the Analog Discovery). The amplitude is kept within low-voltage AC and small
  enough not to saturate the core
- On the secondary, VM1 (an AC voltmeter) only measures the voltage. No load is connected. You measure it open because a
  load current shifts the voltage ratio by the drop across the winding resistance, and the turns ratio itself becomes hard
  to see
- The expected voltage ratio is 45 / 15 = 3 times. For 2 V (amplitude) on the primary, the secondary is ideally 6 V
  (amplitude). A hand-wound coil, however, can have loose turns, or parts of the core that the winding does not cover.
  Then part of the flux made by the primary leaks out without passing through the secondary (leakage flux).
  The rough fraction of the flux that passes through both windings is called the coupling coefficient k, and with leakage
  k < 1. If the measured ratio comes out a little below 3, you can put it down to the leakage flux of a homemade winding
- The 15-turn primary has a small inductance, and at 5 kHz its reactance (something like a resistance to AC) can be only
  a few Ω to a few tens of Ω (a rough guide that depends on the core). The signal source cannot supply enough current and
  its amplitude drops, so measure the primary voltage at A1-A2 as well, not from the setting of the signal source, and take
  the ratio from the two measured values. If it drops too much, raise the frequency

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/breadboard/03-diy-transformer.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 W1 drives the primary, Scope sees both windings
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 (Wavegen W1 and GND)
    pins: [W1, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 1-, 2+, 2-]
  T1: transformer a5(A1) a8(A2) a13(B1) a16(B2)
wires:
  - AD.W1 -- b5 yellow
  - AD.GND -- b8 black
  - SC.1+ -- d5 blue
  - SC.1- -- d8 black
  - SC.2+ -- d13 green
  - SC.2- -- d16 black
notes:
  - text below: Primary in columns 5 and 8, secondary in 13 and 16, no wire between
```

</details>

- The four pins of T1 are the ends of the hand-wound wire themselves (ends with the enamel coating scraped off, made into
  wires that can be inserted into the breadboard). Insert A1 and A2 of the primary into columns 5 and 8, and B1 and B2 of
  the secondary into columns 13 and 16 (as in 6-1)
- The drive is Wavegen W1 of the AD3 (a 5 kHz sine wave of 2 V amplitude). Connect W1 (yellow) to the column of A1 of the
  primary (column 5), and GND of the AD3 (black) to the column of A2 of the primary (column 8). Wavegen of the AD3 can
  supply up to 30 mA, and its output is about 0 Ω.
  The 15-turn winding has a small reactance at 5 kHz, so when the primary current exceeds the 30 mA of W1, raise the
  frequency or lower the amplitude (as noted in the text). The current through the breadboard is 30 mA or less, within
  the 200 mA range
- 1+ (blue) and 1− (black) of Scope go to the columns of A1 and A2 of the primary (`d5` and `d8`), and 2+ (green) and
  2− (black) to the columns of B1 and B2 of the secondary (`d13` and `d16`).
  GND is at one point only, on the primary side, and the secondary side is not connected to it (as in 6-1). The Supplies
  power supply is not used

## Instrument settings

The oscilloscope is Scope of the Analog Discovery 3 (AD3), because this exercise compares the amplitude of a 5 kHz sine
wave on the primary and the secondary, far below 10 MHz.
W1 is a 5 kHz sine wave of 2 V amplitude (offset 0 V). In Scope, CH1 is the primary and CH2 the secondary, and the
trigger is the rising edge of CH1 at 0 V.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Sine, 5 kHz, amplitude 2 V, offset 0 V |
| Scope CH1 (primary, columns 5 and 8) | DC (or AC), 1 V/div |
| Scope CH2 (secondary, columns 13 and 16) | DC (or AC), 2 V/div |
| Time | 50 µs/div (microseconds, 2.5 periods of 5 kHz) |
| Trigger | CH1, rising, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/scope/03-diy-transformer.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Primary (CH1) 2 V, secondary (CH2) 6 V — ratio 3
time: 50us/div
trigger: ch1 rising 0V
ch1: {wave: sine 5kHz 2V, range: 1V/div}
ch2: {wave: sine 5kHz 6V, range: 2V/div}
cursors: [50us, 150us]
measure: [vpp, freq]
```

</details>

Fig. 3 is the **ideal** waveform with coupling coefficient k = 1: CH1 is 4 Vpp (4 divisions) and CH2 is 12 Vpp
(6 divisions). They move in the same direction, and the secondary is 3 times as high as the primary.
With the cursors on a peak (X1, 50 µs) and a trough (X2, 150 µs), you read ±2 V on the primary and ±6 V on the secondary.
A homemade transformer gives a smaller secondary, about 5.0–5.8 V (the rough guide under "Values to check" below).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| T1 | Homemade transformer (hand-wound on a ferrite toroidal core) | 15 turns primary, 45 turns secondary (turns ratio 1:3) |
| — | Signal source | Wavegen W1 of the AD3 (5 kHz sine wave of 2 V amplitude) |
| — | Instrument | Scope of the AD3, 1+/1− (primary) and 2+/2− (secondary) |
| VM1 | AC voltmeter (the oscilloscope of the Analog Discovery. A multimeter that measures 5 kHz correctly may also be used on its AC range) | — |

## Values to check

The table lists the calculated values for the ideal case (coupling coefficient k = 1) next to the rough values a homemade
coil tends to give.

How to measure: with the oscilloscope of the Analog Discovery, put CH1 on the primary (A1-A2) and CH2 on the secondary
(B1-B2), and read both amplitudes.
The AC range of many multimeters is accurate only up to a few hundred Hz, so at 5 kHz the oscilloscope is more reliable.
A multimeter shows the RMS value (1/√2 of the amplitude).

| Measure | Ideal value (calculated) | Rough value for a homemade transformer | What it tells you |
| --- | --- | --- | --- |
| Amplitude of the primary (A1-A2) | 2.0 V (setting of the signal source) | 2.0 V or less | If the reactance of the primary is small, it drops below the setting of the signal source. Take the ratio from this measured value |
| Amplitude of the secondary (B1-B2) | 6.0 V (= 2 V × 45/15) | about 5.0–5.8 V (k ≈ 0.85–0.95 as a rough guide) | The part missing from the turns ratio is the leakage flux |
| Voltage ratio (secondary / primary) | 3.00 | about 2.5–2.9 | The closer to the turns ratio (3.00), the better the coupling |
| After rewinding the turns tightly against the core | — | The ratio gets closer to 3.00 | Evidence that the coupling coefficient went up |

If you wind only the primary on the same core and no secondary (a single coil), the voltmeter on the secondary side stays
at 0 V. With no winding for the flux to pass through, no voltage is produced.
This too is a check that is easy to try precisely because the transformer is homemade.

## Verification with LTspice

In LTspice (primary 78.75 µH and secondary 709 µH from A<sub>L</sub> = 350 nH/turn²; winding resistances of 0.1 Ω on the
primary and 0.5 Ω on the secondary are assumed; not measured),
the voltage ratio with the secondary open is 3 × k: for k = 0.85, 0.9, 0.95 and 1 it is 2.55, 2.70, 2.85 and 3.00. This
agrees with "2.5–2.9" in the table.
The reactance of the primary is only 2.5 Ω at 5 kHz, so if the signal source has an output resistance of 1 Ω, the primary
drops from 2 V to about 1.83 V, and the secondary is 4.7–5.2 V (k = 0.85–0.95).
With an output resistance of 0.1 Ω, the primary is about 2.0 V and the secondary 5.1–5.7 V, the values in the table. This
is why the procedure above takes the ratio from the measured primary value
(the deck is `sim/03-diy-transformer.cir`).

## Sources

Original work.

See also: [Transformer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/変圧器), [Lessons In Electric Circuits Vol. II, Chapter 9 (Transformers)](https://www.ibiblio.org/kuphaldt/electricCircuits/AC/AC_9.html)
