---
book: analog-discovery
chapter: 0
id: 0-7
title: Using the Supplies tool up to 700 mA on external power
tier: 200
source: 自作 (電源の上限は Digilent の Analog Discovery 3 の公式資料)
board: BB
ja: a42ef8d8b89c258cca3b5fa128f7e07fec7e4e1e
---

# 0-7 Using the Supplies tool up to 700 mA on external power

Powered from USB alone, the Supplies (power supply) of the Analog Discovery 3 (AD3) can use only 5.5 W for the whole AD3.
The AD3 takes up to 700 mA (about 3.5 W) from USB even with no instrument running, so what is left for Supplies is
about 2 W. Running instruments raises the AD3's own consumption, so on USB alone this textbook takes
1 W for the two supply channels together (200 mA at 5 V) as the rough guide. With a 5 V external supply (AC adapter) connected to the DC jack on the back,
each channel can deliver **800 mA or 2.4 W, whichever is reached first**.

In this exercise the external supply is connected, a 4.7 Ω (ohm) load is put on V+, and the voltage is raised in three steps to pass about 700 mA.
700 mA is also the limit of the Analog Discovery 2 (AD2) on external power, so the same procedure works on either model.
**The current is also set by the 2.4 W limit**, so the exercise also confirms that only 480 mA is available at 5 V.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/circuit/07-external-power-700ma.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 0.1 Ω shunt and a 4.7 Ω load in series on V+
parts:
  V1: vsource 1,2 1,4 3.3
  R1: resistor 2,2 4,2 0.1
  M2: voltmeter 2,1 4,1 l=$\mathrm{CH2}$
  R2: resistor 5,2 5,4 4.7
  M1: voltmeter 7,2 7,4 l=$\mathrm{CH1}$
  G1: ground 1,4
wires:
  - 1,2 -- 2,2
  - 2,1 -- 2,2
  - 4,1 -- 4,2
  - 4,2 -- 5,2 -- 7,2
  - 1,4 -- 5,4 -- 7,4
