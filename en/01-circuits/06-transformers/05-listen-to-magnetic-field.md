---
book: circuits
chapter: 6
id: 6-5
title: Listening to a magnetic field — coil and sound
tier: 100
board: BB
source: 自作
era: 古
ja: d69150a638a869dd3e79cf0764ff1d364bf6ffc7
---

# 6-5 Listening to a magnetic field — coil and sound

Near a transformer or an AC adapter there is an AC magnetic field that leaks out. Just placing a coil there lets that
field produce a voltage in the coil. This phenomenon, in which a changing magnetic field produces a voltage in a coil, is
called **electromagnetic induction**, and the transformer of 6-1 works by the same mechanism. Connect it to a sensitive
crystal earphone (the same kind used in 9-2 and 9-3), and you can hear it as a hum at the mains frequency.
It is the simplest "magnetic field sensor", with no amplifier at all.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/circuit/05-listen-to-magnetic-field.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Picking up the sound of a magnetic field with a coil
parts:
  L1: inductor 2,1 2,3 1H
  EAR: earphone 6,1 6,3 l=$\mathrm{EAR}$
wires:
  - 2,1 -- 6,1
  - 2,3 -- 6,3
style:
  grid: on
  pitch: 1.2
```

</details>

- L1 is a homemade coil of about 1000 turns of thin enameled wire wound on a fat bobbin, an empty film canister or the
  like. As a part it is just a coil, but here it serves as an antenna that picks up the surrounding magnetic field
- There are only two parts, the coil and the earphone. It is a floating loop, connected to no power supply and with no GND.
  It runs only on the voltage it gets from the magnetic field, so it needs no power supply
- Bring L1 close to an AC adapter in operation (a heavy transformer type suits this), and the leakage field passes through
  the coil and produces a small AC voltage. The loudness changes with the direction of the coil. It is greatest when the
  field lines pass straight through the coil (the axis of the coil along the field), and at a right angle the sound almost
  disappears (direction and coupling are planned for 6-8)
- The small signal transformer of 6-1 (ST-75) handles only about 1 mW and its leakage field is weak, so you can hardly hear
  it with this circuit
- Impedance of the earphone (something like a resistance to AC): EAR is assumed to be a ceramic (piezoelectric) crystal
  earphone of the kind sold today (capacitance about 15 nF, 20 MΩ or more at DC). Electrically it is a capacitor, so its
  impedance changes with frequency: about 210 kΩ at 50 Hz
  (1 / (2π × 50 Hz × 15 nF) ≈ 212 kΩ, π (pi)) and about 10 kΩ at 1 kHz.
  The coil (1 H) is only about 314 Ω at 50 Hz (= 2π × 50 × 1), so almost all of the produced voltage appears across the
  earphone. With an 8 Ω or 32 Ω dynamic earphone, most of the voltage is taken by the coil and you hear nothing
- The frequency range of a ceramic earphone is about 200–8000 Hz, so it does not sound 50 Hz or 60 Hz themselves very well.
  The hum you hear contains many harmonics (components at integer multiples of the original frequency), such as 100 Hz and
  150 Hz

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/breadboard/05-listen-to-magnetic-field.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Earphone and Scope across the homemade coil
board: half
parts:
  EAR:
    type: device
    at: top
    label: Crystal earphone
    pins: [A, B]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 1-]
  L1: inductor c5 c9 1H
wires:
  - EAR.A -- a5 yellow
  - EAR.B -- a9 yellow
  - SC.1+ -- d5 blue
  - SC.1- -- d9 black
notes:
  - text below: L1 is homemade (about 1000 turns). No power supply
```

</details>

- Insert the two pins of L1 (the homemade coil) into columns 5 and 9. The coil is wound on a fat bobbin. **Do not put it
  on** the breadboard: extend its wires and hold it away from the breadboard. Only the pins go into the breadboard
  (on top of the breadboard, the metal strips of the breadboard disturb the magnetic field)
- Connect the two wires of the crystal earphone (EAR) to column 5 (`a5`, yellow) and column 9 (`a9`, yellow). It is in
  parallel across the coil
- 1+ (blue) of Scope goes to column 5 (`d5`), and 1− (black) to column 9 (`d9`). You look directly at the voltage the coil
  produces (a few mV). **Twist the 1+ and 1− wires together** to reduce the mains noise the wires pick up.
  The power supply (Supplies) and the signal source (Wavegen) are not used. The only signal in this exercise is the
  voltage of the coil coming from the magnetic field, and practically no current flows through the breadboard

## Instrument settings

