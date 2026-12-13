---
book: circuits
chapter: 6
id: 6-7
title: Saturation of an inductor
tier: 200
source: 自作
ja: 8efa727c45ea8fb773d6090d20f6cba8c017f268
---

# 6-7 Saturation of an inductor

When you put a constant voltage V across a coil, the current rises **in a straight line** as I = V × t / L (the slope
is V/L). In a coil with an iron or ferrite core, however, once the current passes a certain point the core cannot be
magnetized any further (**saturation**), and the inductance L suddenly becomes small. When L becomes small, the slope
V/L becomes large and the current **suddenly jumps up**. This is one of the reasons why coils break or MOSFETs burn in
switching power supplies (5-5, 6-6), and the "rated current" (saturation current) of a coil is set by this bend.

In this exercise, a 2N7000 puts 5 V for only a few tens of µs (µ is micro) across a coil of 80 turns on an FT37-43, and
you watch the waveform of the current on the oscilloscope. At first the current rises in a straight line, and the place
where the slope suddenly becomes larger after about 40 µs is saturation.

- **L at small current**: A<sub>L</sub> (350 nH/turn²) × 80² ≈ 2.2 mH (a rough guide for the FT37-43, ±25 %). Slope
  5 V / 2.2 mH ≈ 2.2 mA/µs
- **Rough guide for saturation**: the flux density B in the core grows in proportion to turns × current, and in the 43
  material it levels off at about 0.3 T (tesla) (rough guide). With 80 turns, L starts to fall from a little over 0.1 A
  (the LTspice model below)
- **What stops the current**: once the core saturates, only the resistance sets the current. R1 (15 Ω, Ω is ohm), RS
  (1 Ω) and the on resistance of the MOSFET hold the upper limit of the current to about 0.23 A (within the range of the
  2N7000 and the breadboard)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/circuit/07-inductor-saturation.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Watching saturation (L1 80 t on FT37-43, RS reads I)
parts:
  VCC: vcc 7,1 5V
  CB: ecap 5,1.5 5,3.5 470u
  G1: ground 5,3.5
  L1: inductor 7,1.5 7,3.5 2.4m
  DF: diode 9,3.5 9,1.5 1N4148
  R1: resistor 7,3.5 7,5 15
  M1: nmos 7,6 2N7000
  RS: resistor 7,7 7,8.5 1
  G2: ground 7,8.5
  RG: resistor 4,6 5.5,6 100
  RGS: resistor 6,6.5 6,8.5 10k
  G3: ground 6,8.5
  W1: square 3,6 3,8 l=$\mathrm{W1}$
  G4: ground 3,8
  M2: voltmeter 8.5,7 8.5,8.5 l=$\mathrm{CH2}$
  G5: ground 8.5,8.5
  M3: voltmeter 2,6 2,8 l=$\mathrm{CH1}$
  G6: ground 2,8
wires:
  - 7,1 -- 7,1.5
  - 5,1.5 -- 5,1
  - 5,1 -- 7,1
  - 7,1 -- 9,1
  - 9,1 -- 9,1.5
  - 7,5 -- M1.D
  - 7,5 -- 8,5
  - 8,5 -- 8,4
  - 8,4 -- 9,4
  - 9,4 -- 9,3.5
  - M1.S -- 7,7
  - 7,7 -- 8.5,7
  - 3,6 -- 4,6
  - 2,6 -- 3,6
  - 5.5,6 -- 6,6
  - 6,6 -- M1.G
  - 6,6 -- 6,6.5
style:
  grid: on
