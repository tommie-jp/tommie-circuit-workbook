---
book: nanovna
chapter: 11
id: 11-11
title: Zero span — looking along the time axis
tier: 200
source: 自作
board: BB
device: SA
ja: ebda0732bbd7eb88e466913237ef141d0466f916
---

# 11-11 Zero span — looking along the time axis

A spectrum analyzer normally sweeps the frequency and makes the horizontal axis frequency. **Set the span to 0, and with the frequency held at one point
only time advances, so the horizontal axis becomes time** (zero span). The screen shows how the size (envelope) of the signal that falls in the RBW window
at that frequency changes over time. The swing of AM, the length of a burst (a signal that starts and stops transmitting),
interference that grows strong periodically and so on can be seen in time while a frequency stays selected.

In this exercise the AM modulator of 9-7 of the circuits book, the same as in 11-7 (686 kHz, m = 0.3 at 1 kHz), is viewed in zero span,
m is read from the envelope, and it is matched against the dBc of the sidebands of 11-7. There is no schematic or wiring diagram
(the circuit is Fig. 1 of 9-7 of the circuits book, the connection of the tinySA is Fig. 1 of 9-29 of the same book, and the generator amplitude is the 1.88 V of 11-7).

## What zero span shows

- **RBW sets the speed of the envelope**. The RBW window passes only ±RBW/2 around the center, so to see a 1 kHz swing (sidebands at ±1 kHz)
  make the RBW well wider than 2 kHz. **With RBW at 200 Hz the sidebands fall outside the window, and the envelope becomes almost flat**
  (11-7 made it narrow to separate the sidebands. The aim is the opposite)
- **Use a linear unit for the vertical axis**. On a dBm scale the envelope of 1 + m sin is distorted asymmetrically up and down
  (at m = 0.3, +2.3 dB up and −3.1 dB down). Set `LEVEL` → `UNIT` to Vrms, and the envelope comes out as a sine wave as it is
  (the official AM page also says to view slow modulation in zero span with a linear unit)
- **The difference from an oscilloscope**: the oscilloscope of the AD3 views the 686 kHz square wave itself (and all its harmonics) in time (Fig. 3 of 9-7 of the circuits book).
  Zero span detects only what is inside the RBW window at 686 kHz, so the frequency can be selected. Move the center to 3 times, 2058 kHz, and
  only the envelope of the third harmonic is seen, with m the same 0.3 (the same reason as Fig. 2 of 11-7). The time variation of a weak signal next to a strong one
  can also be seen. In exchange, the waveform (phase) is unknown

## Instrument settings

The instrument is the tinySA Ultra. The audio is from the generator of 9-29 of the circuits book (1 kHz, 1.88 V). The oscilloscope, for comparison, is as in Fig. 3 of 9-7 of the same book.

| General name | Value | tinySA Ultra menu |
| --- | --- | --- |
| Center | 686 kHz (first find the carrier with the settings of Fig. 1 of 11-7, and set it with `MARKER -> CENTER`) | `FREQUENCY` → `MARKER -> CENTER` |
| Span | 0 (zero span) | `FREQUENCY` → `ZERO SPAN` |
| RBW | 10 kHz | `FREQUENCY` → `RBW` |
| Sweep time | 5 ms (5 periods of 1 kHz. The shortest that can be set changes with RBW and the model, rough guide) | `DISPLAY` → `SWEEP TIME` |
| Unit | Vrms, scale 1 mV/div (center at 9.85 mV) | `LEVEL` → `UNIT`, `SCALE/DIV` |
| Input attenuator | 20 dB (manual. The same reason as 11-7) | `LEVEL` → `ATTENUATE` |
| Trigger | NORMAL, level 11 mV, rising (UP) | `LEVEL` → `TRIGGER` |

- **Attenuator**: the internal AGC of the tinySA cannot follow fast swings, and thin needle-like peaks may appear on AM in zero span
  (official FAQ). As in 11-7, make "carrier − attenuation < −45 dBm". If they still appear,
  turn the AGC off as the official FAQ says (a setting deep in `CONFIG`)
- **Trigger**: starting the sweep where the envelope crosses 11 mV upward makes the screen stand still. Without a trigger, the phase of the envelope
  shifts every sweep and the trace drifts
- With the center exactly on the carrier, a wobble of about ±1 dB may appear (official FAQ). In that case shift the center by
  1/4 of the RBW (2.5 kHz)