The oscilloscope is Scope of the Analog Discovery 3 (AD3), because this exercise looks at waveforms of a few mV at
50/60 Hz, far below 10 MHz.
The input is small, a few mV, so set Scope to its finest V/div.

| Setting | Value |
| --- | --- |
| Scope CH1 (across the coil, columns 5 and 9) | DC coupling (the inputs of the AD3 itself are DC-coupled only. The voltage of the coil contains no DC, so it shows centered on 0 V as it is), 2 mV/div |
| Time | 5 ms/div (2.5 periods of 50 Hz) |
| Trigger | CH1, rising, 0 V (if it does not trigger, use Auto) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/scope/05-listen-to-magnetic-field.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Coil EMF about 4.9 mV, 50 Hz region (rough guide)
time: 5ms/div
trigger: ch1 rising 0V
ch1: {wave: sine 50Hz 4.9mV, range: 2mV/div}
cursors: [5ms, 15ms]
measure: [vpp, freq]
```

</details>

Fig. 3 is a **rough guide** drawn from the calculated value for a 50 Hz region in the table below (an amplitude of about
4.9 mV). The strength of the magnetic field changes greatly with the distance to the AC adapter and the direction, so the
real amplitude can differ several times.
With the cursors on a peak (X1, 5 ms) and a trough (X2, 15 ms), you read ±4.9 mV. With the coil at a right angle to the
field, this waveform almost disappears.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| L1 | Homemade coil (about 1000 turns of enameled wire) | Inductance about 1 H as a rough guide (varies with how it is wound) |
| EAR | Crystal earphone (ceramic type, as in 9-2) | Capacitance about 15 nF (about 210 kΩ at 50 Hz, about 10 kΩ at 1 kHz). Audible even with a few mV |
| — | Instrument | Scope of the AD3, 1+ / 1− (voltage across the coil). No power supply is used |

## Values to check

The values in the table are calculated values (rough guides). The amplitude of the voltage (EMF) produced in the coil is
estimated with Faraday's law
EMF ≈ N × A × B<sub>peak</sub> × ω (omega; N = number of turns, A = cross-sectional area of the coil,
B<sub>peak</sub> = amplitude of the flux density, ω = 2πf).
The coil diameter is taken as 2 cm (A ≈ 3.14 × 10<sup>−4</sup> m²), and the leakage flux density as
B<sub>peak</sub> ≈ 0.05 mT. 0.05 mT is an assumed rough value for a few cm in front of a small AC adapter.

Example: at 50 Hz, 1000 × 3.14 × 10<sup>−4</sup> × 0.05 × 10<sup>−3</sup> × 314 ≈ 4.9 × 10<sup>−3</sup> V.
Besides listening, you can also see it as a waveform of a few mV with the oscilloscope of the Analog Discovery (1+ and 1−
across the coil).

| Condition | Induced EMF (calculated, rough guide) | What it tells you |
| --- | --- | --- |
| 50 Hz region (eastern Japan, ω ≈ 314 rad/s) | about 4.9 mV (amplitude) | Just loud enough to hear faintly with a crystal earphone |
| 60 Hz region (western Japan, ω ≈ 377 rad/s) | about 5.9 mV (amplitude) | The frequency is higher, so the EMF is a little larger for the same flux |
| Coil pressed against the adapter | rises to several tens of mV (rough guide) | The field weakens with the 2nd to 3rd power of the distance, so getting closer has a large effect |
| Coil at a right angle to the field | almost 0 V | No flux passes through the coil (effective area A × cosθ with θ (theta) = 90°) |

Increasing the turns (to 2000) roughly doubles the EMF in proportion. On the other hand, using thinner wire to fit more
turns raises the DC resistance of the coil, and the output drops when a load is connected. In practice, you balance the
number of turns against the wire thickness.

## Verification with LTspice (not applicable)

This is an estimate of the EMF of a coil picking up leakage flux, and the field strength is an assumed rough value, so it
is not a subject for circuit simulation.
The numbers in the text were checked by arithmetic: at 50 Hz, 1000 × 3.14 × 10<sup>−4</sup> m² × 0.05 mT × 314 rad/s
≈ 4.9 mV, and at 60 Hz, 4.9 mV × 377 / 314 ≈ 5.9 mV.

## Sources

Original work.
The capacitance and impedance of the crystal earphone come from the specification of a commercial ceramic earphone
([Kyoritsu Electronic CH905](https://eleshop.jp/shop/g/gE7P361/), capacitance 15000 pF, impedance 20 MΩ or more,
frequency range 200–8000 Hz) and a measured example ([Characteristics of ceramic earphones](https://www.crystal-set.com/report/s100.htm),
80–90 kΩ at 100 Hz).
