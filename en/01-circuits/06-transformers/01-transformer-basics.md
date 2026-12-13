---
book: circuits
chapter: 6
id: 6-1
title: Transformer basics — step-up, step-down and isolation with low-voltage AC
tier: 50
source: 自作
board: BB
ja: 34ca4359a6993a944e371ec5d0a26b092d7018d5
---

# 6-1 Transformer basics — step-up, step-down and isolation with low-voltage AC

Check that a transformer raises an AC voltage with an amplitude of 1 V about 4 times, and that connected the other way
round it lowers the voltage to about 1/4.
A transformer is a part in which two windings are linked by an iron core. The side connected to the supply is called the
**primary** and the side that delivers the voltage is called the **secondary**. It raises or lowers the voltage in
proportion to the **turns ratio** (the ratio of the number of turns of the primary and secondary windings), while
electrically separating (isolating) the primary side from the secondary side. It is also inside the AC adapter of 5-1,
and it is a basic part of power supplies.

A transformer works only on AC, so instead of the default 5 V DC of this book, the 1 kHz sine wave of the Wavegen of the
AD3 is used as the supply (do not connect it to the mains, and do not use a mains transformer either).
The transformer is fixed as the ST-75, a small signal transformer (a SANSUI transformer made by Hashimoto Electric, the
type with lead wires). The values in the [catalog](https://akizukidenshi.com/goodsaffix/st.pdf) are: impedance
10 kΩ : 600 Ω (with a center tap), turns ratio 4.15:1, and DC resistance of the windings 420 Ω and 21 Ω (tolerance ±20 %).
This exercise calls the two windings the "10 kΩ winding" and the "600 Ω winding".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/circuit/01-transformer-basics.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Step-up transformer (CH1 primary, CH2 secondary)
parts:
  W1: sine 2,2 2,4 l=$\mathrm{W1}$
  M1: voltmeter 5,2 5,4 l=$\mathrm{CH1}$
  T1: transformer 8,3 ST-75
  R1: resistor 12,2 12,4 10k
  M2: voltmeter 15,2 15,4 l=$\mathrm{CH2}$
  G1: ground 2,4
wires:
  - 2,2 -- 5,2
  - 5,2 -| T1.A1
  - 2,4 -- 5,4
  - 5,4 -| T1.A2
  - 12,2 |- T1.B1
  - 12,4 |- T1.B2
  - 12,2 -- 15,2
  - 12,4 -- 15,4
notes:
  - text 7.2,4.5 small right: 600 Ω (white, green)
  - text 8.8,4.5 small left: 10 kΩ (red, green)
style:
  grid: on
  pitch: 0.9
```

</details>

- W1 is the Wavegen of the AD3 (sine wave, 1 kHz, amplitude 1 V). The 600 Ω winding of T1 (A1 = white, A2 = green) is
  used as the primary and driven by W1. The center tap (black) of the 600 Ω winding is not used
- The secondary is the 10 kΩ winding (B1 = red, B2 = green). From the turns ratio of 1:4.15, an amplitude of 4.15 V appears
- R1 (10 kΩ) is the load on the secondary side. First look at the voltage set by the turns ratio without R1, then plug
  in R1 and see how much the voltage falls
- 1 kHz was chosen because it is in the middle of the band in which an audio transformer works. If you go down to a few
  tens of Hz, the reactance of the winding falls, the current that magnetizes the core grows, and the waveform distorts
- The turns ratio of 4.15 is close to the square root of the impedance ratio, √(10 kΩ / 600 Ω) = 4.08. Impedance changes
  with the square of the turns ratio

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/breadboard/01-transformer-basics.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Transformer and AD3 (CH1 primary, CH2 secondary)
# The four lead wires of the transformer plug straight into breadboard holes. The rails are not used
board: half
parts:
  WG:
    type: device
    at: top
    label: AD3 (Wavegen W1 and GND)
    pins: [W1, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 1-, 2+, 2-]
  T1: transformer h5(A1) h8(A2) h13(B1) h16(B2) ST-75
  R1: resistor f13 f16 10k
wires:
  - WG.W1 -- a5 yellow
  - WG.GND -- a8 black
  - e5 -- f5 yellow
  - e8 -- f8 black
  - SC.1+ -- j5 blue
  - SC.1- -- j8 black
  - SC.2+ -- j13 green
  - SC.2- -- j16 black
notes:
  - text: Primary (5, 8) to W1, R1 on secondary (13, 16). T1 black (center tap) stays unplugged
```

</details>

- The ST-75 has five lead wires. The 600 Ω winding has white, black (center tap) and green, and the 10 kΩ winding has
  red and green, so there are two green wires. Check which green belongs to which winding with the resistance range of
  the multimeter (the green that reads about 420 Ω to red is the 10 kΩ winding, and the green that reads about 21 Ω to
  white is the 600 Ω winding)
- Plug white into `h5` (A1), the green of the 600 Ω winding into `h8` (A2), red into `h13` (B1) and the green of the
  10 kΩ winding into `h16` (B2). If the ends of the lead wires are too thick to plug in, or are stranded, solder a pin
  header or a solid wire to them first (check on the real part). Black (the center tap) connects to nothing. Wrap its
  end in insulating tape so that it does not touch the other wires
- W1 (yellow) goes to the column of the primary A1 (`a5`) and the GND (black) of the AD3 to the column of A2 (`a8`).
  Two short wires, `e5`–`f5` and `e8`–`f8`, carry them across the center groove to the transformer side. GND
  is the same point as the ground symbol G1 in Fig. 1, and puts the reference of Scope (the common ground) at a single
  place on the primary side
- The 1+ (blue) of Scope goes to the column of A1 (`j5`) and 1− (black) to the column of A2 (`j8`). 2+ (green) goes to
  the column of the secondary B1 (`j13`) and 2− (black) to the column of B2 (`j16`). R1 is plugged into `f13` and `f16`
  and connects to the secondary winding through the continuity of the same columns
- The Scope inputs of the AD3 are differential, and 1− and 2− are not tied together inside. Each pin is pulled down to
  the GND of the AD3 through about 1 MΩ (details in "Instrument settings" below). So even if you measure the primary and
  the secondary at separate points, the isolation of the transformer is not shorted inside the AD3. If you also connected
  GND to the secondary side, the GND of the AD3 would touch both windings and break the isolation, so connect it at one
  place on the primary side only
- There is no wiring anywhere between the primary (columns 5 and 8) and the secondary (columns 13 and 16). This is what
  isolation looks like
- The voltage is at most an amplitude of 5 V and the power in R1 is 1 mW or less, so a breadboard and a 1/4 W resistor
  are enough

## Instrument settings

The instruments are Wavegen and Scope of the Analog Discovery 3 (1+/1− = primary, 2+/2− = secondary). You compare the size
and shape of the AC waveforms of the primary and secondary side by side.
Some multimeters do not read correctly at 1 kHz on the AC voltage range, so read the voltages with the Measurements of Scope.

| Item | Setting |
| --- | --- |
| Wavegen W1 | Sine, 1 kHz, amplitude 1 V, offset 0 V |
| Scope CH1 and CH2 | 2 V/div (the same scale on both, to compare them by height) |
| Time base | 200 µs/div (2 cycles) |
| Trigger | CH1 rising, 0 V |

The output of W1 is limited to ±5 V and 30 mA. The current of W1 in this exercise stays within a few mA (table below).
The pin inputs on the AD3 body are DC coupled only, but the wave in this exercise is AC with no DC component, so it is
centered on 0 V as it is.

The reason you can measure the primary and secondary at separate points lies in how the inputs of the AD are built.
In the input circuit of the AD2 reference manual (Figure 3 in §2.1), each of the four pins 1+, 1−, 2+ and 2− is pulled
down to the GND of the AD through its own divider of resistors and a capacitor (820 kΩ + 200 kΩ + 20 kΩ, about
1 MΩ ‖ 24 pF in total). The [specifications of the AD3](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(Analog Discovery 3 Specifications) also give the inputs as differential, the input range as ±25 V with respect to GND,
and the input impedance as 1 MΩ ‖ 24 pF. So 1− and 2− are not tied directly (they are about 2 MΩ apart through GND), but
they are not floating from GND either.

With the connection of this exercise, B1 and B2 of the secondary connect to the GND of the AD3 through about 1 MΩ each
(through 2+ and 2−). The two 1 MΩ are in parallel as seen from GND, so the secondary side connects to GND through about
0.5 MΩ. This does not short the isolation of the transformer, but the secondary side is not completely floating either.
The potentials of the two ends of the secondary settle, where the two 1 MΩ balance, at about ±2.1 V with respect to GND
(each is half of the 4.15 V amplitude), which is inside the input range of ±25 V.
The 2 MΩ across the two ends of the secondary is large enough compared with the 10 kΩ of R1 that it does not change the reading.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/scope/01-transformer-basics.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 No R1 — CH2 (secondary) is 4.15x CH1, in phase
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 2V/div}
ch2: {wave: sine 1kHz 4.15V, range: 2V/div}
measure: [vpp, rms, freq]
```

</details>

Fig. 3 is the screen without R1, drawn for an ideal transformer with a turns ratio of 1:4.15.
The readings are 2.00 Vpp and 0.707 V for CH1 and 8.30 Vpp and 2.93 V for CH2, which agree with the table below.
The catalog gives red and white as the same polarity, so if you plug the wires in as in Fig. 2, CH2 moves in the same
direction as CH1. If it comes out in the opposite direction, the two lead wires of the secondary are simply the other way
round from the figure, and nothing is broken (swap them and it moves in the same direction).

## Values to check

The values in the table are calculated values obtained from the turns ratio and DC resistance in the catalog, and they
were not measured on a real part. The tolerance of the DC resistance is ±20 %, so the values with R1 plugged in are a
rough guide. Read the voltages with the Measurements of Scope. Measure the resistance of the windings and the continuity
between the primary and the secondary with a multimeter, after you remove all the wires of the AD3.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Voltage of the primary (A1-A2) | amplitude 1 V (2.00 Vpp, 0.707 V RMS) | The primary is the same as W1 |
| Voltage of the secondary (B1-B2), without R1 | amplitude 4.15 V (8.30 Vpp, 2.93 V RMS) | Stepped up 4.15x, following the turns ratio |
| Voltage of the secondary, R1 = 10 kΩ | amplitude about 3.85 V (about 7.7 Vpp). 3.79 to 3.91 V over the tolerance of the DC resistance | Under load it falls by about 7 %, the share of the winding resistances (21 Ω and 420 Ω) |
| Current of the secondary (R1 = 10 kΩ) | amplitude about 0.38 mA (= 3.85 V / 10 kΩ) | |
| Current of the primary (R1 = 10 kΩ) | amplitude about 1.6 mA | The currents are in inverse proportion to the turns ratio (4.15 times the voltage means 1/4.15 of the current). A real transformer adds the current that magnetizes the core (it flows even with no load). Its size is not in the catalog, so check it on the real part |
| Resistance of the windings (multimeter resistance range) | red-green 420 Ω, white-green 21 Ω (both ±20 %) | The 10 kΩ winding, which has more turns, has thinner and longer wire, so its resistance is larger |
| Resistance between the primary and the secondary (multimeter resistance range) | ∞ (no continuity) | The windings are linked only magnetically through the core and are not connected electrically (isolation) |

### Trying step-down

Move W1, 1+/1− and GND to the 10 kΩ winding (columns 13 and 16) and 2+/2− to the 600 Ω winding (columns 5 and 8), and
pull out R1. With the amplitude of W1 set to 4 V, an amplitude of 0.96 V (= 4 V / 4.15, 1.93 Vpp) appears on the 600 Ω
winding (turns ratio 4.15:1). One and the same transformer lets you try both step-up and step-down. What is fixed is the
turns ratio, and which winding serves as the primary depends on how you connect it.

## Verification with LTspice (not applicable)

The transformer in this exercise is treated with a model of an ideal transformer with a turns ratio of 4.15 plus only the
DC resistance of the windings. The numbers in the text were checked by arithmetic.
Step-up without R1 is 1 V × 4.15 = 4.15 V (8.30 Vpp, RMS value 4.15 / √2 = 2.93 V).
With R1 = 10 kΩ, the secondary side gives 10 kΩ / (10 kΩ + 420 Ω) = 0.960 times. The load seen from the primary side is
(10 kΩ + 420 Ω) / 4.15² = 605 Ω, and the divider with 21 Ω gives 605 / 626 = 0.966 times. Together, 4.15 V × 0.960 × 0.966 = 3.85 V.
The secondary current is 3.85 V / 10 kΩ = 0.385 mA, and the primary current is 1 V / 626 Ω = 1.60 mA (= 0.385 mA × 4.15).
Step-down is 4 V / 4.15 = 0.964 V.
The core loss and the magnetizing current have no values in the catalog, so they are not in the model.

## Sources

Original work. The values of the transformer are taken from the [catalog of the SANSUI ST series transformers](https://akizukidenshi.com/goodsaffix/st.pdf) (Hashimoto Electric).

See also: [Transformer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/変圧器), [Lessons In Electric Circuits Vol. II, Chapter 9 (Transformers)](https://www.ibiblio.org/kuphaldt/electricCircuits/AC/AC_9.html)
