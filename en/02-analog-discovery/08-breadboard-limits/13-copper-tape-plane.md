---
book: analog-discovery
chapter: 8
id: 8-13
title: The effect of a GND plane (copper tape) on perfboard
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: PF
ja: f2732ee6e45aa52a816357fc474e4fd48398ecc1
---

# 8-13 The effect of a GND plane (copper tape) on perfboard

8-3 measured the inductance of one jumper. What matters in a real circuit is the **inductance of the ring (loop)** formed by the signal wire and
the GND wire its current returns through. The larger the area of the ring, the larger the inductance.
Stick copper tape on the solder side of a perfboard to make a GND plane, and the return current flows in the tape right under the signal wire,
so the area of the ring shrinks to the thickness of the board (1.6 mm).

For the same 46 mm signal wire, this exercise compares the ring inductance with (A) the return wire run 10 mm away and (B) the return left to the copper tape plane,
using the same reference resistor method as 8-3. The frequency is 10 MHz, so it is built on perfboard rather than
on a breadboard (the capacitance of the breadboard columns and the rails would matter more than the ring to be measured).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/13-copper-tape-plane.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reference Rref and the signal-return ring Lloop
parts:
  W1: sine 2,3 2,7 l=$\mathrm{W1}$
  M1: voltmeter 4,1.5 7,1.5 l=$\mathrm{CH1}$
  Rref: resistor 4,3 7,3 2.7 l=$\mathrm{R_{ref}}$
  Lloop: inductor 9,3 9,7 63.2n l=$\mathrm{L_{loop}}$
  M2: voltmeter 11,3 11,7 l=$\mathrm{CH2}$
  G1: ground 9,7
wires:
  - 2,3 -- 4,3
  - 4,3 -- 4,1.5
  - 7,1.5 -- 7,3
  - 7,3 -- 9,3
  - 9,3 -- 11,3
  - 2,7 -- 9,7
  - 9,7 -- 11,7
style:
  pitch: 1.2
```

</details>

- L<sub>loop</sub> is not a part but the inductance of the ring formed by the signal wire and the return path (equivalent circuit). The value in the figure is the estimate for the return wire (A)
- CH1 is across R<sub>ref</sub> (the current) and CH2 across the ring. As in 8-3, L comes from the ratio CH2 / CH1 and R<sub>ref</sub>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/perfboard/13-copper-tape-plane.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2 White signal, black return (A), blue tape (B)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  IN: c10
  GND: f6
parts:
  Rref: resistor c10 f10 2.7
wires:
  - f10 -- x10 white
  - x10 -- x6 black
  - x6 -- f6 black
notes:
  - box f4 x12 blue
  - text m13 blue bold: B copper tape (on solder side)
  - mark c10 yellow
  - mark f10 yellow
  - mark f6 yellow
  - text b10 red large bold left: W1 1+
  - text f12 red large bold center: 1- 2+
  - text f5 red large bold center: 2- GND
  - parts
style:
  back: on
```

</details>

- The white signal wire runs 18 holes (45.7 mm) from f10 to x10. In A, the black return wire comes back x10 → x6 → f6 (4 rows, 10.16 mm, away from the signal wire)
- In B, remove the black wire and stick copper tape on the solder side over f4 to x12 (the blue box; the text is at m13). Solder the pads of the x10 and f6 holes to the tape so the return current flows in the tape.
  Cut small openings in the tape around the holes (rough guide 1.5 mm) so that it does not touch other pads
- The yellow circles are where the AD3 clips on. W1 and 1+ at c10, 1− and 2+ at f10, 2− and GND at f6

## Instrument settings

The instruments are the Analog Discovery 3 Wavegen and Scope (as in 8-3, with the BNC adapter).

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **10 MHz**, **Amplitude 30 mV** (keeps the current below 10 mA) |
| Scope | CH1 = across R<sub>ref</sub>, CH2 = across the ring. Range 10 mV/div for both, Average 16 |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |
| Procedure | Measure A (return wire) → remove the black wire, stick on the copper tape and measure B |

