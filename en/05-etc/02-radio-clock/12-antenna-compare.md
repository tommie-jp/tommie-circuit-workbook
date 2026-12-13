---
book: etc
chapter: 2
id: 2-12
title: Comparing antennas — effective height of a ferrite bar, an air-core loop and a long wire
tier: 300
source: 自作
board: BB
ja: 27a27c6c81e4714a72e66cf445578145c944234b
---

# 2-12 Comparing antennas — effective height of a ferrite bar, an air-core loop and a long wire

The receiver in [02-radio.md](02-radio.md) picked up 594 kHz with a ferrite bar. In this exercise we swap three antennas
onto the tuned circuit of the same receiver, estimate **which one picks up how strongly** with a single number (the effective height),
and compare them by measuring with a transmitting loop that makes a magnetic field of the same strength. Antennas split into "ones that pick up the magnetic field"
and "ones that pick up the electric field", and strength and quietness go in opposite directions.

| Antenna | Picks up | Size | Effective height h<sub>e</sub> (594 kHz, estimate) | Relative to the ferrite bar |
| --- | --- | --- | --- | --- |
| Ferrite bar (the one from 2-2) | Magnetic field | 8 cm × φ10 (φ is phi) mm, 60 turns | 1.95 mm | 0 dB |
| Four ferrite bars joined | Magnetic field | 32 cm × φ10 mm, 26 turns | 4.5 mm | +7.3 dB |
| Air-core loop | Magnetic field | 30 cm a side, 14 turns | 15.7 mm | +18.1 dB |
| Air-core loop | Magnetic field | 1 m a side, 7 turns | 86 mm | +32.9 dB |
| Long wire + earth | Electric field | 5 m of wire at 3 m height | about 2 m | about +60 dB (the coupling capacitor costs about 30 dB) |

**Among the magnetic antennas, area matters more than the µ (mu) of the ferrite.** The 30 cm loop beats the 8 cm bar by 18 dB, and joining four bars
gains only 7 dB. The electric-field wire is stronger again by orders of magnitude, but it needs an earth and picks up just as much noise from inverters and LED power supplies.
All the numbers are estimates (ferrite relative permeability µ<sub>i</sub> = 400 and 60 turns are assumptions), not measurements.

## Comparing by effective height

The EMF e that an antenna takes from a radio wave of electric field E (V/m) can be written e = h<sub>e</sub> × E using the **effective height** h<sub>e</sub> (m).
The effective height of a coil that picks up the magnetic field (loop or bar) is set by the number of turns N, the area of one turn A (m²), the wavelength λ (lambda, 505 m at 594 kHz)
and the **effective permeability** of the rod µ<sub>rod</sub> (1 for an air core).

```text
h_e = 2π N μ_rod A / λ
```

- **Ferrite bar**: µ<sub>rod</sub> is not the µ<sub>i</sub> of the material; it is set almost entirely by **length ÷ diameter (m)**.
  µ<sub>rod</sub> = µ<sub>i</sub> / (1 + N<sub>z</sub> (µ<sub>i</sub> − 1)), N<sub>z</sub> ≈ (ln 2m − 1) / m² (demagnetizing factor).
  At 8 cm × φ10 mm (m = 8), µ<sub>rod</sub> ≈ 33; at 16 cm, 83; at 24 cm, 134; at 32 cm, 179. Longer works better,
  levelling off toward µ<sub>i</sub> (400)
- **Air-core loop**: µ<sub>rod</sub> = 1, but A is large. Even the 0.785 cm² cross-section of φ10 mm times a µ<sub>rod</sub> of 33 is only 26 cm²,
  while a square 30 cm a side is 900 cm²
- **Keeping the tuning fixes the number of turns**: the tuned circuit of 2-2 has L1 ≈ 260 µH and VC1 ≈ 276 pF at 594 kHz. The inductance of one turn of a loop is
  L<sub>1</sub> ≈ (2 µ<sub>0</sub> a / π (π is pi)) (ln (a / r) − 0.774); for a side a = 30 cm and a wire radius r = 0.5 mm it is 1.35 µH.
  260 µH needs N = √(260 / 1.35) ≈ 14 turns. When joining bars raises µ<sub>rod</sub>, the turns are also cut to 1 / √(µ<sub>rod</sub>) to keep L,
  so the EMF grows only as the square root of µ<sub>rod</sub> (+4 dB for two joined, +7.3 dB for four)
