---
book: etc
chapter: 4
id: 4-2
title: Looking at the mixer by simulation — conversion gain, impedance and FFT
tier: 300
source: 自作
board: —
ja: 15b8437dfc7ceeb77a224db48bdfb13ca5f481ef
---

# 4-2 Looking at the mixer by simulation — conversion gain, impedance and FFT

Results of analyzing the mixer of [4-1](01-mixer.md) with ngspice. It looks at the frequency response of the conversion gain, the IF passband,
the dependence on LO power and G2 bias, the input and output impedances, the FFT of the output, and the input-output characteristic.

> [!WARNING]
> There was no SPICE model of the 3SK291, so these are values on a **stand-in model**. The gain, the best G2 and P1dB
> change on hardware. The main points of the conversion gain (LO +7 dBm, with and without R7) were also analyzed in LTspice and agreed with ngspice within 0.1 dB
> ("What was cross-checked" in [3-3](../03-mixer-2sc1815/03-compare.md)). Once measured on hardware, overlay the data on the figure's fence with `data:`.

This exercise has no wiring diagram, Analog Discovery 3 or oscilloscope figure — it only looks at simulation results and has no circuit to build (the circuit to build is the figure in 4-1).

## How it was analyzed

- Tool: ngspice 42. The netlist uses only standard SPICE elements and can also be read by LTspice
  (the conversion gain was cross-checked at 2 points, 3-3). It is in `sim/mixer.cir`
- Stand-in model of the 3SK291: two Level 1 N-channel MOSFETs in series (M1 on the G1 side, M2 on the G2 side)
- Values fitted to the datasheet (sources in 4-1): |Yfs| = 26 mS at VDS = 6 V, VG2S = 4.5 V, ID = 10 mA,
  Ciss = 2 pF, Crss = 0.016 pF
- **Assumed values** (no source): threshold 0.4 V, λ (lambda) = 0.03, the capacitance on the G2 side, the dimensions of M2
- Ceramic filter: replaced by a 3rd-order LC ladder of 1.5 kΩ, bandwidth about 12 kHz, Q about 1500
  (not a model of the real part number; its stopband is far deeper than the real one)
- Conditions: RF −30 dBm, LO +7 dBm (both are available power into 50 Ω, and **both LO and RF are sine waves**; no analysis was done with a square-wave LO), LO = RF + 455 kHz. Transient analysis of 1.4 ms, FFT of the last 1 ms
- Conversion gain = the 455 kHz power at IF OUT (50 Ω load) − the available RF power. The reference is the voltage a matched 50 Ω source makes at the port, so the roughly 6 dB loss from the divider with the 51 Ω on the RF side is not included (taking the EMF of the signal source as the reference, it comes out 6 dB smaller). The values recompared under the same conditions as the one-transistor and differential-pair mixers are in "Why the gain of the 3SK291 is small" in [3-3](../03-mixer-2sc1815/03-compare.md)
- The input and output impedances are from a small-signal AC analysis at the bias point (the time variation with the LO applied is not included)
- To reproduce: run `main2.py` and `ac.py` in `sim/`, and write the point lists below with `export_points.py`

## Summary of results

| Item | Value |
| --- | --- |
| Conversion gain (LO +7 dBm) | **+1.4 dB** (±0.1 dB over the whole medium-wave range 0.53–1.6 MHz; only 0.53 MHz is +1.5 dB) |
| Conversion gain (LO 0 / +4 / +10 dBm) | −4.1 / 0.0 / +2.2 dB |
| IF bandwidth (−3 dB) | 449.5–461.1 kHz (width about 11.6 kHz; **set by the filter model**) |
| Image (RF = LO + 455 kHz) | **same gain** as the wanted signal (image rejection 0 dB) |
| Input impedance of RF IN | 51 Ω (return loss 40 dB, VSWR 1.02). Flat over frequency |
| Input impedance of LO IN | 50.7 Ω (return loss 43 dB, VSWR 1.01). Flat over frequency |
| Output impedance of IF OUT (455 kHz) | 50.2 − j5.2 Ω (return loss 25.7 dB, VSWR 1.11) |
| Range of IF OUT with return loss of 10 dB or more | 452.5–458.5 kHz |
| Input P1dB (model) | about 0 dBm (the gain drops by 1.5 dB at RF 0 dBm). The model is optimistic |

