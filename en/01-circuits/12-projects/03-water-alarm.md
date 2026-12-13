---
book: circuits
chapter: 12
id: 12-3
title: Water Leak and Water Level Alarm
tier: 100
source: 自作
board: PF
ja: 62dbfa41527f152ef2100b79537a0e85c722bb35
---

# 12-3 Water Leak and Water Level Alarm

The Darlington of 2-4 (two transistors stacked so that their current gains multiply; it lights when you touch it with a finger)
used the tiny current through the skin of a finger as its base current. Use the same idea with water instead of a finger, and
it becomes a water leak or water level alarm. As with the water level sensor of 8-9, current flows when water bridges
two electrodes. Water often conducts better than a finger (tap water is a few kΩ to a few tens of kΩ as a rough guide),
and a Darlington can make plenty of current from it.

> [!NOTE]
> Passing DC through the electrodes continuously damages them little by little by electrolysis (corrosion).
> This exercise keeps DC as a compromise for an experiment that checks the principle,
> but for a practical device left on for a long time, a design that drives the electrodes with AC using a 555 or similar
> (passing current only now and then) is better.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/circuit/03-water-alarm.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Water bridge turns the Darlington on, buzzer sounds
parts:
  VCC: vcc 2,1 5V
  Rprobe: resistor 2,1 2,4 10k
  P1: port 2,4
  Rwater: resistor-var 2,4 2,7
  P2: port 2,7
  Rb: resistor 4,7 4,9 1M
  GRb: ground 4,9
  Q1: npn 7,7
  Q2: npn 9,9
  GQ2: ground 9,10
  Buzzer: buzzer 11,1 11,3 l=$\mathrm{Buzzer}$
  RLED: resistor 13,1 13,3 330 l=$R_\mathrm{LED}$
  DLED: led 13,3 13,5 red l=$D_\mathrm{LED}$
wires:
  - 2,1 -- 13,1
  - 2,7 -- 4,7
  - 4,7 -- Q1.B
  - Q1.E |- Q2.B
  - Q1.C -- 7,5
  - Q2.C -- 9,5
  - 7,5 -- 9,5
  - 9,5 -- 11,5
  - 11,5 -- 13,5
  - 11,3 -- 11,5
  - Q2.E -- 9,10
```

</details>

- P1 and P2 are the electrodes (the ends of bare wires, or metal screws). While dry,
  the resistance is infinite (not connected), and the base of Q1 is pulled to GND by Rb (1 MΩ) and is
  off. When water bridges P1 and P2, current flows from +5 V into the base through the resistance of the water (shown as Rwater in Fig. 1;
  tap water is a few kΩ to a few tens of kΩ as a rough guide, distilled water much higher)
- The Darlington of Q1 and Q2 (the same idea as 2-4) amplifies the current in two stages.
  The overall current gain hFE is the product of the two transistors (rough guide: with hFE = 200, 200 × 200 = 40000),
  so even the weak current through the high resistance of the water gives enough collector current
- Rprobe (10 kΩ) sets the upper limit of the current through the electrodes, which prevents corrosion of the electrodes and
  overcurrent in the circuit. Rprobe is in series in the path from +5 V to the base of Q1,
  so it also serves as the series resistor that protects the base (even if the electrodes touch each other directly through metal,
  the base current is 5 V / 10 kΩ = 0.5 mA or less). No other series resistor is needed for the base
- Rb (1 MΩ) is the pull-down between the base and GND. While dry, the electrode ends
  connect to nothing and the base floats. With a Darlington whose combined hFE is tens of thousands,
  noise or leakage current picked up by the long electrode wires on a floating base is enough to turn it on,
  so Rb holds it at 0 V. At 1 MΩ it is large, so it takes hardly any of the
  base current when wet. Calculated values for the dry and wet states:

| State | Base voltage (rough guide) | Darlington |
| --- | --- | --- |
| Dry (Rwater = ∞) | 0 V (GND through Rb) | Off |
| Bridged by tap water (assuming Rwater ≈ 20 kΩ) | About **1.4 V** (limited at two V<sub>BE</sub> drops; nearly 40 mA flows in Q2, so a little higher than the rough guide of 0.6 to 0.7 V per stage). Base current ≈ (5 V − 1.4 V) / (10 kΩ + 20 kΩ) ≈ **0.12 mA** (only about 1.4 µA escapes to Rb) | On (the Darlington does not fully saturate; V<sub>CE</sub> stops at around 0.8 V) |

- The collectors of Q1 and Q2 are joined. Between this point and +5 V, the Buzzer (a self-oscillating active buzzer that sounds
  when voltage is applied) and RLED with DLED (an indicator LED) are connected in parallel.
  When the Darlington turns on, both work at the same time

## Building it on a perfboard

It is a project left in place near water, so it is built on a perfboard rather than a breadboard.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/perfboard/03-water-alarm.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Perfboard (component side), yellow circles for AD3
points:
  PWR: u17
  GND: a5
parts:
  P2:
    type: device
    at: b22
    label: Probe2
    pins: [W]
  P1:
    type: device
    at: f22
    label: Probe1
    pins: [W]
  Rprobe: resistor j17 f17 10k
  Rb: resistor b10 b5 1M
  Q1: transistor e10 d10 c10 2SC1815
  Q2: transistor i10 h10 g10 2SC1815
  Buzzer: buzzer n15 n12
  RLED: resistor r17 r15 330
  DLED: led r14 r12 red i=6.7mA vf=2.0V
wires:
  - P1.W -- f17
  - j17 -- n17 red
  - n17 -- r17 red
  - r17 -- PWR red
  - P2.W -- b10
  - b10 -- c10
  - e10 -- g10
  - d10 -- d12
  - h10 -- h12
  - d12 -- h12
  - h12 -- n12
  - n12 -- r12
  - n17 -- n15 red
  - r15 -- r14
  - i10 -- i5 black
  - GND -- b5 black
  - b5 -- i5 black
notes:
  - mark u17 yellow
  - mark a5 yellow
  - mark c10 yellow
  - mark n12 yellow
  - mark i5 yellow
  - text u17 red large bold right: V+
  - text b4 red large bold center: GND
  - text c11 red large bold center: 1+
  - text n11 red large bold center: 2+
  - text i4 red large bold center: 1-/2-
```

