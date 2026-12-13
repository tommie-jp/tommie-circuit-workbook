---
book: circuits
chapter: 13
id: 13-7
title: Protecting a circuit with the current limit — short, reverse polarity and inrush current
tier: 200
source: 自作
ja: 1d8bb745472581ef820f1a7479074ad01530abf9
---

# 13-7 Protecting a circuit with the current limit — short, reverse polarity and inrush current

The current limit of the bench power supply used in 13-1 to 13-3 is insurance against faults. This exercise uses
three "accidents" to check what the current limit protects and what it does not.

1. **Inrush current at power-up** — an empty capacitor is the same as a short at the moment the power is turned on.
   If a 470 µF supply capacitor is connected straight to a 5 V supply, the current is set only by the resistance of
   the wiring, and several amperes may flow. With a bench power supply limited to 100 mA, the supply enters CC and
   charges the capacitor **at a constant rate** with 100 mA.
   To reach 5 V takes t = C × V ÷ I = 470 µF × 5 V ÷ 0.1 A ≈ 24 ms
2. **Short** — even if the + and − of the output touch, the current stops at 100 mA. The output voltage of the bench
   power supply drops to near 0 V, and the heat is produced inside the supply
3. **Reverse polarity** — plugging the power wires of the circuit in with + and − swapped puts a reverse voltage on
   the electrolytic capacitor. With D1 (a Schottky diode) put into the circuit in the reverse direction, D1 conducts
   only when the polarity is reversed, and holds the reverse voltage on the capacitor to about 0.3 V. The current
   stops at the current limit (100 mA) of the bench power supply, so D1 does not burn either.
   Unlike the reverse-polarity protection in 5-9 (a series diode), no current flows in normal use and no voltage is
   lost. On the other hand, with a supply that has no current limit (a battery, for example), D1 carries a large
   current

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/circuit/07-inrush-short-reverse.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 470 µF powered via a 100 mA limit (D1 reverse guard)
parts:
  U1:
    type: device
    at: 2,3
    label: PSU
    pins: ["+", "-"]
    turn: mirror
  D1: schottky 6,7 6,3 1N5819
  C1: ecap 9,3 9,7 470u
  RL: resistor 12,3 12,7 1k
  M1: voltmeter 14,3 14,7 l=$\mathrm{CH1}$
  RS: resistor 6,7 6,9 1
  M2: voltmeter 4,7 4,9 l=$\mathrm{CH2}$
  G1: ground 6,9
wires:
  - U1.+ -- 6,3
  - 6,3 -- 9,3 -- 12,3 -- 14,3
  - 6,7 -- 9,7 -- 12,7 -- 14,7
  - 4,7 -- 6,7
  - 4,9 -- 6,9
  - U1.- -| 3,9
  - 3,9 -- 4,9
style:
  grid: on
  pitch: 1.2
```

</details>

- PSU is the bench power supply (5.00 V, current limit 100 mA). C1 (470 µF, 16 V) is the supply capacitor of the
  circuit, and RL (1 kΩ) stands in for the current the circuit draws (5 mA)
- D1 (1N5819) is the reverse-polarity protection with its cathode toward the + side. When connected correctly it is
  reverse-biased and does not conduct
- RS (1 Ω) is a shunt that shows the return current. CH2 is across RS (1 mV per 1 mA), and CH1 across C1

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/breadboard/07-inrush-short-reverse.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Red rail VO, top blue C1 -, bottom blue GND
board: half
parts:
  PSU:
    type: device
    at: top
    label: Bench supply (5.00 V, limit 100 mA)
    pins: ["-", "+"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope)
    pins: [GND, 2+, 2-]
  AD1:
    type: device
    at: top
    label: Analog Discovery 3 (CH1)
    pins: [1+, 1-]
  D1: schottky c5(A) c9(K) 1N5819
  C1: capacitor/electrolytic +t12(+) -t12(-) 470uF v=16V
  RL: resistor +t16 -t16 1k
  RS: resistor c20 c24 1
wires:
  - PSU.+ -- +t3 red
  - PSU.- -- -b1 black
  - a5 -- -t5 black
  - a9 -- +t9 red
  - a20 -- -t20 black
  - e24 -- f24 black
  - j24 -- -b24 black
  - AD1.1+ -- +t18 orange
  - AD1.1- -- -t22 blue
  - AD.GND -- -b4 black
  - AD.2+ -- j20 green
  - e20 -- f20 green
  - AD.2- -- i24 yellow
```

</details>

- The + (red) of the bench power supply goes to the top red rail (VO), and − (black) to the bottom blue rail (GND). The
  top blue rail is the − side of C1, and returns to GND through RS
- C1 has + in the top red rail and − in the top blue rail (column 12). RL is between the same rails (column 16)
- D1 has its striped side (cathode) on column 9 (to the red rail) and its anode on column 5 (to the top blue rail)
- RS (`c20`–`c24`) runs from the top blue rail on column 20; from column 24 it goes through the lower block to the
  bottom blue rail (GND)
- CH1 (1+ on the red rail, 1− on the top blue rail) shows the voltage of C1, and CH2 (2+ on column 20 above RS, 2− on
  column 24) the current. The GND of the AD3 goes to the bottom blue rail
- The current is at most 100 mA, within the range of the breadboard (200 mA per hole)

## Instrument settings

