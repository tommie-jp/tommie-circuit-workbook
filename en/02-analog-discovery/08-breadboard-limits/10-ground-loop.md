---
book: analog-discovery
chapter: 8
id: 8-10
title: Routing GND — single-point grounding and loops
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: ab268329b07bd97da83740d56d0be284ed3c6616
---

# 8-10 Routing GND — single-point grounding and loops

8-6 showed that a GND rail carrying current develops a potential difference. So when a circuit with a large current (the load) and
a circuit handling small signals (the quiet circuit) share one GND, how should the GND wires be run so that
the "0 V" of the quiet circuit does not shake? This exercise compares three ways of running the jumpers.

- **Series (A)**: connect the load GND to the quiet circuit GND, and from there return to the AD GND (the reference point S) with one wire.
  The load's return current flows through the quiet circuit's GND wire
- **Single-point grounding (B)**: return the load GND and the quiet circuit GND to S, each with its own jumper.
  The load current flows only through its own wire
- **Loop (C)**: B plus a jumper joining the load GND and the quiet circuit GND (this is what happens when GNDs are joined "just in case").
  The GND wires form a ring (a loop), and part of the load current goes around into the quiet circuit's wire

The load is 100 Ω (ohm) driven by W1, carrying 10 mA of AC. The quiet circuit is represented by one 1 kΩ resistor,
and CH2 reads its upper end against S. No current flows in the resistor, so CH2 reads the potential of the quiet circuit's GND point itself.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/10-ground-loop.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Load and quiet GND back to S via LA, LB, LC
parts:
  W1: sine 2,3 2,9 l=$\mathrm{W1}$
  M1: voltmeter 4,3 4,9 l=$\mathrm{CH1}$
  RL: resistor 7,3 7,6 100 l=$\mathrm{R_L}$
  LA: inductor 7,6 7,9 43.9n l=$\mathrm{L_A}$
  LC: inductor 7,6 11,6 23.2n l=$\mathrm{L_C}$
  RQ: resistor 11,3 11,6 1k l=$\mathrm{R_Q}$
  LB: inductor 11,6 11,9 13.8n l=$\mathrm{L_B}$
  M2: voltmeter 14,3 14,9 l=$\mathrm{CH2}$
  G1: ground 9,9
wires:
  - 2,3 -- 4,3
  - 4,3 -- 7,3
  - 11,3 -- 14,3
  - 2,9 -- 4,9
  - 4,9 -- 7,9
  - 7,9 -- 9,9
  - 9,9 -- 11,9
  - 11,9 -- 14,9
style:
  pitch: 1.2
```

</details>

- The bottom horizontal line (the GND symbol) is the reference point S. The AD GND, 1− and 2− go here
- The node below R<sub>L</sub> is the load's GND point, and the node below R<sub>Q</sub> is the quiet circuit's GND point
- L<sub>A</sub>, L<sub>B</sub> and L<sub>C</sub> are not parts but the inductance of the jumper wires (equivalent circuit).
  The values were estimated with the empirical formula of 8-3, from lengths taken from the number of holes (assumptions; see "Values to check" below)
- Series (A) removes L<sub>A</sub>, single-point grounding (B) removes L<sub>C</sub>, and loop (C) has all three plugged in

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/10-ground-loop.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Loop (C). A drops 8→28, B drops 8→20
board: half
parts:
  RL: resistor c3 c8 100
  RQ: resistor c15 c20 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 2+, GND, 1-, 2-]
wires:
  - AD.1+ -- b3 orange [h-10]
  - AD.W1 -- a3 yellow [h-30]
  - AD.2+ -- a15 white
  - AD.GND -- c28 black
  - AD.1- -- b28 black
  - AD.2- -- a28 black
  - b8 -- b20 blue
  - e8 -- e28 black
  - d20 -- d28 black
```

</details>

- Column 28 is the reference point S, column 18 the quiet circuit's GND point, and column 8 the load's GND point
- The two black jumpers are the wires back to S (columns 18→28 is L<sub>B</sub>, columns 8→28 is L<sub>A</sub>).
  The blue jumper (columns 8→18) is L<sub>C</sub>, the wire joining the GNDs. It has a different color so that you can tell which wire to plug and unplug
- The three ways to plug them in:

| Wiring | Jumpers plugged in | Path of the load current |
| --- | --- | --- |
| Series (A) | 18→28 (black), 8→18 (blue) | columns 8 → 18 → 28. It flows through all of the quiet circuit's wire L<sub>B</sub> |
| Single-point grounding (B) | 18→28 (black), 8→28 (black) | columns 8 → 28 only. None flows in L<sub>B</sub> |
| Loop (C) | all three | splits between columns 8 → 28 and columns 8 → 18 → 28 |

## Instrument settings

The instruments are the Analog Discovery 3 Wavegen and Scope.

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, amplitude 1 V. Two points, 1 MHz and 10 MHz |
| Scope | CH1 = W1 (load input), CH2 = quiet circuit (upper end of R<sub>Q</sub>). CH2 Range 5 mV/div, Average 16 |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |

