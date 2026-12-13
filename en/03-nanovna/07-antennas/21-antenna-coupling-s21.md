---
book: nanovna
chapter: 7
id: 7-21
title: Coupling between antennas — distance and polarization with S21
tier: 200
source: 自作
board: —
device: H4
ja: fc006850fe50ee33f58b2ab529806472b54ebbfa
---

# 7-21 Coupling between antennas — distance and polarization with S21

Up to here, each exercise connected one antenna at a time to CH0 and looked only at S11 (reflection). In this exercise, **connect
two antennas, one to CH0 and one to CH1, and measure with S21 how much of the wave sent from one reaches the other**.
Face two identical 435 MHz half-wave dipoles (built as in 7-2) toward each other, and check that **doubling the distance lowers S21 by 6 dB**
(free-space loss) and that **turning one of them misaligns the polarization and lowers S21**. From the group delay of S21 you can also
read the time the wave took to travel through the air (3.34 ns for 1 m).

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **S21 [dB] = G<sub>t</sub> + G<sub>r</sub> − 20 log<sub>10</sub>(4πd / λ) − M** | The Friis transmission formula written in dB. π (pi) is the ratio of circumference to diameter. G is the gain (dBi), d the distance, λ (lambda) the wavelength, and M the reflection loss of the two antennas |
| **G = 2.15 dBi** | Gain of a half-wave dipole (broadside direction) |
| **M = 2 × (−10 log<sub>10</sub>(1 − \|Γ\|²))** | A dipole with a 70 Ω feed point has \|Γ\| (gamma) = 0.167, giving 0.12 dB for one antenna and 0.24 dB for two |
| **Polarization loss = 20 log<sub>10</sub>\|cos θ\|** | Loss when the two elements are turned θ (theta) apart. −3.0 dB at 45°, theoretically −∞ at 90° |
| **τ = d / c** | τ (tau) is the time the wave takes to travel d. With c = 3 × 10⁸ m/s, 3.34 ns per meter |
| **d > 2D² / λ** and **d > λ** | Rough guide to the far field, where the Friis formula applies. D is the antenna length (0.33 m); at 435 MHz (λ = 0.690 m), d > 0.69 m |

At 435 MHz and d = 1 m, 20 log<sub>10</sub>(4π × 1 / 0.690) = 25.2 dB, and S21 = 2.15 + 2.15 − 25.2 − 0.24 = **−21.2 dB**.

## Schematic

Fit coaxial cables of the same length to CH0 and CH1, and at their ends a 1:1 balun (7-8) and a dipole.
No board is used.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/21-antenna-coupling-s21.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two dipoles on CH0 and CH1, facing each other
parts:
  J1: sma 2,4 mirror CH0
  E1: antenna 4,3
  E2: antenna 10,3
  J2: sma 12,4 CH1
  G1: ground 2,5
  G2: ground 12,5
wires:
  - J1.1 -- 4,4 -- 4,3
  - J2.1 -- 10,4 -- 10,3
  - J1.2 -- 2,5
  - J2.2 -- 12,5
notes:
  - text 7,2.6 center: distance d (1, 2, 4 m)
  - text 7,4.4 center: coax and baluns not drawn
```

</details>

- E1 and E2 are 435 MHz half-wave dipoles. The total length is about 33 cm from l ≈ 143 / f[MHz] of 7-2 (a rough guide; cut to fit).
  First look at the SWR of each one on CH0 and make both resonate at 435 MHz
- Keep the two elements parallel (polarization 0°) and facing each other. Measure the distance between the centers of the elements
- Both coaxial cables are about 2 m. **Do the Thru calibration by joining the ends of the two cables with an adapter** (the calibration plane comes to the base of the antennas)

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the antennas themselves, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 400 MHz–470 MHz |
| Points | 141 (every 0.5 MHz) |
| Calibration | SOLT (at the ends of the two cables, including Thru) |
| Display | S21 Log Mag and group delay (delay) |
| Placement | Outdoors. Both at least 1.5 m above the ground, nobody standing between them. No metal objects within 3 m |

**Radio waves are emitted**: When you sweep with an antenna connected, the NanoVNA's output goes straight out as radio waves.
The limit for a very-low-power radio station, which needs no license, is 500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output under 1 mW (0-3) can exceed this once it leaves an antenna,
so **sweep only while measuring, and do not keep sweeping with the antennas connected**.

The dynamic range of the H4 is about 60 dB at 300–900 MHz (0-1). When S21 approaches −60 dB it is buried in noise.
A measurement with the polarization turned 90° can hit this floor.

The screen model is an **S21-only model**: the delay of the distance is an air line (`line 50 1m vf 1`), and the loss is a matched
resistive π attenuator. The S11 of the antennas was seen in 7-2, so it is not looked at here.

The **screen you should see** for d = 1 m.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/21-antenna-coupling-s21-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 400M-470M 141
title: Fig. 2 d = 1 m — S21 −21.2 dB, delay 3.34 ns
dut:
  - line 50 1m vf 1
  - shunt R 59.6
  - series R 283.5
  - shunt R 59.6
traces:
  - S21 logmag
  - S21 delay 1ns
markers:
  - 435M
```

