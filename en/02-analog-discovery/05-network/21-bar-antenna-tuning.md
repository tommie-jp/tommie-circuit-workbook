---
book: analog-discovery
chapter: 5
id: 5-21
title: Tuning curve of a bar antenna and a variable capacitor
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 63debc211e66d206f560abbb1a90c6786f03ec13
---

# 5-21 Tuning curve of a bar antenna and a variable capacitor

The front end of an AM radio is a parallel resonant circuit of the bar antenna coil L and a variable capacitor C, which picks out strongly only the station at
f<sub>0</sub> = 1/(2π√(LC)) (π is pi). Connect a polyvaricon in parallel with the bar antenna measured in 6-8 (L ≈ 330 µH, Q ≈ 100 as a rough guide) and
draw the **tuning curve** (the resonance peak) with Network. Check how far the peak moves when you turn the variable capacitor (the receivable range)
and how sharp the peak is (Q, the power to separate neighboring stations). It is the same circuit as the front end of 9-2 of the Circuits book (the crystal radio).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/21-bar-antenna-tuning.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 weakly via 470 kΩ, CH2 across the tuned L and VC
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  G1: ground 1,3
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G2: ground 3,3
  Rinj: resistor 3,1 6,1 470k l=$\mathrm{R_{inj}}$
  Lant: inductor 7,1 7,3 330u l=$\mathrm{L_{ANT}}$
  G3: ground 7,3
  VC: capacitor-var 9,1 9,3 260p l=$\mathrm{VC}$
  G4: ground 9,3
  M2: voltmeter 11,1 11,3 l=$\mathrm{CH2}$
  G5: ground 11,3
wires:
  - 1,1 -- 3,1
  - 6,1 -- 7,1
  - 7,1 -- 9,1
  - 9,1 -- 11,1
```

</details>

- R<sub>inj</sub> (470 kΩ) isolates the signal source from the tuned circuit. Connecting W1 (0 Ω) directly would short the tuned circuit and there would be no peak.
  In a radio, the radio wave coming in from the antenna plays the part of this "weak injection"
- L<sub>ANT</sub> is the whole winding of the bar antenna (the same two ends as in 6-8). VC is a polyvaricon (for AM, about 260 pF maximum and 20 pF minimum)
- The CH2 input (1 MΩ ∥ 24 pF, AD3 specification) is also in parallel with the tuned circuit. The 24 pF adds to the variable capacitor, and the 1 MΩ lowers Q

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/21-bar-antenna-tuning.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (antenna and VC off the board)
board: half
parts:
  Rinj: resistor c5 c12 470k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1-, GND, 1+, W1, 2+, 2-]
  ANT:
    type: device
    at: bottom
    label: Bar Antenna
    pins: [B, A]
  VC:
    type: device
    at: bottom
    label: Polyvaricon
    pins: [A, B]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.GND -- -t3 black
  - AD.1- -- -t2 black
  - AD.2+ -- a12 blue
  - AD.2- -- -t14 black
  - d12 -- g12 white
  - ANT.A -- j12 brown
  - ANT.B -- -b10 brown
  - VC.A -- i13 green
  - h12 -- h13 white
  - VC.B -- -b17 green
  - -b1 -- -t1 black
```

</details>

- R<sub>inj</sub> goes from column 5 (W1, CH1) to column 12 (the top end of the tuned circuit). CH2 (2+) goes into column 12, and a white wire carries it across the gap to the lower block
- The bar antenna and the polyvaricon cannot be plugged into the board, so, as in 6-8, they are drawn as **devices off the board**. Connect the two leads of each
  to columns 12 and 13 and to the bottom − rail (a short white wire joins column 13 to column 12). Keep the leads short and do not bundle them (their capacitance also adds to the tuning C)
- The GND, 1− and 2− of the AD3 go to the top − rail, and the GND sides of the antenna and the variable capacitor to the bottom − rail. The black wire at column 1 joins the two rails

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Amplitude 1 V, Offset 0 V |
| Network | Start 300 kHz, Stop 2 MHz, Log, Steps 1001 (many points because the peak is narrow), Reference: Channel 1 |
| Three sweeps | Sweep with the variable capacitor at maximum (vanes fully in), midway and minimum (fully out) |
| Reading the peak | Read the frequency and height of the top of the peak, and the width between the two points 3 dB below it. Q<sub>L</sub> = f<sub>0</sub> ÷ width |

The peaks are narrow, 7–21 kHz wide. Even with Steps at 1001, a logarithmic sweep from 300 kHz to 2 MHz has about 1.9 kHz between points, so
to read the width, sweep again over only ±50 kHz around the peak.

