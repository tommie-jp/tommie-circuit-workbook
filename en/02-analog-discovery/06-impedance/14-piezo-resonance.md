---
book: analog-discovery
chapter: 6
id: 6-14
title: Resonance of a piezo buzzer
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: e4648fdbb2e30cd0e370da81f3f56bd168733e82
---

# 6-14 Resonance of a piezo buzzer

Electrically, the disc of a piezo buzzer (piezo sounder) has an equivalent circuit of the same form as the crystal of 6-11: a series branch
L<sub>m</sub>, C<sub>m</sub>, R<sub>m</sub>, representing the mechanical vibration of the disc, in parallel with the electrode capacitance C<sub>0</sub>. **\|Z\| has a dip at resonance f<sub>r</sub>
and a peak at antiresonance f<sub>a</sub>**. Unlike a crystal, C<sub>m</sub> is large, 1/10 of C<sub>0</sub>, and R<sub>m</sub> is also large, so
f<sub>r</sub> and f<sub>a</sub> are 5 % apart and the peak and dip are gentle. Driven at the resonant frequency, it gives the loudest sound.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/14-piezo-resonance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Rref and a piezo buzzer (no built-in oscillator)
parts:
  AD:
    type: device
    at: 1,1
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
    turn: mirror
  Rref: resistor 3,3 6,3 1k
  BZ1: buzzer 9,3 12,3 l=$\mathrm{BZ_{DUT}}$
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 6,3
  - 6,3 -- 9,3
  - AD.2+ -| 9,3
  - AD.2- -| 12,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

- BZ<sub>DUT</sub> is a piezo buzzer **without a built-in oscillator circuit** (a piezo sounder, two wires, in a case). A "self-drive" type that sounds
  with DC alone has a circuit inside, so it cannot be measured this way
- Rref (the reference resistor) is 1 kΩ (kilohm), around the middle of the range \|Z\| moves through, from 200 Ω at f<sub>r</sub> to 15 kΩ at f<sub>a</sub>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/14-piezo-resonance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (same layout as 6-2)
board: half
parts:
  Rref: resistor c5 c10 1k
  BZ1: buzzer d10 d14
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, 1+, 1-, 2+, 2-, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- a10 green
  - AD.2+ -- b10 white [h10]
  - AD.2- -- b14 gray
  - a14 -- -t14 black
  - AD.GND -- -t17 black
```

</details>

- The wiring is the same as 6-2; column 10 is the midpoint of Rref and the buzzer. A piezo sounder has no polarity (if it is marked, put + in column 10)
- For a part whose pin spacing does not fit 4 columns, bridge to columns 10 and 14 with short wires

## Instrument settings

The instruments are the Impedance tool of the Analog Discovery 3 (the sweep) and Scope to look at one point. The AD2 can measure with the same settings.

| Instrument | Setting |
| --- | --- |
| Impedance | Start 1 kHz, Stop 10 kHz, 401 points (logarithmic), Amplitude 1 V, Reference: resistor 1 kΩ |
| 2nd pass | Close in on 3.8–4.4 kHz with 601 points (1 Hz steps) |
| Scope | Stop at 4.0 kHz (f<sub>r</sub>) and look. CH1 = across Rref, CH2 = across the buzzer |

During the sweep the buzzer sounds faintly near f<sub>r</sub> (at 1 V you hear it with your ear close).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/14-piezo-resonance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At f_r (4.0 kHz) the buzzer drops to 0.17 V, near 0°
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 4kHz 0.835V, range: 250mV/div}
ch2: {wave: sine 4kHz 0.166V phase -6.3deg, range: 50mV/div}
measure: [vpp, phase]
```

</details>

The scales are split, CH1 at 250 mV/div and CH2 at 50 mV/div. At 3 kHz, away from resonance, CH2 is 0.89 V at −89.8°
(just a capacitor).

## Parts

| Part | Value, type | Note |
| --- | --- | --- |
| Rref | 1 kΩ, 1/4 W | |
| BZ<sub>DUT</sub> | Piezo sounder (no oscillator circuit), resonance around 4 kHz | The resonant frequency is the "rated frequency" of the datasheet |

## Values to check

Calculated values. **The values of the equivalent circuit are assumptions** (a rough guide for a piezo sounder resonating at 4 kHz): C<sub>0</sub> = 22 nF (nanofarads), C<sub>m</sub> = 2.2 nF,
R<sub>m</sub> = 200 Ω, L<sub>m</sub> = 1 / ((2π (pi) × 4 kHz)² × C<sub>m</sub>) = 0.72 H.

