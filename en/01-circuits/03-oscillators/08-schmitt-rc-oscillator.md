---
book: circuits
chapter: 3
id: 3-8
title: RC oscillation with a Schmitt CMOS inverter (40106)
tier: 100
board: BB
source: 自作
ja: 7181d84bd96f232eb24bbd5c882aeaefca5100a1
---

# 3-8 RC oscillation with a Schmitt CMOS inverter (40106)

The crystal oscillator of 3-5 used a CMOS inverter in its **linear region**, but an inverter with a Schmitt trigger
(40106) has hysteresis (the threshold differs for a rising and a falling input), so it can oscillate with just a
resistor and a capacitor.
Apart from the IC it takes only two parts (Rf and C1), an easy CMOS oscillator circuit
(its accuracy is worse than the crystal of 3-5, but it is often good enough for blinking an LED or as a sound source
for a buzzer).
A **threshold** is the voltage at which the output flips when the input moves above (or below) it.
Run it from the power supply of the Analog Discovery 3 (AD3, 0-3), and check with Scope that the voltage of C1 goes back
and forth between the two thresholds and that the output flips each time it reaches one.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/circuit/08-schmitt-rc-oscillator.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC oscillator with a 40106
parts:
  U1: not 3,4 40106
  U2: not 6,4 40106
  Rf: resistor 2,2 4,2 100k
  C1: capacitor 2,4 2,6 10n
  GC1: ground 2,6
  R2: resistor 7,4 9,4 1k
  D1: led 9,4 9,6 red
  GD1: ground 9,6
  VDD: vcc 5,6 5V
  C2: capacitor 5,6 5,8 100n
  GC2: ground 5,8
wires:
  - 2,2 -- 2,4 -- U1.in
  - 4,2 -- 4,4
  - U1.out -- 4,4 -- U2.in
  - U2.out -- 7,4
notes:
  - text 7,7 blue left: "Between U1 pin 14 (VDD) and pin 7 (VSS)"
style:
  grid: on
  pitch: 1.2
