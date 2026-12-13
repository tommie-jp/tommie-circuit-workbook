---
book: nanovna
chapter: 10
id: 10-3
title: Batch measurement of 10 parts
tier: 200
source: 自作 (関数は scikit-rf のドキュメント)
board: PF
device: H4
ja: a6e52dd5f663ed05dbff13a927c9d3da5d765fdc
---

# 10-3 Batch measurement of 10 parts

The main exercise is 11-3 of the Analog Discovery book with the same title: it measures ten 1 kΩ resistors with a voltage divider, writes them to a CSV
and counts the mean, the spread and the ones outside the tolerance. This exercise describes only **what changes when the same batch is done on the VNA**.

| | 11-3 of the Analog Discovery book | This exercise (VNA) |
| --- | --- | --- |
| What is measured | ten 1 kΩ resistors (±5 %) | **ten 100 pF ceramic capacitors (CH characteristic, ±5 %)** |
| How | the SDK reads the divider against a reference resistor | Z from the S21 of the series fixture of 3-1 |
| Record per part | press Enter and the SDK measures and adds 1 line to the CSV | save each part to an `.s2p` in Saver (name it with the exercise number and the part number) |
| Calculation | 1-point DFT → solve the divider equation backwards | read the `.s2p` with scikit-rf → Z → C |
| Reference | R1 (±1 %) sets the mean | **the calibration (SOLT) and subtracting the fixture's wire** set the mean |

The frequency is 10 MHz. The reactance of 100 pF is −j159 Ω, the same order as the 50 Ω system, and S21 leans neither toward 0 dB nor
toward −∞, so this is close to where the Z reading is most stable (the same idea as making R1 and R<sub>x</sub> about equal in 11-3).

## The equation for Z on the series fixture, and the fixture's wire

The S21 of the series fixture is set only by the Z between CH0 and CH1: S21 = 2Z<sub>0</sub> / (2Z<sub>0</sub> + Z). Solved backwards,
**Z = 2Z<sub>0</sub> (1 − S21) / S21** (Z<sub>0</sub> = 50 Ω). The capacitance is C = −1 / (2πf × Im Z) (π is pi).

But the calibration plane is the SMA plane of the fixture, so Z also includes **the inductance of the wire on the fixture**. The estimate of 3-1 is
about 52 nH for the whole wire and about 45 nH without the 3 holes of the part (rough guide), which is +j2.83 Ω at 10 MHz. Reading 100 pF as it is gives
1 / (1 − ω²LC) = 1.018 times (ω (omega) = 2πf), **+1.8 %** too large. In an exercise that looks at a spread within a ±5 % tolerance, this cannot be ignored.
So **save one sweep with a thick copper wire inserted in place of the part, and subtract its Z from the Z of every part** (the simplest form of
the de-embedding of 3-8: just subtracting a series Z).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/circuit/03-batch-measurement.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 100 pF in the series fixture (swapped 10 times)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 6,2 100p
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,3.2 blue center: also measure a wire once in place of C1
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/perfboard/03-batch-measurement.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Swap 100 pF parts at f10–i10 (3-1 fixture)
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/ceramic f10 i10 100p
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

- Soldering 2 pins taken from an IC socket into the part holes of the 3-1 fixture (f10, i10) lets you swap the 10 parts without using the soldering iron.
  The pins also become part of "the fixture's wire" and are subtracted along with it by the copper-wire sweep
- Cut the capacitor pins to the same length each time (3 mm from the body). Differences in pin length are not subtracted and remain
- Insert the copper wire in the same holes as the parts, at the same length (it is the reference for the Z that is subtracted)

## Sweep settings

The instrument is the VNA (NanoVNA-H4; the standard LiteVNA64 works the same). The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–21 MHz (point spacing 0.2 MHz; 10 MHz falls exactly on a point) |
| Points | 101 |
| Calibration | SOLT, at the end of the cables (just before they plug into the SMA of the fixture) |
| Saving | the copper wire as `10-3-wire.s2p`, the parts as `10-3-c01.s2p`–`10-3-c10.s2p` |
| Display | S21 Log Mag and phase |

The screen you should see with the 45 nH fixture wire and a 100 pF part (ESL 5 nH, rough guide) inserted.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/vna/03-batch-measurement.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-21M 101
title: Fig. 3 45 nH + 100 pF — −5.36 dB, +57.3° at 10 MHz
dut:
  - series L 45n
  - series C 100p esl 5n
traces:
  - S21 logmag
  - S21 phase
markers:
  - 10M
```

</details>

The S21 phase is positive (leading) because the part is capacitive. The copper wire alone gives −0.00 dB, −1.6° at 10 MHz (inductive, lagging).

## Calculation script

`pip install scikit-rf` (10-2). Type `python batch_c.py 10-3-wire.s2p '10-3-c*.s2p'`: it writes `batch_c.csv` and
prints the mean, standard deviation, minimum, maximum and the file names outside the tolerance.

```python
import csv
import glob
import math
import statistics
import sys

import skrf as rf

F = 10e6          # frequency at which the capacitance is read [Hz] (on a sweep point)
NOMINAL = 100e-12  # nominal 100 pF
TOL = 0.05        # tolerance ±5 % (J)
Z0 = 50.0


def z_series(path):
    """Z between CH0 and CH1 from the S21 of the series fixture: Z = 2·Z0·(1 − S21) / S21."""
    ntw = rf.Network(path).interpolate(rf.Frequency.from_f([F], unit="Hz"))
    s21 = ntw.s[0, 1, 0]
    return 2 * Z0 * (1 - s21) / s21


