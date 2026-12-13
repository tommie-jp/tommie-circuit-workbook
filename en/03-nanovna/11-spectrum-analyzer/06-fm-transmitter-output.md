---
book: nanovna
chapter: 11
id: 11-6
title: Output and harmonics of the FM transmitter
tier: 200
source: 自作
board: BB
device: SA
ja: b87afc5b3837f2111438093054e95d2a0458d156
---

# 11-6 Output and harmonics of the FM transmitter

9-28 of the circuits book **picked the radio wave of the FM transmitter of 9-4 (one-transistor Colpitts, 80 MHz) out of the air**
with the antenna of the tinySA. The level picked up moved by ±15 dB with the direction of the antenna and reflections from the desk,
and the levels of the harmonics could only be assumed as "20 dB and 30 dB below the carrier".

In this exercise the signal does not go through the air: **the output of the transmitter is connected by coax through a pad to the tinySA** (a conducted measurement).
It does not depend on distance or direction, so the carrier power (dBm) and the ratio of the harmonics (dBc, dB relative to the carrier) can be
read as numbers set by the circuit. They can be matched against the LTspice answer to the order of 1 dB.

> [!WARNING]
> While measuring, remove the antenna wire of the transmitter (WIRE in Fig. 2 of 9-4) and connect the output only to the tinySA.
> The end of the coax terminates in the 50 Ω input of the tinySA, so almost no radio wave goes out.
> By the calculation below, the output can deliver about 1.3 mW into 50 Ω. **Do not connect this output to an outdoor antenna or
> an amplifier** (the Radio Act caution of 9-4).

This exercise looks at the spectrum on the tinySA, so it does not use an oscilloscope figure.

## Schematic

The transmitter is Fig. 1 of 9-4 as it is, drawn as a box (inside is a Colpitts oscillator). Solder the center conductor of the coax to the
ANT island after Cant (2.2 pF), and the braid to the GND via right next to it, then go through the 20 dB pad of 11-4
(43 Ω, 11 Ω, 43 Ω) into RF of the tinySA.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/06-fm-transmitter-output.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 9-4 transmitter output through a 20 dB pad to tinySA
parts:
  X1:
    type: device
    at: 1,2
    label: FM TX 9-4
    pins: [COL, GND]
    turn: mirror
  Cant: capacitor 5,2 7,2 2.2p
  P1: resistor 8,2 10,2 43
  P2: resistor 10,2 10,4 11
  P3: resistor 10,2 12,2 43
  X2:
    type: device
    at: 14,2
    label: tinySA
    pins: [RF, GND]
  GX: ground 4,4
  GP: ground 10,4
  GM: ground 13,4
wires:
  - X1.COL -| 5,2
  - 7,2 -- 8,2
  - 12,2 -| X2.RF
  - X1.GND -| 4,4
  - X2.GND -| 13,4
```

</details>

- **The frequency drops**: when radiating into the air, what follows Cant is the antenna wire (a few pF), but
  with 50 Ω connected, the far end of Cant (about 904 Ω at 80 MHz) is almost at GND, and the 2.2 pF sits directly across
  the tank. In the LTspice model, with L1 of 9-4 (260 nH) unchanged, it drops to **about 69.2 MHz**,
  out of the FM broadcast band (76–95 MHz). **Spread the turns of the coil to bring it back to 80 MHz**
  (in the model 260 nH → about 197 nH). When going back to the antenna, squeeze the turns back
- **Why the pad goes in**: without the pad, about +1.3 dBm (calculated value) goes from the output into 50 Ω,
  above the recommended limit of the tinySA, 0 dBm (the absolute maximum is +6 dBm, 11-1). After the pad it is about −18.5 dBm

This exercise has no wiring diagram. The transmitter uses the copper-clad board of 9-4 (Fig. 2) as it is,
and the pad uses Fig. 2 of 11-4 (perfboard, edge SMA). An 80 MHz transmitter is not built on a breadboard
(the reason in "Building on a copper-clad board" of 9-4). Use a thin coax such as RG316 about 10 cm long, and attach the braid to the via closest to the ANT island.

## Instrument settings

The instrument is the tinySA Ultra. The AD3 is used only as the power supply (5 V of the Supplies), as in 9-4 (80 MHz is outside the range of the Scope).

| General name | Value | tinySA Ultra menu |
| --- | --- | --- |
| Start and stop | 0–449 MHz, 450 points (1 point = 1 MHz. 1 to 5 times 80 MHz fall right on points) | `FREQUENCY` → `START` / `STOP`, `DISPLAY` → `SWEEP POINTS` |
| RBW | 300 kHz (the FM deviation of a few tens of kHz fits into one line) | `FREQUENCY` → `RBW` |
| Reference level | −10 dBm (the carrier is about 1 division below the top) | `LEVEL` → `REF LEVEL` |
| Input attenuator | 10 dB (manual) | `LEVEL` → `ATTENUATE` |
| Harmonic measurement | Enter the 80 MHz carrier | `MEASURE` → `HARMONIC` |

- **Why the attenuator is set to 10 dB**: the input of the tinySA Ultra is 50 Ω only when the internal attenuation is
  10 dB or more (official specification). The specification also says "for good measurements keep the input below −25 dBm".
  With 10 dB in, about −28.5 dBm reaches the mixer. The screen reading is corrected for the attenuation, so
  the carrier reading (−18.5 dBm) does not change; only the noise floor rises by 10 dB
- `HARMONIC` automatically places a reference marker on the fundamental and difference (dBc) markers at 2 to 4 times it.
  The official description says to keep the fundamental at −20 dBm or below (preferably −30 dBm or below), and to check that **the dBc of the harmonics does not change
  when the attenuation is raised by 5–10 dB**. If it changes, harmonics made inside the tinySA are
  mixed in (how to tell them apart is in 11-10)

After turning on the transmitter, find the carrier with the wide sweep above. If it is off 80 MHz,
narrow to center 80 MHz, span 2 MHz, RBW 10 kHz, and adjust with the turns of the coil.

## Instrument screen

**The screen you should see** with the coil readjusted to 80.0 MHz (calculated values of the LTspice model).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/06-fm-transmitter-output.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 80 MHz carrier and harmonics x2-x4 via pad (calc.)
device: tinysa-ultra
unit: dBm
sweep: 0-449M 450
rbw: 300kHz
atten: 10dB
ref: -10dBm
signal:
  - sine 80MHz -18.5dBm
  - sine 160MHz -29.5dBm
  - sine 240MHz -32.9dBm
  - sine 320MHz -40.1dBm
  - sine 400MHz -51.1dBm
markers: [80M, 160M, 240M, 320M]
```

