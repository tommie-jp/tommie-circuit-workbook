---
book: analog-discovery
chapter: 9
id: 9-6
title: "Ic–Vce curves of a transistor with the Tracer"
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 1a8a0f875d54e2161dd22235f7dc24f78f12bf66
---

# 9-6 Ic–Vce curves of a transistor with the Tracer

The **Tracer** (Curve Tracer) of WaveForms is an instrument that sweeps Vce while stepping the base current Ib
automatically through several values, and draws a family of Ic–Vce characteristic curves. The list of supported
instruments in the AD3 Specifications includes the Tracer. Here, without the dedicated adapter (Digilent's Transistor
Tester Adapter), a home-made reference circuit of just Rb and Rs is used to check **by hand** what the Tracer does.
One "manual curve", with Ib fixed and only Vce swept, is repeated a few times with different Ib. It extends to three
terminals the idea of drawing the forward characteristic of a diode in XY mode in 2-13. The Tracer (automatic) does
this automatically and overlays the curves.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/06-tracer-ic-vce.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Sweep Vce with Ib fixed in steps (no adapter)
parts:
  AD:
    type: device
    at: 1,2
    turn: mirror
    label: Analog Discovery
    pins: [GND, 1-, 2-, 1+, W1, 2+, V+]
  Rb: resistor 5,2.75 5,5 220k
  Q1: npn 9,6 2SC1815
  Rs: resistor 15,3 18,3 100
  G1: ground 21,6
wires:
  - AD.V+ -- 5,2.75
  - 5,5 |- Q1.B
  - AD.W1 -| 15,3
  - AD.2+ -| 15,3
  - 18,3 |- Q1.C
  - AD.2- -| 18,3
  - AD.1+ -| 18,3
  - Q1.E -| 21,6
  - AD.1- -| 21,6
  - AD.GND -| 21,6
```

</details>

- Rb (220 kΩ (kilohms)) sets the base current. With Vcc = 5 V and Vbe ≒ 0.7 V,
  Ib = (5 − 0.7) / 220 k ≒ 19.5 µA (microamperes). **Swap in other values to step Ib through several values**
  (table below)
- W1 is a 0–5 V triangle wave (Offset 2.5 V, amplitude 2.5 V) that sweeps the collector side through Rs (100 Ω, for
  current sensing). CH2 (2+/2−) is across Rs (proportional to Ic), CH1 (1+/1−) is the collector voltage to GND (Vce).
  The assignment is the same as 2-13 so that CH1 can be taken as X
- Rs follows the same "reference resistor" idea as 6-1 and others — Ic = (CH2 reading) / Rs. Ic is at most 8.6 mA,
  within the DC current limit of Wavegen (30 mA on the AD3). The 0–5 V of W1 is inside the AD3's output range of ±5 V

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/06-tracer-ic-vce.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  Rb: resistor g6 g10 220k
  Q1: transistor h10(B) h11(C) h12(E) 2SC1815
  Rs: resistor c5 c11 100
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, W1, 2+, 2-, 1+, 1-]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow [h-10]
  - AD.2+ -- b5 orange [h10]
  - AD.2- -- a11 white [h27]
  - AD.1+ -- b11 purple [h10]
  - AD.1- -- -t13 black
  - e11 -- f11 gray
  - j6 -- +b6 red
  - g12 -- g14 black
  - j14 -- -b14 black
  - +t16 -- +b16 red
  - -t17 -- -b17 black
```

</details>

- The real pin order of Q1 is E, C, B looking at the flat face. To insert it as in the figure, B, C, E from the left
  (h10 to h12), turn the flat face to the back (toward rows a–e) (the same 2SC1815 as 9-1). Q1 and Rb (g6 to g10, the
  supply end to +b) sit in the lower block, and only the collector (column 11) goes across the gap to Rs in the upper
  block through a gray wire (`e11 -- f11`). The emitter (column 12) is moved sideways by `g12 -- g14` and then goes
  down to −b
- Each time Rb is swapped, the wiring beyond it stays as it is (just swap 220 k → 470 k → 100 k in turn)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Tracer (automatic, AD3) | DUT type = NPN transistor, Ib in 3 steps (automatic), Vce sweep 0–5 V |
| Manual method without the dedicated adapter (the circuit of this exercise) | Wavegen: W1 Triangle, Offset 2.5 V, amplitude 2.5 V, 10 Hz (slow). Scope: XY mode (X = CH1 = Vce, Y = CH2 = across Rs). Swap Rb and repeat 3 times |

The instruments are the Supplies of the Analog Discovery 3 (V+ = 5 V; Ib is tens of µA and Ic at most 8.6 mA, within
the rough guide for the USB-powered Supplies (1 W over the two rails, 200 mA at 5 V)), Wavegen and Scope.

