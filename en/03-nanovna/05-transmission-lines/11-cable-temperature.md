---
book: nanovna
chapter: 5
id: 5-11
title: Cable temperature
tier: 100
source: 自作
board: —
device: H4
ja: 4b03cac2ef2b815888c85c28eb348ce746228379
---

# 5-11 Cable temperature

A cable's **electrical length** (the time a signal takes to pass through it) changes slightly with temperature,
because the conductors and the jacket expand and contract and the relative permittivity of the dielectric also moves with temperature. The change is very
small, but when a long cable is used at a high frequency it shows clearly in the **phase**.
This exercise measures a 10 m cable at 20 °C and at 40 °C and reads the difference in the phase of S21.

## Equations checked in this experiment

The time to pass through a cable of length l and velocity factor vf is **τ (tau) = l / (vf·c)**, and the phase lag at frequency f
is **φ (phi) = 360° × f × τ**. When the electrical length grows by a fraction k, the phase lags by an extra
**Δφ (Δ is delta) = 360° × f × τ × k**.

Here the following is **assumed** (a rough guide. Both the sign and the size differ with the cable material, and
measuring them is this exercise).

- Cable: 10 m, vf 0.66 (the same type as in 5-2) → τ = 50.54 ns
- From 20 °C to 40 °C the electrical length **grows by about 0.2 %** (about 100 ppm per 1 °C) → the same as vf dropping from 0.66 to
  0.6587 (0.66 / 0.6587 = 1.00197). 100 ppm is **a rough guide on the large side**.
  A report that measured thick foamed-polyethylene feeders at 20–40 °C found about ±10 ppm/°C, and
  flexible cables a few tens of ppm/°C (see Sources). The real Δφ may come out smaller than the numbers below
- At 430 MHz, Δφ = 360° × 430×10⁶ × 50.54×10⁻⁹ × 0.00197 ≈ **15.4°**

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/11-cable-temperature.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 10 m cable between CH0 and CH1 (coiled and heated)
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 4,2 7,2 50 l=$\mathrm{TL}_1$
  J2: sma 9,2 CH1
  G1: ground 2,3
  G2: ground 9,3
wires:
  - J1.1 -- 4,2
  - 7,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 9,3
notes:
  - text 5.5,2.7 center: 10 m, 20 °C / 40 °C
```

</details>

One way to heat it: put the 10 m cable, still coiled, in a plastic bag, close the bag and sink it in 40 °C water.
Keep **the connectors at both ends and the cables coming from CH0 and CH1 out of the water** (only TL1 should be heated.
If the cables used for calibration warm up, the calibration goes off). Leave it in the water for about 10 minutes,
check the water temperature with a thermometer, then measure.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures the cable itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 425 MHz–435 MHz (centered on 430 MHz) |
| Points | 101 |
| Calibration | SOLT. Open / Short / Load / Thru at the ends of the CH0 and CH1 cables (before TL1 is plugged in) |
| Display | S21 phase |

Save the 20 °C measurement with NanoVNA-Saver (2-4) and set it beside the 40 °C measurement.
The screen you should see (ideal model, loss not shown). 20 °C.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/11-cable-temperature-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 425M-435M 101
title: Fig. 2 20 °C — phase at 430 MHz is 96.4°
dut:
  - line 50 10m vf 0.66
traces:
  - S21 phase
markers:
  - 430M
```

</details>

40 °C (assuming the electrical length grew by 0.2 %). The sweep and marker are the same as in Fig. 2.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/11-cable-temperature-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 425M-435M 101
title: Fig. 3 40 °C — 15.4° more lag at 430 MHz (81.0°)
dut:
  - line 50 10m vf 0.6587
traces:
  - S21 phase
markers:
  - 430M
```

</details>

## Values to check

Calculated values (from the assumptions above).

| Item | 20 °C | 40 °C | Difference |
| --- | --- | --- | --- |
| Phase at 430 MHz | 96.41° | 80.97° | **−15.4°** |
| Transit time τ (calculated) | 50.54 ns | 50.64 ns | 0.10 ns |

- The phase is displayed wrapped at ±180°. Passing through 10 m, it actually lags by a little over 7800°
  (21 turns and 263.6°), and the 96.41° on the screen is the wrapped remainder. Look not at the reading
  itself but at **the difference at the same frequency**
- The difference in group delay (τ) is only 0.1 ns, from 50.54 to 50.64 ns, and is buried in the jitter of the group delay display
  (computed from the phase difference between neighboring points). **Reading the phase** is
  far more sensitive (Δφ grows in proportion as the frequency goes up)
- The loss also rises a little with temperature. The resistance of copper rises about 0.4 % per 1 °C, and the skin-effect
  loss goes with its square root, so about 4 % over 20 °C. The loss of about 2.5 dB for 10 m at 430 MHz
  (10 times the estimate of 5-3) grows by only about 0.1 dB, which is harder to read than the change in phase

What this shows:

- **The effect of temperature shows in the phase**. A measurement that uses only amplitude (Log Mag) hardly notices it, but
  uses that need matched phase (feeding two antennas side by side, pairing cables of the same
  length) need the cables kept at the same temperature
- By the same reasoning, **when the temperature of the cables used for calibration changes, the calibration goes off**. This is why
  the phase of S11 shifts when you measure with a cable left in the sun or held in your hand
  (how long a calibration stays valid is covered in 1-9)
- From the measured Δφ, **the fraction per 1 °C, k = Δφ / (360° × f × τ × 20)**, can be found.
  Compare it with the assumed 100 ppm

## Verification with LTspice

`sim/11-cable-temperature.cir` runs the `dut:` model of the figures through an LTspice AC analysis (a 50 Ω (ohm) source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 430 MHz | S21 phase | 96.41° | 96.4° | Agrees |
| Fig. 3 | 430 MHz | S21 phase | 80.97° | 81.0° | Agrees |

</details>

Both points agree with the figure readings.

## Sources

Original work. Example measurements of the temperature coefficient of a cable's electrical length: X. Ma et al., "Phase-temperature stability measurement of various RF coaxial cables", IBIC2024, THP46 ([doi:10.18429/JACoW-IBIC2024-THP46](https://doi.org/10.18429/JACoW-IBIC2024-THP46)).
