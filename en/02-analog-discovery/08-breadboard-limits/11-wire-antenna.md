---
book: analog-discovery
chapter: 8
id: 8-11
title: The antenna effect of a long wire (broadcast pickup)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 6056298a9f3a1dd5237393a932182cc88e021648
---

# 8-11 The antenna effect of a long wire (broadcast pickup)

Leave a long wire plugged into an input column of the breadboard with its far end connected to nothing,
and the wire becomes a **medium wave antenna**. Medium wave broadcast signals (531–1602 kHz) are all around, and
they induce a few mV in the wire. When the input impedance is high (such as the 1 MΩ (megohm) of the Scope),
almost all of that lands on the input.

This exercise plugs one unconnected wire into an input column and looks for broadcast lines with the **AD3 Spectrum**.
It compares how the pickup changes with the wire length (10 cm and 1 m) and with whether the input column is pulled down to GND (terminated)
with 1 kΩ (kilohm).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/11-wire-antenna.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Wire antenna equivalent (induced e, capacitance Cant)
parts:
  E1: sine 2,3 2,6 l=$e$
  Cant: capacitor 3,3 6,3 10p l=$\mathrm{C_{ant}}$
  RT: resistor 7,3 7,6 1k l=$\mathrm{R_T}$
  M1: voltmeter 9,3 9,6 l=$\mathrm{CH1}$
  G1: ground 7,6
wires:
  - 2,3 -- 3,3
  - 6,3 -- 7,3
  - 7,3 -- 9,3
  - 2,6 -- 7,6
  - 7,6 -- 9,6
style:
  pitch: 1.2
```

</details>

- e and C<sub>ant</sub> are not parts but the equivalent circuit of a wire placed in a radio field. e is the voltage the electric field of the broadcast signal induces in the wire
  (field × effective height; the effective height of a short wire is about half its length), and C<sub>ant</sub> is the capacitance between the wire and its surroundings (GND, desk, floor)
- R<sub>T</sub> is the termination resistor. **Measure first without it**, then plug it in and measure again
- The input of CH1 (Scope 1+) is 1 MΩ ∥ 24 pF, and without R<sub>T</sub> this is the load on the node

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/11-wire-antenna.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Wire in col 10, far end open. RT is cols 6→10
board: half
parts:
  RT: resistor c10 c6 1k
  WIRE:
    type: device
    at: top
    label: Wire 10 cm or 1 m (open end)
    pins: [end]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, 1-, GND]
wires:
  - WIRE.end -- b10 green [h-10]
  - AD.1+ -- a10 orange
  - AD.1- -- -t18 black
  - AD.GND -- -t20 black
  - a6 -- -t6 black
```

</details>

- Column 10 is the input node. The far end of the green wire connects to nothing; stretch it out on the desk
- Plug in R<sub>T</sub> (columns 6→10) and the black jumper from column 6 down to the GND rail only when terminating
- The AD GND is connected to the PC GND through USB. The "other pole" of the wire is this GND and the wiring of the PC and its power supply

## Instrument settings

The instruments are the Analog Discovery 3 Spectrum (to tell the broadcast lines apart by frequency) and Scope.

| Instrument | Setting |
| --- | --- |
| Spectrum | 0–2 MHz, CH1, Window Flat Top, unit dBm, Average 8 |
| Scope | CH1, Range 1 mV/div (rough guide for a fine Range), time base 500 ns/div |
| Procedure | Read three cases: 10 cm wire → change to 1 m → plug in R<sub>T</sub> |

The line frequencies depend on the region. In Tokyo, look for NHK Radio 1 at 594 kHz and Radio 2 at 693 kHz; elsewhere, look for the lines of nearby stations
(medium wave stations sit on frequencies 9 kHz apart). Fig. 3 is the screen for the long wire (1 m), assuming only one station at 594 kHz.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/spectrum/11-wire-antenna.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 1 m wire, 594 kHz station at −43.6 dBm (1.47 mV rms)
device: ad3
sweep: 0-2MHz
samples: 16384
window: flattop
unit: dBm
ref: -30dBm
signal: sine 594kHz 2.08mV
markers: [594kHz]
```

</details>

Looking at the same node on the Scope shows a sine wave of about 2 mV, as in Fig. 4. In reality the amplitude moves with the broadcast audio (AM)
and the waves of other stations overlap, so the spectrum is easier to read than the time waveform.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/11-wire-antenna.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Node of the 1 m wire, 594 kHz sine, 2.08 mV amplitude
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 594kHz 2.08mV, range: 1mV/div}
measure: [vpp, freq]
```

