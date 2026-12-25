---
book: circuits
chapter: 3
id: 3-7
title: Wien bridge — a sine wave from an op amp
tier: 100
board: BB
source: 自作
era: 古
ja: 55d8bb12474ca8dc031dd90a93a5b2a33c87eaf6
---

# 3-7 Wien bridge — a sine wave from an op amp

The 555 and CMOS inverter oscillators give a square wave or a triangle wave, but the Wien bridge oscillator circuit
makes a **clean sine wave** without an LC or a crystal. A sine wave is the signal source for sound tests and for
filter measurements (1-5), and the Wien bridge has long been used as a low-distortion oscillator circuit for the audio
band. It combines two RC circuits, a series RC and a parallel RC, with a non-inverting amplifier whose gain is exactly 3.
So that the amplitude does not keep growing by itself, two diodes facing opposite ways are placed across a resistor of
the negative feedback, so that the gain falls when the amplitude grows.
Here the Supplies of the AD3 (Analog Discovery 3) make ±5 V for the power supply, and Scope shows the output sine wave.

An **op amp** (U1) is an IC that greatly amplifies the difference between the voltages of its + input and − input. If
you return the output to the − input through resistors (**negative feedback**), it becomes an amplifier whose gain is
set only by the ratio of the resistors. The gain of a **non-inverting amplifier**, which takes the signal at the + input,
is 1 + Rf/Rg (Rf is the resistor between the output and the − input, Rg the one between the − input and GND).
Only this formula is used here. How the op amp works is covered in Chapter 4 (4-2).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/circuit/07-wien-bridge.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Wien bridge oscillator (diodes stabilize amplitude)
parts:
  VCC: vcc 2,2 5V
  VEE: vee 2,3 5V
  U1: opamp 9,4 +up
  C1: capacitor 5,2 7,2 10n
  R1: resistor 8,2 10,2 16k
  C2: capacitor 3,4 3,6 10n
  G3: ground 3,6
  R2: resistor 5,4 5,6 16k
  G2: ground 5,6
  R4: resistor 7,6 9,6 10k
  R3: resistor 9,6 11,6 12k
  D1: diode 7,8 9,8 1N4148
  D2: diode 9,10 7,10 1N4148
  Rg: resistor 7,10 7,12 10k
  G4: ground 7,12
  OUT: port 12,4
wires:
  - 7,2 -- 8,2
  - 10,2 -- 11,2 -- 11,4
  - U1.out -- 11,4 -- 12,4
  - 5,2 -- 5,3.65 -- 5,4
  - 5,3.65 |- U1.+
  - 3,4 -- 5,4
  - 7,6 |- U1.-
  - 11,6 -- 11,4
  - 7,6 -- 7,8 -- 7,10
  - 9,6 -- 9,8 -- 9,10
