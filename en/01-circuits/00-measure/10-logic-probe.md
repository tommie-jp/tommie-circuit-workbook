---
book: circuits
chapter: 0
id: 0-10
title: Logic Probe and Audible Detector
tier: 200
source: 自作
board: BB
era: 古
ja: 4df7e58b173d358ba7e8d5b164928a36bb3c0141
---

# 0-10 Logic Probe and Audible Detector

When a digital circuit does not work, the first thing you want to know is "is this line H, L, or connected to nothing at all?".
A multimeter can read the voltage, but to go through many lines one after another, a **logic probe**, whose LEDs answer as soon as you touch the tip, is faster.
And to know **whether pulses are present at all**, the ear is faster than the eye. Connect an earphone through a capacitor and
a 1 kHz pulse train becomes a beep, 100 Hz a buzz, and silence means nothing is moving. Both were standard tools for people who built logic ICs
in the days before they owned an oscilloscope.

In this exercise the two are combined into one probe.

- **A red LED for H and a green LED for L** — two comparators (LM393) compare the input with two thresholds (a **window comparator**).
  H is above 2.91 V and L is below 1.46 V. In between (a floating line, that is, one connected to nothing) both are off
- **Sound** — the input goes through 0.1 µF to a crystal earphone. DC does not pass; only changes become sound

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/circuit/10-logic-probe.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Window-comparator logic probe (top), audio (bottom)
parts:
  TIP: port 1,12
  VCC: vcc 3,10 5V
  R4: resistor 3,10 3,12 1M
  R5: resistor 3,12 3,14 1M
  G1: ground 3,14
  VCC: vcc 7,1 5V
  RA: resistor 7,1 7,3 4.3k
  RB: resistor 7,3 7,8.5 3.0k
  RC: resistor 7,8.5 7,10 3.0k
  G2: ground 7,10
  U1A: opamp 11,4 +up LM393
  U1B: opamp 11,8 +up LM393
  VCC: vcc 14,1 5V
  R7: resistor 14,1 14,2.5 680
  D1: led 14,2.5 14,4 red
  VCC: vcc 15,5 5V
  R8: resistor 15,5 15,6.5 680
  D2: led 15,6.5 15,8 green
  C3: capacitor 9,12 11,12 100n
  R6: resistor 12,12 12,14 10k
  E1: earphone 14,12 14,14
  M1: voltmeter 16,12 16,14 l=$\mathrm{CH2}$
  G3: ground 12,14
  G4: ground 14,14
  G5: ground 16,14
  M2: voltmeter 5,12 5,14 l=$\mathrm{CH1}$
  G6: ground 5,14
wires:
  - 1,12 -- 3,12
  - 3,12 -- 5,12
  - 5,12 -- 9,12
  - 9,12 -- 9,6
  - 9,6 |- U1A.-
  - 9,6 |- U1B.+
  - 7,3 -| U1A.+
  - 7,8.5 -| U1B.-
  - U1A.out -| 14,4
  - U1B.out -| 15,8
  - 11,12 -- 12,12
  - 12,12 -- 14,12
  - 14,12 -- 16,12
notes:
  - text 13.3,4.7 left: H (red)
  - text 15.3,8.7 left: L (green)
  - text 9.3,6: X
style:
  grid: on
  pitch: 1.2
spice:
  U1A: vp=5 vn=0
  U1B: vp=5 vn=0
