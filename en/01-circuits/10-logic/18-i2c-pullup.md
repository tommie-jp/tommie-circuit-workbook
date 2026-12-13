---
book: circuits
chapter: 10
id: 10-18
title: Electrical Side of the I2C Bus — Pull-ups and Capacitance
tier: 200
source: 自作 (数の決まりは NXP の I2C-bus specification UM10204)
era: 今
ja: ceeac4ecd12dcec2f5de9195dc7aa94d83145b37
---

# 10-18 Electrical Side of the I2C Bus — Pull-ups and Capacitance

I2C is a bus that hangs many microcontrollers and sensors on two wires, SDA (data) and SCL (clock).
Every IC is an open drain as in 10-16 and only ever pulls a line L or lets go. Only the pull-up resistor Rp brings it back to H.
When the Pico 2 was connected to a temperature sensor over I2C in 11-5, the pull-up was 4.7 kΩ. This exercise checks how to choose that value, using only the electrical behavior of the line.

A line has capacitance C<sub>b</sub> (the bus capacitance) from the wiring and the inputs of the ICs hanging on it. A released line returns by Rp charging C<sub>b</sub>, so
if Rp is too large, the next bit arrives before the line has fully returned to H. If it is too small, the IC pulling L cannot sink all the current.

## Equations checked in this experiment

The I2C specification (UM10204) defines the rise time t<sub>r</sub> as the time from 30 % to 70 % of V<sub>DD</sub>: at most 1000 ns in standard mode (100 kHz)
and at most 300 ns in fast mode (400 kHz). An L must be 0.4 V or less while sinking 3 mA. The bus capacitance is at most 400 pF.

- Time from 30 % → 70 %: t<sub>r</sub> = R<sub>p</sub> C<sub>b</sub> × ln(0.7 ÷ 0.3) ≈ 0.8473 R<sub>p</sub> C<sub>b</sub>
- Upper limit of R<sub>p</sub>: R<sub>p</sub> ≤ t<sub>r</sub> ÷ (0.8473 C<sub>b</sub>)
- Lower limit of R<sub>p</sub>: R<sub>p</sub> ≥ (V<sub>DD</sub> − 0.4 V) ÷ 3 mA. 1.53 kΩ at 5 V, 0.97 kΩ at 3.3 V

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/18-i2c-pullup.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 I2C SCL (2N7000 pulls, Rp lifts, Cb bus capacitance)
parts:
  VCC: vcc 8,1 5V
  Rp: resistor 8,1 8,3 4.7k
  Q1: nmos 5,5 2N7000
  GQ1: ground 5,6
  Cb: capacitor 10,3 10,5 330p
  GCb: ground 10,5
  SCL: port 12,3 inout
  W1: port 2,5 in
wires:
  - Q1.D -- 5,3 -- 8,3
  - 8,3 -- 10,3
  - 10,3 -- 12,3
  - Q1.S -- 5,6
  - 2,5 -| Q1.G
notes:
  - text 1,8 small left: "Swap Cb (100, 330 pF) and Rp (2.2k, 4.7k, 10k) to compare"
style:
  grid: on
  pitch: 1.2
```

</details>

- Q1 (2N7000) stands in for the output of an IC that pulls SCL L. W1 (100 kHz, 0 to 5 V) drives the gate, and SCL is pulled only while it is 5 V
- Rp pulls SCL up to 5 V. Cb (330 pF or 100 pF) stands in for the bus capacitance; on a real bus it is the sum of the wiring (a rough guide is several tens of pF per 1 m) and
  the inputs of the ICs hanging on it (a rough guide is 10 pF each)
- The bus in this exercise is 5 V. When connecting to the Pico 2 it is 3.3 V, which changes V<sub>DD</sub> in the equations above and the 30 % and 70 % voltages (0.99 V and 2.31 V). To put 5 V and 3.3 V ICs
  on the same bus, insert the shifter of 10-17
- SDA is a line of the same form and follows the same equations (this exercise builds only the one SCL line)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/breadboard/18-i2c-pullup.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (swap Rp and Cb to compare)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 Supplies, Wavegen, Scope
    pins: [GND, V+, 1+, W1, 2+, 1-, 2-]
  Q1: transistor e5 e6 e7 2N7000
  Rp: resistor c7 c11 4.7k cap=right
  Cb: capacitor/ceramic b7 b9 330p cap=right
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t1 black
  - a5 -- -t5 black
  - a9 -- -t9 black
  - a11 -- +t11 red
  - b6 -- b3 yellow
  - AD.1+ -- a3 white
  - AD.W1 -- a6 yellow
  - AD.1- -- -t8 black
  - AD.2+ -- a7 blue
  - AD.2- -- -t13 black
```

