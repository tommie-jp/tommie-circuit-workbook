---
book: circuits
chapter: 13
id: 13-2
title: Using constant current (CC) — light an LED without a resistor
tier: 100
source: 自作
board: BB
ja: c08febae4f9fe2bce561b93bfc1337bed328aded
---

# 13-2 Using constant current (CC) — light an LED without a resistor

13-1 used the current limit as "insurance in case something goes wrong". This exercise does the opposite and lets
the current limit itself set the LED current. An LED without a resistor shows CC (constant current) at work: the
supply keeps the limit current flowing even if it has to lower its voltage.

## Overview

If an LED is connected straight to a constant-voltage supply without a resistor, the current rises sharply at a
voltage even slightly above the forward voltage V<sub>F</sub> of the LED, and the LED is destroyed. That is why the
resistor set the current in 1-1. Here, instead of a resistor, the **current limit of the supply** sets the current.

Keep the same order as in 13-1.

1. Output off
2. Voltage knob to **5.0 V** (well above the V<sub>F</sub> of the LED; as long as the supply is in CC, this value does
   not come out)
3. Set the current limit with the current knob to **10 mA** (at or below the 20 mA rating of the LED)
4. Connect the LED straight to the output terminals
5. Output on

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/circuit/02-cc-mode.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 An LED lit in CC (supply limits, RS only measures)
parts:
  U1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "GND", "-"]
    turn: mirror
  D1: led 6,2 6,4
  RS: resistor 6,4 6,6 10
  M1: voltmeter 9,4 9,6 l=$\mathrm{CH1}$
  M2: voltmeter 12,2 12,6 l=$\mathrm{CH2}$
  G1: ground 6,6
  G2: ground 3,3
wires:
  - U1.+ -| 6,2
  - U1.- -| 3,3
  - 6,4 -- 9,4
  - 6,6 -- 9,6 -- 12,6
  - 6,2 -- 12,2
style:
  grid: on
  pitch: 1.2
```

</details>

- RS (10 Ω) is a shunt resistor that turns the current into a voltage to look at. With 10 mA flowing,
  10 Ω × 10 mA = 0.1 V appears across it. CH1 shows that voltage (= the current), and CH2 the output voltage of the
  supply
- The 5.0 V setting is above the V<sub>F</sub> of the LED (about 2.0 V), so without a resistor, staying in CV would let
  too much current flow
- With the current limit at 10 mA, the supply holds the current at 10 mA even if it has to lower its voltage. The
  output voltage drops by itself to the V<sub>F</sub> of the LED: about 2.0 V for the LED and 0.1 V for RS, so the
  output is about 2.1 V (calculated value; varies from part to part)
- The front panel keeps CC lit. Exactly the opposite of CV in 13-1

Even if the voltage knob is raised from 5.0 V to 8.0 V, as long as CC is active the output voltage stays around
2.1 V and the current stays at 10 mA. The voltage knob only sets an upper limit ("no higher than this"), and the
actual voltage is set by the current limit and the V<sub>F</sub> of the LED.
(From here on the output voltage is written as 2.1 V, including the 0.1 V of RS in Fig. 1.)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/breadboard/02-cc-mode.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The LED and RS, with the bench supply and AD3
board: half
parts:
  PSU:
    type: device
    at: top
    label: PSU
    pins: ["+", "-", "GND"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, 2+, 1-, 2-, GND]
  D1: led c10(A) c11(K) red i=10mA vf=2.0V
  RS: resistor e11 e15 10
wires:
  - PSU.+ -- +t3 red
  - +t10 -- a10 red
  - a15 -- -t15 black
  - PSU.- -- -t9 black
  - AD.1+ -- a11 orange
  - AD.2+ -- +t13 gray
  - AD.1- -- -t17 black
  - AD.2- -- -t19 black
  - AD.GND -- -t21 black
```

</details>

- The anode of the LED (column 10) goes to the red rail, and the cathode (column 11) goes through RS (10 Ω) to the
  blue rail. 1+ of the AD3 is on column 11 (the top end of RS), 2+ on the red rail, and 1−, 2− and GND on the blue
  rail. The difference from 13-1 is that no resistor is put in series with the LED (RS is a 10 Ω resistor for
  looking at the current; it does not set the current)
