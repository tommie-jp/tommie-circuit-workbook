---
book: nanovna
chapter: 10
id: 10-5
title: Managing calibration data — per kit and cable
tier: 200
source: 自作 (ファイルの形は NanoVNA-Saver のソース)
board: —
device: H4
ja: f80e4c8ca12ae245e194cf02a421c45f85609938
---

# 10-5 Managing calibration data — per kit and cable

One calibration (SOLT) is needed for each **combination of kit, cable, range and points**. The unit can hold only a few in its slots (1-6), but
a NanoVNA-Saver calibration (2-9) can be kept in a file with Save calibration, so you can have as many as there are combinations. As the number grows,
**which file belongs to which cable** becomes unclear, and the mistake of measuring with the calibration of a different cable happens. In this exercise:

1. Record the combination with rules for the file name and Notes
2. Make a list of calibration files in Python, and **read the cable length back from the content of each file** (so a mistake in the name is noticed)
3. After loading a calibration, measure **a 100 Ω check resistor** once to confirm that the calibration and the cable match

## File names and Notes

| What | Where | Example |
| --- | --- | --- |
| kit, cable, range | file name | `cal_kitA_cab30cm_1M-300M.cal` |
| points, date, room temperature, unit version | Notes in Saver's calibration window (goes into the `!` lines of the file) | `kit A (supplied), cable 30 cm (RG174), 1-300 MHz 101 points` |
| which calibration was used for which measurement | `README.txt` in the measurement folder | `10-3-*.s2p use cal_kitA_cab30cm_1M-300M.cal` |

- A Saver calibration file is text. After the first line `# Calibration data for NanoVNA-Saver` come the Notes as `!` lines,
  and after the heading `# Hz ShortR ShortI OpenR OpenI LoadR LoadI` (for 2 ports, also `ThroughR` … `IsolationI`) come
  **the raw measured values of Short, Open, Load (and Through …), one line per frequency**, as real and imaginary parts (`Calibration.py` in the Saver source)
- The raw values are values after correction by the unit's calibration (slot 0, 2-9), and are **the Short, Open and Load at Saver's calibration plane (the end of the cable) measured as they are**.
  How the phase of the Short turns contains the cable length, and the size of the Load contains the mismatch of the cable and the Load. This is why the combination can be read back from the content
- Make a new file whenever you change the kit, change the cable, refit a connector, or change the range or points (1-4).
  For the same combination, the rough guide to how long before taking it again is in 1-9

## Listing script

Type `python cal_list.py 'cal_*.cal'`: for each file it prints the Notes, range, points, one or two ports,
**the cable delay and length derived from the slope of the Short phase**, and the maximum raw reflection of the Load. Python 3.10 or later, standard library only.

```python
import cmath
import glob
import math
import statistics
import sys

C0 = 299_792_458.0   # speed of light in vacuum [m/s]


def read_cal(path):
    """Saver calibration file: '!' lines are Notes, '#' lines are headings, the rest are values, one line per frequency."""
    notes, freqs, short, load = [], [], [], []
    two_port = False
    with open(path, encoding="utf-8") as fp:
        for line in fp:
            line = line.strip()
            if line.startswith("!"):
                notes.append(line[1:].strip())
            elif line.startswith("#"):
                two_port = two_port or "ThroughR" in line
            elif line:
                v = [float(x) for x in line.split()]
                freqs.append(v[0])
                short.append(complex(v[1], v[2]))
                load.append(complex(v[5], v[6]))
    return notes, freqs, short, load, two_port


def delay_from_short(freqs, short):
    """One-way delay τ to the calibration plane from the slope of the Short phase: −Short = e^(−j2ωτ)."""
    ph = [cmath.phase(-s) for s in short]
    un = [ph[0]]
    for p in ph[1:]:                      # remove the phase wrap (unwrap)
        d = p - un[-1]
        un.append(un[-1] + d - 2 * math.pi * round(d / (2 * math.pi)))
    slope, _ = statistics.linear_regression(freqs, un)   # [rad/Hz]
    return -slope / (4 * math.pi)


def main():
    for path in sorted(glob.glob(sys.argv[1])):
        notes, freqs, short, load, two_port = read_cal(path)
        tau = delay_from_short(freqs, short)
        worst = max(20 * math.log10(abs(z)) for z in load)
        print(path)
        for n in notes:
            print(f"  note: {n}")
        print(f"  {freqs[0] / 1e6:g}-{freqs[-1] / 1e6:g} MHz, {len(freqs)} points, {'2 ports (with Thru)' if two_port else '1 port'}")
        print(f"  cable delay {tau * 1e9:.2f} ns ({tau * C0 * 0.66 * 100:.0f} cm at vf 0.66), "
              f"max raw Load reflection {worst:.1f} dB")


if __name__ == "__main__":
    main()
```

- An ideal Short has Γ (gamma) = −1. At the end of a cable with length it becomes −e<sup>−j2ωτ</sup> (ω (omega) = 2πf, π is pi, τ (tau) is the one-way delay), and
  the phase turns in proportion to frequency. τ is derived from its slope, −4πτ [rad/Hz]. The length is τ × speed of light × vf (velocity factor, 5-2)
- If the phase turns more than π between neighboring points, the unwrap fails. Make the point spacing finer than 1 / (4τ)
  (for 1 m at vf 0.66, τ = 5.05 ns, giving 50 MHz; the 2.99 MHz of 101 points over 1–300 MHz is plenty)
- **If the "30 cm" in the name and the length read from the content do not agree, the file was mixed up**. If the Load reflection has grown a lot since the previous list,
  the Load or a connector is damaged (1-7)

