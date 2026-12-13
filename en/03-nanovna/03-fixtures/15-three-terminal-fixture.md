---
book: nanovna
chapter: 3
id: 3-15
title: Fixture for Three-Terminal Parts (Transistors, SAW)
tier: 200
source: 自作
board: PF
device: H4
ja: f88774df0be7eb81dde326160860d81ad6afc9bf
---

# 3-15 Fixture for Three-Terminal Parts (Transistors, SAW)

Some parts, such as a transistor (B, C, E) or a SAW filter or ceramic filter (IN, GND, OUT),
**have three pins, and the input and the output share one of them**. In the fixture, that common pin
(the emitter or GND pin) is dropped to GND. The inductance Lg of this wire carries **both** the input current and the output current.
The voltage across Lg leaks straight from the input to the output, and turns the out-of-band attenuation of the part, or
the reverse leakage of a transistor (S12), into a value of the fixture instead of a value of the part.

In this exercise, build a fixture with a short run from the common pin to GND and compare it with a long one. The part is modeled as
a SAW filter out of band: the input and output electrodes each connect to the common pin only through 2 pF (capacitance, an assumption),
so **if Lg is 0, nothing leaks from the input to the output**. All the leakage you see is therefore the fault of the fixture.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/15-three-terminal-fixture.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Three-terminal fixture (common pin wire Lg)
parts:
  J1: sma 1,2 mirror CH0
  U1:
    type: ic3
    at: 5,2
    label: DUT
    pins: [IN, COM, OUT]
  J2: sma 9,2 CH1
  G1: ground 1,3
  G2: ground 5,4
  G3: ground 9,3
wires:
  - J1.1 -- U1.IN
  - U1.OUT -- J2.1
  - U1.COM -- 5,4
  - J1.2 -- 1,3
  - J2.2 -- 9,3
notes:
  - text 5.2,3.4 blue left: Lg
```

</details>

- U1 is the three-terminal part measured. For a SAW it is IN, GND, OUT; for a transistor (common emitter) it is B, E, C
- The blue Lg is the inductance of the wire from the common pin to the GND wire (the figure draws only the wire). It is 2 nH with the build of Fig. 2, and
  10 nH if the pin goes down 3 holes before turning to the GND bus as in Fig. 2 of 4-12 (both rough guides)

**The model of a SAW out of band** (the `dut:` of Fig. 3 and Fig. 4): the 2 pF of the input electrode (series) → Lg (shunt to GND) →
the 2 pF of the output electrode (series). The output 2 pF picks up the voltage that the input current through Lg makes.

## Parts

| Part | Value, type | Note |
| --- | --- | --- |
| Perfboard | 5×7 cm, 1.6 mm thick, FR-4 | the same board as 3-1 |
| J1, J2 | edge SMA (female) | CH0 (input) on the left, CH1 (output) on the right |
| U1 | the three-terminal part measured | common pin in the middle (l10) |
| GND wire | tinned wire 0.6 mm | runs along row 11 from column 0 to column Y and joins the shells of both SMA connectors |

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/15-three-terminal-fixture.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  h: 1.6mm
  material: FR-4
  silk: board
  slots: on
title: Fig. 2 Three-terminal fixture (common pin to GND in 1 hole)
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  U1: ic3 k10 l10 m10 DUT
wires:
  - a10 -- k10
  - m10 -- x10
  - l10 -- l11 black
  - 011 -- l11 black
  - l11 -- y11 black
```

</details>

- **Drop the common pin (l10) to the GND wire at l11, right above it**. Cut the pin 3 mm from the board.
  This is most of Lg: a 2.54 mm wire and a 3 mm pin give about 1.6 nH (the empirical formula of 8-3, a rough guide)
- The GND wire runs as one wire along row 11 to the shells of the left and right SMA connectors. The return paths of the input and of the output
  part at l11 and share no path
- The input wire (a10–k10) and the output wire (m10–x10) are in a straight line on row 10. Their length, by the same idea as 3-1,
  sets the upper limit of this fixture (300 MHz, 3-6)
- To measure a transistor, put U1 in the order B, E, C and add the bias tee of 8-4 before and after it
  (the same as Fig. 2 of 8-4; the emitter wire is kept short and thick for the same reason)
- Many SAW filters are parts for several hundred MHz to GHz. To measure the passband, build the same arrangement (the common pin straight
  to the GND plane) on a copper-clad board (the Manhattan method of 3-11). What is measured here is the out-of-band range up to 300 MHz

## Sweep settings

