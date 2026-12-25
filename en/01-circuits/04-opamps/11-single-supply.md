---
book: circuits
chapter: 4
id: 4-11
title: Using a single supply — virtual GND, rail-to-rail
tier: 100
board: BB
source: 自作
era: 今
ja: af107e87c30a2e41da8ce8131ac3759d926200b3
---

# 4-11 Using a single supply — virtual GND, rail-to-rail

Exercises 4-1 to 4-10 all made a ±5 V **dual supply** with the AD3 Supplies (V+, V−). In real projects
you often have only a **single supply**, such as USB 5 V or one battery. An AC signal swings across 0 V,
so with a single supply as it is, the negative half is cut off.
Make a **virtual GND** (a new reference point at half the supply voltage) and
circuits for a dual supply work almost unchanged. In this exercise you rebuild the non-inverting amplifier of 4-2 on a 5 V single supply and
check that the output swings around 2.5 V. "Rail-to-rail" in the title means an op amp whose output (and input) swings
from one end of the supply (the rails, 0 V and 5 V) to the other. It is covered in the second half.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/11-single-supply.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Single supply, virtual GND (two halves of an LM358)
parts:
  V1: vsource vcc gnd 5
  G1: ground gnd
  R1: resistor 4,6 4,8 10k
  R2: resistor 4,8 4,10 10k
  GR2: ground 4,10
  Cbyp: ecap 6,8 6,10 10u
  GCbyp: ground 6,10
  U1: opamp 9,8.21 +up
  V2: sine 2,2 2,4 0.3
  G2: ground 2,4
  Cin: capacitor 2,2 4,2 1u
  Rbias: resistor 5,2 5,4 100k
  U2: opamp 9,2.21 +up
  Rg: resistor 8,5 8,4 10k
  Rf: resistor 8,4 11,4 10k
  OUT: port 12,2.21
points:
  vcc: 2,6
  gnd: 2,8
wires:
  - vcc -- 4,6
  - 4,8 -- 6,8 -| U1.+
  - 8,9 |- U1.-
  - 8,9 -- 10,9 -- 10,8.21
  - U1.out -- 10,8.21 -- 10,5
  - 5,4 -- 5,5 -- 8,5 -- 10,5
  - 4,2 -- 5,2 -| U2.+
  - 8,4 |- U2.-
  - 11,4 -- 11,2.21
  - U2.out -- 11,2.21 -- 12,2.21
style:
  grid: on
spice:
  U1: vp=5 vn=0
  U2: vp=5 vn=0
```

</details>

- The lower half of Fig. 1 makes the virtual GND and the upper half amplifies.
  **R1 and R2 (10 kΩ each) are a voltage divider that makes Vcc/2 = 2.5 V, and U1 is a
  voltage follower that buffers it.** Cbyp (10 µF) suppresses noise at the divider point.
  This is the **virtual GND**. From here on, signals treat this 2.5 V as "0 V"
- V2 (0.3 V, AC) is a signal source referenced to the real GND (think of a microphone or the output of a signal generator).
  **Cin (1 µF) blocks the DC, and then Rbias (100 kΩ) lifts the signal to the virtual GND**.
  The signal now swings ±0.3 V around 2.5 V and fits inside the single supply
- U2 is a non-inverting amplifier (gain = 1 + Rf/Rg = 2). **Rg goes to the virtual GND, not to GND.**
  That is the difference from the dual-supply version (4-2). The output swings in the range 2.5 V ± 0.6 V (1.9–3.1 V)
  and reaches neither Vcc (5 V) nor GND (0 V)
- **The LM358 is not rail-to-rail.** Its output goes down close to GND,
  but on the + side it tops out about 1.5 V below Vcc (about 3.5 V here).
  A 5 V single supply leaves little headroom, so the signal source amplitude is held at 0.3 V instead of
  0.5 V to keep the output (3.1 V at most) below 3.5 V. Even so the upper
  headroom is only 0.4 V, and a greedy amplitude clips at once. To swing
  right to the rails, change to a **rail-to-rail input/output CMOS op amp such as the MCP6002**
  (the standard choice for today's low-voltage circuits)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/11-single-supply.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard
# Top rails: +5V (red) and GND (blue). Bottom rails also red +5V, blue GND (bridged by the wires at columns 1 and 4 on the left)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies 5V, W1)
    pins: [V+, GND, W1]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 2+, 1-, 2-]
  U1: dip8 @ e10 LM358
  R1: resistor j12 +b12 10k
  R2: resistor j14 -b14 10k
  Cbyp: capacitor/electrolytic h14(+) h17(-) 10u v=16V
  Rbias: resistor b13 b8 100k
  Rg: resistor d12 d8 10k cap=left
  Cin: capacitor d13 d16 1u
  Rf: resistor d17 d20 10k cap=above:1,0
wires:
  - AD3.V+ -- +t2 red
  - AD3.GND -- -t3 black
  - +t1 -- +b1 red
  - -t4 -- -b4 black
  - AD3.W1 -- a22 yellow
  - b22 -- b16 yellow
  - SC.1+ -- e16 orange
  - SC.2+ -- e20 green
  - SC.1- -- -b26 black
  - SC.2- -- -b27 black
  - g10 -- g11 green
  - h10 -- c8 green
  - g12 -- g14 orange
  - a11 -- a20 green
  - c12 -- c17 orange
  - +t10 -- a10 red
  - j13 -- -b13 black
  - j17 -- -b17 black
notes:
  - text below: Top and bottom, red rail +5V, blue rail GND (single supply, no −5V)
```