Fig. 3 shows the XY screen of the manual method (one curve, Rb = 220 kΩ). Vce, the 0–5 V triangle wave of W1 minus
the drop across Rs (3.91 mA × 100 Ω = 0.39 V), travels back and forth over 0 to about 4.6 V, so X spans 0–4.6 V.
Y is across Rs and levels off at a height of Ic × 100 Ω = 3.91 mA × 100 Ω = 0.391 V. The rise has its knee around
0.2 V (the saturation region). The curve in the figure is a calculated value, drawn as Y = 100 Ω × Ic with the same
knee model as Fig. 4 (Ic = 3.91 mA × (1 − e<sup>−Vce/0.0667 V</sup>)).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/06-tracer-ic-vce.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Ic–Vce at Rb 220 kΩ (X Vce, Y across Rs)
view: xy
ch1: {wave: triangle 10Hz 2.3V offset 2.3V, range: 1V/div, position: -2.5div}
ch2: {wave: = 0.391V * (1 - exp(-ch1 / 66.7mV)), range: 100mV/div, position: -2div}
xy: ch1 ch2
```

</details>

With Rb swapped to 470 kΩ and 100 kΩ, the level-off height becomes Y = 0.183 V and 0.860 V (Ic × 100 Ω as above).

## Values to check

Calculated values, assuming Vcc = 5 V, Vbe = 0.7 V and hFE = 200 (the same assumptions as 9-1).
Where Vce is large enough, Ic is taken to level off at Ic ≒ hFE × Ib.

| Rb | Ib (calculated) | Ic = hFE × Ib (calculated) |
| --- | --- | --- |
| 470 kΩ | 9.15 µA | 1.83 mA |
| 220 kΩ | 19.55 µA | 3.91 mA |
| 100 kΩ | 43.0 µA | 8.60 mA |

**Where Vce is small (around 0–0.2 V, the saturation region)**, Ic rises nearly in proportion to Vce, and from
Vce ≒ 0.2 V (the typical Vce(sat) of the 2SC1815) it becomes nearly flat at the values in the table above — this is
the "knee" of the Ic–Vce curve. **Each change of Ib changes the height of this flat part, and if the spacing is
nearly equal, hFE is nearly constant.** The Tracer instrument (AD3) overlays these three curves (or finer steps)
automatically in one figure.

The graph draws by calculation the three curves overlaid in one figure. The rounding of the knee is a model set so
that the curve reaches 95 % of the flat value at a Vce of 0.2 V, and the height of the flat part is hFE × Ib from the
table above.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/06-tracer-ic-vce.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Flat parts at 1.83, 3.91 and 8.60 mA (hFE 200 model)
x: Voltage Vce V 0..5
y: Collector current Ic mA 0..10
lines:
  Rb 470 kΩ mA: 1.83*(1-exp(-x/0.0667))
  Rb 220 kΩ mA: 3.91*(1-exp(-x/0.0667))
  Rb 100 kΩ mA: 8.60*(1-exp(-x/0.0667))
notes:
  - band 0 0.2
  - mark 2.5
```

</details>

What it shows:

- The shaded band (0–0.2 V) is the saturation region. Once Vce passes 0.2 V, Ic is nearly constant regardless of Vce
  (flat)
- If the ratio of the flat heights (1.83 : 3.91 : 8.60) equals the ratio of Ib, hFE is constant. On a real part the
  Early effect tilts the flat part slightly upward to the right

## Verification with LTspice

`sim/06-tracer-ic-vce.cir` solves Fig. 1 in DC (W1 swept over 0–5 V, R<sub>b</sub> = 100 kΩ, 220 kΩ and 470 kΩ).
Q1 uses the same 2SC1815 model as `09-rf/sim/agc.cir` (only BF set to 200 to match the hFE of 200 in the text). **It is an assumption, not a measured value**.
The settings of the Tracer instrument and whether the dedicated adapter is needed are not checked in this exercise (as the text notes; out of scope for LTspice).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| I<sub>b</sub> (470, 220, 100 kΩ) | 9.15, 19.55, 43.0 µA | 9.2, 19.6, 43.0 µA | Agrees |
| I<sub>c</sub> of the flat part (V<sub>ce</sub> = 2.5 V) | 1.83, 3.91, 8.60 mA | 1.86, 3.90, 8.30 mA | Agrees (at 100 kΩ hFE drops a little on the high-current side) |
| Maximum V<sub>ce</sub> (220 kΩ) | about 4.6 V (5 V − 0.39 V) | 4.60 V | Agrees |
| I<sub>c</sub> at V<sub>ce</sub> = 0.2 V (relative to the flat part) | 95 % (as the model is set) | 83 % (220 kΩ), 73 % (100 kΩ), 87 % (470 kΩ) | The knee is gentler. It becomes flat from a V<sub>ce</sub> of 0.5–1 V |
| Increase of I<sub>c</sub> from V<sub>ce</sub> 1 V to 2.5 V | nearly flat (rising to the right by the Early effect) | 3.84 → 3.90 mA at 220 kΩ (+1.5 %) | Agrees |

</details>

The knees of Fig. 3 and Fig. 4 are drawn with the model of the text (95 % at V<sub>ce</sub> = 0.2 V); the knee of a
real part (and of the LTspice model) lies further to the right.

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Tracer section). That the AD3 has the Tracer is from the
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Tracer settings and whether the dedicated adapter is needed are not checked in this exercise: **not verified**).
The manual method without the dedicated adapter applies the same idea as 2-13 (drawing the forward characteristic of
a diode in XY).
