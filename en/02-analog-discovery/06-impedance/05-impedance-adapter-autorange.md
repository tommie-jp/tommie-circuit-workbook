---
book: analog-discovery
chapter: 6
id: 6-5
title: The Impedance Analyzer Adapter (automatic ranging)
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: —
ja: cff8bc5334ce0650bf6bdcc9a4d8e6ab9eb4c57a
---

# 6-5 The Impedance Analyzer Adapter (automatic ranging)

In 6-1 to 6-4 you chose the reference resistor Rref yourself and plugged it in. Digilent's own
**Impedance Analyzer Adapter** is a dedicated board that **switches this Rref automatically with built-in
relays**, so you only clamp the DUT to measure it. The method is the same,
"read across the reference resistor and across the DUT"; only the work of choosing Rref
goes away.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/05-impedance-adapter-autorange.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Connection through the adapter
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
  ADP:
    type: device
    at: 9,1.25
    label: Z Analyzer Adapter
    pins: [W1, GND, 1+, 1-, 2+, 2-, DUT+, DUT-]
  DUT:
    type: device
    at: 5.5,4
    turn: r90
    label: DUT
    pins: [P2, P1]
wires:
  - AD.W1 -- ADP.W1
  - AD.GND -- ADP.GND
  - AD.1+ -- ADP.1+
  - AD.1- -- ADP.1-
  - AD.2+ -- ADP.2+
  - AD.2- -- ADP.2-
  - ADP.DUT+ -| DUT.P1
  - ADP.DUT- -| DUT.P2
```

</details>

- The adapter plugs straight into the 2×15 connector of the AD3 (the six lines W1, GND, 1± and 2± are
  wired on the board). **The DUT is just clamped in the terminal block (J2) of the adapter**, and
  no breadboard is needed
- Inside the adapter, **relays switch among several built-in reference resistors (0.1 % accuracy)**
  to put one in series with the DUT, and pass 1+/1− (across the reference resistor) and 2+/2− (across the DUT) to the
  oscilloscope of the AD3 — the board does what you did by hand in 6-1 to 6-4

This exercise has no wiring diagram — the DUT is just clamped in the terminal block of the adapter, and there are no parts to plug into a board and no wires.

## Instrument settings

The instruments are the Analog Discovery 3 and its adapter (to choose Rref automatically).

| Instrument | Setting |
| --- | --- |
| Wavegen | Set automatically by the Impedance instrument (do not touch it) |
| Impedance | Reference: **Adapter** (automatic ranging). Set Start and Stop to the range to measure |

As in 6-1 to 6-4, 1+/1− and 2+/2− inside the adapter can be seen in Scope.
With a 100 nF capacitor as the DUT, a W1 amplitude of 1 V and a frequency of 1 kHz, the adapter chooses Rref = 1 kΩ (kilohm), as in the table.
Then X<sub>C</sub> = 1/(2π (π is pi) × 1 kHz × 100 nF) = 1591.5 Ω and the \|Z\| of the whole circuit is √(1000² + 1591.5²) = 1879.6 Ω, so
the current is 1 V / 1879.6 Ω = 0.532 mA. CH1 (across Rref) is 0.532 mA × 1 kΩ = 0.532 V,
CH2 (across the DUT) is 0.532 mA × 1591.5 Ω = 0.847 V, and CH2 lags CH1 by 90°.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/05-impedance-adapter-autorange.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 CH2 (100 nF voltage) lags CH1 (current) by 90°
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.532V, range: 500mV/div}
ch2: {wave: sine 1kHz 0.847V phase -90deg, range: 500mV/div}
measure: [vpp, phase]
```

</details>

The Vpp in Fig. 2 is 1.06 V on CH1 and 1.69 V on CH2 (twice the amplitude).

## Values to check

The automatic ranging table of the adapter given in the official documents (the reference resistor the adapter
chooses for each rough value of the DUT).

| Rough value of the DUT | Reference resistor chosen |
| --- | --- |
| C ≈ 100 pF | 1 MΩ |
| C ≈ 1 nF | 100 kΩ |
| C ≈ 10 nF | 10 kΩ |
| C ≈ 100 nF | 1 kΩ |
| C ≈ 1 µF (microfarad) | 1 kΩ |
| C ≈ 10 µF | 100 Ω |
| C ≈ 100 µF | 10 Ω |
| L ≈ 1 µH | Same band as the resistor for 100 nF (around 1 kΩ) |
| L ≈ 10 µH | Same band as the resistor for 1 µF (around 1 kΩ) |
| L ≈ 100 µH | Same band as the resistor for 10 µF (around 100 Ω) |
| L ≈ 1 mH | Same band as the resistor for 100 µF (around 10 Ω) |

The C ≈ 1 µF row is copied from the official table as 1 kΩ. Every tenfold increase of C makes |Z| one tenth, so
by the same rule as the other rows it should be 100 Ω; it looks like the official table is off by one step. The table is a "rough guide";
in practice WaveForms chooses from the measured |Z| and the frequency.

The adapter switches automatically among **six steps, 10 Ω, 100 Ω, 1 kΩ, 10 kΩ, 100 kΩ and 1 MΩ**
(the board does automatically exactly what 6-1 explained as "match Rref to the order of magnitude of the DUT").

What it shows:

- **The Rref values you chose by hand in 6-1 to 6-4 almost match this table.**
  For example, in 6-3 (a 10 mH inductor at 10 kHz) XL ≈ 628 Ω and Rref = 680 Ω was
  chosen; the adapter chooses the same band (100 Ω to 1 kΩ) automatically
- **There are only six steps, so when the DUT value is near a boundary the error grows at the change of range.**
  When you choose Rref yourself, there are cases where you can avoid the boundary and pick a value that fits exactly —
  automatic ranging is fast, but for borderline values manual choice gets closer
- According to the AD3 documents (Reference Manual), when the adapter is used, the digital I/O and the
  Supplies power are used to control the relays of the adapter. The adapter's documents give its current draw as
  about 25 mA, but this is not a value measured with the AD3, and **the value with the AD3 is not verified**
  (25 mA at 5 V is about 0.13 W, well below the limit of Supplies (0-2))

## Verification with LTspice (not applicable)

This exercise is about the adapter (a board that switches reference resistors with relays), and its internal circuit is outside the scope of SPICE. The values of Fig. 2 were checked by arithmetic. X<sub>C</sub> = 1 / (2π × 1 kHz × 100 nF) = 1591.5 Ω, |Z| = √(1000² + 1591.5²) = 1879.6 Ω, current 1 V / 1879.6 Ω = 0.532 mA, CH1 = 0.532 V, CH2 = 0.532 mA × 1591.5 Ω = 0.847 V, and the phase lags the current by 90°. These agree with the values in the text.

## Sources

Original work. The functions, the automatic ranging table and the current draw of the adapter are from Digilent's
[Analog Discovery Impedance Analyzer Reference Manual](https://digilent.com/reference/add-ons/impedance-analyzer/reference-manual)
(the adapter's documents date from the earlier models; whether the table and the current draw are the same with the AD3 is not verified).
That the adapter uses Supplies and DIO, and the frequency range of Impedance (20 µHz to a quarter of the system clock,
25 MHz by default), are from the
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf).
The instrument operation is from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section).