</details>

The **screen you should see** for d = 2 m (same settings as Fig. 2; only the distance differs).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/21-antenna-coupling-s21-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 400M-470M 141
title: Fig. 3 d = 2 m — 6 dB lower (−27.2 dB), delay 6.67 ns
dut:
  - line 50 2m vf 1
  - shunt R 54.6
  - series R 570.3
  - shunt R 54.6
traces:
  - S21 logmag
  - S21 delay 1ns
markers:
  - 435M
```

</details>

- The S21 of the model is flat across the sweep. The real one falls the farther it is from 435 MHz, because of the resonance of the two dipoles (the bandwidth of 7-6).
  **Read the value at 435 MHz**
- The delay is the time beyond the calibration plane (the cable ends): the d through the air, plus a little for the two baluns and the feed parts of the dipoles

## Values to check

Calculated values (free-space Friis formula, G = 2.15 dBi, M = 0.24 dB).

| Distance d | Free-space loss | S21 | Group delay |
| --- | --- | --- | --- |
| 1 m | 25.2 dB | −21.2 dB | 3.34 ns |
| 2 m | 31.2 dB | −27.2 dB | 6.67 ns |
| 4 m | 37.2 dB | −33.2 dB | 13.3 ns |

Polarization (keep d = 1 m and turn the dipole on the CH1 side about the line joining the two):

| Angle turned θ | Polarization loss | S21 |
| --- | --- | --- |
| 0° | 0 dB | −21.2 dB |
| 30° | −1.2 dB | −22.4 dB |
| 45° | −3.0 dB | −24.2 dB |
| 60° | −6.0 dB | −27.2 dB |
| 90° | theoretically −∞ (the real one is 20–30 dB lower, rough guide) | −41 to −51 dB (rough guide) |

- Check at the three points 1 m, 2 m and 4 m that **each doubling of the distance lowers S21 by 6 dB**. If it does not agree,
  reflections from the ground or nearby objects are being added (the sign is waves with different delays overlapping, so S21 ripples with frequency).
  Raise the antennas or move to a wide place with little reflection from the ground
- The group delay is proportional to d. **1 ns corresponds to 30 cm**, so the distance can be read back from the delay
- The 90° value is set by a slight tilt of the elements, current on the outer conductor of the coax (how well the balun works, 7-8) and reflections from the surroundings.
  It does not reach the theoretical −∞. It is enough to see that **without aligned polarization you lose 20 dB or more**
- The gain can also be found from the absolute value of the 1 m measurement (if the two are identical, G = (S21 + 25.2 + 0.24) / 2).
  Put two antennas of different gain in the same place in turn and read the difference in S21: it is the difference in gain

## Verification with LTspice

`sim/21-antenna-coupling-s21.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination;
the air line is a lossless T element with TD = d / c). The value of the Friis formula itself (free-space loss) cannot come out of LTspice, so it was
checked by the arithmetic of the tables above. This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 435 MHz | S21 / delay | −21.16 dB / 3.336 ns | −21.16 dB / 3.336 ns | Agrees |
| Fig. 3 | 435 MHz | S21 / delay | −27.18 dB / 6.671 ns | −27.18 dB / 6.671 ns | Agrees |

</details>

Both points agree with the figure readings. The delay was found from the phase difference between 434.5 MHz and 435.5 MHz (1.201° and 2.402°).
The sign of the dB and phase from `.meas` cannot be trusted, so they were compared by magnitude and difference.

## Sources

Original work. The free-space propagation equation is the Friis transmission formula (H. T. Friis, 1946). The 2.15 dBi gain of a half-wave dipole is
the standard value found in antenna engineering textbooks.
The field-strength limits of a very-low-power radio station (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) are from
[Article 6, Paragraph 1, Item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).

See also: [Friis transmission equation (Wikipedia)](https://en.wikipedia.org/wiki/Friis_transmission_equation), [Polarization (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/偏波)