- **Long wire**: the effective height of a vertical wire of height h is h / 2. The horizontal part acts as a top hat, so 5 m strung at 3 m height gives h<sub>e</sub> ≈ 2 m.
  That is 1,000 times the bar (+60 dB), but connecting it straight to the tuned circuit would crush the Q, so it goes in through a 10 pF coupling capacitor.
  The divider with VC1 (276 pF) gives 1 / 29 (−29 dB), and it is still 30 dB stronger than the magnetic antennas

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/graph/12-antenna-compare.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 1 Effective height at 594 kHz
x: Rod length or loop side cm log 5..200
y: Effective height mm log 1..3000
lines:
  Air-core loop mm: 1000*2*pi*sqrt(260u/(800n*(x/100)*(ln(x/100/0.5m)-0.774)))*(x/100)^2/505
  Joined 8 cm bars mm:
    - 8 1.95
    - 16 3.07
    - 24 3.91
    - 32 4.53
notes:
  - mark 8
  - mark 30
  - mark 100
  - level 2000mm
  - text 16 1400mm: 5 m wire (rough)
```

</details>

Fig. 1 shows that an air-core loop 30 cm a side has 8 times the effective height of the 8 cm ferrite bar.

- The horizontal axis is the rod length or the loop side, both logarithmic. The loop line is a formula drawn with the turns changed to keep L at 260 µH;
  it treats the turns as continuous, so the reading at 30 cm is 15.5 mm (15.7 mm when rounded to 14 turns). The bar points are the four of joined 8 cm bars, again with the turns that keep L.
  Readings between points (4.39 mm at 30 cm) are the line drawn between 24 cm and 32 cm
- The horizontal dashed line is the rough level of the long wire, 100 times above the two coil lines. Magnetic and electric antennas do not sit on the same axis

## Schematic

The tuned circuit is the left end of Fig. 1 in 2-2 (VC1, L1a, L1b, tap). The only things that change are what L1 is and, when the wire is used, C<sub>c</sub>.
The output tap goes to C1 (0.01 µF) of 2-2.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/12-antenna-compare-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Swapping 3 antennas on the tuned circuit
parts:
  ANT: antenna 1,1
  Cc: capacitor 2,1 4,1 10p l=$C_c$
  VC1: capacitor-var 5,1 5,5 l=$\mathrm{VC}_1$
  La: inductor 8,1 8,3 l=$L_{1a}$
  Lb: inductor 8,3 8,5 l=$L_{1b}$
  G1: ground 8,6
  OUT: port 11,3
wires:
  - 1,1 -- 2,1
  - 4,1 -- 8,1
  - 5,5 -- 8,5
  - 8,5 -- 8,6
  - 8,3 -- 11,3
notes:
  - text 8.6,2 small left: L1 (L1a plus L1b) about 260 µH
  - text 11.3,3.5 small left: To C1 of 2-2
  - text 1,6 small left: Remove Cc when the wire is not used
  - text 8,7 small center: With the wire, tie GND to a real earth
style:
  grid: off
  pitch: 1.2
```

</details>

In Fig. 2, L1 is either the bar's coil or the air-core loop, and the wire is coupled through Cc.

| Swap | L1 | C<sub>c</sub> | Earth |
| --- | --- | --- | --- |
| (a) Ferrite bar | The coil from 2-2 (8 cm × φ10 mm, about 60 turns, tap at 1 / 6) | None | Not needed |
| (b) Air-core loop | 14 turns of 0.5 mm UEW on a wooden frame 30 cm a side, tap at the 2nd turn from the start | None | Not needed |
| (c) Long wire | The coil from (a) as it is | 10 pF | Needed. Tie the receiver GND to an earth rod or a large piece of metal |

For the earth in (c), do not rely on water pipes, which are often plastic. Drive an earth rod into the garden or connect to a large piece of metal such as a steel shelf.
The AD3 connects to the PC over USB, so the PC case is also GND, but that alone is not enough.

