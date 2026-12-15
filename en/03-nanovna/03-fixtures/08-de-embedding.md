---
book: nanovna
chapter: 3
id: 3-8
title: De-embedding — Subtracting the S2P of the Fixture
tier: 100
source: 自作
board: PF
device: H4
ja: 72115207e1d47c7356876115f29aca5cdaf355ce
---

# 3-8 De-embedding — Subtracting the S2P of the Fixture

Port extension (3-7) removes **only the delay** of the fixture's wire. The inductance of the wire and the capacitance at the base of the SMA
remain. **De-embedding** is a method that measures the S-parameters (`.s2p`) of the fixture itself beforehand and
**subtracts the fixture's share by matrix calculation** from the value measured with the part plugged in. Measure 10 Ω
with the series fixture of 3-1, and remove by calculation the X that the fixture's wire added.

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (vna figures instead).

## The idea

With a part plugged into the fixture of 3-1, seen from CH0 it is a cascade of "left half A of the fixture → part → right half B of the fixture".
If the S-parameters of A and B are known, A and B can be taken off the measured value.

A and B cannot be measured alone (one side ends on the perfboard). So **a perfboard with a wire
in place of the part (2x-Thru)** is built and measured, and split in two in the middle to give A and B.
The splitting calculation follows a procedure set in IEEE 370, and scikit-rf has it.

The fixture of 3-1 is not symmetric. The wire from the SMA to the part has 5 holes on the left and 15 holes on the right.
Split in the middle, the way A and B are taken differs from the real fixture. Even so, for the series measurement of this chapter
the answer is not thrown off. The reason is calculated and shown after "Values to check".

## Schematic

The equivalent circuit with 10 Ω plugged into the fixture. C is the capacitance at the base of the SMA, L is the inductance of the wire from the SMA to the part
(the values are estimates). L3 is the pins of the part (3 holes, f10–i10).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/08-de-embedding.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Equivalent circuit of 10 Ω measured with the fixture
parts:
  J1: sma 1,2 mirror CH0
  C1: capacitor 3,2 3,4 1p
  L1: inductor 4,2 5,2 11.3n
  R1: resistor 7,2 8,2 10
  L3: inductor 9,2 10,2 6.8n
  L2: inductor 12,2 13,2 34.0n
  C2: capacitor 14,2 14,4 1p
  J2: sma 16,2 CH1
  G1: ground 1,3
  G2: ground 3,4
  G3: ground 14,4
  G4: ground 16,3
wires:
  - J1.1 -- 3,2 -- 4,2
  - 5,2 -- 7,2
  - 8,2 -- 9,2
  - 10,2 -- 12,2
  - 13,2 -- 14,2 -- J2.1
  - J1.2 -- 1,3
  - J2.2 -- 16,3
notes:
  - box 2,1.5 5.5,4.7 blue
  - box 11.5,1.5 15,4.7 blue
  - text 4,1 blue center: Fixture A
  - text 13,1 blue center: Fixture B
```

</details>

- The blue frames A and B are the fixture to be subtracted. Only R1 in the middle is the part
- The smaller the resistor, the more the L of the fixture matters (against 10 Ω, 52 nH at 300 MHz is +j98 Ω).
  The effect of the fixture shows more clearly than with the 100 Ω of 3-1, so 10 Ω is measured here
- The L of the model is an estimate by the empirical formula for a straight wire in 8-3, L (nH) ≈ 0.2 l {ln(2l/d) − 0.75}
  (l in mm, d = 0.64 mm). The hole pitch is 2.54 mm. L1, L3 and L2 are a wire of 23 holes (5.84 cm) in a straight line,
  52.1 nH in all. The empirical formula is not proportional to length, so applying it per section and adding
  gives a smaller 7.4 + 3.7 + 30.7 = 41.8 nH (the difference is the mutual inductance between sections carrying current in the same direction).
  So the total of 52.1 nH is divided by length:
  the left L1 is 5 holes (1.27 cm) at 11.3 nH, the right L2 is 15 holes (3.81 cm) at 34.0 nH,
  and the pins L3 are 3 holes (7.62 mm) at 6.8 nH. C is 1 pF at the base of the SMA, taken as the same on both sides regardless of the wire length.
  You need not know the real values — de-embedding uses **the measured 2x-Thru itself**

## Wiring diagram

The 2x-Thru is the same 5×7 cm perfboard as 3-1, with a wire run through the 23 holes a10–x10 in place of the part.
The perfboard is not cut. The 3 holes f10–i10 that the pins of the part go through are also wire. This way, what remains after subtracting
is the difference between "the part" and "a wire of the same length", and the pin L3 cancels with the wire's share.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/08-de-embedding.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 The 2x-Thru perfboard
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
wires:
  - a10 -- x10
  - 09 -- y9 black
```

