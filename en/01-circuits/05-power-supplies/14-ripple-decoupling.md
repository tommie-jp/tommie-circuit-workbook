---
book: circuits
chapter: 5
id: 5-14
title: Measuring ripple and decoupling
tier: 200
source: 自作
ja: 7c10bec5a8fbbe80c8e7a7babe23e415e5583428
---

# 5-14 Measuring ripple and decoupling

Near the power pin of an IC there is usually a 0.1 µF (microfarad) capacitor and, a little farther away, a 10–100 µF electrolytic capacitor.
This is decoupling (bypass capacitors): when the load current changes suddenly, the capacitors supply the current instead of the power supply wire.
In this exercise the resistance of the power supply wire is exaggerated with a 2.2 Ω (ohm) resistor RW, a 22 mA load beyond it is switched on and off at 10 kHz,
and you measure how far the supply voltage VL dips (ripple) while changing the capacitors.

There are two ideas.

1. **With no capacitor**, every time the load turns on, VL dips by RW × current = 2.2 Ω × 22 mA ≈ 49 mV. The resistance of the power supply wire becomes the dip in voltage as it is
2. **With a capacitor**, the dip slows down with the time constant RW × C. The longer the time constant compared with the interval between load switchings (here 50 µs), the smaller the dip.
   With 0.1 µF it is 0.22 µs, which does almost nothing against the 10 kHz dip. With 100 µF it is 220 µs, and the dip becomes about 1/9

What the 0.1 µF works against is faster changes (current spikes at the moment of switching, and bounces caused by the inductance of the wiring); holding down the 10 kHz dip is the job of the large-capacitance electrolytic capacitor.
That is why the two are used side by side.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/14-ripple-decoupling.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Switch a load past the supply wire RW, watch VL dip
parts:
  VS: vsource 2,3 2,8 5
  RW: resistor 2,3 5,3 2.2
  M2: voltmeter 2.5,1.5 4.5,1.5 l=$\mathrm{CH2}$
  CB: ecap 6,3 6,8 100u
  CD: capacitor 9,3 9,8 0.1u
  RD: resistor 12,3 12,5 220
  Q1: nmos 12,6 mirror 2N7000
  RG: resistor 14,6.5 14,8 100k
  W1: square 16,6.5 16,8 l=$\mathrm{W1}$
  M1: voltmeter 18,6.5 18,8 l=$\mathrm{CH1}$
  G1: ground 2,8
wires:
  - 2,3 -- 2,1.5 -- 2.5,1.5
  - 4.5,1.5 -- 5,1.5 -- 5,3
  - 5,3 -- 6,3 -- 9,3 -- 12,3
  - 12,5 -- Q1.D
  - Q1.S -- 12,8
  - 2,8 -- 6,8 -- 9,8 -- 12,8 -- 14,8 -- 16,8 -- 18,8
  - Q1.G -| 14,6.5
  - 14,6.5 -- 16,6.5 -- 18,6.5
style:
  grid: on
  pitch: 1.2
```

</details>

- VS is V+ of Supplies on the AD3 (5 V). RW (2.2 Ω) stands in for a thin, long power supply wire (a real wire is roughly 0.1–0.5 Ω; it is made larger so the difference is easy to see)
- RD (220 Ω) is the load, and Q1 (2N7000) switches it on and off with the square wave of W1 (0–5 V, 10 kHz). When on, about 22 mA flows. RG (100 kΩ) pulls the gate down to 0 V
- CB (100 µF electrolytic) and CD (0.1 µF ceramic) are plugged into and out of VL to compare
- CH2 reads across RW (VS − VL). VS is constant, so this is the dip of VL itself. CH1 is W1 (the gate)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/14-ripple-decoupling.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 VL is the top red rail. Plug CB, CD across the rails
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies, CH2)
    pins: [GND, 2+, V+, 2-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (W1, CH1)
    pins: [1-, 1+, W1]
  RW: resistor c4 c8 2.2
  CB: capacitor/electrolytic +t12(+) -t12(-) 100uF v=16V
  CD: capacitor +t15 -t15 0.1uF
  RD: resistor b20 b26 220
  Q1: transistor f24 f25 f26 2N7000 cap=below:2,0
  RG: resistor h21 h25 100k
wires:
  - AD.GND -- -t2 black
  - AD.V+ -- a4 red
  - AD.2+ -- d4 yellow
  - AD.2- -- d8 blue
  - a8 -- +t8 red
  - +t20 -- a20 red
  - e26 -- g26 orange
  - j24 -- -b24 black
  - j21 -- -b21 black
  - -t30 -- -b30 black
  - AD1.W1 -- i25 green
  - AD1.1+ -- j25 yellow
  - AD1.1- -- -b18 black
```

</details>

- V+ of the AD3 (red) goes to column 4 (`a4`). It passes through RW (`c4`–`c8`) and goes from column 8 to the upper red rail. **The upper red rail is VL**
- CB (+ on the red rail) and CD go between the upper red and blue rails (columns 12 and 15). To compare, plug them in and out one at a time
- RD (`b20`–`b26`) runs from the red rail via column 20 to column 26. From column 26 an orange wire crosses to column 26 of the lower block (D of Q1)
- Q1 (2N7000), with its flat face toward you, is S, G, D from the left (columns 24, 25, 26). S goes to the lower blue rail. The lower blue rail is joined to the upper blue rail at column 30
- G (column 25) gets W1 (green) and CH1 (yellow), and goes to GND through RG (`h21`–`h25`)
- CH2 is differential: 2+ goes on the supply side of RW (`d4`) and 2− on the VL side of RW (`d8`)

