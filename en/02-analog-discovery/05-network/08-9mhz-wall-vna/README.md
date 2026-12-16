---
title: "Side note: 5-8 beyond the wall with a VNA — a seventh-order 28.4 MHz low-pass filter"
ja: cdfc71320260d0e9d2aecdc9c6a253b2e3383630
---

# Side note: 5-8 beyond the wall with a VNA — a seventh-order 28.4 MHz low-pass filter

A side note to [5-8 The 9 MHz wall — measuring the NA itself with a through](../08-9mhz-wall.md). It is not an exercise, so it does not appear in the contents or the progress table.

When a filter above 9 MHz is measured with Network of the AD, the AD's own wall is added to the response of the DUT, and the true cutoff frequency cannot be known.
Measure a filter with a cutoff frequency above 10 MHz with S21 of the LiteVNA64 (50 kHz–6.3 GHz). Without relying on the 2×15 header of the AD,
insert the DUT between CH0 and CH1 in an SMA fixture, calibrate, and then sweep. The calibration removes the share of the cables and the fixture, so the wall does not appear.

As an example, look at a seventh-order low-pass filter with a cutoff frequency of 28.4 MHz (6-1, 03-nanovna/06-filters/01-lc-lowpass.md).
With the AD the 9 MHz wall acts first, and this −3 dB point (28.4 MHz) cannot be read. The VNA shows both the −3 dB point and the stopband.
The screen you should see (ideal model, not a measurement).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/08-9mhz-wall-vna/vna/README.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 1M-100M 201
title: Fig. 1 7th-order 28.4 MHz low-pass, beyond the 9 MHz wall
dut:
  - shunt C 47p
  - series L 330n
  - shunt C 200p
  - series L 560n
  - shunt C 200p
  - series L 330n
  - shunt C 47p
traces:
  - S21 logmag
markers:
  - 9M
  - 28.4M
  - 100M
```

</details>

The figure reads 0.00 dB at 9 MHz (the value without the wall), −3.0 dB at 28.4 MHz and −74 dB at 100 MHz.

## Verification with LTspice

For the seventh-order low-pass filter (28.4 MHz), S21 of the 50 Ω system (= 2 V(out) / V(src)) was read with `sim/08-9mhz-wall.cir` of the exercise (ideal L and C).

| Frequency | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| 9 MHz | 0.00 dB | −0.00 dB (S21) | Agrees |
| 28.4 MHz | −3.0 dB | −2.99 dB | Agrees |
| 100 MHz | −74 dB | −74.4 dB | Agrees |
| −3 dB point | 28.4 MHz | 28.42 MHz | Agrees |
