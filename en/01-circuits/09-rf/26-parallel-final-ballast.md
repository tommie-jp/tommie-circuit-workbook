---
book: circuits
chapter: 9
id: 9-26
title: Parallel Transmitter Final — Equalize the Current with Emitter Ballast Resistors (2N3866)
tier: 200
source: 自作
board: PF
ja: 9c842abc02882653ee9f3fa398a0241861b6b2e3
---

# 9-26 Parallel Transmitter Final — Equalize the Current with Emitter Ballast Resistors (2N3866)

> **All values come from simulation (LTspice) and were not measured on hardware.** The 2N3866 model is an assumption made from the rough guide of h<sub>FE</sub> 80, f<sub>T</sub> 500 MHz and C<sub>ob</sub> 3.5 pF,
> and the spread of h<sub>FE</sub> in real parts changes the operating point.

In a QRP transmitter, an output that one transistor cannot give is sometimes gained by **putting 2 transistors in parallel**. The rule for doing this is the
**emitter ballast resistor**: put one small resistor (here 22 Ω) in the emitter of each transistor so that **the current does not crowd into one transistor**.
In this exercise, run a class A amplifier stage of two paralleled 2N3866s (a TO-39 metal can for low-power transmitting, a standard in home-built radio) at 3.5 MHz,
and check that the current of each transistor divides equally, and that it does not crowd into one even when one is warmed.

- **Why the current crowds**: when the bases of 2 transistors are tied together, the base-emitter voltage V<sub>BE</sub> is the same. But the current that flows at the same V<sub>BE</sub>
  differs from transistor to transistor (the exponential curve seen in 2-2 shifts a little between parts), and moreover **V<sub>BE</sub> drops by about 2 mV when the temperature rises by 1 °C**.
  The transistor with more current gets hotter, and when it gets hotter its current rises further: this is **thermal runaway**, and the current gathers in one transistor and destroys it
- **What the ballast does**: with 22 Ω in the emitter, a transistor whose current rises gets a higher voltage across that 22 Ω, its V<sub>BE</sub> falls, and the current comes back
  (the same negative feedback as `RE` in 2-3). The 10 Ω in the base is a **base stopper** that stops parasitic oscillation, the standard practice for parallel transistors
- **How well it works**: warming one transistor by 18 °C (V<sub>BE</sub> shifts by about 36 mV) crowds the current by more than 2 times without ballast,
  but with 22 Ω it moves by only 6 % (LTspice; table below)

**Why build it at 3.5 MHz**: it is the 80 m amateur radio band, the waveform is directly visible on the AD3 oscilloscope (bandwidth 9 MHz),
and it is within the range of a perfboard (10 MHz or less). It is beyond the range of a breadboard (3 MHz or less), so **build it on a perfboard**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/26-parallel-final-ballast.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Class A stage, 2x 2N3866, 22 Ω ballast per emitter
parts:
  VCC: vcc 12,1 5V
  R1: resistor 7,1 7,4 680
  R2: resistor 7,11 7,14 220
  G1: ground 7,14
  CIN: capacitor 5,6 7,6 100n
  W1: sine 2,6 2,8 l=$\mathrm{W1}$
  M2: voltmeter 4,6 4,8 l=$\mathrm{CH2}$
  G2: ground 4,8
  RB1: resistor 7,4 9,4 10
  Q1: npn 10,4 2N3866
  RE1: resistor 10,6 10,8 22
  G3: ground 10,8
  RB2: resistor 7,11 9,11 10
  Q2: npn 10,11 2N3866
  RE2: resistor 10,13 10,15 22
  G4: ground 10,15
  L1: inductor 12,1 12,3 100u
  COUT: capacitor 12,6 14,6 100n
  RL: resistor 14,6 14,8 51
  G5: ground 14,8
  M1: voltmeter 16,6 16,8 l=$\mathrm{CH1}$
  G6: ground 16,8
