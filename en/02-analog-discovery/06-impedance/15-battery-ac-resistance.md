---
book: analog-discovery
chapter: 6
id: 6-15
title: Internal resistance of a battery (AC)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: —
ja: 34007862471739d9bcce1d8e0227bf6b8c2aa36c
---

# 6-15 Internal resistance of a battery (AC)

Voltage alone is not enough to tell how much charge a battery has left. A well-used battery may still show a high no-load voltage, but
its **internal resistance** has grown, and the voltage drops when current is drawn. The "1 kHz AC internal resistance" used by battery testers
passes a small AC current through the battery and reads the internal resistance from the ratio to the AC voltage that appears across it. Its advantage is that it measures without discharging the battery.
This exercise applies the method of 6-1, a reference resistor for the current and a differential CH2 across the battery, to **a DUT that has a DC voltage**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/15-battery-ac-resistance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Rref, DC-blocking C, battery (W1 offset matches it)
parts:
  AD:
    type: device
    at: 1,1
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
    turn: mirror
  Rref: resistor 3,3 6,3 150
  Cb: ecap 10,3 8,3 470u
  B1: battery 12,3 15,3 3V
  G1: ground 17,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 6,3
  - 6,3 -- 8,3
  - 10,3 -- 12,3
  - AD.2+ -| 12,3
  - AD.2- -| 15,3
  - 15,3 -- 17,3
  - AD.GND -| 17,3
```

</details>

- B1 is the battery to measure. The figure shows a CR2032 lithium coin cell (3 V). An alkaline AA battery (1.5 V) is measured with the same circuit
- Rref (the reference resistor) is 150 Ω (ohms). At a W1 amplitude of 1 V the AC current is 6.7 mA or less, within the rough guide for what Wavegen can drive (10 mA)
- Cb (470 µF (microfarads), electrolytic) **blocks DC**. It keeps the DC of the battery from flowing through Rref into W1.
  The reactance of Cb at 1 kHz is 0.34 Ω, negligible against the 150 Ω of Rref
- **Set the Offset of W1 0.1 V below the battery voltage** (2.9 V for a CR2032, 1.4 V for an AA battery). The DC across Cb is then only 0.1 V,
  with the battery side (+) higher. The current that charges Cb at the moment of connection is also only 0.1 V / 150 Ω = 0.7 mA
- This exercise has no wiring diagram — the leads of the battery holder, Cb and Rref are just connected in series with alligator clips, without a board
  (only two parts would go on a board, and there are only three nodes)

## Instrument settings

The instruments are the Impedance tool of the Analog Discovery 3 (the sweep) and Scope (one point at 1 kHz). The AD2 can measure with the same settings.

| Instrument | Setting |
| --- | --- |
| Impedance | Start 10 Hz, Stop 10 kHz, 61 points (logarithmic), Amplitude 1 V, **Offset = battery voltage − 0.1 V**, Reference: resistor 150 Ω, plenty of averaging |
| Scope | Look at 1 kHz. CH1 = across Rref, CH2 = across the battery (differential). CH2 has the battery DC subtracted with Offset to center it |

Impedance computes \|Z\| from the ratio of the AC components of CH1 and CH2, so the DC of the battery (3 V) does not enter the answer (a rough guide).

**The AA battery gives a very small signal.** Even with 6.7 mA through an internal resistance of 0.12 Ω, the voltage across it swings only 0.8 mV.
That is close to the resolution of one step of the 14-bit AD3 Scope, so average 100 times or more when reading (a rough guide). A CR2032 gives 89 mV and is easy to read.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/15-battery-ac-resistance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 CR2032 at 1 kHz, CH2 88.8 mV, lags CH1 by 28°
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.921V, range: 500mV/div}
ch2: {wave: sine 1kHz 88.8mV offset 3V phase -28.4deg, range: 50mV/div, position: -60div}
measure: [vpp, avg, phase]
```

</details>

The Avg of 3.00 V on CH2 is the DC of the battery. Only CH2 is magnified to 50 mV/div, with the DC part subtracted to center it.

## Parts

