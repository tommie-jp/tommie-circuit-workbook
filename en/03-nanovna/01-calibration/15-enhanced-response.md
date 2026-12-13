---
book: nanovna
chapter: 1
id: 1-15
title: Enhanced response / 12-term calibration
tier: 200
source: 自作 (補正の式は NanoVNA-D と NanoVNA-Saver のソース)
board: —
device: V2
ja: 3e051d869b0a8f8a8c9d80dccc54e567d205878b
---

# 1-15 Enhanced response / 12-term calibration

S21 calibration (Thru, 1-3) comes in levels. The simplest, **Response**, only "divides by the value measured with the Thru".
**Enhanced response** adds a correction for the mismatch on the CH0 side. The **12-term calibration** of a large VNA
measures in both directions and removes the mismatch of both ports. The NanoVNA measures only one direction, CH0 → CH1,
so 12-term calibration cannot be done on the instrument. Check with a poorly matched DUT what is removed and what remains.

## Differences between the three calibrations

| Calibration | What is measured | What is removed from S21 | What remains |
| --- | --- | --- | --- |
| Response | Thru | loss and phase of the path (the transmission term) | CH0-side match (source match), CH1-side match (load match) |
| Enhanced response | Open, Short, Load + Thru | in addition, **the CH0-side match** (using the S11 of the DUT) | CH1-side match |
| 12-term (SOLT in both directions) | Open, Short, Load at both ports, Thru in both directions | everything, including both matches | (only the quality of the standards) |

The name 12-term comes from the error terms: six in one direction (directivity, source match, reflection tracking, isolation,
load match, transmission tracking), twelve in both directions. The NanoVNA can measure only the six of one direction (those of them it can use).

## Why the source match throws S21 off

Call the mismatch seen from the CH0 side (the source match) Γ<sub>s</sub> (gamma). A wave reflected at the input of the DUT
bounces back off Γ<sub>s</sub> and enters the DUT again. The Thru does not reflect, so it has no such round trip, but
with a DUT that reflects, the reading becomes

S21 reading (Response) = S21 ÷ (1 − Γ<sub>s</sub> × S11)

Γ<sub>s</sub> is known from the one-port SOLT calibration (the source match term), and S11 is measured in the same sweep,
so **multiplying the reading by (1 − Γ<sub>s</sub> × S11) restores it**. This is Enhanced response.

- On the H4 with the DiSlord version, CALIBRATE → **ENHANCED RESPONSE** turns it on and off; when on, an **E** appears in the calibration mark on the left of the screen.
  When off, S21 gets only the Response correction (and the isolation correction if ISOLN was taken)
- The S21 correction formula of NanoVNA-Saver contains the same multiplication when a two-port calibration (up to Through) is taken
- To get closer to 12-term, measure the DUT twice, flipped, and combine the results on a PC (`TwoPortOnePath` of scikit-rf).
  If the DUT is symmetric, there is also a way to do without flipping it ("Fake Flip" in the same example)

## What is measured

Put **an SMA T adapter with a 50 Ω terminator on its side port** between CH0 and CH1.
This places 50 Ω in parallel across the path: S11 is −1/3 (−9.54 dB) and S21 is 2/3 (−3.52 dB),
independent of frequency (an ideal model that ignores the length inside the T adapter).

A poor source match is made by **assuming** **5 cm of 60 Ω line** (VF 0.7) inserted at the end of the CH0 cable
(standing in for the mismatch of an adapter or cable added after calibration). Γ<sub>s</sub> reaches its largest, −14.9 dB,
at 1.05 GHz (where this line is λ/4 (λ is lambda)).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/circuit/15-enhanced-response.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Source mismatch (60 Ω line) and DUT (shunt 50 Ω)
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA V2
    pins: [CH0, CH1]
    turn: mirror
  T1: tline 4,2 7,2 60 l=$\mathrm{5cm}$
  R1: resistor 9,2 9,4 50
  J1: sma 11,2
  G1: ground 9,4
  G2: ground 11,3
wires:
  - M1.CH0 -- 4,2
  - 7,2 -- 9,2 -- J1.1
  - J1.2 -- 11,3
notes:
  - text 5.5,3 blue center: mismatch (assumed)
  - text 9,4.9 blue center: DUT (T adapter + 50 Ω)
  - text 11.6,2 blue left: to CH1
