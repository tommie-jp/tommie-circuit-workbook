---
book: analog-discovery
chapter: 5
id: 5-8
title: The 9 MHz wall — measuring the NA itself with a through
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 757fc44a97cb1f2a1b5a2fad40a245d03f49c7d1
---

# 5-8 The 9 MHz wall — measuring the NA itself with a through

In 5-5 you measured a through (W1 connected directly to CH1 and CH2) at low frequencies and saw the effect of the sweep settings.
Here the same through is pushed **up to 10 MHz**. If the gain falls from 0 dB with no DUT in place,
what you see is not a DUT but **the input bandwidth of the AD3 itself**. Measuring the height of this "wall" is
the point of this exercise. This is the case **without the BNC adapter (wires on the 2×15 header)**; the specified bandwidth
of the AD3 is then 9 MHz @ −3 dB. With the BNC adapter the wall rises to 30 MHz+ @ −3 dB.

This exercise measures the input bandwidth of the AD3 (9 MHz) itself, so it sweeps beyond 3 MHz, up to 10 MHz. There is no DUT; W1 is simply connected straight to CH1 and CH2.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/08-9mhz-wall.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Through (reference) connection
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  M2: voltmeter 5,1 5,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

The same connection as in 5-5 (W1 directly to both CH1 and CH2), but the sweep is
extended to 10 MHz.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/08-9mhz-wall.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 straight to 1+ and 2+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 2+, 1-, 2-]
wires:
  - AD.W1 -- a5 yellow [v10, h30]
  - AD.1+ -- b5 orange [v10, h10, v116]
  - AD.2+ -- c5 blue [v10, h-10, v136]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
  - AD.2- -- -t10 black
```

</details>

Plug W1, 1+ and 2+ into the same column 5; GND, 1− and 2− all go to the top − rail. There are no parts and no power supply.
The signal goes up to 10 MHz, so it stays within the range of the breadboard (up to 10 MHz).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Amplitude 1 V |
| Network | Start 100 kHz, Stop 10 MHz, Log, Steps 101, Reference: Channel 1 |

Use the supplied wires (MTE wires). With the BNC adapter instead, the wall moves higher
(see 0-5).

Fig. 3 shows the effect of the wall as a time waveform. One point of the sweep, a sine wave at f<sub>BW</sub> = 9 MHz, is drawn with the input bandwidth
modeled as a first-order low-pass filter (τ (tau) = 1/(2π × 9 MHz) = 17.7 ns; π is pi). CH1 is the reference at 2.00 Vpp;
the trace that has passed the wall is 1/√2 of it, 1.41 Vpp, and its peak is 1/8 period late (111 ns ÷ 8 ≈ 13.9 ns).
This is what "−3 dB, −45°" looks like as a time waveform. The figure is a calculated screen assuming a first-order low-pass filter and differs a little from the shape of the real bandwidth.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/08-9mhz-wall.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 9 MHz the wall gives 0.71×, 13.9 ns (45°) late
time: 20ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 9MHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 17.68ns, range: 500mV/div}
cursors: [27.8ns, 41.7ns]
measure: [vpp, freq]
```

</details>

## Values to check

Calculated values. Modeling the oscilloscope input bandwidth of the AD as **a first-order low-pass filter with f<sub>BW</sub> ≈ 9 MHz**,
gain (dB) = −10 log₁₀(1 + (f/f<sub>BW</sub>)²),
phase = −arctan(f/f<sub>BW</sub>).

| Frequency | Gain | Phase |
| --- | --- | --- |
| 100 kHz | −0.00 dB (almost 0) | −0.6° |
| 1 MHz | −0.05 dB | −6.3° |
| 5 MHz | −1.17 dB | −29.1° |
| **9 MHz (f<sub>BW</sub>)** | **−3.01 dB** | **−45.0°** |
| 10 MHz | −3.49 dB | −48.0° |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/08-9mhz-wall.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 No DUT, still −3 dB and −45° at 9 MHz, the AD3 wall
x: Frequency Hz log 100k..10M
y:
  - Gain dB -4..0
  - Phase deg -60..0
lines:
  Gain dB: -10*log10(1+(x/9M)^2)
  Phase deg: -deg(atan(x/9M))
notes:
  - level -3dB
  - level -45deg
  - mark 1M
  - mark 5M
  - mark 9M
```

</details>

What it shows:

- **The gain falls from around 9 MHz with no DUT.** This is not a problem of the circuit under measurement:
  what you see is **the bandwidth of the AD3 input itself (with the supplied wires)**
- **This wall affects every measurement in Chapter 8.** 8-1 to 8-4 (breadboard parasitics) and
  5-22, 6-10 and 8-8 (up to 25–30 MHz) switch to the BNC adapter to push this wall
  higher (the default upper limit of Network is 25 MHz, 1/4 of the 100 MHz system clock)
- **When the f<sub>c</sub> of the DUT is close to 9 MHz, the measured value is the DUT and the AD bandwidth
  combined.** For a DUT in the 1–10 kHz range like 5-1 to 5-4 the difference is negligible, but
  in a measurement like 5-22, where the DUT itself reaches 25 MHz, this wall has to be taken out
  of the result

### Beyond the wall, measure with a VNA

Measure a filter with a cutoff frequency above 10 MHz with the S21 of a LiteVNA64, not with the AD. Calibration removes the cable and the fixture, so the wall does not appear. The screen for a seventh-order 28.4 MHz low-pass filter as an example is in a side note, [side note: 5-8 beyond the wall with a VNA (in Japanese)](../../../02-analog-discovery/05-network/08-9mhz-wall-vna/README.md).

## Verification with LTspice

The wall table (the equation of a first-order low-pass filter at 9 MHz) was checked by arithmetic: at 1 MHz −10 log(1 + (1/9)²) = −0.053 dB, −6.3°; at 5 MHz −1.17 dB, −29.1°; at 9 MHz −3.01 dB, −45.0°; at 10 MHz −3.49 dB, −48.0°. This agrees with the table in the text.

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The oscilloscope input bandwidth of the AD3 (9 MHz @ −3 dB on the header, 30+ MHz with the BNC adapter)
and the frequency range of Network are the values in Digilent's
[AD3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
The table and Figs. 3 and 4 are calculations assuming a first-order low-pass filter and differ a little from the shape of the real bandwidth
(the specification gives −0.5 dB at 2.9 MHz; the first-order model gives about −0.43 dB).
