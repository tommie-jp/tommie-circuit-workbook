---
book: analog-discovery
chapter: 10
id: 10-8
title: Ground loops
tier: 200
source: 自作 (計器の操作は Digilent の Using the Oscilloscope)
board: BB
ja: 250bd6cdcdb1cedf2c05a482e893d95511b1dd66
---

# 10-8 Ground loops

GND is drawn as "the point at 0 V," but a real GND wire has resistance. When the return of a large current (a motor, LEDs, a switching supply) and the return of a small signal (a sensor)
pass through the same GND wire, a voltage of current × wire resistance is added to the sensor signal. This is called **common-impedance coupling**.
Doubling the GND wire into a loop only splits the current between the two wires, so the added voltage is only halved.
The fix is to take the return of the large current off the sensor's GND wire (**single-point grounding**).

In this exercise the resistance of the GND wire is exaggerated with 1 Ω (ohm) resistors RG1 and RG2 (a real jumper wire is about 0.05 Ω as a rough guide),
and the return of a 22 mA load, switched on and off at 1 kHz by a 2N7000, is passed through it. A voltage divider (R2, R3) putting out 104 mV stands in for the sensor, and
the AD3's **Scope** compares measuring from the AD3's GND (CH1) with measuring differentially from the sensor's GND (CH2).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/circuit/08-ground-loop.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Load return current through the sensor GND (RG1, RG2)
parts:
  VP: vsource 2,3 2,7 5
  G1: ground 2,9
  W1: square 4,4 4,9 l=$\mathrm{W1}$
  R1: resistor 6,1 6,3 220
  Q1: nmos 6,4 2N7000
  R2: resistor 9,1 9,4 47k
  R3: resistor 9,4 9,6 1k
  RG1: resistor 8,6 8,9 1
  RG2: resistor 10,6 10,9 1
  M2: voltmeter 11,4 11,6 l=$\mathrm{CH2}$
  M1: voltmeter 13,4 13,9 l=$\mathrm{CH1}$
wires:
  - 2,1 -- 2,3
  - 2,7 -- 2,9
  - 2,1 -- 6,1 -- 9,1
  - 6,3 -- Q1.D
  - Q1.G -- 4,4
  - Q1.S -- 6,6
  - 6,6 -- 8,6 -- 9,6 -- 10,6 -- 11,6
  - 9,4 -- 11,4 -- 13,4
  - 2,9 -- 4,9 -- 8,9 -- 10,9 -- 13,9
notes:
  - text 7,5.6: B
  - text 6,9.4: A
style:
  grid: on
  pitch: 1.2
```

</details>

- A is the AD3's GND (the reference of the instruments and the supply), and B is the sensor's GND. RG1 and RG2 (1 Ω) between A and B are the GND wire
- V<sub>P</sub> is V+ of the AD3 (5 V). R1 (220 Ω) is the load, and Q1 (2N7000) is opened and closed by W1 (a 0–5 V square wave at 1 kHz). When on, 22 mA flows and returns from the S of Q1 through B to A
- R2 (47 kΩ) and R3 (1 kΩ) stand in for the sensor. The output is 5 V × 1 / 48 ≈ 104 mV as seen from B
- CH1 is the sensor output seen from A (1− on A), and CH2 the output seen from B (2− on B). The AD3's Scope has differential inputs, so 2− can go anywhere
- Cases compared: (1) remove RG2 (one GND wire), (2) as in Fig. 1 (a loop of two wires), (3) take the wire from the S of Q1 off B and return it straight to A, and remove RG1 (single-point grounding; the return of Q1 does not pass through RG2)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/breadboard/08-ground-loop.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Top blue rail is A, bottom blue rail is B
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies, W1, 1−)
    pins: [V+, GND, W1, 1-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (1+, 2+, 2−)
    pins: [2+, 1+, 2-]
  Q1: transistor c10 c11 c12 2N7000
  R1: resistor b12 b15 220
  R2: resistor g14 g18 47k
  R3: resistor h18 h21 1k
  RG1: resistor c23 h23 1
  RG2: resistor c27 h27 1
wires:
  - AD.V+ -- +t3 red
  - AD.W1 -- a11 green
  - AD.GND -- -t6 black
  - AD.1- -- -t20 black
  - +t15 -- a15 red
  - e10 -- f10 blue
  - j10 -- -b10 blue
  - +t2 -- +b2 red
  - j14 -- +b14 red
  - j21 -- -b21 blue
  - a23 -- -t23 black
  - j23 -- -b23 blue
  - a27 -- -t27 black
  - j27 -- -b27 blue
  - AD1.1+ -- j18 orange
  - AD1.2+ -- i18 yellow
  - AD1.2- -- -b25 blue
```

</details>