## Frequency response of the conversion gain

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/graph/02-simulation-1.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 1 Conversion gain vs. RF frequency (RF -30 dBm)
x: RF frequency Hz 500k..1.7M
y: Conversion gain dB -5..3
lines:
  LO +0 dBm dB:
    - 0.53M -3.87
    - 0.6M -3.99
    - 0.7M -4.05
    - 0.8M -4.06
    - 0.9M -4.06
    - 1M -4.06
    - 1.1M -4.06
    - 1.2M -4.06
    - 1.3M -4.05
    - 1.4M -4.03
    - 1.5M -4.03
    - 1.6M -4.01
  LO +4 dBm dB:
    - 0.53M 0.21
    - 0.6M 0.07
    - 0.7M 0.01
    - 0.8M -0.01
    - 0.9M -0.02
    - 1M -0.02
    - 1.1M -0.02
    - 1.2M -0.02
    - 1.3M -0.02
    - 1.4M -0.03
    - 1.5M -0.01
    - 1.6M 0.02
  LO +7 dBm dB:
    - 0.53M 1.52
    - 0.6M 1.42
    - 0.7M 1.37
    - 0.8M 1.36
    - 0.9M 1.36
    - 1M 1.35
    - 1.1M 1.37
    - 1.2M 1.39
    - 1.3M 1.36
    - 1.4M 1.36
    - 1.5M 1.40
    - 1.6M 1.38
  LO +10 dBm dB:
    - 0.53M 2.24
    - 0.6M 2.21
    - 0.7M 2.19
    - 0.8M 2.19
    - 0.9M 2.19
    - 1M 2.19
    - 1.1M 2.22
    - 1.2M 2.24
    - 1.3M 2.17
    - 1.4M 2.26
    - 1.5M 2.26
    - 1.6M 2.25
```

</details>

The LO was swept tracking RF + 455 kHz. The higher the LO power, the higher the gain, and it is flat over the whole medium-wave range.

## IF passband and image response

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/graph/02-simulation-2.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 2 IF passband (LO fixed at 1.455 MHz)
x: IF frequency Hz 425k..485k
y: Conversion gain dB -45..5
lines:
  Gain dB:
    - 425k -41.0
    - 427k -38.8
    - 429k -36.5
    - 431k -34.1
    - 433k -31.6
    - 435k -28.8
    - 437k -25.9
    - 439k -22.7
    - 441k -19.2
    - 443k -15.4
    - 445k -11.1
    - 447k -6.6
    - 449k -2.3
    - 451k 0.3
    - 453k 1.2
    - 455k 1.4
    - 457k 1.3
    - 459k 0.6
    - 461k -1.5
    - 463k -5.4
    - 465k -9.9
    - 467k -14.1
    - 469k -17.9
    - 471k -21.3
    - 473k -24.4
    - 475k -27.3
    - 477k -30.0
    - 479k -32.5
    - 481k -34.8
    - 483k -37.0
    - 485k -39.1
notes:
  - level -1.6dB
  - peak
```

</details>

With the LO fixed at 1.455 MHz, RF was moved around 1.0 MHz (the wanted signal) and around 1.91 MHz (the image).
Seen on the IF frequency, the 2 responses **overlap**. This circuit does not reject the image. The passband
is set by the ceramic filter model. The dashed line is −1.6 dB, 3 dB below the peak (+1.4 dB), and
the band lies between 449.5 and 461.1 kHz.

