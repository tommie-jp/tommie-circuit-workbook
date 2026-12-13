---
book: nanovna
chapter: 1
id: 1-10
title: Port extension (electrical length)
tier: 100
source: 自作
board: —
device: H4
ja: 48b1a20d7dc0e7dbaccd355d8862905b2c956dda
---

# 1-10 Port extension (electrical length)

Calibration removes the errors up to the end of the cable (the reference plane, 1-5). But insert a fixture or an adapter and
**the length of line from the reference plane to the thing measured** comes in again, and the point on the Smith chart
spins round and round with frequency. Expressing this line length as an **electrical length** and subtracting it by calculation is
**port extension**. In this exercise you read the electrical length with a short cable whose end is open, and go as far as removing it
with port extension. Using it on a fixture is 3-7.

## What electrical length is

**Electrical length** expresses the length of a line not in physical cm but in **the time a signal takes to pass through it
(the phase delay)**. Even for the same 10 cm of line, the electrical length changes with the speed
of the signal inside it.

A signal in a line travels slower than the speed of light in vacuum c (3.0 × 10⁸ m/s). The ratio is
called the **velocity factor VF**.

- VF = 1 / √ε_eff (ε is epsilon; ε_eff is the effective relative permittivity. For coax, the relative permittivity of the insulation inside)
- delay τ (tau) = physical length L / (VF × c)
- electrical length (converted to a length in vacuum) = L / VF = L × √ε_eff
- as a phase, θ (theta) = 360° × f × τ. **The higher the frequency, the more the phase rotates in the same line**

Saying a length as a wavelength or an angle, such as "a λ/4 (λ is lambda) line" or "a 90° line", is also a way of stating electrical length.

| Line | VF | Electrical length of 10 cm physical | One-way delay |
| --- | --- | --- | --- |
| air (vacuum) | 1.0 | 10 cm | 0.33 ns |
| coax (polyethylene inside. RG-58 / RG-174 / RG-316 and so on) | about 0.66–0.70 | about 15 cm | about 0.5 ns |
| FR-4 microstrip (ε_eff ≈ 3.3) | about 0.55 | about 18 cm | about 0.6 ns |

10 cm at VF 0.66 corresponds to 180° (half a wavelength) at 1 GHz.

## In reflection (S11) it rotates for the round trip

If there is a line beyond the reference plane, the S11 signal **goes out and comes back**, so the delay is twice the one-way delay
(2τ). If the end is open, |S11| stays at 1 and only the phase rotates by −360° × f × 2τ.
On the Smith chart it goes **clockwise** around the rim, circling more times as the frequency rises.

The delay of S21 (transmission) is only the one-way delay (τ).

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it examines the port extension setting, and there is no circuit to build (what is measured is a fixture or adapter built in Chapter 3).

| Item | Value |
| --- | --- |
| Range | 1 MHz–1 GHz |
| Points | 201 |
| Calibration | SOLT. Open / Short / Load at the end of the CH0 cable |
| What is measured | 10 cm of VF 0.66 coax (with SMA) added to the end of the CH0 cable, its far end open |
| Display | S11 Smith chart, phase, group delay |

