---
book: analog-discovery
chapter: 6
id: 6-11
title: fs / fp of a crystal (10 MHz or less)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: d4aa1a282656af4e07d7db6cfb20c1ce06bd33f3
---

# 6-11 fs / fp of a crystal (10 MHz or less)

Electrically, a crystal resonator behaves as a part with **a series L, C and R (the mechanical vibration of the crystal) and the electrode capacitance C<sub>0</sub> in parallel**.
At **fs (series resonance)**, where the series branch resonates, \|Z\| falls to R<sub>m</sub>; just above it, at **fp (parallel resonance)**, it resonates in parallel with
C<sub>0</sub> and \|Z\| shoots up. This exercise sweeps the 4 MHz crystal that oscillated in 3-5 of the circuits book with the same reference-resistor circuit as 6-1 to 6-4,
and reads both fs and fp.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/11-crystal-fs-fp.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reference resistor and a 4 MHz crystal
parts:
  AD:
    type: device
    at: 1,1
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
    turn: mirror
  Rref: resistor 3,3 6,3 1k
  X1: crystal 9,3 12,3 4M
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

- X1 is a 4 MHz crystal resonator (HC-49/U, the same one as in 3-5 of the circuits book)
- Rref (the reference resistor) is 1 kΩ (kilohm). \|Z\| moves over five orders of magnitude, from 40 Ω at fs to several MΩ at fp, so whatever value
  it is matched to, somewhere the reading is hard. Here it is matched to most of the sweep (a few kΩ to a dozen or so kΩ)
- Not drawn in Fig. 1: the **equivalent circuit** of the crystal is L<sub>m</sub>, C<sub>m</sub> and R<sub>m</sub> in series with C<sub>0</sub> in parallel (values in "Values to check" below)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/11-crystal-fs-fp.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (same layout as 6-2)
board: half
parts:
  Rref: resistor c5 c10 1k
  X1: crystal/hc49 d10 d12 4MHz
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
  - AD.2- -- b12 gray
  - a12 -- -t12 black
  - AD.GND -- -t17 black
```

</details>

- The wiring is the same as 6-2; column 10 is the midpoint of Rref and the crystal. A crystal has no polarity
- **Why measuring on a breadboard is acceptable.** 4 MHz is a little beyond the range of the breadboard (3 MHz). However, fs is set only by the
  series branch inside the crystal, and the stray capacitance of the breadboard (1–2 pF between columns 10 and 12, a rough guide) only adds to C<sub>0</sub>, so
  **fs does not move and only fp falls**. Read fp as a rough guide that includes the stray capacitance ("Values to check" below)

## Instrument settings

The instruments are the Impedance tool of the Analog Discovery 3 (the sweep) and Scope to look at one point. The width of the crystal resonance is only about 60 Hz, so
**find the location with a wide sweep and read with a narrow one**.

| Instrument | Setting |
| --- | --- |
| Impedance (1st pass) | Start 3.99 MHz, Stop 4.02 MHz, 1001 points (30 Hz steps), Amplitude 1 V, Reference: resistor 1 kΩ |
| Impedance (2nd pass) | Two sweeps, 1 kHz around fs (1 Hz steps) and 1 kHz around fp. Both 1001 points |
| Scope | Stop at fs and look. CH1 = across Rref, CH2 = across the crystal |

In the first sweep, 30 Hz steps are half the width of the resonance (60 Hz), so the sweep misses the bottom of the dip and it comes out shallow. Once the location is known, close in with the second pass.
**Keep the power into the crystal small.** At a W1 amplitude of 1 V it is 37 µW (microwatts; = (1 V / 1040 Ω)² × 40 Ω) at fs,
well below the drive level limit of an HC-49/U (often 100–500 µW; check the datasheet).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/11-crystal-fs-fp.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At fs the crystal is 40 Ω, CH2 in phase at 1/25
time: 200ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 4MHz 0.962V, range: 500mV/div, position: 2div}
ch2: {wave: sine 4MHz 38.5mV phase -0.2deg, range: 20mV/div, position: -2div}
measure: [vpp, phase]
```

</details>

The amplitudes of CH1 and CH2 differ by a factor of 25, so the scales are split, 500 mV/div and 20 mV/div. As they are, the two traces would overlap, so CH1 is shifted up 2 divisions and CH2 down 2 divisions. 4 kHz above fs (4.004 MHz),
CH2 rises to 0.99 V and the phase changes to +89° (the inductor side).

## Parts

| Part | Value, type | Note |
| --- | --- | --- |
| Rref | 1 kΩ, 1/4 W | |
| X1 | Crystal resonator 4 MHz, HC-49/U | The same as 3-5 of the circuits book. The specified load capacitance does not affect the readings of fs and fp |

## Values to check