wires:
  - 7,1 -- 12,1
  - 2,6 -- 4,6
  - 2,8 -- 4,8
  - 4,6 -- 5,6
  - 7,4 -- 7,11
  - 9,4 -- Q1.B
  - 9,11 -- Q2.B
  - 10,3 -- Q1.C
  - 10,3 -- 12,3
  - 12,3 -- 12,6
  - 12,6 -- 12,10
  - 12,10 -- 10,10
  - 10,10 -- Q2.C
  - Q1.E -- 10,6
  - Q2.E -- 10,13
  - 14,6 -- 16,6
style:
  grid: on
  pitch: 1.2
```

</details>

- The divider of `R1` and `R2` puts the base at about 1.14 V, the emitter of each transistor is at about 0.44 V, and **the emitter current is about 20 mA per transistor** (0.44 V / 22 Ω).
  Class A with 40 mA for the 2 transistors
- `RB1` and `RB2` (10 Ω) are base stoppers. They stop the paralleled transistors from oscillating parasitically with each other at UHF
- The collectors of the 2 transistors are tied directly, and `L1` (100 µH, 2.2 kΩ at 3.5 MHz) passes only DC from the supply. The signal goes through `COUT` to the load `RL` (51 Ω).
  It replaces a 50 Ω load with a resistor; in a real transmitter this is where the low-pass filter and antenna go
- Gain: the resistance seen from the emitter of each transistor is 22 Ω + re (26 mV / 20 mA ≈ 1.3 Ω) ≈ 23 Ω. With 2 in parallel it is 11.7 Ω,
  and the ratio to the 51 Ω load gives **about 4.4 times (12.8 dB)**, inverted. An input of 0.5 Vpp gives an output of about 2.1 Vpp (about 11 mW into 51 Ω, +10 dBm)
- Clipping: the range over which the collector current of 40 mA can swing to 0 is up to 40 mA × 51 Ω ≈ 2 V<sub>p</sub> (4 Vpp, +16 dBm). An input of 1 Vpp is a rough guide

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/perfboard/26-parallel-final-ballast.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 5x7cm
  h: 1.6mm
  material: FR-4
  slots: on
title: Fig. 2 Perfboard, component side, 2 jumpers
parts:
  Q1: transistor h7 g6 f7 2N3866
  Q2: transistor h14 g13 f14 2N3866
  L1: inductor a11 e11 100u
  R1: resistor a4 d4 680
  R2: resistor m8 p8 220
  RB1: resistor g3 g5 10
  RB2: resistor g10 g12 10
  RE1: resistor i7 l7 22
  RE2: resistor i14 l14 22
  CIN: capacitor r11 t11 100n
  COUT: capacitor f18 h18 100n
  RL: resistor i16 i18 51
  PSU:
    type: device
    at: -c1
    label: AD3 (Supplies 5V)
    pins: GND V+
  AD:
    type: device
    at: z11
    label: AD3 (W1, CH2)
    pins: W1 2+ 2-
  AD1:
    type: device
    at: z17
    label: AD3 (CH1)
    pins: 1- 1+
wires:
  - PSU.V+ -- a2 red
  - a2 -- a4 red
  - a4 -- a11 red
  - PSU.GND -- a1 black
  - a1 -- y1 black
  - y1 -- y9 black
  - y9 -- l9 black
  - d4 -- r4
  - f7 -- e7
  - e7 -- e11
  - e11 -- e14
  - e14 -- f14
  - e14 -- e18
  - e18 -- f18
  - g5 -- g6
  - g3 -- r3
  - g12 -- g13
  - g10 -- r10
  - h7 -- i7
  - h14 -- i14
  - l7 -- l8 black
  - l8 -- l9 black
  - l9 -- l14 black
  - l14 -- l16 black
  - i16 -- l16 black
  - l8 -- m8 black
  - p8 -- r8
  - r3 -- r4
  - r4 -- r8
  - r8 -- r10
  - r10 -- r11
  - h18 -- i18
  - AD1.1+ -- i18
  - AD1.1- -- y17 black
  - y17 -- y14 black
  - y14 -- l14 black
  - AD.W1 -- t11
  - AD.2+ -- u12
  - u12 -- u11
  - u11 -- t11
  - AD.2- -- y13 black
  - y13 -- y14 black
```

