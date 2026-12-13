---
book: nanovna
chapter: 1
id: 1-3
title: Thru and 0 dB of S21
tier: 50
source: 自作
board: —
device: H4
ja: 51dde7c8f4918a2f1514c6d81a6c2cf710bc52b2
---

# 1-3 Thru and 0 dB of S21

The last standard of SOLT is the **Thru** — it connects CH0 and CH1 directly. This one step
sets the reference of S21 (0 dB, phase 0°). Insert the wrong Thru and every S21 afterward
is shifted as a whole.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/circuit/03-thru.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Connect CH0 and CH1 with the Thru
parts:
  M1:
    type: device
    at: 2,3.12
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  J1: sma 10,3
  G1: ground 10,4
  J2: sma 7,4
  G2: ground 7,5
wires:
  - M1.CH0 -- J1.1
  - J1.2 -- 10,4
  - M1.CH1 -| J2.1
  - J2.2 -- 7,5
notes:
  - text 10,2 blue center: CH0 side
  - text 8,4 blue left: CH1 side
  - text 9,6 blue center: join these two with the Thru adapter
```

</details>

- The Thru of a calibration kit is in most cases **a short female–female adapter**. The ends of the cables
  screw straight into it
- The moment the Thru is in, CH0 and CH1 become electrically **one and the same point** (no attenuation and
  no phase shift: that is the definition of the Thru)

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it is a calibration procedure, and the Thru is a single adapter, so there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | at the Thru step (step 6 of 1-1) |
| Display | S21 Log Mag, S11 Log Mag |

The ideal of the Thru can be represented by the same model as `series R 0` (a 0 Ω resistor = a plain wire).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/03-thru.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 2 Ideal Thru is flat (no loss, no reflection)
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
| S21 of the Thru | 0 dB (calculated value) | a reference point with no attenuation and no gain |
| S11 of the Thru | below the detection limit (calculated value) | no departure from 50 Ω |
| S21 before calibration (Thru step skipped) | lower by the loss of the cables themselves | without the Thru reference, the cable loss is taken for loss in the DUT |

If you calibrate without the Thru, every DUT you measure afterward comes out **with the loss of
two cables added on top**. This matters especially in exercises that measure attenuation or gain (Chapters 6 and 8).

## Verification with LTspice (not applicable)

This exercise states the ideal of the Thru (a 0 Ω through) and has no circuit to calculate. For a 0 Ω series resistor, S21 = 2 × 50 / (2 × 50 + 0) = 1 (0 dB) and S11 = 0 (arithmetic).

## Sources

Original work.

References: [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ), [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
