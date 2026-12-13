---
book: analog-discovery
chapter: 0
id: 0-10
title: Calibrating the device (WaveForms Calibration)
tier: 200
source: 自作 (手順の流れは Rensselaer 工科大学の実験の手引き、許容差は Digilent の Analog Discovery 3 の公式仕様)
board: —
ja: 3db32610b9a1d5b0c0dc8c7ca8c540b90209438e
---

# 0-10 Calibrating the device (WaveForms Calibration)

The Analog Discovery 3 (AD3) is calibrated at the factory, and WaveForms corrects the voltages it reads with those values
(a footnote in the Specifications: the actual ranges differ slightly because of part tolerances, which the factory calibration compensates).
Even so, if the readings drift away from a multimeter (digital multimeter, DMM) over time,
you can recalibrate it yourself with WaveForms' **Calibration**. The reference is the DMM you have, and
**the accuracy of the calibration is set by the accuracy of the DMM**.

In this exercise a DC loopback is first used to decide whether calibration is needed, by comparing with the tolerances of the specification,
and the calibration procedure is followed only when it is needed.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/circuit/10-calibration.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 The DC of W1 read by the DMM and CH1 at once
parts:
  W1: vsource 1,2 1,4 l=$\mathrm{W1}$
  M1: voltmeter 3,2 3,4 l=$\mathrm{DMM}$
  M2: voltmeter 5,2 5,4 l=$\mathrm{CH1}$
  G1: ground 1,4
wires:
  - 1,2 -- 3,2 -- 5,2
  - 1,4 -- 3,4 -- 5,4
```

</details>

- Apply W1 (DC from Wavegen) to the DMM and CH1 (1+, with 1− on GND) at the same time. The − of the DMM goes to the AD3's GND
- The DMM is on a DC voltage range. Its input resistance is in the 10 MΩ (megohm) class, so almost no current flows from W1

No wiring diagram or oscilloscope figure is given. No board is used, only the meter leads of the DMM touched to the ends of the supplied wires,
and only DC voltages (which do not change with time) are looked at.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Preparation | Connect the AD3 by USB, keep it selected in WaveForms and let it warm up for a few to 15 minutes (rough guide; measure after the internal temperature settles) |
| Wavegen (W1) | Set Mode to DC and change it 0 V → +1 V → +2 V → −1 V → −2 V |
| Voltmeter (CH1) | DC. Scope Range on the ±2.5 V side (the low range, 0.5 V/div or below) |
| DMM | DC voltage. The more digits the better |

## Values to check (is calibration needed)

Accuracy in the specification (AD3 Specifications, without the BNC adapter):

- Scope: ±(10 mV + 0.5 % of the reading) on the low range (0.5 V/div or below), ±(100 mV + 0.5 %) on the high range
- Wavegen: ±(10 mV + 0.5 %) for |V| ≤ 1.25 V, ±(25 mV + 0.5 %) above that

| W1 setting | Tolerance of DMM minus W1 setting (Wavegen) | Tolerance of CH1 minus DMM (Scope, low range) |
| --- | --- | --- |
| 0 V | ±10 mV | ±10 mV |
| ±1 V | ±15 mV | ±15 mV |
| ±2 V | ±35 mV | ±20 mV |

- If **the DMM value − the W1 setting** exceeds the left column, Wavegen needs calibration; if **CH1 − DMM** exceeds the right column, Scope needs calibration
- Inside the tolerances, do not calibrate. That would overwrite the factory values with the error of your DMM

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/graph/10-calibration.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 2 Tolerances at 2 V, Wavegen ±35, Scope ±20 mV
x: Voltage magnitude V 0..2.5
y: Tolerance mV 0..40
lines:
  Wavegen mV: 10+5*x+15*min(1,max(0,ceil(x-1.25)))
  Scope (low range) mV: 10+5*x
notes:
  - mark 1
  - mark 2
```

</details>

The Wavegen tolerance jumps by 15 mV above 1.25 V (the specification table splits at 1.25 V). Measured at 2 V, the 35 mV of Wavegen is
looser than the 20 mV of Scope.

## Calibration procedure (only when needed)

The names on the screen change a little between WaveForms versions. The flow is as follows (rough guide).

1. Open Device Manager (the settings menu), select the AD3 and press **Calibrate**
2. Choose Wizard. The first screen lists what is needed (DMM, wires)
3. **Calibrate Wavegen first**. Read the W1 and W2 outputs with the DMM and enter the readings for the values asked for (around 0 V and so on).
   Do each channel twice, at low gain and at high gain
4. Then **calibrate Scope**. Reconnect the output of the calibrated Wavegen to CH1 and CH2 and proceed as instructed
5. Go through to the end and **write the calibration values to the device (Apply)**. Also save the calibration values to a file
6. Go through the "Values to check" table above once more

To go back, the menu of the calibration window can restore the factory values (rough guide; check on the real screen).

## Verification with LTspice (not applicable)

This exercise is about the calibration procedure, and the circuit is only DC wiring. The tolerances were checked by arithmetic. Wavegen: 10 + 0.005 × 1000 mV = 15 mV (1 V),
25 + 0.005 × 2000 = 35 mV (2 V). Scope: 10 + 5 = 15 mV (1 V), 10 + 10 = 20 mV (2 V). In the formula of Fig. 2,
min(1, max(0, ceil(x − 1.25))) changes from 0 to 1 at 1.25 V and jumps by 15 mV. These agree with the table in the text.

## Sources

Original work. The accuracy and the factory calibration are from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(Accuracy and footnotes of Analog Input Channels and Arbitrary Waveform Generator). The flow of the procedure (Device Manager → Calibrate → Wizard,
Wavegen twice at low and high gain, then Scope, Apply and save) is from
[Calibration (Rensselaer Polytechnic Institute, ENGR-2300 guide)](https://sites.ecse.rpi.edu/courses/S23/ENGR-2300/Calibration.pdf).
This guide is for an earlier generation of the Analog Discovery, and its screens may differ from the AD3's.