### A transmitting loop that makes the same magnetic field

If you compare antennas on a broadcast, the signal strength changes with the time of day and the differences cannot be read. **Drive a small transmitting loop from W1 of the AD3
and make the same magnetic field at 1 m**, and you can compare indoors under the same conditions as often as you like.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/12-antenna-compare-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 TX loop drive (W1 via 220 Ω to a 1-turn 20 cm loop)
parts:
  W1: sine 2,1 2,3 l=$\mathrm{W1}$
  GW: ground 2,4
  R1: resistor 4,1 6,1 220 i=$I$
  LT: inductor 8,1 8,3 l=$L_T$
  GT: ground 8,4
wires:
  - 2,1 -- 4,1
  - 6,1 -- 8,1
  - 2,3 -- 2,4
  - 8,3 -- 8,4
notes:
  - text 8.6,2 small left: 1 turn, 20 cm diameter (0.68 µH)
```

</details>

- W1 is a 594 kHz sine wave with 2 V amplitude. 220 Ω sets the current to 9.1 mA<sub>p</sub>. The loop (0.68 µH, 2.5 Ω at 594 kHz)
  is negligible next to 220 Ω, so the current is set by the resistor alone
- On the axis of a loop of radius a = 10 cm, at distance r = 1 m, the field is B = µ<sub>0</sub> I a² / (2 (a² + r²)<sup>3/2</sup>) = **5.6 × 10<sup>−11</sup> T**.
  For a plane wave this corresponds to E = cB = **17 mV/m**, about the strength of a local medium-wave station received in a city
- 1 m is much closer than a wavelength (505 m), so this is a near magnetic field, not a radio wave, and it falls with the cube of distance. Going from 1 m to 2 m gives 1 / 8 (−18 dB).
  Set the distance with a tape measure and keep away from metal desks

## Wiring diagram

The receiver is Fig. 2 of 2-2 as it is; you only swap the three wires of the ferrite bar (TOP, TAP, GND) for the three of the loop,
so the receiver's wiring diagram is not drawn (see Fig. 2 of 2-2). What is drawn is the transmitting-loop side: one 220 Ω on one breadboard.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/12-antenna-compare.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 Driving the transmitting loop
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, GND]
  LT:
    type: device
    at: top
    label: TX loop 1 turn 20 cm
    pins: [1, 2]
  R1: resistor c4 c9 220
wires:
  - AD.W1 -- a4 yellow
  - AD.GND -- -t6 black
  - LT.1 -- a9 white
  - LT.2 -- -t12 black
```

</details>

- Just one 220 Ω on a half-size breadboard. GND is gathered on the top − rail (AD3 GND to column 6, loop end 2 to column 12). Yellow is W1, white goes to the loop, black is GND
- The transmitting loop is copper wire of about 1 mm bent into a ring 20 cm in diameter (63 cm around), with both ends to the breadboard. Hold the ring's shape with cardboard or PVC pipe
- Place the receiving antenna **on the axis** of the transmitting loop, 1 m away. On the axis the field is parallel to the axis, so **lay the ferrite bar along the axis**
  (pointing at the transmitting loop) and **set the air-core loop coaxial with, and facing, the transmitting loop**. This differs from the orientation for broadcast reception
  (bar at right angles to the station, loop edge-on to the station), so do not mix them up

## Instrument settings

**The instrument is the AD3.** 594 kHz is within the AD3 scope bandwidth (30 MHz), and the 1 MΩ input does not load the collector of Q1 (2.2 kΩ).
W1 can put out 594 kHz at 2 V. The tinySA is not used for the broadcast comparison (its 50 Ω input cannot be put on the tuned circuit).

| Channel | Where | What you see |
| --- | --- | --- |
| W1 | Column 4 of Fig. 4 | A 594 kHz sine wave of 2 V amplitude (driving the transmitting loop) |
| CH2 (green) | `b10` of Fig. 2 in 2-2 (collector of Q1) | A 594 kHz sine wave. Its amplitude changes when you swap antennas |
| CH1 (orange) | Top of the tuned circuit (`a3` in 2-2) | The tuned-circuit voltage. The probe's 10 pF or so detunes it, so touch it only while measuring and retune VC1 |