10 MHz is above the bandwidth of the AD3 2×15 header used directly (9 MHz @ −3 dB), so fit the **BNC adapter** (as in 8-6).
The load current is 1 V / 100 Ω = 10 mA, within what W1 can supply.

Fig. 3 is series (A) at 10 MHz. CH2 swings only about 1/115 of CH1, so the two have different V/div.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/10-ground-loop.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Series (A), 10 MHz, 8.7 mV on quiet GND, 90° ahead
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 1V, range: 500mV/div}
ch2: {wave: sine 10MHz 8.68mV phase 88deg, range: 5mV/div}
measure: [vpp, freq, phase]
```

</details>

## Parts

| Part | Value / type | Note |
| --- | --- | --- |
| R<sub>L</sub> | 100 Ω, 1/4 W | Load. Current 10 mA (amplitude), power 5 mW |
| R<sub>Q</sub> | 1 kΩ, 1/4 W | Stands in for the quiet circuit. Almost no current |
| Jumpers | 2 black (8 and 20 columns long), 1 blue (12 columns long) | 0.64 mm (about AWG22) solid wire. Bend them along the board, as short as possible |
| Power supply | Not used | The current comes from W1 |

## Values to check

Calculated values. The jumper length is the number of columns × 2.54 mm. From the formula of 8-3, L (nH) = 0.2 × l × (ln(2l / 0.64) − 0.75) (l in mm),
20 columns (50.8 mm) give L<sub>A</sub> = 43.9 nH, 12 columns (30.5 mm) give L<sub>C</sub> = 23.2 nH and 8 columns (20.3 mm) give L<sub>B</sub> = 13.8 nH (**assumptions**:
the mutual inductance between wires and the resistance of rails and contacts are ignored). Load current I = 10 mA (amplitude), ω (omega) = 2πf (π is pi).

| Wiring | Potential of the quiet circuit's GND (formula) | 1 MHz | 10 MHz |
| --- | --- | --- | --- |
| Series (A) | I × ωL<sub>B</sub> | 0.87 mV | **8.7 mV** |
| Single-point grounding (B) | 0 (no current in L<sub>B</sub>) | ≈ 0 | ≈ 0 |
| Loop (C) | I × L<sub>A</sub> / (L<sub>A</sub> + L<sub>B</sub> + L<sub>C</sub>) × ωL<sub>B</sub> | 0.47 mV | **4.7 mV** |

- In every case the potential leads the current by 90° (the voltage of a coil)
- In the loop (C), the load current splits between L<sub>A</sub> (43.9 nH) and L<sub>C</sub> + L<sub>B</sub> (37.0 nH) in the inverse ratio of the inductances.
  43.9 / 80.9 = 54 % goes around, and the quiet circuit's GND shakes about half as much as in series (A)
- **Joining GNDs "just in case" removes almost all of the benefit of single-point grounding.** Single-point grounding works by "separating the paths of the return currents",
  so reconnecting even one path lets the current flow both ways

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/graph/10-ground-loop.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Quiet GND ripple, loop (C) is 54 % of series (A)
x: Frequency Hz log 100k..10M
y: Potential mV log 0.1..10
lines:
  Series (A) mV: 10m*2*pi*x*13.8n*1000
  Loop (C) mV: 10m*0.542*2*pi*x*13.8n*1000
notes:
  - mark 1M
  - mark 5M
```

</details>

Single-point grounding (B) is ≈ 0, so it cannot be drawn on a log scale (it is below the bottom of Fig. 4).

A loop has one more problem. The triangular ring made by the three jumpers becomes a one-turn coil that picks up outside magnetic fields (the
coil of a nearby switching power supply, or current flowing in a long wire). It becomes the way in for the noise of 8-11 (broadcast signals) and 8-12 (switching power supplies)
onto GND, so **run GND wires without rings, in the shape of tree branches (radiating from one point)**.

## Verification with LTspice

`sim/10-ground-loop.cir` runs an AC analysis of the three cases: W1 → R<sub>L</sub> 100 Ω → the load's GND point, returning to S through the jumper L (the values assumed in the text, each with 10 mΩ in series).
The quiet circuit is R<sub>Q</sub> 1 kΩ and the 1 MΩ Scope input.

<details><summary>Results table</summary>

| Wiring | Value in the text (1 MHz / 10 MHz) | LTspice | Result |
| --- | --- | --- | --- |
| Series (A) | 0.87 mV / 8.7 mV, +90° | 0.873 mV / 8.66 mV, +87.9° | Match (the 2° of phase is the series 10 mΩ) |
| Single-point grounding (B) | ≈ 0 | 2 × 10⁻¹³ V / 2 × 10⁻¹¹ V | Match |
| Loop (C) | 0.47 mV / 4.7 mV | 0.473 mV / 4.70 mV, +88.7° | Match |
| Load current (10 MHz) | 10 mA | 9.995 mA | Match |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).
The empirical formula for the inductance of jumper wires is the same as in 8-3.

See also: [Ground (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/接地), [Ground loop (electricity) (Wikipedia)](https://en.wikipedia.org/wiki/Ground_loop_(electricity))