</details>

- The power supply is V+ (5 V) of Supplies on the AD3 into the top red rail, and GND into the top blue rail
- Q1 (2N7000) is at columns 5 to 7, S, G, D with the flat face toward you (sources disagree, so check the real part with a multimeter). S (column 5) goes to the blue rail
- D (column 7) is SCL. It goes to +5 V through Rp (columns 7 to 11) and a red wire, and to GND through Cb (marked 331, columns 7 to 9) and a black wire
- Plug W1 into G (column 6), carry it to column 3 with a yellow wire and plug 1+ in there. 2+ goes to SCL (column 7)
- Swap Rp among 2.2 kΩ, 4.7 kΩ and 10 kΩ and Cb between 330 pF (331) and 100 pF (101), and measure the 6 rise times.
  The probe and wiring of the AD3 oscilloscope also have capacitance, so measuring the rise time with Cb removed shows how much they add
- The current is 5 V ÷ Rp through Rp while SCL is L, 2.3 mA even with 2.2 kΩ. This is within the breadboard limits and within Supplies on the AD3

## Instrument settings

The instruments are Supplies, Wavegen (W1) and Scope on the AD3. Zoom in on the rising edge of SCL at 1 µs per division, place cursors at 30 % (1.5 V) and 70 % (3.5 V), and read the time.

| Item | Value |
| --- | --- |
| Supplies | V+ at 5 V |
| W1 | Square, 100 kHz, 0 to 5 V (Amplitude 2.5 V, Offset 2.5 V) |
| CH1 (1+) | Gate (W1). 2 V/div, 0 V one division up from the bottom |
| CH2 (2+) | SCL. Same scale as CH1 |
| Time | 1 µs/div, trigger on the rising edge of CH1 at 2.5 V, trigger point at the left edge |
| Cursors | X1 = 5.55 µs (SCL at 1.5 V), X2 = 6.87 µs (SCL at 3.5 V) — with Rp 4.7 kΩ and Cb 330 pF |
| Measurements | Frequency (to confirm the 100 kHz of W1) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/scope/18-i2c-pullup.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 4.7 kΩ, 330 pF, SCL 30 to 70 % in 1.3 µs (calc.)
time: 1us/div
trigger: ch1 rising 2.5V at -5div
ch1: {wave: square 100kHz 2.5V offset 2.5V, range: 2V/div, position: -3div}
ch2: {wave: = step(t-5us)*5V*(1-exp(-(t-5us)/1.551us)), range: 2V/div, position: -3div}
cursors: [5.553us, 6.868us]
measure: [freq]
notes:
  - text ch2 5.553us 1.5V: 30 %
  - text ch2 6.868us 3.5V: 70 %