</details>

- In Fig. 2, the AD3 Supplies V+ (+5 V) corresponds to V1 (single supply) in Fig. 1 and W1 to V2 (signal source). V− is not used.
  V+ goes to the top red rail and GND to the top blue rail. A red wire at column 1 and a black wire at column 4 bridge them to the bottom rails. The current is around 5 mA without an LED, within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)
- Both amplifiers of one LM358 are used. **The amplifier on the lower-block side (pins 1–3) is U1 (virtual GND), and the one on the upper-block side (pins 5–7) is U2 (amplifier).** U1 and U2 of Fig. 1 are one IC on the breadboard
- **Virtual GND**: the midpoint of R1 (10 kΩ, from column 12 to the bottom red rail +5 V) and R2 (10 kΩ, from column 14 to the bottom blue rail GND) is joined by `g12 → g14`
  and goes to the + input of U1 (pin 3, column 12). Cbyp (10 µF) sits between column 14 (+) and column 17 (−, to GND by `j17 → -b17`). The output (pin 1, column 10) returns to the − input by `g10 → g11` (follower).
  Pin 4 (column 13) goes to GND by `j13 → -b13`, and pin 8 (column 10) to +5 V by `+t10 → a10`
- The green wire `h10 → c8` takes the virtual GND output (column 10) up to column 8 of the upper block. Rbias (100 kΩ, row b) sits between column 8 and the + input of U2 (pin 5, column 13), and Rg (10 kΩ, row d) between column 8 and the − input of U2 (pin 6, column 12)
- Cin (1 µF) runs from column 13 of the + input to column 16. W1 (yellow) goes to column 22 (`a22`), and the yellow wire `b22 → b16` takes it to column 16 (so that it does not cross the green output wire). Rf (10 kΩ, `d17`–`d20`) sits between the − input (to column 17 by the orange wire `c12 → c17`) and the output (to column 20 by the green wire `a11 → a20`)
- Scope 1+ (orange) goes to column 16 of the input (`e16`), and 2+ (green) to column 20 of the output (`e20`). 1− and 2− (black) go to the bottom blue rail (GND)

## Instrument settings