```

</details>

- **Connecting the input and output of U1 in Fig. 1 with Rf (100 kΩ (kilohm)) and putting C1 (10 nF) from the input
  to GND** is all there is to this oscillator. When the voltage of C1 goes above the **upper threshold
  V<sub>T+</sub>** of U1, the output flips to Low and starts to discharge C1 through Rf.
  When it falls to the **lower threshold V<sub>T-</sub>**, the output flips again and charging resumes
- Unlike the linear bias of 3-5, **the Schmitt hysteresis itself is the condition for oscillation**, so an inverter
  without hysteresis (such as the 74HC04) does not oscillate (the input settles near the threshold, the same state as
  the Rf bias of 3-5)
- The frequency is roughly 1 / (1.2 × Rf × C1) (about 833 Hz with 100 kΩ and 10 nF). **The factor 1.2 is an
  approximation, because the thresholds change with the supply voltage and from lot to lot**. If you know the
  thresholds, the period can be calculated as follows
  - While the output is High (5 V), C1 charges through Rf toward 5 V. The time to rise from V<sub>T-</sub> to
    V<sub>T+</sub> is, from the charging formula of 1-3,
    t<sub>H</sub> = Rf × C1 × ln((5 V − V<sub>T-</sub>) ÷ (5 V − V<sub>T+</sub>)) (ln is the natural logarithm, the
    ln key of a scientific calculator)
  - While the output is Low (0 V), C1 discharges toward 0 V. The time to fall from V<sub>T+</sub> to V<sub>T-</sub>
    is t<sub>L</sub> = Rf × C1 × ln(V<sub>T+</sub> ÷ V<sub>T-</sub>)
  - Substituting the typical values of the TI CD40106B (at 5 V, V<sub>T+</sub> 2.9 V and V<sub>T-</sub> 1.9 V) and
    Rf × C1 = 100 kΩ × 10 nF = 1 ms gives t<sub>H</sub> = 1 ms × ln(3.1 ÷ 2.1) = 0.390 ms and
    t<sub>L</sub> = 1 ms × ln(2.9 ÷ 1.9) = 0.423 ms. The period is T = 0.812 ms (0.81 × Rf × C1), and the
    frequency is 1 ÷ T ≈ 1.23 kHz, about 1.5 times higher than the rough formula
- U2 is a buffer (for the same reason as in 3-5: connecting an LED directly to the output of U1 can round off the
  waveform and shift the frequency). U1 and U2 are inverters inside the same 40106 (one IC)
- R2 is 1 kΩ (LED current limit). The output voltage of the 40106 drops when it supplies current, so the LED current is
  about 1.8 mA, less than the 3 mA that R2 alone would set. That calculation is in 3-16
- Fig. 1 does not show the power pins of U1. Connect pin 14 (VDD) to +5 V and pin 7 (VSS) to GND, and put C2
  (0.1 µF (microfarad)) between them. C2 is a **decoupling capacitor** (it steadies the supply) and supplies from
  close by the current the IC draws at the instant the output switches

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/breadboard/08-schmitt-rc-oscillator.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (power and scope from the AD3)
# Top + rail = +5V (AD3 V+), top and bottom − rails = GND (joined at leftmost column 1). Bottom + rail not used
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  U1: dip14 @ e12 CD40106B
  C2: capacitor/ceramic c9 c12 100n
  C1: capacitor/ceramic h4 h8 10n
  Rf: resistor i8 i13 100k
  R2: resistor h15 h20 1k
  D1: led f20(A) f22(K) red i=1.8mA vf=2.0V
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [2+, 2-, 1+, 1-]
wires:
  # Power: V+ to the top + rail, GND to the top − rail. Join the top and bottom − rails at the left end
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  # Power of U1 (pin 14 VDD, pin 7 VSS) and GND of C2
  - +t12 -- a12 red
  - a9 -- -t9 black
  - j18 -- -b18 black
  # Inputs of the 4 unused gates (pins 13, 11, 9, 5) to GND
  - a13 -- -t13 black
  - a15 -- -t15 black
  - a17 -- -t17 black
  - j16 -- -b16 black
  # Oscillator: extend pin 1 (input) to column 8, pin 2 (output) to pin 3 (input of U2). Left pin of C1 to GND
  - g12 -- g8 blue
  - g13 -- g14 yellow
  - j4 -- -b4 black
  # LED cathode to GND
  - j22 -- -b22 black
  # Scope: CH2 = voltage of C1 (column 8), CH1 = output of U1 (column 14)
  - SC.2+ -- j8 blue
  - SC.1+ -- j14 yellow
  - SC.2- -- -b10 black
  - SC.1- -- -b24 black
```

</details>

Fig. 2 follows the same order as Fig. 1: from the left, C1 and Rf, the 40106, then R2 and D1.

- **Plug the 40106 in across the gap** (rows e and f, columns 12–18). With the notch to the left, pin 1 (A) is at
  the lower left (f12) and pin 14 (VDD) at the upper left (e12). The lower columns 12–18 are pins 1–7 and the upper
  columns 12–18 are pins 14–8
- **Power**: a red wire from pin 14 (column 12) to the top + rail, a black wire from pin 7 (VSS, column 18) to the
  bottom − rail. C2 is in c9–c12, with a black wire from column 9 to the top − rail (it sits between +5 V and GND
  right next to pin 14)
- **Unused inputs** (to GND for the same reason as in 3-5): pins 13, 11 and 9 (upper columns 13, 15 and 17) go from
  row a to the top − rail, and pin 5 (lower column 16) from row j to the bottom − rail. The outputs (pins 6, 8, 10
  and 12) are left unconnected
- **Oscillator**: extend pin 1 (column 12) to column 8 with the blue wire `g12 -- g8`. Plug C1 (h4–h8, with a black
  wire from column 4 to the − rail) and Rf (i8–i13) into column 8. The body of Rf floats over columns 9–12, and its
  right pin (column 13) is pin 2 (output).
  Pin 2 and pin 3 (input of U2, column 14) are joined by the yellow wire `g13 -- g14`
