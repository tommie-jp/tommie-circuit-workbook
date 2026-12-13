---
book: analog-discovery
chapter: 5
id: 5-20
title: The NA with a 10:1 probe
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: aeb44a65476c0570d73ae554cb61a7b322a3f912
---

# 5-20 The NA with a 10:1 probe

Connect the CH2 of Network to a high-impedance node (beyond 100 kΩ, for example), and the instrument input (1 MΩ ∥ 24 pF) and the capacitance of the connecting cable
are added to that node, changing the very circuit you want to measure. A **10:1 probe** uses 9 MΩ and a small capacitor in its tip to make the input look like 10 MΩ ∥ a dozen or so pF,
cutting this effect to about 1/10. In return there are two extra chores: the signal is 1/10, so the attenuation (10×) has to be entered on the instrument side,
and the tip capacitor has to be **compensated** (2-9). When the compensation is off, the probe itself has a frequency response, and a step appears in the Bode plot.

In this exercise an RC low-pass filter of 100 kΩ and 100 pF (f<sub>c</sub> = 15.9 kHz) is swept with CH2 connected directly by 1:1 coax and with a 10:1 probe,
and then with the probe compensation deliberately put off, for comparison.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/20-probe-10x-na.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC low-pass via 10:1 probe (probe, CH2 as equivalent)
parts:
  V1: sine 1,2 1,4 l=$\mathrm{W1}$
  G1: ground 1,4
  M1: voltmeter 3,2 3,4 l=$\mathrm{CH1}$
  G2: ground 3,4
  R1: resistor 3,2 6,2 100k
  C1: capacitor 6,2 6,4 100p
  G3: ground 6,4
  Rtip: resistor 8,1.5 11,1.5 9M l=$\mathrm{R_{tip}}$
  Ctip: capacitor 8,2.5 11,2.5 12.7p l=$\mathrm{C_{tip}}$
  Rin: resistor 12,2 12,4 1M l=$\mathrm{R_{in}}$
  Cin: capacitor 14,2 14,4 114p l=$\mathrm{C_{in}}$
  G4: ground 12,4
  G5: ground 14,4
  M2: voltmeter 16,2 16,4 l=$\mathrm{CH2}$
  G6: ground 16,4
wires:
  - 1,2 -- 3,2
  - 6,2 -- 8,2
  - 8,1.5 -- 8,2
  - 8,2 -- 8,2.5
  - 11,1.5 -- 11,2
  - 11,2 -- 11,2.5
  - 11,2 -- 12,2
  - 12,2 -- 14,2
  - 14,2 -- 16,2
```

</details>

- R1 and C1 are the circuit under measurement (DUT). Its output X is beyond 100 kΩ, a high impedance
- R<sub>tip</sub> and C<sub>tip</sub> are the tip of the 10:1 probe; R<sub>in</sub> and C<sub>in</sub> are an **equivalent circuit** combining the CH2 input (1 MΩ ∥ 24 pF, AD3 specification) and the probe cable (assumed 90 pF).
  They are not on the board
- The compensation is right when R<sub>tip</sub> C<sub>tip</sub> = R<sub>in</sub> C<sub>in</sub>, that is C<sub>tip</sub> = 114 pF/9 = 12.7 pF.
  The probe then looks like 10 MΩ ∥ 11.4 pF from its tip
- To measure 1:1, remove the probe and connect CH2 straight to X with coax (cable capacitance assumed 90 pF). X then carries 1 MΩ ∥ 114 pF directly

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/20-probe-10x-na.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (CH2 through a 10:1 probe)
board: half
parts:
  R1: resistor c5 c10 100k
  C1: capacitor a10 -t10 100p cap=right
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (BNC adapter)
    pins: [1-, GND, 1+, W1]
  P2:
    type: device
    at: bottom
    label: 10:1 probe (to CH2 BNC)
    pins: [TIP, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.GND -- -t3 black
  - AD.1- -- -t2 black
  - d10 -- g10 white
  - P2.TIP -- i10 blue
  - P2.GND -- -b13 black
  - -b1 -- -t1 black
```

</details>

- R1 goes from column 5 (W1, CH1) to column 10 (X), and C1 from column 10 to the top − rail. A white wire carries column 10 across the gap to the lower block,
  and the probe tip (TIP) hooks onto `i10`. Keep the probe's GND lead short, to the bottom − rail
- Fit the BNC adapter to the AD3. W1 and CH1 come from the BNC connectors on clip cables; CH2 has the 10:1 probe plugged into its BNC
- To measure 1:1, connect a BNC clip cable (1 m) to CH2 instead of the probe and put it into the same `i10`

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Amplitude 1 V, Offset 0 V |
| Network | Start 100 Hz, Stop 100 kHz, Log, Steps 201, Reference: Channel 1 |
| CH2 attenuation | With the 10:1 probe set the CH2 Attenuation to 10× (1× for 1:1). Where the setting is depends on the WaveForms version (rough guide) |
| Compensation | First adjust the probe compensation by the procedure of 2-9 so that a 1 kHz square wave is flat |

**Forget to enter the attenuation and the whole Bode plot shifts down by 20 dB.** The shape is the same, so if the low-frequency gain is around −20 dB, suspect the setting.

