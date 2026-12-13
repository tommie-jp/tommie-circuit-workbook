---
book: circuits
chapter: 2
id: 2-11
title: PNP High-Side Switch
tier: 100
board: BB
source: 自作
ja: f07ff39084652c1d1510521d72be452f1a7ccbf5
---

# 2-11 PNP High-Side Switch

The NPN switch of 2-1 was a "low-side" switch that cuts in on the **GND side** of the load.
A PNP (the transistor with the opposite direction to the NPN, seen in 2-10) is suited, conversely, to a "high-side" switch
that cuts in on the **supply side** of the load. You can switch on and off on the supply side while one end of the load stays connected to GND.

A PNP conducts when "the base is pulled below the emitter". If you drive the base directly with a logic signal (0 V/5 V),
it works the other way round, on at 0 V and off at 5 V, and when the load supply is higher than the logic (12 V, for example) even 5 V
cannot turn it off. So one NPN (`Q2`) is put in between, and it pulls the base of the PNP down only when the NPN conducts.
In this exercise you switch it with the square wave of W1 and check on the oscilloscope that the input and the collector voltage move in the same direction.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/11-pnp-high-side.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 PNP high-side switch (W1 in, CH2 in, CH1 collector)
parts:
  VCC: vcc 4,2 5V
  RB1: resistor 7,2 7,4 10k
  RB2: resistor 7,4 7,6 4.7k
  Q1: pnp 9,4
  Q2: npn 8,7
  RB3: resistor 5,7 7,7 10k
  W1: square 2,7 2,9 l=$\mathrm{W1}$
  G0: ground 2,9
  M2: voltmeter 4,7 4,9 l=$\mathrm{CH2}$
  G3: ground 4,9
  RL: resistor 11,5 13,5 470
  D1: led 13,5 13,7
  G1: ground 13,7
  G2: ground 8,8
  M1: voltmeter 10,6 10,8 l=$\mathrm{CH1}$
  G4: ground 10,8
wires:
  - 4,2 -- 7,2 -- 9,2
  - 9,2 -- Q1.E
  - 7,4 -- Q1.B
  - 7,6 -| Q2.C
  - 2,7 -- 4,7 -- 5,7
  - 7,7 -- Q2.B
  - Q1.C -- 9,5 -- 10,5 -- 11,5
  - 10,5 -- 10,6
  - Q2.E -- 8,8
style:
  grid: on
  pitch: 1.2
