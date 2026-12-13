---
book: analog-discovery
chapter: 6
id: 6-6
title: Electrolytic and ceramic compared
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 9a31c26f790d6e47e3aba490627a7e23bebf9b89
---

# 6-6 Electrolytic and ceramic compared

6-2 measured the ESR of an electrolytic capacitor. At the same 4.7 µF (microfarads), a **ceramic** capacitor has
a much smaller ESR, and its phase comes very close to −90°. With the same circuit and the same Rref, only the
part is swapped, and the two kinds of capacitor are compared in numbers.

## Schematic

The same circuit as 6-2. C<sub>DUT</sub> is swapped from electrolytic to ceramic.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/06-electrolytic-vs-ceramic.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Rref and the DUT (electrolytic swapped for ceramic)
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 33
  Cdut: capacitor 9,3 12,3 4.7u l=$\mathrm{C_{DUT}}$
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

## Wiring diagram

The same wiring as 6-2. Just swap **the electrolytic capacitor (striped side toward GND) for a ceramic one (no
polarity, either way round)**.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/06-electrolytic-vs-ceramic.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 33
  Cdut: capacitor/electrolytic d10(+) d14(-) 4.7uF v=16V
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

For the ceramic capacitor use `capacitor/ceramic` (no polarity; either way round is fine).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, 1 kHz, Amplitude 0.4 V, **Offset 0.5 V** (so that no reverse voltage is applied to the electrolytic capacitor) |
| Scope | CH1 = across Rref, CH2 = across C<sub>DUT</sub>. Range 200 mV/div for both |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |

**Why W1 gets an offset.** With a sine wave without offset, the voltage across C<sub>DUT</sub> swings ±0.26 V around
0 V, and every half cycle the − side of the electrolytic capacitor is higher than the + side (reverse voltage).
With an Offset of 0.5 V, the capacitor is charged to 0.5 V and swings ±0.26 V on top of it
(about 0.24–0.76 V), so the + side stays higher throughout the measurement. No DC flows through Rref
(charging is over in 33 Ω (ohms) × 4.7 µF ≈ 0.16 ms), so CH1 stays centered on 0 V and only CH2 is
lifted by 0.5 V. Amplitude and Phase look only at the AC part, so the values below do not change.
The ceramic capacitor is measured with the same settings (to keep the conditions of the comparison the same).
The instruments are the Wavegen and Scope of the Analog Discovery 3 (as in 6-2; the values are read by hand without the Impedance instrument).

The oscilloscope screen with the ceramic capacitor. The current is larger than with the electrolytic capacitor of 6-2.
The ESR falls from 8 Ω to 0.02 Ω and the \|Z\| of the whole circuit falls from 53.2 Ω to 47.3 Ω, so
I = 0.4 V / 47.3 Ω = 8.46 mA, CH1 is 8.46 mA × 33 Ω = 0.279 V (0.248 V with the electrolytic) and
CH2 is 8.46 mA × 33.86 Ω = 0.286 V (0.262 V with the electrolytic).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/06-electrolytic-vs-ceramic.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 With the ceramic, CH2 lags CH1 by nearly 90°
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.279V, range: 100mV/div}
ch2: {wave: sine 1kHz 0.286V offset 0.5V phase -89.97deg, range: 100mV/div, position: -5div}
measure: [vpp, avg, phase]
```

</details>

The phase in Fig. 3 is −90.0° relative to CH1, 13° deeper than the −76.7° of Fig. 3 of 6-2 (electrolytic).

## Values to check

Calculated values. Xc = 1/(2πfC) (π is pi) = 33.86 Ω (the same for both, at 1 kHz and 4.7 µF). The ESR of the
electrolytic capacitor is the same **rough guide of 8 Ω** as in 6-2, and the ESR of the ceramic capacitor is taken as a **rough guide of 0.02 Ω**
(often not stated in datasheets; assumed as a typical value for a good ceramic capacitor).

| Part | \|Z\| | Phase | ESR (worked back) |
| --- | --- | --- | --- |
| Electrolytic 4.7 µF | 34.8 Ω | −76.7° | 8.0 Ω |
| Ceramic 4.7 µF | 33.9 Ω | **−89.97°** | 0.02 Ω |

Sweeping the frequency with the same model (C + ESR), the difference in ESR shows clearly only in the phase (Fig. 4).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/06-electrolytic-vs-ceramic.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Same |Z|, but electrolytic phase only −76.7° at 1 kHz
x: Frequency Hz log 100..100k
y:
  - Impedance Ω log
  - Phase deg -90..0
lines:
  "Electrolytic |Z| Ω": sqrt(8^2+(1/(2*pi*x*4.7u))^2)
  "Ceramic |Z| Ω": sqrt(0.02^2+(1/(2*pi*x*4.7u))^2)
  Electrolytic phase deg: -deg(atan2(1/(2*pi*x*4.7u), 8))
  Ceramic phase deg: -deg(atan2(1/(2*pi*x*4.7u), 0.02))
notes:
  - mark 1k
```

</details>

As the frequency rises and X<sub>C</sub> approaches the ESR, the phase of the electrolytic capacitor returns toward 0°
and \|Z\| stops falling at 8 Ω. The ceramic capacitor stays at −86.6° even at 100 kHz (ESL is not in the model).

What it shows:

- **The phase of the ceramic capacitor is almost exactly −90°.** Compared with the electrolytic capacitor of 6-2 (−76.7°)
  it is more than 13° closer to ideal — an ESR of only about 1/400 shows
  clearly in the phase difference
- **\|Z\| is almost the same (34.8 Ω vs 33.9 Ω), yet the phase differs a lot.**
  Looking only at the amplitude, you cannot notice the difference in ESR. **Only by looking at the phase as well can you tell
  whether a capacitor is "good"** — that is the point of this exercise
- What it means for use: where the impedance must stay low at high frequencies, as in **power supply decoupling**,
  the ceramic capacitor with its small ESR has the advantage. For **smoothing that needs a large capacitance**,
  the electrolytic capacitor has the advantage in price and volume (this difference matters when power supply ripple
  is treated in Chapter 10)

## Verification with LTspice

Solved with `sim/02-capacitor-c-esr.cir` (the same circuit as 6-2, with the ESR set to 8 Ω and to 0.02 Ω). The ESR is the assumption in the text, **not a measurement**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| \|Z\| and phase of the electrolytic (ESR 8 Ω) (1 kHz) | 34.8 Ω, −76.7° | 34.8 Ω, −76.7° | agrees |
| \|Z\| and phase of the ceramic (ESR 0.02 Ω) (1 kHz) | 33.9 Ω, −89.97° | 33.9 Ω, −90.0° | agrees |
| CH1 and CH2 with the ceramic | 0.279 V, 0.286 V | 0.279 V, 0.287 V | agrees |
| Phase of the ceramic (100 kHz) | −86.6° | −86.6° | agrees |
| Phase of the electrolytic (100 kHz) | returns toward 0° | −2.4° (X<sub>C</sub> of 0.34 Ω is much smaller than the ESR of 8 Ω) | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section). The typical ESR values are assumptions based on the general tendency of parts (a measurement
varies from part to part and with frequency).
