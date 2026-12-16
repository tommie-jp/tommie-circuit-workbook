---
title: "Side note: 11-3 a commercial attenuator — SMA fixed attenuators"
ja: a6e66c8b3d5665932c52ae750f298b67f705e2b2
---

# Side note: 11-3 a commercial attenuator — SMA fixed attenuators

A side note to [11-3 Noise floor and attenuators — how small a signal can be seen](../03-noise-floor-attenuator.md). It is not an exercise, so it does not appear in the contents or the progress table.

Instead of the home-made pad, you may use an **SMA fixed attenuator** (50 Ω, 10 / 20 / 30 dB and so on).
Inside are resistors in the same T shape (or π (pi) shape), and both ends of the cylinder are SMA connectors.

<img src="../../../../03-nanovna/11-spectrum-analyzer/03-commercial-attenuator/03-attenuators.jpg" width="320" alt="Two commercial coaxial attenuators. Left, a large cylinder with heat-sink fins; right, a thin metal cylinder with SMA at both ends">

Photo 1 Examples of commercial attenuators. The thin cylinder on the right is the form used in this exercise, and DC–18 GHz is
written on it. The one on the left has heat-sink fins so that it withstands large power (used, for example, to take the output of a transmitter
directly. It is not needed in this exercise).
Photo: Gadi Vishne, [Attenuators.jpg](https://commons.wikimedia.org/wiki/File:Attenuators.jpg)
(Wikimedia Commons), [CC BY 2.5](https://creativecommons.org/licenses/by/2.5/). Shown without changes.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/03-commercial-attenuator/circuit/README.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Commercial 30 dB SMA attenuator on the tinySA input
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

The inside of the dashed frame corresponds to the inside of the commercial attenuator's cylinder.

- **Screw it straight onto the input of the tinySA.** There is less worry of breaking something at the end of a cable, and even if you connect a signal above the input limit
  (absolute maximum +6 dBm, 11-1), it enters only after it has been lowered by the cylinder
- On the source side, connect an SMA-to-alligator-clip cable after R1. Keep R1 (1 kΩ) —
  the input of the attenuator is also 50 Ω, so driving 50 Ω straight from W1 of the Analog Discovery makes
  the current 20 mA (1 V ÷ 50 Ω), above what the Wavegen guarantees (10 mA)
- 10 dB and 20 dB can also be **stacked to make 30 dB** (dB values add)
- Differences from the home-made pad:

| | Home-made pad (Fig. 1 and Fig. 2 of 11-3) | Commercial attenuator |
| --- | --- | --- |
| Upper frequency limit | Ample at 1 MHz. Above 100 MHz the pins of the parts and stray capacitance upset it | Many are flat from DC to the GHz range (check the specification) |
| Accuracy of the attenuation | Off from 30 dB by the rounding to E24 (29.7 dB calculated, about 0.3 dB less), plus the tolerance of the resistors | The value of the specification (many are ±0.5 to 1 dB. **Rough guide; see the specification of your own part**) |
| Power it withstands | 1/4 W resistors. Set by P1 | Many are 1–2 W (+30 to +33 dBm) |
| Convenience | Just plug in parts | Just buy it and attach it. **Suits protecting the input of an instrument you use again and again** |

- The value you should see is the same as with the home-made pad, about **−46.4 dBm** (calculated value). Swap the home-made pad and the commercial one, and
  if the readings agree within 1 dB, you know that the home-made pad is also good enough at 1 MHz
- To make your own attenuator with SMA connectors on a board, see 3-5 (10 dB). 30 dB can be made in the same way
- Caution: use it in a 50 Ω system. Do not exceed the rated power. The resistor type also passes DC, so
  add a separate DC block when you want to stop DC

## Sources

Photo 1 is borrowed from Wikimedia Commons (the author and the license are written under the photo).
