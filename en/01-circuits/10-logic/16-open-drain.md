---
book: circuits
chapter: 10
id: 10-16
title: Open Drain, Wired AND and Pull-ups
tier: 200
source: 自作
ja: ed378d356233015a71a19fa0ec7b935f55996991
---

# 10-16 Open Drain, Wired AND and Pull-ups

The output of the 74HC in 10-1 is actively pulled by transistors: to 5 V when H and to GND when L (push-pull).
If two push-pull outputs are connected to one wire and one is H while the other is L, a large current flows from 5 V to GND through the two outputs,
and one of them is destroyed.

An **open-drain** output (open-collector for bipolar) has only the transistor that pulls to L, and no H side.
What makes it H is a single external resistor (the pull-up). This way, any number of outputs can be connected to one wire without fighting.
The wire is H only "when everyone has let go", and if any one of them pulls, it is L. This is called **wired AND**.
The I2C bus of 10-18, the output of the LM393 (a comparator) and interrupt lines take this form.

In this exercise, two 2N7000s (N-channel MOSFETs) stand in for open-drain outputs and are joined into one wire,
and the pull-up resistor Rp is compared at 10 kΩ and 1 kΩ. C1 (1 nF) stands in for the capacitance of the wire (wiring and the inputs on it).

## Equations checked in this experiment

- How fast the wire goes back from L to H is set by how fast Rp charges C. The time constant τ (tau) = Rp · C, and the rise time (10 % → 90 %) is t<sub>r</sub> = τ · ln 9 ≈ 2.2 τ
- From H to L the transistor pulls directly, so it is much faster (the on-resistance of the 2N7000 is a few Ω)
- While the wire is L, I = 5 V ÷ Rp keeps flowing in Rp (the smaller Rp, the faster, but the larger the current)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/16-open-drain.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two 2N7000 open drains joined into one line
parts:
  VCC: vcc 8,1 5V
  Rp: resistor 8,1 8,3 10k
  Q1: nmos 5,5 2N7000
  GQ1: ground 5,6
  Q2: nmos 11,5 2N7000
  GQ2: ground 11,6
  C1: capacitor 13,3 13,5 1n
  GC1: ground 13,5
  LINE: port 15,3 out
  W1: port 2,5 in
  W2: port 2,7.5 in
wires:
  - Q1.D -- 5,3 -- 8,3
  - 8,3 -- 11,3
  - Q2.D -- 11,3
  - 11,3 -- 13,3
  - 13,3 -- 15,3
  - Q1.S -- 5,6
  - Q2.S -- 11,6
  - 2,5 -| Q1.G
  - 2,7.5 -- 9.5,7.5
  - 9.5,7.5 |- Q2.G
notes:
  - text 1,9 small left: "C1 stands in for line capacitance. Also try Rp at 1 kΩ"
style:
  grid: on
  pitch: 1.2
```

</details>

- The drains of Q1 and Q2 are one wire, LINE, which Rp pulls up to 5 V. The sources go to GND. The gates are driven by W1 and W2 of the AD3 (0 V or 5 V)
- If W1 and W2 are both 0 V, Q1 and Q2 are off and Rp holds LINE at 5 V. If either is 5 V, that transistor turns on and LINE drops to a few mV
- "If the gate is H it pulls", so seen from the gates LINE is a NOR. Taking "someone who wants to pull the wire L" as 1,
  the H of the wire is the AND of "everyone is 0". The L of an open-drain wire usually means "someone needs attention" (active low, 10-2)
- The threshold of the 2N7000 is 0.8 to 3 V (Vishay 2N7000 datasheet). Driving the gate with 5 V turns it on reliably.
  Driving it with 3.3 V comes close to the 3 V threshold for some parts, and the on-resistance becomes large (10-17)
- If a gate floats, on or off is undefined, so when W1 and W2 are unplugged, tie the gates to GND with 100 kΩ (left out of the figure)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/breadboard/16-open-drain.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (2N7000 flat face front, S, G, D)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 Supplies, Wavegen, Scope
    pins: [GND, V+, 1+, W1, 1-, W2, 2+, 2-]
  Q1: transistor e5 e6 e7 2N7000
  Q2: transistor e11 e12 e13 2N7000
  Rp: resistor b13 b17 10k
  C1: capacitor/ceramic b7 b9 1n
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t1 black
  - a5 -- -t5 black
  - a11 -- -t11 black
  - a9 -- -t9 black
  - c7 -- c13 orange
  - a17 -- +t17 red
  - AD.W1 -- a6 yellow
  - b6 -- b3 yellow
  - AD.1+ -- a3 white
  - AD.1- -- -t8 black
  - AD.W2 -- a12 green
  - AD.2+ -- a13 blue
  - AD.2- -- -t15 black
```

