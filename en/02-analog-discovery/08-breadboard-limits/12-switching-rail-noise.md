---
book: analog-discovery
chapter: 8
id: 8-12
title: Power rail noise (adding a switching power supply)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 405a9ad10e2c88a24ee9f062bffcd0a01861cfb0
---

# 8-12 Power rail noise (adding a switching power supply)

A switching power supply (DC-DC converter) changes voltage by turning its input current on and off at a fixed period.
Seen from other circuits connected to the same 5 V rail, the rail shakes at that period. This exercise puts an MT3608
boost module (switching at 1.2 MHz; the same one as 5-11 of the circuits book) on the 5 V rail and uses the AD3 Spectrum to see
**how much of the ripple reaches a distant part of the rail (where the quiet circuit takes its power)**.
As a countermeasure, an L and C filter (10 µH (microhenry) and 10 µF) is put at the power entry of the quiet circuit for comparison.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/12-switching-rail-noise.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 MT3608 on the 5 V rail, quiet side after LC filter
parts:
  V1: vsource 1,4 1,8 5
  M2: voltmeter 4,4 4,8 l=$\mathrm{CH2}$
  U1:
    type: ic3
    at: 7,4
    label: MT3608
    pins: [IN, GND, OUT]
  RL: resistor 10,4 10,8 1k l=$\mathrm{R_L}$
  Lf: inductor 4,1 8,1 10u l=$\mathrm{L_f}$
  Cf: capacitor 12,1 12,8 10u l=$\mathrm{C_f}$
  RQ: resistor 14,1 14,8 20k l=$\mathrm{R_Q}$
  M1: voltmeter 17,1 17,8 l=$\mathrm{CH1}$
  G1: ground 7,8
wires:
  - 1,4 -- 4,4
  - 4,4 -- U1.IN
  - U1.OUT -- 10,4
  - U1.GND -- 7,8
  - 4,4 -- 4,1
  - 8,1 -- 12,1
  - 12,1 -- 14,1
  - 14,1 -- 17,1
  - 1,8 -- 4,8
  - 4,8 -- 7,8
  - 7,8 -- 10,8
  - 10,8 -- 12,8
  - 12,8 -- 14,8
  - 14,8 -- 17,8
style:
  pitch: 1.2
```

</details>

- V1 is V+ (5 V) of the AD3 Supplies. U1 is the MT3608 boost module (set its output to 9.0 V with the trimmer beforehand), and R<sub>L</sub> 1 kΩ (kilohm) is the load
- R<sub>Q</sub> 20 kΩ stands in for the quiet circuit (an op amp or a sensor). L<sub>f</sub> and C<sub>f</sub> are the filter at its power entry
- To compare **without the filter**, replace L<sub>f</sub> with a wire and remove C<sub>f</sub>
- CH2 is at the module's input (where VIN+ is plugged in), and CH1 at the quiet circuit's power. Both read against GND

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/12-switching-rail-noise.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Quiet circuit cols 5–14, module input col 20
board: half
parts:
  Lf: inductor c5 c9 10u
  RQ: resistor b9 b14 20k
  Cf: capacitor/ceramic d9 d12 10u
  RL: resistor c24 c28 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1+, 1-, 2-, 2+]
  M1:
    type: device
    at: top
    label: MT3608 boost module (9.0 V)
    pins: [VIN+, VIN-, VOUT+, VOUT-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t5 -- a5 red
  - AD.1+ -- a9 yellow
  - a12 -- -t12 black
  - a14 -- -t14 black
  - AD.1- -- -t16 black
  - AD.2- -- -t17 black
  - AD.2+ -- +t19 white
  - M1.VIN- -- -t21 black
  - M1.VIN+ -- +t20 red
  - M1.VOUT- -- -t26 black
  - M1.VOUT+ -- a24 orange
  - a28 -- -t28 black
```

</details>