```

</details>

The input (TIP) connects to point X, which `R4` and `R5` (1 MΩ each) pull to 2.5 V. `U1A` and `U1B` are the two sections of an LM393 (the symbol is drawn as the same triangle as an op amp, but
the output is an **open collector**, a transistor that can only pull toward GND). The power of the LM393 (pin 8 VCC = 5 V, pin 4 GND) is not drawn.

- **Thresholds**: the divider of `RA`, `RB` and `RC` gives an upper threshold of 5 V × 6.0 k / 10.3 k = **2.91 V** and a lower one of 5 V × 3.0 k / 10.3 k = **1.46 V**
- **H**: when X exceeds 2.91 V, the − input of `U1A` is higher than its + input, and the output is pulled to GND. Through 5 V → `R7` → `D1` (red),
  (5 − 1.9 − 0.1) / 680 Ω ≈ **4.4 mA** flows and it lights (1.9 V is a rough guide for the forward voltage of a red LED, and 0.1 V is the voltage left at the LM393 output)
- **L**: when X falls below 1.46 V, the output of `U1B` is pulled to GND and `D2` (green) lights
- **Floating**: with nothing connected to TIP, X is at 2.5 V, between the two thresholds. Both are off. A multimeter shows only "2.5 V", but
  the probe tells you "neither H nor L". This helps find floating CMOS inputs (forgotten wiring)
- **Upper limit of the threshold**: the LM393 compares correctly even if one input rises to 5 V, as long as the other is within 0 to (VCC − 2 V) = 3 V
  (a note in the datasheet). This is why the upper threshold is 2.91 V
- **Input loading**: seen from TIP there are two 1 MΩ resistors and the 10 kΩ beyond `C3`. At DC this is 500 kΩ, which hardly pulls on the circuit being measured

**Audible detector**: only the changes in the TIP voltage pass through `C3` (0.1 µF) and appear across `R6` (10 kΩ) and the crystal earphone `E1`.
The time constant is 0.1 µF × 10 kΩ = 1 ms. For a 0 to 5 V, 1 kHz square wave, each jump gives a peak of ±3.1 V that decays in 1 ms (a differentiated waveform), and
the earphone produces a 1 kHz tone. A crystal earphone has a high impedance of several hundred kΩ or more, so it needs almost no current.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/breadboard/10-logic-probe.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Thresholds, LEDs left, X and earphone right
board: half
parts:
  U1: dip8 @ e12 LM393
  R8: resistor b5 b9 680
  D2: led c9 c13 green i=4.4mA vf=2.1V
  RC: resistor a14 -t14 3.0k
  RB: resistor c14 c18 3.0k cap=above
  RA: resistor b18 b22 4.3k
  R7: resistor h4 h8 680
  D1: led g8 g12 red i=4.4mA vf=1.9V
  R5: resistor j24 -b24 1M
  R4: resistor g24 g28 1M
  C3: capacitor/film b24 b28 100n cap=below:2,0
  R6: resistor a28 -t28 10k
  E1: speaker e28 e30 l=Earphone(100s-kΩ) cap=below:-1,1
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, W1, 1+, 1-, 2-, 2+]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  - +t3 -- +b3 red
  - a5 -- +t5 red
  - a12 -- +t12 red
  - a22 -- +t22 red
  - e18 -- f18 purple
  - h14 -- h18 purple
  - d15 -- d24 white
  - e24 -- f24 white
  - i13 -- i24 white
  - j15 -- -b15 black
  - j4 -- +b4 red
  - j28 -- +b28 red
  - a30 -- -t30 black
  - AD.W1 -- a24 yellow
  - c24 -- c25 blue
  - AD.1+ -- a25 blue
  - AD.1- -- -t26 black
  - AD.2- -- -t27 black
  - d28 -- d29 orange
  - AD.2+ -- a29 orange
```

</details>

The LM393 (U1) straddles the gap at columns 12 to 15. With the notch to the left, pins 1 to 4 run from the left along the lower row, and pins 5 to 8 from the right along the upper row.

- **Power**: V+ (5 V) to the top + rail and GND to the top − rail. The top and bottom + rails are joined at column 3 and the − rails at column 1. Pin 8 (above column 12) goes to the + rail and pin 4 (below column 15) to the bottom − rail
- **Thresholds (upper block)**: `RC` runs vertically from column 14 (pin 6 = 2IN−, the lower threshold) to the − rail. `RB` goes to column 18 (the upper threshold), and `RA` from column 22 to the + rail.
  The upper threshold crosses to the lower block with the purple wire, to pin 3 (1IN+, below column 14)
- **X (white wires)**: from pin 5 (2IN+, above column 15) to the top of column 24, and from column 24 down across the gap to pin 2 (1IN−, below column 13). Column 24 is TIP; W1 (yellow) and 1+ of CH1 (blue, via column 25) come in there.
  `R4` runs from the bottom of column 24 to column 28, and column 28 goes to the bottom + rail. `R5` runs from the bottom of column 24 to the bottom − rail
- **LEDs**: the green `D2` has its anode on column 9 (`R8` to the + rail) and its cathode on pin 7 (2OUT, above column 13). The red `D1` has its anode below column 8 (`R7` to the bottom + rail) and its cathode on pin 1 (1OUT, below column 12)
- **Earphone**: `C3` from column 24 to column 28, `R6` vertically from column 28 to the − rail, the earphone `E1` plugged into columns 28 and 30, and column 30 to the − rail. 2+ of CH2 is on column 29 (orange wire from column 28)

From 5 V flow about 4.4 mA for one LED, 0.5 mA for the divider and 0.4 mA for the LM393, within the range of V+ of the AD3.

## Instrument settings

The instruments are the AD3 Supplies (V+ = 5 V), Wavegen and Scope. W1 feeds various signals into TIP to check the answers of the LEDs and the sound, and the Scope views the wave at the earphone.