## Instrument screen

The zero-span Vrms screen is drawn as a time-axis figure (a scope figure). **The screen you should see** (calculated values.
The loss of about 0.1 dB of the sidebands in the 10 kHz RBW window is in the table below).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/scope/11-zero-span.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 1 Zero-span envelope (Vrms), m 0.30
time: 500us/div
trigger: ch1 rising 9.846mV
ch1: {wave: sine 1kHz 2.93mV offset 9.846mV, range: 1mV/div, position: -9.846div}
measure: [vmax, vmin, freq]
```

</details>

- The vertical axis is the tinySA reading (the RMS value of the component in the RBW window). The 9.85 mV at the center is the size of the carrier alone (−27.1 dBm)
- The horizontal axis is time. Five periods of the 1 kHz swing fit in
- The trigger of the figure is at 9.85 mV (the center of the envelope). With the real trigger at 11 mV the wave of the same period also stands still (only the starting phase differs)

## Values to check

Calculated values (carrier −27.1 dBm = 9.84 mV rms, m = 0.3. The same values as 11-7).

| What to check | Expected value |
| --- | --- |
| Maximum and minimum of the envelope (Vrms) | 12.78 mV and 6.92 mV (ideally 9.84 × 1.3 = 12.79 and 9.84 × 0.7 = 6.89 mV) |
| Period of the envelope | 1 ms (1 kHz) |
| m read from the envelope = (max − min) ÷ (max + min) | 0.30 (0.297 in the RBW 10 kHz model) |
| With the unit set back to dBm | maximum −24.8 dBm, minimum −30.2 dBm (asymmetric up and down) |
| With RBW narrowed to 200 Hz | The envelope is almost flat. The m that can be read is 0.03 (the sidebands are outside the window) |
| With the center moved to 2058 kHz (3 times) | The size drops to about 1/3 (−9.7 dB), but m is the same 0.30 |

What it shows:

- If the m of the envelope and the m worked back from the dBc of the sidebands of 11-7 (2 × 10<sup>(−16.5/20)</sup> = 0.30) are the same,
  the same modulation has been seen on the time axis and on the frequency axis
- RBW is "the frequency resolution" and at the same time "the time resolution". A wide RBW passes fast changes, and
  a narrow RBW passes only slow changes (by the official specification, zero span at RBW 850 kHz measures bursts down to 50 µs correctly)

## Verification with LTspice

`sim/11-zero-span.cir` put a 686 kHz AM signal (13.91 mV<sub>p</sub>, m = 0.3, 1 kHz) through a model of the spectrum analyzer's detection
(brought down to I/Q at 686 kHz, narrowed by a first-order RC with its corner at half the RBW, and √(I² + Q²) taken as the RMS value),
and read the maximum and minimum of the envelope over 10–12 ms. The RBW model is a first-order RC, not the real filter shape of the tinySA (an assumption).

<details><summary>Results table</summary>

| RBW | Value in the text (max / min / m) | LTspice | Result |
| --- | --- | --- | --- |
| 10 kHz | 12.78 / 6.92 mV / 0.297 | 12.78 / 6.92 mV / 0.297 | Agrees |
| 200 Hz | almost flat, m = 0.03 | 10.14 / 9.55 mV / 0.030 | Agrees |

</details>

The carrier 9.84 mV rms (−27.1 dBm), the maximum and minimum converted to dBm (−24.8 and −30.2 dBm) and
the −9.7 dB of the third harmonic agree with arithmetic and the LTspice values of 11-7. The disturbance by the AGC is a property of the instrument, outside the scope of SPICE.

## Sources

Original work. The circuit is 9-7 of the circuits book, the connection is 9-29, and the generator amplitude for m = 0.3 is 11-7.
`ZERO SPAN`, `SWEEP TIME`, `UNIT` and the trigger are from the tinySA
[menu tree](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.MenuTree) and the
[Trigger page](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.TRIGGER), the zero-span cautions (AGC, shifting the center) from the
[FAQ](https://tinysa.org/wiki/pmwiki.php?n=Main.FAQ), viewing slow modulation in zero span with a linear unit from the
[AM page](https://tinysa.org/wiki/pmwiki.php?n=Main.AMModulation), and the 50 µs burst from the
[specification](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification) (all checked on 2026-11-14).
