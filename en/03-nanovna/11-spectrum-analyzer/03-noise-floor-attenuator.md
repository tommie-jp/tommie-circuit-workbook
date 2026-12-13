---
book: nanovna
chapter: 11
id: 11-3
title: Noise floor and attenuators — how small a signal can be seen
tier: 100
source: 自作
board: BB
device: SA
ja: f4a397fea0877c0099a43ed791d60da55da28c4f
---

# 11-3 Noise floor and attenuators — how small a signal can be seen

This time the 1 MHz signal of 11-2 is made very small before it is measured. **The smallest signal a spectrum analyzer can show
is one that is not buried in the instrument's own noise (the noise floor)**.
Check that adding an attenuator in front of the input moves not only the signal but also the noise floor.

This exercise looks at the spectrum on the tinySA, so it does not use an oscilloscope figure.

## Schematic

The same Wavegen 1 MHz, 1 V<sub>p</sub> signal as in 11-2 is weakened by adding a pad (attenuator)
after it. The pad is the same 50 Ω T pad as in 0-3, with only the values replaced for 30 dB.
The calculated values of a 30 dB T pad are `series` 46.9 Ω, `shunt` 3.17 Ω, `series` 46.9 Ω.
Rounded to E24 they become 47 Ω, 3.3 Ω, 47 Ω (the same rounding as the 20 dB pad of 0-3).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/03-noise-floor-attenuator-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 30 dB pad drops the signal further into the tinySA
parts:
  X1:
    type: device
    at: 1,2
    label: Analog Discovery
    pins: [W1, GND]
    turn: mirror
  R1: resistor 5,2 7,2 1k
  P1: resistor 7,2 9,2 47
  P2: resistor 9,2 9,4 3.3
  P3: resistor 9,2 11,2 47
  X2:
    type: device
    at: 13,2
    label: tinySA
    pins: [RF, GND]
  GA: ground 4,4
  GP: ground 9,4
  GM: ground 12,4
wires:
  - X1.W1 -| 5,2
  - 11,2 -| X2.RF
  - X1.GND -| 4,4
  - X2.GND -| 12,4
```

</details>

## Wiring diagram

At 1 MHz the pad may also be built on the breadboard. The stray capacitance between neighboring columns of a breadboard
is a few pF, and even 5 pF has a reactance of about 32 kΩ at 1 MHz. That is orders of magnitude larger than the 47 Ω and 3.3 Ω of the pad,
and the attenuation is hardly upset (at 100 MHz it falls to about 320 Ω and
starts to matter. To use a pad at high frequencies, build it on a board with SMA connectors as in 3-5, or use the commercial product of the next section).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/breadboard/03-noise-floor-attenuator.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On a breadboard (no stray C effect at 1 MHz)
board: half
parts:
  R1: resistor b5 b10 1k
  P1: resistor d10 d14 47
  P2: resistor a14 -t14 3.3
  P3: resistor b14 b18 47
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1]
  SA:
    type: device
    at: top
    label: tinySA
    pins: [RF, GND]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow
  - SA.RF -- a18 orange
  - SA.GND -- -t22 black
```

</details>

- R1, P1 and P3 are connected in series without jumpers, using the fact that **pins inserted in different rows of the same column are connected**
  (the right pin of R1 and the left pin of P1 are in column 10; the right pin of P1, the left pin of P3 and P2 are in column 14)
- P2 (3.3 Ω) stands between column 14 and the − rail. This is the pin from the midpoint of the pad to GND
- Connect RF of the tinySA to column 18 and the − rail with an SMA-to-alligator-clip cable (or an SMA-to-jumper-wire cable).
  **Connect ground first**, and when disconnecting, remove it last

## Instrument settings

| General name | Value | tinySA Ultra menu |
| --- | --- | --- |
| Center frequency | 1 MHz | `FREQUENCY` → `CENTER` |
| Span | 200 kHz | `FREQUENCY` → `SPAN` |
| RBW | 100 kHz → 3 kHz (compare the two) | `FREQUENCY` → `RBW` |
| Input attenuator | 0 dB → 20 dB (compare the two) | `LEVEL` → `ATTENUATE` |
| LNA | off → on (tinySA Ultra only) | `LEVEL` → `LNA` |