```

</details>

The +5 V in Fig. 1 is the supply output V+ of the Analog Discovery (set it to 5 V in the Supplies tool of WaveForms).
Only about 6 mA for the LED flows, so V+ is enough. Instead of a logic input, the 0 V / 5 V square wave of W1 goes into
`RB3`. CH2 measures the input (the left end of `RB3`) and CH1 the collector of `Q1` (the top end of the load), both from GND.

The emitter of `Q1` (PNP) goes straight to +5 V. `RB1` (10 kΩ) is the "turn-off" resistor that keeps the base at the same potential
as the emitter, and `RB2` (4.7 kΩ) sets the current that pulls the base of `Q1` down when `Q2` (NPN) conducts.
The logic input is also on the same 5 V system as the supply of this circuit (W1 = 0 V / 5 V).

- **W1 = 0 V (Q2 OFF)**: no current flows in `Q2`, so no current flows in `RB2` either, and
  the base of `Q1` is at the same potential as +5 V through `RB1` → V<sub>EB</sub> = 0 V → **Q1 OFF**
- **W1 = 5 V (Q2 ON)**: the base current of `Q2` = (5−0.7)/10 kΩ ≈ 0.43 mA, and
  `Q2` saturates. The base of `Q1` is clamped at V<sub>EB</sub> ≈ 0.7 V (the voltage needed to conduct),
  so V<sub>B</sub>(Q1) ≈ 5 − 0.7 = **4.3 V**
  - Current in `RB2`: (4.3 − 0.2) / 4.7 kΩ ≈ **0.87 mA** (calculated with the
    V<sub>CE(sat)</sub> of Q2 ≈ 0.2 V)
  - Current from `RB1` into the base: (5 − 4.3) / 10 kΩ ≈ 0.07 mA.
    The net base current of `Q1` is I<sub>B1</sub> ≈ 0.87 − 0.07 ≈ **0.80 mA**
  - Load: `RL` (470 Ω) + LED (V<sub>F</sub> ≈ 2.0 V). When Q1 saturates
    (V<sub>EC(sat)</sub> ≈ 0.2 V), the collector voltage = 5 − 0.2 = 4.8 V and
    I<sub>C1</sub> = (4.8 − 2.0) / 470 Ω ≈ **6.0 mA**
  - Minimum base current needed for saturation (even at the worst case hFE = 70): 6.0 mA/70 ≈
    0.085 mA. The actual base current of 0.80 mA is about **9 times** that. This margin is called
    overdrive, and with this much it saturates for sure

If `RB2` is too small, the base current of `Q1` becomes excessive and wasteful;
if it is too large, Q1 does not saturate. 4.7 kΩ leaves enough overdrive for the load current of this circuit (about 6.0 mA)
while keeping the burden on `RB2` and `Q2` low.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/11-pnp-high-side.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 PNP high-side switch, W1 and CH2 in, CH1 on collector
# Top + rail = +5V (V+ of the AD), top − rail = GND (the bottom rails are not used)
board: half
parts:
  RB3: resistor c4 c8 10k
  Q2: transistor e8(B) e9(C) e10(E) 2SC1815
  RB2: resistor b9 b14 4.7k
  Q1: transistor e14(B) e15(C) e16(E) 2SA1015
  RB1: resistor a14 +t14 10k
  RL: resistor b15 b21 470
  D1: led c21(A) c23(K) red i=6.0mA vf=2.0V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, W1, 2+, 2-, 1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.W1 -- a4 yellow
  - AD.2+ -- a5 blue
  - e5 -- e4 blue
  - AD.2- -- -t6 black
  - a10 -- -t10 black
  - AD.1+ -- a17 orange
  - d17 -- d15 orange
  - +t16 -- a16 red
  - a23 -- -t23 black
  - AD.1- -- -t25 black
```

</details>

As in Fig. 2, the 5 V goes from V+ (red) of the Analog Discovery to `+t1` on the top + rail, and GND (black) to `-t2`.

- **Insert Q2 (2SC1815) and Q1 (2SA1015) in row e of the upper block, turned 180 degrees**. Both are E, C, B from the left
  looking at the flat face, so turned round they are B, C, E from the left (Q2 at `e8`–`e10`, Q1 at `e14`–`e16`)
- **Input (column 4)**: W1 (yellow) into `a4`, the left end of `RB3` into `c4`. 2+ of CH2 (blue) into `a5`,
  passed to the input column with the blue wire `e5`–`e4`. The right end of `RB3` (`c8`) is the base of Q2
- From the **collector of Q2 (column 9)**, `RB2` (`b9`–`b14`) goes to the base of Q1 (column 14). From `a14` in the same column,
  `RB1` stands upright into the top + rail (`+t14`)
- **Emitter of Q1 (column 16)**: a red wire from `a16` to the + rail
- **Collector of Q1 (column 15)**: the left end of `RL` (`b15`) and 1+ of CH1 (orange). 1+ goes into `a17` and is passed to the collector column with the orange wire `d17`–`d15`. The right end of `RL` (column 21) meets
  the anode of the LED, and the cathode (column 23) goes from `a23` to the − rail with a black wire
- **Emitter of Q2 (column 10)**: a black wire from `a10` to the − rail
- 2− and 1− (black) into the top − rail (`-t6` `-t25`). The bottom rails are not used

## Viewing on the oscilloscope