| Quantity | Value | Equation, what it shows |
| --- | --- | --- |
| f<sub>r</sub> (resonance) | 4.00 kHz, \|Z\| = 199 Ω, phase −6.3° | 1 / (2π√(L<sub>m</sub>C<sub>m</sub>)). The dip of \|Z\| is 197.6 Ω at 3.998 kHz |
| f<sub>a</sub> (antiresonance) | 4.20 kHz, \|Z\| ≈ 15.0 kΩ | f<sub>r</sub> × √(1 + C<sub>m</sub> / C<sub>0</sub>) = 4.195 kHz. The top of the peak is at 4.198 kHz |
| Mechanical Q (Q<sub>m</sub>) | 90 | 2πf<sub>r</sub>L<sub>m</sub> / R<sub>m</sub>. Much lower than the 66,000 of the crystal (6-11) |
| Electromechanical coupling | k<sub>eff</sub>² = 1 − (f<sub>r</sub> / f<sub>a</sub>)² = 0.091 | How much energy goes back and forth between the electrical and mechanical sides |
| 1 kHz, 10 kHz | 6.54 kΩ, 738 Ω, −90° | Away from resonance it is a capacitor (C<sub>0</sub> + C<sub>m</sub>, and C<sub>0</sub>) |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/14-piezo-resonance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Dip at f_r, peak at f_a, phase + (inductive) between
x: Frequency Hz log 1k..10k
y:
  - Impedance Ω log
  - Phase deg -100..100
lines:
  "Piezo buzzer Ω": sqrt(40000+(4.5214472*x-72.343156M/x)^2)/sqrt((11-0.625µ*x^2)^2+(27.646µ*x)^2)
  "Piezo buzzer phase deg": deg(atan2(4.5214472*x-72.343156M/x, 200))-deg(atan2(27.646µ*x, 11-0.625µ*x^2))
notes:
  - mark 3k
  - mark 4k
  - mark 4.198k
  - level 0deg
```

</details>

What it shows:

- **It sounds loudest near f<sub>r</sub>** (\|Z\| is low, more current flows and the disc swings widely). To drive it with the PWM of a microcontroller,
  match the rated frequency of the datasheet (4 kHz in this exercise)
- Only between f<sub>r</sub> and f<sub>a</sub> is the phase + (the inductor interval). The form is the same as the crystal (6-11), but C<sub>m</sub> / C<sub>0</sub> is large, 1/10, so
  the interval is wide, 200 Hz
- From the measured f<sub>r</sub>, f<sub>a</sub> and the \|Z\| of the dip, the four values of the equivalent circuit can be worked back:
  C<sub>m</sub> = C<sub>0</sub>((f<sub>a</sub>/f<sub>r</sub>)² − 1), L<sub>m</sub> = 1/((2πf<sub>r</sub>)²C<sub>m</sub>), R<sub>m</sub> ≈ the \|Z\| of the dip
  (C<sub>0</sub> from the \|Z\| at 1 kHz)

## Verification with LTspice

`sim/14-piezo-resonance.cir` runs an AC analysis of Fig. 1 (Rref 1 kΩ, the buzzer as L<sub>m</sub> 0.72 H, C<sub>m</sub> 2.2 nF and R<sub>m</sub> 200 Ω in series with C<sub>0</sub> 22 nF in parallel,
W1 amplitude 1 V) from 1 to 10 kHz in 0.1 Hz steps. The values of the equivalent circuit are the assumptions in the text, **not measurements**. The frequencies of the dip and the peak were not taken with `.meas`; the frequencies in the table are the values from the equations in the text.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Dip of \|Z\| | 3.998 kHz, 197.6 Ω | 197.6 Ω (minimum over 3.5–4.1 kHz) | agrees |
| Peak of \|Z\| | 4.198 kHz, 15.0 kΩ | 15.05 kΩ (maximum over 4.1–4.5 kHz) | agrees |
| CH1 and CH2 (4.0 kHz) | 0.835 V, 0.166 V | 0.8349 V, 0.1660 V | agrees |
| \|Z\| (1 kHz, 10 kHz) | 6.54 kΩ, 738 Ω | 6.537 kΩ, 737.5 Ω | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section).
See also: [Piezoelectric element (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E5%9C%A7%E9%9B%BB%E7%B4%A0%E5%AD%90)
