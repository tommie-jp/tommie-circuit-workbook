---
book: circuits
chapter: 4
id: 4-9
title: Differentiator
tier: 100
board: BB
source: 自作
ja: d5461ca766243fe0f78856cea90e91ac7b61328c
---

# 4-9 Differentiator

The integrator of 4-6 had an input resistor and a feedback capacitor. Put **a capacitor on the input side and
a resistor in the feedback** instead and you get a differentiator, which does the opposite. The output is a voltage proportional to the change of the input over time (its slope).
The easiest way to see it is to feed in a triangle wave: a **square wave** comes out, whose voltage switches
for each stretch where the slope is constant. In this exercise you check this on the oscilloscope.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/09-differentiator.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Differentiator
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 2,3
  V1: triangle 3,2 3,4 1
  G2: ground 3,4
  Rs: resistor 3,2 5,2 1k
  Cin: capacitor 5,2 7,2 100n
  Rf: resistor 7,1 10,1 7.5k
  U1: opamp 9,3 +down
  G3: ground 8,4
  OUT: port 11,3
points:
  vp: 1,1
  vm: 1,5
  mid: 1,3
wires:
  - mid -- 2,3
  - 7,2 |- U1.-
  - 8,4 |- U1.+
  - 7,2 -- 7,1
  - 10,1 -- 10,3
  - U1.out -- 10,3 -- 11,3
style:
  grid: on
spice:
  U1: vp=5 vn=-5
```

</details>

- VP and VN on the left are the ±5 V supply for the op amp. They are made with V+ and V− of the AD3 Supplies, as in 4-1
- V1 is a 1 kHz **triangle wave** with amplitude ±1 V. Cin (100 nF) sends an AC current to the − input,
  and the feedback through Rf (7.5 kΩ) turns it into a voltage: Vout = −Rf×Cin×(dVin/dt).
  A triangle wave has a constant slope, so its derivative is a **square wave**
- **Rs (1 kΩ, in series before Cin)** is the difference from an ideal differentiator. In an ideal differentiator the gain
  keeps growing as the frequency rises, so it picks up even high-frequency noise
  (the opposite weak point of the integrator). With Rs in place, the gain at high frequencies tops out at Rf/Rs
  (= 7.5), and the circuit becomes robust against noise
- The corner frequency set by Rs and Cin (the frequency where the gain changes to its ceiling) is 1/(2πRsCin) (π is pi) ≈ 1.6 kHz.
  The 1 kHz signal is below it, so the circuit works as a differentiator. In time, the time constant of Rs and Cin is
  1 kΩ × 100 nF = 0.1 ms, one fifth of the stretch with a constant slope (the half period, 0.5 ms). After the slope turns around, the output
  switches with a rounded edge in about 0.1 ms, and by the end of the stretch it is a constant voltage close to the ideal case. **Rf is
  7.5 kΩ.** With 10 kΩ the output would swing to ∓4 V, beyond the output limit of the LM358
  on a ±5 V supply (Vcc − 1.5 V ≈ +3.5 V)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/09-differentiator.svg)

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
    pins: [V+, GND, W1, V-]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 2+, 1-, 2-]
  U1: dip8 @ e10 LM358
  Rs: resistor i4 i7 1k
  Cin: capacitor j7 j11 100n
  Rf: resistor j15 j18 7.5k
wires:
  - AD3.V+ -- +t1 red
  - AD3.GND -- -t2 black
  - AD3.V- -- -b24 blue
  - AD3.W1 -- g4 yellow
  - SC.1+ -- h4 orange
  - SC.2+ -- i10 green
  - SC.1- -- j12 black
  - SC.2- -- j19 black
  - h11 -- h15 orange
  - g10 -- g18 green
  - -t19 -- f19 black
  - i19 -- i12 black
  - +t10 -- a10 red
  - j13 -- -b13 blue
notes:
  - text below: Top red +5V, top blue GND, bottom blue −5V (V−)
```

</details>

- In Fig. 2, the AD3 Supplies (V+, V−) correspond to VP and VN in Fig. 1, and W1 to V1 (the triangle wave). The rails are split as in 4-2
  (the bottom blue rail is −5 V, not GND). The current is a few mA, within the rough guide for the USB-powered Supplies (1 W for both rails, 200 mA at 5 V)
- W1 (yellow) goes to column 4. After Rs (1 kΩ, columns 4 to 7), Cin (100 nF, column 7 to column 11 of IN−) goes in series
- The feedback resistor Rf (7.5 kΩ) cannot go in next to the IC pins, so wires spread them out to the right. IN− (pin 2, column 11) goes by `h11 → h15`,
  and the output (pin 1, column 10) by `g10 → g18`. Rf goes between columns 15 and 18
- IN+ (pin 3, column 12) is carried to column 19 by the black wire `i12 → i19`, and column 19 is connected to GND (the top blue rail) through `-t19 → f19` (the wire goes around to the right of the feedback wires so it does not pass over the IC). Pin 8 (column 10) goes to +5 V through `+t10 → a10`, and pin 4 (column 13) to −5 V through `j13 → -b13`
- The Scope is drawn as a separate box below the breadboard. 1+ (orange) goes to column 4, the input (`h4`), and 2+ (green) to column 10, the output (`i10`). 1− (black) goes to column 12 of IN+ (`j12`) and 2− (black) to column 19 (`j19`), both GND. −5 V (blue) runs from V− of the AD3 down to the bottom blue rail at column 24