notes:
  - text 7.7,3.4 tiny: PIN 3
  - text 7.7,4.5 tiny: PIN 2
  - text 10,3.7 tiny: PIN 1
  - text 2.5,1.2 small left: to U1 PIN 8
  - text 2.5,3.7 small left: to U1 PIN 4
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=-5
```

</details>

- **The +5 V and −5 V at the upper left of Fig. 1 are V+ and V− of the AD3 Supplies**. PIN 8 of U1 is +5 V and PIN 4
  is −5 V (the op amp in the schematic is drawn without its power pins, so a note is added beside the symbol).
  The other GND symbols are the GND of the AD3. The current of each rail is at most 0.6 mA per amplifier for the LM358
  (5 V, datasheet value), only a few mA even with two amplifiers in the package. That is well within the guide for the
  Supplies on USB power (1 W for both rails, 200 mA at 5 V)
- **The parallel RC (R2 and C2, from the + input node to GND)** and **the series RC (R1 and C1, from the output to the +
  input node)** in Fig. 1 are the part that sets the frequency of the "Wien bridge". When R1 = R2 = 16 kΩ (kilohm)
  and C1 = C2 = 10 nF are equal, the oscillation frequency is
  **f = 1 / (2πRC (π is pi)) = 1 / (2π × 16 kΩ × 10 nF) ≈ 995 Hz**
- The output sine wave is divided to 1/3 of its size by the series RC and parallel RC and returns to the + input.
  Only at this f does the phase of the returned wave (the time shift of its peaks; 1-5) line up exactly with the
  output. At other frequencies the phase is shifted and the oscillation does not grow. The condition for oscillation
  is that "the wave that goes once around the loop comes back in the same phase and at least as large as it started"
  (called the Barkhausen criterion)
- Because the returned wave is 1/3, the other condition is to **make the gain of the non-inverting amplifier 3**
  (1 + Rf/Rg = 3). The feedback side Rf is R3 (12 kΩ) and R4 (10 kΩ) in series, and the ground side is Rg (10 kΩ)
- While the amplitude is small the diodes do not conduct, and the gain is 1 + (12 k + 10 k)/10 k = 3.2. This is above
  3, so the oscillation grows when the power is turned on
- **When the amplitude grows, D1 and D2 conduct and partly short R4.** Rf falls at least to R3 alone
  (1 + 12 k/10 k = 2.2), so the gain moves between 3.2 and 2.2, and the amplitude settles where the average over one
  period is 3. In SPICE (see "Values to check" below) the voltage across R4 stops at a maximum of about 0.39 V (around
  where the diode current starts to rise), and the output becomes **about 3.2 Vpp (about ±1.6 V around 0 V)**
  (calculated value. It varies by about 2.5–3.5 Vpp from diode to diode)
- The bend of a diode's curve is sharper than that of a small lamp (Hewlett's method of 1939), so the waveform is
  distorted (THD about 4 % in SPICE). In exchange the parts are cheap and no adjustment is needed
- **The output High of the LM358 swings only up to Vcc − 1.5 V (≈ +3.5 V)**. An amplitude of about ±1.6 V stays
  within this range

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/breadboard/07-wien-bridge.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build
# Top blue rail is GND. GND fills that rail, so −5V runs straight from AD3 V- to PIN 4
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies ±5V, Scope)
    pins: [V+, GND, V-, 2+, 2-, 1+, 1-]
  U1: dip8 @ e14 r180 LM358
  R2: resistor b6 b10 16k
  C2: capacitor e6 e10 10n
  C1: capacitor a10 a13 10n
  R1: resistor b13 b17 16k
  Rg: resistor a16 -t16 10k
  R3: resistor b22 b25 12k
  R4: resistor g19 g22 10k
  D1: diode i19(A) i22(K) 1N4148
  D2: diode a22(A) a19(K) 1N4148
wires:
  - AD3.V+ -- +t2 red
  - AD3.GND -- -t3 black
  - AD3.V- -- a14 blue
  - AD3.2+ -- a15 green
  - AD3.2- -- -t18 black
  - AD3.1+ -- a25 orange
  - AD3.1- -- -t27 black
  - +t1 -- +b1 red
  - j17 -- +b17 red
  - a6 -- -t6 black
  - d15 -- d10 green
  - c16 -- c19 yellow
  - d17 -- d25 orange
  - e19 -- f19 yellow
  - e22 -- f22 brown
notes:
  - text below: Top red is +5V, top blue is GND, −5V goes straight to PIN 4
```

</details>

- The box at the top of Fig. 2 is the AD3. **V+ (+5 V) goes by a red wire to the top red rail (leftmost column), and
  GND by a black wire to the top blue rail.** The red rail is joined to the bottom red rail at the leftmost column, and
  PIN 8 (V+) of U1 is fed from the bottom red rail.
  **V− (−5 V) runs by a blue wire straight to PIN 4 of U1.** The top blue rail is taken by GND, so −5 V is not put on a
  rail