## Values to check

Calculated values. Adding a 30 dB pad to the 1 MHz, about −16.4 dBm of 11-2 gives a received power of
about **−46.4 dBm**. A home-made pad rounded to E24 (47 Ω, 3.3 Ω, 47 Ω) gives 29.7 dB, so
with the home-made pad it is about −46.1 dBm (the 0.3 dB difference is about the same as the reading error).

| Action | How it looks (calculated value, theory) | What it shows |
| --- | --- | --- |
| Insert the 30 dB pad | The signal drops from −16.4 dBm to −46.4 dBm (calculated value) | It drops by exactly the attenuation. The same subtraction as "the attenuation needed" of 11-1 |
| Noise floor (measured. Read the value of your own tinySA) | As a rough guide, often in the −90 to −110 dBm range at an RBW of 30–100 kHz (depends on the model and RBW, **must be measured**) | A −46.4 dBm signal should be clearly visible if the floor is within this rough range |
| `LEVEL` → `ATTENUATE` from 0 dB to 20 dB (separate from the pad in the circuit; the internal attenuation of the instrument) | The noise floor appears to rise by **almost exactly 20 dB**. The signal also drops by almost 20 dB (the difference between them does not change) | **The internal attenuator is there to protect the input circuit from strong outside signals. Increasing it when you want to see a weak signal gains nothing; the signal is rather more easily buried in noise** |
| RBW 100 kHz → 3 kHz (about 1/33) | The noise floor drops by 10 log₁₀(100/3) ≈ **15 dB** (calculated value) | To see a small signal, the right way is to **narrow the RBW** (or average), not to add an attenuator |
| Turn `LEVEL` → `LNA` on | The noise floor drops by up to 16 dB (datasheet value, tinySA Ultra) | Another way to lower the noise floor, with the built-in low-noise amplifier. But if a strong signal arrives at the same time, the amplifier saturates more easily |

**Summary**: an attenuator is "a tool for not breaking things" (11-1, 0-3). **The tools for
seeing small signals are RBW, averaging and the LNA**. Do not confuse these two roles.

## Using a commercial attenuator

Instead of a home-made pad, an **SMA fixed attenuator** (50 Ω, 10 / 20 / 30 dB and so on) can be
used. Inside is the same T (or π (pi)) network of resistors, and both ends of the barrel are SMA connectors.

<img src="../../../03-nanovna/11-spectrum-analyzer/03-attenuators.jpg" width="320" alt="Two commercial coaxial attenuators. On the left a large barrel with cooling fins, on the right a thin metal barrel with SMA connectors at both ends">