- **LED**: pin 4 (output of U2, column 15) → R2 (h15–h20) → D1 (anode at f20, cathode at f22) → black wire to the −
  rail (the anode is the longer pin)
- The top and bottom − rails are joined at the leftmost column 1. The bottom + rail is not used
- For the AD3, V+ (red) of Supplies goes to the top + rail and GND (black) to the top − rail. For the oscilloscope,
  plug **2+ (blue) into column 8 of the C1 voltage (`j8`) and 1+ (yellow) into column 14 of the U1 output (`j14`)**,
  and 1− and 2− (black) into the bottom − rail. Fig. 2 draws the one AD3 as two boxes, power supply (top) and
  oscilloscope (bottom)
- The current through the breadboard is about 2 mA (rough guide), even adding the maximum 31 µA of Rf
  ((5 − 1.9) V ÷ 100 kΩ) and the current of the 40106 itself to the LED's 1.8 mA or so. That is well within the
  range of the breadboard and within the guide for using the AD3 Supplies on USB power alone (1 W for both rails,
  200 mA at 5 V). 1.2 kHz is also within the range (3 MHz or below)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, U2 | CMOS hex Schmitt inverter (only 2 gates used) | 40106 (such as the TI CD40106B) |
| Rf | Resistor (oscillator) | 100 kΩ |
| C1 | Ceramic capacitor (oscillator) | 10 nF (103) |
| C2 | Ceramic capacitor (decoupling) | 0.1 µF (104) |
| R2 | Resistor (LED current limit) | 1 kΩ |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply and oscilloscope | Analog Discovery 3 (Supplies V+ at 5 V, Scope 1+ and 2+) |

## Instrument settings

The output square wave and the charge and discharge of C1 are shown on the same time axis, so use two channels of the
AD3 Scope (1.2 kHz is well within its range).
The input is 1 MΩ, and connecting it to C1 changes the period by only about 0.5 % by calculation
(with 1 MΩ in parallel with C1, charging gets slightly slower and discharging slightly faster).

| Item | Value |
| --- | --- |
| Power supply | Supplies V+ at 5 V, V− not used |
| CH1 (1+) | Output of U1 (pin 2, column 14 in Fig. 2). 1 V/div, 0 V at 1 div from the bottom |
| CH2 (2+) | Voltage of C1 (pin 1, column 8 in Fig. 2). Same 1 V/div and same 0 V position as CH1 (to compare with the output where the thresholds lie within 0–5 V) |
| 1−, 2− | GND |
| Time base | 200 µs/div (about two and a half periods on the screen) |
| Trigger | Rising edge of CH1, 2.5 V (middle of the output swing). Put the trigger point 1 div from the left of the screen |
| Measurements | Frequency, Period, Maximum, Minimum |
| Cursors | Put X1 just after the rising edge of CH1 and X2 just after the falling edge. The CH2 readings are V<sub>T-</sub> and V<sub>T+</sub>, and ΔX (Δ is delta) is the charging time |

CH1 is on the output of U1 rather than the output of U2 (pin 4) because the output of U1 swings cleanly between 0 V and
5 V, and its High and Low line up one to one with charging and discharging. The output of U2 is inverted, and the LED
current pulls its High down to about 3.8 V.

## Viewing on the oscilloscope

Fig. 3 is the screen you should see (a figure drawn by calculation with the typical thresholds).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/scope/08-schmitt-rc-oscillator.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 C1 (CH2) swings 1.9–2.9 V, U1 output (CH1) flips
time: 200us/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: pulse 1.231kHz 2.5V offset 2.5V duty 47.94%, range: 1V/div, position: -3div}
ch2: {wave: ch1 | rc 1ms, range: 1V/div, position: -3div}
cursors: [0.5us, 390us]
measure: [freq, period, vmax, vmin]
notes:
  - band 0 389.5us: charge
  - band 389.5us 812.3us: discharge
  - mark ch2 0 1.9V
  - mark ch2 812.3us 1.9V
  - text ch2 389.5us 2.9V: VT+ 2.9 V
