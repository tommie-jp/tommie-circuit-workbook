---
book: nanovna
chapter: 4
id: 4-4
title: SRF and Q of a Coil
tier: 50
source: 自作
board: PF
device: H4
ja: 34f5116ed059598e56637f9ecdc304cadb53960b
---

# 4-4 SRF and Q of a Coil

A coil also has a small capacitance (Cp) between its turns, so like a capacitor it has a
self-resonant frequency (SRF) — but this time it turns **capacitive** above the SRF
(the opposite of a capacitor). Along with this, **Q = X / R**, which expresses how good a coil is, is also read
at each frequency. A small 10 µH coil is plugged into the series fixture of 3-1.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/04-inductor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A coil in the series fixture
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 6,2 10u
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

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/04-inductor.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 A small coil in the series fixture on perfboard
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  L1: inductor/axial f10 i10 10u
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

For the small axial coil (10 µH), the winding resistance (ESR) is estimated at ≈ 1.2 Ω and the capacitance between turns (Cp) at ≈ 2 pF.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | around the SRF, 35.4 MHz–35.8 MHz (Fig. 3); below the SRF, 100 kHz–25 MHz (Fig. 4) |
| Points | 401 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | R and X (Ω) of S11. End in a short to make it a one-port Z measurement |

The screen you should see (ideal model). First look only around the SRF. The resonance of this model is very sharp
(a width of a few tens of kHz), and if you sweep 100 kHz–40 MHz the peak of R becomes a single needle and its shape cannot be seen.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/04-inductor-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 35.4M-35.8M 401
title: Fig. 3 10 µH coil — X changes sign at the 35.6 MHz SRF
dut:
  - series L 10u esr 1.2 cp 2p
  - short
traces:
  - S11 r
  - S11 x
notes:
  - mark 35.6M 0Ω
  - text 35.79M 1000000Ω: X goes from + to − at the 35.6 MHz SRF
```

</details>

Sweep again below the SRF (100 kHz–25 MHz) and the 3 points of the table can be read.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/04-inductor-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100k-25M 401
title: Fig. 4 Below the SRF — X reaches 1.84 kΩ at 20 MHz
dut:
  - series L 10u esr 1.2 cp 2p
  - short
traces:
  - S11 x
markers:
  - 1M
  - 10M
  - 20M
notes:
  - text 1M 3500Ω: R at marks 1–3 is 1.2 / 1.4 / 2.6 Ω (on 0 here)
  - text 1M 3000Ω: Q (X / R) is about 52 / 480 / 716
```

</details>

## Values to check

Calculated values. Q = X / R, SRF ≈ 1 / (2π√(L·Cp)) (π is pi) (the parallel resonance due to Cp).

| Frequency | X | R | Q = X/R |
| --- | --- | --- | --- |
| 1 MHz | 62.9 Ω | 1.2 Ω | about 52 |
| 10 MHz | 682 Ω | 1.4 Ω | about 480 (see the caution below) |
| 20 MHz | 1837 Ω | 2.6 Ω | about 716 (see the caution below) |

SRF ≈ 1 / (2π√(10 µH × 2 pF)) ≈ 35.6 MHz. Because this model has small losses, the resonance is
very sharp: very near the SRF, moving the frequency only slightly makes |Z| jump to the
megohm range before it changes sign (so sharp that the reading swings widely depending on
where the sweep points fall). A real coil does not get this sharp —
see the caution below.

What this shows:

- **A Q ≈ 50 at 1 MHz is a realistic value for a small coil of this size.** X (= ωL (ω is omega))
  rises plainly in proportion to frequency
- **In this model (which takes the ESR as constant regardless of frequency), Q keeps
  rising without limit toward high frequencies.** In a real coil, as frequency rises, the skin effect and the core losses
  increase the effective resistance itself, so Q peaks somewhere and then falls, and the peak near the
  SRF does not get this sharp either. Where the measurement starts to depart from the ideal line of this fixture, that is
  where the skin effect and core losses begin to take effect
- The sign of X changes at the SRF (the parallel resonance due to Cp), and above it the coil behaves
  like a capacitor. **Keep the frequency you use well below the SRF**

## Verification with LTspice

In `sim/04-inductor.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 4 | 1 MHz | X | 62.9 Ω | 62.9 Ω | Agrees |
| Fig. 4 | 10 MHz | X | 682.2 Ω | 682.2 Ω | Agrees |
| Fig. 4 | 20 MHz | X | 1.84 kΩ | 1.84 kΩ | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work.

See also: [Inductor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インダクタ), [Parasitic capacitance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/寄生容量)