## Dependence on LO power and G2 bias

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/graph/02-simulation-3.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 LO power and conversion gain (G2 1.41 V, RF 1.0 MHz)
x: LO power dBm -8..16
y: Conversion gain dB -12..4
lines:
  Gain dB:
    - -6 -10.36
    - -4 -8.30
    - -2 -6.21
    - 0 -4.06
    - 2 -1.80
    - 4 -0.02
    - 6 0.98
    - 8 1.70
    - 10 2.19
    - 12 2.49
    - 14 2.71
```

</details>

The higher the LO, the higher the gain, but above +10 dBm the slope eases.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/graph/02-simulation-4.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 DC voltage of G2 and conversion gain (LO +7 dBm)
x: G2 voltage V 0.5..4.5
y: Conversion gain dB -30..5
lines:
  Gain dB:
    - 0.8 -5.74
    - 1 -2.16
    - 1.2 0.74
    - 1.3 1.22
    - 1.41 1.36
    - 1.7 0.45
    - 1.9 -1.24
    - 2.2 -6.31
    - 2.5 -21.59
    - 3 -27.05
    - 4.5 -27.06
notes:
  - mark 1.41
  - band 4.4 4.5
```

</details>

**The G2 voltage has the largest effect.** The gain is highest at 1.3–1.4 V (+1.2 to +1.4 dB), and **above 2.5 V almost no conversion happens** (−27 dB).
The datasheet test condition VG2S = 4.5 V (the band at the right edge of the figure) is a condition for an amplifier, and does not make a mixer that swings G2 with the LO.
The best value is set by the position of the knee of the stand-in model, so **on hardware, search for it by changing R5**.

### Why the best G2 moves up when the LO is small

At LO 0 dBm, the best G2 moves from 1.41 V to around 1.6 V (the table in 3-3). The operating point of M1 (the G1 side) and the waveform of g<sub>m</sub> were extracted from the analysis to check this.
To reproduce: `sim/r7_g2_probe.py` (results in `sim/r7_g2_probe.json`; source 0 Ω, output shorted, and the IF current measured).

The voltage of the midpoint of the 2 FET stages (the drain of M1) sits at the G2 voltage minus V<sub>GS</sub> of M2.
When the midpoint is below V<sub>G1</sub> − V<sub>T</sub> (0.84 V), M1 is in the triode region, and g<sub>m</sub> is small, in proportion to the midpoint voltage. When it is above, M1 is in saturation, and g<sub>m</sub> is at its maximum and constant.
The LO swings the midpoint from G2 and **changes g<sub>m</sub> of M1 at the LO period. This swing of g<sub>m</sub> causes the conversion**.

| G2 | LO | Midpoint swing | Time M1 is in saturation | LO component of g<sub>m1</sub> | Conversion transconductance G<sub>c</sub> |
| --- | --- | --- | --- | --- | --- |
| 1.2 V | 0 dBm | 0.15–0.56 V | 0 % | 7.0 mS | 3.1 mS |
| 1.41 V | 0 dBm | 0.26–0.74 V | 0 % | 8.1 mS | 4.3 mS |
| **1.6 V** | 0 dBm | 0.38–0.92 V | 22 % | 8.5 mS | **5.4 mS** |
| 1.8 V | 0 dBm | 0.53–1.12 V | 46 % | 5.8 mS | 4.0 mS |
| 2.0 V | 0 dBm | 0.69–1.31 V | 67 % | 2.2 mS | 1.7 mS |
| 1.2 V | +7 dBm | 0.01–0.91 V | 14 % | 15.1 mS | 7.4 mS |
| **1.41 V** | +7 dBm | 0.07–1.12 V | 29 % | 14.9 mS | **8.0 mS** |
| 1.6 V | +7 dBm | 0.15–1.31 V | 39 % | 13.3 mS | 7.6 mS |
| 1.8 V | +7 dBm | 0.26–1.50 V | 48 % | 10.8 mS | 6.6 mS |
| 2.0 V | +7 dBm | 0.39–1.70 V | 57 % | 7.8 mS | 5.1 mS |