</details>

- The 2SC1815 has the pin order E-C-B (the order of the real Toshiba part). Q1 (e10=E, d10=C, c10=B) and
  Q2 (i10=E, h10=C, g10=B) are both turned around (B, C, E from the left) and lined up on row 10.
  This puts the base on the left (the electrode side) and the emitter on the right (the next stage)
- All wiring is vertical or horizontal, with no crossings. Row 17 at the top is PWR, row 5 at the bottom is GND,
  and row 12 in between is the wire that joins the collectors of Q1 and Q2
- The 5 V and the instruments come from the Analog Discovery 3 (AD3). **The AD3 is a temporary connection clipped on only while measuring and is not wired to the board**.
  The figure does not draw the AD3 box or its wires; instead the holes where the AD3 clips on are circled in yellow, with their names in large bold red.
  Clip V+ (+5 V of Supplies) to u17 on PWR, GND to a5 on GND, Scope 1+ to the base of Q1 (c10), 2+ to
  row 12 that joins the collectors of Q1 and Q2 (n12, the same hole as the lower pin of the Buzzer), and 1− and 2− to i5 on GND.
  The current, the Buzzer (a self-oscillating active buzzer, around 30 mA as a rough guide) and about 6.7 mA in DLED together, is about 37 mA, which is within the guide for Supplies on the AD3 on USB power
  (1 W for both rails, 200 mA at 5 V). If the buzzer you use draws more than the guide, switch to a separate 5 V supply (a USB adapter)
- The current through the perfboard is about 37 mA, within the perfboard limits (500 mA continuous per wire or pad, 2 A for the whole perfboard)
- Do not connect the Scope to the electrodes (P1 and P2) that touch the water. The Scope inputs are tied to GND, so connect them not to the electrode ends but
  to the base (c10) and the collector (h12) on the board. Bringing GND to an electrode increases the DC current through the water and speeds up corrosion
- The electrode P1 off the perfboard (`-f16`) comes down to the left end of Rprobe (f17), and from the right end of Rprobe (j17)
  row 17 goes to PWR. The other electrode, P2 (`-b16`), goes straight down column B to the top end of Rb (b10),
  and from there to the base of Q1 next to it (c10). The bottom end of Rb (b5) goes to GND (the same pull-down as Fig. 1).
  The correct state is that the two electrodes are not connected until they are put in water
- The emitter of Q1 (e10) goes to the base of Q2 (g10). The collectors of Q1 and Q2 (d10, h10) are
  brought up to row 12 as a common net, and the lower pin of the Buzzer (n12) and K of DLED (r12) are connected to it.
  The upper pin of the Buzzer (n15) and the top end of RLED (r17) go to PWR on row 17
  (the Darlington works as a switch on the GND side). The emitter of Q2 (i10) goes down column I to GND on row 5

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1, Q2 | NPN transistor | 2SC1815 |
| Rprobe | Resistor (electrode current limiting) | 10 kΩ |
| Rb | Resistor (base pull-down) | 1 MΩ |
| RLED | Resistor (LED current limiting) | 330 Ω |
| DLED | LED | Red, 5 mm |
| Buzzer | Active buzzer | 5 V (around 30 mA as a rough guide) |
| P1, P2 | Electrodes | Ends of bare wires or metal screws |
| — | Power and instruments | V+ (5 V) of Supplies and Scope on the Analog Discovery 3 (1+ = base of Q1, 2+ = collector, 1− and 2− = GND) |

## Instrument settings

The instrument is Scope on the AD3. Capture as a one-time change **the base of Q1 rising from 0 V to about 1.4 V and the collector of Q2 falling from 5 V to about 0.8 V at the moment the electrodes go into the water**
(the buzzer starts to sound). Dipping in water and wiping dry are one-time events, so set the trigger to Single.

