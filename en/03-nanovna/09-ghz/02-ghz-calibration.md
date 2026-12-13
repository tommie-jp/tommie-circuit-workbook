---
book: nanovna
chapter: 9
id: 9-2
title: GHz calibration — limits of the supplied kit and the reference plane
tier: 100
source: 自作
board: —
device: V2
ja: 30d2d2c18e882e805ad7f9818c455ae8054d37ea
---

# 9-2 GHz calibration — limits of the supplied kit and the reference plane

NanoVNA calibration (1-1) works out the errors on the assumption that Open, Short and Load are **ideal** (Open has phase 0°, Short 180°,
and Load is exactly 50 Ω). Up to a few hundred MHz this assumption causes no trouble, but
**in the GHz range the "errors" of the supplied SMA standards become visible**.

- In the Open, the center conductor ends **a few mm behind the reference plane**, with a small capacitance at the edge of its end.
  Its **phase lags** that of an ideal Open
- The Load is a resistor plus the inductance of its pin, and **its reflection grows** as the frequency rises

Calibration is the job of "taking what the standard shows as 0" (1-5), so if a standard is off,
**that error rides on every measurement as it is**. Here, estimate the size of that error on the V2 up to 3 GHz.

## Equations checked in this experiment

Model of the Open (**assumption**): 4 mm behind the reference plane (PTFE, velocity factor 0.7), with an edge capacitance of 50 fF.

- Delay of the depth (one way) = 4 mm / (0.7 × 3×10⁸ m/s) = **19 ps**. 38 ps there and back,
  which in phase is **−360° × f × 38 ps** (−41° at 3 GHz)
- From the edge capacitance: −2 × atan(2π (π is pi) f C × 50 Ω) (−5.4° at 3 GHz)

Model of the Load (**assumption**): 0.3 nH in series with 50 Ω. |S11| ≈ 2π f L / 100 Ω (−25 dB at 3 GHz).

The real values differ from standard to standard, and the supplied kit often comes with no values written down.
**If the values are unknown, know from how many GHz you stop trusting the calibration**: that is the purpose of this exercise.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/circuit/02-ghz-calibration.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Supplied Open on the cable end (the reference plane)
parts:
  M1:
    type: device
    at: 2,3.12
    label: NanoVNA V2
    pins: [CH0, CH1]
    turn: mirror
  J1: sma 8,3
  G1: ground 8,4
wires:
  - M1.CH0 -- J1.1
  - J1.2 -- 8,4
notes:
  - text 5,4 blue center: cable (connected before calibration)
  - text 8,2 blue center: reference plane (standards go here)
```

</details>

- The reference plane is the face where the outer conductors of the SMA connectors butt against each other. The "ideal position" of a standard is here
- CH1 is not used (only the reflection is seen). The Thru of the S21 calibration has the same problem in the GHz range
  (the delay of the length of the barrel adapter)

## Sweep settings

The instrument is the VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

This exercise has no wiring diagram: it measures the standards of the calibration kit themselves, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 50 kHz–3 GHz (V2) |
| Points | 301 |
| Calibration | SOLT with the supplied kit. **The first time with ideal values as they are**; the second time enter the Open delay (19 ps) and the edge capacitance (C0 = 50 fF) in the calibration settings of NanoVNA-Saver |
| Display | Fig. 2 shows S11 phase and Smith; Fig. 3 shows S11 Log Mag and Smith |

**How to check**: with the 2 calibrations, measure the same thing (the supplied Open on the end of an SMA barrel adapter) and
look at the difference in the phase readings. At frequencies where the reading is close to the Open (near the right edge of the Smith chart), the difference is almost the same as the
constants entered (the Open error in Fig. 2 below). At frequencies close to the Short, almost no difference appears
(the only difference between the 2 calibrations is how the Open is treated).
That is, **without knowing the constants of the kit, an error of this size remains**.

The screen you should see for **the real nature** of the supplied Open (the assumed model). Calibration assumes this is 0°.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/vna/02-ghz-calibration-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50k-3G 301
title: Fig. 2 Supplied Open (model) — −16° at 1 GHz, −47° at 3 GHz
dut:
  - line 50 4mm vf 0.7
  - shunt C 50f
  - open
traces:
  - S11 phase
  - S11 smith
markers:
  - 100M
  - 1G
  - 3G
```

</details>

- At 100 MHz it is −1.6°, almost no different from the ideal (0°). This is why **up to a few hundred MHz the supplied
  kit can be taken as ideal**
- At 3 GHz it is −47°: 47° down from the right edge around the outer circle of the Smith chart. Calibration assumes this is "the right edge",
  so in measurements after calibration, **the closer something is to an Open (the higher its Z), the more its phase reads
  ahead by this angle**

The screen you should see for the supplied Load. The settings are the same as Fig. 2.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/vna/02-ghz-calibration-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50k-3G 301
title: Fig. 3 Supplied Load (model) — −25 dB reflection at 3 GHz
dut:
  - series R 50 esl 0.3n
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 100M
  - 1G
  - 3G
```

</details>

- Calibration assumes the Load is exactly 50 Ω, so **an S11 smaller than this reflection cannot be read**.
  After calibrating with a Load of −25 dB at 3 GHz, an S11 of −30 dB on an antenna or filter cannot be trusted
- On the Smith chart it is shifted slightly just above the center (inductive)

## Values to check

Calculated values (assuming the Open is 4 mm deep with 50 fF, and the Load has 0.3 nH).

| Frequency | Open phase (ideal 0°) | Load S11 (ideal −∞) |
| --- | --- | --- |
| 100 MHz | −1.55° | −54.5 dB |
| 1 GHz | −15.5° | −34.5 dB |
| 3 GHz | −46.6° | −25.0 dB |

- **The phase error grows in proportion to frequency**. If a GHz measurement uses phase (the angle on the Smith chart, the distance in TDR),
  use a calibration with the kit's constants entered
- A commercial calibration kit with constants for each frequency (one whose manufacturer publishes the constants)
  can make the error of this exercise small

## Verification with LTspice

`sim/02-ghz-calibration.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 (Open: 4 mm, VF 0.7 + 50 fF) | 100 MHz | S11 phase | −1.55° | −1.6° | Agrees |
| same | 1 GHz | same | −15.5° | −15.5° | Agrees |
| same | 3 GHz | same | −46.6° | −46.6° | Agrees |
| Fig. 3 (Load: 50 Ω + 0.3 nH) | 100 MHz | S11 | −54.5 dB | −54.49 dB | Agrees |
| same | 1 GHz | same | −34.5 dB | −34.50 dB | Agrees |
| same | 3 GHz | same | −25.0 dB | −24.97 dB | Agrees |

</details>

The one-way delay of the depth, 4 mm ÷ (0.7 × c) = 19 ps, also agrees (arithmetic).

## Sources

Original work. The model of the standards (delay + capacitance or inductance) follows the usual way VNA calibration kits are defined.
The numbers are assumptions.

See also: [Network analyzer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ネットワークアナライザ), [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Vector_network_analyzer)