```

</details>

- L1 in Fig. 1 is a hand-wound coil of 80 turns on an FT37-43 (the value 2.4 mH is a rough guide at small current). R1
  is the resistor that sets the upper limit of the current
- M1 (2N7000) conducts only during the pulse of W1 (0/5 V) and puts about 5 V across L1. The voltage across RS (1 Ω) is
  the current (1 mV is 1 mA), and CH2 reads it
- DF (1N4148) lets the current of L1 escape to the power supply when the pulse ends and M1 turns off (the flyback diode
  of 6-2). CB (470 µF) is the reservoir of the power supply that delivers the 0.2 A during the pulse. V+ of the AD3 only
  makes up the average of a few mA
- CH1 is W1 (the pulse that drives the gate)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/breadboard/07-inductor-saturation.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (L1 is a hand-wound toroid)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  AD1:
    type: device
    at: bottom
    label: AD3 (Wavegen and Scope)
    pins: [2+, 1-, W1, 1+, 2-]
  CB: capacitor/electrolytic b3(+) b6(-) 470uF v=16V
  L1: inductor/toroid b10 b14 FT37-43 80t
  R1: resistor c14 c18 15
  DF: diode d18 d20 1N4148 cap=below:3,0
  M1: transistor h16 h17 h18 2N7000
  RS: resistor i16 i12 1
  RGS: resistor j17 -b17 10k cap=right
  RG: resistor g17 g22 100
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t30 -- -b30 black
  - +t3 -- a3 red
  - a6 -- -t6 black
  - +t10 -- a10 red
  - +t20 -- a20 red
  - e18 -- f18 white
  - j12 -- -b12 black
  - h22 -- h24 yellow
  - AD1.2+ -- j16 green
  - AD1.1- -- -b20 black
  - AD1.W1 -- j22 yellow
  - AD1.1+ -- j24 orange
  - AD1.2- -- -b26 black
```

</details>

Fig. 2 places CB, L1, R1 and DF in the upper block, and M1 with RS, RG and RGS in the lower block.

- The power comes from Supplies of the AD3 (V+ set to 5 V). It goes to the upper + rail and − rail, and the black wire
  in column 30 carries it on to the lower − rail as well
- Insert CB with + in column 3 (to the + rail) and − in column 6 (to the − rail). Insert L1 in column 10 (+ rail) and
  column 14, and R1 (`c14`–`c18`) leads on to column 18
- Insert DF with the anode in column 18 (drain) and the cathode in column 20 (+ rail)
- **With the flat face of the 2N7000 toward you, the pins are S, G, D from the left** (`h16`, `h17`, `h18`). The white
  wire takes D to column 18 above. S goes through RS (`i16`–`i12`) and from column 12 to the − rail
- Insert W1 (yellow) in `j22`, and RG (`g17`–`g22`) takes it to the gate. RGS stands from the gate to the − rail. The
  yellow wire `h22`–`h24` brings it out to column 24, and CH1 (1+, orange) goes into `j24`
- CH2 (2+, green) goes in the S column (`j16`). 1− and 2− go to the lower − rail
- **Breadboard limits**: the peak current is about 0.23 A, below the peak of 0.3 A for one hole. At 1 kHz with a width
  of 60 µs the duty cycle is 6 % (below the 10 % of the peak condition). The average current is about 10 mA

## Instrument settings

The oscilloscope is Scope of the AD3. This exercise looks at the shape of the current rise over a few tens of µs
(straight or bending), which is much slower than 10 MHz.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Pulse, 1 kHz, 0–5 V, width 60 µs (duty cycle 6 %). Start the width at 20 µs and widen it a little at a time up to 60 µs |
| Scope CH1 (W1, column 24) | DC, 2 V/div |
| Scope CH2 (top of RS, column 16) | DC, 50 mV/div (50 mA/div) |
| Time | 10 µs/div, trigger position 1 division from the left |
| Trigger | CH1, rising, 2.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/scope/07-inductor-saturation.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 L1 current (CH2) — straight to 40 µs, then saturates
time: 10us/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: "= 5V * step(t) * (1 - step(t - 60us))", range: 2V/div, position: -3div}
ch2: {wave: "= (2.095mV/1us*clip(t,0s,20us)+2.7mV/1us*clip(t-20us,0s,10us)+4.46mV/1us*clip(t-30us,0s,10us)+11.15mV/1us*clip(t-40us,0s,10us)+0.4mV/1us*clip(t-50us,0s,10us))*(1-step(t-60us))", range: 50mV/div, position: -3div}
cursors: [20us, 40us]
measure: [vmax]
notes:
  - text ch2 45us 169mV: Saturation steepens slope
