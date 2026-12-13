---
book: circuits
chapter: 5
id: 5-16
title: Negative supply (ICL7660)
tier: 200
source: 自作
ja: c946fe750c373a95572f376418ef081f29567eb6
---

# 5-16 Negative supply (ICL7660)

In 5-7 a negative voltage was made from +9 V with the square wave of a 555, two diodes and capacitors. The forward voltage of two diodes was lost, and the output was about 1.5 V smaller than the input.
The **ICL7660** is a charge pump that puts this into one IC: instead of diodes, an oscillator circuit opens and closes four MOS switches.
Only two capacitors are added outside, and a voltage close to −5 V comes out from +5 V. Use it when you want to run a dual-supply op-amp (such as the TL072) from a single +5 V supply.

It works by repeating two phases (5 kHz, the 10 kHz oscillation divided by 2; datasheet value).

1. **Phase A**: connect the + of C1 to V+ and its − to GND, and charge C1 to 5 V
2. **Phase B**: connect the + of C1 to GND and its − to the output. The + of C1 is at 0 V, so the − is at −5 V, and the charge of C1 moves to C2

The switches have resistance, and C1 and C2 can carry only a little charge every 5 kHz cycle, so the output looks like a −5 V supply with a resistance R<sub>O</sub> (typical 55 Ω (ohms) in the datasheet).
The more the load current rises, the more the output moves toward 0 V.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/16-icl7660-negative.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 -5 V from +5 V with the ICL7660
parts:
  VCC: vcc 9,2 5V
  U1: dip8 6,4 ICL7660
  C1: ecap 2,4 2,4.8 10u
  C2: ecap 12,7 12,4.8 10u
  RL: resistor 14,4.8 14,7 1k
  M1: voltmeter 16,4.8 16,7 l=$\mathrm{CH1}$
  G1: ground 4.4,4.4 r90
  G2: ground 12,7
  G3: ground 14,7
  G4: ground 16,7
wires:
  - U1.8 -| 9,2
  - U1.2 -- 2,4
  - U1.4 -- 2,4.8
  - U1.3 -- 4.4,4.4
  - U1.5 -- 12,4.8
  - 12,4.8 -- 14,4.8 -- 16,4.8
style:
  grid: on
  pitch: 1.2
```

</details>

- The pins of the ICL7660 (DIP-8) are 1 NC, 2 CAP+, 3 GND, 4 CAP−, 5 VOUT, 6 LV, 7 OSC, 8 V+ (figure in the datasheet)
- C1 (10 µF (microfarads)) is the pump capacitor, with its + to CAP+ (pin 2) and its − to CAP− (pin 4). C2 (10 µF) is the output capacitor; put it in with **the + to GND and the − to VOUT** (the output is negative, so the direction is reversed)
- Leave pin 6 (LV) and pin 7 (OSC) unconnected. LV is connected to GND only when the supply is lower than 3.5 V. With OSC left open the oscillation is 10 kHz
- RL (1 kΩ) is the load. CH1 is the output VOUT

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/16-icl7660-negative.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (ICL7660 pins 6 and 7 unconnected)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies and CH1)
    pins: [V+, GND, 1+, 1-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH2)
    pins: [2+, 2-]
  U1: dip8 @ e10 ICL7660
  C1: capacitor/electrolytic h11(+) h13(-) 10uF v=16V
  C2: capacitor/electrolytic -t16(+) a16(-) 10uF v=16V
  RL: resistor a20 -t21 1k
wires:
  - AD.V+ -- +t5 red
  - AD.GND -- -t6 black
  - +t10 -- a10 red
  - j12 -- -b12 black
  - -t30 -- -b30 black
  - c13 -- c16 blue
  - d16 -- d20 blue
  - AD1.2+ -- j11 yellow
  - AD1.2- -- -b16 black
  - AD.1+ -- b16 green
  - AD.1- -- -t18 black
```

</details>

- Plug the ICL7660 into columns 10 to 13 with the notch on the left. Row f below holds pins 1 to 4, and row e above holds pins 8 to 5 (from the left)
- V+ (pin 8, top of column 10) goes to the upper red rail. GND (pin 3, bottom of column 12) goes to the lower blue rail. The upper and lower blue rails are joined at column 30
- C1 goes into the lower block with its + in column 11 (CAP+) and its − in column 13 (CAP−) (`h11`–`h13`)
- A blue wire runs from VOUT (pin 5, top of column 13) to column 16. Plug C2 with its + in the upper blue rail (GND) and its − in column 16. Carry column 16 over to column 20 and connect RL to the blue rail
- CH1 (1+) goes to column 16 (VOUT), and CH2 (2+) to CAP+ (bottom of column 11). 1− and 2− go to GND

The current through the breadboard is about 5 mA, which is within the range of the breadboard (200 mA per hole). The frequency is 5 kHz, inside 3 MHz.

## Instrument settings