The instrument is the VNA. The figures of this exercise are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (just before plugging into the SMA of the fixture) |
| Display | Log Mag of S21 |
| Lowest measurable level | The dynamic range of the NanoVNA-H4 is 70 dB up to 300 MHz. Below −70 dB is buried in noise |

The screen you should see when **the wire of the common pin is long (Lg 10 nH)**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/15-three-terminal-fixture-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 Lg 10 nH — S21 leaks to −30.5 dB at 300 MHz
dut:
  - series C 2p
  - shunt L 10n
  - series C 2p
traces:
  - S21 logmag
markers:
  - 100M
  - 300M
```

</details>

The screen you should see with **the build of Fig. 2 (Lg 2 nH)**. The settings are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/15-three-terminal-fixture-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 4 Lg 2 nH — S21 −45.5 dB at 300 MHz (15 dB lower)
dut:
  - series C 2p
  - shunt L 2n
  - series C 2p
traces:
  - S21 logmag
markers:
  - 100M
  - 300M
```

</details>

- The leakage grows with **the cube of the frequency** (60 dB per decade), because the reactance of the two 2 pF capacitances is inversely proportional to frequency
  and the reactance of Lg is proportional to it
- The difference between Fig. 3 and Fig. 4 is 20 log (10 / 2) = 14 dB. When Lg becomes one fifth, the leakage becomes one fifth
- The −74 dB at 100 MHz (Fig. 4) is below the lowest level of the NanoVNA-H4, and only noise shows. **If the leakage you see is
  above that lowest level, suspect the wire of the common pin first**

## Values to check

Calculated values (the models of Fig. 3 and Fig. 4, CH1 terminated in 50 Ω).

| Frequency | S21 with Lg 10 nH | S21 with Lg 2 nH | Difference |
| --- | --- | --- | --- |
| 30 MHz | −91.4 dB | −105.4 dB | 14.0 dB |
| 100 MHz | −60.0 dB | −74.1 dB | 14.1 dB |
| 300 MHz | −30.5 dB | −45.5 dB | 15.0 dB |

- While the leakage is small, S21 ≈ (2π (π is pi) f)³ × Lg × C² × 100 Ω (100 Ω is twice 50 Ω, because S21 is counted as twice the output voltage. With 2 pF, 10 nH and 100 MHz it is 0.00099 = −60.1 dB. Arithmetic)
- The difference widens to 15 dB at 300 MHz because the leakage has grown and the approximation starts to fail
- A real SAW also has direct capacitance between its electrodes, so the leakage does not become 0 even with Lg at 0. Even so,
  **if the leakage moves when Lg changes, that share is the fault of the fixture**. You can see it by measuring the build of Fig. 2 again with the common pin
  raised long (going down 3 holes) and comparing
- In a transistor, the emitter Lg adds a resistance of g<sub>m</sub> × Lg / C<sub>π</sub> = 2π f<sub>T</sub> × Lg to the input Z
  (5.0 Ω with f<sub>T</sub> 80 MHz and Lg 10 nH, calculated value). It is small next to the r<sub>bb′</sub> of 50 Ω in 8-4, but
  it matters for a GHz transistor (f<sub>T</sub> of several GHz)

## Verification with LTspice

In `sim/15-three-terminal-fixture.cir`, the `dut:` model of the figure was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ). This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (Lg 10 nH) | 30 MHz / 100 MHz / 300 MHz | S21 | −91.4 / −60.0 / −30.5 dB | −91.43 / −59.97 / −30.47 dB | Agrees |
| Fig. 4 (Lg 2 nH) | 30 MHz / 100 MHz / 300 MHz | S21 | −105.4 / −74.1 / −45.5 dB | −105.42 / −74.05 / −45.48 dB | Agrees |

</details>

The approximation was checked by arithmetic: (2π × 100 MHz)³ × 10 nH × (2 pF)² × 100 Ω = 0.00099 (−60.1 dB).
The estimate of Lg: the sum of 0.2 × 2.54 × {ln(2 × 2.54 / 0.64) − 0.75} = 0.67 nH and 0.2 × 3 × {ln(6 / 0.64) − 0.75} = 0.89 nH is 1.6 nH.
The emitter resistance is 2π × 80 MHz × 10 nH = 5.03 Ω.

## Sources

Original work.

See also: [Surface acoustic wave (Wikipedia)](https://en.wikipedia.org/wiki/Surface_acoustic_wave), [Common emitter (Wikipedia)](https://en.wikipedia.org/wiki/Common_emitter)