```

</details>

- Fig. 3 is the ideal waveform made by calculation (τ (tau) = 4.7 kΩ × 330 pF = 1.55 µs). From 0 to 5 µs Q1 pulls SCL to 0 V. When it lets go at 5 µs,
  SCL heads for 5 V with τ and takes 1.31 µs from 30 % to 70 % (1.33 µs in LTspice, because of the capacitance of Q1)
- This line cannot meet the standard-mode limit (1000 ns). Lowering Rp to 2.2 kΩ gives 0.62 µs, which fits
- The falling edge is pulled directly by Q1, so it takes about 10 ns, a vertical line on this time axis (10-16)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | N-channel MOSFET | 2N7000 (TO-92) |
| Rp | Resistor (1/4 W), pull-up | 2.2 kΩ, 4.7 kΩ, 10 kΩ (swapped) |
| Cb | Ceramic capacitor (C0G), stands in for the bus capacitance | 330 pF (331), 100 pF (101) |
| — | Power supply, signal source and instruments | Analog Discovery 3 |

With Rp at 2.2 kΩ, the power while L is 5 V × 2.3 mA = 11 mW, less than half of 1/4 W.

## Values to check

Rise time t<sub>r</sub> from 30 % → 70 % (calculated as 0.8473 R<sub>p</sub> C<sub>b</sub>; LTspice in parentheses). Standard mode allows at most 1000 ns, fast mode at most 300 ns.

| C<sub>b</sub> \ R<sub>p</sub> | 2.2 kΩ | 4.7 kΩ | 10 kΩ |
| --- | --- | --- | --- |
| 100 pF | 186 ns (195 ns): fast mode too | 398 ns (418 ns): standard only | 847 ns (889 ns): standard only |
| 330 pF | 615 ns (624 ns): standard only | 1314 ns (1334 ns): neither | 2796 ns (2837 ns): neither |

| Item | Value (5 V bus) |
| --- | --- |
| Lower limit of R<sub>p</sub> (0.4 V at 3 mA) | (5 V − 0.4 V) ÷ 3 mA = 1.53 kΩ → 1.6 kΩ or more in E24 |
| Upper limit of R<sub>p</sub> (standard mode, C<sub>b</sub> 100 pF / 330 pF) | 11.8 kΩ / 3.58 kΩ |
| Upper limit of R<sub>p</sub> (fast mode, C<sub>b</sub> 100 pF / 330 pF) | 3.54 kΩ / 1.07 kΩ (below the lower limit, so it cannot be done with 330 pF) |
| Current through Rp while L (2.2 kΩ / 10 kΩ) | 2.3 mA / 0.5 mA |

- 4.7 kΩ is common because on a 3.3 V or 5 V bus with short wiring of small capacitance (around 100 pF) it fits standard mode with margin, and the current stays around 1 mA
- Sensor boards (modules) often carry their own pull-ups. Connecting several puts them in parallel, which lowers the resistance and can go below the lower limit (11-5)

## Verification with LTspice

In `sim/18-i2c-pullup.cir`, the 2N7000 is the same LEVEL 1 approximation as in the other exercises (including a 10 pF drain capacitance; assumption), and the 6 combinations of (R<sub>p</sub>, C<sub>b</sub>) were solved as 6 copies of the same circuit side by side.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| t<sub>r</sub> (2.2 kΩ, 100 pF / 4.7 kΩ, 100 pF / 10 kΩ, 100 pF) | 186 / 398 / 847 ns | 195 / 418 / 889 ns | Agrees (5 % longer, because of the capacitance of Q1) |
| t<sub>r</sub> (2.2 kΩ, 330 pF / 4.7 kΩ, 330 pF / 10 kΩ, 330 pF) | 615 / 1314 / 2796 ns | 624 / 1334 / 2837 ns | Agrees |
| Current while L (2.2 kΩ / 10 kΩ) | 2.3 mA / 0.5 mA | 2.27 mA / 0.500 mA | Agrees |
| L voltage (2.2 kΩ / 10 kΩ) | a few mV | 7.8 mV / 1.7 mV | Agrees |

</details>

## Sources

Original work. The numerical rules (30 % and 70 %, 1000 ns and 300 ns, 0.4 V at 3 mA, 400 pF) follow the NXP I2C-bus specification and user manual (UM10204).

See also: [I2C (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/I2C), [2N7000 datasheet (Vishay)](https://www.vishay.com/docs/70226/70226.pdf)
