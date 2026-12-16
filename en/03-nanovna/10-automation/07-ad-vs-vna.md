---
book: nanovna
chapter: 10
id: 10-7
title: Matching against the measurements of the AD book (1–10 MHz)
tier: 200
source: 自作 (関数は scikit-rf のドキュメント)
board: PF
device: H4
tools: [AD, VNA]
ja: b5c67ea59d8aeef65940b01cfe0a0930895a3229
---

# 10-7 Matching against the measurements of the AD book (1–10 MHz)

1–10 MHz is a band that both the Network of the Analog Discovery 3 (AD3) and the VNA can measure (8-8 of the AD book compared
the two with a thru). In this exercise, measure the same third-order LC low-pass with the 2 instruments and check in Python **whether the 2 sets of numbers say the same thing**.

As they are, the numbers do not agree, because the 2 instruments measure **different quantities**.

| | S21 of the VNA | Reading of the AD3 Network (CH2/CH1) |
| --- | --- | --- |
| Input side | a 50 Ω source. The voltage at the filter input changes with the input Z | CH1 measures **the voltage at the filter input itself** and divides by it |
| Output side | a 50 Ω termination | the Load of 3-4 (50 Ω) on the output, measured with CH2 (1 MΩ ∥ 24 pF) |
| Quantity measured | S21 = 2V<sub>out</sub> / E<sub>source</sub> | H = V<sub>out</sub> / V<sub>in</sub> |

The input voltage is V<sub>in</sub> = E (1 + S11) / 2, so **H = S21 / (1 + S11)** (when the output is 50 Ω). The VNA also measures S11, so
"the value the AD3 should read" can be calculated from the VNA's `.s2p`. If this agrees with the AD3 reading, the 2 instruments see the same filter the same way.

## Schematic

The parts are a third-order Butterworth rounded to E12 (C 637 pF → 680 pF, L 3.18 µH → 3.3 µH; the −3 dB point is 4.77 MHz, lower than the design value of 5 MHz).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/circuit/07-ad-vs-vna.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Low-pass on the AD3 (VNA CH0 to J1, CH1 to J2)
parts:
  M1:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery 3
    pins: [2+, W1, 1+, GND]
  J1: sma 5,4 mirror
  C1: capacitor 7,4 7,6 680p
  L1: inductor 8,4 10,4 3.3u
  C2: capacitor 11,4 11,6 680p
  RL1: resistor 13,4 13,6 100
  RL2: resistor 15,4 15,6 100
  J2: sma 17,4
  G1: ground 5,6
  G2: ground 7,6
  G3: ground 11,6
  G4: ground 13,6
  G5: ground 15,6
  G6: ground 17,6
  G7: ground 3,4
wires:
  - J1.1 -- 6,4 -- 7,4 -- 8,4
  - 10,4 -- 11,4 -- 13,4 -- 15,4 -- 16,4 -- J2.1
  - M1.W1 -| 6,4
  - M1.1+ -| 6,4
  - M1.2+ -| 16,4
  - M1.GND -| 3,4
  - J1.2 -- 5,6
  - J2.2 -- 17,6
notes:
  - text 5,3 blue center: IN
  - text 16.6,3 blue center: OUT
  - text 14,7.2 blue center: Load of 3-4 (two 100 Ω in parallel)
```

</details>

- The AD3 connects from W1, CH1 and CH2 of the BNC adapter through SMA T adapters (1 male, 2 female). W1 and CH1 go on the T at J1,
  and CH2 and the Load of 3-4 (RL1 ∥ RL2 = 50 Ω) on the T at J2. RL1 and RL2 are off the board (inside the Load)
- To measure with the VNA, remove the Ts and plug CH0 directly into J1 and CH1 into J2 (CH1 of the VNA doubles as the 50 Ω termination)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/perfboard/07-ad-vs-vna.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Third-order low-pass (C1, L1, C2) between edge SMA
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/ceramic f10 f7 680p
  L1: inductor h10 k10 3.3u
  C2: capacitor/ceramic m10 m7 680p
wires:
  - a10 -- f10
  - f10 -- h10
  - k10 -- m10
  - m10 -- x10
  - 09 -- 07 black
  - 07 -- f7 black
  - f7 -- m7 black
  - m7 -- y7 black
  - y7 -- y9 black
```

</details>

- The board is built the same way as the series fixture of 3-1. The signal is a wire on row 10 and GND a wire on row 7, with both ends brought up through the edge holes to the arms of the SMA notches on row 9.
  C1 and C2 stand across rows 10 and 7, and the GND wire is broken at the pin holes of C1 and C2 (because wires connect only at the holes at their ends)
- Below 10 MHz, leaded parts (ceramic capacitors, axial inductors) are fine ("Part shapes and frequency ranges" in rules.md of 01-circuits). Cut the pins short

## Instrument settings