The power comes from the bench power supply (the subject of this exercise). The AD3 is used only for Scope.

1. With the output off, set the bench power supply to 5.00 V with a current limit of 100 mA, and connect the circuit
2. Set Scope to CH1 1 V/div and CH2 20 mV/div, both with 0 V one division up from the bottom (−4 div), time base
   5 ms/div. Trigger: single, on a rising edge of CH2 at 50 mV
3. Turn the output on (t = 0). Also see that CC lights on the display and goes back to CV after about 24 ms
4. Short: with the output on, join the top red rail and the top blue rail with a wire for an instant. The display of
   the bench power supply shows CC, about 0 V and 100 mA. Remove it within a few seconds
5. Reverse polarity: turn the output off, swap the + and − wires of the bench power supply at the breadboard end, and
   turn the output on. CH1 reads about −0.3 V and the display shows CC and 100 mA. Turn it off at once and put the
   wires back

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/scope/07-inrush-short-reverse.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 100 mA (CH2) charges 470 µF steadily to 5 V in 24 ms
time: 5ms/div
trigger: ch2 rising 50mV at -4div
ch1: {wave: "= min(100V * (1 - exp(-max(t, 0s) / 470ms)), 4.995V)", range: 1V/div, position: -4div}
ch2: {wave: "= 100mV * step(t) - 95mV * step(t - 24.1ms)", range: 20mV/div, position: -4div}
cursors: [11.9ms, 30ms]
measure: [vmax]
```

</details>

Fig. 3 is the ideal (calculated) screen. CH2 is flat at 100 mV (= 100 mA), and during that time CH1 rises in a straight
line. It is 2.5 V at X1 (11.9 ms), and when it reaches 5 V at 24.1 ms the bench power supply goes back to CV and the
current drops to the 5 mA of RL (CH2 5 mV). The straight-line rise is the sign of charging with constant current,
unlike RC charging (an exponential shape).

A real bench power supply also has a capacitor inside its output, and at the moment the output is turned on or a wire
is connected, that capacitor may give a current above the limit for an instant (13-2).
If a narrow peak appears on the rise of CH2, that is it. Remember that the current limit sets "the current after
things settle".

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| C1 | Electrolytic capacitor (16 V) | 470 µF |
| RL | Resistor (1/4 W) | 1 kΩ (25 mW) |
| D1 | Schottky diode | 1N5819 (100 mA × 0.3 V ≈ 30 mW with reverse polarity) |
| RS | Resistor (1/4 W) | 1 Ω (10 mW at 100 mA) |
| — | Power supply | Bench power supply (5.00 V, current limit 100 mA). This is an exercise of this chapter, so the bench power supply is used |
| — | Instruments | Scope of the AD3 (CH1 = across C1, CH2 = across RS) |

## Values to check

| Accident | Measure | Expected value | What it shows |
| --- | --- | --- | --- |
| power-up | current while charging (CH2) | constant at 100 mA | the current limit holds down the inrush current |
| power-up | times to reach 2.5 V and 5 V (CH1) | 11.9 ms and 24.1 ms | with constant current, time = C × V ÷ I, a straight line |
| power-up | after settling | 4.995 V and 5.0 mA | the voltage of C1 is lower than 5 V by the 5 mV of RS |
| short | display of the bench power supply | CC, about 0 V, 100 mA | the current stops at the limit. The heat is produced inside the supply |
| reverse polarity | voltage of C1 (CH1) | about −0.3 V | D1 holds down the reverse voltage, well below 1 V of reverse voltage on the electrolytic capacitor |
| reverse polarity | display of the bench power supply | CC, about 0.4 V, 100 mA | 0.3 V of D1 and 0.1 V of RS |

- If the current limit is left at its maximum, such as 3 A, it is no insurance against any of these accidents. Set it
  to "two to three times the current the circuit normally uses" before turning the output on (the procedure of 13-1)
- The power-up time can be changed with the current limit. At 50 mA it is 48 ms, and the inrush current is halved

## Verification with LTspice

`sim/07-inrush-short-reverse.cir` solves the case of turning on the supply of Fig. 1 at t = 0, and the case of
connecting the supply in reverse. The bench power supply is a CV/CC model (the same as in 5-15; no output capacitor),
C1 is 470 µF + ESR 0.1 Ω (assumption), and D1 is the 1N5819 model.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| current while charging | 100 mA | 100.0 mA | Agrees |
| times to reach 2.5 V and 4.9 V | 11.9 ms and about 23.5 ms | 11.87 ms and 23.58 ms | Agrees |
| voltage and current of C1 after settling | 4.995 V and 5.0 mA | 4.995 V and 5.03 mA | Agrees |
| current and voltage of C1 with reverse polarity | 100 mA and about −0.3 V | 100.0 mA and −0.29 V | Agrees |
| voltage of the bench power supply with reverse polarity | about 0.4 V | 0.39 V | Agrees |

</details>

The 24.1 ms to reach 5 V is the value of the equation t = −RC × ln(1 − V ÷ (I × R)) (R = 1 kΩ, I = 100 mA), and lies on
the same curve as the 4.9 V time from LTspice. The short is only arithmetic (current = current limit) and was not run
in LTspice.

## Sources

Original work.

See also: [Inrush current (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/突入電流), [Schottky barrier diode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ショットキーバリアダイオード), [Regulated power supply (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/安定化電源)
