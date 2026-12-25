---
book: circuits
chapter: 4
id: 4-6
title: Integrator
tier: 100
board: BB
source: 自作
ja: 848b4b63c3accf805b98a45a8c958a1c941d5e67
---

# 4-6 Integrator

Replace the feedback resistor of the inverting amplifier of 4-3 with a capacitor and the output carries the input
integrated over time (the input voltage summed up over time, which corresponds to the area under the graph).
While the input stays constant, the output keeps moving at a constant slope. The easiest way to see it is to feed in a square wave:
a **triangle wave** that rises and falls in straight lines comes out. In this exercise you check this on the oscilloscope.
An ideal integrator keeps amplifying even DC, so a practical circuit adds one leak resistor to keep it from running away.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/06-integrator.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Integrator
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 2,3
  V1: square 3,3 3,5 1
  G2: ground 3,5
  Rin: resistor 3,3 6,3 10k
  Cf: capacitor 6,2 9,2 100n
  Rbleed: resistor 6,1 9,1 1M
  Rbias: resistor 7,5 7,6 10k
  GBias: ground 7,6
  U1: opamp 8,4 +down
  OUT: port 10,4
points:
  vp: 1,1
  vm: 1,5
  mid: 1,3
wires:
  - mid -- 2,3
  - 6,3 |- U1.-
  - 7,5 |- U1.+
  - 6,1 -- 6,2 -- 6,3
  - 9,1 -- 9,2 -- 9,4
  - U1.out -- 9,4 -- 10,4
style:
  grid: on
spice:
  U1: vp=5 vn=-5
```

</details>

- VP and VN on the left are the ±5 V supply for the op amp. They are made with V+ and V− of the AD3 Supplies, as in 4-1
- V1 is a 1 kHz **square wave** with amplitude ±1 V. **Cf (the feedback capacitor) works with Rin to
  integrate.** The − input is a virtual ground (4-3), so the current Vin/Rin through Rin charges Cf as it is, and
  Vout = −(1/RinCf) ∫Vin dt. The integral of a square wave is a straight line (a triangle wave)
- **Rbleed (1 MΩ) is a leak resistor in parallel with Cf.** An ideal integrator keeps integrating even the DC
  component, and the output sticks at the supply voltage (even a tiny DC such as the input bias current of the op amp or
  the offset voltage (a small DC shift that appears at the output even with zero input) cannot be ignored once it is integrated over time).
  With Rbleed in place, the circuit stays an inverting amplifier with a gain of Rbleed/Rin (= 100) for DC,
  and the runaway stops. For 1 kHz AC, Rbleed
  (1 MΩ) is much larger than Cf (1.6 kΩ at 1 kHz), so it does not disturb the integration
- **Rbias (10 kΩ) compensates the bias current of the + input.** With nearly the same value as Rin (10 kΩ),
  the input bias current of the LM358 makes the same voltage drop at both the + and − inputs,
  and the offset errors cancel

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/06-integrator.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard
# Top rails: +5V (red) and GND (blue). Bottom blue rail: −5V (V−). The bottom red rail is not used
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies ±5V, W1)
    pins: [V+, GND, V-, W1]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [2+, 2-, 1-, 1+]
  U1: dip8 @ e10 LM358
  Cf: capacitor g11 g7 100n cap=above:-1,0
  Rbleed: resistor i11 i7 1M cap=below:-1.5,0
  Rin: resistor h11 h18 10k cap=below:2.2,0
  Rbias: resistor g12 g14 10k cap=above:3,0
wires:
  - AD3.V+ -- +t1 red
  - AD3.GND -- -t2 black
  - AD3.V- -- -b3 blue
  - AD3.W1 -- g18 yellow
  - SC.1+ -- j18 orange
  - SC.2+ -- j10 green
  - SC.1- -- j14 black
  - SC.2- -- i14 black
  - h7 -- h10 green
  - +t10 -- a10 red
  - j13 -- -b13 blue
  - f14 -- -t14 black
notes:
  - text below: Top red +5V, top blue GND, bottom blue −5V (V−)
```

</details>

- In Fig. 2, the AD3 Supplies (V+, V−) correspond to VP and VN in Fig. 1, and W1 to V1 (the square wave). The rails are split as in 4-2
  (the bottom blue rail is −5 V, not GND). One op amp and the resistor currents draw a few mA, within the rough guide for the USB-powered Supplies (1 W for both rails, 200 mA at 5 V)
- W1 (yellow) goes to column 18. Rin (10 kΩ) takes it from column 18 to IN− (pin 2, column 11) (`h18` to `h11`)
- The two feedback parts go from IN− (column 11) to column 7 on the left. Cf (100 nF) is `g11` to `g7`, and Rbleed (1 MΩ) is `i11` to `i7` (in parallel).
  Column 7 is connected to the output (pin 1, column 10) by the short green wire `h7 → h10`
