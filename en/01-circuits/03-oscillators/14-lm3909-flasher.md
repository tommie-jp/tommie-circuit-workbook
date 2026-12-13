---
book: circuits
chapter: 3
id: 3-14
title: LM3909 (classic) and a self-flashing LED (modern) side by side
tier: 200
source: National Semiconductor LM3909 データシート (1995) の 1.5V Flasher
era: 古/今
ja: 7905c9a47d6a770edf8bf804ea1f2b769773c1ba
---

# 3-14 LM3909 (classic) and a self-flashing LED (modern) side by side

The **LM3909** is an IC for flashing a red LED from a single dry cell (1.5 V) (National Semiconductor, a classic from the nineteen-seventies).
A red LED does not light without 1.6–2 V, so connecting it straight to a 1.5 V cell does not light it. The LM3909 **stacks a capacitor in series with the cell
and applies about 2 V to the LED for just an instant** (voltage boosting). The only external part is one electrolytic capacitor, and the datasheet says it can keep flashing for more than a year on a D cell.
It is no longer made; only old stock is available.

The modern part for the same job is the **self-flashing LED** (an LED with a flasher IC built inside it, for example the Kingbright L-56BID). Just connect 3.5–14 V and it
flashes at 1.5–3 Hz. It needs no external parts, but it does not work at 1.5 V. In this exercise you put the two side by side on the same breadboard and
compare how they flash (period, time lit, voltage and current needed).

**How the LM3909 works** (from the internal schematic in the datasheet):

- While it is not lit (about 1 second): CT (330 µF; µ is micro) has its + side (pin 2, OUT) pulled to the + of the cell by two internal 400 Ω (Ω is ohm) resistors,
  and its − side (pin 8) pulled to GND through the internal 3 kΩ and the LED, so it charges slowly to nearly the voltage of the cell
- When the voltage at pin 8 has fallen all the way, the internal transistors (Q1→Q2→Q3) turn on one after another and **pull pin 2 down to GND**. The + side of CT becomes GND, so
  the − side (pin 8) is pushed down to about 0.8 V below GND. Between pin 6 (the LED anode, connected to the + of the cell through the internal 12 Ω) and pin 8 there is now
  1.5 V + 0.8 V, about 2 V, and the LED lights for a few ms
- When the charge of CT is used up, Q3 turns off and charging starts again. The average current is less than 1 mA

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/circuit/14-lm3909-flasher.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LM3909 1.5 V flasher (left), flashing LED (right)
parts:
  U1:
    type: device
    at: 3,3
    label: LM3909
    pins: [5_V+, 6_RL, 2_OUT, 8_SLOW, 1_FAST, 4_V-]
    turn: mirror
  VCC: vcc 9,1 1.5V
  D1: led 8,2.75 8,5 red
  CT: ecap 6,3 6,5 330u
  G1: ground 4.5,3.75
  M1: voltmeter 10,5 10,6.5 l=$\mathrm{CH1}$
  G2: ground 10,6.5
  G3: ground 13,2 r180
  D2: led 13,2 13,3.5 L-56BID
  RS: resistor 13,3.5 13,5 10
  VEE: vee 13,5 5V
  M2: voltmeter 14.5,3.5 14.5,5 l=$\mathrm{CH2}$
wires:
  - U1.5_V+ -| 9,1
  - U1.6_RL -- 8,2.75
  - U1.2_OUT -- 6,3
  - U1.8_SLOW -- 4.75,3.25
  - U1.1_FAST -- 4.75,3.5
  - 4.75,3.25 -- 4.75,3.5
  - 4.75,3.5 -- 4.75,5
  - 4.75,5 -- 6,5
  - 6,5 -- 8,5
  - 8,5 -- 10,5
  - U1.4_V- -- 4.5,3.75
  - 13,3.5 -- 14.5,3.5
  - 13,5 -- 14.5,5
style:
  grid: on
