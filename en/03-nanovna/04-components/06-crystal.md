---
book: nanovna
chapter: 4
id: 4-6
title: Crystal — fs / fp / Q / Equivalent Circuit
tier: 50
source: 自作
board: PF
device: H4
ja: a20ed926625dc4f895984ac2d3f3c12ef5307b1a
---

# 4-6 Crystal — fs / fp / Q / Equivalent Circuit

A crystal resonator's mechanical resonance can be represented by an electrical equivalent circuit (a series C, L and R, with the electrode capacitance Cp
in parallel). At the series resonance (fs) the signal passes well, and at the
parallel resonance (fp) just above it, on the contrary, almost nothing passes. A 10 MHz crystal is plugged into the series fixture of 3-1 to
read these two frequencies.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/06-crystal.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A crystal in the series fixture
parts:
  J1: sma 2,2 mirror CH0
  X1: crystal 4,2 6,2 10M
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/06-crystal.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 A crystal (HC-49) in the series fixture on perfboard
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  X1: crystal/hc49 f10 i10 10M
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

As typical values for the equivalent circuit of a 10 MHz HC-49 crystal, take the motional capacitance
Cm ≈ 12 fF, the motional resistance Rm ≈ 25 Ω, the electrode capacitance Co ≈ 4 pF and the
motional inductance Lm ≈ 21.1 mH. With this combination,
fs = 1 / (2π√(Lm·Cm)) (π is pi) works out to 10.002 MHz (the departure from the name
"10 MHz crystal" is within the manufacturing tolerance that real parts commonly have).
Q = (1/Rm)√(Lm/Cm) ≈ 53,000 — just the value you expect from the crystal's well-known high Q.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 9.99 MHz–10.03 MHz (very close to fs) |
| Points | 401 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | Log Mag and phase of S21. Pass through to CH1 (no short) |

The screen you should see (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/06-crystal.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 9.99M-10.03M 401
title: Fig. 3 S21 of a 10 MHz crystal — fs (passes), fp (blocks)
dut:
  - series C 12f esl 21.1m esr 25 cp 4p
traces:
  - S21 logmag
  - S21 phase
markers:
  - 10.00203M
  - 10.01702M
notes:
  - band 10.00203M 10.01702M: 15 kHz between fs and fp
```

</details>

## Values to check

Calculated values. fp = fs·√(1 + Cm/Co).

| Frequency | S21 | Meaning |
| --- | --- | --- |
| fs ≈ 10.002 MHz | −1.9 dB | series resonance. Z falls to Rm (25 Ω), and the signal passes well |
| fp ≈ 10.017 MHz | around −76 dB | parallel resonance. Z becomes very large, and almost nothing passes |

The difference between fs and fp is about 15 kHz (0.15% of 10 MHz). This difference is set by the ratio Cm/Co, and
making Co larger (adding a capacitor in parallel with the crystal) brings fp closer to fs —
the principle of "pullability", used to fine-tune the frequency in an oscillator circuit.

What this shows:

- **There are only 15 kHz between fs and fp**. If you greedily take a wide sweep range,
  these two resonances are squashed together. Crystal experiments need a narrow sweep. With the Q of the crystal alone,
  the width of the resonance would be fs / Q ≈ 190 Hz, but in the series fixture the 50 Ω on each side adds to Rm and the Q falls to
  about 11,000, so the peak at fs is about 940 Hz wide. That is still an order of magnitude narrower than 15 kHz, and only just thin enough for the
  sweep points of this figure (401 points, about 100 Hz apart) to show the shape of the peak
- The Z at fs (= Rm = 25 Ω) is the equivalent series resistance of the crystal. The smaller it is, the more easily an oscillator circuit
  starts
- A Q ≈ 53,000 is orders of magnitude higher than the coil of 4-4 (Q of tens to hundreds). **This is exactly why crystals are
  used as frequency references**

## Verification with LTspice

In `sim/06-crystal.cir`, the `dut:` model of the figure was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 10.002 MHz | S21 / S21 phase | −1.94 dB / 0.43° | −1.94 dB / 0.4° | Agrees |
| Fig. 3 | 10.017 MHz | S21 / S21 phase | −75.99 dB / −2.53° | −75.99 dB / −2.5° | Agrees |

</details>

Both points agree with the figure readings.

## Sources

Original work.

See also: [Crystal oscillator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/水晶振動子), [Abracon ABL series (HC-49 crystal) datasheet](https://www.abracon.com/Resonators/ABL.pdf)