```

</details>

- CH2 is a nearly triangular wave in which rising slopes (charging) and falling slopes (discharging) alternate. The
  maximum 2.90 V is V<sub>T+</sub> and the minimum 1.90 V is V<sub>T-</sub>. CH1 switches at the red dots (the
  instants when CH2 reaches V<sub>T+</sub> or V<sub>T-</sub>)
- The cursors read CH2 = 1.90 V at X1 (just after CH1 goes High) and CH2 = 2.90 V at X2 (just after it goes Low).
  ΔX = 389.5 µs is the charging time t<sub>H</sub>, the same as the 0.390 ms calculated above
- The frequency is 1.231 kHz and the period 812.3 µs. CH2 moves over only 1 V because the difference between the
  thresholds (the hysteresis) is about 1 V
- In a real part the thresholds differ from the typical values, so the frequency, maximum and minimum will not be the
  same as in this figure (see the table below)

The procedure for viewing the square wave of the U1 output with the AD3 Spectrum and reading the odd harmonics, and the
calculation of the LED current, are split off into 3-16.

## Values to check

All values are calculated values. The thresholds are the typical values of the TI CD40106B (at 5 V, V<sub>T+</sub>
2.9 V and V<sub>T-</sub> 1.9 V).
Besides the oscilloscope, you can also measure the frequency at the output of U1 or U2 with a multimeter that has a
frequency range (Hz).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Frequency of the U1 output (Frequency of CH1) | about 1.23 kHz (period 0.812 ms). The rough formula gives about 833 Hz | Calculated with the minimum to maximum thresholds in the datasheet (5 V, 25 °C), it can spread from 0.66 to 4.2 kHz. It is not as accurate as the crystal of 3-5 |
| Maximum and minimum of the C1 voltage (Maximum and Minimum of CH2) | about 2.9 V and about 1.9 V | These are V<sub>T+</sub> and V<sub>T-</sub> themselves. With these two you can recalculate the period with the formulas above |
| Waveform | CH1 is a square wave (clear rising and falling edges), CH2 a nearly triangular wave | The Schmitt hysteresis makes the output transitions fast. C1 charges and discharges through Rf, so it follows a curve |
| With Rf changed to 1 MΩ | The frequency drops to 1/10 (about 123 Hz; the rough formula gives about 83 Hz) | The frequency is inversely proportional to Rf and C1 |
| With the supply voltage changed | The frequency changes slightly | Because the thresholds V<sub>T+</sub> and V<sub>T-</sub> depend on the supply voltage (the factor 1.2 of the formula differs for each supply voltage) |

## Verification with LTspice

This exercise is outside the scope of LTspice. The period is set only by the thresholds V<sub>T+</sub> and
V<sub>T-</sub> of the 40106, and the thresholds are **values assumed** from the typical values in the datasheet.
A SPICE model would only give the period of the formula from the assumed values, which does not verify the real part.
The formulas were checked by arithmetic.

<details><summary>Results table</summary>

| Item | Value in the text | Arithmetic | Match |
| --- | --- | --- | --- |
| Charging t<sub>H</sub> | 0.390 ms | 1 ms × ln(3.1 ÷ 2.1) = 0.390 ms | Agrees |
| Discharging t<sub>L</sub> | 0.423 ms | 1 ms × ln(2.9 ÷ 1.9) = 0.423 ms | Agrees |
| Period, frequency | 0.812 ms, about 1.23 kHz | 0.812 ms, 1.231 kHz | Agrees |

</details>

## Sources

Original work. The thresholds and output current are from the Texas Instruments
[CD40106B datasheet](https://www.ti.com/lit/ds/symlink/cd40106b.pdf) (Electrical Characteristics: V<sub>P</sub>,
V<sub>N</sub>, I<sub>OH</sub>; the pin arrangement is in Pin Configuration and Functions).