```

</details>

- The left of Fig. 1 is the `1.5V Flasher` connection from the datasheet. The LED goes from pin 6 (RL) to pin 8 (SLOW RC), CT goes between pin 2 (OUT, +) and pin 8 (−),
  and **pin 8 and pin 1 (FAST RC) are tied together**. The power is +1.5 V on pin 5 (V+) and GND on pin 4 (V−). The numbers in the pin names on the box are the DIP numbers (pins 3 and 7 are unused)
- The right is the self-flashing LED. Its anode goes to GND, and its cathode to −5 V through 10 Ω (5 V as seen from the LED). CH2 measures across RS differentially to see the LED current
- CH1 is the voltage at pin 8 (the LED cathode and the − side of CT)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/breadboard/14-lm3909-flasher.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 LM3909 left, self-flashing LED right
# Top + rail = 1.5 V (AD3 V+), top and bottom − rails = GND. −5 V (AD3 V−) goes only to column 27, not to a rail. The bottom + rail is unused
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 (V+ 1.5V, GND, CH1)
    pins: [V+, GND, 1-, 1+]
  AD1:
    type: device
    at: bottom
    label: AD3 (V− −5V, CH2)
    pins: [2+, V-, 2-]
  U1: dip8 @ e10 LM3909
  D1: led b12(A) b10(K) red i=45mA vf=2.1V
  CT: capacitor/electrolytic i11(+) i8(-) 330uF v=6.3V
  D2: led b20(A) b22(K) red i=11mA
  RS: resistor g22 g27 10
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - +t13 -- a13 red
  - d10 -- d8 orange
  - e8 -- f8 orange
  - g8 -- g10 orange
  - -t1 -- -b1 black
  - j13 -- -b13 black
  - -t20 -- a20 black
  - e22 -- f22 white
  - AD.1+ -- a8 yellow
  - AD.1- -- -t5 black
  - AD1.V- -- j27 blue
  - AD1.2+ -- j22 green
  - AD1.2- -- i27 blue
```

</details>

Fig. 2 puts the LM3909 circuit on the left and the self-flashing LED circuit on the right. The two have different supplies (1.5 V for the LM3909, −5 V for the self-flashing LED), but share GND.

- The power comes from Supplies of the AD3. **Set V+ to 1.5 V** and feed it to the upper + rail (do not leave it at 5 V: the `1.5V Flasher` connection is for 1.5 V and has nothing to limit the LED current).
  **Set V− to −5 V** and plug it straight into column 27 (blue), not into a rail. The upper and lower − rails are GND, joined by a black wire in column 1
- The LM3909 sits across the gap in columns 10–13 (notch to the left, pin 1 at the lower left, `f10`). Its part number is not in the table, so the body in the figure shows only the pin numbers
- Pin 8 (`e10`) and pin 1 (`f10`) are joined by orange wires running around the left of the IC (`d10`–`d8`, `e8`–`f8`, `g8`–`g10`). D1 goes from column 12 (pin 6) to column 10 (pin 8),
  and CT has its + in column 11 (pin 2) and its − in column 8 (the node of pins 8 and 1)
- Pin 5 (`e13`) goes to the upper + rail (1.5 V), pin 4 (`f13`) to the lower − rail (GND)
- The self-flashing LED (D2) has its anode in column 20 (GND from the upper − rail) and its cathode in column 22. A white wire carries column 22 to the lower block, and through RS (`g22`–`g27`) to column 27 (−5 V)
- Scope 1+ (yellow) goes to the node of pin 8 (`a8`), 1− to GND. 2+ (green) goes to the top of RS (`j22`), 2− (blue) to the bottom of RS (`i27`). CH2 measures across RS differentially

## Instrument settings

Use Scope of the AD3 as the oscilloscope. This exercise looks at the period of flashing around 1 Hz and at LED pulses of a few ms as time waveforms, far slower than 10 MHz.