The largest current through the breadboard is 22 mA, within the range of the breadboard (200 mA per hole). The frequency, 10 kHz, is inside 3 MHz.

## Instrument settings

The instruments are Supplies, Wavegen and Scope on the AD3. Set V+ to 5 V, and W1 to a square wave, 10 kHz, amplitude 2.5 V, offset 2.5 V (0–5 V).
Set Scope to CH1 at 2 V/div, CH2 at 10 mV/div (2 mV/div once 100 µF is plugged in), time base 20 µs/div, and trigger on CH1 rising at 2.5 V.
CH2 is the difference across RW, so you can read the mV dip finely without subtracting a 5 V offset.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/14-ripple-decoupling-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 0.1 µF only — VL dips 49 mV with each load pulse
time: 20us/div
trigger: ch1 rising 2.5V
ch1: {wave: square 10kHz 5Vpp offset 2.5V, range: 2V/div, position: -1div}
ch2: {wave: ch1 | gain 0.0098, range: 10mV/div, position: -2div}
measure: [vpp]
```

</details>

Fig. 3 is the ideal (calculated) screen with only CD (0.1 µF) plugged in. CH2 is a square wave of the same shape as CH1, dipping 49 mV only while the load is on. With 0.1 µF the shape hardly changes.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/14-ripple-decoupling-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Add 100 µF — the dip shrinks to a 5.5 mV peak
time: 20us/div
trigger: ch1 rising 2.5V
ch1: {wave: square 10kHz 5Vpp offset 2.5V, range: 2V/div, position: -1div}
ch2: {wave: ch1 | gain 0.0098 | rc 220us, range: 2mV/div, position: -12div}
measure: [vpp]
```

</details>

Fig. 4 is the screen with CB plugged in (100 µF, ideal with ESR 0). CH2 becomes a triangular peak 5.5 mV high. While the load is on, CB supplies current and drops little by little,
and while it is off CB recharges from RW. The average dip (about 25 mV) does not change (average current 11 mA × 2.2 Ω). What the capacitor reduces is the swing; it cannot reduce the average voltage drop.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RW | Resistor (1/4 W) | 2.2 Ω (in place of the resistance of the power supply wire. Loss 1 mW) |
| RD | Resistor (1/4 W) | 220 Ω (load. Loss 110 mW while on, 55 mW on average) |
| RG | Resistor (1/4 W) | 100 kΩ |
| Q1 | N-channel MOSFET | 2N7000 |
| CB | Electrolytic capacitor (16 V) | 100 µF |
| CD | Ceramic capacitor (104) | 0.1 µF |
| — | Power supply | V+ of Supplies on the AD3 (5 V) |
| — | Instrument | Wavegen on the AD3 (W1 = gate) and Scope (CH1 = W1, CH2 = across RW) |

## Values to check

Read CH2 from peak to valley (Vpp). The values in the table are LTspice readings.

| Capacitor on VL | Vpp of CH2 (dip) | What it tells you |
| --- | --- | --- |
| None | 49 mV | RW × 22 mA appears as it is |
| 0.1 µF (CD) | 49 mV | The time constant of 0.22 µs is too short for 10 kHz |
| 10 µF | 40 mV | Time constant 22 µs. The corners round off, but it still dips |
| 100 µF (CB, ESR 0) | 5.5 mV | Time constant 220 µs. Reduced to 1/9 |
| 100 µF (ESR 0.3 Ω) + 0.1 µF | 10 mV | Current through the ESR (equivalent series resistance) of the electrolytic adds a step. The real part is closer to this |

- The average dip is about 25 mV with every capacitor. Decoupling is a part that reduces the swing, not one that recovers the loss in the wire resistance
- On a real breadboard, a thin spike may stand up on CH2 at the moment the load switches. It comes from the inductance of the wires and the part leads, and
  it becomes smaller when CD is plugged in right next to Q1 and RD (the end of the VL wire). Try comparing how many mV you get depending on where you plug it (it is not in the model, so no value is given)
- The ESR of an electrolytic capacitor changes greatly with the type and the temperature. Swap in a low-ESR type or a 10 µF multilayer ceramic and compare the height of the step on CH2 to see the effect of ESR

## Verification with LTspice

`sim/14-ripple-decoupling.cir` runs Fig. 1 for 20 ms and reads the Vpp of VL over the last 1 ms. `.step` changes the capacitor in five ways.
The 2N7000 is the same assumed model as in the 02-transistors exercises. The ESL of the capacitors and the inductance of the breadboard are not included.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Load current (while on) | about 22 mA | 22.2 mA | Agrees |
| Dip (none, 0.1 µF) | 49 mV | 49.1 mV, 48.7 mV | Agrees |
| Dip (10 µF) | 40 mV | 39.7 mV | Agrees |
| Dip (100 µF, ESR 0) | 5.5 mV | 5.56 mV | Agrees (Fig. 4 reads 5.54 mV) |
| Dip (100 µF, ESR 0.3 Ω + 0.1 µF) | 10 mV | 10.1 mV | The text value is the LTspice reading (ESR 0.3 Ω is an assumption) |
| Average of VL | 5 V − about 25 mV | 4.976 V | Agrees |

</details>

The peak height of Fig. 4 equals the formula that averages a square-wave current with a time constant of 220 µs (49 mV × tanh(100 µs ÷ (4 × 220 µs)) ≈ 5.5 mV).

## Sources

Original work.

See also: [Bypass capacitor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バイパスコンデンサ), [Decoupling capacitor (Wikipedia)](https://en.wikipedia.org/wiki/Decoupling_capacitor), [Equivalent series resistance (Wikipedia)](https://en.wikipedia.org/wiki/Equivalent_series_resistance)