Photo 1 Examples of commercial attenuators. The thin barrel on the right is the kind used in this exercise, and DC–18 GHz is
written on it. The one on the left has cooling fins so that it can take a large power (used, for example, when taking the output of a transmitter
directly. Not needed in this exercise).
Photo: Gadi Vishne, [Attenuators.jpg](https://commons.wikimedia.org/wiki/File:Attenuators.jpg)
(Wikimedia Commons), [CC BY 2.5](https://creativecommons.org/licenses/by/2.5/). Used without changes.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/03-noise-floor-attenuator-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Commercial 30 dB SMA attenuator on the tinySA input
parts:
  X1:
    type: device
    at: 1,2
    label: Analog Discovery
    pins: [W1, GND]
    turn: mirror
  R1: resistor 5,2 7,2 1k
  P1: resistor 8,2 10,2 47
  P2: resistor 10,2 10,4 3.3
  P3: resistor 10,2 12,2 47
  X2:
    type: device
    at: 14,2
    label: tinySA
    pins: [RF, GND]
  GA: ground 4,4
  GP: ground 10,4
  GM: ground 13,4
wires:
  - X1.W1 -| 5,2
  - 7,2 -- 8,2
  - 12,2 -| X2.RF
  - X1.GND -| 4,4
  - X2.GND -| 13,4
notes:
  - box 8,1 12,5
```

</details>

The inside of the dashed box corresponds to the inside of the barrel of the commercial attenuator.

- **Screw it straight onto the input of the tinySA**. There is less worry about breakage at the end of a cable, and even if a signal above the input limit
  (absolute maximum +6 dBm, 11-1) is connected by mistake, it is reduced by the barrel before it enters
- On the source side, connect an SMA-to-alligator-clip cable after R1. Keep R1 (1 kΩ) —
  the input of the attenuator is also 50 Ω, so driving 50 Ω straight from W1 of the Analog Discovery would make
  the current 20 mA (1 V ÷ 50 Ω), above the guarantee of the Wavegen (10 mA)
- 10 dB and 20 dB can also be **stacked to make 30 dB** (dB add)
- Differences from the home-made pad:

| | Home-made pad (Fig. 1, Fig. 2) | Commercial attenuator |
| --- | --- | --- |
| Upper frequency limit | Enough at 1 MHz. Above 100 MHz the pins of the parts and stray capacitance upset it | Many are flat from DC into the GHz range (check the datasheet) |
| Accuracy of the attenuation | Deviates from 30 dB by the E24 rounding (29.7 dB calculated, about 0.3 dB less), plus the tolerance of the resistors | The datasheet value (many are about ±0.5–1 dB. **A rough guide; look at the datasheet of your own part**) |
| Power it can take | 1/4 W resistors. Set by P1 | Many take 1–2 W (+30 to +33 dBm) |
| Convenience | Just insert the parts | Just buy it and attach it. **Suited to protecting the input of an instrument you use again and again** |

- The value you should see is the same as with the home-made pad, about **−46.4 dBm** (calculated value). Swap between the home-made and the commercial one;
  if the readings agree within 1 dB, the home-made pad is good enough at 1 MHz
- To make a home-made attenuator on a board with SMA connectors, see 3-5 (10 dB). A 30 dB one can be made the same way
- Note: use it in a 50 Ω system. Do not exceed its rated power. A resistive attenuator also passes DC, so
  when you want to block DC, add a DC block separately

## Verification with LTspice

`sim/03-noise-floor-attenuator.cir` put the 30 dB pad through an LTspice AC analysis (50 Ω source and 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Attenuation with the exact values (46.9, 3.17, 46.9 Ω) | 30 dB | −29.98 dB | Agrees |
| Attenuation with E24 (47, 3.3, 47 Ω) | 29.7 dB | −29.67 dB | Agrees |
| Input of the E24 pad | — | 50.19 Ω (S11 −54.4 dB) | Added (almost 50 Ω) |
| Received power (added to the −16.4 dBm of 11-2) | about −46.4 dBm / home-made about −46.1 dBm | −16.4 − 30.0 = −46.4 dBm / −16.4 − 29.7 = −46.1 dBm | Agrees |

</details>

The T-pad formulas R = 50 (K − 1) / (K + 1), R<sub>sh</sub> = 100 K / (K² − 1) (K = 10<sup>30/20</sup> = 31.6) agree with 46.9 Ω and 3.17 Ω. The reactance of 5 pF of breadboard stray capacitance (31.8 kΩ at 1 MHz, 318 Ω at 100 MHz) also agrees by arithmetic.
The 10 log₁₀(100/3) = 15.2 dB for RBW 100 kHz → 3 kHz and the LNA's up to 16 dB are specifications and properties of the instrument, outside the scope of SPICE.

## Sources

Original work. The meanings of `ATTENUATE`, `RBW` and `LNA` of the tinySA Ultra are from the official wiki,
[Level menu](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.LEVEL) and
[Frequency menu](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.FREQ) (checked on 2026-09-27).
The relation between RBW and the noise floor (the 10 log₁₀ formula) is general theory of swept spectrum analyzers.
Photo 1 is borrowed from Wikimedia Commons (author and license are written under the photo).
