---
book: circuits
chapter: 2
id: 2-7
title: Current Mirror
tier: 100
board: BB
source: 自作
ja: a2b6c1a7a413eb826188529dee6a76b6604faaf8
---

# 2-7 Current Mirror

If you make the **bases and the emitters of two transistors common** and short the collector and base of one of them
(diode connection), **almost the same current is "copied"** into the collector of the other.
You set the reference-side current with just one resistor, and the
output side becomes a constant current source (a circuit that always passes the same current) that hardly depends on changes in the load.
In this exercise you connect an LED to the output side, measure the current through it, and check that the current does not
change when you increase the LEDs to 2.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/07-current-mirror.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Current mirror driving an LED (CH2 RREF, CH1 RS)
parts:
  VCC: vcc 1,2 5V
  M2: voltmeter 2,2 2,4 l=$\mathrm{CH2}$
  RREF: resistor 4,2 4,4 560
  Q1: npn 4,6 mirror
  RS: resistor 7,2 7,3 47
  D1: led 7,3 7,4
  Q2: npn 7,6
  M1: voltmeter 9,2 9,3 l=$\mathrm{CH1}$
  G0: ground 5,7
wires:
  - 1,2 -- 2,2 -- 4,2 -- 7,2 -- 9,2
  - 2,4 -- 4,4
  - 7,3 -- 9,3
  - 4,4 -- Q1.C
  - 4,4 -- 5,4
  - 5,4 -- 5,6
  - Q1.B -- 5,6
  - 5,6 -- Q2.B
  - 7,4 -- Q2.C
  - Q1.E -- 4,7
  - Q2.E -- 7,7
  - 4,7 -- 5,7 -- 7,7
style:
  grid: on
  pitch: 1.2
```

</details>

The +5 V in Fig. 1 is V+ of the Analog Discovery (set it to 5 V in the Supplies tool of WaveForms).
The reference side and the output side together take about 15 mA, so V+ is enough.
The AD inputs are differential (they measure the voltage between 1+ and 1−, and 1− need not be connected to GND), so
CH2 measures the voltage across `RREF` and CH1 the voltage across `RS` directly.
`RS` (47 Ω) is a resistor that turns the output-side current into a voltage you can read (a current-sense resistor), and
it plays no part in the action of the mirror.

`Q1` has its collector and base shorted, a **diode connection** (the base-emitter junction acts as one diode).
It receives the reference current through `RREF` and produces the matching V<sub>BE</sub>. `Q2` shares its base and emitter with `Q1`, so it
**copies** (mirrors) the collector current of `Q1`.

- Reference current: I<sub>ref</sub> = (5 − 0.7) / 560 Ω ≈ **7.68 mA** (with 8.2 kΩ only
  (5−0.7)/8.2k ≈ 0.52 mA would flow and the LED would be too dim. 560 Ω is used so that the LED is
  visibly bright from a 5 V supply)
- If hFE is large enough, I<sub>out</sub> ≈ I<sub>ref</sub>. In practice it is a little smaller by
  the two base currents: I<sub>out</sub>/I<sub>ref</sub> = hFE/(hFE+2)
  - hFE = 100: ratio ≈ 0.980 → I<sub>out</sub> ≈ **7.53 mA**
  - hFE = 200: ratio ≈ 0.990 → I<sub>out</sub> ≈ **7.60 mA**
  - hFE = 400: ratio ≈ 0.995 → I<sub>out</sub> ≈ **7.64 mA**
- The voltage across `RS` (CH1) is 47 Ω × 7.53 to 7.64 mA ≈ **0.35 to 0.36 V**. Dividing by 47 Ω gives I<sub>out</sub>
- The current through the LED (`D1`, V<sub>F</sub> ≈ 2.0 V) is almost exactly I<sub>out</sub>.
  The C-E voltage of Q2 = 5 − 0.36 − 2.0 = **about 2.6 V** of headroom, so it works stably in the
  active region (this headroom is called the **compliance voltage**)

With the method of 1-1, "set the LED current with one resistor", the current changes when the V<sub>F</sub> of the LED
changes. The current mirror copies a **reference current set only by `RREF` and the supply voltage**,
so the current hardly changes even when the load on the output side (here the V<sub>F</sub> of the LED) changes.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/07-current-mirror.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Current mirror driving an LED at constant current
# 5V from V+ of the AD to the top + rail, GND on the top − rail (the bottom rails are not used)
board: half
parts:
  RREF: resistor b6 b11 560
  Q1: transistor e10(E) e11(C) e12(B) 2SC1815
  Q2: transistor e13(B) e14(C) e15(E) 2SC1815
  D1: led c17(A) c14(K) red i=7.6mA vf=2.0V
  RS: resistor b22 b17 47
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 2+, 2-, 1-, 1+]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.2+ -- +t8 blue
  - AD.2- -- a11 blue
  - AD.1- -- a17 orange
  - AD.1+ -- +t20 orange
  - +t6 -- a6 red
  - d11 -- d12 green
  - c12 -- c13 green
  - a10 -- -t10 black
  - a15 -- -t15 black
  - +t22 -- a22 red
```