```

</details>

Fig. 3 is an expected waveform drawn by joining the LTspice values (the current every 10–20 µs) with straight lines. It
is not a measurement. Cursor X1 (20 µs) reads about 42 mA and X2 (40 µs) about 114 mA. The slope over the first 20 µs is
2.1 mA/µs; if it stayed straight the current would be 84 mA at 40 µs, but it has risen to 114 mA. In the 10 µs from 40
to 50 µs it rises by 111 mA (slope 11 mA/µs, 5 times the first), and from 50 µs it sticks at the upper limit set by the
resistance (about 0.23 A). When the pulse ends the current of RS drops to 0, and the current of L1 returns to the power
supply through DF.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| L1 | Hand-wound toroidal coil (FT37-43) | 80 turns (0.2–0.3 mm enameled wire, in 2 layers). About 2.2–2.4 mH at small current (rough guide) |
| R1 | Resistor (upper limit of the current) | 15 Ω (1/4 W; the average power is a few tens of mW) |
| RS | Resistor (measures the current) | 1 Ω |
| M1 | N-channel MOSFET | 2N7000 |
| DF | Small-signal diode | 1N4148 |
| CB | Electrolytic capacitor (power supply reservoir) | 470 µF, 16 V |
| RG | Resistor | 100 Ω |
| RGS | Resistor | 10 kΩ |
| — | Power supply | 5 V (V+ of Supplies on the AD3) |
| — | Signal source and instruments | Wavegen W1 and Scope 1+/2+ of the AD3 |

## Values to check

| Measure | Expected value (LTspice) | What it shows |
| --- | --- | --- |
| Slope over the first 20 µs (CH2) | about 2.1 mA/µs (42 mA in 20 µs) | 5 V / L. From this L ≈ 2.4 mH |
| Current at 40 µs | about 114 mA (84 mA if straight) | Saturation has begun and the slope is larger |
| Slope from 40 to 50 µs | about 11 mA/µs (5 times the first) | L has fallen to about one fifth |
| Upper limit of the current (from 50 µs) | about 0.23 A | 5 V ÷ (R1 + RS + MOSFET + winding) |
| Peak with a W1 width of 20 µs / 40 µs | about 42 mA / 114 mA | As you widen the pulse, from some point the peak grows suddenly |
| Voltage drop of CB (width 60 µs) | about 12 mV | CB delivers the current of the pulse |

If you rewind the coil with 40 turns, L becomes one quarter (about 0.6 mH) and the slope 4 times larger, but the
saturation current doubles, and within the 0.23 A limit of this circuit saturation is hard to see. The more turns, the
larger L, but the smaller the current at which the core saturates (because turns × current sets it). When you choose
the coil of a switching power supply, check not only L but also that the peak of the current you pass is smaller than
the saturation current.

## Verification with LTspice

`sim/07-inductor-saturation.cir` runs a transient analysis with the width of W1 set to 20, 40, 60 and 80 µs, and the
current of the fourth pulse was read every 10 µs. The saturation of the core is expressed by a flux linkage equation
(N × A × B<sub>s</sub> × tanh(I/I<sub>0</sub>)). The cross-section and magnetic path length are the dimensions of the
FT37, and the initial permeability of 850 and B<sub>s</sub> of 0.29 T are rough guides for the 43 material. The 2N7000
is the same substitute model as in 2-17, and an internal resistance of 1 Ω for V+ of the power supply is also assumed.
None of these is measured. The bend of a real core may well differ from this model by a factor of about 2.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Match |
| --- | --- | --- | --- |
| L at small current | about 2.2 mH (rough guide from A<sub>L</sub>) | 2.41 mH (the model value; 20.3 mA at 10 µs gives 2.4 mH) | Agrees (within the ±25 % tolerance of A<sub>L</sub>) |
| Current at 20 µs / 40 µs | about 42 / 114 mA | 41.9 / 113.5 mA | The values in the text are the LTspice readings |
| Current at 50 µs | about 0.23 A | 0.225 A | Agrees |
| Upper limit of the current | about 0.23 A | 0.229 A | Agrees |
| Voltage drop of CB (width 60 µs) | about 12 mV | 11.7 mV | Agrees |

</details>

## Sources

Original work.

See also: [Magnetic saturation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/磁気飽和), [Saturation (magnetic) (Wikipedia)](https://en.wikipedia.org/wiki/Saturation_(magnetic))
