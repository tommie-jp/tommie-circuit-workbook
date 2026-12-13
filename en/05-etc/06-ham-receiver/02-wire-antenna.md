---
book: etc
chapter: 6
id: 6-2
title: First antenna — checking a 5 m indoor wire and a counterpoise with the tinySA
tier: 300
source: 自作
board: —
ja: d13e6bd5f0ab4f3f3f3cc36df24ed40c78c62a0c
---

# 6-2 First antenna — checking a 5 m indoor wire and a counterpoise with the tinySA

Before building the receiver, first check **whether the antenna works**. This is so that when the receiver stays silent, you can tell whether the cause is the antenna or the circuit.
It takes out only the antenna, the leftmost block of the block diagram of [6-1](01-block.md).

Only two wires are used. One is strung 5 m across the room (the **wire**), and the other, of the same length, runs along the floor
(the **counterpoise**, a return-path wire that stands in for the earth). Connect these directly to the input of the **tinySA Ultra** (a palm-sized spectrum analyzer);
it passes if the following two things are seen.

- The carriers of **shortwave broadcasting** at 7.2–7.45 MHz (the 41 m band, full of strong AM stations) stand up as lines
- Connecting the antenna **raises the noise floor above that of the instrument alone**

The second is the important sign. On shortwave, the noise from the sky and the noise of the town (external noise) is much larger than the noise inside the receiver.
If the floor rises, the antenna delivers external noise larger than the receiver noise. From there on, making the antenna bigger only
raises signal and noise together, and what you hear changes little. Judge **whether 5 m indoors is enough** by this rise of the floor.

> [!WARNING]
> String the wire **indoors**. Outdoors there is the danger of induced lightning and of touching power lines (outdoor antennas are in Chapter 8).
> Even indoors, a wire rubbed on a synthetic floor or curtain collects static. **Before connecting it to the instrument, touch the end of the wire
> once to the counterpoise (the GND side of the instrument) to discharge it** ([03-nanovna 0-4](../../03-nanovna/00-tools/04-esd-antenna-discharge.md)).
> This exercise only receives and does not transmit.

## The electrical picture of a 5 m wire

The wavelength λ (lambda) at 7.1 MHz is 42.2 m, and a quarter of it is 10.6 m. A vertical wire resonates at a length of λ/4,
where the reactance vanishes and it looks like a resistance of a few tens of Ω. **5 m is less than half of that, so it is below resonance and
looks like a small capacitor** (capacitive). Estimated with the formulas for a single-wire monopole (one wire working against the earth), it comes out as follows
(calculated values; wire diameter 0.5 mm, the ideal of a straight vertical wire).

| Quantity | Value (7.1 MHz, estimate) | How it is found |
| --- | --- | --- |
| electrical length | 42.6° (resonance is 90°) | 360° × 5 m ÷ 42.2 m |
| reactance | −626 Ω (capacitive) | −Z<sub>0</sub> ÷ tan (electrical length). Z<sub>0</sub> = 60 × (ln (2h ÷ a) − 1) = 576 Ω |
| equivalent capacitance C<sub>a</sub> | 36 pF | the capacitance that is −626 Ω at 7.1 MHz |
| radiation resistance R<sub>r</sub> | 5.5 Ω | 40π² × (h ÷ λ)². π is pi |
| effective height h<sub>e</sub> | 2.5 m | h ÷ 2 for a short vertical wire (as in [2-12](../02-radio-clock/12-antenna-compare.md)) |

The effective height is the length that sets the EMF e taken from a field E (V/m) by e = h<sub>e</sub> × E.
For a broadcast with a field of 50 dBµV/m (316 µV/m), e = 2.5 m × 316 µV/m = 791 µV.

In a real room the wire is strung slanting or in an L, and is close to walls and ceiling. Take the numbers above as an order-of-magnitude guide, which can move by ±6 dB.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/02-wire-antenna-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 5 m wire and counterpoise into the tinySA
parts:
  ANT1: antenna 3,2
  U1:
    type: device
    at: 7,4
    label: tinySA Ultra
    pins: [RF, GND]
  CP: port 2,6
wires:
  - 3,2 -- 3,4 -- U1.RF
  - U1.GND -| 5,6 -- 2,6
notes:
  - text 3.3,2.2 blue: wire 5 m (by the window)
  - text 2,6.6 blue: counterpoise 5 m (along the floor)