- Rbias (10 kΩ) goes from IN+ (pin 3, column 12) to column 14. Column 14 goes to GND through the black wire `f14 → -t14`
- The Scope is drawn as a separate box below the breadboard. 1+ (orange) goes to column 18, the input (`j18`), and 2+ (green) to column 10, the output (`j10`). 1− and 2− (black) go to column 14, GND (`j14`, `i14`).
  The pins of the box are in the order of the columns they go down to (2+, 2−, 1−, 1+), so the wires do not cross
- Pin 8 (column 10) goes to +5 V through `+t10 → a10`, and pin 4 (column 13) to −5 V through `j13 → -b13`

## Instrument settings

Use the Analog Discovery 3 (AD3) Scope as the oscilloscope. This exercise looks at the shape and slope of a 1 kHz square wave and triangle wave, far lower than 10 MHz.
W1 is a 1 kHz square wave with amplitude 1 V (offset 0 V). Put Scope CH1 on the input and CH2 on the output, and trigger on the rising edge of CH1 at 0 V.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Square, 1 kHz, amplitude 1 V, offset 0 V, duty cycle 50 % |
| Scope CH1 (input, column 18) | DC, 500 mV/div |
| Scope CH2 (output, column 10) | DC, 200 mV/div |
| Time | 200 µs/div (two periods of 1 kHz) |
| Trigger | CH1, rising edge, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/06-integrator.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input square wave (CH1), output triangle (CH2)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: square 1kHz 1V, range: 500mV/div}
ch2: {wave: "ch1 | integrate 1ms | invert", range: 200mV/div}
cursors: [50us, 450us]
measure: [vpp, freq]
```

</details>

In Fig. 3, CH1 is at 500 mV/div and CH2 at 200 mV/div. CH1 is a 2 Vpp (4 divisions) square wave and CH2 a 0.5 Vpp (2.5 divisions) triangle wave.
During the half period when the square wave is High (0–500 µs), the output falls in a straight line, and while it is Low the output rises. With the cursors at 50 µs and 450 µs, CH1 stays at 1 V and CH2 goes from +0.2 V to −0.2 V. ΔV (Δ is delta) = −0.4 V divided by 400 µs gives a slope of −1 V/ms, which agrees with the table below.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (one of two in the package) | LM358 |
| Rin | Resistor (input) | 10 kΩ |
| Cf | Ceramic capacitor (integration, feedback) | 100 nF |
| Rbleed | Resistor (DC leak, prevents runaway) | 1 MΩ |
| Rbias | Resistor (bias current compensation of the + input) | 10 kΩ |
| — | Signal source | 1 kHz, square wave, amplitude ±1 V |
| — | Power supply | ±5 V (AD3 Supplies; V+ = +5 V, V− = −5 V) |
| — | Instrument | AD3 W1 (signal source) and Scope 1+/2+ (input and output) |

## Values to check

The signal generator is W1 of the AD3 (a 1 kHz, ±1 V square wave). Put Scope CH1 on the input (column 18) and CH2 on the output (column 10),
and overlay them on the same time base (Fig. 3). The values in the table are calculated. Slope = Vin / (Rin×Cf). RinCf = 10 kΩ × 100 nF = 1 ms.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Output slope (half period with Vin = +1 V) | about −1 V/ms | −Vin / (RinCf). While the square wave is High, the output falls in a straight line |
| Voltage change over a half period (half of 1 kHz, 0.5 ms) | about 0.5 V | slope × time of the half period |
| Output waveform | triangle wave, amplitude about ±0.25 V (0.5 Vpp) | The integral of a square wave is a triangle wave (with the sign inverted) |
| With Rbleed removed | the output sticks near one of the supply voltages | The DC leak keeps being integrated until the output saturates (the weak point of an integrator) |

Raising the frequency of the square wave makes the triangle wave smaller (the slope is the same, but the half period
is shorter). Lowering it makes the amplitude larger, and the peaks are more easily clipped by the supply voltage.
The circuit works as an integrator only at frequencies well above 1/(2π (pi) × 1 MΩ × 100 nF) ≈ 1.6 Hz, set by Rbleed and Cf.
The smaller Rbleed is made to hold down the low-frequency gain, the higher this lower limit goes. Ease of stopping the runaway and the
range of frequencies that can be integrated are a trade-off.

## Verification with LTspice

`sim/06-integrator.cir` runs Fig. 1 as a transient analysis (a 1 kHz, ±1 V square wave; 20–30 ms is read).
The op amp is a simple one-pole model (GBW 1 MHz, SR 0.3 V/µs). It is an **assumption** modeled on the LM358, without input bias current or offset, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Output slope (half period with V<sub>in</sub> = +1 V) | about −1 V/ms | −0.999 V/ms | Match |
| Output amplitude | about 0.5 Vpp | 0.503 Vpp | Match |
| Output center | around 0 V | after 20 ms, on its way back from −0.24 V to 0 (time constant R<sub>bleed</sub>C<sub>f</sub> = 0.1 s) | A DC shift right after start-up. Thanks to Rbleed it dies away with a time constant of 0.1 s |

</details>

## Sources

Original work.

See also: [Integrator circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/積分回路), [Op amp integrator (Wikipedia)](https://en.wikipedia.org/wiki/Op_amp_integrator), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf)
