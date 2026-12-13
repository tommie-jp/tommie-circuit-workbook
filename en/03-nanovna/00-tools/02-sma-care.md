---
book: nanovna
chapter: 0
id: 0-2
title: Tightening SMA, torque and handling cables
tier: 50
source: 自作
board: —
device: H4
ja: 91fe8ba1b55a8a9c15801373c603d40a327729fe
---

# 0-2 Tightening SMA, torque and handling cables

How well NanoVNA readings repeat depends strongly on **how the connectors are tightened**. Too loose and the reflection grows;
too tight and the connector is damaged. Learn the right way to tighten before you start measuring.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/circuit/02-sma-care.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Connect a cable to CH0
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
  - text 8,2 blue center: cable SMA (male)
```

</details>

- SMA is a **screw-on** connector. First bring the male and female together lightly, check that there is no play,
  then **turn the nut by hand** (no tools)
- Use a torque wrench only for the final tightening. **The rough guide is 8 in-lb (about 0.9 N·m)**.
  If you have no torque wrench, tighten by hand and then go only a little further with a flat wrench (rough guide)
- **Do not twist the cable itself.** Turn only the metal nut. Turning the whole cable
  twists the center conductor inside the connector and leads to a broken wire or a poor contact
- When not in use, cap both male and female to keep dust off the center conductor
- When bending, **do not bend sharply** (gentler than a radius of about 25 mm).
  If the inner conductor of the cable moves off center, the reflection grows at high frequencies (measured in 5-18)

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it is a procedure for tightening SMA, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | SOLT at the end of the cable (1-1) |
| Display | S21 Log Mag, S11 Log Mag |

Connect CH0 and CH1 with properly tightened cables (a through), calibrate at the end of the cables and measure:
the values come close to **the ideal 0 dB with no reflection**. Judge the tightening by the deviation from
this ideal.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/02-sma-care.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 2 Tight through is ideally flat (the baseline)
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

- The ideal is S21 = 0 dB, and S11 below the detection limit (0 in practice). **A measurement with properly
  tightened connectors comes quite close to this ideal**
- With a connector left loose, the reading moves away from this ideal: S11 rises, and
  the value wanders when you shake the cable lightly (repeatability is measured in 0-8)

## Values to check

| Tightening | Rough guide for S11 | What it shows |
| --- | --- | --- |
| firmly by hand + torque wrench | close to the ideal (low) | the right way to tighten |
| by hand only (loose) | higher than the ideal, wanders | more reflection, the value changes every time you measure |
| overtightened | may damage the thread | worse repeatability the next time you connect |

## Verification with LTspice (not applicable)

This exercise is a procedure for tightening SMA and has no circuit to calculate. The torque guide is 8 in-lb × 0.113 N·m/in-lb ≈ 0.90 N·m, which agrees with "about 0.9 N·m" in the text (arithmetic).
The 0 Ω through of Fig. 2 was solved in `sim/02-sma-care.cir` at 1 MHz and 300 MHz. S21 is 0.00 dB and S11 is below the detection limit, which agrees with the figure.

## Sources

Original work. The SMA torque guide is from general RF connector documentation (8 in-lb ≈ 0.9 N·m).

References: [SMA connector (Wikipedia)](https://en.wikipedia.org/wiki/SMA_connector), [Characteristic impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/特性インピーダンス)