Fig. 3 is the time waveform at 10 kHz with the 10:1 probe (compensation right; calculated, displayed with the 10× attenuation entered). CH2 is 0.81 times and lags by 35°,
close to the ideal without a probe (0.85 times, 32°).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/20-probe-10x-na.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 10:1 probe at 10 kHz, CH2 0.81×, 35° late
time: 20us/div
trigger: ch1 rising 0V
ch1: {wave: sine 10kHz 1V, range: 500mV/div}
ch2: {wave: sine 10kHz 0.814V phase -34.7deg, range: 500mV/div}
measure: [vpp, phase]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 100 kΩ |
| C1 | Ceramic capacitor (C0G, 101) | 100 pF |
| P2 | 10:1 oscilloscope probe (with compensation) | one with an input of 10 MΩ ∥ a dozen or so pF |
| — | AD3 BNC adapter and BNC clip cables | 2 (W1, CH1). One more for CH2 when comparing with 1:1 |
| — | Power supply | not used |
| — | Instrument | AD3 W1, Scope 1 and Scope 2 (probe) |

## Values to check

Calculated values. The CH2 input and cable are 1 MΩ ∥ 114 pF (24 pF + cable 90 pF, assumed), and the tip of the 10:1 probe is 9 MΩ ∥ 12.7 pF (compensation right).
The ideal (no instrument connected) is 0 dB at DC and f<sub>c</sub> 15.9 kHz.

| Connection | Low frequency (10 Hz) | 1 kHz | f<sub>c</sub> (−3 dB) |
| --- | --- | --- | --- |
| directly with 1:1 coax | −0.83 dB | −0.89 dB | **8.2 kHz** |
| 10:1 (compensation right) | −0.09 dB | −0.11 dB | **14.4 kHz** |
| 10:1 (C<sub>tip</sub> 20 % high, overcompensated) | −0.08 dB | **+0.44 dB** | 18.8 kHz |
| 10:1 (C<sub>tip</sub> 20 % low, undercompensated) | −0.09 dB | **−0.61 dB** | 8.7 kHz |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/20-probe-10x-na.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 1:1 halves fc, 10:1 near ideal, bad comp steps
x: Frequency Hz log 100..100k
y: Gain dB -20..2
lines:
  1:1 (coax) dB:
    - 100 -0.83
    - 200 -0.83
    - 500 -0.84
    - 1k -0.89
    - 2k -1.08
    - 5k -2.21
    - 8k -3.74
    - 10k -4.80
    - 15k -7.22
    - 20k -9.26
    - 50k -16.67
    - 100k -22.60
  10:1 (comp right) dB:
    - 100 -0.09
    - 200 -0.09
    - 500 -0.09
    - 1k -0.11
    - 2k -0.17
    - 5k -0.58
    - 8k -1.25
    - 10k -1.79
    - 15k -3.27
    - 20k -4.74
    - 50k -11.23
    - 100k -16.99
  10:1 (overcomp +20 %) dB:
    - 100 -0.08
    - 200 -0.05
    - 500 0.10
    - 1k 0.44
    - 2k 0.84
    - 5k 0.73
    - 8k 0.09
    - 10k -0.45
    - 15k -1.95
    - 20k -3.44
    - 50k -9.96
    - 100k -15.73
  10:1 (undercomp −20 %) dB:
    - 100 -0.09
    - 200 -0.12
    - 500 -0.25
    - 1k -0.61
    - 2k -1.25
    - 5k -2.16
    - 8k -2.91
    - 10k -3.46
    - 15k -4.93
    - 20k -6.39
    - 50k -12.84
    - 100k -18.59
notes:
  - level -3dB
  - mark 1k
  - mark 14.4k
```

</details>

What it shows:

- **Connected directly at 1:1, f<sub>c</sub> drops from 15.9 kHz to 8.2 kHz, almost half.** 114 pF is added beyond the 100 kΩ, more than C1 (100 pF).
  Even at DC the divider of 1 MΩ and 100 kΩ takes it down by 0.83 dB
- **With 10:1 it is 14.4 kHz, close to the ideal.** The 11.4 pF of the tip remains, so it is 10 % off the ideal. The higher the impedance of the node,
  the more this remainder matters
- **When the compensation is off, the probe's own step lies on top of the DUT response.** Overcompensated, the gain rises from around 1 kHz and f<sub>c</sub> reads high;
  undercompensated, it falls and reads low. Both are right at low frequencies (10 Hz), so the step appears around 1 kHz
  (1/(2π × (9 MΩ ∥ 1 MΩ) × (C<sub>tip</sub> + C<sub>in</sub>)) ≈ 1.4 kHz; π is pi). Always adjust the compensation by 2-9 before sweeping
- CH1 connects to the W1 output (a low impedance), so 1:1 is fine there. A probe is needed only at high-impedance nodes

## Verification with LTspice

`sim/20-probe-10x-na.cir` runs an AC analysis of Fig. 1. CH2 and the cable are 1 MΩ ∥ 114 pF, and the probe is 9 MΩ ∥ (114 pF/9 × m) (an **assumption**).
It was stepped through four cases, 1:1 and 10:1 with m = 1, 1.2 and 0.8, and the 10:1 results were read multiplied by 10.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| DC and f<sub>c</sub>, 1:1 | −0.83 dB, 8.2 kHz | 0.9091 times (−0.83 dB), 8.16 kHz | Match |
| DC and f<sub>c</sub>, 10:1 (right) | −0.09 dB, 14.4 kHz | 0.9901 times (−0.086 dB), 14.40 kHz | Match |
| 10 kHz, 10:1 (right) | 0.81 times | 0.8138 times | Match |
| 1 kHz and f<sub>c</sub>, 10:1 (overcompensated) | +0.44 dB, 18.8 kHz | 1.0516 times (+0.44 dB), 18.76 kHz | Match |
| 1 kHz and f<sub>c</sub>, 10:1 (undercompensated) | −0.61 dB, 8.7 kHz | 0.9318 times (−0.61 dB), 8.66 kHz | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The input impedance of CH2 (1 MΩ ∥ 24 pF) is from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
The probe cable capacitance (90 pF) is an assumption based on typical values.
