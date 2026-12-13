---
book: circuits
chapter: 5
id: 5-11
title: Boost switching (MT3608)
tier: 200
source: 自作
era: 今
ja: be4d43742dbf9844e847bbe21fb48057e96e6e76
---

# 5-11 Boost switching (MT3608)

The Joule thief of 5-5 made a voltage that lights an LED from 1.5 V with one transistor and a coil. Its output voltage was not fixed and moved with the load.
Today a boost supply is made with a module that carries the coil, a Schottky diode and the switching IC on one small board. The **MT3608** boost module used in this exercise
opens and closes its switch at 1.2 MHz, divides the output and compares it with the FB pin (0.6 V), and so holds the output voltage constant (values from the datasheet).
The output voltage is set with the trimmer on the board.

In this exercise you make 9 V from 3 V (two batteries' worth) and check that **when the input voltage is raised 3 → 4 → 5 V the output stays at 9 V and the input current falls**.
A boost converter raises the voltage, but it cannot increase the power. The input side pays, as power, for the output power 9 V × 9 mA = 81 mW. The lower the input voltage, the larger the input current.

- Output power: P<sub>out</sub> = 9.0 V² ÷ 1 kΩ (ohms) = **81 mW**
- Input current: I<sub>in</sub> = P<sub>out</sub> ÷ (η (eta) × V<sub>in</sub>). η is the efficiency (output power ÷ input power). With no loss it is 27 mA at 3 V and 16 mA at 5 V
- The efficiency does not reach 100 %. The resistance of the coil, the forward voltage of the diode, the on-resistance of the switch and the IC's own current turn into heat

Read it side by side with the step-down module of 5-6. In a step-down converter the input current is smaller than the output current; in a boost converter it is larger.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/11-mt3608-boost.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 3 V to 9 V with an MT3608 boost module
parts:
  V1: vsource 2,3 2,7 3
  RS: resistor 2,3 5,3 1
  M2: voltmeter 2.5,1.5 4.5,1.5 l=$\mathrm{CH2}$
  U1:
    type: ic3
    at: 7,3
    label: MT3608
    pins: [IN, GND, OUT]
  RL: resistor 11,3 11,7 1k
  M1: voltmeter 13,3 13,7 l=$\mathrm{CH1}$
  G1: ground 2,7
wires:
  - 2,3 -- 2,1.5 -- 2.5,1.5
  - 4.5,1.5 -- 5,1.5 -- 5,3
  - 5,3 -- U1.IN
  - U1.GND -- 7,7
  - 2,7 -- 7,7 -- 11,7 -- 13,7
  - U1.OUT -- 11,3 -- 13,3
style:
  grid: on
  pitch: 1.2
```

</details>

- V1 is V+ of Supplies on the AD3 (3 to 5 V). RS (1 Ω) is a shunt resistor that turns the input current into a voltage, and CH2 reads across it (1 mV per 1 mA)
- U1 is the MT3608 boost module. On the module VIN− and VOUT− are the same GND, so the figure merges them into one GND pin.
  Inside the module are the coil (around 22 µH (microhenries)), a Schottky diode, the input and output capacitors (around 22 µF), the feedback divider (trimmer) and the MT3608
- RL (1 kΩ) is the load, and CH1 is the output voltage
- The output is set by 0.6 V × (1 + R1 ÷ R2) (R1 and R2 are the feedback divider inside the module). For 9.0 V, R1 ÷ R2 = 14

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/11-mt3608-boost.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 RS and load on the breadboard, module outside
board: half
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Supplies and Scope)
    pins: [GND, 2+, V+, 2-, 1+, 1-]
  M1:
    type: device
    at: top
    label: MT3608 boost module (set to 9.0 V)
    pins: [VIN-, VIN+, VOUT-, VOUT+]
  RS: resistor h4 h9 1
  RL: resistor c14 c19 1k
wires:
  - AD.V+ -- j4 red
  - AD.GND -- -b2 black
  - -b30 -- -t30 black
  - f9 -- e9 orange
  - M1.VIN+ -- a9 orange
  - M1.VIN- -- -t6 black
  - M1.VOUT- -- -t12 black
  - M1.VOUT+ -- +t13 red
  - +t14 -- a14 red
  - a19 -- -t19 black
  - AD.2+ -- g4 yellow
  - AD.2- -- i9 blue
  - AD.1+ -- +b22 green
  - AD.1- -- -b24 black
  - +t26 -- +b26 red
```

</details>

- The module gets no pin headers. It sits outside the breadboard and is connected by wires. Only DC passes through the breadboard; the 1.2 MHz switching current stays inside the module
- V+ of the AD3 (red) goes to column 4 of the lower block (`j4`). It passes through RS (`h4`–`h9`), goes from column 9 to the upper block (`f9`–`e9`), and from there to VIN+ of the module (orange)
- VIN− and VOUT− of the module go to the upper blue rail (GND). VOUT+ (red) goes to the upper red rail. The upper red rail becomes 9 V
- RL (`c14`–`c19`) sits between the upper red rail and the blue rail. The upper and lower rails are joined by wires at column 26 (red) and column 30 (black), and 1+ and 1− are taken from the lower rails
- 2+ (yellow) goes on the supply side of RS (`g4`) and 2− (blue) on the module side of RS (`i9`). CH2 reads across RS differentially
- No wires cross. Red is used only for V+ and the 9 V wires, black only for GND

The largest current through the breadboard is the 29 mA of the input, within the range of the breadboard (200 mA per hole). The power taken from V+ of the AD3 is less than 5 V × 29 mA ≈ 0.15 W, within the rough guide for Supplies on USB power (1 W for the two rails, 200 mA at 5 V).

## Instrument settings

The instruments are Supplies and Scope on the AD3. Change the input voltage with Supplies, and view the output (CH1) and the input current (CH2) on the same Scope screen.

1. **Set the output first.** Remove RL, set V+ to 5 V, and turn the trimmer of the module while watching CH1 until it reads 9.0 V.
   A module as bought has no defined output voltage, so always set it before connecting a load. Put RL back
2. Set V+ to 3 V. Set Scope to DC coupling, time base 10 s/div, and Mode to Screen
3. CH1 at 500 mV/div with an offset of 9 V (the 9 V output in the middle of the screen), CH2 at 5 mV/div
4. Every 25 seconds raise V+ by 1 V (3 V → 4 V → 5 V)

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/11-mt3608-boost.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input 3 → 4 → 5 V, output stays 9 V, current falls
time: 10s/div
trigger: ch2 falling 25mV at -2.5div
ch1: {wave: dc 9V, range: 500mV/div, position: -18div}
ch2: {wave: "= 28.9mV - 7.1mV * step(t) - 4.8mV * step(t - 25s)", range: 5mV/div, position: -4div}
cursors: [-12s, 37s]
measure: [vmax, vmin]
notes:
  - text ch2 -20s 28.9mV: 3 V
  - text ch2 5s 21.8mV: 4 V
  - text ch2 30s 17.0mV: 5 V
```

</details>

Fig. 3 is the ideal (calculated) screen, and the values of CH2 are readings of the LTspice model below (efficiency 93–96 %). Read it as follows.

- CH1 (output) stays a flat 9.00 V even magnified to 500 mV/div. Changing the input does not move the output
- CH2 (input current) steps down: 28.9 mV (= 28.9 mA) at 3 V, 21.8 mA at 4 V, 17.0 mA at 5 V. Input voltage × current is about 85 mW at every step
- The efficiency of the real module is often lower than the model's, so CH2 may well read about 10 % higher than this figure (rough guide). What to compare is that voltage × current stays nearly constant

To see the switching waveform, set CH1 to AC coupling, 20 mV/div and a time base of 500 ns/div and look at the ripple on the output. You see small waves with the 1.2 MHz period (833 ns)
and spikes at the switching edges. Their size changes with the module's capacitors and the wiring, so no number is given.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Boost DC-DC module | MT3608 (input 2–24 V, output up to 28 V, 1.2 MHz, values from the datasheet). Set the output to 9.0 V with the trimmer |
| RS | Resistor (1/4 W) | 1 Ω (shunt for watching the input current. Loss (29 mA)² × 1 Ω ≈ 0.8 mW) |
| RL | Resistor (1/4 W) | 1 kΩ (load. Loss 81 mW, less than half of 1/4 W) |
| — | Power supply | V+ of Supplies on the AD3 at 3–5 V. Supplies makes the input of two to three batteries |
| — | Instrument | Scope on the AD3 (1+ = output, 2+ and 2− = across RS) |

## Values to check

The values in the table are readings of the LTspice model (the real module gives a lower efficiency). The current is the CH2 reading divided by 1 Ω.

| Input V+ | Output (CH1) | Input current (CH2) | Input power | Efficiency (model) | Switch on-time fraction (model) |
| --- | --- | --- | --- | --- | --- |
| 3 V | 9.00 V | 28.9 mA | 86.6 mW | 94 % | 52 % |
| 4 V | 9.01 V | 21.8 mA | 87.3 mW | 93 % | 43 % |
| 5 V | 9.01 V | 17.0 mA | 84.8 mW | 96 % | 33 % |

- The output power is a constant 81 mW. The few mW by which the input power exceeds it are the loss
- With a heavy load, where the coil current flows without a break, the switch on-time fraction (duty) is 1 − V<sub>in</sub> ÷ V<sub>out</sub> (67 % at 3 V).
  The 9 mA of this exercise is light, and the coil current returns to 0 in every period (discontinuous conduction). So the on-time fraction is smaller (52 % in the model).
  The peak coil current is 67 mA (model)
- Below 2 V of input the MT3608 stops (undervoltage lockout, 1.98 V in the datasheet). Even when it stops, the output becomes about the input − 0.3 V through the coil and diode, not 0 V
- V+ of the AD3 cannot go above 5 V, so the input of this exercise goes up to 5 V. Raising the input does not push the output above 9 V (a boost converter works in the range input ≤ output)

## Verification with LTspice

`sim/11-mt3608-boost.cir` runs Fig. 1 for 40 ms at inputs of 3, 4 and 5 V and reads the average of the last 4 ms. The MT3608 is a behavioral model (an assumption): fixed-frequency PWM that turns on the switch by comparing a 1.2 MHz sawtooth with
the output of the error amplifier, with FB 0.6 V, a maximum duty of 90 % and a switch on-resistance of 80 mΩ (typical value from the datasheet).
The coil of 22 µH (DCR 0.1 Ω), the diode (substituted by a 1N5819 model) and the 22 µF output capacitor are assumptions for the module's parts.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Output (input 3, 4, 5 V) | 9.0 V | 9.005, 9.007, 9.010 V | Agrees |
| Input current (3, 4, 5 V) | 28.9, 21.8, 17.0 mA | 28.9, 21.8, 17.0 mA | The text values are LTspice readings |
| Output power | 81 mW | 81.1 mW | Agrees |
| Efficiency (3, 4, 5 V) | 93–96 % | 93.6, 93.0, 95.7 % | The text values are LTspice readings |
| Duty (3, 4, 5 V) | 52, 43, 33 % | 51.8, 42.7, 32.7 % | Agrees (discontinuous conduction) |
| Peak coil current (3 V) | 67 mA | 66.9 mA | Agrees |

</details>

The model leaves out the switching loss, the IC's own current (1.6 mA in the datasheet) and the core loss of the coil, so its efficiency is higher than the real module's.
At light load the real MT3608 may skip pulses (the datasheet has a row for the PFM quiescent current), and the model does not have that behavior either.

## Sources

Original work.

See also: [MT3608 datasheet (Olimex copy)](https://www.olimex.com/Products/Breadboarding/BB-PWR-3608/resources/MT3608.pdf), [DC-DC converter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/DC-DCコンバータ), [Boost converter (Wikipedia)](https://en.wikipedia.org/wiki/Boost_converter)
