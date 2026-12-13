---
book: analog-discovery
chapter: 6
id: 6-1
title: "|Z| and phase of a resistor — how a reference resistor measures"
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: e52a09181e041f2f1bb255c8a74304450382e632
---

# 6-1 |Z| and phase of a resistor — how a reference resistor measures

The **Impedance** tool of WaveForms (an impedance analyzer) can measure without the dedicated adapter:
one **known reference resistor Rref** is enough. W1 puts out a sine wave, Rref and the DUT are connected in
series, and the two oscilloscope channels read at the same time the voltage across Rref (proportional to the
current) and the voltage across the DUT. This exercise measures a known resistor to check that the method itself is right.
Automatic ranging with the adapter is in 6-5.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/01-resistor-z-phase.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Rref and the DUT in series give current and voltage
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 1k
  Rdut: resistor 9,3 12,3 1k l=$\mathrm{R_{DUT}}$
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

- **1+/1− are across Rref**. The voltage read, V1, divided by Rref gives the current flowing in the series
  circuit, I = V1 / Rref
- **2+/2− are across the DUT**. From the voltage read, V2, and I, Z<sub>DUT</sub> = V2 / I = Rref × V2 / V1
- The phase is read as how far the CH2 waveform is shifted from CH1. **For a resistor it is ideally 0°**

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/01-resistor-z-phase.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 1k
  Rdut: resistor d10 d14 1k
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

- Column 5 is the W1 node, column 10 is the midpoint of Rref and R<sub>DUT</sub> (the same column, so different
  rows are still connected), and column 14 is GND
- 1+ (orange) and W1 (yellow) go into the same column 5, so 1+ is routed around from half a column to the right so
  the wires do not overlap ([h10]). The same goes for 1− and 2+ in column 10
- R<sub>DUT</sub> is a known 1 kΩ (kilohm) this time. Replace it with another part and the same wiring measures that part's Z

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, 1 kHz, Amplitude 1 V |
| Scope | CH1 = across Rref (differential), CH2 = across the DUT (differential). Range 200 mV/div for both |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |

Choose Rref **of the same order of magnitude as the DUT** (here both are 1 kΩ). When they are orders apart, one of
the readings becomes too small and the error grows.

The two traces have the same amplitude and the same phase, so they overlap exactly and look like one.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/01-resistor-z-phase.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 (Rref) and CH2 (DUT), same amplitude and phase
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.5V, range: 200mV/div}
ch2: {wave: sine 1kHz 0.5V, range: 200mV/div}
measure: [vpp, freq, phase]
```

</details>

Half of Vpp is the amplitude in the table (0.500 V). Phase reads 0°.

## Values to check

Calculated values.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1 (across Rref) | 0.500 V | I = 0.500 mA |
| CH2 (across the DUT) | 0.500 V | V2 |
| Z<sub>DUT</sub> = Rref × V2 / V1 | 1.00 kΩ, phase 0° | Agrees with the known 1 kΩ → the method is right |

With a DUT other than 1 kΩ, the same equation gives Z. If the phase moves away from 0°, the part is not a pure
resistance (checked with a capacitor and an inductor in 6-2 and 6-3).

## Verification with LTspice (not applicable)

This is only a divider of two equal resistors, so it was checked by arithmetic. With 1 kΩ + 1 kΩ in series and 1 V,
the current is 0.5 mA, each voltage is 0.500 V, Z = Rref × V2 / V1 = 1.00 kΩ and the phase is 0°. These agree with the values in the text.

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section).