- G<sub>c</sub> is roughly 0.5 to 0.65 times the LO component of g<sub>m1</sub>, and the position of the peak is nearly the same too (1.5–1.6 V at LO 0 dBm, 1.3–1.4 V at +7 dBm)
- **G<sub>c</sub> is largest where the top of the midpoint swing goes slightly past the saturation boundary (0.84 V), so that M1 is in saturation for only 20 to 30 % of each period**.
  Swinging only in the triode region gives a small swing of g<sub>m</sub>; a long time in saturation adds time with constant g<sub>m</sub> and reduces the swing
- At LO 0 dBm the midpoint swing is small, ±0.24 V, and at G2 1.41 V its top (0.74 V) does not reach the boundary. Raising G2 to 1.6 V takes the top past the boundary, and the conversion is largest.
  At LO +7 dBm the swing is ±0.53 V and already past it at 1.41 V. **The best G2 changes with the LO because the width of the swing changes with the LO**
- The view that "the LO changes the average drain current" is not the main cause. The average current at LO 0 dBm and G2 1.41 V is 9.5 mA, almost the same as the 9.8 mA without the LO
- This is about the stand-in model (Level 1 square law); the boundary voltage and the shape of g<sub>m</sub> differ on the real part. On hardware, search for G2 again to suit the LO level

## Input and output impedances

RF IN and LO IN show only the 51 Ω of the port (R1, R3) in parallel with the high input impedance of the gate, and are
**flat at 51 Ω and 50.7 Ω over frequency**. See the summary above for the table.

The output impedance of IF OUT is meaningful only inside the passband of the ceramic filter (outside it, only the low-pass of L2 and C5 shows).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/graph/02-simulation-5.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 Output impedance of IF OUT
x: Frequency Hz 440k..470k
y:
  - Impedance Ω -120..160
  - Return loss dB 0..40
lines:
  Resistance R Ω:
    - 440k 2.3
    - 441k 2.4
    - 442k 2.5
    - 443k 2.7
    - 444k 2.9
    - 445k 3.4
    - 446k 4.3
    - 447k 6.2
    - 448k 10.9
    - 449k 24.3
    - 450k 63.8
    - 451k 115.8
    - 452k 96.5
    - 453k 69.8
    - 454k 56.4
    - 455k 50.2
    - 456k 48.2
    - 457k 50.0
    - 458k 58.3
    - 459k 81.9
    - 460k 141.8
    - 461k 135.5
    - 462k 43.0
    - 463k 15.6
    - 464k 7.8
    - 465k 5.0
    - 466k 3.7
    - 467k 3.1
    - 468k 2.8
    - 469k 2.6
    - 470k 2.4
  Reactance X Ω:
    - 440k -1.0
    - 441k 2.1
    - 442k 5.6
    - 443k 9.5
    - 444k 14.1
    - 445k 19.6
    - 446k 26.5
    - 447k 35.8
    - 448k 48.9
    - 449k 67.8
    - 450k 84.3
    - 451k 43.5
    - 452k -7.5
    - 453k -15.2
    - 454k -11.1
    - 455k -5.2
    - 456k 1.4
    - 457k 9.6
    - 458k 20.0
    - 459k 31.1
    - 460k 14.7
    - 461k -104.0
    - 462k -104.7
    - 463k -73.8
    - 464k -54.3
    - 465k -41.8
    - 466k -33.0
    - 467k -26.3
    - 468k -21.0
    - 469k -16.5
    - 470k -12.7
  Return loss dB:
    - 440k 0.8
    - 441k 0.8
    - 442k 0.9
    - 443k 0.9
    - 444k 0.9
    - 445k 1.0
    - 446k 1.2
    - 447k 1.4
    - 448k 1.9
    - 449k 2.8
    - 450k 4.4
    - 451k 6.7
    - 452k 9.9
    - 453k 13.7
    - 454k 18.4
    - 455k 25.7
    - 456k 32.6
    - 457k 20.4
    - 458k 14.1
    - 459k 9.7
    - 460k 6.3
    - 461k 4.0
    - 462k 2.5
    - 463k 1.7
    - 464k 1.2
    - 465k 1.0
    - 466k 0.9
    - 467k 0.8
    - 468k 0.8
    - 469k 0.8
    - 470k 0.8