The instruments are Supplies and Scope of the AD3. Set V+ to 5 V. Set Scope to 1 V/div for both CH1 and CH2, the time base to 50 µs/div, and the trigger to the rising edge of CH2 at 2.5 V.
Show Average and Peak2Peak of CH1 in Measurements. The ripple is about 50 mV, so zoom CH1 to 20 mV/div and set the offset to +4.75 V
(the center of the screen at −4.75 V) to see its shape.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/16-icl7660-negative.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CAP+ (CH2) 0–5 V at 5 kHz, output (CH1) −4.75 V
time: 50us/div
trigger: ch2 rising 2.5V
ch1: {wave: triangle 5kHz 50mVpp offset -4.75V, range: 1V/div, position: 2div}
ch2: {wave: square 5kHz 4.93Vpp offset 2.47V, range: 1V/div, position: -3div}
measure: [avg, vpp, freq]
```

</details>

Fig. 3 is the ideal (calculated) screen. CAP+ on CH2 is a square wave between 0 V and about 4.9 V at 5 kHz (period 200 µs), and this is the beat of the pump. CH1 is at −4.75 V,
with a ripple of 50 mVpp at the same 5 kHz on top (the shape of the ripple is approximated by a triangle).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Charge pump IC (DIP-8) | ICL7660 (input 1.5 to 10 V, oscillation 10 kHz) |
| C1 | Electrolytic capacitor (16 V) | 10 µF (pump) |
| C2 | Electrolytic capacitor (16 V) | 10 µF (output; + to GND) |
| RL | Resistor (1/4 W) | 1 kΩ (load; dissipation 23 mW) |
| — | Power supply | V+ of Supplies on the AD3 (5 V) |
| — | Instrument | Scope of the AD3 (1+ = VOUT, 2+ = CAP+) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| VOUT (RL 1 kΩ) | −4.75 V (4.75 mA) | Output resistance R<sub>O</sub> ≈ (5 − 4.75) V ÷ 4.75 mA ≈ 53 Ω |
| VOUT (RL changed to 470 Ω) | −4.50 V (9.6 mA) | Doubling the current doubles the shift toward 0 V |
| Ripple on VOUT (RL 1 kΩ) | about 50 mVpp | Datasheet formula [1 ÷ (2 f<sub>PUMP</sub> C2) + 2 ESR] × I<sub>OUT</sub> = (10 + 1) Ω × 4.75 mA ≈ 52 mV |
| Frequency of CAP+ (CH2) | 5 kHz | Half of the 10 kHz oscillation is the beat of the pump |
| Input current | about 4.9 mA (output 4.75 mA + 0.17 mA for the IC itself) | It only carries charge, so the input current is nearly the same as the output (efficiency around 95 %) |

- The output is farther from 0 V than with the 555-and-diode charge pump of 5-7 (no loss from the forward voltage of diodes)
- With C1 and C2 at 100 µF, the term 1 ÷ (f<sub>PUMP</sub> C1) of the approximate formula in the datasheet falls from 20 Ω to 2 Ω. Most of the rest is the 2 R<sub>SW</sub> ≈ 46 Ω of the switches, so the output resistance falls by only 20 to 30 % (estimate). The ripple falls to about 1/5, (1 + 1) Ω × 4.75 mA ≈ 10 mV (with an ESR of 0.5 Ω)
- If this −4.75 V is used for V− of the TL072, a dual-supply op-amp runs from a single +5 V supply. The load current moves V−, though, so in a circuit that needs precision, regulate it with a 79L05

## Verification with LTspice

`sim/16-icl7660-negative.cir` ran Fig. 1 for 60 ms, and the average and ripple were read over the last 10 ms. The ICL7660 is a behavioral model (assumed): it swaps the switches of phases A and B at 5 kHz,
with an on-resistance of 5.75 Ω per switch (the typical 23 Ω for the total R<sub>SW</sub> of the four switches in the approximate formula of the datasheet, divided into 4). The ESR of C1 and C2 is assumed to be 0.5 Ω. The current of the IC itself is not included.

<details><summary>Results table</summary>

| Measure | Value in the text | LTspice | Match |
| --- | --- | --- | --- |
| VOUT (RL 1 kΩ, 470 Ω) | −4.75 V, −4.50 V | −4.749 V, −4.495 V | Agrees |
| Output current (1 kΩ, 470 Ω) | 4.75 mA, 9.6 mA | 4.75 mA, 9.56 mA | Agrees |
| Output resistance R<sub>O</sub> | about 53 Ω (typical 55 Ω in the datasheet) | 52.8 Ω | Agrees |
| Ripple (1 kΩ, 470 Ω) | about 50 mVpp, 100 mVpp | 50.0 mV, 100.5 mV | Agrees |
| Swing of CAP+ | about 4.9 V | 4.93 V | Agrees |
| Input current (1 kΩ) | nearly the same as the output | 4.757 mA | Agrees (the 0.17 mA of the IC itself is not in the model) |

</details>

## Sources

Original work.

See also: [ICL7660 datasheet (Renesas)](https://www.renesas.com/us/en/document/dst/icl7660-datasheet), [Charge pump (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/チャージポンプ)
