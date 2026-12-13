---
book: nanovna
chapter: 1
id: 1-12
title: Offsets of the calibration standards (Open capacitance, Short inductance) and definitions
tier: 200
source: 自作 (係数の欄と式は NanoVNA-Saver のソース)
board: —
device: V2
ja: 24427a16a841da985f5ba4cf0a6c056d66b1b442
---

# 1-12 Offsets of the calibration standards (Open capacitance, Short inductance) and definitions

Calibrate believing the supplied kit is ideal (+1, −1, 0) and the readings go wrong at GHz (9-2). This exercise assumes
an Open that opens 4 mm deep (velocity factor 0.7) with 50 fF at its edge, a Short that shorts at the same 4 mm depth, and a Load of 50 Ω with 0.3 nH in series
(the Open and Load are the same models as 9-2). Believe these three are ideal and 100 Ω reads as 78 + j32 Ω at 3 GHz.
The fix is to **tell the calibration the true form of the standards in numbers**. That set of numbers is called the
**definition of the calibration standards** (the kit coefficients). This exercise looks at what a definition contains, how to decide it, and where it goes in NanoVNA-Saver.

## What a definition contains

Choose **Use coefficients** under **Calibration standards** in the calibration window of NanoVNA-Saver and the following fields appear
(field names and units exactly as in the Saver source).

| Standard | Field | Meaning |
| --- | --- | --- |
| Short | L0 (H(e-12)), L1 (H(e-24)), L2 (H(e-33)), L3 (H(e-42)) | inductance of the shorting plane L(f) = L0 + L1 f + L2 f² + L3 f³. L0 is in pH |
| Short | Offset Delay (ps) | delay of the line from the reference plane to the shorting plane (one way) |
| Open | C0 (F(e-15)), C1 (F(e-27)), C2 (F(e-36)), C3 (F(e-45)) | capacitance at the open edge C(f) = C0 + C1 f + C2 f² + C3 f³. C0 is in fF |
| Open | Offset Delay (ps) | delay from the reference plane to the open plane (one way) |
| Load | Resistance (Ω), Inductance (pH), Capacitance (fF), Offset Delay (ps) | L in series with the resistor, C in parallel, delay of the line |
| Through | Offset Delay (ps) | delay of the Thru adapter |

From these coefficients Saver builds the true reflection of each standard with the formulas below, and uses it in place of +1, −1 and 0
(f is the frequency, τ (tau) is the Offset Delay, ω (omega) = 2πf (π is pi)).

- Open: Γ<sub>O</sub> (gamma) = (1 − jωC(f) × 50) / (1 + jωC(f) × 50) × e<sup>−j4πfτ</sup>
- Short: Γ<sub>S</sub> = (jωL(f) − 50) / (jωL(f) + 50) × e<sup>−j4πfτ</sup>

e<sup>−j4πfτ</sup> is the phase delay of the round trip (2τ). **Enter the Offset Delay as one way**.
The coefficient tables of commercial standards may also list the Z0 of the line (the offset characteristic impedance) and its loss,
but Saver has no fields for them (within this book they are taken as 50 Ω and lossless).

## Capacitance and delay cannot be told apart

The edge capacitance C0 of the Open delays the phase of the reflection by −2 atan(ωC0 × 50). While ωC0 × 50 is small,
this is the same as −2ω × (50 C0) — **C0 acts almost exactly like a delay of 50 C0**.
For 50 fF, 50 Ω × 50 fF = 2.5 ps.

| How the Open definition is written | C0 | Offset Delay |
| --- | --- | --- |
| A: split into depth and edge capacitance (the model of 9-2) | 50 fF | 19.06 ps |
| B: everything put into the delay | 0 | 21.56 ps |

The phase difference between A and B is smaller than 0.01° even at 3 GHz. **If you measure and decide it yourself, form B (a single delay)
is enough**. Commercial coefficients that give C0 and the delay separately go in as both, as they are.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/circuit/12-cal-standard-definitions.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Supplied Open model (open 4 mm deep, 50 fF edge)
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA V2
    pins: [CH0, CH1]
    turn: mirror
  J1: sma 4,2
  T1: tline 5,2 8,2 50 l=$\mathrm{4mm}$
  C1: capacitor 9,2 9,4 0.05p
  G1: ground 4,3
  G2: ground 9,4
wires:
  - M1.CH0 -- J1.1
  - J1.1 -- 5,2
  - 8,2 -- 9,2
  - J1.2 -- 4,3
notes:
  - text 4,1 blue center: reference plane
  - text 6.5,4 blue center: C1 is the edge capacitance 50 fF (0.05 pF)
```

</details>

T1 is the Offset Delay (19.06 ps) and C1 is C0 (50 fF). The Short model shorts at the same 4 mm depth as the Open (L0 = 0. An assumption).

## Sweep settings

The instrument is the VNA. The figures of this exercise are drawn for the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it decides and enters the definition of a calibration kit, and there is nothing to build on a board.

| Item | Value |
| --- | --- |
| Range | 50 kHz–3 GHz (V2. 301 points with the segmented sweep of NanoVNA-Saver) |
| Points | 301 |
| Calibration | SOLT with the Calibration assistant of Saver (2-9). First with Use ideal values, second with Use coefficients |
| Display | S11 phase and Smith |

The **true form** of the Open written with definition A (assumed model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/12-cal-standard-definitions-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50k-3G 301
title: Fig. 2 Open of definition A (4 mm + 50 fF), −46.57° at 3 GHz
dut:
  - line 50 4mm vf 0.7
  - shunt C 50f
  - open
traces:
  - S11 phase 10deg at -20deg
  - S11 smith
markers:
  - 1G
  - 2G
  - 3G
```