Use the Analog Discovery 3 (AD3) Scope as the oscilloscope. This exercise looks at the amplitude and center voltage of a 1 kHz sine wave, far lower than 10 MHz.
W1 is a 1 kHz sine wave with amplitude 0.3 V (offset 0 V, referenced to GND). Put Scope CH1 on the input (the input side of Cin) and CH2 on the output, **both DC coupled**.
Trigger on the rising edge of CH2 at 2.5 V.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Sine, 1 kHz, amplitude 0.3 V, offset 0 V |
| Scope CH1 (input, column 16) | DC, 100 mV/div. Put 0 V on the center line |
| Scope CH2 (output, column 20) | DC, 500 mV/div. Set the offset to −2.5 V to put 2.5 V on the center line |
| Time | 200 µs/div (two periods of 1 kHz) |
| Trigger | CH2, rising edge, 2.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/11-single-supply.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input (CH1) at 0 V, output (CH2) at 2.5 V ±0.6 V
time: 200us/div
trigger: ch2 rising 2.5V
ch1: {wave: sine 1kHz 0.3V, range: 100mV/div}
ch2: {wave: sine 1kHz 0.6V offset 2.5V, range: 500mV/div, position: -5div}
cursors: [250us, 750us]
measure: [vmax, vmin]
```

</details>

In Fig. 3, CH1 at 100 mV/div is 0.6 Vpp (6 divisions, input, centered at 0 V), and CH2 at 500 mV/div is 1.2 Vpp (about 2.4 divisions, output, centered at 2.5 V). For CH2 the Scope offset is set to −2.5 V, which puts the 2.5 V line at the center of the screen.
With the cursors on the peak (X1, 250 µs) and the trough (X2, 750 µs), CH2 reads 3.1 V and 1.9 V ("1.9–3.1 V" in the table).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, U2 | Op amp (both amplifiers of one LM358) | LM358 |
| R1, R2 | Resistors (virtual GND divider) | 10 kΩ each |
| Cbyp | Electrolytic capacitor (noise suppression for the virtual GND) | 10 µF |
| Cin | Ceramic capacitor (blocks the DC of the signal) | 1 µF |
| Rbias | Resistor (lifts the signal to the virtual GND) | 100 kΩ |
| Rg | Resistor (sets the gain, on the virtual GND side) | 10 kΩ |
| Rf | Resistor (feedback) | 10 kΩ |
| — | Signal source | 0.3 V, AC (referenced to GND) |
| — | Power supply | single supply 5 V (V+ of the AD3 Supplies) |
| — | Instrument | AD3 W1 (signal source) and Scope 1+/2+ (input and output) |

## Values to check

The V+ (5 V) of the Analog Discovery is fine as the power supply. Measure DC with a multimeter referenced to GND. For the output amplitude,
feed W1 (1 kHz sine wave, amplitude 0.3 V) and look on the oscilloscope. Set the oscilloscope to DC coupling and check that the output swings around 2.5 V.
The values in the table are calculated. Virtual GND = Vcc/2 = 2.5 V. Gain = 1 + Rf/Rg = 2.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Virtual GND (U1 output) | 2.5 V | Vcc/2, the buffered value of the R1 = R2 divider |
| DC voltage at the + input of U2 | 2.5 V | Cin and Rbias lift it to the virtual GND |
| DC voltage at the output (no signal) | 2.5 V | The virtual GND becomes the reference point as it is |
| Output amplitude | ±0.6 V (range 1.9–3.1 V) | 0.3 V × gain 2, swinging around the virtual GND |
| Headroom to Vcc and GND | 0.4 V above, 1.9 V below | The upper headroom is up to the LM358 output limit (Vcc − 1.5 V ≈ 3.5 V). On a 5 V single supply the upper side is tight and the amplitude cannot be made larger |

If you only change the supply of the circuit of 4-2 to a 5 V single supply, the + input is still pulled by Rb to GND (0 V, the bottom end of the single supply),
so the negative half of the signal is cut and the waveform is squashed. **Going to a single supply means fixing not only the supply but also how GND is taken.**
That is the point of this exercise.

## Verification with LTspice

`sim/11-single-supply.cir` runs Fig. 1 as a transient analysis (5 V single supply, 1 kHz, 0.3 V). The op amp is a simple one-pole model
(the output tops out at V+ − 1.5 V and GND + 0.1 V). It is an **assumption** modeled on the LM358, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Virtual GND (U1 output) | 2.5 V | 2.500 V | Match |
| DC at the + input of U2 | 2.5 V | 2.500 V | Match |
| DC at the output (no signal) | 2.5 V | 2.499 V | Match |
| Output range (0.3 V × 2) | 1.9–3.1 V | 1.900–3.099 V | Match |
| Upper headroom | 0.4 V | 0.40 V (up to 3.5 V) | Match |

</details>

## Sources

Original work.

See also: [Microchip MCP6002 datasheet](https://ww1.microchip.com/downloads/en/DeviceDoc/MCP6001-1R-1U-2-4-1-MHz-Low-Power-Op-Amp-DS20001733L.pdf), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf), [Operational amplifier (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/オペアンプ)
