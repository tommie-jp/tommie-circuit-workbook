---
book: nanovna
chapter: 3
id: 3-6
title: The Frequency Limit of a Fixture — How Far to Trust It
tier: 50
source: 自作
board: PF
device: H4
ja: c3a38c0497e14f912cb9e3e4e7a0d2639a322f06
---

# 3-6 The Frequency Limit of a Fixture — How Far to Trust It

The thru fixture of 3-3 is ideally 0 Ω, but the real one keeps **an inductance as long as the wire
that joins the center conductors**. As the frequency rises, the reactance of this inductance can no longer be
ignored, and a limit comes where "the fixture makes the value of the DUT look shifted".
Estimate that limit, and check **how much it changes with the length of the wire** using a wire across the
full width of a 5×7 cm perfboard.

## Schematic

A thru fixture of the same shape as 3-3. The length of the wire joining the center conductors becomes the parasitic inductance
as it is.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/06-fixture-limit.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Thru fixture (same shape as 3-3)
parts:
  J1: sma 2,2 mirror
  J2: sma 8,2
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 8,2
  - J2.1 -- 8,2
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 2,1 center: CH0
  - text 8,1 center: CH1
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/06-fixture-limit.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Thru with GND run beside the signal wire
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
wires:
  - a10 -- x10
  - 09 -- y9 black
```

</details>

Fig. 2 is the thru on the same 5×7 cm perfboard as 3-3 (seen from the component side). The center conductors are
23 holes (5.8 cm) apart, the full width of the perfboard. GND joins the recessed arms (09–y9) right
beside the signal wire to keep the return path short.

- The longer the wire on row 10 from J1 to J2, the larger the parasitic inductance.
  Estimated with the empirical formula for a straight wire in 8-3, L (nH) ≈ 0.2 l {ln(2l/d) − 0.75} (l is the length in mm, d is the wire diameter 0.64 mm),
  the wire lengths and limits are as follows (rough guide). "About 7 nH per 1 cm of lead wire" in 4-7 is
  a rough guide for short pins; for a wire of several cm the empirical formula is closer to the real thing

| Wire | Length | Wire inductance | Frequency where S11 reaches −20 dB |
| --- | --- | --- | --- |
| The board of Fig. 2 (a10–x10, full width) | 23 holes (5.8 cm) | about 52 nH | about 31 MHz |
| 12 holes | 3.0 cm | about 23 nH | about 69 MHz |
| 6 holes | 1.5 cm | about 9.5 nH | about 170 MHz |
| 3 holes | 7.6 mm | about 3.7 nH | about 430 MHz |

- A wire across the full width of a 5×7 cm perfboard is long, and **passes the −20 dB rough guide at around 30 MHz**.
  This fixture can be trusted up to HF (30 MHz and below). The L of the empirical formula falls faster than the length, so
  shortening the wire raises the limit by more than the ratio of the lengths. Still, to measure up to 300 MHz
  the wire from the SMA to the point measured must be 3 holes (1 cm or less) (4 holes give about 290 MHz)
- This estimate counts only the signal wire. If the GND return path takes a detour, its
  inductance is added and the limit drops further. GND is run right beside the signal wire as in Fig. 2
  to keep the return path as long as the signal wire
- The model below is drawn with the 52 nH of the board of Fig. 2

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–100 MHz |
| Points | 101 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (just before plugging into the SMA of the fixture) |
| Display | Log Mag of S21, Log Mag of S11 |

A model of the 0 Ω thru with a parasitic inductance of 52 nH added in series.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/06-fixture-limit.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-100M 101
title: Fig. 3 Thru with 52 nH left — S11 is −20 dB at 31 MHz
dut:
  - series R 0 esl 52.1n
traces:
  - S21 logmag 10dB
  - S11 logmag
markers:
  - 10M
  - 30.7M
  - 100M
notes:
  - text 50M -60dB: S11 past −20 dB is the rough limit
```

</details>

## Values to check

| Frequency | S21 (calculated value) | S11 (calculated value) |
| --- | --- | --- |
| 10 MHz | 0.00 dB | −29.70 dB |
| 30.7 MHz | −0.04 dB | −20.00 dB |
| 100 MHz | −0.44 dB | −10.14 dB |

- **S21 hardly moves.** The reactance of 52 nH is 10 Ω at 31 MHz and only about
  33 Ω even at 100 MHz, so the amount passing through falls by only −0.4 dB. That S21 in Fig. 3 does not leave
  the 0 dB at the top is intended: it is a trace to watch not moving
- **S11 is much more sensitive.** At 10 MHz it is −30 dB (small enough), but
  it worsens to −20 dB at 31 MHz and to −10 dB at 100 MHz. **The frequency where S11 starts to worsen past −20 dB (VSWR about 1.22)
  is the rough guide for how far this fixture can be trusted**
- When measuring 100 Ω or large-value parts in 3-1 and 3-2 too, above the limit
  of the fixture itself **the value of the part and the parasitics of the fixture can no longer be told apart**.
  For the perfboards of 3-1 and 3-2 too, the shorter the wire from the SMA to the part, the higher the limit

**After building a fixture, first measure it without a DUT (this thru) and learn the limit of your own
fixture.** The shorter the wire, the smaller the parasitic inductance, and the higher the limit
frequency (shortening 23 holes to 12 holes makes L go from 52 nH to 23 nH, less than half, and
the −20 dB rough guide extends about 2.2 times, to 69 MHz).

## Verification with LTspice

In `sim/06-fixture-limit.cir`, the `dut:` model of the figure was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives a coil is fixed at 1 µΩ). This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| 52.1 nH, S21 / S11 at 10 MHz | 0.00 dB / −29.70 dB | 0.00 dB / −29.70 dB | Agrees |
| 52.1 nH, S21 / S11 at 30.7 MHz | −0.04 dB / −20.00 dB | −0.04 dB / −20.00 dB | Agrees |
| 52.1 nH, S21 / S11 at 100 MHz | −0.44 dB / −10.14 dB | −0.44 dB / −10.14 dB | Agrees |
| Frequency where S11 reaches −20 dB with 23 nH | about 69 MHz | −20.04 dB at 69.2 MHz | Agrees |
| 9.5 nH | about 170 MHz | −20.04 dB at 167.6 MHz (−20.0 dB at 168 MHz) | Agrees |
| 3.7 nH | about 430 MHz | −20.05 dB at 430 MHz | Agrees |

</details>

## Sources

Original work.

See also: [Characteristic impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/特性インピーダンス), [Impedance matching (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インピーダンス整合)