</details>

- **Of the 3 pins of the TO-39, E and C face each other (0.2 inch) and B comes out at a right angle from between them**. This fits the hole grid as it is, so
  insert Q1 in an L shape at `h7` (E), `g6` (B), `f7` (C) (when the part number is written, the holes are given in the order E, B, C). The pin next to the protrusion (tab) is E.
  **The datasheet does not say which pin the can is connected to, so check it with a multimeter before building**, and do not route wires where the can might touch them
- **The + strip is at the top (row A), the GND strip in the middle (row L), and the base strip at the bottom (row R)**. The − of the supply (GND of the AD3) goes down column 1 at the left end to the bottom edge (row Y),
  2− and 1− of the AD3 also connect to the bottom edge, and columns 9 and 14 carry it up to the GND strip
- **Two transistors in parallel force at least one wire to cross another, however you place them** (the shape in which 2 transistors connect in the same way to the 4 nodes of supply, collector, base and GND
  cannot be drawn on a plane). In this figure **2 insulated-wire jumpers** do the crossing: where the wire going down to the base of Q2 (column 10)
  crosses the GND strip (row L), and where the wire of the supply − (column 9) crosses the base strip (row R). Use insulated wire for both
- Signal from left to right: W1 goes from `CIN` in column 11 to the base strip (row R), and the output goes from `COUT` (column 18) to `RL`. Between `COUT` and `RL` (`h18`) is the output,
  and CH1 comes up column 18 to here (1− at `y17` on the bottom edge)
- Stand the emitter ballasts `RE1` and `RE2` right below each transistor and drop them to the GND strip (row L). **Do not tie the 2 emitters together first and then drop them through one resistor**
  (see the comparison in "Values to check" below)

## Instrument settings

The instrument is the AD3. 3.5 MHz is within the bandwidth of the oscilloscope (9 MHz), so look at it as a time waveform. When looking at harmonics with the tinySA, the output is +10 dBm, so
insert a 20 dB attenuator (the input limit of the tinySA Ultra is about 0 dBm as a rough guide).