</details>

The AD3 Scope has 14 bits, so on the ±2.5 V Range one step is about 0.3 mV (5 V ÷ 16384, rough guide).
A 2 mV wave looks like a staircase of about 14 steps. The Spectrum reads an average over many points, so it can read smaller lines than this (the −78 dBm of the 10 cm wire).

## Parts

| Part | Value / type | Note |
| --- | --- | --- |
| Wire | 10 cm and 1 m of solid wire (0.64 mm) | Far end open. Stretch the 1 m wire straight across the desk |
| R<sub>T</sub> | 1 kΩ, 1/4 W | Termination resistor. Almost no current |
| Power supply | Not used | Only the radio waves coming from outside are observed |

## Values to check

Calculated values. Field strength 10 mV/m (RMS; 80 dBµV/m (µ is micro), a rough guide for a few tens of km from a strong station, **assumption**), effective height of the wire half its length,
C<sub>ant</sub> 1.5 pF for 10 cm and 10 pF for 1 m (**assumption**; it changes by about a factor of two with how the wire lies). The Scope input is 1 MΩ ∥ 24 pF.
dBm is the power referred to 50 Ω (ohm), as in the AD Spectrum.

| Condition | Induced voltage e (RMS) | Node voltage (RMS) | Spectrum line |
| --- | --- | --- | --- |
| 10 cm, unterminated | 0.5 mV | 29.4 µV | −77.6 dBm |
| 1 m, unterminated | 5 mV | **1.47 mV** | **−43.6 dBm** |
| 1 m, R<sub>T</sub> 1 kΩ | 5 mV | 0.185 mV | −61.6 dBm |

- Unterminated, the node is a **capacitive voltage divider** of C<sub>ant</sub> and the 24 pF input capacitance of the oscilloscope (the same shape as the floating column of 8-5).
  With the 1 m wire, 10 / (10 + 24) = 29 % comes straight in
- Making the wire 10 times longer makes e 10 times larger and the divider ratio 5 times larger, so the line rises by 34 dB
- Terminating with 1 kΩ makes a divider with the impedance of C<sub>ant</sub> at 594 kHz, 1 / (2π × 594 kHz × 10 pF) = 26.8 kΩ (π is pi),
  which lowers it by 18 dB. But **it does not disappear**: making the wire short works best

**Do not leave a wire plugged into an unused input.** For the wires to the instrument too, instead of one long wire,
twist it with the GND wire (twisted pair) or use coaxial cable (the BNC adapter). Two twisted wires receive
the same voltage from the radio waves, and it cancels. The GND loop of 8-10 is likewise a way in for radio waves and magnetic fields.

## Verification with LTspice

`sim/11-wire-antenna.cir` runs an AC analysis at 594 kHz of the induced voltage e → C<sub>ant</sub> → the node (1 MΩ ∥ 24 pF, with and without R<sub>T</sub>)
(the field strength, effective height and capacitance are the assumptions in the text).

<details><summary>Results table</summary>

| Condition | Value in the text (node RMS) | LTspice | Result |
| --- | --- | --- | --- |
| 10 cm, unterminated | 29.4 µV | 29.41 µV, +0.6° | Match |
| 1 m, unterminated | 1.47 mV | 1.4705 mV, +0.5° | Match |
| 1 m, R<sub>T</sub> 1 kΩ | 0.185 mV | 0.18494 mV, +82.8° | Match |

</details>

dBm is the arithmetic 10 log₁₀ (V<sub>rms</sub>² / 50 Ω / 1 mW), computed from the LTspice voltages.

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).

See also: [Medium wave (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/中波), [Twisted pair cable (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ツイストペアケーブル)
