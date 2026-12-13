---
book: analog-discovery
chapter: 4
id: 4-8
title: Spectrum of an FM Wave
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 12050c525719629bf8ed7fdec5195b72ac4ec2b2
---

# 4-8 Spectrum of an FM Wave

The FM wave seen in 3-3 as a change of instantaneous frequency is viewed with Spectrum. Unlike AM, the spectrum of FM
has **many** sidebands lined up on both sides, and their height is set by **the Bessel functions J<sub>n</sub>(β (beta))**
(β = modulation index). Compare it side by side with AM (4-7), which had only two sidebands.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/08-fm-spectrum.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback (W1 straight to 1+)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

W1 puts out the same FM wave as 3-3, and CH1 reads it.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/08-fm-spectrum.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 straight to 1+, as in 0-3)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow [h10, v106]
  - AD.1+ -- b5 orange [h-20, v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ go into the same column 5, and GND and 1− go together on the top − rail. There are no parts and no power supply is used.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | Carrier: Sine **100 kHz**, Amplitude 1 V. FM: Modulation Sine **1 kHz**, Deviation **2 kHz** (the same as 3-3, β = Δf/f<sub>m</sub> (Δ is delta) = 2) |
| Spectrum | Source: Channel 1. **Start 90 kHz, Stop 110 kHz**. Sample rate 250 kHz, 32768 FFT points. Window: **Flat-top**. Unit: dBm |

The screen looks like this (drawn up to the ±4th order). The ±1st and ±2nd sidebands are higher than the carrier.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/08-fm-spectrum.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 β of 2, ±1st and ±2nd sidebands above the carrier
device: ad3
sweep: 90kHz-110kHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 100kHz 0.2239V
  - sine 99kHz 0.5767V
  - sine 101kHz 0.5767V
  - sine 98kHz 0.3528V
  - sine 102kHz 0.3528V
  - sine 97kHz 0.1289V
  - sine 103kHz 0.1289V
  - sine 96kHz 0.034V
  - sine 104kHz 0.034V
markers: [100kHz, 101kHz, 102kHz, 103kHz]
```

</details>

Seen on the time axis, the same FM wave is Fig. 4. At the crest of the modulation (f<sub>c</sub> + Δf = 102 kHz) one period
shrinks to 1 / 102 kHz = 9.804 µs (microseconds) (the change of instantaneous frequency seen in 3-3). The amplitude stays at 1 V;
only the period changes. This wobble of frequency is what becomes the many sidebands of Fig. 3.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/08-fm-spectrum.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 FM, constant amplitude, period 9.804 µs at the crest
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: = 1V * sin(2 * pi * 100kHz * t + 2 * sin(2 * pi * 1kHz * t)), range: 500mV/div}
cursors: [0, 9.804us]
measure: [vpp]
```

</details>

## Values to check

Calculated values. Expanding v(t) = A<sub>c</sub> cos(2π (π is pi) f<sub>c</sub>t + β sin(2π f<sub>m</sub>t)) gives
the amplitude of the nth sideband (f<sub>c</sub> + n f<sub>m</sub>) as A<sub>c</sub>×|J<sub>n</sub>(β)|.
The values of J<sub>n</sub>(2) for A<sub>c</sub> = 1 V and β = 2 (Bessel functions, found from a table):

| n (order) | Frequency | J<sub>n</sub>(2) | Amplitude (0-peak) | dBm | Difference from the carrier |
| --- | --- | --- | --- | --- | --- |
| 0 (carrier) | 100 kHz | 0.2239 | 0.2239 V | −3.00 dBm | 0 dB (reference) |
| ±1 | 99 / 101 kHz | 0.5767 | 0.5767 V | +5.22 dBm | +8.22 dB |
| ±2 | 98 / 102 kHz | 0.3528 | 0.3528 V | +0.95 dBm | +3.95 dB |
| ±3 | 97 / 103 kHz | 0.1289 | 0.1289 V | −7.79 dBm | −4.79 dB |
| ±4 | 96 / 104 kHz | 0.0340 | 0.0340 V | −19.37 dBm | −16.4 dB |
| ±5 and up | 95 kHz and below, 105 kHz and above | 0.0070 or less | almost buried in the noise floor | — | — |

What it shows:

- **AM (4-7) had only two sidebands, but FM in theory has any number of them.**
  At β = 2, up to about the ±4th order is the practically visible range, and beyond that they get small quickly
- **The carrier (n = 0) is not always the highest.** At β = 2 the ±1st order (0.577) is larger than
  the carrier (0.224) — the AM intuition that "the carrier is the highest" does not
  hold for FM
- A practical rule of thumb is **Carson's bandwidth B ≈ 2(β + 1)f<sub>m</sub> = 6 kHz**
  (an empirical rule that n = 0 to about 3 covers most of the total energy).
  The Start and Stop used here (90–110 kHz) are set wider than this, so no significant
  sideband is missed
- J<sub>n</sub>(β) is a function that gets smaller while oscillating in n, so it does not always decrease
  monotonically as the order goes up (0.129 at the 3rd order → 0.034 at the 4th does decrease, but
  with a larger β some n reverse) — you need to check with a table

## Verification with LTspice (not applicable)

The FM sidebands were checked with Bessel functions (Python, scipy). J<sub>0</sub>(2), J<sub>1</sub>, J<sub>2</sub>, J<sub>3</sub>, J<sub>4</sub>, J<sub>5</sub> = 0.2239, 0.5767, 0.3528, 0.1289, 0.0340, 0.0070. In dBm into 50 Ω (ohms): −3.00, +5.22, +0.95, −7.79, −19.37 dBm. Carson's bandwidth 2 (β + 1) f<sub>m</sub> = 6 kHz. This agrees with the table in the text.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen and Spectrum sections). The expansion of FM and the Bessel functions J<sub>n</sub>(β) are standard results found in
communications engineering textbooks (Bessel functions of the first kind).