notes:
  - mark 455k
```

</details>

At 455 kHz it is 50.2 − j5.2 Ω with a return loss of 25.7 dB. The range with a return loss of 10 dB or more is narrow, 452.5–458.5 kHz.
Outside the passband of the filter it is not 50 Ω.

## FFT of the output

The spectrum with RF 1.000 MHz (−30 dBm) + LO 1.455 MHz (+7 dBm) applied (1 ms window, resolution about 1.5 kHz).

| Component | Frequency | Drain (before the filter) | IF OUT (after the filter) |
| --- | --- | --- | --- |
| **IF (LO − RF)** | **455 kHz** | equivalent to −13.0 dBm (71 mV) | **−28.6 dBm (11.7 mV)** |
| RF | 1.000 MHz | equivalent to −15.7 dBm (52 mV) | −120 dBm or below |
| LO | 1.455 MHz | equivalent to +11.4 dBm (1.17 V) | −120 dBm or below |
| LO + 455 kHz (image side) | 1.910 MHz | equivalent to −49.9 dBm (1.0 mV) | −120 dBm or below |
| RF + LO | 2.455 MHz | equivalent to −30.4 dBm (9.6 mV) | −120 dBm or below |
| 2 × LO | 2.910 MHz | equivalent to −7.5 dBm (133 mV) | −120 dBm or below |

The drain values are power converted to 50 Ω (the drain is not 50 Ω). The LO appears at the drain at 1.17 V<sub>p</sub>.
**The −120 dBm or below after the filter is a value made too deep by the model filter, an ideal LC ladder**.
The stopband of a real ceramic filter should be a few tens of dB (not verified), and RF and LO will come out much higher.

## Input-output characteristic

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/graph/02-simulation-6.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 6 RF input power and IF output power (LO +7 dBm)
x: RF power dBm -50..0
y: IF output dBm -50..5
lines:
  IF output dBm:
    - -50 -47.8
    - -45 -43.2
    - -40 -38.6
    - -35 -33.6
    - -30 -28.6
    - -25 -23.6
    - -20 -18.6
    - -15 -13.7
    - -10 -8.7
    - -5 -3.9
    - 0 -0.2
```

</details>

For small signals the slope is 1 (constant gain). The gain drops by 1.5 dB at RF 0 dBm. The stand-in model is a square-law MOSFET, so
it comes out more optimistic than the hardware.

## Three points fixed by analysis

1. **G2 voltage (4.5 V → 1.41 V)**: the first design set G2 to the datasheet test condition of 4.5 V, and the conversion gain dropped to −27 dB (Fig. 4)
2. **Drain tuning (1 mH, 120 pF → 220 µH, 560 pF)**: with the former the gain varied by about 5 dB with the RF frequency (in the design with a 6 V supply).
   With the latter the drain presents a low impedance to RF and LO, and the variation within the band stays within 0.1 dB