- The power (AD3 V+) comes in at the top left end (column 1 of +t). The branch to the quiet circuit is at column 5 and the module's VIN+ at column 20, both from the same + rail.
  CH2 (2+) is right next to the module's input (column 19 of +t)
- The wire for the module's output (9 V) is orange so that it is not confused with 5 V. R<sub>L</sub> is at columns 24→28
- Column 9 is the quiet circuit's power (CH1). L<sub>f</sub> (columns 5→9), C<sub>f</sub> (columns 9→12) and R<sub>Q</sub> (columns 9→14) meet here

## Instrument settings

The instruments are the Analog Discovery 3 Supplies (5 V), Spectrum (to split the ripple into lines by frequency) and Scope.

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V. V− is not used |
| Spectrum | 0–8 MHz, CH1 and CH2, Window Flat Top, unit dBm, Average 16 |
| Scope | CH1, Offset −5 V (subtract the 5 V DC to see only the ripple), the finest Range (Fig. 4 is drawn at 200 µV/div; which Ranges can be chosen is not verified), time base 200 ns/div, Average 16 |
| Procedure | Two cases: without the filter (L<sub>f</sub> a wire, no C<sub>f</sub>) → with the filter |

The Supplies power is 5 V × 19 mA ≈ 95 mW at the module's input (assuming 85 % conversion efficiency), within the rough guide for USB-powered Supplies (1 W for the two supply channels).
If the Scope cannot combine that Offset with a fine Range, read only with the Spectrum (the Offset range is not verified).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/spectrum/12-switching-rail-noise.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Quiet power, no filter, 1.2 MHz and multiples
device: ad3
sweep: 0-8MHz
samples: 16384
window: flattop
unit: dBm
ref: -50dBm
signal:
  - sine 1.2MHz 0.278mV
  - sine 2.4MHz 0.141mV
  - sine 3.6MHz 0.0441mV
  - sine 4.8MHz 0.0661mV
  - sine 6MHz 0.0512mV
  - sine 7.2MHz 0.0418mV
markers: [1.2MHz, 2.4MHz, 4.8MHz]
```

</details>

Fig. 4 is the time waveform of the same ripple (drawn as the sum of the lines up to the 4th harmonic; the 7.540 MHz inside sin is the angular frequency 2π (π is pi) × 1.2 MHz.
The real thing also carries lines above the 5th, so the switching instants are sharper and it reaches 1.09 mVpp).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/12-switching-rail-noise.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Ripple, no filter, period 833 ns, 0.75 mVpp
time: 200ns/div
trigger: ch1 rising 0V
ch1: {wave: "= 0.278mV*sin(7.540MHz*t+3.410) + 0.141mV*sin(15.08MHz*t+2.117) + 0.0441mV*sin(22.62MHz*t+1.712) + 0.0661mV*sin(30.16MHz*t+4.609)", range: 200uV/div}
measure: [vpp, freq]
```

</details>

## Parts

| Part | Value / type | Note |
| --- | --- | --- |
| U1 | MT3608 boost module | Switches at 1.2 MHz (datasheet value). Set the output to 9.0 V. The same one as 5-11 of the circuits book |
| R<sub>L</sub> | 1 kΩ, 1/4 W | Load. 81 mW at 9 V (less than half of 1/4 W) |
| L<sub>f</sub> | 10 µH, axial leaded part (DCR about 0.1 Ω) | The current is about 0.25 mA, so a small part is fine |
| C<sub>f</sub> | 10 µF, multilayer ceramic capacitor (X7R, leaded) | At 5 V the capacitance falls below the marked value (6-9) |
| R<sub>Q</sub> | 20 kΩ, 1/4 W | Stands in for the quiet circuit |
| Power supply | AD3 Supplies 5 V | Within the rough guide of 1 W, including the 95 mW of the module's input |

## Values to check