The instruments are the VNA (NanoVNA-H4; the standard LiteVNA64 works the same) and the Network of the AD3. There is no oscilloscope figure (the AD3 looks at Network gain and the VNA at S parameters).

| Instrument | Setting |
| --- | --- |
| VNA | 1 MHz–10 MHz, 91 points (every 0.1 MHz). SOLT at the end of the cables (just before they plug into J1 and J2). Save as `10-7-lpf.s2p` |
| AD3 Network | BNC adapter. Start 1 MHz, Stop 10 MHz, 101 points (logarithmic), W1 amplitude 0.2 V, Reference = CH1, DUT = CH2. Export as `10-7-ad.csv` |
| AD3 correction | First join the Ts at J1 and J2 with a thru, sweep, and take the Network correction (5-8 of the AD book), to remove the AD3's own droop near 10 MHz |

- W1 is set to 0.2 V to keep the current to about 10 mA when the input Z falls at 10 MHz (the 680 pF of C1 is −j23 Ω at 10 MHz) (rough guide)
- It is a ratio of CH1 and CH2 on the AD3, so errors in the output Z and amplitude of W1 cancel

The screen you should see on the VNA. The markers are the frequencies of the comparison table.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/vna/07-ad-vs-vna.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-10M 91
title: Fig. 3 S21 and S11 of the low-pass — S21 −3.67 dB at 5 MHz
dut:
  - shunt C 680p
  - series L 3.3u
  - shunt C 680p
traces:
  - S21 logmag
  - S11 smith
markers:
  - 3M
  - 5M
  - 7M
  - 10M
```

</details>

## Comparison script

`pip install scikit-rf` (10-2). Type `python compare_ad.py 10-7-lpf.s2p 10-7-ad.csv`: at the 5 frequencies of the table it lists the AD3 reading,
the AD3 reading predicted from the VNA, their difference, and the S21 of the VNA.

```python
import csv
import sys

import numpy as np
import skrf as rf

READ_AT = [1e6, 3e6, 5e6, 7e6, 10e6]   # frequencies of the table in the text [Hz]


def read_ad(path):
    """Read the 2 columns, frequency and CH2/CH1 in dB, from the WaveForms Network export (CSV). Skip lines that do not start with a number."""
    f, db = [], []
    with open(path, encoding="utf-8") as fp:
        for row in csv.reader(fp):
            try:
                f.append(float(row[0]))
                db.append(float(row[1]))
            except (ValueError, IndexError):
                continue                    # headings and '#' lines
    return np.array(f), np.array(db)


def main():
    vna = rf.Network(sys.argv[1])           # .s2p measured on the VNA (CH0 = J1, CH1 = J2)
    f_ad, db_ad = read_ad(sys.argv[2])      # CSV of the AD3 Network (CH1 = J1, CH2 = J2 with 50 Ω)
    s11, s21 = vna.s[:, 0, 0], vna.s[:, 1, 0]
    h = s21 / (1 + s11)                     # output voltage over input voltage (the quantity the AD3 measures)
    pred = 20 * np.log10(np.abs(h))
    s21_db = 20 * np.log10(np.abs(s21))
    print(" frequency   AD3 reading  from VNA   diff     VNA S21")
    for f in READ_AT:
        a = np.interp(f, f_ad, db_ad)        # interpolate both linearly between points and compare at the same frequency
        p = np.interp(f, vna.f, pred)
        s = np.interp(f, vna.f, s21_db)
        print(f"{f / 1e6:6.2f} MHz  {a:7.2f} dB  {p:7.2f} dB  {a - p:+5.2f} dB  {s:7.2f} dB")


if __name__ == "__main__":
    main()
```

- The WaveForms Network export has `#` lines and a heading line at the top, then column 1 is the frequency (Hz) and column 2 the magnitude of CH2 (dB)
  (rough guide: it can differ between versions, so open the top of the exported CSV and check the columns; the same caution as 11-4 of the AD book)
- `S21 / (1 + S11)` is the equation for an output terminated in 50 Ω. If you forget the Load on the AD3 side, it does not agree (the output becomes 1 MΩ)

This script has **not yet been run** on files measured with either instrument (not verified on hardware). On a PC, a 91-point `.s2p` of the S parameters of ideal parts with noise of standard deviation 0.0005
added, and a CSV of H with the CH2 input (1 MΩ ∥ 24 pF) on the output, written at 101 points (logarithmic) (with 2 `#` lines and 1 heading line at the top),
were made and the script was run (scikit-rf 2.2.0). The differences came out as +0.02 and +0.04 dB at 1 MHz and 3 MHz, and −0.14, −0.23 and −0.26 dB at 5, 7 and 10 MHz.
These differences are the 24 pF of CH2 deliberately put into the CSV, and agree with the "24 pF part" column of the table below.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| C1, C2 | ceramic capacitor (leaded, CH characteristic) | 680 pF |
| L1 | axial inductor (color-coded) | 3.3 µH |
| RL1, RL2 | the two 100 Ω resistors of the Load of 3-4 (50 Ω in parallel) | 100 Ω |
| J1, J2 | edge-mount SMA (female) | built like 3-1 |
| — | 2 SMA T adapters, 3 BNC-SMA adapter cables | for the AD3 only |
| — | instruments | NanoVNA-H4, AD3 (BNC adapter), PC (NanoVNA-Saver, WaveForms, Python 3, scikit-rf) |
| — | power supply | not used (only W1 and the VNA output) |

