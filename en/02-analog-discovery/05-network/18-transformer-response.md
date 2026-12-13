---
book: analog-discovery
chapter: 5
id: 5-18
title: Frequency response of a transformer
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: d5b15e5c144abe7d04dc484b99a0282b553a8caf
---

# 5-18 Frequency response of a transformer

We learn that a transformer is "a part that changes voltage by its turns ratio" (6-1 of the Circuits book). That holds only within a certain band.
At low frequencies the inductance of the primary winding (the magnetizing inductance) acts as if it were shorting the signal source, and the response falls;
at high frequencies the part of the two windings that is not coupled (the leakage inductance) comes in series, and the response falls.
In this exercise Network sweeps a 1:1 transformer with 20 turns each on an FT37-43 ferrite toroidal core,
and checks that **the low end of the band is set by R/L**, with the source and load resistors changed between 100 Ω and 1 kΩ.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/18-transformer-response.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Transformer transmission (Rs and RL 100 Ω or 1 kΩ)
parts:
  W1: sine 1,2 1,4 l=$\mathrm{W1}$
  G1: ground 1,4
  M1: voltmeter 2.5,2 2.5,4 l=$\mathrm{CH1}$
  G6: ground 2.5,4
  Rs: resistor 2.5,2 4.5,2 100 l=$\mathrm{R_s}$
  T1: transformer 6,3 20t-20t
  G2: ground 4.5,4.5
  G3: ground 7.5,4.5
  RL: resistor 8.5,2 8.5,4.5 100 l=$\mathrm{R_L}$
  G4: ground 8.5,4.5
  M2: voltmeter 10,2 10,4 l=$\mathrm{CH2}$
  G5: ground 10,4
wires:
  - 1,2 -- 2.5,2
  - 4.5,2 -- 5,2
  - 5,2 |- T1.A1
  - T1.A2 -| 4.5,4.5
  - T1.B1 -| 7.5,2
  - 7.5,2 -- 8.5,2
  - 8.5,2 -- 10,2
  - T1.B2 -| 7.5,4.5
style:
  pitch: 1.6
```

</details>

- T1 is 1:1 (20 turns : 20 turns). A1 and B1 are the starts of the windings, and CH2 comes out in the same direction as CH1 (phase 0°)
- R<sub>s</sub> stands in for the source resistance and R<sub>L</sub> is the load. The figure shows 100 Ω. **Change both to 1 kΩ and sweep a second time**
- The gain inside the band is R<sub>L</sub>/(R<sub>s</sub> + R<sub>L</sub>) = 1/2 (−6.02 dB). A 1:1 transformer passes the resistor divider as it is

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/18-transformer-response.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (T1 is FT37-43, 20 turns each)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, GND, 1-, 2+, 2-]
  Rs: resistor c5 c10 100
  T1: transformer/toroid b10(A1) b13(A2) b18(B1) b21(B2) FT37-43 20t:20t
  RL: resistor e18 e21 100 cap=right
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.GND -- -t7 black
  - a13 -- -t13 black
  - a21 -- -t21 black
  - AD.1- -- -t11 black
  - AD.2+ -- a18 blue
  - AD.2- -- -t19 black
```

</details>

- T1 is wound as in 6-8 of the Circuits book: on an FT37-43, 20 turns of about 0.4 mm enameled wire for the primary, and 20 turns for the secondary over it (same winding direction).
  The primary is at column 10 (A1, start) and column 13 (A2), the secondary at column 18 (B1, start) and column 21 (B2)
- R<sub>s</sub> goes from column 5 (W1, CH1) to column 10, and R<sub>L</sub> between columns 18 and 21 (across the secondary). A2 and B2 go to the top − rail
- All parts are in the upper block only, and the AD3 is on the top strip. Measure with the wires on the 2×15 header as they are

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Amplitude 1 V, Offset 0 V (with 100 Ω the current is at most 5 mA, well below the 30 mA of Wavegen) |
| Network | Start 1 kHz, Stop 10 MHz, Log, Steps 201, Reference: Channel 1 |
| Second sweep | Change R<sub>s</sub> and R<sub>L</sub> to 1 kΩ and repeat the same sweep |

Above 3 MHz the stray capacitance of the breadboard (Chapter 8) and the input bandwidth of the AD3 (9 MHz) start to matter, so read that region as a rough guide.
The ratio CH2/CH1 is taken, so any drop in the Wavegen output cancels out.

Fig. 3 is the time waveform at the low end of the band (56.6 kHz) with R<sub>s</sub> = R<sub>L</sub> = 100 Ω (calculated). CH2 is 0.350 V, 1/√2 of the in-band value (0.494 V),
and **leads** by 45° (like the −3 dB point of a high-pass filter).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/18-transformer-response.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 100 Ω at 56.6 kHz, CH2 0.35×, 45° ahead (low end)
time: 5us/div
trigger: ch1 rising 0V
ch1: {wave: sine 56.6kHz 1V, range: 500mV/div}
ch2: {wave: sine 56.6kHz 0.350V phase 45deg, range: 500mV/div}
measure: [vpp, phase]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| T1 | Two windings on a toroidal core (ferrite, material 43) | FT37-43, primary 20 turns, secondary 20 turns (about 0.4 mm enameled wire, wound by hand). L is about 140 µH each (AL 350 nH/turn² as a rough guide, ±25 %) |
| R<sub>s</sub> | Resistor (1/4 W, stands in for the source resistance) | swap between 100 Ω and 1 kΩ |
| R<sub>L</sub> | Resistor (1/4 W, load) | swap between 100 Ω and 1 kΩ |
| — | Power supply | not used |
| — | Instrument | AD3 W1, Scope 1+ (W1) and 2+ (secondary) |