Calculated values. Inside the module is an **assumption**: input capacitor 22 µF (ESR 10 mΩ, ESL 2 nH), coil 22 µH, efficiency 85 %.
The input current then averages 19 mA and flows as a triangle, 0 → 56.5 mA → 0, every period (833 ns) (discontinuous operation, where the current returns to 0;
it rises in 249 ns and falls in 311 ns). The wiring is 230 nH for the 20 cm wire from the AD3 to the rail, 5.5 nH for columns 1→5 of the rail, 30.7 nH for columns 5→20,
and 43 nH for the 5 cm wire to the module (formula of 8-3, **assumption**).

| Quantity | Without the filter | With the filter |
| --- | --- | --- |
| Ripple at the module's input (CH2) | 1.34 mVpp, 1.2 MHz line −60.0 dBm | 1.47 mVpp (almost the same) |
| Ripple on the quiet circuit's power (CH1) | **1.09 mVpp**, 1.2 MHz line **−61.1 dBm** | below 1 µV, −139 dBm (ideal model) |
| 2.4 / 4.8 MHz lines (CH1) | −67.0 / −73.6 dBm | −153 / −170 dBm |

- Of the 56.5 mApp ripple of the input current, only 0.35 mApp flows in the wire toward the AD3. The capacitor inside the module takes the rest.
  Even so, the 230 nH of the wire is ωL ≈ 1.7 Ω at 1.2 MHz (ω (omega) = 2πf, π is pi), so about 1 mV of ripple appears on the rail
- Without the filter, the quiet circuit's power (column 9) also shakes about 90 % as much as the module's input (0.278 mV and 0.315 mV at 1.2 MHz).
  That is because the wire to the AD3 (230 nH), which carries the ripple current, is much larger than the rail from columns 5→20 (30.7 nH)
- The corner of L<sub>f</sub> and C<sub>f</sub> is 1 / (2π√(10 µH × 10 µF)) = 15.9 kHz. 1.2 MHz is 75 times that, so ideally it drops by 78 dB
  (calculated value). **The real thing does not drop this far**: the ESL of the C<sub>f</sub> pins and coupling between the wires before and after the filter take effect.
  Where the measured line stops is what this exercise checks by measurement
- The ripple of about 1 mV looks small, but on the supply of an amplifier with a gain of 100 or on a sensor's reference voltage it can become 100 mV at the output

**Do not put a switching power supply directly on the same rail as a quiet circuit.** If you do, add a larger capacitor at the module's input
(such as a 100 µF electrolytic) to reduce the ripple flowing in the wire, and take the quiet circuit's power after an LC filter.
Separating the GND returns too (single-point grounding of 8-10) works even better.

## Verification with LTspice

`sim/12-switching-rail-noise.cir` replaces the module with an "input capacitor + triangular input current" model (the assumption in the text),
connects the wiring L and the quiet circuit (R<sub>Q</sub>, L<sub>f</sub>, C<sub>f</sub>), and runs a transient analysis. It takes the 30 periods from 0.9 to 1 ms
and gets the line sizes with an FFT aligned to the period (the FFT processes the LTspice waveform in Python).

<details><summary>Results table</summary>

| Quantity | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Input current (average, ripple) | 19 mA, 56.5 mApp | 18.98 mA, 56.49 mApp | Match |
| Current ripple in the wire toward the AD3 | 0.35 mApp | 0.35 mApp | Match |
| CH1 ripple (without the filter) | 1.09 mVpp, −61.1 / −67.0 / −73.6 dBm | 1.090 mVpp, −61.1 / −67.0 / −73.6 dBm | Match |
| CH2 ripple (without / with the filter) | 1.34 / 1.47 mVpp | 1.341 / 1.472 mVpp | Match |
| CH1 at 1.2 MHz (with the filter) | −139 dBm | −139.1 dBm | Match |

</details>

The time waveform of Fig. 4 is drawn with the magnitudes and phases of this FFT up to the 4th harmonic.

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).
The switching frequency of the MT3608 is from the [MT3608 datasheet (Olimex document)](https://www.olimex.com/Products/Breadboarding/BB-PWR-3608/resources/MT3608.pdf).

See also: [DC-DC converter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/DC-DCコンバータ)
