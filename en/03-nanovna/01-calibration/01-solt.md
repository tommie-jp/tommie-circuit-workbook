---
book: nanovna
chapter: 1
id: 1-1
title: The 9 steps of SOLT and saving
tier: 50
source: 自作 (校正の手順は NanoVNA V2 系ユーザーマニュアルを参考にした)
board: —
device: H4
ja: aa91315ebec83e899da563dc653e23af75187b4f
---

# 1-1 The 9 steps of SOLT and saving

**Without calibration, the numbers of a NanoVNA cannot be trusted.** The basic calibration is SOLT
(Short, Open, Load, Thru): connect three standards to CH0 in turn, and connect CH0 to CH1 with
the Thru. It takes nine steps, and at the end you save it to a slot.

## Nine steps

| # | Step | Operation |
| --- | --- | --- |
| 1 | set the range | enter the start, stop and point count of the frequencies you want to measure first |
| 2 | Open on CH0 | connect the Open of the calibration kit and press OPEN |
| 3 | Short on CH0 | swap to the Short and press SHORT |
| 4 | Load (50 Ω) on CH0 | swap to the Load and press LOAD |
| 5 | Load on both ports | connect a Load to both CH0 and CH1 and press ISOLN (can often be skipped) |
| 6 | Thru between CH0 and CH1 | connect them with the Thru of the calibration kit and press THRU |
| 7 | let it calculate | press DONE to calculate the correction coefficients |
| 8 | choose a slot | choose the number to save to (touched on in 1-6) |
| 9 | save | press SAVE to write it |

**The calibration works without step 5 (ISOLN).** Without the isolation correction,
only the accuracy of measurements with a very small S21 (beyond −60 dB or so) drops,
and you need not worry about it in the Essential exercises of this book.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/circuit/01-solt.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Connect the Short to CH0 (step 3)
parts:
  M1:
    type: device
    at: 2,3.12
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  J1: sma 8,3
  G1: ground 8,4
wires:
  - M1.CH0 -- J1.1
  - J1.2 -- 8,4
notes:
  - text 8,2 blue center: Short
```

</details>

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it is a calibration procedure, and there is no circuit to build (the standards are the supplied ones, or the homemade kit built in 3-4).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | the 9 steps above (Open / Short / Load / Thru, ISOLN optional) |
| Display | S21 Log Mag, S11 Log Mag |

When the calibration is done, **connect the Thru again to check it**. The ideal is
S21 = 0 dB and S11 below the detection limit.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/01-solt.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 2 Thru again after calibration — ideal is flat
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 300M
notes:
  - text 20M -40dB: ideal is flat (S21 0 dB, S11 −∞ below the frame)
```

</details>

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| S21 of the Thru after calibration | 0 dB (calculated value) | the calibration was done correctly |
| S11 of the Thru after calibration | below the detection limit (calculated value) | the reflection correction works too |
| just after recalling from a slot | same values as above | saving and recalling work correctly (1-6) |

## Verification with LTspice (not applicable)

This exercise is the 9 steps of SOLT and has no circuit to calculate. The Thru after calibration in Fig. 2 (a 0 Ω through) ideally gives S21 = 0 dB and S11 below the detection limit (the same as the other 0 Ω throughs in `sim/`. Arithmetic).

## Sources

Original work. The SOLT procedure follows the calibration section of the NanoVNA V2 user manual.

References: [NanoVNA V2 Official Site](https://nanorfe.com/nanovna-v2.html), [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