</details>

- Match the wire thickness and the GND routing to 3-1 too. **If the 2x-Thru and the fixture are built differently,
  the difference stays in the value of the part**
- The fixture the part is plugged into is Fig. 2 of 3-1 as it is

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 3 MHz–300 MHz |
| Points | 100 (3 MHz spacing. Making the start equal to the spacing lets the IEEE 370 calculation extend cleanly to 0 Hz. On the DiSlord firmware, enter 100 at SWEEP POINTS → SET POINTS) |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (just before plugging into the SMA of the fixture) |
| Display | Smith chart and X of S11 (CH1 ends in the 50 Ω of the NanoVNA) |
| Saving | Save the 2x-Thru and the fixture with 10 Ω plugged in to `.s2p` with the same sweep (2-4, 2-5) |

**1. 2x-Thru** — the screen you should see. The inductance of the wire moves the Smith point up from the center.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/08-de-embedding-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 3M-300M 100
title: Fig. 3 2x-Thru — the fixture alone adds +j105.4 Ω at 300 MHz
dut:
  - shunt C 1p
  - series L 52.1n
  - shunt C 1p
traces:
  - S11 smith
  - S11 x
markers:
  - 100M
  - 300M
```

</details>

**2. 10 Ω in the fixture of 3-1** — the value measured with the fixture.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/08-de-embedding-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 3M-300M 100
title: Fig. 4 10 Ω with the fixture, 86.2 Ω + j101.8 Ω at 300 MHz
dut:
  - shunt C 1p
  - series L 11.3n
  - series R 10
  - series L 6.8n
  - series L 34.0n
  - shunt C 1p
traces:
  - S11 smith
  - S11 x
markers:
  - 100M
  - 300M
```

</details>

**3. After de-embedding** — subtracting the fixture leaves the part alone (a single point at 50 Ω + 10 Ω = 60 Ω).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/08-de-embedding-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 3M-300M 100
title: Fig. 5 Fixture subtracted, one point at 60 Ω (X 0)
dut: series R 10
traces:
  - S11 smith
  - S11 x
markers:
  - 100M
  - 300M
```

</details>

## Calculation (scikit-rf)

Subtract the fixture from the two saved files with scikit-rf in Python (reading Touchstone in Python is
covered in 10-2).

```python
import skrf as rf
from skrf.calibration import IEEEP370_SE_NZC_2xThru

thru = rf.Network("2xthru.s2p")          # the board of Fig. 2
meas = rf.Network("fixture-10ohm.s2p")   # 10 Ω in the fixture of 3-1

