---
book: analog-discovery
chapter: 8
id: 8-2
title: Measuring the capacitance to the next row (a few pF)
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 351ee7e4948bb198a38ec442332fc55fd35f4748
---

# 8-2 Measuring the capacitance to the next row (a few pF)

8-1 showed that a single jumper is not a problem. Next, measure the parasitics of the **structure of the breadboard itself**.
Between **two rows that are connected to nothing and only sit side by side**, the metal strips are close together
and form a capacitance of a few pF. Measure this small capacitance with the same reference-resistor
method as 6-1 to 6-4.

This chapter measures the basis of the rough guide for the breadboard (3 MHz or below), so this exercise drives 10 MHz, past 3 MHz, on purpose.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/02-row-capacitance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reference resistor and stray capacitance between rows
parts:
  AD:
    type: device
    at: 1,1
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, 1+, W1]
    turn: mirror
  Rref: resistor 6,4 9,4 330
  Cstray: capacitor 12,4 15,4 2.5p l=$\mathrm{C_{stray}}$
  G1: ground 17,4
  Cin: capacitor 12,4 12,6 48p l=$\mathrm{C_{in}}$
  G2: ground 12,6
wires:
  - AD.W1 -- 6,1.75
  - 6,1.75 -- 6,4
  - AD.1+ -| 6,1.75
  - AD.1- -| 9,4
  - 9,4 -- 12,4
  - AD.2+ -| 12,4
  - AD.2- -| 15,4
  - 15,4 -- 17,4
  - AD.GND -| 17,4
notes:
  - box 13.5,3.4 13.95,4.4 orange
  - text 13.7,2.5 orange center: Stray C between rows
  - text 13.7,2.9 orange center: not a part
  - box 11.45,4.6 12.45,5.9 orange
  - text 10.9,5.3 orange right: AD input C
  - text 10.9,5.7 orange right: not a part
```

</details>

- C<sub>stray</sub> is **not a part**. It is not a mounted component; it stands for the stray capacitance that arises because
  two rows of the breadboard are close together (it does not appear in the wiring diagram)
- C<sub>in</sub> is not a part either. It is **the input capacitance of the AD scope** (about 24 pF per input, 2-9).
  Two inputs, CH2 (2+) and the − side of CH1 (1−), connect to column 10, so together about
  48 pF goes to GND in parallel with C<sub>stray</sub>. It is **much larger than the 2.5 pF
  to be measured**, so a single measurement cannot isolate C<sub>stray</sub>.
  The "take the difference" procedure below cancels the input capacitance
- Rref (330 Ω) is chosen to match the impedance of column 10 at 10 MHz (about 320 Ω for C<sub>in</sub> + C<sub>stray</sub>
  ≈ 50 pF)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/02-row-capacitance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 330
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.W1 -- a5 yellow [h-10]
  - AD.GND -- -t3 black
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- a10 black [h-10]
  - AD.2+ -- b10 purple [h-10]
  - AD.2- -- -t14 black
  - a11 -- -t11 black
notes:
  - box a10 e11 orange
  - text g10 orange left bold: Stray C_stray between columns 10 and 11
  - text h10 orange left bold: (not a part, nothing is inserted)
```

</details>

- Nothing is connected **on purpose** to the far end of Rref (column 10, a–e), only the instrument's 1− and 2+.
  Column 10 and the neighboring column 11, tied to GND (on the same a–e side, `a11 -- -t11`), are the only things
  close together on the breadboard
- 1− (a10) is at the far end of Rref. CH1 measures the voltage across Rref (= current × Rref)
- The black wire from column 11 to the − rail (`a11 -- -t11`) is **the wire you plug and unplug**. Measure twice, with it
  unplugged (column 11 floating) and plugged in (column 11 at GND), and take the difference
- 2+ (column 10) connects only to the far end of Rref. ERC says "not connected to anything else", but **this is
  intended**: what we want to measure is the stray capacitance to the neighbor when this row is connected to nothing

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **10 MHz**, Amplitude 1 V |
| Scope | CH1 = across Rref, CH2 = voltage of column 10 (the floating side) to GND |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |
| Procedure | Measure once with the column 11 black wire **unplugged** and once **plugged in**, and take the difference in capacitance |

At low frequencies X<sub>C</sub> is too large, almost no current flows, and the difference between plugged and unplugged
does not show on CH2 (it is buried in noise).
**It only becomes measurable once you go up to 10 MHz**, which tells how small this parasitic is.