| Item | Value |
| --- | --- |
| Supplies | V+ at 5.0 V |
| Wavegen W1 | In the order to try: DC 0 V → DC 5 V → DC 2.0 V → square wave 1 Hz (0 to 5 V) → square wave 1 kHz (0 to 5 V, amplitude 2.5 V, offset 2.5 V) |
| Scope CH1 (TIP) | 2 V/div |
| Scope CH2 (earphone) | 2 V/div |
| Time | 500 µs/div (five periods of 1 kHz) |
| Trigger | CH1 rising, 2.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/scope/10-logic-probe.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 1 kHz on TIP (CH1), ±3.1 V spikes at earphone (CH2)
time: 500us/div
trigger: ch1 rising 2.5V
ch1: {wave: square 1kHz 2.5V offset 2.5V, range: 2V/div}
ch2: {wave: ch1 | hp 1ms, range: 2V/div}
measure: [vpp, vmax, vmin, freq]
```

</details>

CH2 in Fig. 3 jumps to +3.1 V each time TIP jumps from 0 to 5 V and to −3.1 V from 5 to 0 V, and returns toward 0 with the 1 ms time constant.
These peaks reach the earphone 1000 times a second each, and become a 1 kHz tone. The peaks do not reach ±5 V because they cannot fully return within half a period (0.5 ms)
(peak = 5 V / (1 + e<sup>−0.5</sup>) = 3.1 V).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Comparator (dual, DIP-8) | LM393 |
| RA | Resistor (1/4 W) | 4.3 kΩ |
| RB, RC | Resistor (1/4 W) | 3.0 kΩ |
| R4, R5 | Resistor (1/4 W) | 1 MΩ |
| R7, R8 | Resistor (1/4 W) | 680 Ω |
| D1 | LED (5 mm) | red (H) |
| D2 | LED (5 mm) | green (L) |
| C3 | Film capacitor | 0.1 µF (104) |
| R6 | Resistor (1/4 W) | 10 kΩ |
| E1 | Crystal earphone | A high-impedance type (for crystal radios). Drawn as a speaker in the wiring diagram |
| — | Power supply | V+ of the AD3 (5 V). When used as a probe, take 5 V and GND from the circuit being measured |

## Values to check

| What goes into TIP (W1) | Expected answer | What it tells you |
| --- | --- | --- |
| DC 0 V | Only green lights (4.4 mA) | L |
| DC 5 V | Only red lights (4.4 mA) | H |
| Nothing connected (W1 removed) | Both off. X is at 2.5 V | Floating. Hard to tell with a multimeter |
| DC 2.0 V | Both off | Between 1.46 and 2.91 V is "neither H nor L" (a CMOS input at an in-between voltage) |
| Square wave 1 Hz (0 to 5 V) | Red and green light alternately for 0.5 s each | The eye can follow slow pulses |
| Square wave 1 kHz (0 to 5 V) | Red and green both appear lit (each at half brightness). A 1 kHz beep from the earphone | Fast pulses blur together on the LEDs, but the sound tells you "it is moving" |
| CH2 (earphone) with the 1 kHz square wave | A ±3.1 V (6.2 Vpp) differentiated waveform | Fig. 3 |

Changing 1 kHz to 100 Hz or 3 kHz changes the pitch accordingly. Touching the outputs of a divider circuit (Chapter 10) in order,
you hear the pitch drop by one octave per stage, and you can tell at once where it stops.

## Verification with LTspice

`sim/10-logic-probe.cir` solves the .op of the window comparator of Fig. 1 with TIP at 0 V, 5 V, open (floated with 1 GΩ), 2.0 V and 3.2 V.
The LM393 is a behavioral model of an open-collector comparator (the output pulls to GND through 25 Ω, input current 0), and the LEDs use the model of 1-1; both are assumptions.
The earphone path is a .tran in `sim/10-logic-probe-ear.cir` (0 to 5 V, 1 kHz square wave), reading the maximum and minimum of the waveform from 20 to 30 ms.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Thresholds (upper, lower) | 2.91 V, 1.46 V | 2.913 V, 1.456 V | Match |
| TIP 0 V | green 4.4 mA, red 0 | green 4.31 mA, red 0 | Match |
| TIP 5 V | red 4.4 mA, green 0 | red 4.31 mA, green 0 | Match |
| Open | X 2.5 V, both 0 | X 2.499 V, both 0 | Match |
| TIP 2.0 V / 3.2 V | off / red | off / red 4.31 mA | Match |
| Earphone peaks (1 kHz) | ±3.1 V | +3.11 V, −3.11 V (6.22 Vpp) | Match |

</details>

## Sources

Original work.

See also: [LM393 datasheet (TI, SLCS005)](https://www.ti.com/lit/ds/symlink/lm393.pdf), [Logic probe (Wikipedia)](https://en.wikipedia.org/wiki/Logic_probe), [Lessons in Electric Circuits Vol. VI Chapter 4 (AC circuit experiments, Sensitive audio detector)](https://www.ibiblio.org/kuphaldt/electricCircuits/Exper/EXP_4.html)