dm = IEEEP370_SE_NZC_2xThru(dummy_2xthru=thru, name="2xthru")
dut = dm.deembed(meas)                   # inverse of A × measured value × inverse of B
dut.write_touchstone("dut-10ohm")        # makes dut-10ohm.s2p
```

- Put the written `dut-10ohm.s2p` beside this file and add `data: dut-10ohm.s2p` to Fig. 5,
  and the measurement after subtracting overlays as a solid line
- When splitting the 2x-Thru, it is assumed that **the left and right halves are built the same** (symmetric). The fixture of 3-1 is
  not symmetric, but for a series part this assumption causes no trouble (next section)

## Values to check

Calculated values (from the models). The CH1 side ends in the 50 Ω of the NanoVNA, so the Smith chart of S11
reads "part + 50 Ω" (60 Ω for 10 Ω).

| Frequency | 2x-Thru (Fig. 3) | 10 Ω with the fixture (Fig. 4) | After subtracting (Fig. 5) |
| --- | --- | --- | --- |
| 100 MHz | 51.9 Ω + j30.1 Ω | 62.3 Ω + j29.4 Ω | 60.0 Ω + j0.0 Ω |
| 300 MHz | 72.1 Ω + j105.4 Ω | 86.2 Ω + j101.8 Ω | 60.0 Ω + j0.0 Ω |

- **At 300 MHz as much as +101.8 Ω of X is added.** An X more than 10 times the value of the part (10 Ω) is added by the
  fixture. R is also off by 26.2 Ω because of C and L (seen in S21, −0.83 dB becomes
  −3.04 dB)
- After subtracting, it returns to the single point of 60 Ω up to 300 MHz. In a measurement, the difference in construction between the 2x-Thru and the fixture
  and the movement of the cables (3-9) remain, and the points scatter a little around the single point
- The difference from port extension (3-7): **not only the delay but also the effect of L and C (the shift in magnitude) can be subtracted**.
  In exchange, it takes the work of building one more perfboard for the 2x-Thru and calculating on a PC

## Splitting a fixture that is not symmetric

The 2x-Thru is C 1 pF, L 52.1 nH, C 1 pF. Split in the middle, A becomes "C 1 pF + L 26.05 nH" and
B becomes "L 26.05 nH + C 1 pF". The real A is the 11.3 nH of L1 and the real B is the 40.8 nH of L3 and L2,
so A is taken 14.75 nH too large and B 14.75 nH too small.

Even so, the answer after subtracting returns exactly to 10 Ω. What sits between A and B is **only a series
part**, so a series L adds up to the same whether it is placed on the left or the right.
The total subtracted is 26.05 + 26.05 = 52.1 nH, equal to L1 + L3 + L2 = 52.1 nH.
Calculated with ABCD matrices, the series impedance after subtracting at 300 MHz is 10.0 Ω + j0.0 Ω.

A deviation remains in the following 2 cases.

- **When the wire of the 2x-Thru differs in length from the fixture.** If the perfboard is cut to remove the pins' share (3 holes)
  and the 2x-Thru is made 20 holes (43.9 nH by the empirical formula), the 8.2 nH difference from the 52.1 nH of the fixture
  stays unsubtracted. This is larger than the 3.7 nH of the 3 pin holes counted alone. At 300 MHz it becomes
  60.0 Ω + j15.5 Ω, and X is off by +16 Ω. This is why the 2x-Thru is built with the same 23 holes as the fixture
- **When there is a part between A and B that is not in series** (a parallel C, a π (pi) filter and so on).
  The L assigned to the wrong side becomes a shift in the value as it is. In that case rebuild the fixture
  symmetric, or measure the left arm and the right arm with separate 2x-Thrus (5 holes + 5 holes, 15 holes + 15 holes).
  15 holes + 15 holes is 30 holes, which does not fit on a 5×7 cm perfboard (23 holes from end to end)

In this chapter, the 23-hole 2x-Thru is chosen: it can be built without cutting the perfboard, and gives no error for a series part.

## Verification with LTspice

In `sim/08-de-embedding.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives a coil is fixed at 1 µΩ). This is a comparison between ideal models, not a measurement.

CH1 was terminated in 50 Ω.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (2x-Thru) | 100 MHz | R + jX | 51.9 Ω + j30.1 Ω | 51.91 Ω + j30.13 Ω | Agrees |
| Fig. 3 | 300 MHz | R + jX | 72.1 Ω + j105.4 Ω | 72.12 Ω + j105.38 Ω | Agrees |
| Fig. 4 (10 Ω with the fixture) | 100 MHz | R + jX | 62.3 Ω + j29.4 Ω | 62.28 Ω + j29.40 Ω | Agrees |
| Fig. 4 | 300 MHz | R + jX | 86.2 Ω + j101.8 Ω | 86.18 Ω + j101.81 Ω | Agrees |
| Fig. 4 | 300 MHz | S21 | −3.04 dB | −3.04 dB | Agrees |
| Fig. 5 (after subtracting) | 100 MHz, 300 MHz | R + jX | 60.0 Ω + j0.0 Ω | 60.00 Ω + j0.00 Ω | Agrees |
| Fig. 5 | same | S21 | −0.83 dB | −0.83 dB | Agrees |

</details>

The subtraction was checked by arithmetic. Taking off A = C 1 pF + L 26.05 nH and B = L 26.05 nH + C 1 pF leaves a series L of (11.3 + 6.8 + 34.0) − 52.1 = 0 nH, and only 10 Ω remains.
With the 2x-Thru at 20 holes (43.9 nH), the remaining 52.1 − 43.9 = 8.2 nH is 2π × 300 MHz × 8.2 nH = +j15.5 Ω at 300 MHz, which agrees with "+j15.5 Ω" in the text.

## Sources

Original work. The de-embedding procedure is from IEEE Std 370-2020 (the standard for the S-parameters of electrical test fixtures),
and the calculation is from the implementation in [scikit-rf](https://scikit-rf.readthedocs.io/en/latest/) (`skrf.calibration.IEEEP370_SE_NZC_2xThru`).
