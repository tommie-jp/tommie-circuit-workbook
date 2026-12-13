---
book: circuits
chapter: 9
id: 9-13
title: FM Demodulation — Slope Detection
tier: 200
source: 自作
board: BB
era: 古
ja: fd5c9ffc1a0257e03ba80a217b982d3312896ec0
---

# 9-13 FM Demodulation — Slope Detection

An FM (frequency modulation) radio wave carries the loudness of the sound as a **shift in frequency**. The amplitude is constant, so
feeding it straight into the diode detector of the crystal radio of 9-2 gives no sound. **Slope detection**
**shifts the resonant peak** of a tuned circuit **slightly** so that the carrier sits on the **slope** of the peak.
When the frequency rises, it climbs the peak and the amplitude grows; when it falls, the amplitude shrinks. In other words,
**the change in frequency turns into a change in amplitude (FM → AM)**, and the sound can then be taken out with the same diode
envelope detection as in 9-2.

When FM broadcasting began, people listened to FM by detuning an AM radio slightly: a makeshift trick of the old
days. The distortion is large and it also picks up amplitude noise as it is, so it was later replaced by the Foster–Seeley
discriminator and PLL detection. Here W1 of the Analog Discovery (AD) makes the
FM signal, and only the principle is checked without real radio waves (nothing is transmitted, so there is no concern about the Radio
Act).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/13-fm-slope-detector.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Slope detection (L1, C1 slope makes AM, D1 detects)
parts:
  W1: sine 1,1 1,3 l=$\mathrm{W1}$
  GW: ground 1,3
  R1: resistor 3,1 5,1 10k
  L1: inductor 7,1 7,3 100u
  GL: ground 7,3
  C1: capacitor 9,1 9,3 1000p
  GC1: ground 9,3
  M2: voltmeter 12,1 12,3 l=$\mathrm{CH2}$
  GM2: ground 12,3
  D1: diode 14,1 16,1 l=$\mathrm{D1}$
  C2: capacitor 18,1 18,3 2200p
  GC2: ground 18,3
  R2: resistor 20,1 20,3 22k
  GR2: ground 20,3
  M1: voltmeter 23,1 23,3 l=$\mathrm{CH1}$
  GM1: ground 23,3
wires:
  - 1,1 -- 3,1
  - 5,1 -- 7,1
  - 7,1 -- 9,1
  - 9,1 -- 12,1
  - 12,1 -- 14,1
  - 16,1 -- 18,1
  - 18,1 -- 20,1
  - 20,1 -- 23,1
style:
  pitch: 1.2
```

</details>

In Fig. 1, the FM signal from W1 goes through R1 into the parallel tuned circuit (tank) of L1 and C1. CH2 shows the tank
voltage (the carrier turned from FM into AM), and CH1 shows the output of the envelope detector D1, C2, R2 (the sound).
The circuit has only passive parts, so it needs no power supply.

- **Resonant frequency**: f<sub>0</sub> = 1/(2π√(100 µH × 1000 pF)) (π is pi) **≈ 503.3 kHz**
- **Resistances that set the Q**: taking Q<sub>L</sub> as 60, the loss of L1 is a parallel resistance Q<sub>L</sub> × ωL (ω is omega) = 60 × 316 Ω ≈ 19 kΩ
  (ωL = 2π × 503.3 kHz × 100 µH ≈ 316 Ω). Seen from the tank, the detector is a load of about R2/2 = 11 kΩ.
  These 2 in parallel give a tank resistance R<sub>t</sub> ≈ 7.0 kΩ. Putting R1 in parallel as well gives 4.1 kΩ, and
  dividing by ωL gives **Q ≈ 13** and a bandwidth (−3 dB) of f<sub>0</sub>/Q **≈ 38.8 kHz**.
  Taking the detector load as R2/2 is an approximation that ignores the voltage drop of the diode. In LTspice, the drop of the 1N60 (about 0.26 V) shortens
  the conduction time, the detector load seen from the tank looks like about 13 kΩ, and the amplitudes below came out 7–8 % larger than the calculated values
  ("Verification with LTspice" below)
- **The carrier is 490 kHz**, placed **13.3 kHz below** resonance. On a single-tuned peak, the slope is steepest where the amplitude is
  1/√1.5 ≈ 0.816 times the top, and the curve is straightest around there
  (least distortion). The ratio at 490 kHz is 1.348/1.642 = 0.82, almost at that point
- **Slope**: with W1 at 4 V<sub>p</sub>, the tank amplitude is **1.348 V** at 490 kHz and grows by **about 33.4 mV** for every
  1 kHz rise (**33.4 mV/kHz**, calculated value)
- With a **deviation of ±5 kHz**, the tank amplitude swings between 1.184 V at 485 kHz and 1.508 V at 495 kHz
  at 1 kHz. The difference is **0.324 V** — this is the amplitude of the sound after detection (peak-to-peak)
- **Detection**: D1 (germanium 1N60) has a small forward voltage of about 0.2 V, so it can detect even a carrier of a little over 1 V.
  The DC of the output is 1.348 − 0.2 ≈ **1.15 V**, with **about 0.32 Vpp** of 1 kHz riding on it.
  The time constant of C2 and R2 is 22 kΩ × 2200 pF ≈ 48 µs, much longer than the carrier period (2 µs) and
  much shorter than the sound period (1 ms)

It also demodulates on the slope **above** resonance (about 517 kHz), but then the amplitude **falls** as the frequency rises,
so the sound comes out in opposite phase.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/13-fm-slope-detector.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Slope detector (W1 to R1, CH2 tank, CH1 output)
# No power supply needed. Top − rail = GND
board: half
parts:
  R1: resistor c5 c10 10k
  L1: inductor b10 b13 100u
  C1: capacitor e7 e10 1000p
  D1: diode d10(A) d16(K) 1N60
  C2: capacitor b16 b19 2200p
  R2: resistor e16 e20 22k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, 2-, 2+, 1-, 1+]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a5 yellow
  - AD.2- -- -t8 black
  - AD.2+ -- a10 blue
  - AD.1- -- -t14 black
  - AD.1+ -- a16 orange
  - a7 -- -t7 black
  - a13 -- -t13 black
  - a19 -- -t19 black
  - a20 -- -t20 black
```