- Only one half of the LM358 is used for U1. Plug the DIP8 across the gap in columns 14–17, turned around (round mark
  on the right), so that PIN 4, 3, 2, 1 (V−, IN+, IN−, OUT) line up in the upper row. The output (PIN 1, column 17) is
  on the right and the + input (PIN 3, column 15) on the left, so the signal flows from left to right as in Fig. 1. The
  other half (PIN 5–7) is not used, and PIN 8 goes to the bottom red rail
- **The part that sets the frequency**: put R2 (16 kΩ) and C2 (10 nF) in columns 6–10, and carry column 10 to the +
  input (column 15) with the green wire `d10--d15`.
  C1 (10 nF) and R1 (16 kΩ) are in series, from column 10 to 13 and from column 13 to 17 (output)
- **Feedback and amplitude stabilization**: carry the − input (column 16) to column 19 of the lower block with
  `c16--c19`, put R4 (10 kΩ) and D1 from column 19 to 22, and put D2 the opposite way in the upper block (D2 has A in
  column 22 and K in column 19). R3 (12 kΩ) runs from column 22 to column 25 on the output side.
  The output goes to the right end of R3 by the orange wire `d17--d25`. Rg (10 kΩ) stands upright from column 16 to
  GND (top blue rail)
- **AD3 Scope**: 1+ (orange) to the output (column 25), 2+ (green) to the + input (column 15). 1− and 2− (black) to GND

## Instrument settings

Instrument: **Scope of the Analog Discovery 3 (AD3)** (you look at the shape and amplitude of a waveform of about 1 kHz,
so an oscilloscope is enough. The power supply is the Supplies of the same AD3).

Supplies:

| Item | Value |
| --- | --- |
| V+ / V− | +5 V / −5 V (turn on Master Enable) |

Scope:

| Item | Value |
| --- | --- |
| Coupling | DC for both CH1 and CH2 |
| Vertical scale | 500 mV/div for both CH1 and CH2 (the output of 3.2 Vpp fills 6.4 divisions, the + input of 1.1 Vpp 2.2 divisions) |
| Time base | 500 µs/div (microseconds; one period of 1.01 ms is about 2 divisions, so about 5 periods are visible) |
| Trigger | CH1, rising edge, level 0 V |
| Measurements | Vpp and Freq of CH1, Vpp of CH2 |