style:
  pitch: 1.2
```

</details>

- **ANT1 (wire)** goes to the tinySA input (the center conductor of the SMA). Use the normal-mode input (100 kHz–800 MHz)
- **CP (counterpoise)** goes to the shell of the SMA (GND). Its far end connects to nothing; run it along the floor with its insulation on
- Between the SMA and the wires, use an SMA male to alligator clip cable, or an SMA-BNC adapter and a BNC-to-terminal (screw terminal) adapter.
  At 7 MHz the few cm of these adapters do not matter
- No matching circuit is inserted. The tuned circuit for connecting to the receiver is made in [6-3](03-input-tuning.md)

**Equivalent circuit.** The antenna can be replaced by "an EMF e with R<sub>r</sub> and C<sub>a</sub> in series". The instrument input is 50 Ω.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/02-wire-antenna-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Equivalent circuit (7.1MHz, estimate)
parts:
  V1: sine 2,6 2,2 l=e
  R1: resistor 2,2 4.5,2 5.5 l=Rr
  C1: capacitor 4.5,2 7,2 36p l=Ca
  C2: capacitor 7,6 9.5,6 20p l=Cret
  R2: resistor 9.5,2 9.5,6 50 l=RL
  G1: ground 2,7
wires:
  - 7,2 -- 9.5,2
  - 2,6 -- 7,6
  - 2,6 -- 2,7
notes:
  - box 1.2,1.4 7.6,5 blue
  - text 3,3.8 blue: antenna (5 m wire)
  - text 8,1.2 blue: tinySA input
  - text 5.5,7.2 blue: return path without counterpoise
style:
  pitch: 1.2
```

</details>

- Fig. 2 is an equivalent circuit; R<sub>r</sub> 5.5 Ω and C<sub>a</sub> 36 pF are not parts (they are not bought and fitted, so they are not rounded to E24)
- **With the counterpoise**, take C<sub>ret</sub> as a short. The voltage across 50 Ω is e × 50 ÷ |55.5 − j626| = e × 0.080 (**−22.0 dB**).
  The 626 Ω reactance of the antenna takes most of the EMF
- **Without the counterpoise**, the current's return path is only the capacitance between the instrument case and the things around it. Assuming this is 20 pF
  (a rough guide for a palm-sized metal box), the reactance grows by −1121 Ω and the output voltage is e × 0.029 (−30.9 dB). **It drops by about 9 dB**
- Besides dropping, **the reading changes every time you hold the instrument or plug in a USB cable**, because your body or the PC joins the return path.
  The counterpoise fixes the return path to one wire and steadies the reading
- Compared with the matched ideal (taking all the power with only R<sub>r</sub> as the source), the direct connection loses 25.5 dB.
  If the floor still rises it is enough — that is how this exercise checks

**No wiring diagram is included.** There is no board to build (only two wires and the instrument).
**No Analog Discovery 3 or oscilloscope figure is included either.** The signal at the input is a few tens of µV and is buried, invisible, in the noise of the AD3 Scope (in the mV range).
This exercise looks at the size per frequency, so the instrument is the tinySA and the figure is a spectrum.

## An example of stringing it — upstairs in a wooden apartment

String the wire as an inverted L, away from metal and noise sources (lights, chargers, power cords). Run the counterpoise along the floor to a different wall from the wire, and do not coil any surplus. An example with dimensions in a 6-tatami room is split off into [Side note: an example of stringing for 6-2 (in Japanese)](../../../05-etc/06-ham-receiver/02-room-example/README.md).

## Instrument settings

Run the tinySA Ultra **on its battery and unplug the USB cable**. Connected to a PC, the PC noise comes in through GND, and the PC itself also becomes a return path.