</details>

No power supply is used. The top − rail is GND, and GND, 2− and 1− of the AD (black) are inserted there.

- **Input (column 5)**: W1 (yellow) to `a5`. R1 is `c5`–`c10`
- **Tank (column 10)**: the right end of R1, L1 (`b10`–`b13`), C1 (`e7`–`e10`) and the anode of D1 (`d10`) are in
  the same column. Insert 2+ of CH2 (blue) at `a10`. The other end of L1 (column 13) and the other end of C1 (column 7) go to
  the − rail with black wires
- **Detector output (column 16)**: the cathode of D1, C2 (`b16`–`b19`) and R2 (`e16`–`e20`) are in the same column.
  Insert 1+ of CH1 (orange) at `a16`. The other ends of C2 (column 19) and R2 (column 20) go to the − rail with black wires
- L1 is an axial micro inductor. At 500 kHz the stray capacitance of the breadboard (a few pF) is small compared with
  the 1000 pF of C1, so f<sub>0</sub> hardly moves

## Tuned-circuit peak and operating point

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/graph/13-fm-slope-detector.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 Tank amplitude (W1 4 V), 490 kHz is mid-slope
x: Frequency Hz 440k..570k
y: Amplitude V
lines:
  Tank V: 4/sqrt((1+10k/6963)^2+(10k*(2*pi*x*1n-1/(2*pi*x*100u)))^2)
notes:
  - band 485k 495k
  - text 509k 0.12V: blue band is ±5 kHz
  - mark 490k
  - peak
```

</details>

As Fig. 3 shows, the carrier is placed not at the top of the peak (503.3 kHz, 1.642 V) but at 490 kHz on the left slope. Within the width of the band
(±5 kHz) the line is almost straight, so the change in frequency becomes a change in amplitude as it is.
Placed at the top, the amplitude falls whichever way the frequency moves, so the sound is distorted into twice the frequency.

## Instrument settings

Use only the Analog Discovery. The 490 kHz carrier and the 1 kHz sound can both be seen as waveforms on the oscilloscope (10 MHz or less), and the FM modulation of W1 can make the test signal.

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Modulation: carrier Sine 490 kHz, amplitude 4 V, FM, modulating wave Sine 1 kHz, deviation ±5 kHz (check the unit of Index on the WaveForms screen. As a % of the carrier it is about 1.02 %) |
| Scope CH1 | detector output, 100 mV/div, offset −1.15 V (enlarges the 1 kHz on top of the DC) |
| Scope CH2 | tank (top of L1 and C1), 1 V/div, upper half of the screen |
| Scope time base | 200 µs/div, trigger on the rising edge of CH1 at 1.15 V |

The amplitude of the W1 output stays constant (move CH2 to W1 and the band is flat). The point is that **the amplitude swings at 1 kHz
only after passing through the tank**.

## Instrument screen

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/13-fm-slope-detector.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Tank (CH2) swells at 1 kHz, detector (CH1) is 1 kHz
time: 200us/div
trigger: ch1 rising 1.15V
ch1: {wave: = 1.15V + 0.162V * sin(2 * pi * 1kHz * t), range: 100mV/div, position: -13.5div}
ch2: {wave: = (1.348V + 0.162V * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 490kHz * t), range: 1V/div, position: 2div}
measure: [vpp, avg, freq]
cursors: [250us, 750us]
```