Fig. 3 is the time waveform at the top of the peak (757 kHz) with the variable capacitor at 100 pF (calculated). CH2 is 0.224 of CH1, and the phase is almost 0° (at resonance the currents of L and C cancel,
and the tuned circuit looks like a resistor).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/21-bar-antenna-tuning.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 VC 100 pF at 757 kHz, CH2 0.22×, phase almost 0°
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 757kHz 1V, range: 500mV/div}
ch2: {wave: sine 757kHz 0.224V, range: 100mV/div}
measure: [vpp, phase]
```

</details>

CH1 is at 500 mV/div and CH2 at 100 mV/div.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| L<sub>ANT</sub> | Ferrite bar antenna for AM (the one measured in 6-8) | about 330 µH (whole winding), Q about 100 (rough guide) |
| VC | Polyvaricon (for AM, single section) | about 260 pF maximum and 20 pF minimum (varies by product; on a two-section type use the larger section) |
| R<sub>inj</sub> | Resistor (1/4 W, weak injection) | 470 kΩ |
| — | Power supply | not used |
| — | Instrument | AD3 W1, Scope 1+ (W1) and 2+ (tuned circuit) |

## Values to check

Calculated values with L = 330 µH, Q = 100 (at the tuned frequency), and a stray capacitance of 10 pF (wiring and the coil itself; assumed) plus the 24 pF of CH2 added to the variable capacitor.
The loss of the tuned circuit is represented by a parallel resistance R<sub>p</sub> = Q × 2πf<sub>0</sub>L, and the 1 MΩ of CH2 and R<sub>inj</sub> also act in parallel (Q<sub>L</sub> is the Q including the load).

| Variable capacitor | Total C | f<sub>0</sub> | Peak height | Q<sub>L</sub> | −3 dB width |
| --- | --- | --- | --- | --- | --- |
| 260 pF (maximum) | 294 pF | **511 kHz** | 0.169 times (−15.4 dB) | 75 | 6.8 kHz |
| 100 pF | 134 pF | **757 kHz** | 0.224 times (−13.0 dB) | 67 | 11.3 kHz |
| 20 pF (minimum) | 54 pF | **1.19 MHz** | 0.296 times (−10.6 dB) | 56 | 21.1 kHz |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/21-bar-antenna-tuning.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Peak moves 511 kHz to 1.19 MHz, wider at the top end
x: Frequency Hz log 300k..2M
y: Gain dB -50..-5
lines:
  VC 260 pF dB: -20*log10(sqrt(5.906^2+(470k*(2*pi*x*294p-1/(2*pi*x*330u)))^2))
  VC 100 pF dB: -20*log10(sqrt(4.465^2+(470k*(2*pi*x*134p-1/(2*pi*x*330u)))^2))
  VC 20 pF dB: -20*log10(sqrt(3.371^2+(470k*(2*pi*x*54p-1/(2*pi*x*330u)))^2))
notes:
  - band 531k 1602k: AM broadcast (Japan)
  - mark 511k
  - mark 757k
  - mark 1.19M
```

</details>

What it shows:

- **This combination tunes from 511 kHz to 1.19 MHz.** It does not reach the top of the Japanese AM broadcast band (531–1602 kHz) because
  the 24 pF of CH2 and the 10 pF of stray capacitance push the minimum capacitance up to 54 pF. In a radio without CH2 the minimum is about 30 pF, and
  the top end approaches 1.6 MHz. An example of the measuring tool changing what it measures (5-20)
- **f<sub>0</sub> is inversely proportional to the square root of C.** Changing C by 5.4 times, 294 pF → 54 pF, moves f<sub>0</sub> only √5.4 = 2.3 times
- **The higher the frequency, the wider the peak.** Width = f<sub>0</sub>/Q<sub>L</sub>; f<sub>0</sub> rises, and on top of that the load of R<sub>inj</sub> and the 1 MΩ of CH2 lowers Q<sub>L</sub>.
  This is one reason why higher-frequency stations suffer more interference in a radio
- The phase of the peak crosses 0°: + below the top (the coil wins) and − above it (the capacitor wins). Reading the top at 0° of phase is reliable
- The total C can be worked back from the measured f<sub>0</sub> (C = 1/((2πf<sub>0</sub>)² L)). This also calibrates the dial of the variable capacitor

## Verification with LTspice

`sim/21-bar-antenna-tuning.cir` runs an AC analysis of Fig. 1 with L 330 µH, Q 100, a stray capacitance of 10 pF and CH2 1 MΩ ∥ 24 pF (an **assumption**; L and Q are the rough guides of 6-8).
The variable capacitor was stepped through 260 pF, 100 pF and 20 pF, and the peak frequency, height, Q<sub>L</sub> and width were read.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Peak with 260 pF | 511 kHz, −15.4 dB, Q<sub>L</sub> 75, 6.8 kHz | 511.1 kHz, −15.44 dB, 75.1, 6.80 kHz | Match |
| Peak with 100 pF | 757 kHz, −13.0 dB, Q<sub>L</sub> 67, 11.3 kHz | 756.9 kHz, −13.00 dB, 67.2, 11.26 kHz | Match |
| Peak with 20 pF | 1.19 MHz, −10.6 dB, Q<sub>L</sub> 56, 21.1 kHz | 1.193 MHz, −10.56 dB, 56.5, 21.12 kHz | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The input impedance of CH2 is from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
The L and Q of the bar antenna and the capacitance range of the polyvaricon are rough guides for common AM radio parts.