| Item | Value |
| --- | --- |
| Supplies | V+ = 5 V (about 45 mA, 225 mW, within the rough guide for USB power (1 W for 2 rails, 200 mA at 5 V)) |
| Wavegen W1 | Sine wave 3.5 MHz, 0.5 Vpp (the base strip is about 140 Ω, so W1 can drive it directly) |
| Scope CH2 | Input (W1). 100 mV/div |
| Scope CH1 | Output (across `RL`). 500 mV/div |
| Time base | 100 ns/div (3.5 periods) |
| Trigger | Rising edge of CH2, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/26-parallel-final-ballast.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 In (CH2), out (CH1), 3.5 MHz, about 4.2x, inverted
time: 100ns/div
trigger: ch2 rising 0V
ch1: {wave: sine 3.5MHz 2.1Vpp phase -180deg, range: 500mV/div}
ch2: {wave: sine 3.5MHz 0.5Vpp, range: 100mV/div}
measure: [vpp, freq, phase]
```

</details>

- CH1 is about 2.1 Vpp (calculated value 2.10 Vpp), about 4.2 times CH2 (0.5 Vpp). Opposite in phase
- The bandwidth of the AD3 oscilloscope is 9 MHz, so at 3.5 MHz the amplitude reads a few % low. The ratio of input to output (the gain) is not affected by this

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1, Q2 | NPN RF transistor (TO-39) | 2N3866 (the datasheet does not say which pin the can connects to. Check with a multimeter) |
| R1 | Resistor (1/4 W) | 680 Ω |
| R2 | Resistor (1/4 W) | 220 Ω |
| RB1, RB2 | Resistor (1/4 W) | 10 Ω (base stopper) |
| RE1, RE2 | Resistor (1/4 W) | 22 Ω (emitter ballast) |
| L1 | Axial inductor | 100 µH |
| CIN, COUT | Multilayer ceramic capacitor | 0.1 µF |
| RL | Resistor (1/4 W) | 51 Ω (in place of a 50 Ω load. The output is 11 mW, so 1/4 W is enough) |
| — | Power supply | 5 V (V+ of the AD3 Supplies. About 45 mA) |

The 2N3866 datasheet is in `datasheets.md`. If you cannot get one, a 2N5109 (the same TO-39, the same pin order) also works.

## Values to check

Measure DC with a multimeter with W1 stopped. Read the current of each transistor as **the voltage across its ballast resistor** divided by 22 Ω.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Base voltage (junction of R1 and R2) | About 1.14 V | As the divider calculation says |
| Voltage across RE1 | About 0.44 V (20 mA) | Emitter current of Q1 |
| Voltage across RE2 | About 0.44 V (20 mA) | Emitter current of Q2. **If it equals RE1, the current divides equally between the 2 transistors** |
| Collector voltage | About 5.0 V | The DC resistance of L1 is almost 0, so it stays at the supply voltage |
| Output (CH1) with an input of 0.5 Vpp (3.5 MHz) | About 2.1 Vpp, opposite in phase | Gain about 4.2 times (12.5 dB). About 11 mW into 51 Ω (+10 dBm) |
| Voltage of RE2 when Q2 is warmed with a finger | About 0.47 V (21 mA, +6 %) | The ballast holds down the crowding. RE1 stays at 20 mA |

**Comparison**: remove RE1 and RE2, tie the 2 emitters together and drop them through a single 11 Ω (the DC is the same 40 mA). While the 2 transistors are at the same temperature, the current divides into 20 mA each,
but warming Q2 by 18 °C crowds it into **Q1 13 mA, Q2 28 mA** (LTspice). The crowded Q2 gets hotter still and, left alone,
heads toward thermal runaway. In the circuit with ballast it stays at 20 mA and 21 mA.

## Verification with LTspice

In `sim/26-parallel-final-ballast.cir`, Fig. 1 was run with `.tran` (3.5 MHz, 0.5 Vpp), reading the output amplitude and the emitter current (average) of each transistor.
With only Q2 at 27 °C and 45 °C, the circuit with ballast (`cfg=1`: 22 Ω × 2) and without ballast (`cfg=2`: emitters tied, one 11 Ω) were compared.
The 2N3866 model is an assumption made from the rough guide of h<sub>FE</sub> 80, f<sub>T</sub> about 500 MHz and C<sub>ob</sub> 3.5 pF, not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Base voltage | About 1.14 V | 1.140 V | Agrees |
| Emitter current of each transistor (27 °C) | About 20 mA | 20.10 mA, 20.10 mA | Agrees |
| Collector voltage | About 5.0 V | 5.003 V | Agrees |
| Output (input 0.5 Vpp) | About 2.1 Vpp | 2.099 Vpp | Agrees (gain 4.20 times, 12.5 dB) |

Crowding with temperature:

| Circuit | Q1 27 °C, Q2 27 °C | Q1 27 °C, Q2 45 °C |
| --- | --- | --- |
| Ballast 22 Ω × 2 (this exercise) | 20.10 mA, 20.10 mA | 20.01 mA, 21.26 mA (+6 %) |
| Without ballast (one common 11 Ω) | 20.10 mA, 20.10 mA | 12.97 mA, 28.41 mA (2.2 times) |

</details>

When V<sub>BE</sub> shifts by about 36 mV over 18 °C, the exponential curve alone would crowd the current by exp(36 / 26) ≈ 4 times; the 2.2 times of LTspice is because the base 10 Ω and
the internal resistance of the model act a little as feedback. The +6 % with ballast agrees with 36 mV divided by the 2 × 22 Ω and re
(36 mV / (22 + 22 + 1.3 + 1.3) Ω ≈ 0.8 mA).

## Sources

Original work. Emitter ballast and base stoppers are standard practice for power amplifiers with transistors in parallel.

Reference: [Thermal runaway (Wikipedia, section Semiconductors)](https://en.wikipedia.org/wiki/Thermal_runaway), [2N3866 datasheet (Central Semiconductor)](https://www.triopak.fi/files/product/Central%20Semiconductor/2N3866_series.pdf)