This script has **not yet been run** on calibration files saved by Saver (not verified on hardware). On a PC, two 101-point `.cal` files were made in the same form as Saver's source writes,
from the Short, Open and Load (a Load with a −34 dB reflection) at the end of 30 cm and 1 m (vf 0.66) cables plus noise with a standard deviation of 0.001,
and running the script confirmed that it prints "1.52 ns (30 cm)" and "5.05 ns (100 cm)", with Load maxima of −32.9 dB and −33.1 dB.

## Schematic

The 100 Ω check resistor is the homemade Load of 3-4 with its two 100 Ω resistors reduced to one.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/circuit/05-cal-file-management.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 100 Ω check resistor (one SMA and one resistor)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 4,4 100
  G1: ground 4,4
wires:
  - J1.1 -- 4,2
  - J1.2 -- 2,4 -- 4,4
notes:
  - text 1,1.2 blue left: plugs into the end of the 30 cm cable
```

</details>

This exercise has no wiring diagram: the 100 Ω check resistor is built the same way as the Load perfboard of 3-4 (Fig. 4 of 3-4), with just one resistor.

## Sweep settings

The instrument is the VNA (NanoVNA-H4 and NanoVNA-Saver on a PC; the standard LiteVNA64 works the same). The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | read `cal_kitA_cab30cm_1M-300M.cal` with Saver's Load calibration and press Apply |
| Display | S11 SWR and Smith |

Measuring 100 Ω with the calibration of the right combination gives SWR 2.00 at every frequency, staying at one point, r = 2 on the real axis of the Smith chart.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/vna/05-cal-file-management-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 2 100 Ω, right calibration — SWR 2.00, r = 2
dut:
  - series R 100
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 10M
  - 100M
```

</details>

If the part is plugged into a 1 m cable but the 30 cm calibration is loaded, 70 cm of cable remains between the calibration plane and the 100 Ω.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/vna/05-cal-file-management-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 30 cm calibration, 1 m cable — Smith turns
dut:
  - line 50 70cm vf 0.66
  - series R 100
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 10M
  - 100M
```

</details>

- Even in Fig. 3 **the SWR stays at 2.00**. A lossless cable does not change the size of the reflection, only turns its phase, so a check with SWR or LOGMAG
  does not catch the mix-up. **Check with the Smith chart (or R and X)**
- An extra 70 cm of cable is 3.54 ns one way. The reflection of 100 Ω (Γ = 1/3) turns by 2ωτ: −25.5° at 10 MHz and −254.5° (= +105.5°) at 100 MHz

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | carbon film resistor (1/4 W, pins cut short) | 100 Ω |
| J1 | edge-mount SMA (female) | built like the Load of 3-4 |
| — | instruments | NanoVNA-H4, PC (NanoVNA-Saver, Python 3.10 or later) |
| — | power supply | not used |

## Values to check

Calculated values (an ideal 100 Ω; the pin inductance follows the rough guides of 3-4 and 1-7, and the closer to 300 MHz, the more the point moves up from r = 2).

| Calibration | Frequency | SWR | Smith reading | What it shows |
| --- | --- | --- | --- | --- |
| right combination (Fig. 2) | 10 MHz, 100 MHz | 2.00 | 100.0 Ω + j0.0 Ω | the calibration and the cable match |
| 30 cm calibration on a 1 m cable (Fig. 3) | 10 MHz | 2.00 | 87.3 Ω − j28.2 Ω | the point starts to turn even at low frequency |
| same | 100 MHz | 2.00 | 34.5 Ω + j25.0 Ω | turns a lot. SWR alone does not show it |
| script reading (30 cm file) | — | — | 1.52 ns (30 cm) | the name and the content agree |

- Make the 100 Ω check resistor something other than the calibration standards (Short, Open, Load). Measuring the Load used for calibration only says the calibration "agrees"
- Writing the result of the check (R + jX at 10 MHz and 100 MHz) as one line in `README.txt` together with the calibration file name lets you compare on a later day when the same combination is loaded

## Verification with LTspice

`sim/05-cal-file-management.cir` solves 100 Ω as a one-port (Fig. 2) and 100 Ω at the end of 70 cm (vf 0.66, an ideal T element with a one-way delay of 3.537 ns) (Fig. 3)
at 10 MHz and 100 MHz, and reads the input Z. These are ideal models, not measurements. The imaginary part of the reading comes back without its sign, so the magnitudes were compared (the sign follows the direction Γ turns: capacitive − at 10 MHz, inductive + at 100 MHz).

<details><summary>Results table</summary>

| Figure | Frequency | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| Fig. 2 | 10, 100 MHz | 100.0 Ω + j0.0 Ω (SWR 2.00) | 100.0 Ω + j0.0 Ω | Agrees |
| Fig. 3 | 10 MHz | 87.3 Ω − j28.2 Ω | 87.27 Ω, imaginary magnitude 28.15 Ω | Agrees |
| Fig. 3 | 100 MHz | 34.5 Ω + j25.0 Ω | 34.54 Ω, imaginary magnitude 24.99 Ω | Agrees |

</details>

The delay is 0.30 m ÷ (0.66 × 299 792 458 m/s) = 1.516 ns, 5.054 ns for 1 m and 3.538 ns for 70 cm. The angle turned is −2 × 360° × 10 MHz × 3.538 ns = −25.5° (arithmetic).

## Sources

Original work. The form of the calibration file (heading lines, `!` Notes, order of the columns) and Save calibration / Load calibration are from the README and the source (`Calibration.py`) of
[NanoVNA-Saver](https://github.com/NanoVNA-Saver/nanovna-saver).

See also: [Smith chart (Wikipedia)](https://en.wikipedia.org/wiki/Smith_chart), [Velocity factor (Wikipedia)](https://en.wikipedia.org/wiki/Velocity_factor)