Set W1 to a 100 Hz, 0 V / 5 V square wave (to the eye the LED looks steadily lit at half brightness; to see the blinking, lower it to 1 Hz),
and overlay CH2 (input) and CH1 (collector of Q1) at the same 1 V/div (Fig. 3). Trigger on the rising edge of CH2 at 2.5 V (Normal).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/11-pnp-high-side.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input CH2, collector CH1 at 4.8 V while input is 5 V
time: 2ms/div
trigger: ch2 rising 2.5V
ch1: {wave: square 100Hz 2.4V offset 2.4V, range: 1V/div, position: -3div}
ch2: {wave: square 100Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
measure: [vmax, vmin, freq]
```

</details>

- CH2 goes back and forth between 0 V and 5 V at 100 Hz
- CH1 moves in the **same direction** as the input (the NPN low side of 2-1 moved the other way). While the input is 5 V,
  Q1 saturates and the collector is about 4.8 V (5 − V<sub>EC(sat)</sub>)
- While the input is 0 V, Q1 is off, and the collector is pulled to GND through RL and the LED, to about 0 V.
  The collector voltage switches between "present" and "absent", which means the supply side of the load is being switched (high side)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RB1 | Resistor (1/4 W) | 10 kΩ |
| RB2 | Resistor (1/4 W) | 4.7 kΩ |
| RB3 | Resistor (1/4 W) | 10 kΩ |
| RL | Resistor (1/4 W) | 470 Ω |
| Q1 | PNP transistor | 2SA1015 |
| Q2 | NPN transistor | 2SC1815 |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | V+ of the Analog Discovery (5 V) |
| W1 | Logic input | W1 of the Analog Discovery (0 V / 5 V square wave, 100 Hz) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| base voltage of Q1 at W1 = 0 V | about 5 V (same as Vcc) | RB1 keeps Q1 firmly OFF |
| collector voltage at W1 = 0 V (CH1) | about 0 V | with Q1 OFF the supply side of the load is disconnected |
| LED at W1 = 0 V | off | with Q1 OFF no current flows in the load |
| base voltage of Q1 at W1 = 5 V | about 4.3 V | Q1 conducts (V<sub>EB</sub> ≈ 0.7 V) |
| collector voltage at W1 = 5 V (CH1) | about 4.8 V | Q1 saturates (V<sub>EC(sat)</sub> ≈ 0.2 V). It moves in the same direction as the input |
| LED current at W1 = 5 V (voltage across RL ÷ 470 Ω) | about 6.0 mA (calculated value) | saturated with enough overdrive |

## Verification with LTspice

Fig. 1 was run as a transient analysis with `sim/11-pnp-high-side.cir`, reading the values at W1 = 5 V / 0 V.
Q1 is a substitute model of the 2SA1015 and Q2 of the 2SC1815 (a PNP and an NPN with the same IS, BF, VAF and IKF as `09-rf/sim/agc.cir`. It is an assumption made from rough guides, not a measurement),
the LED is an assumed model with V<sub>F</sub> of about 1.5 V (1 µA) and about 2.0 V (8.5 mA), and CH1 is placed as a 1 MΩ load.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| base voltage of Q1 at W1 = 5 V | about 4.3 V | 4.28 V | Match |
| current in RB2 at W1 = 5 V | about 0.87 mA | 0.90 mA | Match (because the V<sub>CE(sat)</sub> of Q2 is as small as 0.04 V) |
| collector at W1 = 5 V (CH1) | about 4.8 V | 4.90 V | Match (V<sub>EC(sat)</sub> is 0.1 V; the text uses the rough guide of 0.2 V) |
| LED current at W1 = 5 V | about 6.0 mA | 6.2 mA | Match |
| collector, base of Q1 and LED current at W1 = 0 V | about 0 V, about 5 V, no current | 0.000005 V, 5.0 V, 0 | Match |

</details>

## Sources

Original work.

See also: [Bipolar transistor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バイポーラトランジスタ), [Lessons in Electric Circuits Vol. III, Chapter 4, Bipolar junction transistors](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_4.html)
