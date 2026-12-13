---
book: analog-discovery
chapter: 2
id: 2-12
title: Triggers — pulse width, runt and timeout
tier: 100
source: 自作
board: BB
ja: 3bc1c8e9afdf09b7f5befcb35c340d67f60fb062
---

# 2-12 Triggers — pulse width, runt and timeout

The edge, level and holdoff of 2-1 were triggers for holding still "a waveform with the same shape every time".
The three covered here are the opposite: triggers for **catching the one time that differs from usual**.
Add a button that pulls the line to GND only while it is pressed to the same 2 kHz square wave as in 2-1, and catch
a deliberately made anomaly with a Single trigger.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/12-pulse-runt-timeout-trigger.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Building an anomaly into a square wave with a button
parts:
  W1: square 1,1 1,3 1.65
  R1: resistor 1,1 4,1 1k
  M1: voltmeter 5,1 5,3 l=$\mathrm{CH1}$
  SW1: button 5,1 7,1
  R2: resistor 7,1 9,1 330
  G1: ground 1,3
wires:
  - 4,1 -- 5,1
  - 1,3 -- 5,3
  - 9,1 |- 5,3
```

</details>

W1 (a 2 kHz, 0–3.3 V square wave) → R1 (1 kΩ (kilohm), in series) → the CH1 node. SW1 (a button) and
R2 (330 Ω) are a "deliberate short path" from the CH1 node to GND. Normally it is open and
does not affect the waveform (the CH1 input is 1 MΩ, so the drop across R1 is almost 0). When pressed,
the divider of R1 and R2 pulls the node down to 3.3 V × 330 / (1 k + 330) ≈ 0.82 V.
R1 also serves as a limiting resistor that keeps the Wavegen output current well below the limit the AD3 can deliver without distortion (30 mA)
(3.3 V ÷ 1.33 kΩ ≈ 2.5 mA while pressed).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/12-pulse-runt-timeout-trigger.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Square wave and button on the breadboard
board: half
parts:
  R1: resistor c5 c10 1k
  SW1: button @ e15
  R2: resistor i15 i20 330
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 1-, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- a10 orange
  - b10 -- b15 purple
  - AD.1- -- -t18 black
  - AD.GND -- -t20 black
  - j20 -- -b20 black
  - -t25 -- -b25 black
```

</details>

W1 goes from column 5 through R1 to column 10. CH1 (1+) measures at column 10, after R1.
The upper side of SW1 (`@ e15`, a tactile switch across the gap; column 15 at e15) is the signal line, and the lower side
(column 15 at f15; i15 is the left end of R2) goes through R2 to the bottom − rail (j20). The bottom − rail is
joined to the top − rail by the jumper at column 25 and connected to AD.GND (and `1-`). Pressing the button pulls column 10 (the CH1 node)
to GND through 330 Ω.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Square, 2 kHz, amplitude 1.65 V, offset 1.65 V (period 500 µs (microseconds), High and Low 250 µs each) |
| Scope (CH1) | DC, Range 0–3.3 V, trigger mode **Single** |

The screen captured with the Runt trigger in Single when the button is pressed during a High.
Only in the half period while it is pressed does the peak stop at 0.82 V.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/12-pulse-runt-timeout-trigger.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 One runt caught, peak stops at 0.82 V (0.5–3.0 V)
time: 200us/div
trigger: ch1 rising 500mV
ch1: {wave: "= clip(1kV * sin(2 * pi * 2kHz * t), 0V, 3.3V) * (1 - 0.752 * (step(t) - step(t - 250us)))", range: 500mV/div, position: -3div}
measure: [vmax]
notes:
  - band 0 250us: button pressed
  - text 125us 0.82V: 0.82 V
```

</details>

## Values to check

The normal waveform keeps a 500 µs period with 250 µs High and 250 µs Low. Each of the three triggers
is set to catch only "the moment it departs from this fixed shape".

| Trigger | Example condition | Normal running (button not pressed) | When the button is pressed |
| --- | --- | --- | --- |
| **Pulse Width** | trigger on a positive pulse width < 200 µs | 250 µs is not below 200 µs, so it does not trigger | pressing during a High brings the transition to Low earlier, making a pulse shorter than 200 µs, and only that one is caught |
| **Runt** | goes above the lower threshold of 0.5 V but returns without going above the upper threshold of 3.0 V | the normal amplitude is 0–3.3 V and goes above 3.0 V every time, so it does not trigger | while pressed, the peak rises only to about 0.82 V (above 0.5 V, short of 3.0 V), and that partial peak is caught |
| **Timeout** | trigger if no edge comes for 1 ms (twice the 500 µs period) | an edge comes every 250 µs, so it does not trigger | holding the button down keeps the peak at about 0.82 V, so there are no more edges crossing the trigger level (1.65 V), and it triggers on "no edge" the moment 1 ms has passed |

**In Single mode, press the button once and it captures just that one time and stops.** This is
the way of use common to the three new triggers. Waiting without pressing only keeps the screen updating,
and nothing is caught.

## Verification with LTspice (not applicable)

This exercise is about trigger conditions, and the circuit is only a divider. It was checked by arithmetic. With the button pressed, the node is at 3.3 V × 330 / (1000 + 330) = 0.819 V (0.82 V), and the current is 3.3 V / 1.33 kΩ = 2.48 mA. This also agrees with the coefficient in the waveform formula of Fig. 3, (1 − 0.752) × 3.3 V = 0.818 V.

## Sources

Original work.

See also: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [Trigger (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/トリガ)