| Item | Setting | Reason |
| --- | --- | --- |
| start / stop | 7.0 MHz / 7.5 MHz | the amateur 7 MHz band (7.0–7.2 MHz) and the 41 m broadcast band (7.2–7.45 MHz) fit on one screen |
| points | 450 | 1 point = about 1.1 kHz. Finer than the RBW |
| RBW | 3 kHz | broadcasts sit every 5 kHz, so neighboring stations separate. The floor is 10 dB lower than with an RBW of 30 kHz |
| LNA | on | lowers the instrument floor by 16–20 dB to bring external noise above the instrument noise |
| attenuation (ATT) | 0 dB | the signal is small. Attenuation raises the floor by that much |
| reference level (REF) | −60 dBm | the strongest station (around −71 dBm) is one division from the top |
| vertical scale | 10 dB/div | default |
| markers | 1–3 on tall lines (shortwave broadcasts), 4 where there is no line (7.1 MHz) | 1–3 read the broadcast strength, 4 reads the noise floor |

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/spectrum/02-wire-antenna.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 41 m band at night (estimate, example lines)
device: tinysa-ultra
unit: dBm
sweep: 7.0M-7.5M 450
rbw: 3kHz
lna: on
ref: -60dBm
signal:
  - sine 7.26MHz -71dBm
  - sine 7.325MHz -81dBm
  - sine 7.41MHz -76dBm
markers:
  - 7.26M: strong (example)
  - 7.325M: weaker (example)
  - 7.41M: medium (example)
  - 7.1M: no station (floor)
