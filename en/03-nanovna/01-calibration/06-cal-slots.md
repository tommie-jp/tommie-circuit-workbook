---
book: nanovna
chapter: 1
id: 1-6
title: Calibration save slots and recalling them
tier: 100
source: 自作
board: —
device: H4
ja: c6c07d9333a438b603c49fd137ee452799cd3cdc
---

# 1-6 Calibration save slots and recalling them

The NanoVNA can save calibrated correction coefficients in **several slots**. Calibrate and save once for each
range you use often, and you can recall it without going through the 9 steps (1-1)
each time.

## Example of using the slots

| Slot | Range | Use |
| --- | --- | --- |
| 0 | 1 MHz–300 MHz | the usual range for looking at parts, fixtures and filters (1-1) |
| 1 | 130 MHz–160 MHz | tuning a 144 MHz band antenna (the 2 m band of 7-2) |
| 2 | 400 MHz–470 MHz | tuning a 430 MHz band antenna (7-3) |

**Instead of recalibrating every time you switch ranges**, calibrate each range in advance,
save it to a slot, and simply recall it when you need it.
Recalling is not recalibrating — **it only brings back the correction coefficients with the range and point count
as they were when saved**, so if you want to change the range, overwrite that slot (1-4).

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it is about saving calibration data, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 130 MHz–160 MHz (the slot 1 example) |
| Points | 101 |
| Calibration | recall the one saved in slot 1 |
| Display | S21 Log Mag, S11 Log Mag |

Measuring the Thru again just after recalling the slot should give back the same
ideal as when it was saved.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/06-cal-slots.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 130M-160M 101
title: Fig. 1 Thru just after recalling slot 1 is flat
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 130M
  - 144M
  - 160M
notes:
  - text 131M -40dB: ideal is flat (S21 0 dB, S11 −∞ below the frame)
```

</details>

## Values to check

| What to check | Expected value | What it shows |
| --- | --- | --- |
| S21 of the Thru just after recalling | 0 dB (calculated value) | saving and recalling are correct |
| S11 of the Thru just after recalling | below the detection limit (calculated value) | the reflection correction is saved too |
| sweep range and point count recalled | same as when saved | to change the range you have to overwrite and save (1-4) |

**Saved slots are not erased when the power is turned off.** But a calibration stays valid only for a limited time
(temperature, aging, 1-9), so before using a slot that has not been used for a while,
measure the Thru again to check it.

## Verification with LTspice (not applicable)

This exercise is about using calibration save slots and has no circuit to calculate. The Thru just after recalling in Fig. 1 is a 0 Ω through, with S21 = 0 dB and S11 below the detection limit (arithmetic).

## Sources

Original work.

References: [NanoVNA V2 Official Site](https://nanorfe.com/nanovna-v2.html), [LiteVNA](https://www.zeenko.tech/litevna)
