---
book: circuits
chapter: 2
id: 2-17
title: MOSFET Gate Drive — Gate Resistor, Pull-Down and Miller Capacitance
tier: 200
source: 自作
era: 今
ja: 23c2d140667ec20dcf06133ff6de579c65f1a537
---

# 2-17 MOSFET Gate Drive — Gate Resistor, Pull-Down and Miller Capacitance

In 2-5 we wrote that almost no current flows into the gate of a MOSFET. That is true at DC, but the gate is a **capacitor**,
and at the moment it switches on or off, a current flows to charge or discharge that capacitor. So the switching time is set by
the resistor that feeds current into the gate (the **gate resistor** `RG`) and the gate capacitance.

Of the gate capacitances, the one that makes the switching time longest is the capacitance between gate and drain (the **Miller capacitance** C<sub>GD</sub>).
While the drain falls from 5 V to 0 V, the voltage across C<sub>GD</sub>, seen from the gate side, changes by 5 V. During that time all the current from `RG`
goes into charging C<sub>GD</sub>, and the gate voltage stops at a fixed value (the **Miller plateau**).

The C<sub>GD</sub> of the 2N7000 is small, 2 to 5 pF (C<sub>rss</sub> in the Vishay datasheet), and the plateau is hardly visible on the AD3 oscilloscope.
In this exercise a 100 pF `CM` is added between gate and drain to stretch the same shape as a power MOSFET (C<sub>rss</sub> of tens to hundreds of pF) to a visible time.
We also look at the job of the **pull-down** `RPD`, which holds the gate at GND.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/17-mosfet-gate-drive.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 2N7000 gate drive (RG, RPD and gate-drain CM)
parts:
  W1: square 1,6 1,9 l=$\mathrm{W1}$
  G1: ground 1,9
  RG: resistor 2,6 4,6 10k
  M1: voltmeter 4,6 4,9 l=$\mathrm{CH1}$
  G2: ground 4,9
  RPD: resistor 6,6 6,9 100k
  G3: ground 6,9
  CM: capacitor 6,4 8,4 100p
  VCC: vcc 8,2 5V
  RD: resistor 8,2 8,4 330
  Q1: nmos-e 8,5.8
  G4: ground 8,9
  M2: voltmeter 10,4 10,7 l=$\mathrm{CH2}$
  G5: ground 10,7
wires:
  - 1,6 -- 2,6
  - 4,6 -- 6,6
  - 6,4 -- 6,6
  - 6,6 |- Q1.G
  - 8,4 -- Q1.D
  - Q1.S -- 8,9
  - 8,4 -- 10,4
style:
  grid: on
  pitch: 1.2
```

</details>

The power supply in Fig. 1 is V+ of the AD3 (5 V). W1 is a 0/5 V, 10 kHz square wave that goes to the gate through `RG`. CH1 reads the gate and CH2 the drain.

- **When on**: the divider of `RG` and `RPD` puts the gate at 5 × 100 / 110 ≈ **4.55 V**. The drain current is (5 − 0.06) / 330 Ω ≈ **15 mA**
- **Voltage of the Miller plateau**: the V<sub>GS</sub> needed to pass 15 mA. About **2.5 V**, a little above the threshold of 2.1 V (typical) (2.49 V with the LTspice model; it varies from 1.3 to 3.3 V between units)
- **Length of the plateau**: the gate current during it is (5 − 2.5) V / 10 kΩ = 0.25 mA. To change the voltage across `CM` + C<sub>GD</sub> (105 pF) by 4.9 V takes
  105 pF × 4.9 V / 0.25 mA ≈ **2.1 µs**. During this time the drain falls from 5 V to 0.06 V
- **With `RG` at 1 kΩ**: the current is 10 times larger (2.5 mA) and the plateau is about **0.2 µs**. The current peak W1 supplies also becomes 5 mA (within the 10 mA of Wavegen)
- **Switching loss**: during the plateau Q1 has voltage and current at the same time. One transition costs about ½ × 5 V × 15 mA × 2.1 µs ≈ 80 nJ,
  about 1.6 mW for the rising and falling edges at 10 kHz (estimate). In a power MOSFET with a large current this is the main source of heat
- **Job of `RPD`**: when the W1 wire is pulled out, or while a microcontroller output is open before it starts up, the gate floats.
  The gate is a capacitor of tens of pF, so when a finger comes near or leakage from the drain builds up charge, it turns half on. `RPD` drains that charge

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/17-mosfet-gate-drive.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 2N7000 gate drive (CM between gate and drain)
board: half
parts:
  Q1: transistor e13(D) e14(G) e15(S) 2N7000 cap=below
  RD: resistor a13 +t13 330 cap=left
  CM: capacitor/ceramic c13 c14 100p cap=left
  RPD: resistor a18 -t18 100k
  RG: resistor c18 c24 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 2+, 1+, 1-, W1, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.2+ -- b13 green
  - AD.1+ -- a14 blue
  - b14 -- b18 orange
  - a15 -- -t15 black
  - AD.1- -- -t17 black
  - AD.W1 -- a24 yellow
  - AD.2- -- -t27 black
```

