---
book: analog-discovery
chapter: 5
id: 5-3
title: RL and LC resonance
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 3536630599d19e90b626cd1d97e31322765e7e24
---

# 5-3 RL and LC resonance

Put an inductor L and a capacitor C in series, and at one frequency their reactances cancel and the
current (the voltage across the resistor) is at its maximum: **resonance**. Closing switch S1 shorts
C1 and leaves a circuit of only L and R (RL, no resonance); opening it gives a series resonant circuit of L, C and R.
Compare the two behaviors with the same parts.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/03-rl-lc-resonance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RL and LC resonance
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  L1: inductor 5,1 7,1 10m
  C1: capacitor 7,1 9,1 100n
  S1: switch 7,2 9,2
  R1: resistor 10,1 10,3 100 i=I
  M2: voltmeter 12,1 12,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 10,3 -- 12,3
  - 7,1 -- 7,2
  - 9,1 -- 9,2
  - 9,1 -- 10,1
  - 10,1 -- 12,1
```

</details>

- S1 is **in parallel** with C1 (a bypass). **Closing S1 shorts C1**, leaving an RL circuit of only L1 (10 mH) and
  R1 (100 Ω). **Opening S1** puts C1 (100 nF) in series and gives
  an LC resonant circuit
- CH2 reads the voltage across R1 (= proportional to the current I)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/03-rl-lc-resonance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  L1: inductor/axial c5 c10 10m
  C1: capacitor d10 d15 100n
  S1: switch b10 b15
  R1: resistor c15 c19 100
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- -t10 black
  - AD.2+ -- a15 blue
  - AD.2- -- -t17 black
  - a19 -- -t19 black
```

</details>

S1 is in parallel just by plugging it into **the same two columns** as C1 (columns 10 and 15), in another row (row b)
(the holes of a column are connected inside).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Amplitude 0.5 V |
| Network | S1 closed (RL): Start 100 Hz, Stop 100 kHz, Log, Steps 101. S1 open (LC): Start 1 kHz, Stop 20 kHz, Log, Steps 101 |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/03-rl-lc-resonance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 5.03 kHz CH2 (across R) equals CH1
time: 50us/div
trigger: ch1 rising 0V
ch1: {wave: sine 5.03kHz 0.5V, range: 200mV/div}
ch2: {wave: sine 5.03kHz 0.5V, range: 200mV/div}
measure: [vpp, freq]
```

</details>

Fig. 3 is the screen with S1 open and W1 at 5.03 kHz (calculated). The reactances of L and C cancel, the
impedance of the circuit is R<sub>1</sub> alone, and CH2 lies on top of CH1 (gain 0 dB, phase 0°).
Move the frequency away and CH2 gets smaller; below f₀ it leads, above it lags (±45° at the −3 dB points).

## Values to check

Calculated values. **RL** (S1 closed, C1 shorted): gain (CH2/CH1) = R / √(R² + (2πfL)²) (π is pi).
Corner frequency **f<sub>RL</sub> = R / (2πL) = 100 / (2π × 10 mH) ≈ 1.59 kHz**.

| RL: frequency | Gain | Phase |
| --- | --- | --- |
| 100 Hz | −0.02 dB | −3.6° |
| 1.59 kHz (f<sub>RL</sub>) | −3.01 dB | −45.0° |
| 10 kHz | −16.07 dB | −81.0° |

**LC** (S1 open, series RLC): resonant frequency **f₀ = 1/(2π√(LC)) = 1/(2π√(10 mH × 100 nF))
≈ 5.03 kHz**. Q = ω₀L/R (ω is omega) ≈ 3.16, bandwidth BW = f₀/Q ≈ 1.59 kHz (the same value as the RL
corner: the bandwidth of a series RLC is set by R/(2πL) and does not depend on C).

| LC: frequency | Gain (CH2/CH1) | Phase |
| --- | --- | --- |
| 4.30 kHz (f₀ − BW/2, lower −3 dB point) | −3.01 dB | +45.0° |
| 5.03 kHz (f₀, resonance) | 0.00 dB (maximum, maximum current) | 0.0° |
| 5.89 kHz (f₀ + BW/2, upper −3 dB point) | −3.01 dB | −45.0° |

Fig. 4 puts RL with S1 closed and LC with S1 open side by side over the same 100 Hz–100 kHz;
Fig. 5 spreads the LC peak over 1–20 kHz, as in the instrument settings.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/03-rl-lc-resonance-1.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 S1 open gives a 0 dB peak at 5.03 kHz, RL only falls
x: Frequency Hz log 100..100k
y:
  - Gain dB
  - Phase deg
lines:
  RL (S1 closed) gain dB: -10*log10(1+(0.0628319*x/100)^2)
  LC (S1 open) gain dB: -10*log10(1+((0.0628319*x-1/(6.28319e-7*x))/100)^2)
  RL (S1 closed) phase deg: -deg(atan(0.0628319*x/100))
  LC (S1 open) phase deg: -deg(atan((0.0628319*x-1/(6.28319e-7*x))/100))
notes:
  - level -3dB
  - mark 100
  - mark 1.59k
  - mark 5.033k
  - mark 10k
```

</details>

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/03-rl-lc-resonance-2.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 LC peak, ±45° at the −3 dB points 4.30k and 5.89k
x: Frequency Hz log 1k..20k
y:
  - Gain dB
  - Phase deg
lines:
  Gain dB: -10*log10(1+((0.0628319*x-1/(6.28319e-7*x))/100)^2)
  Phase deg: -deg(atan((0.0628319*x-1/(6.28319e-7*x))/100))
notes:
  - level -3dB
  - band 4.30k 5.89k: bandwidth 1.59 kHz
  - mark 4.30k
  - mark 5.033k
  - mark 5.89k
```

</details>

What it shows:

- **With S1 closed only the RL corner (1.59 kHz) appears; there is no resonance peak.**
  The moment S1 opens, a peak (0 dB) with its top at 5.03 kHz appears: you can see that resonance only happens
  once C1 is in series
- **At resonance the gain is exactly 0 dB** (the reactances of L and C cancel,
  the impedance of the circuit is R alone, and CH2 = CH1)
- **The higher the Q, the sharper the peak.** Here Q ≈ 3.16 (calculated, ignoring the winding resistance of the
  10 mH inductor). In a measurement the winding resistance makes R effectively larger, and the peak is a little rounder

## Verification with LTspice

`sim/03-rl-lc-resonance.cir` runs an AC analysis of Fig. 1 (L1 10 mH, C1 100 nF, R1 100 Ω, ideal components; S1 is replaced by a resistor of 1 µΩ or 1 GΩ). CH2 is across R1.

<details><summary>Results table</summary>

| Condition | Frequency | Value in the text | LTspice | Result |
| --- | --- | --- | --- | --- |
| RL (S1 closed) | 100 Hz | −0.02 dB, −3.6° | −0.017 dB, −3.6° | Match |
| RL | 1.59 kHz | −3.01 dB, −45.0° | −3.010 dB, −45.0° | Match |
| RL | 10 kHz | −16.07 dB, −81.0° | −16.072 dB, −81.0° | Match |
| LC (S1 open) | 4.30 kHz | −3.01 dB, +45.0° | −3.002 dB, +45.0° | Match |
| LC | 5.03 kHz (f₀) | 0.00 dB, 0.0° | −0.002 dB, 0.0° | Match |
| LC | 5.89 kHz | −3.01 dB, −45.0° | −3.009 dB, −45.0° | Match |
| LC peak | 5.03 kHz | 0 dB | 0 dB, 5.04 kHz (grid step) | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section).