</details>

The Open written with definition B (only a delay of 21.56 ps; 4.5246 mm for a VF 0.7 line).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/12-cal-standard-definitions-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50k-3G 301
title: Fig. 3 Definition B (delay only) Open, same −46.57°
dut:
  - line 50 4.5246mm vf 0.7
  - open
traces:
  - S11 phase 10deg at -20deg
  - S11 smith
markers:
  - 1G
  - 2G
  - 3G
```

</details>

- Fig. 2 and Fig. 3 give the same marker readings to two decimal places. **What cannot be told apart on the screen is the same for the calibration too**

## Procedure for deciding the definition yourself

How to decide it when the supplied kit has no coefficients.

1. Prepare a **calibration you can trust**. Calibrate with a commercial kit that has coefficients, or if you have none, calibrate only at low frequencies
   (up to a few hundred MHz, the band where the error of trusting the supplied kit is small)
2. Measure the supplied Open as a DUT and read the S11 phase at 1 GHz, 2 GHz and 3 GHz
3. Work out the delay from the phase φ (phi, degrees, a negative value): τ = −φ ÷ (720° × f). With the values of Fig. 2, at 3 GHz
   46.57 ÷ (720 × 3 × 10⁹) = 21.56 ps. If the three frequencies give the same value, form B of the definition is enough
4. The same for the Short: work out τ from φ = 180° − 720° × f × τ. For the Short model above (shorted 4 mm deep),
   the phase at 3 GHz is 138.83°, and (180 − 138.83) ÷ (720 × 3 × 10⁹) = 19.06 ps
5. For the Load, enter the DC resistance at low frequency (1-8) in Resistance, and the part by which the reflection grows with frequency in
   Inductance (|Γ| ≈ ωL ÷ 100. For the Load of 9-2 (50 Ω + 0.3 nH), 300 pH from −25.0 dB at 3 GHz)
6. Save it under a name in Saver's **Saved settings** (one per kit)

If the calibration of step 1 cannot be trusted up to 3 GHz, the 3 GHz value of step 3 is an extrapolation (the slope at low frequencies
extended). As long as the phase is proportional to the frequency (the delay is constant), extrapolation is enough.

## Values to check

| Item | 1 GHz | 2 GHz | 3 GHz |
| --- | --- | --- | --- |
| phase of the Open in Fig. 2 (definition A) | −15.52° | −31.05° | −46.57° |
| phase of the Open in Fig. 3 (definition B) | −15.52° | −31.05° | −46.57° |
| delay worked out from the phase (step 3) | 21.56 ps | 21.56 ps | 21.56 ps |
| delay worked out from the phase of the Short (model shorted 4 mm deep) | 19.06 ps | 19.06 ps | 19.06 ps |
| reading of 100 Ω measured after entering the definition | 100 Ω | 100 Ω | 100 Ω |
| without the definition (calibrated with ideal values) | 96.6 + j15.0 Ω | 88.1 + j26.0 Ω | 78.1 + j32.3 Ω |

A calibration with the definition uses the true values of the standards directly as its three points, so if the model is right, the reading error
is 0 (checked in the LTspice section below). What remains with real parts is only the difference between the model and the part (the error of the coefficients).

## Verification with LTspice

In `sim/12-cal-standard-definitions.cir`, the Opens of Fig. 2 and Fig. 3, and the models of the Short (shorted 4 mm deep), the Load (50 Ω + 0.3 nH) and 100 Ω were put through an LTspice AC analysis (a 50 Ω source, the end open or shorted). This compares ideal models with each other, not a measurement. How a calibration with the definition maps the readings was worked out by arithmetic, solving the three one-port error terms from the LTspice values of the standards and the definition values built with the Saver formulas.

<details><summary>Results table</summary>

| Item | Frequency | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| phase of the Open in Fig. 2 (definition A) | 1 / 2 / 3 GHz | −15.52° / −31.05° / −46.57° | −15.52° / −31.05° / −46.57° | Agrees |
| phase of the Open in Fig. 3 (definition B) | same | −15.52° / −31.05° / −46.57° | −15.52° / −31.05° / −46.57° | Agrees |
| delay worked out from the phase of the Open | same | 21.56 ps | 21.561 / 21.560 / 21.559 ps | Agrees |
| delay worked out from the phase of the Short | same | 19.06 ps | 19.061 ps (all three points) | Agrees |
| L worked out from the reflection of the Load | 3 GHz | 300 pH | 299.5 pH | Agrees |
| reading of 100 Ω after entering the definition (A or B) | 1 / 2 / 3 GHz | 100 Ω | 100.000 Ω (B gives −j0.003 Ω at 3 GHz) | Agrees |

</details>

## Sources

Original work. The names and units of the coefficient fields and the formulas for the Open and Short are from the source of
[NanoVNA-Saver (GitHub)](https://github.com/NanoVNA-Saver/nanovna-saver)
(`Windows/CalibrationSettings.py` and `Calibration.py`). The values of the standard models are assumptions.

References: [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