The **screen you should see** with the 10 cm cable open at the end (dashed lines calculated from the ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/10-port-extension-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-1G 201
title: Fig. 1 A 10 cm cable open at the end circles the Smith rim
dut:
  - line 50 10cm vf 0.66
  - open
traces:
  - S11 smith
  - S11 phase
markers:
  - 100M
  - 250M
  - 500M
  - 1G
notes:
  - text 530M -120deg: marker 3 (500 MHz) at the short point
```

</details>

The group delay of the same cable (Fig. 2) is constant whatever the frequency.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/10-port-extension-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-1G 201
title: Fig. 2 Group delay of the same cable, constant 1.01 ns (2τ)
dut:
  - line 50 10cm vf 0.66
  - open
traces:
  - S11 delay
markers:
  - 100M
  - 250M
  - 500M
  - 1G
notes:
  - text 100M 1.4ns: round-trip delay 2τ = 1.01 ns — the value for E-DELAY
```

</details>

- The point on the Smith chart stays stuck to the rim and turns clockwise: a quarter turn at 250 MHz (the bottom edge, −j50 Ω),
  half a turn at 500 MHz (the left edge, where a short is), and nearly a full turn at 1 GHz. The open should sit
  at one point on the right edge, but it appears rotated by the line
- The phase falls in a straight line in proportion to the frequency, and folds back at ±180°
- **The group delay is a constant 1.01 ns whatever the frequency** (the round-trip 2τ). This is the electrical length of the line
  read as a time, and it is the number that goes straight into port extension

## Putting in port extension

On the H4 (the DiSlord version), enter the delay in DISPLAY → SCALE → E-DELAY (ELECTRICAL DELAY in the original firmware) (in NanoVNA-Saver,
Offset Delay in the calibration window).

1. In the state of Fig. 1, read the group delay of S11 (about 1.01 ns)
2. Enter that value in E-DELAY. For S11, enter the **round-trip delay**
3. Check that the Smith point **shrinks to one point at the right edge (open)**. If it rotates faster instead,
   the sign is reversed. If it does not shrink all the way and still rotates a little, change the value bit by bit and find where the point
   gathers most tightly
4. Check that with the end shorted, it also shrinks to one point at the left edge

Whether the value is round-trip or one-way, and whether the same value applies to S11 and S21, **can differ between firmware
versions**. Checking with step 3, "the open shrinks to one point", lets you set it whatever the version.

Port extension removes **only the length of the line (the phase rotation)**. The loss of the line, the reflection of the connectors,
and the departure of the line's Z0 from 50 Ω remain. To remove those too, recalibrate at the end of the fixture or
use de-embedding (3-8).

## Values to check

10 cm of VF 0.66 coax, open at the end (round-trip delay 2τ = 1.01 ns).

| Frequency | S11 phase (ideal) | Position on the Smith chart | Group delay | After port extension |
| --- | --- | --- | --- | --- |
| 100 MHz | −36° | 0 − j152 Ω (lower half of the rim) | 1.01 ns | 0° (one point at the right edge) |
| 250 MHz | −91° | 0 − j49 Ω (almost the bottom edge) | 1.01 ns | 0° |
| 500 MHz | 178° (−182° folded back) | 0 + j0.8 Ω (left edge, looks like a short) | 1.01 ns | 0° |
| 1 GHz | −4° (−364° ≒ one turn) | 0 − j1.5 kΩ (near the right edge) | 1.01 ns | 0° |

**At 500 MHz the open looks like a short** (a λ/4 line turns an open into a short). Measure a part at the end of a fixture
without port extension and this mix-up shows up in the value as it is.

**Using it the other way to measure VF**: open the end of a line of known length (measured with a ruler), read the group delay
2τ, and VF = 2L / (c × 2τ) = L / (c × τ). For the example above,
0.1 / (3.0 × 10⁸ × 0.505 × 10⁻⁹) ≈ 0.66. The length inside the connectors is included too, so
a longer line of 50 cm to 1 m gives a smaller error in VF. The position of a reflection on a long line can also be read with TDR (2-7).

## Verification with LTspice

In `sim/10-port-extension.cir`, the `dut:` model of the figure was put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| 100 MHz | S11 phase / Z | −36° / 0 − j152 Ω | −36.4° / −j152.1 Ω | Agrees |
| 250 MHz | same | −91° / 0 − j49 Ω | −91.0° / −j49.2 Ω | Agrees |
| 500 MHz | same | 178° / 0 + j0.8 Ω | 178.1° / +j0.85 Ω | Agrees |
| 1 GHz | same | −4° / 0 − j1.5 kΩ | −3.9° / −j1.47 kΩ | Agrees |
| group delay read from the phase difference between 100 MHz and 200 MHz | round-trip 2τ | 1.01 ns | (72.8° − 36.4°) ÷ (360° × 100 MHz) = 1.011 ns | Agrees |

</details>

The formula VF = 2L / (c × 2τ) also agrees: 0.1 m ÷ (0.66 × c) × 2 = 1.011 ns (arithmetic).

## Sources

Original work.

References: [Electrical length (Wikipedia)](https://en.wikipedia.org/wiki/Electrical_length), [Characteristic impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/特性インピーダンス)