## Values to check

Calculated values, assuming L = 140 µH (rough guide) and a coupling coefficient k = 0.99 (the leakage inductance is (1 − k)L = 1.4 µH on each of the primary and the secondary).
Core loss and winding capacitance are not included.

- Low end: f<sub>L</sub> ≈ (R<sub>s</sub> ∥ R<sub>L</sub>)/(2πL) (π is pi). With 100 Ω, 50 Ω/(2π × 140 µH) = **56.8 kHz**; with 1 kΩ, **568 kHz**
- High end: f<sub>H</sub> ≈ (R<sub>s</sub> + R<sub>L</sub>)/(2π × 2(1 − k)L). With 100 Ω, 200 Ω/(2π × 2.8 µH) = **11.4 MHz**; with 1 kΩ, 114 MHz

| R<sub>s</sub> = R<sub>L</sub> | In the band | Low end (−3 dB) | High end (−3 dB) | 10 kHz | 1 MHz | 10 MHz |
| --- | --- | --- | --- | --- | --- | --- |
| 100 Ω | −6.12 dB | 56.6 kHz | 11.5 MHz (outside the sweep) | −21.4 dB | −6.12 dB | −8.56 dB |
| 1 kΩ | −6.11 dB | 566 kHz | 115 MHz (outside the sweep) | −41.2 dB | −7.29 dB | −6.11 dB |

The in-band value is 0.1 dB below −6.02 dB because of the winding resistance (assumed 0.1 Ω each) and the coupling, which deviates slightly from 1:1.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/18-transformer-response.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 1:1 transformer, 10× R moves the low end 10× up
x: Frequency Hz log 1k..10M
y: Gain dB -60..0
lines:
  Rs = RL = 100 Ω dB:
    - 1k -41.22
    - 2k -35.20
    - 5k -27.27
    - 10k -21.35
    - 20k -15.70
    - 50k -9.71
    - 100k -7.30
    - 200k -6.42
    - 500k -6.14
    - 1M -6.12
    - 2M -6.21
    - 5M -6.84
    - 10M -8.56
  Rs = RL = 1 kΩ dB:
    - 1k -61.20
    - 2k -55.18
    - 5k -47.22
    - 10k -41.20
    - 20k -35.19
    - 50k -27.26
    - 100k -21.33
    - 200k -15.68
    - 500k -9.69
    - 1M -7.29
    - 2M -6.41
    - 5M -6.13
    - 10M -6.11
notes:
  - mark 56.6k
  - mark 566k
```

</details>

What it shows:

- **The low end is set by R/L.** Make the resistance 10 times larger, and the frequency at which the same L can no longer short the source also rises 10 times.
  A transformer that must pass low frequencies needs more turns for a larger L (L goes as the square of the turns)
- Below the low end the shape is a first-order high-pass filter at +20 dB/dec. At the low end the phase leads by +45° (Fig. 3)
- The high end is set by the leakage inductance and the resistance, and is lower the smaller the resistance. The estimate is 11 MHz with 100 Ω, but above 1 MHz material 43
  loses permeability and its loss grows, so the measured high end is lower than the estimate and the shoulder is rounder (rough guide)
- L can be worked back from the measured low end: L = (R<sub>s</sub> ∥ R<sub>L</sub>)/(2πf<sub>L</sub>). Compare it with the L measured with Impedance in 6-3

## Verification with LTspice

`sim/18-transformer-response.cir` runs an AC analysis of Fig. 1. The windings are 140 µH × 2 with a coupling coefficient of 0.99 and a winding resistance of 0.1 Ω (an **assumption**;
core loss and winding capacitance are not included). R<sub>s</sub> = R<sub>L</sub> was stepped between 100 Ω and 1 kΩ. The high end is the value from solving the same equations in python.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| In the band (100 Ω, 1 kΩ) | −6.12 dB, −6.11 dB | 0.4945 times (−6.12 dB), 0.4950 times (−6.11 dB) | Match |
| Low end (100 Ω, 1 kΩ) | 56.6 kHz, 566 kHz | 56.58 kHz, 564.3 kHz (the −9.13 dB point) | Match |
| 10 kHz (100 Ω, 1 kΩ) | −21.4 dB, −41.2 dB | 0.0856 times (−21.35 dB), 0.00871 times (−41.20 dB) | Match |
| 1 MHz (1 kΩ) | −7.29 dB | 0.4319 times (−7.29 dB) | Match |
| 10 MHz (100 Ω) | −8.56 dB | 0.3733 times (−8.56 dB) | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The Wavegen current is from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
The AL of the FT37-43 (350 nH/turn², tolerance ±25 %) is a typical value for the commonly available FT37 in material 43, a rough guide.