</details>

As in Fig. 2, the 5 V goes from V+ (red) of the Analog Discovery to `+t1` on the top + rail, and GND (black) to `-t2`.

- **Insert Q1 and Q2 in row e of the upper block so that their bases are next to each other**
  (Q1 at `e10` E, `e11` C, `e12` B; Q2 at `e13` B, `e14` C, `e15` E. Q2 is turned 180 degrees).
  Rows a to d above stay free, so the wires go straight in
- **Diode connection**: join the collector (column 11) and base (column 12) of Q1 with the short green wire `d11`–`d12`
- **Common bases**: join the bases of Q1 and Q2 with the short green wire `c12`–`c13`
- **Reference side**: a red wire from the + rail to `a6`, and `RREF` at `b6`–`b11` to the column of the collector of Q1
- **Output side**: a red wire from the + rail to `a22`, then `RS` (`b22`–`b17`) and the LED (anode `c17`, cathode `c14`) to the collector of Q2
- **Emitters**: from `a10` and `a15` to the top − rail (black)
- **CH2 (blue)**: 2+ into the + rail (`+t8`), 2− into the column of the collector of Q1 (`a11`) → across `RREF`
- **CH1 (orange)**: 1+ into the + rail (`+t20`), 1− into the column of the anode of the LED (`a17`) → across `RS`

## Measuring with the AD

Every voltage is DC that does not change with time, so the oscilloscope trace is only a flat line and shows nothing of interest.
Read the values of CH1 and CH2 with the **Voltmeter** of WaveForms (or Average in the Measurements of Scope).

- CH2 ≈ 4.3 V → I<sub>ref</sub> = 4.3 / 560 ≈ 7.7 mA
- CH1 ≈ 0.35 to 0.36 V → I<sub>out</sub> = CH1 / 47 ≈ 7.5 to 7.6 mA
- Even with 2 LEDs in series CH1 hardly moves. The numbers show that I<sub>out</sub> does not depend on the load

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RREF | Resistor (1/4 W) | 560 Ω |
| RS | Resistor (1/4 W, current sense) | 47 Ω |
| Q1, Q2 | NPN transistor (two units with matched characteristics are preferable) | 2SC1815 |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | V+ of the Analog Discovery (5 V) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| voltage across RREF (CH2; ÷560 Ω gives I<sub>ref</sub>) | about 4.3 V (I<sub>ref</sub> ≈ 7.68 mA) | the reference current is set only by the resistor and the supply voltage |
| voltage across RS (CH1; ÷47 Ω gives I<sub>out</sub>) | about 0.35 to 0.36 V (I<sub>out</sub> ≈ 7.53 to 7.64 mA, depending on the hFE of Q1 and Q2) | nearly equal to I<sub>ref</sub> |
| CH1 with D1 replaced by 2 in series (V<sub>F</sub> 4 V in total) | hardly changes (about 0.35 V, I<sub>out</sub> ≈ 7.5 mA) | the current stays constant even when the load voltage on the output side changes. The C-E voltage of Q2 is 5 − 0.36 − 4 ≈ 0.6 V, not yet saturated (about 0.2 V) |
| C-E voltage of Q2 (1 LED) | about 2.6 V | there is plenty of headroom in the active region |

## Verification with LTspice

Fig. 1 was run as a transient analysis with `sim/07-current-mirror.cir`, sweeping 1 LED and 2 LEDs in series, and an Early voltage V<sub>AF</sub> (the effect by which the current rises slightly with V<sub>CE</sub>) of 100 V and no such effect.
Q1 and Q2 are a substitute model of the 2SC1815 (the same IS, BF and IKF as `09-rf/sim/agc.cir`. V<sub>AF</sub> = 100 V is an assumption, not a measurement),
and the LED is an assumed model with V<sub>F</sub> of about 1.5 V (1 µA) and about 2.0 V (8.5 mA).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| across RREF (CH2) | about 4.3 V (I<sub>ref</sub> 7.68 mA) | 4.30 V | Match |
| across RS (CH1, 1 LED, no Early effect) | 0.35 to 0.36 V (I<sub>out</sub> 7.5 to 7.6 mA) | 0.358 V (7.6 mA) | Match |
| same, with Early effect (V<sub>AF</sub> = 100 V) | not included in the text | 0.363 V (7.7 mA) | 0.6% more than I<sub>ref</sub> (because the V<sub>CE</sub> of Q2 is 2 V higher than that of Q1) |
| CH1 with 2 LEDs in series | unchanged (about 0.35 V) | 0.358 V | Match |
| C-E voltage of Q2 (1 LED, 2 LEDs) | about 2.6 V, about 0.6 V | 2.64 V, 0.65 V | Match (no saturation even with 2) |

</details>

## Sources

Original work.

See also: [Current mirror (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/カレントミラー), [Constant current source (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定電流源)