Calculated values. The values of the equivalent circuit are **assumptions** (a rough guide for a 4 MHz HC-49/U): R<sub>m</sub> = 40 Ω, C<sub>m</sub> = 15 fF (femtofarads),
C<sub>0</sub> = 4 pF, L<sub>m</sub> = 1 / ((2π (pi) × 4 MHz)² × C<sub>m</sub>) = 0.1055 H.

| Quantity | Value | Equation |
| --- | --- | --- |
| fs | 4.000 000 MHz, \|Z\| = 40 Ω, phase −0.2° | 1 / (2π√(L<sub>m</sub>C<sub>m</sub>)) |
| fp | 4.007 49 MHz, \|Z\| = 2.46 MΩ (top of the peak; 2.40 MΩ at the 4.0075 MHz mark of Fig. 4) | fs × √(1 + C<sub>m</sub> / C<sub>0</sub>) |
| fp − fs | 7.49 kHz | ≈ fs × C<sub>m</sub> / (2C<sub>0</sub>) |
| Q | 66,000 (width of the resonance fs / Q = 60 Hz) | 2πfs L<sub>m</sub> / R<sub>m</sub> |
| 10 kHz below fs (3.990 MHz) | \|Z\| = 5.7 kΩ, −89.9° | The capacitance of C<sub>0</sub> and C<sub>m</sub> in series |
| Between fs and fp (4.004 MHz) | \|Z\| = 11.4 kΩ, +89.1° | **An inductor only here** (a crystal oscillates in this interval) |
| With 2 pF of stray capacitance added | fp = 4.005 00 MHz (2.5 kHz lower), fs does not move | Calculated with C<sub>0</sub> = 6 pF |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/11-crystal-fs-fp.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Dip at fs, peak at fp, phase +90° only between
x: Frequency kHz 3995..4012
y:
  - Impedance Ω log
  - Phase deg -100..100
lines:
  "Crystal 4 MHz Ω": sqrt(1600+(0.6631455962k*x-10610329.539k/x)^2)/sqrt((267.66667-16.666667µ*x^2)^2+(1.0053096µ*x)^2)
  "Crystal 4 MHz phase deg": deg(atan2(0.6631455962k*x-10610329.539k/x, 40))-deg(atan2(1.0053096µ*x, 267.66667-16.666667µ*x^2))
notes:
  - mark 4000
  - mark 4004
  - mark 4007.5
  - level 0deg
```

</details>

Fig. 4 is drawn from the equation, and its point spacing is coarser than the width of the resonance, so the dip at fs and the top of the peak at fp are drawn shallow on the line (the values are as in the table).

What it shows:

- **fs is set only by the series branch; fp moves with C<sub>0</sub> (and the wiring capacitance).** The marked frequency of a crystal means different things depending on
  whether it is used at series resonance or at parallel resonance with a specified load capacitance. The Pierce oscillator of 3-5 of the circuits book oscillates between fs and fp (the inductor interval),
  and C1 and C2 (the load capacitance) pull the frequency slightly
- The 60 Hz width of the resonance is 1/66,000 of 4 MHz, orders of magnitude different from an LC tuned circuit (Q around 100). This is why crystals are used to set frequencies
- The frequency of the AD3 Wavegen can be set more finely than 1 Hz (a rough guide), so the second sweep can close in to the bottom of the dip

## Verification with LTspice

`sim/11-crystal-fs-fp.cir` runs an AC analysis of Fig. 1 (Rref 1 kΩ, the crystal as L<sub>m</sub> 0.1055 H, C<sub>m</sub> 15 fF and R<sub>m</sub> 40 Ω in series with C<sub>0</sub> 4 pF in parallel,
W1 amplitude 1 V) from 3.99 to 4.02 MHz in 0.1 Hz steps. The values of the equivalent circuit are the assumptions in the text, **not measurements**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| fs and \|Z\| | 4.000 000 MHz, 40 Ω | 3.999 9998 MHz, 40.00 Ω | agrees |
| fp and \|Z\| | 4.007 49 MHz, 2.46 MΩ | 4.007 493 MHz (where the phase of CH2 crosses 0°), 2.464 MΩ | agrees |
| CH1 and CH2 (fs) | 0.962 V, 38.5 mV | 0.9615 V, 38.46 mV | agrees |
| \|Z\| (3.990 MHz, 4.004 MHz) | 5.7 kΩ, 11.4 kΩ | 5.695 kΩ, 11.37 kΩ | agrees |
| fp (C<sub>0</sub> = 6 pF) | 4.005 00 MHz | 4.004 998 MHz (the peak falls to 1.10 MΩ) | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section).
See also: [Crystal oscillator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E6%B0%B4%E6%99%B6%E6%8C%AF%E5%8B%95%E5%AD%90)
