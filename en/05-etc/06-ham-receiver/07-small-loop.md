---
book: etc
chapter: 6
id: 6-7
title: Tuned small loop — tuning a 60 cm loop to 7 MHz with a variable capacitor and nulling out noise
tier: 300
source: 自作
board: —
ja: 4d2095891f6cb20e2437c3ce89f36bbe2cb7c687
---

# 6-7 Tuned small loop — tuning a 60 cm loop to 7 MHz with a variable capacitor and nulling out noise

The wire of [6-2](02-wire-antenna.md) receives just by being strung up, but it picks up the noise in the room (switching power supplies, LED lights, PCs)
just as strongly. Here a receive-only **tuned small loop** (magnetic loop) is made from **one turn 60 cm in diameter and a variable capacitor**.
A loop much smaller than the wavelength (42 m) works as a coil that picks up only the magnetic field, and has two properties.

- **It tunes**: the loop's inductance and the variable capacitor resonate and pass only about 60 kHz around the tuned frequency.
  It becomes a filter with a Q (sharpness of resonance) of 100 in front of the receiver, rejecting strong stations outside the band
- **It has a null**: its sensitivity is a figure eight, and **it does not pick up waves arriving along the loop's axis (the direction perpendicular to the plane of the loop)**.
  Point the axis at a noise source and only that noise disappears

It works the same way as the bar antenna of a medium-wave radio ([05-etc 2-12](../02-radio-clock/12-antenna-compare.md),
[03-nanovna 7-5](../../03-nanovna/07-antennas/05-loopstick-varicap.md)): just as turning a radio finds a direction where a station disappears,
this does the same at 7 MHz with a loop you can turn by hand. It is a different thing from a loop about one wavelength round ([03-nanovna 7-7](../../03-nanovna/07-antennas/07-loop-antenna.md));
there the loop itself resonates, here a capacitor is added to make it resonate.

There is **no board** in this exercise (only the loop, wires and a variable capacitor, with no circuit to put on a board). In place of a wiring diagram, the dimensions and connections are given in Fig. 1 and a table.
What is looked at is reflection (S11) and spectrum, so the instruments are the LiteVNA64 and the tinySA Ultra, and **no Analog Discovery 3 or oscilloscope figure is included**
(reflection is the job of the VNA and spectrum the job of the tinySA; there is nothing to see as a time waveform).

> [!NOTE]
> This loop is **receive only**. Connect a transmitter and even 5 W puts more than 200 V RMS across the variable capacitor (calculated value),
> which a polyvaricon cannot withstand. Antennas that can be used for transmitting are covered in Chapter 8. Receiving alone needs no license.

## Equations checked in this experiment

| Equation | Meaning | Value for this loop (calculated) |
| --- | --- | --- |
| L = µ<sub>0</sub> r (ln(8r/a) − 2) | inductance of one turn of a circular loop of radius r and wire radius a. µ<sub>0</sub> (mu nought) is the permeability of free space | **2.18 µH** with r = 0.3 m, a = 1 mm |
| f = 1 / (2π√(LC)) | tuned frequency | 237 pF for 7.0 MHz, 209 pF for 7.45 MHz |
| R<sub>rad</sub> = 320π<sup>4</sup> (A/λ²)² | radiation resistance of a small loop. A is the area of the loop, λ (lambda) the wavelength | **0.78 mΩ** with A = 0.283 m², λ = 42.2 m |
| Q = ωL / R | unloaded Q (ω is omega). R is the sum of the wire and capacitor losses and the radiation resistance | 97.3 Ω ÷ 0.45 Ω = **216** (estimate) |
| R<sub>in</sub> = (ωM)² / R | resistance at resonance seen from the coupling loop. M is the mutual inductance of the two loops | **47 Ω** with M = 103 nH |
| sensitivity ∝ sin θ | θ (theta) is the angle between the loop's axis and the direction the wave comes from | −20 dB at 6° from the axis, maximum at 90° (in the plane of the loop) |