</details>

- Marker 1 is the carrier, 2–4 are 2 to 4 times it. The 5 times (400 MHz) shows only as a line
- The noise floor is about −82 dBm at RBW 300 kHz and 10 dB attenuation (converted from −102 dBm @ 30 kHz, 11-2).
  Everything up to 5 times is well above it

## Values to check

Calculated values of the LTspice model (the 2SC3355 is the same assumed model as in 9-4, with no stray capacitance).
The real circuit moves by a few dB with the stray capacitance of the islands and the individual transistor.

| Order | Frequency | tinySA reading (after the pad) | Difference from the carrier | Difference at the collector |
| --- | --- | --- | --- | --- |
| 1 (carrier) | 80 MHz | −18.5 dBm | 0 dB | 0 dB |
| 2 | 160 MHz | −29.5 dBm | −11.0 dBc | −17.0 dBc |
| 3 | 240 MHz | −32.9 dBm | −14.4 dBc | −23.8 dBc |
| 4 | 320 MHz | −40.1 dBm | −21.6 dBc | −33.4 dBc |
| 5 | 400 MHz | −51.1 dBm | −32.6 dBc | −46.3 dBc |

What it shows:

- **The harmonics at the output are higher than the harmonics at the collector.** Cant (2.2 pF) has a large impedance compared with 50 Ω
  (about 904 Ω at 80 MHz), so the current into 50 Ω is set almost entirely by Cant.
  The current of a capacitor is proportional to frequency, so the nth harmonic is raised by 20 log₁₀ n
  (+6.0 dB at 2 times, +9.5 dB at 3 times). The gap between "Difference at the collector" and "Difference from the carrier" in the table is
  exactly that value
- "The second harmonic 20 dB down, the third 30 dB down" of 9-28 is an assumption for picking up through the air; seen by conduction they are
  as large as −11 dBc and −14 dBc. The level picked up through the air also depends on the radiation efficiency of a short antenna
  (which changes with frequency) and on the receiving antenna, so the two need not be the same
- The carrier power (about +1.3 dBm before the pad, about 1.3 mW) is a rough guide to the power the output can deliver into 50 Ω.
  A 20 cm antenna wire radiates much less power than this (a design to stay within the field-strength limit of 9-4)
- **To lower the harmonics**, put a low-pass filter like 6-1 after Cant (the same idea as the harmonic
  filter of the transmitter of 6-17). This exercise does not add one

## Verification with LTspice

`sim/06-fm-transmitter-output.cir` connected the 20 dB pad and the 50 Ω of the tinySA after Cant of Fig. 1 of 9-4,
ran a transient analysis, and read the harmonics with `.four` over 4–5 µs, after the oscillation had settled.
Q1 is the same 2SC3355 substitute model as in 9-4 (an assumption). L1 is a parameter, run with two values, 260 nH and 196.9 nH.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Oscillation frequency with L1 = 260 nH unchanged | about 69.2 MHz | 69.21 MHz | Agrees |
| Oscillation frequency with L1 = 196.9 nH | 80 MHz | 79.97 MHz | Agrees |
| Carrier (after the pad) | −18.5 dBm | 37.60 mV<sub>p</sub> → −18.50 dBm | Agrees |
| 2 times / 3 times | −11.0 / −14.4 dBc | −11.01 / −14.40 dB | Agrees |
| 4 times / 5 times | −21.6 / −32.6 dBc | −21.58 / −32.64 dB | Agrees |
| 2 times / 3 times at the collector | −17.0 / −23.8 dBc | −17.0 / −23.8 dB | Agrees |
| Power before the pad | about +1.3 dBm | −18.50 + 19.76 = +1.26 dBm (pad attenuation is the value of 11-4) | Agrees |

</details>

The difference between output and collector, 6.0 dB (2 times) and 9.4 dB (3 times), agrees with 20 log₁₀ 2 = 6.02 dB and 20 log₁₀ 3 = 9.54 dB.
The emitter current of the model while oscillating is 3.2 mA (up from the DC 0.69 mA of 9-4, as in 9-27).
Adding stray capacitance and pin inductance lowers the frequency further and also moves the ratios of the harmonics (9-27).

## Sources

Original work. The transmitter is 9-4 of the circuits book, and the procedure for picking it up through the air is 9-28. The pad is 11-4 (the same 20 dB T pad as 0-3).
The input conditions of the tinySA Ultra (50 Ω with 10 dB or more attenuation, −25 dBm or below recommended, absolute maximum +6 dBm) are from the
[official specification](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification),
and how to measure harmonics (`HARMONIC` and the procedure of checking by changing the attenuation) is from the
[official Harmonic measurement page](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.IMD) (checked on 2026-11-14).
The technical standard for very-low-power radio stations under the Radio Act is Article 6 of the Enforcement Regulations for the Radio Act.