</details>

Fig. 2 inserts Q1 the same way as 2-5. The 5 V comes from V+ of the AD3 (red) to the top + rail.

- **Q1 (columns 13–15)**: insert the 2N7000 **with the flat face away from you**; seen from the front it is D, G, S from the left. S (column 15) goes to the − rail
  Note: **verify on the real part. The 2007 edition of the onsemi drawing says S G D and the 2022 edition of the table says D G S, which disagree; the pin names in the figures of this book follow the 2007 edition (S G D). Check the real part with a multimeter**
- **Drain (column 13)**: `RD` stands vertically to the + rail, and the 2+ of CH2 (green) goes into `b13`. `CM` (a multilayer ceramic marked 101) goes from `c13` to `c14`, the gate column
- **Gate (column 14)**: the 1+ of CH1 (blue) is at `a14`. The orange wire `b14`–`b18` extends it to column 18, where `RPD` goes to the − rail and `RG` (`c18`–`c24`) goes to W1 (column 24)
- Pull out `CM` and you are back to the capacitance of the 2N7000 itself. Swap `RG` between 10 kΩ and 1 kΩ to compare

## Instrument settings

The instrument is the AD3 oscilloscope (to see µs switching waveforms). Set W1 to Square, 10 kHz, Amplitude 2.5 V, Offset 2.5 V (0/5 V).
Set both CH1 and CH2 to 1 V/div with Offset −3 V, the time base to 1 µs/div, and trigger on the rising edge of CH1 at 1 V (Normal). Put cursors X1 and X2 at the two ends of the flat part of CH1.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/17-mosfet-gate-drive.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 RG 10 kΩ, CM 100 pF — gate stops at 2.5 V, 2.3 µs
time: 1us/div
trigger: ch1 rising 1V at -4div
ch1: {wave: "= step(t) * min(4.55V * (1 - exp(-t / 1.31us)), 2.49V) + 2.06V * step(t - 3.3us) * (1 - exp(-(t - 3.3us) / 1.32us))", range: 1V/div, position: -3div}
ch2: {wave: "= clip(5V - (t - 1.04us) * 4.94V / 2.26us, 0.06V, 5V)", range: 1V/div, position: -3div}
cursors: [0.72us, 2.98us]
measure: [vmax, vmin]
```

</details>

In Fig. 3, CH1 stops when it reaches 2.5 V (X1), and once CH2 has fallen all the way from 5 V to 0.06 V (X2) it rises again toward 4.55 V.
From X1 to X2 is about 2.3 µs. The figure joins exponentials and straight lines to follow the LTspice waveform (section below).
With `RG` at 1 kΩ the plateau shrinks to about 0.2 µs, and you cannot see it unless the time base is 100 ns/div. Without `CM` it is 0.16 µs even at 10 kΩ.
On the falling edge (when W1 returns to 0 V), too, the drain rises while the gate stops at 2.5 V.

**Checking the pull-down**: pull the W1 wire out of `a24`, pull out `RPD` too, and bring a finger near the gate column. CH2 wanders between 5 V and 0 V.
Insert `RPD` again and it stays at 5 V (off).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RG | Resistor (1/4 W) | 10 kΩ and 1 kΩ (swap to compare) |
| RPD | Resistor (1/4 W) | 100 kΩ |
| RD | Resistor (1/4 W) | 330 Ω (15 mA. 75 mW while on, 37 mW average at 50 % of 10 kHz) |
| CM | Multilayer ceramic capacitor (C0G / NP0) | 100 pF (101). Makes the Miller capacitance easy to see |
| Q1 | Logic-level N-MOSFET | 2N7000 |
| — | Power supply | V+ of the AD3 (5 V) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Gate when on (CH1) | about 4.55 V | the divider of `RG` and `RPD` |
| Drain when on (CH2) | about 0.06 V (15 mA) | R<sub>DS(on)</sub> is small |
| Voltage of the Miller plateau (CH1 at X1 and X2) | about 2.5 V | the V<sub>GS</sub> that passes 15 mA |
| Length of the plateau (RG 10 kΩ, with CM) | about 2.3 µs (drain 90→10 % is 2.1 µs) | (C<sub>GD</sub> + `CM`) × ΔV (Δ is delta) / I<sub>G</sub> |
| Drain 90→10 % (RG 1 kΩ, with CM) | about 0.19 µs | shortens in proportion to `RG` |
| Drain 90→10 % (RG 10 kΩ, without CM) | about 0.16 µs | the C<sub>GD</sub> of the 2N7000 itself is small |

## Verification with LTspice

With `sim/17-mosfet-gate-drive.cir`, a transient analysis feeds the 0→5 V step of W1 into `RG`, sweeping `RG` (1 kΩ, 10 kΩ) and `CM` (0, 100 pF).
The 2N7000 is the same LEVEL=1 substitute model as in 2-5 (threshold 2.1 V), with C<sub>GS</sub> 20 pF and C<sub>GD</sub> 5 pF placed outside as the internal capacitances (an assumption).
The input capacitance of the AD3 oscilloscope is placed as 20 pF at each of the two points (an assumption). None of this is a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Gate when on (RG 10 kΩ / 1 kΩ) | 4.55 V / 4.95 V | 4.55 V / 4.95 V | Match |
| Drain voltage and current when on | about 0.06 V and 15 mA | 0.062 V and 15.0 mA | Match |
| Plateau voltage (RG 10 kΩ, with CM) | about 2.5 V | 2.49 V (when the drain is at 50 %) | Match |
| Drain 90→10 % (RG 10 kΩ, with CM) | about 2.1 µs (calculated) | 2.07 µs | Match |
| Drain 90→10 % (RG 1 kΩ, with CM) | about 0.2 µs | 0.19 µs | Match |
| Drain 90→10 % (RG 10 kΩ, without CM) | about 0.16 µs | 0.16 µs | The value in the text is the LTspice reading |
| Drain 10→90 % (turning off, RG 10 kΩ, with CM) | about 1.8 µs | 1.75 µs | The value in the text is the LTspice reading |

</details>

Turning off is a little faster than turning on because the gate current during the plateau is 2.5 V / 10 kΩ plus the 2.5 V / 100 kΩ of `RPD`, which makes 0.275 mA.
The threshold of a real 2N7000 varies widely between units, 0.8 to 3 V (2-5), so the voltage and length of the plateau change from unit to unit.

## Sources

Original work. The capacitances of the 2N7000 are from the [Vishay 2N7000 / BS170 datasheet](https://www.vishay.com/docs/70226/70226.pdf) (70226, typical values C<sub>iss</sub> 22 pF and C<sub>rss</sub> 2 pF).

See also: [MOSFET (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/MOSFET), [Miller effect (Wikipedia)](https://en.wikipedia.org/wiki/Miller_effect)