Against a radiation resistance of 0.78 mΩ there is a loss of 0.45 Ω, so **the efficiency is only 0.17 % (−27.6 dB)**. For transmitting that would be hopeless,
but for receiving it does not matter. At 7 MHz the noise from outside is large: man-made noise in a residential area is about 49 dB above thermal noise
(the median formula 72.5 − 27.7 log f[MHz] of [ITU-R Recommendation P.372](https://www.itu.int/rec/R-REC-P.372/en)).
Even after losing 28 dB in the loop, the noise coming out of the antenna is still 21 dB above thermal noise. **If the receiver's noise figure is better than 21 dB,
what sets the limit of hearing is still the outside noise**, and signal and noise just get smaller by the same amount (the receiver of [6-5](05-direct-conversion.md)
only needs the volume turned up). On top of that, the null can remove only the noise, so the signal-to-noise ratio can be better than with the wire.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/07-small-loop.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Connections and dimensions of the tuned small loop
parts:
  C2: capacitor 2,2 2,3.5 100p
  VC1: capacitor-var 2,3.5 2,5 260p
  C1: capacitor 4,2 4,5 180p
  L1: inductor 6,2 6,5 2.2u
  L2: inductor 9,2.5 9,4.5 0.45u
  J1: sma 11.5,2.5
  G1: ground 11.5,5
wires:
  - 2,2 -- 4,2 -- 6,2
  - 2,5 -- 4,5 -- 6,5
  - 9,2.5 -- J1.1
  - 9,4.5 -- 11.5,4.5
  - J1.2 -- 11.5,4.5 -- 11.5,5
notes:
  - box 1.2,1 7.3,5.5 blue
  - text 4,1.4 blue center: main loop L1 (60 cm dia., 1 turn), unconnected
  - text 9.6,5.2 blue center: coupling loop L2 (16 cm dia.)
  - text 7.8,3.5 small center: M
  - text 11,1.6 small center: coax to the receiver
```

</details>

- **L1 (main loop)** is φ2 mm copper wire formed into a loop 60 cm in diameter. The capacitors connect across the gap in the loop (at the top).
  **The main loop connects neither to the receiver nor to GND** (it is closed inside the blue frame)
- **The tuning capacitance** is C1 (180 pF) in parallel with "VC1 (polyvaricon 20–260 pF) in series with C2 (100 pF)".
  Making 230 pF with VC1 alone would leave only 3° of knob rotation to cover the 60 kHz bandwidth. Putting C2 in series
  shrinks VC1's effect to 17–72 pF, and with C1 raising the base, a total of 202–257 pF (estimate including 5 pF of stray) spreads
  **6.72–7.59 MHz** over half a turn (bandspread)
- **L2 (coupling loop)** is a loop of the same wire 16 cm in diameter. It sits inside the main loop on the side opposite the capacitors (bottom),
  in the same plane, with the wires brought within 5 mm of each other. It couples to the main loop only through the magnetic field (M); its two ends connect to the center conductor and shield of the coax
- "1/5 of the main loop" is often given as a guide for the coupling loop size, but that applies to low-loss transmitting loops.
  This loop has a loss of 0.45 Ω, so 1/5 (12 cm) gives only 21 Ω and an SWR of 2.6 (calculated value).
  **About 1/4, 16 cm**, was used to match 47 Ω

## Dimensions and assembly

| Part | Dimensions / material | Note |
| --- | --- | --- |
| main loop L1 | 1.89 m of φ2 mm copper wire formed into a loop 60 cm in diameter | fix it with cable ties to a hula hoop or a wooden cross. The shield of a coax such as `5D-2V` may be used (being thicker, L drops to 1.8 µH and about 270 pF of capacitance is needed; calculated value) |
| gap in the loop | 2 cm, at the top | both ends go into the capacitor box (a plastic case). This is the high-voltage side, so keep it away from hands and metal |
| coupling loop L2 | 50 cm of φ2 mm copper wire formed into a loop 16 cm in diameter | inside the bottom of the main loop. Wire spacing 5 mm. Fix it to the main loop with cable ties |
| coax | 50 Ω (RG-58 or `1.5D-2V`), 2–3 m | solder the center conductor and shield to the two ends of the coupling loop. SMA at the receiver end |
| support | wooden or plastic rod | stand the loop **upright so it can be turned by hand**. Do not pass a metal rod through the loop |

Stand the loop upright (its plane vertical). Laid flat, its axis points straight up and the null points in no horizontal direction.

## Instrument settings

### Looking at the tuning point with the LiteVNA64

Connect the coupling loop's coax to CH0 and measure **S11 only**. Do the calibration (SOL) at the end of the coax (where the coupling loop connects).

| Item | Setting | Reason |
| --- | --- | --- |
| sweep (searching) | 6–9 MHz, 401 points | first find where the dip is. The dip is about 20 kHz wide, so coarse points can miss it |
| sweep (reading) | 6.9–7.3 MHz, 401 points | 1 kHz per point. The dip is drawn with 20 or more points |
| traces | S11 SWR and Smith | read the tuning point at the bottom of the SWR, the coupling strength from the size of the Smith circle |
| markers | bottom of the SWR and both sides | read the frequency and SWR at the bottom, and the width |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/vna/07-small-loop.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
title: Fig. 2 S11 seen from the coupling loop (tuned to 7.1 MHz)
sweep: 6.9M-7.3M 401
dut:
  - series L 345n
  - shunt L 103n
  - shunt C 230.5p esr 0.45 esl 2077n
  - open
traces:
  - S11 swr 1
  - S11 smith
markers:
  - 7.076M
  - 7.105M
  - 7.135M
notes:
  - band 7.0M 7.2M: 7 MHz band
expect:
  - match: S11 SWR
    why: a loop off tune reflects almost everything. The scale was chosen to read around the bottom
```

</details>

- The model of Fig. 2 turns the two loops into a T equivalent circuit: L2 − M (345 nH) in series, M (103 nH) to GND,
  and from the same node to GND "L1 − M (2077 nH), C (230.5 pF) and a loss of 0.45 Ω in series"
- **The bottom of the SWR is 1.24 (7.105 MHz, marker 2)**. It is shifted a little above resonance (7.100 MHz) because the coupling loop's own inductance
  (0.45 µH, +j20 Ω) is cancelled by the capacitive part the loop shows a little above resonance
- The markers on both sides (7.076 MHz and 7.135 MHz) are **the points where the received power halves** (SWR 5.8). The width is 59 kHz
- Over most of the sweep the SWR is off the top of the 8 divisions (9 or more). That means a loop off tune reflects almost everything; read the line along the top edge of the figure as it is

### How to tune

1. Turn VC1 to bring the bottom of the SWR to the frequency you want to hear. For CW 7.015 MHz (7.000–7.030 MHz fits within the 59 kHz width);
   for shortwave broadcasting the frequency of the station. The bottom moves 59 kHz for about 14° of VC1 (estimate)
2. If the SWR at the bottom exceeds 2, correct the coupling. **If the Smith circle does not reach the center (R below 50 Ω), the coupling is too weak**, so
   bring the coupling loop closer to the main loop or make it larger. If the circle passes beyond the center (R high), move it away or make it smaller.
   The loss estimate (0.45 Ω) can move by about 2 times on the real thing, so this is fitted to the actual loop
3. Stand 1 m away from the loop when reading. A body close by shifts the tuning by a few tens of kHz
4. Reconnect the coax to the receiver (or tinySA). **Even at an SWR of 3 the mismatch loss is 1.2 dB**, which does not matter for receiving. Only the position of the bottom needs to be right

### Looking at the null with the tinySA Ultra

Connect the loop to the tinySA Ultra input and tune it to one shortwave broadcast station (7.260 MHz as an example).

| Item | Setting | Reason |
| --- | --- | --- |
| center / span | 7.26 MHz / 200 kHz | 3 times the width the loop passes (59 kHz). You can also see the drop outside the tuning |
| RBW | 3 kHz | separates the broadcast carrier from the noise lines (every 65 kHz) |
| reference level | −60 dBm | the carrier (−70 dBm) is one division from the top. Same as the figure of 6-2 |
| LNA | on | the loop output is small, so lower the instrument floor |

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/spectrum/07-small-loop-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Loop plane toward the noise source (noise maximum)
device: tinysa-ultra
unit: dBm
center: 7.26MHz
span: 200kHz
points: 450
rbw: 3kHz
lna: on
ref: -60dBm
signal:
  - sine 7.26MHz -70dBm
  - sine 7.215MHz -82dBm
  - sine 7.28MHz -78dBm
markers: [7.26M, 7.28M, 7.215M]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/spectrum/07-small-loop-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 Loop axis toward the noise source (null)
device: tinysa-ultra
unit: dBm
center: 7.26MHz
span: 200kHz
points: 450
rbw: 3kHz
lna: on
ref: -60dBm
signal:
  - sine 7.26MHz -70dBm
  - sine 7.215MHz -102dBm
  - sine 7.28MHz -98dBm
markers: [7.26M, 7.28M, 7.215M]
```

</details>

- Fig. 3 and Fig. 4 are **estimates**. The 7.260 MHz line is a broadcast carrier; as in 6-2, a strong station with a field of 50 dBµV/m (316 µV/m) is assumed.
  A lossless isotropic antenna would give −44.4 dBm; this loop, with a directivity of 1.5 times and an efficiency of −27.6 dB, gives **−70 dBm** (calculated value).
  That is almost the same as the wire of 6-2 (−71 dBm): making it a loop does not weaken the signal
- The lines at 7.215 MHz and 7.280 MHz are an example assuming harmonics (every 65 kHz) of a switching power supply in the room. Their strengths are assumed numbers and differ from house to house
- Turn the loop about its vertical axis and stop at the direction where the noise lines are smallest (Fig. 4). Then **the loop's axis points at the noise source**.
  Within 6° of the axis gives −20 dB (sin θ). On a real loop the imbalance between its left and right sides makes the null shallower; about 20 dB is a rough guide
- The broadcast line hardly changes. Waves returned by the ionosphere arrive from high angles, with their polarization and direction scrambled, so they do not fall into a sharp null.
  **The null works on noise that arrives horizontally from nearby**
- Connect the wire of 6-2 with the same settings and every station in 7.16–7.36 MHz lines up on the same screen (there is no tuning).
  With the loop only the region around the tuned station stands up, and stations 100 kHz away drop by 10 dB or more

## Values to check

Calculated values and estimates. **Not built on hardware (not measured).**

| Measure | Expected value |
| --- | --- |
| tuning range when turning VC1 (bottom of the SWR) | 6.72–7.59 MHz (assuming 5 pF of stray) |
| bottom of the SWR when tuned to 7.1 MHz | 1.24 (7.105 MHz). With a 16 cm coupling loop, 5 mm spacing and 0.45 Ω loss |
| width with SWR 2 or less | 20 kHz |
| width where the received power halves (between SWR 5.8) | 59 kHz (loaded Q about 108) |
| bottom of the SWR with a 12 cm (1/5) coupling loop | 2.6 (R = 21 Ω) |
| noise lines when turning the loop | maximum with the plane toward the source, about 20 dB lower with the axis toward it (twice per half turn) |
| broadcast lines when turning the loop | move only a few dB |
| level of a station with a field of 50 dBµV/m | −70 dBm (−71 dBm with the wire of 6-2) |

- If the bottom of the SWR only comes above 7.59 MHz, L1 is smaller than calculated (the loop is small or the wire thick). Change C1 to 220 pF
- If the bottom is shallow (SWR 3 or more) yet wide, the loss is large. Check the solder at VC1's terminals and the joints of the loop.
  Half the loop's loss is in the capacitors (Q assumed 400), so the contacts here decide the Q
- If the null is shallow, the shield of the coax is acting as an antenna (noise comes in along the shield).
  Fit 2–3 clamp-on ferrites to the coax, or run the coax straight down from directly below the loop

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| L1 | 1.89 m of φ2 mm copper wire (60 cm in diameter, 1 turn) | 2.18 µH (calculated value). Bare copper wire or IV wire |
| L2 | 50 cm of φ2 mm copper wire (16 cm in diameter, 1 turn) | 0.45 µH (calculated value) |
| VC1 | polyvaricon, single gang 260 pF | the kind for medium-wave radios (the same as in 01-circuits 9-2). Fit a knob |
| C1 | 180 pF ceramic (C0G / CH), marked 181 | raises the base of the tuning |
| C2 | 100 pF ceramic (C0G / CH), marked 101 | in series with VC1. Shrinks its effect |
| J1 | coax with an SMA plug, 2–3 m | 50 Ω |
| case | plastic case | holds VC1, C1, C2. Do not use a metal case (it shorts part of the loop) |
| ferrite | 2–3 clamp-on | fitted to the coax when the null is shallow |

- No power supply is needed (passive antenna)
- If parts with a large temperature coefficient (such as type B) are used for C1 and C2, the tuning shifts in sunlight. Choose C0G (CH)

## Verification with LTspice

This exercise is **outside the scope of SPICE**: the values it sets are only the inductance and mutual inductance that come from the shape of the loops, and the resonance equation,
with no part to run as a circuit. They were checked by arithmetic (Python). The deck is `sim/07-small-loop.py`
(the mutual inductance was integrated numerically with Neumann's formula).

<details><summary>Results table</summary>

| What is checked | Value in the text | Arithmetic | Verdict |
| --- | --- | --- | --- |
| L1, L2 | 2.18 µH, 0.45 µH | 2.180 µH, 0.449 µH | Agrees |
| C for 7.0 / 7.45 MHz | 237 pF / 209 pF | 237.1 pF / 209.3 pF | Agrees |
| tuning range (total C 202–257 pF) | 6.72–7.59 MHz | 6.72–7.59 MHz | Agrees |
| radiation resistance, wire resistance, capacitor loss | 0.78 mΩ, (total 0.45 Ω) | 0.78 mΩ, 0.206 Ω, 0.243 Ω (total 0.450 Ω) | Agrees |
| unloaded Q, efficiency | 216, −27.6 dB | 216, −27.6 dB | Agrees |
| M (16 cm, 5 mm spacing) and R at resonance | 103 nH, 47 Ω | 103.1 nH, 47.1 Ω | Agrees |
| bottom of the SWR, width at SWR 2, width at half power | 1.24 (7.105 MHz), 20 kHz, 59 kHz | 1.23 (7.1055 MHz; 1.24 in Fig. 2 with 1 kHz steps), 19.9 kHz, 58.9 kHz | Agrees |
| 12 cm coupling loop | 21 Ω, SWR 2.6 | 20.8 Ω, SWR 2.63 | Agrees |
| level of a 50 dBµV/m station | −70 dBm | −70.3 dBm | Agrees |
| sensitivity at 6° from the axis | −20 dB | −19.6 dB | Agrees |

</details>

Values left as estimates: the Q of the capacitors (assumed 400), the stray capacitance (5 pF), the depth of a real null, and the strength of the noise lines.
The wire resistance is a value from the skin depth (24.5 µm), and does not include the resistance of the joints.

## Sources

Original work. See also: [Loop antenna (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ループアンテナ),
[Loop antenna (Wikipedia)](https://en.wikipedia.org/wiki/Loop_antenna) (radiation resistance and figure-eight directivity of small loops),
[ITU-R Recommendation P.372 (Radio noise)](https://www.itu.int/rec/R-REC-P.372/en) (median of man-made noise),
[the specification in the tinySA wiki](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification) (RBW and LNA of the tinySA Ultra).