| Item | Value |
| --- | --- |
| Power | V+ (5 V) of Supplies on the AD3 |
| CH1 (1+) | Base of Q1 (i3). 1 V/div, 0 V three divisions up from the bottom |
| CH2 (2+) | Collector row 12 (n12). Same 1 V/div and same 0 V position as CH1 |
| 1−, 2− | GND |
| Time range | 100 ms/div (1 s per screen) |
| Trigger | Falling edge of CH2, 2.5 V (the middle of 5 V), Single. Place the trigger point two divisions from the left |
| Measurements | Maximum, Minimum |
| Cursors | Place X1 before the water (−200 ms) and X2 after (500 ms) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/scope/03-water-alarm.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Wet, base (CH1) rises and collector (CH2) falls
time: 100ms/div
trigger: ch2 falling 2.5V at -3div
ch1: {wave: = 1.4V * step(t) | rc 20ms, range: 1V/div, position: -3div}
ch2: {wave: = 5V - 4.2V * step(t) | rc 20ms, range: 1V/div, position: -3div}
cursors: [-200ms, 500ms]
measure: [vmax, vmin]
```

</details>

- At X1 in Fig. 3 (before the water), CH1 is 0 V and CH2 is 5 V. At X2 (after), CH1 is about 1.4 V (two V<sub>BE</sub> drops) and CH2 is about 0.8 V (V<sub>CE</sub> of the Darlington).
  These are the same as the calculated values in the table above (base voltage, V<sub>CE</sub>), not measurements
- The figure shows the ideal shape. How fast the water reaches the electrodes varies in practice, and the rise is often slower than in the figure (it is smoothed with a time constant of 20 ms).
  If the water resistance is high (distilled water and so on), the base does not rise to 1.4 V and the collector does not fall all the way
- The input of the AD3 Scope is 1 MΩ. It is in parallel with Rb (1 MΩ) at the base, but it has almost no effect on the path of the current through the water (about 0.12 mA)

## Values to check

Calculated values. VCC = 5 V (V+ of the AD3). Measure voltages against GND with the multimeter on a DC voltage range.

| What to check | Expected value |
| --- | --- |
| Dry | Buzzer silent, LED off |
| Dip the electrodes in tap water (both at once) | Buzzer sounds, LED on |
| Collector (C of Q2) while sounding | About 0.8 V (V<sub>CE</sub> of the Darlington). The buzzer gets about 4.2 V (5 V − 0.8 V) |
| Current in DLED while sounding | About 6.7 mA ((5 V − 0.8 V − 2.0 V) / 330 Ω, calculated value). Check by dividing the voltage across RLED by 330 Ω |
| Wipe the electrodes dry with a cloth | Stops within a few seconds (the water resistance returns to infinity) |
| Widen the gap between the electrodes | The water resistance rises and the response before it sounds becomes a little slower |

To use it as a water level alarm, fix P1 and P2 at the chosen height in the tank.
To use it as a leak detector, lay flat electrodes (metal tape or similar) on the floor.

## Verification with LTspice

`sim/03-water-alarm.cir` solves Fig. 1 while sweeping the water resistance R<sub>water</sub>. Q1 and Q2 are substitutes for the 2SC1815 (the same as in 02-transistors/sim, BF = 250),
and the buzzer's rough guide of around 30 mA is represented by a 167 Ω resistor. The LED uses the same assumed model as in 1-1. These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Base and collector when dry (open) | 0 V, 5 V (off) | 0 V, 5.0 V | Agrees |
| Base at R<sub>water</sub> = 20 kΩ | about 1.2 V → **corrected to 1.4 V** | 1.38 V | Corrected (nearly 40 mA flows in Q2, so the two V<sub>BE</sub> drops are close to 1.4 V) |
| Same, base current | about 0.13 mA → **0.12 mA** | 0.12 mA | Corrected |
| Same, collector (V<sub>CE</sub> of the Darlington) | about 0.8 V | 0.79 V | Agrees |
| Same, LED current | about 6.7 mA | 6.73 mA | Agrees |
| R<sub>water</sub> = 300 Ω to 2 kΩ (electrodes close together, concentrated water) | base current ≦ 0.5 mA | 0.35 / 0.30 mA, collector 0.78 V | Agrees |
| R<sub>water</sub> = 100 kΩ | slower to sound | collector 0.81 V (sounds) | Agrees (the buzzer is on the sounding side) |
| R<sub>water</sub> = 1 MΩ | does not fall all the way | collector 0.88 V, base current 3.6 µA | Even distilled water is on the sounding side, because the product of the hFE values is large. The buzzer gets 4.1 V |

</details>

The text's "base at 1.2 V" was a rough guide that took V<sub>BE</sub> as 0.6 V per stage; under the present condition of 37 mA in Q2 it comes close to 1.4 V.
The collector's 0.8 V is the same as Fig. 3. The values in the text and Fig. 3 were brought into line at 1.4 V.

## Sources

Original work.

See also: [Darlington connection (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ダーリントン接続)

The same idea as the Darlington of 2-4 (lights when touched with a finger), applied to water.
