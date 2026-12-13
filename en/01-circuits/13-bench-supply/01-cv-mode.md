---
book: circuits
chapter: 13
id: 13-1
title: Using constant voltage (CV) — set the voltage and add a current limit
tier: 100
source: 自作
board: BB
ja: 4bbeffd43e5842b110ec12e65577eb5dc62a696a
---

# 13-1 Using constant voltage (CV) — set the voltage and add a current limit

This exercise checks the basic procedure for using a regulated bench power supply (also called a lab supply) with
the same LED circuit as in 1-1. A regulated supply works in two ways: CV (constant voltage), which holds the voltage
constant, and CC (constant current), which holds the current constant (0-6).
This exercise follows the correct use in CV and the procedure for setting the current limit as "insurance".

## Overview

The front panel mainly has:

- A **voltage knob (V)** and a **current knob (A)**, each with its display (digits on a digital supply, a needle on
  an analog one)
- An **output on/off** switch
- **CV / CC indicators (lamps)**: CV lights while the supply works in CV, and CC lights when it has entered CC

The connection procedure is fixed. Set the voltage and the current limit **with the output off**, then connect the
circuit, and turn the output on last.

1. Check that the output is off
2. Set the voltage knob to **5.0 V**
3. Set the current limit with the current knob to **20 mA** (an upper limit with margin over the 9.1 mA the circuit
   should draw (the calculation below))
4. Connect the circuit to the output terminals of the supply
5. Turn the output on

The reason for this order: if you turn the output on first and then wire the circuit, a short (+ and − touching
directly) between the terminals during wiring lets a large current flow at once. If you set a low current limit
before connecting, even an accidental short draws no more than the limit (the same insurance as in 0-6).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/circuit/01-cv-mode.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 An LED lit in CV (CH1 and CH2 are Scope probes)
parts:
  U1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "GND", "-"]
    turn: mirror
  R1: resistor 6,2 6,4 330
  D1: led 6,4 6,6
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

U1 in Fig. 1 is the regulated supply. The `GND` pin (chassis ground: a terminal tied to the supply's case and the
earth of the outlet) is not used here. The GND of the circuit is the `-` terminal of the supply itself.

- Set to 5.0 V with a current limit of 20 mA
- The current through the LED (forward voltage V<sub>F</sub> ≈ 2.0 V) and R1 (330 Ω) is
  I = (5.0 V − 2.0 V) / 330 Ω ≈ 9.1 mA (calculated value)
- The 20 mA limit is well above the 9.1 mA needed, so the supply stays in CV the whole time. The front panel keeps
  CV lit

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/breadboard/01-cv-mode.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 R1 and the LED, with the bench supply and AD3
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
  R1: resistor b5 b10 330
  D1: led c10(A) c11(K) red i=9.1mA vf=2.0V
wires:
  - PSU.+ -- +t3 red
  - +t5 -- a5 red
  - a11 -- -t11 black
  - PSU.- -- -t9 black
  - AD.1+ -- a10 orange
  - AD.2+ -- +t13 gray
  - AD.1- -- -t17 black
  - AD.2- -- -t19 black
  - AD.GND -- -t21 black
```

</details>

- The `+` of the supply goes to the top red rail and `-` to the top blue rail. The resistor and the LED meet on the
  same column as in 1-1 (column 10)
- The `GND` terminal is not wired (as explained for the front panel, chassis ground is not used this time)
- 1+ of the AD3 is between R1 and the LED (column 10; the voltage across the LED), and 2+ is on the red rail (the
  supply output). 1−, 2− and GND are on the blue rail (the − of the supply). The supply output floats from earth, so
  GND may be clipped to −
- The current through the breadboard is about 9.1 mA, within the range of the breadboard (200 mA per hole)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 330 Ω |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | Analog Discovery 3 | Scope channel 1 (LED voltage) and channel 2 (output voltage) |
| — | Regulated supply | With CV/CC (both voltage and current adjustable) |

## Instrument settings

The bench power supply is the subject of this exercise, so the power comes from a regulated supply, not from the
Supplies of the AD3 (the only limits for Supplies in the AD3 Reference Manual are total power (Max Power) and
temperature; there is no current limit (CC), so it does not suit a current-limit experiment).
The AD3 only watches the supply output with Scope. The output is DC, so the waveform to look at is the rise at the
moment the output is turned on.

| Item | Value |
| --- | --- |
| Supply voltage setting | 5.0 V |
| Supply current limit | 20 mA |
| Order of turning on the output | Set the voltage and current limit, connect the circuit, and turn it on last |

In Scope in WaveForms, set channel 1 (LED voltage) and channel 2 (output voltage) both to 1 V/div and the time base to
1 ms/div. Set the trigger to Single on a rising edge of channel 2 at 1 V, arm it, then turn the supply output on.
Connect 1− and 2− to the − (GND) of the supply.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/scope/01-cv-mode.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Output on, CH2 settles at 5.0 V, CH1 (LED) near 2.0 V
time: 1ms/div
trigger: ch2 rising 1V at -5div
ch1: {wave: "= 2.0V * step(t) * (1 - exp(-t / 300us))", range: 1V/div, position: -3div}
ch2: {wave: "= 5.0V * step(t) * (1 - exp(-t / 300us))", range: 1V/div, position: -3div}
cursors: [4ms]
measure: [vmax]
notes:
  - text ch2 4ms 5V: Output is 5.0 V as set (still CV)
```

</details>

Fig. 3 is the ideal (calculated) screen, and the rise is drawn as a rough-guide shape with a time constant of 0.3 ms.
The real rise depends on the supply.
What to look at is not the speed of the rise but the settled values (channel 2 at 5.0 V, channel 1 at about 2.0 V),
and that channel 2 stays at the set 5.0 V without dropping.
The voltage across R1 is channel 2 − channel 1 = 5.0 V − 2.0 V = 3.0 V.

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| output voltage display of the supply | 5.0 V | the current needed (9.1 mA) is below the limit (20 mA), so the supply stays in CV |
| CV / CC indicator on the front panel | CV lit | it has not entered CC |
| channels 2 and 1 of Scope in Fig. 3 | settle at 5.0 V and about 2.0 V; channel 2 stays at 5.0 V | the set voltage comes out; still CV |
| voltage across R1 (DC voltage range of the multimeter) | about 3.0 V | ÷ 330 Ω gives the current (about 9.1 mA), the same as in 1-1 |
| current limit lowered to 5 mA | the display changes to CC and the output voltage drops to about 3.6 V (330 Ω × 5 mA + V<sub>F</sub> about 1.9 V, calculated value) | 13-2 and 13-3 look at CC in detail |

## Verification with LTspice (not applicable)

The subject is the CV / CC behavior of the regulated supply, and the inside of the supply (the circuit that controls
voltage and current) has not been modeled in SPICE.
The numbers in the text were checked by arithmetic. The current is (5.0 V − 2.0 V) ÷ 330 Ω ≈ 9.1 mA, below the 20 mA
limit, so the supply stays in CV.
With the limit lowered to 5 mA, the output voltage drops to 330 Ω × 5 mA + about 1.9 V ≈ 3.6 V.

## Sources

Original work.

See also: [Regulated power supply (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/安定化電源), [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)