| Part | Value, type | Note |
| --- | --- | --- |
| Rref | 150 Ω, 1/4 W | |
| Cb | 470 µF, 16 V, aluminum electrolytic | + toward the battery. Only 0.1 V of DC is applied |
| B1 | CR2032 (3 V) and alkaline AA (1.5 V) | Compare a new one with a used one. Put it in a battery holder and connect the leads with alligator clips |
| Power supply | The battery itself (3 V / 1.5 V) | The thing measured is a battery, so the 5 V supply is not used |

## Values to check

Calculated values. **The equivalent circuit of the battery is an assumption**: a series resistance R<sub>0</sub> (electrolyte and electrodes) in series with the reaction resistance R<sub>ct</sub> in parallel with the electric double-layer capacitance C<sub>dl</sub>.
A new CR2032 is taken as R<sub>0</sub> = 10 Ω, R<sub>ct</sub> = 20 Ω, C<sub>dl</sub> = 20 µF, and a new AA battery as R<sub>0</sub> = 0.12 Ω, R<sub>ct</sub> = 0.1 Ω, C<sub>dl</sub> = 0.5 F.

| Battery | Frequency | \|Z\| | Phase | CH2 (amplitude) | What it shows |
| --- | --- | --- | --- | --- | --- |
| CR2032 | 10 Hz | 30.0 Ω | −1.0° | 164 mV | R<sub>0</sub> + R<sub>ct</sub> (almost the DC internal resistance) |
| CR2032 | **1 kHz** | **14.5 Ω** | −28.4° | 88.8 mV | The tester's value. C<sub>dl</sub> shorts out about half of R<sub>ct</sub> |
| CR2032 | 10 kHz | 10.1 Ω | −4.5° | 62.9 mV | Only R<sub>0</sub> is left |
| AA | 1 kHz | 0.12 Ω | −0.2° | 0.80 mV | At 1 kHz only R<sub>0</sub> |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/15-battery-ac-resistance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 CR2032 |Z| falls 30 Ω (10 Hz) to 10 Ω (10 kHz)
x: Frequency Hz log 10..10k
y: Impedance Ω log 0.05..50
lines:
  "CR2032 Ω": sqrt((10+20/(1+(0.0025133*x)^2))^2+(20*0.0025133*x/(1+(0.0025133*x)^2))^2)
  "AA alkaline Ω": sqrt((0.12+0.1/(1+(0.31416*x)^2))^2+(0.1*0.31416*x/(1+(0.31416*x)^2))^2)
notes:
  - mark 10
  - mark 1k
  - mark 10k
```

</details>

What it shows:

- **The "internal resistance" has a different value at each frequency.** The 1 kHz value is a tester convention and is not the same as
  the voltage drop when a large DC current is drawn (closer to R<sub>0</sub> + R<sub>ct</sub>). Compare values at the same frequency
- The more a battery is used, the more R<sub>0</sub> and R<sub>ct</sub> grow. Measure a new and a used CR2032 with the same settings and see whether the \|Z\| at 1 kHz has grown
- A coin cell has a large internal resistance, and drawing a few tens of mA makes its voltage drop a lot. Circuits with large momentary currents, such as radio modules,
  put a large capacitor across the battery to take over the current peaks

## Verification with LTspice

`sim/15-battery-ac-resistance.cir` runs an AC analysis of Fig. 1 (Rref 150 Ω, Cb 470 µF, the battery as the equivalent circuit of R<sub>0</sub> in series with R<sub>ct</sub> and C<sub>dl</sub> in parallel,
W1 amplitude 1 V) from 10 Hz to 10 kHz. The DC of the battery and the offset of W1 cancel, so they are not included in the AC analysis.
The values of the equivalent circuit are the assumptions in the text, **not measurements**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| \|Z\| of the CR2032 (10 Hz, 1 kHz, 10 kHz) | 30.0 Ω, 14.5 Ω, 10.1 Ω | 29.99 Ω, 14.47 Ω, 10.06 Ω | agrees |
| CH1 and CH2 of the CR2032 (1 kHz) | 0.921 V, 88.8 mV | 0.9208 V, 88.82 mV | agrees |
| \|Z\| and CH2 of the AA (1 kHz) | 0.12 Ω, 0.80 mV | 0.1200 Ω, 0.799 mV | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section).
See also: [Internal resistance (Wikipedia)](https://en.wikipedia.org/wiki/Internal_resistance)