| Setting | Value |
| --- | --- |
| Supplies | V+ 1.5 V, V− −5 V |
| Scope CH1 (pin 8 of the LM3909) | DC, 500 mV/div |
| Scope CH2 (across RS, differential) | DC, 50 mV/div |
| Time | 200 ms/div (about 2 flashes of the LM3909 in 2 seconds) |
| Trigger | CH1, falling, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/scope/14-lm3909-flasher.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 LM3909 (CH1) ~1 s, self-flashing LED (CH2) ~2 Hz
time: 200ms/div
trigger: ch1 falling 0V
ch1: {wave: "= 0.6V - 1.37V * step(sin(2 * pi * 1.072Hz * t) - 0.99991)", range: 500mV/div, position: 0div}
ch2: {wave: "= 10mV + 110mV * step(sin(2 * pi * 2Hz * t))", range: 50mV/div, position: -3div}
cursors: [-100ms, 832.8ms]
measure: [vmax, vmin, freq]
```

</details>

Fig. 3 is an expected waveform, not a measurement. CH1 uses the LTspice values (period 0.933 seconds, lowest point −0.77 V). Between flashes pin 8 slowly falls from 1.0 V to 0.4 V,
but here it is drawn as a constant 0.6 V. The LED lights only during the narrow pulse where CH1 drops (width about 4 ms). The cursor spacing of 0.933 seconds is one period of the LM3909.
The period (2 Hz) and current (about 11 mA) of CH2 are **rough guides**, placed from the datasheet ranges (1.5–3 Hz, 8 mA at 3.5 V and 44 mA at 14 V). Measure them and rewrite.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | LED flasher IC (discontinued, old stock) | LM3909 (DIP-8) |
| CT | Electrolytic capacitor | 330 µF, 6.3 V or more (the E6 value close to the 300 µF of the datasheet) |
| D1 | LED (red, 5 mm) | one with V<sub>F</sub> of 2.1 V or less at 1 mA (the datasheet condition) |
| D2 | Self-flashing LED (red, 5 mm, with flasher IC) | Kingbright L-56BID (3.5–14 V) |
| RS | Resistor (measures the current of D2) | 10 Ω |
| — | Power supply | Supplies of the AD3: V+ 1.5 V (in place of one dry cell, the very subject of the LM3909), V− −5 V (for D2) |
| — | Instrument | Scope 1+/1− and 2+/2− of the AD3 |

D2 does not tolerate reverse voltage (maximum reverse voltage 0.5 V, from the datasheet). To avoid putting −5 V across it backward by inserting it the wrong way, put the anode (the long pin) on the GND side.

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Flash period of the LM3909 (CH1) | about 0.9–1 second (datasheet: 0.65–1.3 Hz with 300 µF, typical 1 Hz) | Set by the value of CT. Halving CT makes it about twice as fast |
| Time lit (width of the drop in CH1) | a few ms (datasheet: 6 ms with 350 µF, about 4 ms in LTspice) | It lights only for an instant. Persistence of vision makes it look like one flash |
| Lowest point at pin 8 (CH1) | about −0.8 V | How far CT pushed it below GND. The voltage across the LED is 1.5 V plus this |
| Average current of the LM3909 (V+ reading in Supplies) | less than 1 mA (datasheet: typical 0.55 mA at 1.4 V) | The reason the cell lasts long |
| With V+ lowered to 1.2 V | still flashes (datasheet: from 1.15 V) | It lights even with a worn-out cell |
| Period of the self-flashing LED (CH2) | 0.33–0.67 seconds (1.5–3 Hz, datasheet) | Changes a little with voltage |
| Current of the self-flashing LED (CH2 ÷ 10 Ω) | ten-odd mA (rough guide, 8 mA at 3.5 V) | Over 10 times the average of the LM3909. It is lit longer and brighter, at the cost of more current |

In short, the LM3909 is "1.5 V, less than 1 mA on average, lit for an instant", and the self-flashing LED is "3.5 V or more, ten-odd mA, lit half the time".
To make a single cell last long, the idea of the LM3909 (boost with a capacitor and light only for an instant) is still useful today. The Joule thief of 5-5 does the same with a coil.

## Verification with LTspice

`sim/14-lm3909.cir` runs the `1.5V Flasher` of the LM3909 as a 12-second transient analysis. The inside of the LM3909 was built with the resistor values and connections of the internal schematic in the datasheet,
with generic models for the transistors and zener (an assumption; the lateral PNP with two collectors is represented by two PNPs). The LED is the same red model as in 3-1. Not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Flash period (330 µF) | about 0.9–1 second (datasheet 0.77–1.5 seconds) | 0.933 s (1.07 Hz) | Agrees (within the datasheet range) |
| Lowest point at pin 8 | about −0.8 V | −0.77 V | Agrees |
| Peak voltage across the LED | about 2 V | 2.08 V | Agrees |
| Time lit (width at half the peak) | a few ms (datasheet 6 ms) | 4.1 ms | Close (shorter because of the strength of the model transistors) |
| Peak LED current | datasheet 45 mA (350 µF) | 15.8 mA | Does not agree (Q3 of the model is weak; rewrite the peak current from a measurement) |
| Average current | less than 1 mA (datasheet 0.55 mA typical, 0.75 mA maximum) | 0.88 mA | Close (20 % above the datasheet maximum) |

</details>

The circuit of the IC inside the self-flashing LED is not published, so no model could be made and it was not checked in LTspice (not applicable; only the datasheet ranges are given for the period and current).

## Sources

The `1.5V Flasher` connection and the internal schematic of the [LM3909 LED Flasher/Oscillator datasheet (National Semiconductor, TL/H/7969, 1995)](https://www.komponenten.es.aau.dk/fileadmin/komponenten/Data_Sheet/Linear/LM3909.pdf)
(the figures were redrawn).

The operating voltage, flash frequency and current from the [L-56BID 5 mm flashing LED datasheet (Kingbright, hosted by Kyohritsu Electronic Industry)](https://kyohritsu.com/eclib/OTHER/DATASHEET/LED/l56bid.pdf).

See also: [Reverse-engineering a low-power LED flasher chip (Ken Shirriff, 2021)](https://www.righto.com/2021/01/reverse-engineering-low-power-led.html)
