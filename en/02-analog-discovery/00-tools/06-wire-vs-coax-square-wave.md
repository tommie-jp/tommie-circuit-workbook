---
book: analog-discovery
chapter: 0
id: 0-6
title: The same 5 MHz square wave on the supplied wires and on coax
tier: 100
source: 自作 (帯域の数値は Digilent の Analog Discovery 3 の公式仕様)
board: BB
ja: 40c4462888d5220d94616051bda1f5baec83582c
---

# 0-6 The same 5 MHz square wave on the supplied wires and on coax

The bandwidth difference checked in 0-5 is seen here in the **shape** of a real waveform. The same point on the same breadboard
is measured first with the supplied wires and then (if you have one) with the BNC adapter and a coaxial cable,
and the rounding of the corners of a 5 MHz square wave is compared. This also prepares for Chapter 8,
"The limits of the breadboard."

This exercise sees the bandwidth difference in the shape of the waveform, so it uses a 5 MHz square wave, above 3 MHz (preparing for Chapter 8, "The limits of the breadboard").

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/circuit/06-wire-vs-coax-square-wave.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A square wave into a load resistor
parts:
  W1: square 1,1 1,3 1
  R1: resistor 3,1 3,3 1k
  M1: voltmeter 5,1 5,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

Connect a load R1 (1 kΩ (kilohms)) to W1 (a square wave of 5 MHz, amplitude 1 V, offset 0 V), and read
across it with CH1. The output impedance of Wavegen is nearly 0 Ω (the AD3 specification;
the output jumper of the BNC adapter is also left on the 0 Ω side. On the 50 Ω side the divider with 1 kΩ lowers the amplitude by
about 5 % (1k ÷ 1.05k ≈ 0.95)), so R1 is a resistor only for defining the load (the same role as in 1-2).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/breadboard/06-wire-vs-coax-square-wave.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring a square wave on the breadboard
board: half
parts:
  R1: resistor c5 c10 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 1-, GND]
wires:
  - AD.W1 -- b5 yellow
  - AD.GND -- b10 black
  - AD.1+ -- a5 orange
  - AD.1- -- a10 black
```

</details>

The figure connects with the supplied wires (the thin `yellow` / `black` leads). When measuring with the BNC adapter,
just clip the grabbers of the coaxial probe onto the same points in columns 5 and 10;
the figure itself does not change (the BNC adapter does not change the meaning of the pins, so it is not drawn separately; see 0-5).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Square, 5 MHz, amplitude 1 V, offset 0 V |
| Scope (CH1) | DC, Range about ±1.5 V, Time/div 20–50 ns, Auto trigger |

The next two screens are rough guides drawn by treating the whole path as a first-order low-pass filter, with the same V/div and Time/div.
The generator and the oscilloscope act in series, so the time constant was matched to the rise times of the two
(t<sub>r</sub> = 0.35 / BW) combined as the square root of the sum of squares (the same calculation as 2-10).
For the wires that is √(38.9² + 38.9²) ≈ 55 ns (τ (tau) = 55 ÷ 2.2 = 25 ns),
for coax √(29.2² + 11.7²) ≈ 31 ns (τ ≈ 14.3 ns). Half a period of 5 MHz is 100 ns, and with the time constant of the wires (25 ns) the amplitude only rises
to 1.93 V, so Fig. 3 reads about 51 ns, a little shorter than 55 ns. On the hardware the corners break up in more complex ways.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/scope/06-wire-vs-coax-square-wave-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Wires — round corners, rise about 51 ns
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: square 5MHz 1V | rc 25ns, range: 500mV/div}
measure: [vpp, rise]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/scope/06-wire-vs-coax-square-wave-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 BNC adapter + coax — rise about 31 ns, sharper
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: square 5MHz 1V | rc 14.3ns, range: 500mV/div}
measure: [vpp, rise]
```

</details>

## Values to check

The harmonics of a 5 MHz square wave continue at 15 MHz (3rd), 25 MHz (5th) and so on. Sharp corners need
a bandwidth that passes these harmonics almost unchanged.

| Path | −3 dB bandwidth (generator / oscilloscope) | Combined rise time (effective bandwidth = 0.35 ÷ t<sub>r</sub>) | How 5 MHz looks (rough guide) |
| --- | --- | --- | --- |
| BNC adapter + coax (the standard in this textbook) | 12 MHz / 30 MHz+ | about 31 ns (about 11 MHz; the generator side is the bottleneck of the whole, see 0-5) | the fundamental passes almost unchanged, and the 3rd harmonic (15 MHz) is attenuated a little but remains more than the 5th. The corners are clearly sharper than with the wires |
| Supplied wires (straight from the header) | 9 MHz / 9 MHz | about 55 ns (about 6 MHz) | the 5 MHz fundamental itself is close to the attenuation region, and the 3rd harmonic (15 MHz) and above are almost removed. The corners are quite round and the waveform is close to a trapezoid |

On either path the harmonics from the 3rd up are not fully present, so **it does not become an ideal square
wave with right-angled corners**. Even so, comparing the two clearly shows that the corners are less rounded on coax.
Without a BNC adapter, estimate the rounding for this comparison from the numbers in the table of 0-5
(the frequencies of −3 dB / −0.5 dB / −0.1 dB).

The source (bandwidth) is the same AD3 specification as 0-5. The rise times of Fig. 3 and Fig. 4 are calculated, not measured.

## Verification with LTspice

`sim/06-wire-vs-coax-square-wave.cir` passes a ±1 V, 5 MHz square wave through a first-order low-pass filter and reads the rise time (10→90 %) after it reaches steady state.
The third row is a model that stacks a 9 MHz first-order low-pass in two stages, the generator and the Scope (supplied wires) (an assumption, not a measurement).

<details><summary>Results table</summary>

| Path | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Supplied wires (first order, τ = 25 ns) | about 51 ns (amplitude up to 1.93 V) | 51.2 ns, amplitude ±0.964 V (= 1.93 Vpp) | agrees |
| Coax (first order, τ = 14.3 ns) | about 31 ns | 31.3 ns, amplitude ±0.998 V | agrees |
| 9 MHz × two stages (combined, supplied wires) | about 55 ns (55 ns by the square root of the sum of squares) | 55.2 ns, amplitude ±0.954 V | agrees |

</details>

In the 100 ns half period the path of the supplied wires does not rise all the way (it ends at 0.964 V), and 10→90 % is measured against the swing, so it comes out at 51 ns, a little shorter than 2.2 times τ (55 ns), as the text explains.

## Sources

Original work. The bandwidth figures are from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Bandwidth item).