</details>

- The power supply is V+ (5 V) of Supplies on the AD3 into the top red rail, and GND into the top blue rail
- With the flat face toward you, the 2N7000 is S, G, D from the left (sources disagree, so check the real part with a multimeter; this is the caution in the breadboard fence's part table).
  Q1 is at columns 5 to 7 and Q2 at columns 11 to 13. The sources (columns 5 and 11) go to the blue rail
- An orange wire joins the drains (columns 7 and 13). This wire is LINE. Rp (10 kΩ) runs from column 13 to column 17 and goes to +5 V by a red wire.
  C1 (1 nF, marked 102) runs from column 7 to column 9 and goes to GND by a black wire
- Plug W1 into the gate of Q1 (column 6), carry it to column 3 with a yellow wire, and plug 1+ (CH1) in there. W2 goes to the gate of Q2 (column 12), and 2+ (CH2) to LINE (column 13)
- Swap Rp for 1 kΩ and measure the same way. Even with Rp at 1 kΩ the current is 5 mA, within the breadboard limits and within Supplies on the AD3

## Instrument settings

The instruments are Supplies, Wavegen (gates), Scope (gate and LINE) and Logic on the AD3.
On Scope, set W2 to 0 V and watch LINE return slowly through Rp and C1 after Q1 lets go. On Logic, watch the truth table of the wired AND.

| Item | Value |
| --- | --- |
| Supplies | V+ at 5 V |
| W1 | Square, 10 kHz, 0 to 5 V (Amplitude 2.5 V, Offset 2.5 V) |
| W2 | DC 0 V (for Scope). For Logic, W1 is a 1 kHz and W2 a 500 Hz square wave of 0 to 5 V (synchronized) |
| CH1 (1+) | Gate of Q1 (W1). 2 V/div, 0 V one division up from the bottom |
| CH2 (2+) | LINE. Same scale as CH1 |
| Time | 10 µs/div, trigger on the rising edge of CH1 at 2.5 V, trigger point at the left edge |
| Measurements | Rise Time, Max, Min of CH2 |
| Cursors | X1 = 51.1 µs, X2 = 73.0 µs (10 % and 90 % of LINE) |
| Logic | DIO0 (W1), DIO1 (W2), DIO2 (LINE). Sample rate 1 MHz, 250 µs/div |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/scope/16-open-drain.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Q1 lets go, LINE rises in 22 µs (10 kΩ, 1 nF, calc.)
time: 10us/div
trigger: ch1 rising 2.5V at -5div
ch1: {wave: square 10kHz 2.5V offset 2.5V, range: 2V/div, position: -3div}
ch2: {wave: = step(t-50us)*5V*(1-exp(-(t-50us)/10us)), range: 2V/div, position: -3div}
cursors: [51.1us, 73us]
measure: [rise, vmax, vmin]
```

</details>

- Fig. 3 is the ideal waveform made by calculation. From 0 to 50 µs, W1 is 5 V, Q1 is on and LINE is 0 V. When W1 goes to 0 V at 50 µs,
  LINE heads for 5 V with τ = 10 kΩ × 1 nF = 10 µs and takes 22 µs to go from 10 % to 90 % (cursors X1 and X2)
- When Q1 turns on again at 100 µs, LINE falls in about 12 ns (LTspice value; a vertical line on this time axis)
- With Rp at 1 kΩ, τ = 1 µs and the rise time shrinks to 2.2 µs. In exchange, the current through Rp while LINE is L grows from 0.5 mA to 5 mA

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/logic/16-open-drain.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 LINE H only when W1, W2 both 0 (wired AND, calc.)
device: ad3
time: 250us/div
sample: 1MHz
signals:
  W1:   dio0 clock 1kHz
  W2:   dio1 clock 500Hz
  LINE: dio2 edges 0s=0 1.5ms=1 2ms=0
cursors: [250us, 1.75ms]
trigger: W2 rising at 0s
```

</details>

- At 1 kHz in Fig. 4, the 22 µs rise of LINE cannot be seen (250 µs per division). What Logic reads as H at its 1 µs sampling is the moment LINE crosses the H threshold of the AD3 DIO (an input of the 3.3 V family)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1, Q2 | N-channel MOSFET | 2N7000 (TO-92) × 2 |
| Rp | Resistor (1/4 W), pull-up | 10 kΩ and 1 kΩ (swap to compare) |
| C1 | Ceramic capacitor, stands in for the line capacitance | 1 nF (102) |
| — | Power supply, signal source and instruments | Analog Discovery 3 |

With Rp at 1 kΩ, the power while LINE is L is 5 V × 5 mA = 25 mW, less than half of 1/4 W.

## Values to check

| W1 | W2 | LINE |
| --- | --- | --- |
| 0 | 0 | H (5 V) |
| 0 | 1 | L |
| 1 | 0 | L |
| 1 | 1 | L |

| Item | Rp = 10 kΩ | Rp = 1 kΩ |
| --- | --- | --- |
| Time constant τ = Rp · C1 | 10 µs | 1 µs |
| Rise time (10 → 90 %) 2.2 τ | 22 µs | 2.2 µs |
| Current through Rp while LINE is L | 0.5 mA | 5 mA |
| L voltage of LINE (on-resistance × current) | about 2 mV | about 17 mV |
| Fall time (90 → 10 %) | about 12 ns | about 12 ns |

- Choosing Rp is a trade-off between "speed" and "current". The faster the line, the smaller Rp, but the current the side pulling L can sink (3 mA for I2C, 10-18) is the upper limit
- Without C1, the line capacitance is the ten-odd pF of the wiring and probe, and even with 10 kΩ the rise time is under 1 µs (the value changes with the probe capacitance; rough guide)

## Verification with LTspice

In `sim/16-open-drain.cir`, the 2N7000 is the same LEVEL 1 approximation as in the other exercises (threshold 2.1 V, assumption), with W1 = 10 kHz, W2 = 0 V and Rp stepped between 10 kΩ and 1 kΩ with .step.
For the truth table, four copies of the same circuit were placed side by side with DC inputs.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Truth table (W1, W2) = (0,0) / (0,1) / (1,0) / (1,1) | H / L / L / L | 5.00 V / 1.7 mV / 1.7 mV / 0.9 mV | Agrees |
| Rise time (Rp 10 kΩ) | 22 µs | 22.18 µs | Agrees |
| Rise time (Rp 1 kΩ) | 2.2 µs | 2.218 µs | Agrees |
| Fall time | about 12 ns | 12.4 ns, 12.7 ns | Agrees |
| Current in Rp while L (10 kΩ / 1 kΩ) | 0.5 mA / 5 mA | 0.500 mA / 4.98 mA | Agrees |
| L voltage (10 kΩ / 1 kΩ) | about 2 mV / 17 mV | 1.7 mV / 17.2 mV | Agrees (due to the 3.4 Ω on-resistance of the model; real parts differ) |

</details>

## Sources

Original work.

See also: [2N7000 datasheet (Vishay)](https://www.vishay.com/docs/70226/70226.pdf), [Open collector (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/オープンコレクタ)