3. **Filter termination (R7 = 2 kΩ added)**: without R7, IF OUT was 6.6 − j12.6 Ω (return loss 2 dB) and not 50 Ω.
   1.5 kΩ gave a return loss of 20 dB and 3 kΩ 14 dB; 2 kΩ was best. In exchange the conversion gain drops by about 5 dB (+6.3 dB → +1.2 dB; source 0 Ω, LO +7 dBm).
   Removing R7 also breaks the shape of the passband (Fig. 7 below)

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/graph/02-simulation-7.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 7 R7 and the IF passband (LO 1.455 MHz +7 dBm)
x: IF frequency Hz 435k..475k
y: Conversion gain dB -30..10
lines:
  With R7 (2 kΩ) dB:
    - 435k -29.0
    - 437k -26.0
    - 439k -22.8
    - 441k -19.3
    - 443k -15.5
    - 445k -11.2
    - 447k -6.7
    - 449k -2.4
    - 451k 0.2
    - 453k 1.1
    - 455k 1.2
    - 457k 1.2
    - 459k 0.5
    - 461k -1.6
    - 463k -5.5
    - 465k -10.0
    - 467k -14.2
    - 469k -18.0
    - 471k -21.4
    - 473k -24.5
    - 475k -27.4
  Without R7 dB:
    - 435k -13.3
    - 437k -13.2
    - 439k -12.5
    - 441k -11.2
    - 443k -9.4
    - 445k -7.1
    - 447k -4.2
    - 449k -0.8
    - 451k 2.8
    - 453k 5.4
    - 455k 6.3
    - 457k 5.7
    - 459k 3.5
    - 461k 0.4
    - 463k -2.8
    - 465k -5.5
    - 467k -7.6
    - 469k -9.2
    - 471k -10.2
    - 473k -10.6
    - 475k -10.5
notes:
  - mark 455k
```

</details>

| Item | With R7 (2 kΩ) | Without R7 |
| --- | --- | --- |
| Gain at the center | +1.2 dB (455 kHz) | +6.3 dB (455 kHz) |
| −3 dB bandwidth | 449.5–461.1 kHz (width 11.6 kHz) | 451.3–459.2 kHz (width 7.8 kHz) |
| Top of the band | a flat top within ±0.5 dB over 451–459 kHz | no flat top, a single peak |
| ±20 kHz (435, 475 kHz) | 30 and 29 dB below the center | 20 and 17 dB below the center |
| Output impedance of IF OUT | 50.2 − j5.2 Ω | 6.6 − j12.6 Ω |

RF was moved to swing the IF over 435–475 kHz. Removing R7 raises the center gain by 5 dB, but the band narrows by 30 % and its top becomes round, and **the rejection at ±20 kHz becomes shallower by 10 dB or more** (an adjacent broadcast station is harder to reject).
This is because the source impedance of the filter (assumed 1.5 kΩ; Murata's documents give no value) is not set, and the filter does not work in its specified shape. R7 stays.
To reproduce: `sim/r7_g2_probe.py`. The model filter is an ideal LC ladder, so the shape with a real ceramic filter is not verified

## What has not been checked

- **Cross-check with LTspice**: only 2 points of conversion gain (LO +7 dBm, with and without R7) were cross-checked, and they agreed with ngspice within 0.1 dB (+1.24 / +1.20 dB, +6.27 / +6.20 dB).
  The G2 and LO sweeps, the impedances and the FFT are ngspice only. Both solve the same stand-in model, so this is not a check that the model is right
- **Correspondence with measurements of the 3SK291**: λ, threshold, capacitance on the G2 side and the knee position of the stand-in model are assumptions.
  The gain, the best G2 and P1dB change on hardware
- **G1 voltage**: the ID–VG1S figure of the datasheet **could not be read**. 1.24 V is the value that gives ID = 10 mA in the stand-in model, and
  it assumes adjustment with VR1
- **Ceramic filter**: the input and output impedance, passband and stopband of each part number are not verified
- **Type of the 3SK291**: the RS listing says "Depletion", but from the datasheet IDSS of at most 0.1 mA and
  the descriptions in several blogs, it was judged to be **enhancement mode**. The datasheet text itself could not be read directly
- There is no tuned circuit in front, so the image and cross-modulation from strong broadcast stations cannot be suppressed

## Sources

Same as the sources of 4-1.

See also: [Mixer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ミキサ), [Frequency mixer (Wikipedia)](https://en.wikipedia.org/wiki/Frequency_mixer)
