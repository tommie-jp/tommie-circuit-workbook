---
book: nanovna
chapter: 1
id: 1-8
title: Checking the 50 Ω of the Load at DC
tier: 100
source: 自作
board: —
device: H4
ja: a345fe6375d83549b58bb86fd60883d65a8b233a
---

# 1-8 Checking the 50 Ω of the Load at DC

The Load of the calibration is used as "exactly 50 Ω" (1-7). At low frequencies the Load is
almost a plain resistor, so **measuring it on the resistance range of a multimeter checks its value**.
The departure from 50 Ω becomes, as it is, the lowest reflection you can read at low frequencies. Measure the supplied Load,
the homemade Load (3-4) and the 100 Ω test piece (0-5) with a multimeter.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/circuit/08-load-dc-check.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Meter between the center and shell of the Load
parts:
  J1: sma 2,2 mirror
  R1: resistor 4,2 4,4 50
  M1: ohmmeter 6,2 6,4
wires:
  - J1.1 -| 4,2
  - 4,2 -- 6,2
  - J1.2 |- 4,4
  - 4,4 -- 6,4
notes:
  - text 3,1 blue center: inside the Load (J1 and R1)
```

</details>

- R1 is the resistor inside the Load (ideally 50 Ω). Put the red lead of the multimeter (M1) on the center conductor
  pin and the black lead on the shell (the threaded part)
- **Measure the Load disconnected from the NanoVNA.** Measured while connected, the voltage of the multimeter
  is applied to CH0
- The current of the multimeter's resistance range is about 1 mA (rough guide). In 50 Ω that dissipates 50 µW, which does not
  harm the Load

## Procedure

| # | Step | Why |
| --- | --- | --- |
| 1 | set the multimeter to the 200 Ω range (resistance, if it is autoranging) | to read down to the 0.1 Ω digit |
| 2 | touch the tips of the red and black leads together and note the reading (0.1–0.3 Ω). If there is a REL (relative) button, press it to zero | subtracts the resistance of the leads |
| 3 | touch the center conductor and the shell of the Load and read. Read 3 times, changing how you touch | shows the spread of the pin contact resistance |
| 4 | subtract the lead resistance of step 2 (not needed if you used REL) | |
| 5 | also check that the Short reads 0.2 Ω or less and the Open reads OL (too large to measure) | none of the three is broken inside |

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it is a procedure for measuring a Load with a multimeter, and there is no circuit to build (the Load is a ready-made one or the one built in 3-4).

| Item | Value |
| --- | --- |
| Range | 1 MHz–30 MHz (a low range where the Load stays almost a resistor) |
| Points | 101 |
| Calibration | SOLT with a commercial Load (or another Load if you have none), then connect the Load to be measured as the DUT |
| Display | S11 Log Mag, S11 Smith chart |

The screen of the NanoVNA for a Load that the multimeter read as **51.0 Ω**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/08-load-dc-check.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-30M 101
title: Fig. 2 Load of 51.0 Ω at DC is −40.09 dB (51.0 Ω + j0.0 Ω)
dut:
  - series R 51
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 10M
notes:
  - text 15M -25dB: 1 Ω off gives a −40 dB reflection
```

</details>

- The reflection coefficient is Γ (gamma) = (51 − 50) / (51 + 50) = 0.0099. 20 log₁₀ 0.0099 = **−40.09 dB**
- The Smith reading is 51.0 Ω + j0.0 Ω. **The value read at DC and the NanoVNA reading
  at low frequency are the same** — this confirms that "the Load stays a resistor in this range"
- As the frequency rises, the inductance of the pins and the chip makes the reflection grow (1-7). What DC
  can check is only the resistance value

## Values to check

The R read with the multimeter, and the reflection of that Load (calculated values).

| R at DC | S11 Log Mag | SWR | Verdict (rough guide of this book) |
| --- | --- | --- | --- |
| 45 Ω | −25.58 dB | 1.11 | do not use for calibration |
| 48 Ω | −33.80 dB | 1.04 | usable, but cannot measure things with small reflection |
| 49 Ω | −39.91 dB | 1.02 | good |
| 49.5 Ω | −45.98 dB | 1.01 | good (within a 1 % resistor) |
| 50.5 Ω | −46.06 dB | 1.01 | good (within a 1 % resistor) |
| 51 Ω | −40.09 dB | 1.02 | good |
| 52 Ω | −34.15 dB | 1.04 | usable, but cannot measure things with small reflection |
| 55 Ω | −26.44 dB | 1.10 | do not use for calibration |

- **Within the 1 % range (49.5–50.5 Ω) it is better than −46 dB.** The homemade Load
  (two 100 Ω resistors in parallel, 3-4) also falls in this range if the resistors are 1 % parts
- A Load 2 Ω or more off (worse than −34 dB) means that after calibrating with it, reflections smaller than −34 dB
  cannot be read (the same reasoning as 1-7)
- Measure the 100 Ω test piece (0-5) with the same procedure and note its DC value. Compared with the NanoVNA reading
  at 10 MHz, it also serves to check the calibration

## Verification with LTspice

In `sim/08-load-dc-check.cir`, the `dut:` model of the figure was put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| R at DC | S11 in the text | LTspice (10 MHz) | SWR | Verdict |
| --- | --- | --- | --- | --- |
| 45 Ω | −25.58 dB | −25.58 dB | 1.11 | Agrees |
| 48 Ω | −33.80 dB | −33.80 dB | 1.04 | Agrees |
| 49 Ω | −39.91 dB | −39.91 dB | 1.02 | Agrees |
| 49.5 Ω | −45.98 dB | −45.98 dB | 1.01 | Agrees |
| 50.5 Ω | −46.06 dB | −46.06 dB | 1.01 | Agrees |
| 51 Ω (Fig. 2) | −40.09 dB | −40.09 dB (51.00 Ω + j0.00 Ω) | 1.02 | Agrees |
| 52 Ω | −34.15 dB | −34.15 dB | 1.04 | Agrees |
| 55 Ω | −26.44 dB | −26.44 dB | 1.10 | Agrees |

</details>

## Sources

Original work.

References: [Characteristic impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/特性インピーダンス), [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
