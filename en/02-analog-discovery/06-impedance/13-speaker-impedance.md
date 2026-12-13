---
book: analog-discovery
chapter: 6
id: 6-13
title: Impedance curve of a speaker
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: —
ja: 94d9ec584da4101f56645b432269b97f20884bd8
---

# 6-13 Impedance curve of a speaker

Even a speaker marked "8 Ω (ohms)" has a \|Z\| of 8 Ω at only some frequencies. The spring and mass of the cone and its surround
have a **mechanical resonance (the lowest resonant frequency f<sub>s</sub>)**, which appears on the electrical side of the voice coil as **a parallel resonant circuit**,
and \|Z\| peaks at f<sub>s</sub>. At high frequencies the inductance of the voice coil makes \|Z\| rise again.
This exercise clamps a speaker in the Impedance Analyzer Adapter of 6-5, takes \|Z\| and phase from 20 Hz to 20 kHz, and
reads f<sub>s</sub> and the sharpness of the resonance, Q<sub>ms</sub> and Q<sub>es</sub>.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/13-speaker-impedance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Speaker in the adapter (adapter stays on the AD3)
parts:
  ADP:
    type: device
    at: 1,1
    label: AD3 + Z Analyzer Adapter
    pins: [DUT+, DUT-]
    turn: mirror
  SP1: speaker 9,2 9,4 8
wires:
  - ADP.DUT+ -| 9,2
  - ADP.DUT- -| 7,4
  - 7,4 -- 9,4
```

</details>

- The adapter plugs into the 2×15 connector of the AD3. The six lines W1, 1±, 2± and GND are wired inside the adapter (Fig. 1 of 6-5)
- SP1 is a small speaker of about 57 mm diameter, 8 Ω, 0.5 W (bare, not in a box)
- The reference resistor is inside the adapter, and WaveForms chooses it to suit \|Z\| (6-5). For a DUT of 8–30 Ω the 10 Ω step is taken to be chosen (a rough guide)
- This exercise has no wiring diagram — the two wires of the speaker are just clamped in the terminal block (J2) of the adapter, and there are no parts to plug into a board and no wires

## Instrument settings

The instruments are the Impedance tool of the Analog Discovery 3 and the Impedance Analyzer Adapter (it chooses Rref automatically).
The AD2 can measure with the same settings.

| Instrument | Setting |
| --- | --- |
| Impedance | Start 20 Hz, Stop 20 kHz, 201 points (logarithmic), **Amplitude 0.1 V**, Reference: Adapter |
| Display | \|Z\| and phase (Phase) |

**Why the amplitude is small.** A speaker is as low as 8 Ω, and a sweep at 1 V would try to draw more than 50 mA from W1.
At 0.1 V the current is below 10 mA (2.4 mA at f<sub>s</sub>), and the sound from the speaker is quiet.
**Do not lay the speaker on the desk; hang it with space in front of and behind the cone** (if the air in front or behind is blocked, f<sub>s</sub> moves).

Looking at one point, f<sub>s</sub> (300 Hz), in Scope, CH1 (across the 10 Ω reference resistor inside the adapter) and CH2 (across the speaker) are
in phase. At the top of the resonance peak, the speaker looks like just a 31 Ω resistor.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/13-speaker-impedance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 At f_s (300 Hz) the speaker is 31 Ω, CH2 in phase
time: 1ms/div
trigger: ch1 rising 0V
ch1: {wave: sine 300Hz 24.3mV, range: 10mV/div}
ch2: {wave: sine 300Hz 75.7mV phase 0.5deg, range: 50mV/div}
measure: [vpp, phase]
```

</details>

The scales are split, CH1 at 10 mV/div and CH2 at 50 mV/div. At 1 kHz, CH2 falls to 42.7 mV (\|Z\| = 7.4 Ω) and
CH1 rises to 57.5 mV.

## Parts

| Part | Value, type | Note |
| --- | --- | --- |
| SP1 | Small speaker 8 Ω, 0.5 W, 57 mm | Not in a box. At 0.1 V, 0.2 mW at f<sub>s</sub> |
| Instruments | Analog Discovery 3 + Impedance Analyzer Adapter | As in 6-5 |

## Values to check

Calculated values. **The equivalent circuit of the speaker is an assumption** (a rough guide for a small 57 mm speaker): the DC resistance of the voice coil R<sub>e</sub> = 7.2 Ω and
the inductance L<sub>e</sub> = 0.15 mH (millihenries) in series, with R<sub>es</sub> = 24 Ω, L<sub>ces</sub> = 3.18 mH and
C<sub>mes</sub> = 88.4 µF (microfarads) in parallel representing the mechanical resonance. These values give f<sub>s</sub> = 300 Hz, Q<sub>ms</sub> = 4 and Q<sub>es</sub> = 1.2.