- The top blue rail is A (the AD3's GND and 1−) and the bottom blue rail is B. Wires to B are blue and wires to A are black, so they are not mixed up
- RG1 (column 23) and RG2 (column 27) are plugged in vertically across the gap, the upper end to the top blue rail and the lower end to the bottom blue rail
- Q1 (2N7000), with the flat side toward you, is S, G, D from the left (columns 10, 11, 12). R1 goes on D (columns 12–15, from column 15 to the top red rail), W1 on G, and S crosses the gap to the bottom blue rail (B)
- The sensor's R2 runs from the bottom red rail (V+, joined to the top red rail in column 2) through column 14 to column 18, and R3 from column 18 through column 21 to the bottom blue rail (B). Column 18 is the output, where 1+ and 2+ touch
- For case (3), pull out the `j10 -- -b10` wire, run a black wire from the S of Q1 (column 10 of the lower block) to the top blue rail, and remove RG1
- The current is at most 22 mA, within the range of the breadboard. R1 dissipates 0.11 W while on (0.06 W on average)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V |
| Wavegen | W1: Square, 1 kHz, Offset 2.5 V, Amplitude 2.5 V (0–5 V) |
| Scope | CH1 and CH2 both 10 mV/div, Offset −100 mV (rough guide), 200 µs/div (µs is microseconds). Trigger on the CH1 rising edge at 115 mV |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/scope/08-ground-loop.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 One GND wire, CH1 jumps 22 mV, CH2 flat
time: 200us/div
trigger: ch1 rising 115mV
ch1: {wave: square 1kHz 11mV offset 115mV, range: 10mV/div, position: -10div}
ch2: {wave: dc 104mV, range: 10mV/div, position: -10div}
measure: [vpp, avg]
```

</details>

Fig. 3 is the screen for case (1) (calculated). CH1 becomes a square wave jumping between 104 mV and 126 mV each time the load turns on. The added 22 mV is RG1 × 22 mA,
a fifth of the sensor output. CH2 measures from the same GND as the sensor, so only 0.5 mV of jump remains.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 220 Ω (load. 22 mA and 0.11 W while on) |
| R2 | Resistor (1/4 W) | 47 kΩ |
| R3 | Resistor (1/4 W) | 1 kΩ |
| RG1, RG2 | Resistor (1/4 W) | 1 Ω (stand-in for the GND wire. 0.5 mW dissipated) |
| Q1 | N-channel MOSFET | 2N7000 |
| — | Power supply | V+ of the AD3's Supplies (5 V) |
| — | Instruments | AD3 Wavegen (W1 = gate of Q1) and Scope (CH1 = from A, CH2 = from B) |

## Values to check

Calculated (the LTspice values below). The jump of CH1 (Vpp) when the load turns on is the voltage added by the GND wire.

| Case | CH1 (from A) | Jump of CH1 | CH2 (from B) | What it shows |
| --- | --- | --- | --- | --- |
| (1) one GND wire | 104 → 126 mV | **22 mV** | 104 mV (0.5 mV jump) | 22 mA × 1 Ω is added as it is |
| (2) a loop of two wires | 104 → 115 mV | 11 mV | 104 mV | the current splits between two wires and is only halved |
| (3) single-point grounding | 104 mV | 0 mV | 104 mV | the load return no longer passes through B, so it disappears |

- **Adding wires in a loop does not remove it as long as a common part remains.** It disappears when the return of the large current and the return of the signal are separated
- The inputs of the AD3's Scope are differential, and almost no current flows in 1− and 2− (the input is 1 MΩ). So putting 2− of CH2 on B creates no new loop
- If you measure the same place with a **general-purpose oscilloscope** (one whose BNC outer shell is connected to the protective earth of the AC 100 V outlet), the probe's GND clip becomes
  a second GND wire. If both the PC (the AD3's USB) and the oscilloscope are connected to earth, a loop through the outlet's earth forms,
  and part of the load current and induction at the 50 / 60 Hz of the mains flow in it (a 50 Hz or 60 Hz wobble rides on the reading). The circuit of this exercise is not connected directly to an outlet, but
  remember that the way the instruments are earthed can create a loop
- With a real jumper wire (about 0.05 Ω for 20 cm as a rough guide) the jump is about 1 mV. For a 14-bit ADC or a microphone amplifier this 1 mV matters

## Verification with LTspice

`sim/08-ground-loop.cir` runs Fig. 1 for 5 ms and reads 3–5 ms. The parameter `k` switches between the three cases. The 2N7000 is the same assumed model as in the 02-transistors exercises.

<details><summary>Results table</summary>

| Item | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Load current | 22 mA | 22.3 mA | agrees |
| Jump of CH1 (1), (2), (3) | 22, 11, 0 mV | 22.1, 11.1, 0 mV | agrees |
| Low side of CH1 | 104 mV | 104.0 mV | agrees |
| Jump of CH2 (1) | 0.5 mV | 22.1 mV ÷ 48 = 0.46 mV (difference of V(s) and V(b)) | agrees |

</details>

## Sources

Original work. The instrument names and operations are from Digilent's [Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
See also: [Ground loop (electricity) (Wikipedia)](https://en.wikipedia.org/wiki/Ground_loop_(electricity))