def main():
    z_wire = z_series(sys.argv[1])            # saved with a thick copper wire inserted in place of the part
    print(f"fixture wire: {z_wire.real:.2f} Ω + j{z_wire.imag:.2f} Ω "
          f"(L = {z_wire.imag / (2 * math.pi * F) * 1e9:.1f} nH)")
    rows = []
    for path in sorted(glob.glob(sys.argv[2])):
        z = z_series(path) - z_wire               # subtract the fixture wire
        c = -1 / (2 * math.pi * F * z.imag)        # X = −1 / (ωC)
        rows.append((path, c))
    with open("batch_c.csv", "w", newline="", encoding="utf-8") as fp:
        w = csv.writer(fp)
        w.writerow(["file", "capacitance (pF)", "deviation (%)"])
        for path, c in rows:
            w.writerow([path, f"{c * 1e12:.2f}", f"{(c / NOMINAL - 1) * 100:+.2f}"])
    cs = [c * 1e12 for _, c in rows]
    bad = [p for p, c in rows if abs(c / NOMINAL - 1) > TOL]
    print(f"{len(cs)} parts  mean {statistics.mean(cs):.2f} pF  std dev {statistics.stdev(cs):.2f} pF")
    print(f"min {min(cs):.2f} pF  max {max(cs):.2f} pF  out of tolerance {bad or 'none'}")


if __name__ == "__main__":
    main()
```

- It writes a CSV of the same form as `report()` in 11-3, so the matplotlib figure of 11-4 of the Analog Discovery book can be used as it is
  (read the column name "resistance (Ω)" as "capacitance (pF)")
- What is subtracted is Z (a complex number), not S21 or dB. Series Z values add, so subtraction removes them
- The ESL (5 nH of the part's pins, rough guide) is not subtracted and remains; at 10 MHz it reads 1 / (1 − ω²LC) = **+0.2 %** large.
  It affects all 10 parts the same way, so it does not affect the spread (standard deviation)

This script has **not yet been run** on files saved by a NanoVNA (not verified on hardware). On a PC, the S parameters were calculated for a 45 nH fixture wire, ESL 5 nH and
10 parts of 96.5–107.0 pF (one part made 107 pF to create one outside the tolerance), noise with a standard deviation of 0.0005 was
added to the real and imaginary parts, 11 `.s2p` files were made in the same form as Saver's, and the script was run (scikit-rf 2.2.0). It read the fixture wire as "44.7 nH", the capacitance of each part
within ±0.15 pF of 1.002 times the true value (the ESL), and only `10-3-c07.s2p` appeared as out of tolerance. The same synthetic files also confirmed that without subtracting the copper wire,
every part reads about 1.8 % large.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| C1 | ceramic capacitor (leaded, CH characteristic, ±5 %, 50 V), 10 pieces | 100 pF |
| — | copper wire (tinned wire 0.6 mm) | same holes and length as C1 |
| J1, J2 | edge-mount SMA (female) | the series fixture of 3-1 |
| — | instruments | NanoVNA-H4, PC (NanoVNA-Saver, Python 3, scikit-rf) |
| — | power supply | not used |

## Values to check

Calculated values (the 45 nH fixture wire and the 5 nH ESL are rough guides).

| Item | Value | What it shows |
| --- | --- | --- |
| S21 of the copper wire (10 MHz) | −0.00 dB, −1.6°. The script reads L ≈ 45 nH | the size of the fixture wire. Compare with the estimate of 3-1 |
| S21 of 100 pF (10 MHz, Fig. 3) | −5.36 dB, +57.3° | the reading is in a good place for calculating Z |
| 100 pF read without subtracting | 102.0 pF (+2.0 %) | the fixture wire error is close to half the tolerance |
| 100 pF read after subtracting | 100.2 pF (+0.2 %, the ESL) | what remains is the part's own pins |
| mean and standard deviation of the 10 | measure and write in | whether they line up within CH ±5 %. How to read the distribution is in 4-28 |

- The noise on one reading is about ±0.15 pF in the synthetic test above. **Narrowing the IF bandwidth (2-9) or Saver's averaging (Averaged sweep) reduces it**
- If you redo the calibration, take the copper-wire sweep again too (the subtraction reference is used as a pair with the calibration; 10-5)

## Verification with LTspice

`sim/03-batch-c.cir` solves a circuit with only the 45 nH fixture wire and circuits of 45 nH + 95, 100 and 105 pF (ESL 5 nH) at 10 MHz,
and derives Z and C from the real and imaginary parts of S21 (the same equations as the script). These are ideal models, not measurements. The imaginary part of the reading comes back without its sign,
so the sign was taken from the phase.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Z of the copper wire | +j2.83 Ω (45 nH) | +j2.827 Ω (45.0 nH) | Agrees |
| S21 of 100 pF (Fig. 3) | −5.36 dB, +57.3° | −5.36 dB, +57.3° | Agrees |
| 100 pF, not subtracted | 102.0 pF | 102.01 pF | Agrees |
| 95, 100, 105 pF, after subtracting | 95.2, 100.2, 105.2 pF (+0.2 %) | 95.18, 100.20, 105.22 pF | Agrees |

</details>

1 / (1 − (2π × 10 MHz)² × 45 nH × 100 pF) = 1.018, and 1.002 for 5 nH in the same way (arithmetic).

## Sources

Original work. The functions (`Network`, `interpolate`) are from the [scikit-rf Documentation](https://scikit-rf.readthedocs.io/en/latest/).
The CSV form and the way the statistics are produced follow 11-3 of the Analog Discovery book.

See also: [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
