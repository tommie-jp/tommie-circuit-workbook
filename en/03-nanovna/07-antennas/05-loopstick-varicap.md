---
book: nanovna
chapter: 7
id: 7-5
title: Bar antenna + variable capacitor (medium wave)
tier: 50
source: 自作
board: PF
device: H4
ja: f4c7c06e548e43c3d1c8d8f3e15b1f9913bc7862
---

# 7-5 Bar antenna + variable capacitor (medium wave)

Build a tuned circuit for the medium-wave broadcast band from the coil of a ferrite bar antenna (loopstick) and a variable
capacitor, and check with S11 on the NanoVNA how the resonant frequency moves when you turn the variable capacitor.

**Limit of the fence**: the `dut:` of the fence used here has no special symbol for a
variable capacitor, so the only way is to change the value of `capacitor` and rebuild the model.
The schematic is drawn with the variable capacitor of the circuit fence (`capacitor-var`).

## Equations checked in this experiment

The tuned frequency is **f₀ = 1 / (2π√(LC))**. With the loopstick inductance
L = 330 µH (effective value) and the variable capacitor C = 20–260 pF (assuming one section of a two-gang variable capacitor),

| C | f₀ (calculated value) |
| --- | --- |
| 20 pF (minimum) | 1959 kHz |
| 100 pF | 876 kHz |
| 260 pF (maximum) | 543 kHz |

This covers most of the medium-wave broadcast band (531–1602 kHz).

**How to make the feed**: make a **tap** (or a thin
link winding) a few turns from the start of the coil winding, and connect the coax directly to it. At the tap position the apparent impedance
drops; adjust it so that it comes close to 50 Ω at resonance (here the effective resistance after the transformation is
assumed to be 20 Ω). If you connect directly to the end of the coil, the apparent impedance is too high
(several kΩ), almost everything stays reflected, and no change is visible.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/05-loopstick-varicap.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Feed point of a tapped loopstick (equivalent circuit)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 20
  L1: inductor 6,2 8,2 330u
  C1: capacitor-var 8,2 10,2 l=$\mathrm{VC}_1$
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

- R1 = 20 Ω is **not a real resistor** but the apparent impedance lowered by the tap
  (its value at resonance). The only parts actually soldered on the board are L1 (the coil) and C1 (the variable capacitor)
- The label VC1 of C1 marks a variable capacitor. In the symbol a diagonal arrow passes through the plates; the arrow means "turn it to change the capacitance".
  The figure gives no capacitance; the target value (100 pF) is in the table below

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/perfboard/05-loopstick-varicap.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (coil and variable capacitor)
parts:
  J1: sma/female-edge a10 09
  L1: inductor c10 j10 330u
  C1: capacitor k10 k8 100p
wires:
  - a10 -- c10
  - j10 -- k10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- k7 black
  - k7 -- k8 black
```

</details>

- L1 is the loopstick coil (330 µH). The real one is wire wound on a ferrite rod, but
  here it is shown with the symbol of an axial inductor. The symbol has two terminals, so the wire from J1 (c10)
  goes to the **tap** on the real coil (see "How to make the feed" above). R1 (20 Ω) in Fig. 1 is
  the apparent resistance lowered by this tap, so it does not appear on the board
- C1 is the variable capacitor. The real one is a variable capacitor with two terminals; turn the knob to change
  the capacitance

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 800 kHz–960 kHz (variable capacitor in the middle, around the 876 kHz resonance of 100 pF; the dip is narrow, so the span is narrowed to 160 kHz) |
| Points | 201 |
| Calibration | SOLT |
| Display | S11 SWR, S11 X (reactance) |

The **screen you should see** with C = 100 pF (roughly the middle of the variable range).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/05-loopstick-varicap.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 800k-960k 201
title: Fig. 3 VC 100 pF — SWR down to 2.50, X crosses 0 at 876 kHz
dut:
  - series R 20
  - series L 330u
  - series C 100p
  - short
traces:
  - S11 swr
  - S11 x
markers:
  - 850k
  - 876k
  - 900k
```

</details>

- At resonance (876 kHz) the SWR is at its minimum of 2.50 (the ratio of the tap's apparent resistance of 20 Ω to 50 Ω).
  It does not reach a perfect 1.00, but a deep dip forms only at the resonance
- Only 30 kHz away from resonance, the SWR worsens to 18–19 — **very narrow**
  (the Q is high; the other side of this is a strong ability to pick out one broadcast station from another)

## Values to check

Calculated values. The resonant frequency when C is changed by turning the variable capacitor (R = 20 Ω and L = 330 µH are fixed).

| C | f₀ (calculated value) | Rough guide to stations received |
| --- | --- | --- |
| 20 pF | 1959 kHz | above the top of medium wave (outside the domestic AM range) |
| 60 pF | 1131 kHz | upper part of medium wave |
| 150 pF | 715 kHz | lower part of medium wave |
| 260 pF | 543 kHz | near the bottom of medium wave |

- Turning the variable capacitor moves the tuned frequency. **The more capacitance, the lower the frequency**
  (f₀ ∝ 1/√C). Raising C 13 times, from 20 pF to 260 pF, makes √C about 3.6 times larger and f₀ about 1/3.6
- How well the real tap works (whether the apparent resistance is really close to 20 Ω) can be checked by changing the tap position
  and measuring the minimum SWR. The closer the tap is to the grounded end of the coil, the lower the resistance
  and the closer the minimum SWR comes to 1, but the coil is loaded, the Q drops, and
  the dip becomes shallower and wider (a trade-off)

## Verification with LTspice

`sim/05-loopstick-varicap.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 850 kHz | SWR / X | 14.93 / −110.0 Ω | 14.93 / −110.0 Ω | Agrees |
| Fig. 3 | 876 kHz | SWR / X | 2.50 / −0.5 Ω | 2.50 / −0.494 Ω | Agrees |
| Fig. 3 | 900 kHz | SWR / X | 12.37 / 97.7 Ω | 12.37 / 97.7 Ω | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work. The medium-wave broadcast band (531–1602 kHz) and the rough guide to the effective inductance of a loopstick are
from general radio-building references.

See also: [Loop antenna (Wikipedia)](https://en.wikipedia.org/wiki/Loop_antenna), [Varicap (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バリキャップ), [Medium-wave broadcasting (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/中波放送)