## Instrument settings

Use the Analog Discovery 3 (AD3) Scope as the oscilloscope. This exercise looks at the shape of a 1 kHz triangle wave and square wave, far lower than 10 MHz.
W1 is a 1 kHz triangle wave with amplitude 1 V (offset 0 V). Put Scope CH1 on the input and CH2 on the output, and trigger on the rising edge of CH1 at 0 V.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Triangle, 1 kHz, amplitude 1 V, offset 0 V, symmetry 50 % |
| Scope CH1 (input, column 4) | DC, 500 mV/div |
| Scope CH2 (output, column 10) | DC, 1 V/div |
| Time | 200 µs/div (two periods of 1 kHz) |
| Trigger | CH1, rising edge, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/09-differentiator.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input triangle (CH1), output square wave (CH2)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: triangle 1kHz 1V, range: 500mV/div}
ch2: {wave: "ch1 | hp 100us | gain -7.5", range: 1V/div}
cursors: [200us, 700us]
measure: [vpp, freq]
```

</details>

CH2 in Fig. 3 is an expected picture that includes the lag of Rs and Cin (time constant 0.1 ms). CH1 is a 2 Vpp (4 divisions) triangle wave, and CH2 is a waveform close to a square wave of about ±3 V, following the sign of the slope.
The trigger is where CH1 rises through 0 V (t = 0); the triangle wave peaks at 250 µs and bottoms at 750 µs. In the rising stretch (X1, 200 µs) CH2 is about −2.9 V, and in the falling stretch (X2, 700 µs) about +2.9 V. It does not reach the ideal ∓3 V because the switching is rounded with a time constant of 0.1 ms and has still not fully settled to 3 V in the middle of the stretch.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (one of two in the package) | LM358 |
| Rs | Resistor (high-frequency limit, against noise) | 1 kΩ |
| Cin | Ceramic capacitor (differentiation, input) | 100 nF |
| Rf | Resistor (feedback) | 7.5 kΩ |
| — | Signal source | 1 kHz, triangle wave, amplitude ±1 V |
| — | Power supply | ±5 V (AD3 Supplies; V+ = +5 V, V− = −5 V) |
| — | Instrument | AD3 W1 (signal source) and Scope 1+/2+ (input and output) |

## Values to check

The signal generator is W1 of the AD3 (a 1 kHz, ±1 V triangle wave). Put Scope CH1 on the input (column 4) and CH2 on the output (column 10),
and overlay them on the same time base (Fig. 3). The values in the table are calculated. Slope of the triangle wave = 4 × amplitude / period. RfCin = 7.5 kΩ × 100 nF = 0.75 ms.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Slope of the triangle wave (amplitude 1 V, period 1 ms) | 4000 V/s (4 V/ms) | 4 × 1 V / 1 ms |
| Output voltage (stretch with a constant slope) | about ∓3 V (−3 V while the triangle rises, +3 V while it falls) | −Rf×Cin×slope = −7.5 kΩ×100 nF×4000 V/s |
| Output waveform | close to a square wave (two levels, by the sign of the triangle's slope) | The switching is rounded by the time constant of Rs and Cin (0.1 ms). An ideal differentiator would switch instantly |
| With Rs removed | picks up high-frequency noise more easily | There is no corner any more, and the gain keeps growing in proportion to the frequency |

Integration (4-6) and differentiation (4-9) work in opposite ways, but **in practical circuits both add a protective part
in parallel or in series with the feedback element**. The integrator has a leak resistor in parallel
with the feedback capacitor, and the differentiator a limiting resistor in series with the input capacitor. Remember that with real parts the ideal equation alone
either runs away or picks up noise.

## Verification with LTspice

`sim/09-differentiator.cir` runs Fig. 1 as a transient analysis (a 1 kHz, ±1 V triangle wave).
The op amp is a simple one-pole model (GBW 1 MHz, SR 0.3 V/µs, the output tops out at V+ − 1.5 V and V− + 0.1 V). It is an **assumption** modeled on the LM358, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Output (stretch with a constant slope, R<sub>f</sub> = 7.5 kΩ) | about ∓3 V | ∓2.96 V (end of the stretch, just before the next turnaround) | Match |
| Average over the middle of the stretch with a constant slope (0.15–0.45 ms after the turnaround) | about ∓3 V | +2.58 V falling, −2.58 V rising | The rounding at the turnaround (R<sub>s</sub>C<sub>in</sub> = 0.1 ms) remains until the middle of the stretch |
| With R<sub>f</sub> = 10 kΩ | the output goes past 3.5 V and tops out | tops out at +3.5 V and −4.9 V | Match (the top is the value put in the model) |

</details>

## Sources

Original work.

See also: [Differentiator circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/微分回路), [Differentiator (Wikipedia)](https://en.wikipedia.org/wiki/Differentiator), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf)