```

</details>

T1 is the mismatch left on the CH0 side of the calibration reference plane (an equivalent circuit). The CH1 side is taken as an ideal 50 Ω (no load mismatch).

## Sweep settings

The instrument is the VNA. The figures of this exercise are drawn for the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it measures a commercial T adapter and terminator, and there is nothing to build on a board.

| Item | Value |
| --- | --- |
| Range | 50 kHz–3 GHz (V2) |
| Points | 301 |
| Calibration | SOLT (Open, Short, Load, Thru). Compare the readings with ENHANCED RESPONSE off and on |
| Making the mismatch | after calibration, insert a 75 Ω BNC or similar at the end of the CH0 cable (0-7). The numbers in this exercise are for the 60 Ω, 5 cm model |
| Display | S21 Log Mag (2 dB/division), S11 Log Mag |

The **screen you should see** with Enhanced response on (the true values of the DUT).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/15-enhanced-response-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50k-3G 301
title: Fig. 2 True DUT (shunt 50 Ω), S21 −3.52 dB, S11 −9.54 dB
dut: shunt R 50
traces:
  - S21 logmag 2dB
  - S11 logmag 2dB
markers:
  - 500M
  - 1.05G
  - 1.5G
  - 3G
```

</details>

The reflection of the mismatch line (60 Ω, 5 cm) alone (Log Mag and SWR). It corresponds to the size of the source match Γ<sub>s</sub> seen from the CH0 side.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/15-enhanced-response-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50k-3G 301
title: Fig. 3 Source match (line), −14.9 dB at 1.05 GHz
dut: line 60 5cm vf 0.7
traces:
  - S11 logmag
  - S11 swr 0.1
markers:
  - 500M
  - 1.05G
  - 1.5G
  - 3G
```

</details>

- Γ<sub>s</sub> is large near 1.05 GHz and 3.15 GHz, and almost 0 at 2.1 GHz (λ/2)
- The Response-only reading departs from the −3.52 dB of Fig. 2 by the product of this Γ<sub>s</sub> and the S11 of the DUT (−1/3)

## Values to check

S21 readings (calculated values). The true value of the DUT is −3.52 dB.

| Frequency | Size of Γ<sub>s</sub> | Response only | Enhanced response |
| --- | --- | --- | --- |
| 500 MHz | −18.15 dB (SWR 1.28) | −3.77 dB | −3.52 dB |
| 1.05 GHz | −14.88 dB (SWR 1.44) | −4.03 dB | −3.52 dB |
| 1.5 GHz | −16.97 dB (SWR 1.33) | −3.84 dB | −3.52 dB |
| 2.1 GHz | −68 dB (almost 0) | −3.52 dB | −3.52 dB |
| 3 GHz | −15.09 dB (SWR 1.43) | −4.01 dB | −3.52 dB |

- **With Response only, S21 ripples with frequency** (−3.52 to −4.03 dB in this example, a width of 0.5 dB).
  It divides by the Thru (no reflection), so measuring the Thru again does not remove it
- With Enhanced response the ripple disappears. What remains is the mismatch on the CH1 side (0 in this model); on real hardware
  it can be made smaller by putting an attenuator of about 6 dB in front of CH1 (the reflection drops 12 dB over the round trip)
- The larger the S11 of the DUT outside its band, as with a filter, the more this difference matters. **When measuring the S21 of a filter or an
  amplifier with the NanoVNA, turn on ENHANCED RESPONSE** (a decision of this book)

## Verification with LTspice

In `sim/15-enhanced-response.cir`, the S21 of the mismatch line + Thru and of the mismatch line + DUT were put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination). The Response reading is their ratio, and Enhanced response is arithmetic multiplying the ratio by (1 − Γ<sub>s</sub> × S11). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| 0.5 / 1.05 / 1.5 / 2.1 / 3 GHz | Γ<sub>s</sub> (Fig. 3) | −18.15 / −14.88 / −16.97 / −68 / −15.09 dB | −18.15 / −14.88 / −16.97 / −67.99 / −15.09 dB | Agrees |
| same | S21 with Response only | −3.77 / −4.03 / −3.84 / −3.52 / −4.01 dB | −3.768 / −4.029 / −3.842 / −3.522 / −4.006 dB | Agrees |
| same | S21 with Enhanced response | −3.52 dB | −3.522 dB (all five points) | Agrees |
| same | S11 / S21 of the DUT (Fig. 2) | −9.54 / −3.52 dB | −9.54 / −3.522 dB | Agrees |

</details>

## Sources

Original work. The ENHANCED RESPONSE menu and the mark E, and the correction formula S21 × (1 − E<sub>s</sub> × S11), are from the source of
[NanoVNA-D (GitHub)](https://github.com/DiSlord/NanoVNA-D) (`apply_CH1_error_term` in `main.c`, `ui.c`, `plot.c`);
the correction of Saver is from the source of [NanoVNA-Saver (GitHub)](https://github.com/NanoVNA-Saver/nanovna-saver) (`correct21` in `Calibration.py`);
and the method of measuring flipped is from the scikit-rf example
[TwoPortOnePath, EnhancedResponse, and FakeFlip](https://scikit-rf.readthedocs.io/en/latest/examples/metrology/TwoPortOnePath,%20EnhancedResponse,%20and%20FakeFlip.html).
