---
book: analog-discovery
chapter: 8
id: 8-5
title: Crosstalk, what leaks into the next row
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 58d81fe998cebc0ff83cadc28a16677bac5e3a4e
---

# 8-5 Crosstalk, what leaks into the next row

The stray capacitance between rows measured in 8-2 (about 2.5 pF) also acts as **leakage into the next row
when one row carries a signal**. Here, next to a driven row (the aggressor),
place a row connected to nothing (the victim), connect only the scope input (1 MΩ ∥ 24 pF) to it,
and measure how much leaks. The aggressor is driven directly by the W1 output (almost 0 Ω),
so the size of the leakage is set **only by the load impedance on the victim side**.

This chapter measures the basis of the rough guide for the breadboard (3 MHz or below), so this exercise drives 10 MHz, past 3 MHz, on purpose.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/05-crosstalk.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Aggressor and victim, stray C and terminator
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 1-, 2-, 2+, W1, 1+]
  Cstray: capacitor 3,3 9,3 2.5p l=$\mathrm{C_{stray}}$
  Rterm: resistor 9,3 12,3 100
  G1: ground 12,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.2+ -| 9,3
  - AD.1- -| 12,3
  - AD.2- -| 12,3
  - AD.GND -| 12,3
```

</details>

- W1 drives the aggressor (`3,3`) directly, and 1+ checks its amplitude
- The victim (`9,3`) is connected only through Cstray. Rterm (100 Ω) is the **countermeasure** resistor that
  lightly ties the victim to GND. First measure without it (the victim
  completely floating), then plug it in and measure again
- C<sub>stray</sub>, as in 8-2, is not a part but the stray capacitance that arises because the rows are close

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/05-crosstalk.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  Rterm: resistor c6 c11 100
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.W1 -- b5 yellow [h-10]
  - AD.GND -- -t3 black
  - AD.1+ -- a5 orange
  - AD.1- -- -t8 black
  - AD.2+ -- b6 purple [h10]
  - AD.2- -- -t13 black
  - a11 -- -t11 black
```

</details>

- Column 5 (aggressor) and column 6 (victim) are neighboring columns, as in 8-2 (columns 10 and 11)
  (both on the a–e side). Rterm goes from column 6 to the GND rail (through column 11). **The case without it is tested too, so measure once before plugging it in, then
  add it**

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, amplitude 1 V. First 1 kHz, then 10 MHz |
| Scope | CH1 = aggressor (column 5), CH2 = victim (column 6). Measure Amplitude on both |
| Measure | Work out the CH2 / CH1 ratio with a calculator (there is no dB display, so calculate by hand) |

10 MHz is above the bandwidth of the AD3 2×15 header used directly (9 MHz at −3 dB, 5-8), so this exercise
measures **with the BNC adapter fitted** (Scope 30+ MHz, Wavegen 12 MHz at −3 dB). The reading is a ratio to CH1,
so as long as the two channels have the same bandwidth, the effect of the bandwidth is small (rough guide).
The instruments are the Wavegen (W1) and Scope (with the BNC adapter) of the Analog Discovery 3.

The 10 MHz scope screens are Fig. 3 (victim left floating) and Fig. 4 (Rterm 100 Ω added).
CH1 is 500 mV/div in both, but **the CH2 scales differ** (the leakage is too small to read on the same scale).
CH2 in Fig. 3 has an amplitude of 1 V × 9.43 % = 94.3 mV (almost in phase with CH1);
CH2 in Fig. 4 is 1 V × 1.55 % = 15.5 mV and, because of the 100 Ω resistor on the victim side, leads CH1 by 80.5°.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/05-crosstalk-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 10 MHz, victim floating (CH2 50 mV/div)
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 1V, range: 500mV/div}
ch2: {wave: sine 10MHz 94.3mV, range: 50mV/div}
measure: [vpp, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/05-crosstalk-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 With Rterm 100 Ω, CH2 is 15.5 mV (10 mV/div)
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 1V, range: 500mV/div}
ch2: {wave: sine 10MHz 15.5mV phase 80.5deg, range: 10mV/div}
measure: [vpp, phase]
```

</details>

The readings are CH1 2.00 V and CH2 189 mV (twice the amplitude) in Fig. 3, and CH2 31 mV with a phase of 80.5° in Fig. 4.

## Values to check

Calculated values. C<sub>stray</sub> = 2.5 pF (8-2), scope input 1 MΩ ∥ 24 pF (instrument specification).
The result changes a lot depending on whether the victim's load is Rterm or only the scope input (floating).

| Condition | Frequency | Leakage (CH2/CH1) | What it shows |
| --- | --- | --- | --- |
| Victim left floating (no Rterm) | 1 kHz | −36.2 dB (1.5%) | At low frequencies Xc is large and the leakage is small |
| Victim left floating (no Rterm) | 10 MHz | **−20.5 dB (9.4%)** | The higher the frequency, the lower Xc and the more leakage |
| Rterm (100 Ω) added | 10 MHz | −36.2 dB (1.5%) | **Just lightly terminating the victim cuts the leakage to 1/6** |

With the victim left floating, at 10 MHz **about a tenth** of the aggressor's amplitude appears as leakage.
This is the capacitive divider formed by the scope input (1 MΩ ∥ 24 pF) and C<sub>stray</sub> (2.5 pF), and
**at high enough frequencies it settles to a fixed ratio (C<sub>stray</sub> / (C<sub>stray</sub> + 24 pF) ≒ 9.4%)**,
because the divider ratio is then set only by the ratio of the capacitances. Adding Rterm lowers the impedance of the victim
and greatly reduces the leakage. **Do not leave unused rows floating**: that is the practical lesson here
(an idea that also applies to where to place decoupling in 8-9).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/graph/05-crosstalk.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 Floating leak −20.5 dB max, 100 Ω gives −36 dB
x: Frequency Hz log 100..100M
y: Leakage dB -80..0
lines:
  Floating dB: 20*log10(2*pi*x*2.5p*1M/sqrt(1+(2*pi*x*26.5p*1M)^2))
  Rterm 100 Ω dB: 20*log10(2*pi*x*2.5p*99.99/sqrt(1+(2*pi*x*26.5p*99.99)^2))
notes:
  - mark 1k
  - mark 10M
  - level -20.5dB
```

</details>

What it shows:

- The leakage into the floating victim reaches −20.5 dB (the capacitance ratio) at around 20 kHz,
  and above that it does not depend on frequency
- Terminated with 100 Ω, the leakage is small, −56 dB at 1 MHz, and rises by 20 dB for every tenfold increase in frequency

## Verification with LTspice

`sim/05-crosstalk.cir` runs an AC analysis of the leakage from the aggressor (0 Ω) → C<sub>stray</sub> 2.5 pF → victim (scope input 1 MΩ ∥ 24 pF, without R<sub>term</sub> / with 100 Ω).

<details><summary>Results table</summary>

| Condition | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Floating, 1 kHz | −36.2 dB (1.5 %) | −36.20 dB | Match |
| Floating, 10 MHz | −20.5 dB (9.4 %), almost in phase | −20.51 dB, +0.03° | Match |
| R<sub>term</sub> 100 Ω, 1 MHz | −56 dB | −56.08 dB | Match |
| R<sub>term</sub> 100 Ω, 10 MHz | −36.2 dB (1.55 %), +80.5° | −36.20 dB, +80.5° | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).