## Values to check

Calculated values (ideal parts). The AD3 column includes the CH2 input (1 MΩ ∥ 24 pF).

| Frequency | VNA S21 | AD3 predicted from the VNA (S21/(1+S11)) | AD3 reading (with 24 pF) | 24 pF part |
| --- | --- | --- | --- | --- |
| 1 MHz | −0.00 dB | −0.01 dB | +0.01 dB | +0.02 dB |
| 3 MHz | −0.24 dB | −2.01 dB | −1.98 dB | +0.03 dB |
| 5 MHz | −3.67 dB | −7.62 dB | −7.76 dB | −0.14 dB |
| 7 MHz | −10.51 dB | −12.92 dB | −13.15 dB | −0.23 dB |
| 10 MHz | −19.51 dB | −18.97 dB | −19.24 dB | −0.27 dB |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/graph/07-ad-vs-vna.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 VNA S21 vs AD3 reading, 4 dB apart at 5 MHz
x: Frequency Hz 1M..10M
y: Gain dB -25..5
lines:
  VNA S21 dB:
    - 1M -0.00
    - 2M -0.02
    - 3M -0.24
    - 4M -1.26
    - 5M -3.67
    - 6M -7.01
    - 7M -10.51
    - 8M -13.80
    - 9M -16.80
    - 10M -19.51
  AD3 reading dB:
    - 1M 0.01
    - 2M -0.37
    - 3M -1.98
    - 4M -4.73
    - 5M -7.76
    - 6M -10.60
    - 7M -13.15
    - 8M -15.41
    - 9M -17.42
    - 10M -19.24
notes:
  - mark 5M
```

</details>

- **The difference between the 2 lines (about 4 dB at 5 MHz) is not an instrument error but a difference in the quantity measured**. Correcting with S21/(1+S11) shrinks the difference to the input capacitance of CH2 (0.3 dB or less)
- If the difference after correction exceeds 1 dB, you forgot the AD3 correction (thru), forgot the Load, or the VNA calibration plane is off from J1 and J2
- Above 10 MHz is outside the range of the AD3; from there on follow it with the VNA alone (3-6, 6-1). Conversely, below 1 MHz is a band the AD3 measures more reliably; leave it to the AD book

## Verification with LTspice

`sim/07-ad-vs-vna.cir` solves the same low-pass under 3 conditions: a 50 Ω source and termination (the VNA S21); the input set by a voltage source with a 50 Ω output (the AD3 H);
and the latter with the 1 MΩ ∥ 24 pF of CH2 added. These are ideal models, not measurements.

<details><summary>Results table</summary>

| Frequency | Text (S21 / H / with 24 pF) | LTspice | Verdict |
| --- | --- | --- | --- |
| 1 MHz | −0.00 / −0.01 / +0.01 dB | −0.00 / −0.01 / +0.01 dB | Agrees |
| 3 MHz | −0.24 / −2.01 / −1.98 dB | −0.24 / −2.01 / −1.98 dB | Agrees |
| 5 MHz | −3.67 / −7.62 / −7.76 dB | −3.67 / −7.62 / −7.76 dB | Agrees |
| 7 MHz | −10.51 / −12.92 / −13.15 dB | −10.51 / −12.92 / −13.15 dB | Agrees |
| 10 MHz | −19.51 / −18.97 / −19.24 dB | −19.51 / −18.97 / −19.24 dB | Agrees |

</details>

The H column is also the same as the values derived in Python from S21/(1+S11) (−0.01, −2.01, −7.62, −12.92, −18.97 dB). The design values are C = 1 / (2π (π is pi) × 5 MHz × 50 Ω) = 637 pF and
L = 2 × 50 Ω / (2π × 5 MHz) = 3.18 µH (arithmetic).

## Sources

Original work. The functions (`Network`) are from the [scikit-rf Documentation](https://scikit-rf.readthedocs.io/en/latest/). The operation of the AD3 Network follows
Digilent's Using the Network Analyzer (a WaveForms guide; the site refuses automated fetching, so no URL is given).

See also: [Butterworth filter (Wikipedia)](https://en.wikipedia.org/wiki/Butterworth_filter), [Scattering parameters (Wikipedia)](https://en.wikipedia.org/wiki/Scattering_parameters)