Connect 1+ to the output (CH1) and 2+ to the + input (CH2).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/scope/07-wien-bridge.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Output (CH1) and + input (CH2), 1/3 and in phase
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: "= 1.628V * sin(2 * pi * 986.55Hz * t + 0.027) + 65.2mV * sin(6 * pi * 986.55Hz * t - 0.671)", range: 500mV/div}
ch2: {wave: "= 542.6mV * sin(2 * pi * 986.55Hz * t + 0.032) + 16.1mV * sin(6 * pi * 986.55Hz * t - 1.377)", range: 500mV/div}
cursors: [0, 1.0136ms]
measure: [vpp, freq, phase]
```

</details>

Fig. 3 is a screen made from the SPICE waveform below (the fundamental and the third harmonic). The cursor spacing over
one period (ΔX (Δ is delta)) is about 1.01 ms, and 1/ΔX is about 987 Hz.
CH2 (+ input) is 1/3 the height of CH1 (output), and its peaks and troughs come at almost the same times (in phase).
The tops look slightly flattened; that is the distortion caused by the diodes.

### Viewing the distortion on the spectrum

Reading the flattening of the tops (distortion) as the dB difference between the fundamental and the harmonics with the
AD3 Spectrum (FFT) is split off into [side note: viewing the distortion of 3-7 on the spectrum](07-wien-bridge-spectrum/README.md).
The third harmonic is about 28 dB below the fundamental, and the THD is roughly 4 % (calculated).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (one half of a dual) | LM358 |
| R1, R2 | Resistor (sets the frequency) | 16 kΩ each |
| C1, C2 | Ceramic capacitor (sets the frequency) | 10 nF each |
| R3, R4 | Resistor (feedback) | 12 kΩ, 10 kΩ |
| Rg | Resistor (ground side) | 10 kΩ |
| D1, D2 | Small-signal diode (amplitude stabilization, in parallel facing opposite ways) | 1N4148 |
| — | Power supply | ±5 V (AD3 Supplies. V+ = +5 V, V− = −5 V. A few mA, within the guide for USB power. Two 006P batteries with a 7805 and a 7905 also work) |

## Values to check

Look between OUT and GND with the AD3 Scope (0-3) and read the period and the amplitude (from peak to trough).
The AC voltage range of a multimeter that reads 1 kHz correctly (1-5) shows the RMS value (for a sine wave Vpp ÷ 2.83,
about 1.1 V for 3.2 Vpp).

The values below are the result of solving the circuit in SPICE (LTspice; a simple LM358 model with a GBW of 1 MHz and
the output swing limits, and a 1N4148 model. Part tolerances are not included). They are listed beside the calculated
value of f = 1 / (2πRC). The amplitude is set by the diode characteristics, so it is a rough guide.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Output frequency | about 987 Hz (rough guide 950–1000 Hz) | About 1 % lower than the calculated 995 Hz. In SPICE, making the op amp bandwidth (GBW 1 MHz) 100 times larger gives 991 Hz, so the phase lag of the bandwidth lowers it by about 4 Hz and the diodes by about 4 Hz. The tolerances of R and C (resistors ±5 %, ceramics ±10–20 %) are larger than this |
| Output amplitude | about 3.2 Vpp (rough guide 2.5–3.5 Vpp), centered on 0 V | D1 and D2 conduct and the gain settles at 3. The maximum across R4 is about 0.39 V |
| Amplitude at the + input | about 1.1 Vpp (1/3 of the output), in phase | The series RC and parallel RC divide it to 1/3 (0.333 in SPICE, phase difference below 1°) |
| Waveform | Close to a sine wave. Distortion factor (THD) about 4 % (rough guide) | A diode is more sharply nonlinear than a small lamp, so a third harmonic of about 4 % (−28 dB) of the fundamental appears |
| With D1 and D2 removed | The output swings close to the supplies and the tops are flattened | The gain stays at 3.2 with nothing to hold it down (clipped oscillation; up to +3.5 V and −4.9 V in SPICE) |

## Verification with LTspice

Fig. 1 was run as a transient analysis with `sim/07-wien-bridge.cir` (supply ±5 V, started with a short 1 µA current).
The LM358 is a simple one-pole model (GBW 1 MHz, SR 0.3 V/µs, output limited at V+ − 1.5 V and V− + 0.1 V) and the
1N4148 is a standard model. **These are assumptions, not measurements.**
Part tolerances are not included. The SPICE numbers in the "Values to check" table are the same as this verification.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Match |
| --- | --- | --- | --- |
| Output frequency | about 987 Hz (calculated value 995 Hz) | 986.5 Hz | Agrees |
| With GBW 100 times larger (100 MHz) | 991 Hz | 990.9 Hz | Agrees |
| Output amplitude | about 3.2 Vpp | 3.18 Vpp | Agrees |
| Amplitude at the + input | about 1.1 Vpp (1/3) | 1.088 Vpp (0.342 times) | Agrees |
| Maximum across R4 | about 0.39 V | 0.394 V | Agrees |
| Distortion factor (THD, 2nd to 9th) | about 4 % | 3.9 % (third harmonic 3.7 %) | Agrees |

</details>

## Sources

Original work. The Wien bridge oscillator circuit was published in 1939 by
[William Hewlett](https://en.wikipedia.org/wiki/William_Hewlett) in a form that stabilized the amplitude with a small
lamp (later the HP 200A). Here that is replaced by stabilization with diodes.
See also: [Wien bridge (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ウィーンブリッジ), [Wien bridge oscillator (Wikipedia)](https://en.wikipedia.org/wiki/Wien_bridge_oscillator), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf)
