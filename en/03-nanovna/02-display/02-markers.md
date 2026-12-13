---
book: nanovna
chapter: 2
id: 2-2
title: Four markers and how to read them
tier: 50
source: 自作
board: —
device: H4
ja: e4e5835d79dfcf898db7b9bf1a0b4dd28d5bb5f4
---

# 2-2 Four markers and how to read them

The NanoVNA can place **up to 4 markers** on the screen. Give a frequency, and
the reading at that point (dB, degrees and so on) appears in the table. Using an LC low-pass filter as the example,
practice reading the passband, the cutoff point and the stopband with the 4 markers.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

This exercise has no wiring diagram: it is about the screen and the PC software, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 1 MHz–200 MHz |
| Points | 201 |
| Calibration | not needed: this exercise checks ideal values |
| Display | S21 Log Mag, S11 Log Mag |

The DUT is a third-order LC low-pass of shunt C 68 pF – series L 180 nH – shunt C 68 pF
(the same idea as the one built in 6-1).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/02-markers.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-200M 201
title: Fig. 1 Four markers — where to read an LC low-pass
dut:
  - shunt C 68p
  - series L 180n
  - shunt C 68p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 30M
  - 69M
  - 90M
  - 150M
notes:
  - band 1M 69M
  - text 5M -60dB: Passband (up to 69 MHz)
  - text 72M -40dB: Marker 2 (69 MHz) is the −3 dB cutoff
```

</details>

- **Marker 1 (30 MHz)** — the passband. S21 is almost 0 dB
- **Marker 2 (69 MHz)** — the **cutoff frequency**, the point where S21 has dropped to −3 dB
  (the filter is matched, so S11 is also almost the same −3 dB)
- **Marker 3 (90 MHz)** — the transition band. S21 starts to fall steeply
- **Marker 4 (150 MHz)** — the stopband. S21 is strongly attenuated

## Values to check

| Marker | Frequency | S21 Log Mag | S11 Log Mag |
| --- | --- | --- | --- |
| 1 | 30 MHz | −0.11 dB | −15.91 dB |
| 2 | 69 MHz | −3.02 dB | −3.00 dB |
| 3 | 90 MHz | −9.62 dB | −0.50 dB |
| 4 | 150 MHz | −24.05 dB | −0.02 dB |

**That S21 and S11 are almost the same value (−3 dB) at marker 2 is no coincidence.**
In a lossless circuit, what passes through plus what bounces back always adds up to 100 %
(|S21|² + |S11|² = 1). The point where each is half (−3 dB each) is a rough guide to the cutoff
frequency.

## Verification with LTspice

`sim/02-markers.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Marker | Frequency | S21 / S11 in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| 1 | 30 MHz | −0.11 dB / −15.91 dB | −0.11 dB / −15.91 dB | Agrees |
| 2 | 69 MHz | −3.02 dB / −3.00 dB | −3.02 dB / −3.00 dB | Agrees |
| 3 | 90 MHz | −9.62 dB / −0.50 dB | −9.62 dB / −0.50 dB | Agrees |
| 4 | 150 MHz | −24.05 dB / −0.02 dB | −24.05 dB / −0.02 dB | Agrees |

</details>

At 69 MHz, |S21|² + |S11|² = 0.499 + 0.501 = 1 also agrees.

## Sources

Original work.

See also: [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スミスチャート), [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