```

</details>

- V1 is V+ of the AD3 (the Positive Supply of Supplies). The 3.3 V in the figure is the value of the last step
- R1 (0.1 Ω) is a shunt for reading the current. CH2 is used differentially (2+ on the V+ side, 2− on the load side), and
  the current is obtained from the voltage across R1 (I = V ÷ 0.1 Ω). How to use the differential input is in 0-1
- R2 (4.7 Ω) is the load. CH1 reads the voltage across the load

What the AD3's Supplies reads back is **the voltage and current taken from the host (USB or the external supply)** and the output voltage of each channel;
the output current of each channel is not shown (the Power Supplies section of the Reference Manual). So it is measured with a shunt.

## Wiring diagram

No wiring diagram is given. 700 mA exceeds the range of the breadboard (200 mA per hole, 500 mA for the whole board), so
the circuit is not put on a board: R1 and R2 are clamped in two 2-pole terminal blocks, and the supplied wires of the AD3 are plugged in directly (connected as in Fig. 1).

- V+ (red) → terminal block A, position 1 → R1 → terminal block A, position 2 → R2 → terminal block B → GND (black)
- 2+ of CH2 to position 1 of terminal block A, 2− to position 2. 1+ of CH1 to position 2 of terminal block A, 1− to GND
- R2 is a 5 W cement resistor. Dissipating 2.2 W, its surface gets too hot to touch. Lift it off the desk and turn the power on only while measuring

## Instrument settings

| Instrument | Setting |
| --- | --- |
| External supply | 5 V, 4 A recommended (3.1 A minimum), 5.5 mm × 2.1 mm plug, center positive. Connect it before plugging in USB |
| Supplies | Max Power on Auto (the limit rises when the external supply is detected). Raise V+ 1.0 V → 2.0 V → 3.3 V. V− is not used. Turn on Master Enable after the wiring is done |
| Scope (CH1, CH2) | DC. CH1 Range about 5 V, CH2 about 200 mV (to read the 69 mV of the shunt). Average of CH1 and CH2 in Measurements |

No oscilloscope figure is given. Only DC voltages that do not change with time are looked at, so the Average readings are enough.

**Do not raise V+ above 3.3 V with the 4.7 Ω still connected.** At 5 V it becomes 1.04 A and 5.2 W, far above the 2.4 W limit.

## Parts

| Symbol | Part | Value / type | Note |
| --- | --- | --- | --- |
| R1 | Resistor | 0.1 Ω, 1/4 W | shunt. 47 mW at the maximum 0.69 A (below 125 mW, half the rating) |
| R2 | Cement resistor | 4.7 Ω, 5 W | load. 2.22 W at most (below 2.5 W, half the rating) |
| — | Terminal block | 2 poles × 2 | instead of the breadboard (for the reason above) |
| — | AC adapter | 5 V, 4 A | auxiliary supply of the AD3. 5.5 × 2.1 mm plug, center positive |

## Values to check

Current I = V+ ÷ (0.1 Ω + 4.7 Ω) = V+ ÷ 4.8 Ω (calculated; the resistance of the wires and terminal blocks is ignored).

| V+ setting | CH2 (shunt) | Current | CH1 (load) | Power from V+ | What it shows |
| --- | --- | --- | --- | --- | --- |
| 1.0 V | 20.8 mV | 208 mA | 0.979 V | 0.21 W | available on USB alone |
| 2.0 V | 41.7 mV | 417 mA | 1.96 V | 0.83 W | within what USB alone can deliver (inside the 1 W rough guide) |
| 3.3 V | 68.8 mV | **688 mA** | 3.23 V | **2.27 W** | above what is left on USB (about 2 W), so the external supply is needed. 95 % of the 2.4 W limit |

- At the 3.3 V step, watch the host current on the Supplies screen rise on the external supply side (the reading depends on the supply's efficiency, so no number is fixed)
- If you remove the external supply and try the 3.3 V step on USB alone, the output should drop at the Max Power limit or the supply should shut off
  (which of the two happens is not verified on the hardware. To avoid damaging the AD3, try it only once and briefly)
- If CH1 + CH2 is a little lower than the V+ setting, the difference is the voltage drop in the wires and terminal blocks (tens of mΩ × 0.69 A gives tens of mV)

The current limit of one channel is the smaller of 800 mA and 2.4 W ÷ V+. Above 2.4 W ÷ 800 mA = 3.0 V the power limit is reached first,
and at 5 V it is 480 mA. 700 mA is available when V+ is at most 2.4 W ÷ 0.7 A = 3.43 V.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/graph/07-external-power-700ma.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 2 Limit per channel, 800 mA to 3 V, 480 mA at 5 V
x: V+ setting V 0.5..5
y: Current mA 0..900
lines:
  External-power limit mA: min(800, 2.4/x*1000)
  Load 4.7 Ω + 0.1 Ω mA: x/4.8*1000
notes:
  - mark 1
  - mark 2
  - mark 3.3
  - mark 5
  - level 700mA
```

</details>

The load line (V+ ÷ 4.8 Ω) is 688 mA at 3.3 V, below the limit line. Above 3.39 V (= √(2.4 W × 4.8 Ω)), where the two lines cross,
this load exceeds the limit.

## Verification with LTspice (not applicable)

This was checked by DC arithmetic on two resistors. With I = V+ / 4.8 Ω, 1.0, 2.0 and 3.3 V give 208, 417 and 688 mA. The shunt voltage I × 0.1 Ω is
20.8, 41.7 and 68.8 mV, and the load voltage I × 4.7 Ω is 0.979, 1.96 and 3.23 V. The power from V+, V+ × I, is 0.21, 0.83 and 2.27 W;
the power in R2, I² × 4.7 Ω, is 2.22 W at 3.3 V, and R1 dissipates 47 mW. The limit is min(800 mA, 2.4 W / V+): 800 mA at 3.0 V,
480 mA at 5 V, and it crosses the load line at √(2.4 × 4.8) = 3.39 V. These agree with the values in the text.

## Sources

Original work. The supply figures (5.5 W for the whole on USB, up to 700 mA and about 3.5 W idle, 800 mA and 2.4 W per channel on external power,
auxiliary supply 5 V with 4 A recommended and 3.1 A minimum, 5.5 mm × 2.1 mm center positive, readback of the host voltage and current) are from Digilent's
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the Power Supplies section) and
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Programmable Power Supply and Power Requirements sections). The roughly 2 W left on USB is the difference of these two numbers. The 1 W is this textbook's rough guide, allowing for the instruments' consumption.
The 700 mA of the AD2 is the figure in the AD2's official specification and is not checked here.
