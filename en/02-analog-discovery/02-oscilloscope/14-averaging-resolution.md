---
book: analog-discovery
chapter: 2
id: 2-14
title: Averaging and 14-bit resolution
tier: 100
source: 自作
board: BB
ja: 7ba61f844f882bc4ca344bd21dab18ed621f3a1a
---

# 2-14 Averaging and 14-bit resolution

The ADC of the AD3 Scope is 14 bit. The official specifications also say "16 bit with averaging", and
the reference manual says that the samples are stored as 16 bit, so **the lower the sample rate,
the higher the resolution** (15 bit at half the system clock, 16 bit at a quarter or less).
Here the 9.1 mV signal of 2-4, which looked like little more than a single line, is used
to check what changes **with Sampling Mode set to Average and the Sample Rate lowered**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/14-averaging-resolution.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Measuring the LED current with 1 Ω (as in 2-4)
parts:
  V1: vsource 1,1 1,4 5
  R1: resistor 1,1 3,1 330
  D1: led 3,1 5,1
  Rs: resistor 5,1 5,4 1
  M1: voltmeter 7,1 7,4 l=$\mathrm{CH1}$
  G1: ground 1,4
wires:
  - 5,1 -- 7,1
  - 1,4 -- 5,4 -- 7,4
```

</details>

Exactly the same circuit as 2-4. V+ (5 V) → R1 (330 Ω (ohms)) → LED → Rs (1 Ω) → GND. V+ is the AD3 Supplies, and the current of about 9 mA is within the rough guide for USB-powered Supplies (1 W for the two rails, 200 mA at 5 V). CH1 is
across Rs (≈ 9.1 mV; the value in mV is the value in mA).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/14-averaging-resolution.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 LED current on the breadboard (as in 2-4)
board: half
parts:
  R1: resistor b8 b12 330
  D1: led c12(A) c14(K) red i=9.1mA vf=2.0V
  Rs: resistor e14 e18 1R
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, 1+, 1-, GND]
wires:
  - AD.V+ -- a8 red
  - AD.1+ -- a14 orange
  - a18 -- -t18 black
  - AD.1- -- -t20 black
  - AD.GND -- -t22 black
```

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |
| Scope (CH1) | DC, **narrow the Range to the finest band (≤ 0.5 V/div)**, Sampling Mode Average. Compare while lowering the Sample Rate from 100 MS/s (the default system clock) → 50 MS/s → 25 MS/s or less. Also compare with Normal |

This exercise has no oscilloscope waveform figure. What you look at is a DC level of about 9.1 mV that does not change with time. The difference is in how fine the quantization step is (0.336 mV → about 0.084 mV), which an ideal calculation cannot draw apart, so it is shown by the numbers in the table above.

## Values to check

The expected value on CH1 is **about 9.1 mV (calculated value)**, as in 2-4. The official specifications give an
Absolute Resolution (for the ≤ 0.5 V/div band) of **0.336 mV**: this is the voltage of one step of the 14-bit ADC
(the hardware range of 5.5 V ÷ 2<sup>14</sup> = 0.3357 mV. A footnote of the specifications says
"ideal values based on the hardware design ranges of 5.5 V and 55 V").

With the system clock at the default 100 MHz, the manual's statements and the voltage of one step calculated
from the same 5.5 V range are as follows.

| Sample Rate | Resolution (manual) | Voltage of 1 LSB (calculated) | How many LSB is 9.1 mV |
| --- | --- | --- | --- |
| 100 MS/s (same as the system clock) | 14 bit | 0.336 mV (the specified value) | about 27 LSB (9.1 ÷ 0.336) |
| 50 MS/s (half the clock) | 15 bit | about 0.168 mV (5.5 V ÷ 2<sup>15</sup>) | about 54 LSB |
| 25 MS/s or less (a quarter of the clock or less) | 16 bit | about 0.084 mV (5.5 V ÷ 2<sup>16</sup>) | about 108 LSB |

2<sup>16</sup> / 2<sup>14</sup> = 4, so going from 14 bit to 16 bit makes one step **1/4** as large,
and this is what the specifications' "16 bit with averaging" means.

| Item | Value | Calculation |
| --- | --- | --- |
| 1 LSB at 14 bit | 0.336 mV | specification (0.3357 mV) |
| 1 LSB at 16 bit | about 0.084 mV | 0.336 mV ÷ 4 |
| How the line looks | **should** be thinner with Average and a low sample rate than with Normal | because the quantization step becomes 1/4. The real thickness also depends on noise, and **the size of the change is not verified** |

Averaging works best on **DC and slowly changing signals** (the output of the LM35 in 1-9 is one
example). Averaging a fast-changing waveform smooths out the change itself, so
choose where to use it.

## Verification with LTspice (not applicable)

Checked by arithmetic on the quantization. 5.5 V / 2<sup>14</sup> = 0.336 mV, 0.168 mV at 15 bit, 0.084 mV at 16 bit, and 9.1 mV is 27 times 0.336 mV (54 times at 15 bit, 108 times at 16 bit). These agree with the tables in the text.

## Sources

Original work. The resolution (14 bit, 16 bit with averaging, Absolute Resolution 0.336 mV, range 5.5 V) is from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(Vertical System under Analog Input), and the relation of 15 bit and 16 bit to the sample rate and the default system clock of
100 MHz are from the
[Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the Oscilloscope section and the Adjustable System Clock Frequency section).