```

</details>

Markers 1–3 of Fig. 3 **do not point to real stations**. They are examples of shortwave broadcast lines standing in the 41 m band at night; the frequencies and strengths are assumed
(fields of 50, 40 and 45 dBµV/m). Shortwave stations change frequency every season and swap with the time of day, so on your own screen a different number of lines stands in different places.
On your own screen, put 1–3 on tall lines and 4 where no line stands. The labels were added for explanation and do not appear on the tinySA screen.

- Fig. 3 is an **estimate**, not a measurement. There are not necessarily 3 lines. At night there may be 10 or more, and by day not a single one
- Broadcast lines stand at multiples of 5 kHz (7.260 MHz and so on). 7.0–7.2 MHz is the amateur radio band, where no broadcast lines stand.
  Lines seen here are CW or SSB contacts, which come and go
- The floor in the figure (−132 dBm at marker 4) is the **floor of the instrument alone** (the value with the antenna removed; calculated with an LNA gain of 20 dB).
  With the antenna connected, the floor should rise to around −116 dBm in the table below. The figure does not draw the external noise
- Broadcast lines rise and fall slowly with a period of a few seconds to a few tens of seconds (fading). Take the higher reading over several sweeps

## Values to check

**Not built on hardware (not measured).** The table below is an estimate from the equivalent circuit of Fig. 2 and the median of external-noise statistics.

| Measure | Expected value (estimate) | Basis |
| --- | --- | --- |
| floor of the instrument alone (antenna removed, RBW 3 kHz, LNA on) | −128 to −132 dBm | −102 dBm (RBW 30 kHz) − 10 dB − LNA 16–20 dB |
| floor with the antenna connected (7.1 MHz, no station) | around −116 dBm (residential area) | median of man-made noise (−90.3 dBm) − loss of the direct connection 25.5 dB |
| **rise of the floor** | **10 dB or more** | the difference of the two above. This is the sign that it passes |
| strong broadcast (field 50 dBµV/m) | −71 dBm | e = 791 µV, 63 µV across 50 Ω |
| weaker broadcast (field 40 dBµV/m) | −81 dBm | if the field drops by 10 dB, the reading drops by 10 dB |
| remove the counterpoise | broadcast lines drop by about 9 dB and change when a hand comes near | assumption of a 20 pF return path |

- If the floor does not rise even 3 dB, the antenna is not enough or is not connected. Check the alligator clip contact and the stripped end of the wire
- If the floor is above −100 dBm, it is picking up **indoor noise**, not external noise (next section)
- With a strong medium-wave station nearby, the LNA may saturate and show lines that do not exist. A line that disappears when you turn off the LNA was made inside the instrument
  ([03-nanovna 11-3](../../03-nanovna/11-spectrum-analyzer/03-noise-floor-attenuator.md))

## Things to try

**With and without the counterpoise.** Disconnect the counterpoise from the SMA shell and compare the heights of the broadcast lines. Then grip the instrument by hand.
Only without the counterpoise do the lines rise when you grip it (your body becomes the return path).

**By the window and at the back of the room.** Compare the broadcast lines and the floor with the wire on the wall with the window and on the wall at the back of the room.
In a wooden building the difference is small. In a reinforced-concrete building the walls weaken radio waves by 10–20 dB (rough guide), so by the window is better. If the broadcast lines drop and the floor does not change,
that floor is indoor noise.

**Telling indoor noise apart.** Noise from switching power supplies (chargers, LED lights, PCs, routers) can be told from broadcasts by the following 3 points.

| How to tell | Broadcast | Switching power supply noise |
| --- | --- | --- |
| arrangement | one line each at multiples of 5 kHz | peaks evenly spaced every few tens of kHz, or a raised band |
| change over time | rises and falls slowly over a few seconds to a few tens of seconds | constant, or changes shape with the device's load |
| switching off the device | no change | disappears |

Switch off suspect devices one at a time and look for the one that lowers the floor. Just moving the wire 1 m or more away from that device and its power cord also lowers it.

**Day and night.** Shortwave reaches far by reflecting off the ionosphere high above. By day a low layer (the D layer) absorbs 7 MHz, so distant broadcasts are weak and
what you hear are domestic and nearby stations a few hundred km away. After sunset the absorption vanishes and distant broadcasts line up in the 41 m band.
**If you use broadcasts as the test signal, evening to night is the surest**; by day not a single line may stand (this is not an antenna fault).
If you check by day, look at the rise of the floor instead.

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| ANT1 | vinyl-insulated wire, 5 m | solid or stranded. Conductor diameter about 0.5 mm (AWG 24). Strip 1 cm only at the instrument end; leave the far end insulated |
| CP | the same wire, 5 m | runs along the floor. Do not leave it coiled (it becomes a coil) |
| U1 | tinySA Ultra ZS405 | run on battery. Normal-mode input |
| adapter | SMA male to alligator clip cable | or an SMA-BNC adapter and a BNC-to-terminal adapter |

- The only power is the instrument's battery (there is no circuit, so 5 V is not used either)
- These two wires are used as they are with the receiver of [6-5](05-direct-conversion.md)

## Verification with LTspice

This exercise is **outside the scope of SPICE**: the values it sets are only the monopole formulas (reactance, radiation resistance, effective height) and an R and C series divider.
They were checked by arithmetic (Python). The script is `sim/02-wire-antenna.py`.

<details><summary>Results table</summary>

| What is checked | Value in the text | Arithmetic | Verdict |
| --- | --- | --- | --- |
| wavelength and λ/4 | 42.2 m, 10.6 m | 42.22 m, 10.56 m | Agrees |
| electrical length, Z<sub>0</sub>, reactance | 42.6°, 576 Ω, −626 Ω | 42.6°, 576 Ω, −626 Ω | Agrees |
| equivalent capacitance, radiation resistance | 36 pF, 5.5 Ω | 35.8 pF, 5.54 Ω | Agrees |
| divider into 50 Ω (with / without counterpoise) | −22.0 dB / −30.9 dB (difference about 9 dB) | −22.0 dB / −30.9 dB (difference −8.9 dB) | Agrees |
| loss compared with matching | 25.5 dB | −25.5 dB | Agrees |
| readings for 50 and 40 dBµV/m | −71, −81 dBm | −71.0, −81.0 dBm | Agrees |
| external noise in a residential area (RBW 3 kHz, at the input) | around −116 dBm | −115.8 dBm (available noise −90.3 dBm) | Agrees |
| instrument floor (RBW 3 kHz, LNA on) | −128 to −132 dBm | −128.0 dBm (16 dB), −132.0 dBm (20 dB) | Agrees |

</details>

Not checked: the impedance of a real wire strung slanting indoors, the return-path capacitance (20 pF is an assumption), the field strength of broadcasts (50 dBµV/m is an example),
the attenuation of the building, and the noise at the real location (it departs by ±10 dB from the statistical median). All are values to measure and rewrite.

## Sources

Original work. The median of external noise (the man-made noise formula F<sub>a</sub> = c − d log f; for residential areas c = 72.5, d = 27.7) is from
[ITU-R Recommendation P.372 (Radio noise)](https://www.itu.int/rec/R-REC-P.372/en),
and the floor and LNA of the tinySA Ultra are from [the specification in the tinySA wiki](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification).

See also: [Shortwave broadcasting (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E7%9F%AD%E6%B3%A2%E6%94%BE%E9%80%81),
[Ionosphere (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E9%9B%BB%E9%9B%A2%E5%B1%A4),
[Counterpoise (ground system) (Wikipedia)](https://en.wikipedia.org/wiki/Counterpoise_(ground_system)),
[Antenna effective length (Wikipedia)](https://en.wikipedia.org/wiki/Antenna_effective_length)