- With no resistor, only the current limit of the supply sets the current. If the output is turned on with the
  current limit mistakenly left at a large value (above the rating of the LED), the LED is destroyed. As in the
  procedure, set the current limit before turning the output on
- With some supplies, at the moment the output is turned on or the supply switches from CV to CC, the charge in the
  output capacitor makes a current above the limit flow for an instant. If this worries you, turn the voltage knob
  down to about 3 V first (a rough guide)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V (at 10 mA) |
| RS | Resistor (1/4 W) | 10 Ω (a shunt that turns current into voltage) |
| — | Analog Discovery 3 | Scope channel 1 (RS voltage) and channel 2 (output voltage) |
| — | Regulated supply | With CV/CC (both voltage and current adjustable) |

## Instrument settings

The bench power supply is the subject of this exercise, so the power comes from a regulated supply, not from the
Supplies of the AD3 (the only limits for Supplies in the AD3 Reference Manual are total power (Max Power) and
temperature; there is no current limit (CC), so it does not suit a current-limit experiment).
The AD3 only watches the supply output with Scope. The output is DC, so the waveform to look at is the rise at the
moment the output is turned on.
The current through the breadboard is 10 mA, within the range of the breadboard (200 mA per hole).

| Item | Value |
| --- | --- |
| Supply voltage setting | 5.0 V (the supply enters CC, so this does not actually come out) |
| Supply current limit | 10 mA |
| Order of turning on the output | Same as in 13-1 (set the voltage and current limit, connect, and turn it on last) |

In Scope in WaveForms, set channel 1 (RS voltage) to 20 mV/div, channel 2 (output voltage) to 0.5 V/div and the time
base to 1 ms/div. Set the trigger to Single on a rising edge of channel 2 at 1 V, arm it, then turn the supply output
on. Connect 1− and 2− to the − (GND) of the supply. The supply output floats from earth, so GND may be clipped to −.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/scope/02-cc-mode.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Output on, CH2 settles near 2.1 V, CH1 at 100 mV
time: 1ms/div
trigger: ch2 rising 1V at -5div
ch1: {wave: "= 100mV * step(t) * (1 - exp(-t / 300us))", range: 20mV/div, position: -3div}
ch2: {wave: "= 2.1V * step(t) * (1 - exp(-t / 300us))", range: 500mV/div, position: -3div}
cursors: [4ms]
measure: [vmax]
notes:
  - text ch2 4ms 2.1V: Output is about 2.1 V, not 5 V
```

</details>

Fig. 3 is the ideal (calculated) screen, and the rise is drawn as a rough-guide shape with a time constant of 0.3 ms.
The real rise depends on the supply.
What to look at is not the speed of the rise but the settled values (channel 2 at about 2.1 V, channel 1 at
100 mV = 10 mA), and that the output does not reach the set 5.0 V.

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| output current display of the supply | 10.0 mA (as set) | the supply sets the current even without a resistor |
| output voltage display of the supply | about 2.1 V (calculated value, lower than the 5.0 V setting; about 2.0 V of the LED + 0.1 V of RS). A multimeter across the LED reads about 2.0 V | in CC the load (here the LED) sets the output voltage |
| channels 2 and 1 of Scope in Fig. 3 | settle at about 2.1 V and 100 mV (= 10 mA, RS 10 Ω) | the output is 2.1 V even with a 5.0 V setting; the current is the 10 mA limit |
| CV / CC indicator on the front panel | CC lit | the opposite state to 13-1 (CV) |
| voltage knob raised to 8.0 V | neither output current nor output voltage changes | in CC the voltage knob only sets the upper limit |

The JFET constant-current source in 2-9 was also an example where the current hardly changes when the supply voltage
changes. The difference is that it makes constant current with one part, while here the CC function of the supply
itself makes it.

## Verification with LTspice (not applicable)

The subject is the CV / CC behavior of the regulated supply, and the inside of the supply has not been modeled in
SPICE.
The numbers in the text were checked by arithmetic. The output voltage is about 2.0 V of the LED + 10 Ω × 10 mA =
0.1 V of RS, about 2.1 V, and the voltage of RS is 100 mV (= 10 mA).

## Sources

Original work.

See also: [Current source (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定電流源), [Regulated power supply (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/安定化電源), [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)
