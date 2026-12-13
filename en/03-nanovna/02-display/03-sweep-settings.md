---
book: nanovna
chapter: 2
id: 2-3
title: Sweep settings — start, stop, center, span
tier: 50
source: 自作
board: —
device: H4
ja: c35fdbae1de2fe7ba212d107ecb7a868e57a717f
---

# 2-3 Sweep settings — start, stop, center, span

The sweep range of the NanoVNA can be entered either as **start and stop** or as **center and span**.
Either way gives the same row of points, so use whichever suits the purpose.

## Conversion formulas

```text
start = center − span / 2
stop  = center + span / 2

center = (start + stop) / 2
span   = stop − start
```

For example, when adjusting an antenna for the 144 MHz band (7-2), entering **center 144 MHz,
span 20 MHz** gives the same range as start 134 MHz, stop 154 MHz.
When you are "chasing the resonance", center and span are easier to handle: you can change only the width
while keeping the resonant frequency in the middle.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

This exercise has no wiring diagram: it is about the screen and the PC software, and there is no circuit to build.

| Entry | Value |
| --- | --- |
| Entered as center and span | center 144 MHz, span 20 MHz |
| Converted to start and stop | 134 MHz–154 MHz |
| Points | 101 |
| Calibration | not needed: this exercise checks ideal values |

The fence in this textbook takes only the start–stop form, so a range thought of as center and span
is converted to start–stop before it is written.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/03-sweep-settings.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 134M-154M 101
title: Fig. 1 Center 144 MHz, span 20 MHz as start–stop
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 134M
  - 144M
  - 154M
notes:
  - text 135M -40dB: Marker 2 is the center, 144 MHz (middle of the 20 MHz span)
```

</details>

## Values to check

| Entry | Start | Stop | Frequency of the center marker |
| --- | --- | --- | --- |
| center 144 MHz, span 20 MHz | 134 MHz | 154 MHz | 144 MHz |
| start 134 MHz, stop 154 MHz | 134 MHz | 154 MHz | 144 MHz (agrees with the calculation) |

**Changing the number of points does not change the center or the span.** The number of points only decides how many points
are placed inside the range (points and resolution are covered in 1-13).

## Verification with LTspice (not applicable)

This exercise converts between center/span and start/stop, and there is no circuit to calculate. 144 − 20/2 = 134 MHz, 144 + 20/2 = 154 MHz (arithmetic). The 0 Ω thru of Fig. 1 is solved at 134, 144 and 154 MHz in `sim/03-sweep-settings.cir`: S21 = 0.00 dB and S11 below the detection limit, which agrees with the figure.

## Sources

Original work.

See also: [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical)), [NanoVNA V2 Official Site](https://nanorfe.com/nanovna-v2.html)