10 MHz is above the bandwidth of the AD3 2×15 header used directly (9 MHz at −3 dB, 5-8), so this exercise
measures **with the BNC adapter fitted** (Scope 30+ MHz, Wavegen 12 MHz at −3 dB). The reading is a ratio to CH1,
so as long as the two channels have the same bandwidth, the effect of the bandwidth is small (rough guide).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/02-row-capacitance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Column 11 wire in, CH2 lags CH1 by 90°
time: 20ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 0.723V, range: 200mV/div}
ch2: {wave: sine 10MHz 0.691V phase -90deg, range: 200mV/div}
cursors: [25ns, 50ns]
measure: [vpp]
```

</details>

Fig. 3 is the 10 MHz screen with the column 11 wire plugged in (calculated; measure with the BNC adapter fitted).
CH1 is proportional to the current, and the CH2 voltage across the capacitance lags the current by a quarter period (25 ns).
The Vpp is 1.45 V on CH1 and 1.38 V on CH2. Unplugging the column 11 wire raises the CH2 amplitude to 0.709 V (Vpp 1.42 V),
and that difference of 18 mV (0.036 Vpp) is the 2.5 pF between the rows. The difference is small, so raise Average to read it.

## Values to check

Calculated values. The capacitance between the rows is assumed to be 2.5 pF, and the AD input capacitance 24 pF per input × 2 = 48 pF
(the capacitance between rows varies with the model and the row spacing, the input capacitance with the unit and the wiring, so check them by measurement).
The capacitance of column 10 follows from the CH1 current I = V<sub>CH1</sub> / Rref and the CH2 voltage:
C = I / (2π (pi) f × V<sub>CH2</sub>) (CH2 lags CH1 by 90°).

| Measure | Column 11 wire unplugged (C<sub>in</sub> only) | Column 11 wire plugged in (C<sub>in</sub> + C<sub>stray</sub>) |
| --- | --- | --- |
| Capacitance of column 10 (assumed) | 48 pF | 50.5 pF |
| X<sub>C</sub> = 1/(2πfC) (10 MHz) | 332 Ω | 315 Ω |
| CH1 (across Rref) | 0.705 V (I ≈ 2.14 mA) | 0.723 V (I ≈ 2.19 mA) |
| CH2 (column 10 to GND) | 0.709 V | 0.691 V |

- **C<sub>stray</sub> = (C plugged in) − (C unplugged) ≈ 2.5 pF.** The C from a single measurement
  is mostly the instrument's input capacitance, and the capacitance between rows appears only in the difference
- The difference on CH2 is small, about 18 mV (2.6 %). Raising the Average count (16–64)
  steadies the reading. Do not move the AD wires between plugging and unplugging (the wire capacitance changes)
- At 1 MHz, CH2 is 0.995 V unplugged and 0.995 V plugged in, almost the same,
  and the difference cannot be read (X<sub>C</sub> is 10 times larger, and the ratio to Rref gets worse)

Laying out the same calculation against frequency shows that the two curves separate only above a few MHz.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/graph/02-row-capacitance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 CH2 is the same at 1 MHz, 18 mV apart at 10 MHz
x: Frequency Hz log 100k..30M
y: CH2 amplitude V 0..1.1
lines:
  Unplugged (48 pF) V: 1/sqrt(1+(2*pi*x*330*48p)^2)
  Plugged (50.5 pF) V: 1/sqrt(1+(2*pi*x*330*50.5p)^2)
notes:
  - mark 1M
  - mark 10M
```

</details>

## Verification with LTspice

`sim/02-row-capacitance.cir` solves Rref 330 Ω and the capacitance of column 10 (input capacitance 48 pF, with C<sub>stray</sub> 2.5 pF plugged in or unplugged) at 10 MHz and 1 MHz (the capacitances are the assumptions in the text).

<details><summary>Results table</summary>

| Item | Value in the text (unplugged / plugged) | LTspice (unplugged / plugged) | Result |
| --- | --- | --- | --- |
| CH1 (10 MHz, across Rref) | 0.705 V / 0.723 V | 0.705 V / 0.723 V | Match |
| CH2 (10 MHz, column 10) | 0.709 V / 0.691 V | 0.709 V / 0.691 V | Match |
| CH2 difference | 18 mV | 18 mV | Match |
| CH2 (1 MHz) | 0.995 V / 0.995 V | 0.995 V / 0.995 V | Match |
| Phase (CH2 − CH1, 10 MHz) | −90° | −90.0° | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section).