10 MHz is above the bandwidth of the AD3 2×15 header used directly (9 MHz @ −3 dB), so fit the BNC adapter (Scope 30+ MHz, Wavegen 12 MHz @ −3 dB).
The ratio of CH1 and CH2 is read, so the effect of the bandwidth is small (rough guide). From the values read, L = (V<sub>CH2</sub> / V<sub>CH1</sub>) × R<sub>ref</sub> / (2πf) (π (pi)).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/13-copper-tape-plane.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 A at 10 MHz, CH2 (ring) above CH1, 90° ahead
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 16.9mV, range: 10mV/div}
ch2: {wave: sine 10MHz 24.8mV phase 90deg, range: 10mV/div}
measure: [vpp, freq, phase]
```

</details>

With B (copper tape), CH1 rises to 26.5 mV and CH2 falls to 14.0 mV. The sign to look for is that the two swap which is larger.

## Parts

| Part | Value / type | Note |
| --- | --- | --- |
| R<sub>ref</sub> | 2.7 Ω (ohm), 1/4 W | Reference resistor. Chosen to be of the same order as the ring reactance (1.4–4 Ω). 0.13 mW at 9.8 mA (amplitude) |
| Signal wire, return wire | 0.64 mm solid wire (tinned wire) | Stretch along the board |
| Copper tape | Copper foil tape with conductive adhesive, two strips about 25 mm wide | Only for B. Stick over the area f4 to x12 |
| Perfboard | 5×7 cm used sideways (7x5cm), 1.6 mm FR-4 | The standard board |
| Power supply | Not used | The current comes from W1 |

## Values to check

Calculated values. Wire radius r = 0.32 mm, length l = 45.7 mm. A is treated as two parallel wires (spacing d = 10.16 mm):
L ≈ 0.4 × l × ln(d / r) nH (l in mm) = 63.2 nH. B is treated as a wire over a plane (height to the plane h = 1.6 + 0.32 = 1.92 mm):
L ≈ 0.2 × l × ln(2h / r) nH = 22.7 nH (both are **assumed** approximations; the short sides at the ends of the ring and the openings in the tape are ignored).

| Condition | L<sub>loop</sub> | X<sub>L</sub> (10 MHz) | Current | CH1 (R<sub>ref</sub>) | CH2 (ring) |
| --- | --- | --- | --- | --- | --- |
| A return wire (10 mm away) | 63.2 nH | 3.97 Ω | 6.25 mA | 16.9 mV | **24.8 mV** |
| B copper tape plane | 22.7 nH | 1.43 Ω | 9.82 mA | 26.5 mV | **14.0 mV** |

- **The GND plane cuts the ring inductance to about 1/2.8** (63.2 → 22.7 nH). Over a plane the return current gathers right under the signal wire,
  so the area of the ring becomes only the 1.9 mm between the wire and the plane
- Even with a plane it does not become 0. L depends on the logarithm of the height h, so halving h reduces L by only about 20 %.
  What works is "bringing the return path close to the signal wire": just running the return wire alongside the signal wire as a pair (making d small) works in the same direction
- The loop of 8-10, the antenna of 8-11 and the rail ripple of 8-12 all came in through ring area and wire inductance.
  A GND plane makes all of them smaller at once

## Verification with LTspice

`sim/13-copper-tape-plane.cir` runs an AC analysis at 10 MHz of W1 30 mV → R<sub>ref</sub> 2.7 Ω → L<sub>loop</sub> (63.2 nH / 22.7 nH, the assumptions in the text).

<details><summary>Results table</summary>

| Condition | Value in the text (current, CH1, CH2) | LTspice | Result |
| --- | --- | --- | --- |
| A return wire | 6.25 mA, 16.9 mV, 24.8 mV, +90° | 6.247 mA, 16.87 mV, 24.81 mV, +90.0° | Match |
| B copper tape | 9.82 mA, 26.5 mV, 14.0 mV, +90° | 9.822 mA, 26.52 mV, 14.01 mV, +90.0° | Match |

</details>

The values of the L approximations themselves (parallel wires and a wire over a plane) come from the arithmetic of the formulas (LTspice only solved with L given).

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).
The inductance of parallel wires and of a wire over a plane follows the common approximations for the inductance of wires.

See also: [Inductance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インダクタンス)