- Each time you swap antennas, turn VC1 to where CH2 is largest (the loop's L is a little larger at 265 µH, so VC1 sits a little shallower)
- **What you compare is the amplitude ratio (dB)**. You do not need to measure the receiver's gain itself
- When comparing on the broadcast (594 kHz), stop W1 and measure the three one after another at the same time of day. At night distant stations mix in and the amplitude wobbles, so measure in the daytime

The expected screen (a guess) is drawn with the scope fence. **The amplitudes are estimates (assuming tuned-circuit Q of 50, tap of 1 / 6 and Q1 gain of 60), not measurements.**

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/scope/12-antenna-compare.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 Q1 collector, TX loop at 1 m (guess)
time: 2us/div
trigger: ch2 rising 0V
ch1: sine 594kHz 16mV
ch2: sine 594kHz 132mV
measure: [vpp, freq]
```

</details>

In Fig. 5, ch1 is the ferrite bar and ch2 is the 30 cm loop.

- The EMF of the bar is e = 2πf N µ<sub>rod</sub> A B = 33 µV and that of the loop is 2πf N A B = 265 µV, a ratio of 8.1 (+18.1 dB).
  Times 50 in the tuned circuit, 1 / 6 at the tap and 60 in Q1 gives 16 mV and 132 mV (amplitude) at the collector
- If the measurement is off from 18 dB, check orientation and distance first, then the loop's Q (it drops if the wire is thin or the turns are packed tight)

## Values to look at

| Item | Value to look at | Basis |
| --- | --- | --- |
| Transmitting-loop current | 9.1 mA<sub>p</sub> (2 V across 220 Ω) | Fig. 3 |
| Field on the axis at 1 m | 5.6 × 10<sup>−11</sup> T (17 mV/m as E) | Calculation |
| VC1 at tuning | 276 pF (L1 = 260 µH) | Calculation (same as 2-2) |
| CH2: bar → 30 cm loop | +18 dB (8 times). Estimated amplitude 16 mV → 132 mV | Fig. 5 |
| CH2: 8 cm bar → two joined, 16 cm | +4 dB (with turns cut from 60 to 38 to keep L) | Calculation |
| CH2: 8 cm bar → two bundled side by side | +1 dB (no real effect) | Calculation |
| Null depth (turning the antenna 90°) | 30 dB or more for the loop, about 20 dB for the bar (guess) | Difference in electric-field pickup |
| Noise floor (CH2 spectrum at a frequency with no broadcast) | Rises 10 to 20 dB with the wire only (guess) | Electric antennas pick up noise too |
| Long wire (broadcast at 594 kHz) | 20 to 30 dB stronger than the magnetic antennas (guess; cannot be measured with the transmitting loop) | Effective height of 2 m and the Cc divider |

The null is with the loop's face square to the station (the transmitting loop) and with the bar's axis at right angles to the station. Record the angle where the amplitude is smallest and its difference (dB) from the largest.

## How to build it, and cautions

- **Air-core loop**: wind 14 turns of 0.5 mm UEW **3 mm apart** on a wooden frame 30 cm a side (with grooves cut at the corners). The spacing
  reduces the capacitance between turns and raises the Q. Bring out a tap at the 2nd turn from the start (equivalent to the 1 / 6 of the 2-2 bar),
  and make the start GND and the end TOP. When it is done, measure L with the AD3 network analyzer or the method of 7-5 in 03-nanovna, and
  if it is more than 10 % off 260 µH, add or remove a turn
- **Joining ferrite bars**: make the end faces flat, butt them tightly, and fix them with heat-shrink tubing. A 0.1 mm gap loses only 5 % of the flux
  (−0.2 dB), but 0.5 mm loses 21 % (−1 dB). Use only a thin layer of adhesive. **Join them end to end; do not bundle them**
  (bundling two gives only +1 dB). Put one coil at the middle of the whole rod
- **If you use several coils, put them in series and in the same direction**. In opposite directions they cancel and the signal almost vanishes. After connecting, measure L
  and choose the direction that gives more than one coil alone. In parallel, a slight difference in L drives a circulating current that lowers the Q
- **Long wire**: string 5 to 10 m of insulated wire outside the window or across the room diagonally. It does not work without an earth. Disconnect it if there is any sign of lightning
- Magnetic loops detune when hands or metal come close. Make the frame of wood or PVC, and keep it at least 50 cm from metal shelves
- For long-distance reception the limit is often set by external noise: making the antenna 20 dB bigger also raises the noise by 20 dB.
  Even so, a simple receiver like 2-2 is limited by first-stage sensitivity, so you notice a difference in volume and in how easy stations are to tune

## Parts

| Part | Value | Notes |
| --- | --- | --- |
| R1 | 220 Ω | Sets the transmitting-loop current |
| L<sub>T</sub> | 1 turn of 1 mm copper wire, φ20 cm | Transmitting loop. 0.68 µH (calculated) |
| L1 (air-core loop) | 14 turns of 0.5 mm UEW, 30 cm a side | 265 µH (calculated). Tap at the 2nd turn |
| L1 (ferrite bar) | The coil from 2-2 | 8 cm × φ10 mm, about 60 turns |
| C<sub>c</sub> | 10 pF | Coupling for the long wire (ceramic) |
| ANT | 5 to 10 m of insulated wire | Long wire. Used together with an earth |
| Receiver | Fig. 2 of 2-2 | Includes VC1 365 pF. Power from V+ of the AD3 (5 V) |

## Checking with LTspice

With `sim/12-antenna-compare.cir` we ran an AC analysis of the tuned circuit (L = 260 µH, C = 276 pF, coil loss 9.7 Ω, next-stage load 97 kΩ) with an EMF in series,
plus the arithmetic of the numbers in the text (`.meas PARAM`). These are not measurements.

<details><summary>Results table</summary>

| Item | Figure in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Tuned-circuit resonance | 594 kHz (C = 276 pF) | 594.09 kHz, C = 276.1 pF | Matches |
| Resonant magnification (Q) and bandwidth | 50 times | 50.0 times, bandwidth 11.9 kHz | Matches |
| λ (594 kHz) | 505 m | 504.7 m | Matches |
| µ<sub>rod</sub> (8, 16, 24, 32 cm) | 33, 83, 134, 179 | 33.2, 82.6, 133.8, 179.3 | Matches |
| Effective height: 8 cm bar, four joined | 1.95 mm, 4.5 mm (+7.3 dB) | 1.947 mm, 4.526 mm (+7.33 dB) | Matches |
| Two and four bundled | +1 dB, +2.4 dB | +1.08 dB, +2.37 dB | Matches |
| L of one loop turn, number of turns | 1.35 µH, 14 turns (265 µH) | 1.350 µH, 13.9 turns (264.5 µH at 14 turns) | Matches |
| Effective height: 30 cm and 1 m loops | 15.7 mm (+18.1 dB), 86 mm (+32.9 dB) | 15.69 mm (+18.12 dB), 85.9 mm (+32.89 dB) | Matches |
| Transmitting loop: current, field, as E, L | 9.1 mA, 5.6 × 10<sup>−11</sup> T, 17 mV/m, 0.68 µH | 9.09 mA, 5.63 × 10<sup>−11</sup> T, 16.9 mV/m, 0.676 µH | Matches |
| EMF: bar, loop | 33 µV, 265 µV | 32.9 µV, 264.6 µV | Matches |
| Q1 collector (Q 50, tap 1 / 6, gain 60) | 16 mV, 132 mV | 16.4 mV, 132.3 mV | Matches |
| Joint gap (16 cm): 0.1 mm, 0.5 mm | µ<sub>rod</sub> 83 → 79, 66 | 78.5, 65.6 | Matches |

</details>

## Sources

Original work. See also: [Bar antenna (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バーアンテナ),
[Loop antenna (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ループアンテナ),
[The Ferrite Rod Antenna (Scots Guide to Electronics, St Andrews)](https://www.st-andrews.ac.uk/~www_pa/Scots_Guide/RadCom/part7/page5.html),
[Relative Effective Permeability (loop-antennas)](https://loop-antennas.readthedocs.io/en/latest/magnetic-core-loops/relative-effective-permeability.html).