| Frequency | \|Z\| | Phase | What it shows |
| --- | --- | --- | --- |
| 50 Hz | 7.3 Ω | +8.4° | Almost R<sub>e</sub> |
| 231 Hz (f<sub>1</sub>) | 15.0 Ω | + | The lower point crossing the geometric mean of the peak height, √(Z<sub>max</sub> × R<sub>e</sub>) |
| 300 Hz (f<sub>s</sub>) | **31.2 Ω** (= R<sub>e</sub> + R<sub>es</sub>) | +0.5° | The mechanical resonance. The phase is almost 0° |
| 386 Hz (f<sub>2</sub>) | 15.0 Ω | − | Likewise, the upper point |
| 1 kHz | 7.4 Ω | −7.9° | The entrance to the dip (1–2 kHz). **The nominal 8 Ω is around here** |
| 10 kHz | 11.7 Ω | +52.1° | Rises with L<sub>e</sub> of the voice coil |

The Thiele-Small values come from the shape of the peak (r = Z<sub>max</sub> / R<sub>e</sub> = 4.33):

- Q<sub>ms</sub> = f<sub>s</sub>√r / (f<sub>2</sub> − f<sub>1</sub>) = 300 × 2.08 / 155 = **4.0** (mechanical loss)
- Q<sub>es</sub> = Q<sub>ms</sub> / (r − 1) = **1.2** (electrical damping), Q<sub>ts</sub> = 1 / (1/Q<sub>ms</sub> + 1/Q<sub>es</sub>) = 0.92
- Measure R<sub>e</sub> as a DC resistance with a multimeter, and read Z<sub>max</sub> at the top of the peak

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/13-speaker-impedance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 Peak at f_s (31 Ω), dip near 7.4 Ω, then L rises
x: Frequency Hz log 20..20k
y:
  - Impedance Ω 0..35
  - Phase deg -60..90
lines:
  "|Z| Ω": sqrt((7.2+0.041667/(0.0017361+(0.00055556*x-50/x)^2))^2+(0.00094248*x-(0.00055556*x-50/x)/(0.0017361+(0.00055556*x-50/x)^2))^2)
  "Phase deg": deg(atan2(0.00094248*x-(0.00055556*x-50/x)/(0.0017361+(0.00055556*x-50/x)^2), 7.2+0.041667/(0.0017361+(0.00055556*x-50/x)^2)))
notes:
  - mark 300
  - mark 1k
  - mark 10k
  - level 15Ω
```

</details>

What it shows:

- **The nominal 8 Ω is the value of the dip above f<sub>s</sub>.** It is fair to treat the speaker as an 8 Ω load for an amplifier only from about 500 Hz to 3 kHz;
  at f<sub>s</sub> it is 4 times that, and at 10 kHz 1.5 times
- f<sub>s</sub> and Q are the starting point for designing a box (enclosure). Measure the same speaker again in a box, and
  the spring of the air in the box is added and f<sub>s</sub> rises
- Stick a small weight (a few g of clay) on the cone and watch how far f<sub>s</sub> falls, and the mass of the moving system can be found (the added-mass method)

## Verification with LTspice

`sim/13-speaker-impedance.cir` runs an AC analysis of the equivalent circuit of Fig. 1 (reference resistor 10 Ω, R<sub>e</sub> 7.2 Ω + L<sub>e</sub> 0.15 mH in series, with R<sub>es</sub> 24 Ω,
L<sub>ces</sub> 3.18 mH and C<sub>mes</sub> 88.4 µF in parallel, W1 amplitude 0.1 V) from 20 Hz to 20 kHz.
The values of the equivalent circuit are the assumptions in the text, **not measurements**. The reference resistor inside the adapter is replaced by a single 10 Ω resistor.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Z<sub>max</sub> and f<sub>s</sub> | 31.2 Ω, 300 Hz | 31.20 Ω (31.20 Ω at 300 Hz, phase around +0.5°) | agrees |
| CH1 and CH2 (300 Hz) | 24.3 mV, 75.7 mV | 24.27 mV, 75.73 mV | agrees |
| \|Z\| (1 kHz, 10 kHz) | 7.4 Ω, 11.7 Ω | 7.43 Ω, 11.72 Ω | agrees |
| f<sub>1</sub> and f<sub>2</sub> (where it crosses 15.0 Ω) | 231 Hz, 386 Hz | 231.1 Hz, 385.8 Hz | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section). The adapter is from the
[Analog Discovery Impedance Analyzer Reference Manual](https://digilent.com/reference/add-ons/impedance-analyzer/reference-manual).
See also: [Thiele/Small parameters (Wikipedia)](https://en.wikipedia.org/wiki/Thiele/Small_parameters)
