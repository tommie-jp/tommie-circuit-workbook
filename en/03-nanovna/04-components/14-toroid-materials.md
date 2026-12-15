---
book: nanovna
chapter: 4
id: 4-14
title: Comparing Toroidal Core Materials
tier: 100
source: 自作
board: PF
device: H4
ja: 738ec8a4ae708bb652bb42d4998986001bed97f9
---

# 4-14 Comparing Toroidal Core Materials

Even with the same size and the same number of turns, the **material** of a toroidal core changes the inductance by a factor of nearly 100,
and the usable frequencies change too. Wind the same 10 turns on 3 kinds of 9.5 mm outer diameter core — ferrite **#43**, ferrite
**#61** and iron powder (carbonyl iron) **#2** — and read and compare R and X with the series fixture of 3-1.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## Schematic

As in 4-4, plug it into the series fixture of 3-1, terminate the CH1 side with a Short, and measure it as a one-port Z.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/14-toroid-materials.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Toroidal coil in the series fixture (Short on CH1)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 6,2
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,1.5 center: 10 turns
```

</details>

| Core | Material | Initial permeability µi (mu) | A<sub>L</sub> (manufacturer's table) | L for 10 turns (calculated value) | Rough guide to use |
| --- | --- | --- | --- | --- | --- |
| FT37-43 | ferrite #43 | 800 | 350 nH/turn² | 35 µH | wideband transformers, noise suppression (large loss) |
| FT37-61 | ferrite #61 | 125 | 55 nH/turn² | 5.5 µH | coils and transformers from a few MHz to a little over ten MHz |
| T37-2 | iron powder #2 | 10 | 4.0 nH/turn² | 0.40 µH | tuning coils for 1–30 MHz (high Q) |

L = A<sub>L</sub> × turns². The winding is 10 turns of 0.4 mm polyurethane wire (passed through the hole of the core 10 times).
Hand-wound.

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/14-toroid-materials.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Toroidal coil in the series fixture (as in 3-1)
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  L1: inductor/toroid f10 i10 FT37-43 10t
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

- L1 in the figure has the shape of a coil wound on a toroidal core, an example of 10 turns on an FT37-43 (from the value `FT37-43 10t`, `check` gives a notice of the rough guide L = AL × turns² = 35 µH.
  For the other 2 cores, change the part number). In practice, lay the core flat on the perfboard and plug the two ends of the winding into f10 and i10
- Make the lead-out length of the winding the same for the 3 cores. A difference in lead-out length becomes
  a difference in inductance directly (4-7)

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 100 kHz–30 MHz |
| Points | 301 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | \|Z\| of S11 (logarithmic). Plug a Short into the SMA on the CH1 side to make it one-port |
| Model assumptions | L from A<sub>L</sub>. The winding resistance of 0.1 Ω and the capacitance between turns of 2 pF are estimated to be the same for all 3. **Core loss is not included** |

Line up the 3 with the same settings.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/14-toroid-materials-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100k-30M 301
title: Fig. 3 FT37-43 (35 µH) — self-resonance at 19 MHz
dut:
  - series L 35u esr 0.1 cp 2p
  - short
traces:
  - S11 z
markers:
  - 1M
  - 10M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/14-toroid-materials-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100k-30M 301
title: Fig. 4 FT37-61 (5.5 µH) — |Z| at 1 MHz about 1/6 of FT37-43
dut:
  - series L 5.5u esr 0.1 cp 2p
  - short
traces:
  - S11 z
markers:
  - 1M
  - 10M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/14-toroid-materials-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100k-30M 301
title: Fig. 5 T37-2 (0.40 µH) — |Z| at 1 MHz about 1/90 of FT37-43
dut:
  - series L 0.4u esr 0.1 cp 2p
  - short
traces:
  - S11 z
markers:
  - 1M
  - 10M
```

</details>

## Values to check

Calculated values (from the model).

| Core | \|Z\| at 1 MHz | \|Z\| at 10 MHz | Self-resonance (with 2 pF) |
| --- | --- | --- | --- |
| FT37-43 | 220.5 Ω | 3.04 kΩ | 19.0 MHz |
| FT37-61 | 34.6 Ω | 361.3 Ω | 48.0 MHz |
| T37-2 | 2.5 Ω | 25.2 Ω | 178 MHz (outside the sweep) |

What this shows:

- **Even with the same 10 turns, L differs by a factor of about 90, 35 µH against 0.40 µH** (close to the µi ratio of 80). Tuning coils for high frequencies,
  which need only a small L, use iron powder; wideband transformers (4-10) and noise suppression, which need a large L, use ferrite
- **The R of a real part is quite different from the model.** In #43 the core loss grows above a few MHz,
  and R increases until it is level with X (the same mechanism as the ferrite bead of 4-5). #61 keeps R small up to higher
  frequencies than that, and #2 keeps R small up to 30 MHz. **Reading and comparing R is the main point of this
  exercise** — the departure from the dashed line (no loss) is the loss of the material
- Comparing by Q = X / R shows in numbers why iron powder is used for tuning coils. Add R to the table
  and work out Q

## Verification with LTspice

In `sim/14-toroid-materials.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | \|Z\| | 220.5 Ω | 220.5 Ω | Agrees |
| Fig. 3 | 10 MHz | \|Z\| | 3.04 kΩ | 3.04 kΩ | Agrees |
| Fig. 4 | 1 MHz | \|Z\| | 34.6 Ω | 34.6 Ω | Agrees |
| Fig. 4 | 10 MHz | \|Z\| | 361.3 Ω | 361.3 Ω | Agrees |
| Fig. 5 | 1 MHz | \|Z\| | 2.5 Ω | 2.52 Ω | Agrees |
| Fig. 5 | 10 MHz | \|Z\| | 25.2 Ω | 25.2 Ω | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

Original work. A<sub>L</sub> and the initial permeability are the values in the toroidal core manufacturer's table (ferrite #43 and #61,
iron powder #2, 0.375 inch outer diameter). The uses are summarized from the recommended frequencies in the same table, as a rough guide.

See also: [Ferrite core (Wikipedia)](https://en.wikipedia.org/wiki/Ferrite_core), [Toroidal inductors and transformers (Wikipedia)](https://en.wikipedia.org/wiki/Toroidal_inductors_and_transformers)