</details>

- CH1 in Fig. 4 is a 1 kHz sine of **about 0.32 Vpp** with an average of **about 1.15 V**. Cursor X1 (250 µs) is at a crest and
  X2 (750 µs) at a trough, and the difference is 0.32 V
- CH2 is the 490 kHz carrier, which looks like a filled band on the screen. The outline of the band (the envelope)
  swings between 1.18 and 1.51 V at 1 kHz (the Vpp is 3.02 V at its largest). **This is FM → AM**
- The real CH1 carries a few tens of mV of 490 kHz ripple (because C2 is small at 2200 pF).
  If it bothers you, add a crystal earphone as in 9-2, or an RC of 1 kΩ and 0.1 µF, after it

## Values to check

The tank amplitude is the peak value (half the Vpp in the CH2 Measurements).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| tank amplitude (CH2) with W1 unmodulated and swept from 440 to 570 kHz | maximum 1.64 V at 503.3 kHz, 1.35 V at 490 kHz (calculated values) | the resonant peak, and that the carrier is in the middle of the slope |
| tank amplitude unmodulated at 485 / 495 kHz | 1.18 V / 1.51 V | slope about 33.4 mV/kHz |
| CH2 envelope with FM (±5 kHz, 1 kHz) | swings at 1 kHz between 1.18 and 1.51 V | FM turns into AM |
| CH1 with FM | 1 kHz, about 0.32 Vpp, average about 1.15 V | slope detection brings the sound back |
| CH1 with a deviation of ±2.5 kHz | about 0.16 Vpp | the output is proportional to the deviation |
| CH1 with the carrier at 503 kHz (the top) | the 1 kHz almost disappears, a distorted wave at 2 kHz | why it is placed on the slope |

The Q of L1 and the tolerance of the capacitor shift f<sub>0</sub> by a few %. First sweep the frequency unmodulated to find the top of the peak,
then place the carrier again about 13 kHz below it.

## Verification with LTspice

The deck is `sim/13-fm-slope-detector.cir`. W1 is an expression voltage source (peak value 4 V, carrier fc, 1 kHz sound, deviation dev), the loss of L1 is a parallel 19 kΩ (Q = 60),
and the 1N60 is I<sub>S</sub> = 0.5 µA, n = 1.2 (set up as in 9-11). These are assumptions made from rough guides, not measured values.
Of a 5 ms transient analysis, 3 to 5 ms was read (the carrier amplitude as the crest and trough unmodulated, the sound as the Vpp of the 1 kHz component).

<details><summary>Results table</summary>

| Item | Calculated value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| tank amplitude at 503.3 kHz (top) | 1.642 V | 1.738 V | Close (+6 %. Approximation of the detector load) |
| 490 kHz | 1.348 V | 1.449 V | Close (+7 %) |
| 485 / 495 kHz | 1.184 / 1.508 V | 1.261 / 1.625 V | Close (+7 to 8 %). The slope goes from 33.4 to 36.4 mV/kHz |
| CH2 envelope with FM (±5 kHz) | 1.18 to 1.51 V | 1.24 to 1.64 V | Close |
| CH1 DC and sound with FM (±5 kHz) | 1.15 V, 0.32 Vpp | 1.20 V, 0.347 Vpp (about 0.04 Vpp of 490 kHz ripple rides on it separately) | Close (+8 %) |
| deviation ±2.5 kHz | about 0.16 Vpp | 0.178 Vpp | Close (proportional to the deviation) |
| placed at the top (503.3 kHz) | the 1 kHz almost disappears, a wave at 2 kHz | 1 kHz 0.054 Vpp, 2 kHz 0.053 Vpp | Agrees |
| 517 kHz (upper slope) | opposite phase | 0.319 Vpp, phase differs by 179° | Agrees |

</details>

Everything is 7–8 % larger because of the approximation that took the detector load as R2/2 (11 kΩ) (working back from the LTspice values gives about 13 kΩ).
The relations of position (13 kHz below the top, the slope, proportional to the deviation, opposite phase on the upper slope) do not change. The calculated values in the text are kept as an approximation.
Reception of broadcast FM radio waves and the bar antenna are out of scope.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | resistor (1/4 W) | 10 kΩ |
| L1 | micro inductor (axial, Q 50 or more) | 100 µH |
| C1 | ceramic capacitor (C0G) | 1000 pF |
| D1 | germanium diode | 1N60 |
| C2 | ceramic capacitor | 2200 pF |
| R2 | resistor (1/4 W) | 22 kΩ |
| — | signal source, instruments | Analog Discovery (W1, CH1, CH2) |

## Sources

Original work.

Reference: [周波数変調 (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/周波数変調), [検波 (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/検波)
