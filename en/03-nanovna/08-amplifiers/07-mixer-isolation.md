---
book: nanovna
chapter: 8
id: 8-7
title: Port-to-Port Isolation of a Mixer
tier: 100
source: 自作。SBL-1+ のピンと特性は Mini-Circuits のデータシート
board: PF
device: H4
ja: e7f8f2c52ff628edeed3d0c5a56246f1a48034d8
---

# 8-7 Port-to-Port Isolation of a Mixer

A double-balanced mixer (DBM), with four diodes in a ring, uses the balance of its transformers and diodes
to cancel the LO (local oscillator) so that **the LO does not leak** from the port it enters into the RF and IF
ports. The depth of this cancellation is the **isolation**. Connect the LO to CH0 and
RF (or IF) to CH1 and measure S21: **the amount of leakage reads directly as S21 (in negative dB)**.

The example is the Mini-Circuits **SBL-1+** (LO / RF 1–500 MHz, IF DC–500 MHz, a metal can with pins).
The inside of a DBM and how it converts frequency are covered in 9-12 of the circuits book. Here we look only at the leakage.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## Equations checked in this experiment

Isolation [dB] = −S21 [dB] (LO → RF, LO → IF).

Typical values from the datasheet (the table measured with LO at +7 dBm):

| Frequency | L-R (LO → RF) | L-I (LO → IF) |
| --- | --- | --- |
| 10 MHz | 64.2 dB | 64.8 dB |
| 100 MHz | 49.4 dB | 46.9 dB |
| 297 MHz | 36.9 dB | 34.0 dB |

The isolation falls (the leakage grows) as the frequency rises, because the balance of the capacitance between the transformer windings
and of the diodes breaks down more at higher frequency. Here the screen is drawn with an **equivalent circuit** that represents the leakage
with **a single capacitance**. With a small series capacitance C between two 50 Ω ports,
|S21| ≈ 2π (π is pi) f C × 100 Ω (**20 dB per decade**). Fitted to the datasheet values at 100 MHz,
L-R is C = 54 fF and L-I is C = 72 fF.

**The LO level differs**: the datasheet values are at LO +7 dBm, with the diodes being switched on and
off by the LO. The CH0 output of the NanoVNA is below 0 dBm (0-3), so the diodes
hardly switch. **The numbers are not necessarily the same.** What to look at is the trend: "how it falls with frequency" and
"which of L-R and L-I leaks more".

**Rating**: the maximum RF power of the SBL-1+ is 50 mW (+17 dBm). The NanoVNA output does not come near it.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/07-mixer-isolation.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LO to CH0, RF to CH1, IF terminated in 50 Ω
parts:
  J1: sma 2,3 mirror CH0
  U1:
    type: ic3
    at: 6,3
    label: SBL-1+
    pins: [LO, IF, RF]
  J2: sma 10,3 CH1
  RL: resistor 6,4 6,6 50 l=$\mathrm{Load}$
  GJ1: ground 2,4
  GRL: ground 6,6
  GJ2: ground 10,4
wires:
  - J1.1 -| U1.LO
  - J1.2 -- 2,4
  - U1.IF -- 6,4
  - U1.RF |- J2.1
  - J2.2 -- 10,4
notes:
  - text 7,5 left: 50 Ω Load on J3 (cal kit)
```

</details>

- The pins of U1 are LO = pin 8, RF = pin 1, IF = pins 3 and 4 (**join the two outside**, as the datasheet says),
  GND = pins 2, 5, 6 and 7. The figure draws only the pins of the three signals
- **To measure L-I**, move the CH1 cable to J3 (IF) and move the Load to J2 (RF).
  Always terminate an unused port in 50 Ω. If it is left open, the leakage reflected there
  mixes in once more and changes the value

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/07-mixer-isolation.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 SBL-1+, 3 edge SMAs (part side, 2-hole pitch)
points:
  P8LO: i10
  P6G: k10
  P4IF: m10
  P2G: o10
  P7G: i12
  P5G: k12
  P3IF: m12
  P1RF: o12
parts:
  J1: sma/female-edge a10 09
  J2: sma/female-edge x12 y11
  J3: sma/female-edge x8 y7
wires:
  - a10 -- P8LO
  - P1RF -- x12
  - P3IF -- P4IF
  - P4IF -- m8
  - m8 -- x8
  - k15 -- i15 black
  - i15 -- a15 black
  - a15 -- a11 black
  - a11 -- 011 black
  - P7G -- i15 black
  - P5G -- k15 black
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- j7 black
  - j7 -- y7 black
  - P6G -- j10 black
  - j10 -- j7 black
  - P2G -- q10 black
  - q10 -- q11 black
  - q11 -- y11 black
notes:
  - box h13 p9 blue
  - text i12 mirror: 7
  - text k12 mirror: 5
  - text m12: 3
  - text o12: 1
  - text i10 mirror: 8
  - text k10 mirror: 6
  - text n10 mirror: 4
  - text o10: 2
```

</details>

- The blue box is the can of the SBL-1+, and the numbers in the box are the pin numbers. **The pins are 2 rows × 4 at 5.08 mm (2 holes)**, so insert them
  skipping every other hole. Seen from the part side (top), the upper row is 7, 5, 3, 1 from the left and the lower row is 8, 6, 4, 2
  (the outline drawing in the datasheet is seen from the bottom, so left and right are swapped)
- The input J1 (LO) is on the left edge, and the outputs J2 (RF) and J3 (IF) are one above the other on the right edge.
  The middle of the two comes to the middle of the perfboard's height (row 10)
- Pins 3 and 4 (IF) are joined on the perfboard and run along row 8 to J3 at the lower right. GND pins 7 and 5 go by the upper wire (row 15),
  pin 6 by the lower wire (row 7), to the shell of J3 (y7), and pin 2 goes along row 11 to the shell of J2 (y11).
  The upper and lower GND are joined by the shell of J1 (011 and 09 are the same metal)
- Keep the path between the metal on the bottom of the can and the pins short. Mount the can directly on the perfboard and solder it

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 3 MHz–300 MHz (the top is the rough guide for the perfboard fixture, 3-6. The bottom is cut because the leakage drops below −80 dB and is buried in the floor) |
| Points | 100 |
| Calibration | SOLT (at the ends of the CH0 and CH1 cables) |
| Display | S21 Log Mag |
| Averaging | Reading below −60 dB, averaging several sweeps steadies the reading |

The screen expected for **LO → RF** (connected as in Fig. 1) (the equivalent circuit with the leakage set to 54 fF).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/07-mixer-isolation-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 3M-300M 100
title: Fig. 3 L-R isolation, 20 dB more leak per decade (54 fF)
dut:
  - series C 54f
traces:
  - S21 logmag
markers:
  - 10M
  - 100M
  - 300M
```

</details>

The screen expected for **LO → IF** (move CH1 to J3 and the Load to J2). The settings are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/07-mixer-isolation-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 3M-300M 100
title: Fig. 4 L-I isolation, leaks 2.5 dB more than L-R (72 fF)
dut:
  - series C 72f
traces:
  - S21 logmag
markers:
  - 10M
  - 100M
  - 300M
```

</details>

- Both are lines rising to the right (the leakage grows with frequency). The equivalent circuit gives 20 dB per decade, but
  the datasheet values change by about 27 dB over 10–300 MHz, about 18 dB per decade.
  Check in the measurement **whether the slope agrees**
- The −65 dB or so around 10 MHz is near the S21 dynamic range of the NanoVNA-H4
  (about 70 dB up to 300 MHz, 9-4). This is close to the floor (noise), so it scatters
  even with averaging. **Trust a reading below −60 dB only after comparing it with the floor measured with a Load on both ports**

## Values to check

| Frequency | L-R equivalent circuit (calculated value) | L-R datasheet | L-I equivalent circuit (calculated value) | L-I datasheet |
| --- | --- | --- | --- | --- |
| 10 MHz | −69.4 dB | −64.2 dB | −66.9 dB | −64.8 dB |
| 100 MHz | −49.4 dB | −49.4 dB | −46.9 dB | −46.9 dB |
| 300 MHz | −39.9 dB | −36.9 dB (297 MHz) | −37.4 dB | −34.0 dB (297 MHz) |

- The equivalent circuit was fitted at 100 MHz, so at 10 MHz and 300 MHz it is 3–5 dB off the datasheet
- In the datasheet, above 100 MHz **L-I leaks more** (the isolation is
  2–3 dB smaller). Check whether the NanoVNA measurement, with its small LO, gives the same order
- The values with the LO at +7 dBm need a trick such as feeding the LO from another signal source and using the NanoVNA only on the RF side.
  That is outside the scope of this exercise

## Verification with LTspice

`sim/07-mixer-isolation.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ).
It is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 10 MHz | S21 | −69.39 dB | −69.39 dB | Agrees |
| Fig. 3 | 100 MHz | S21 | −49.39 dB | −49.39 dB | Agrees |
| Fig. 3 | 300 MHz | S21 | −39.85 dB | −39.85 dB | Agrees |
| Fig. 4 | 10 MHz | S21 | −66.89 dB | −66.89 dB | Agrees |
| Fig. 4 | 100 MHz | S21 | −46.89 dB | −46.89 dB | Agrees |
| Fig. 4 | 300 MHz | S21 | −37.35 dB | −37.35 dB | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

- [Mini-Circuits, SBL-1+ datasheet (Rev. B)](https://www.minicircuits.com/pdfs/SBL-1+.pdf): pin assignment, outline drawing, typical isolation values, maximum ratings
- How a [DBM (Wikipedia)](https://en.wikipedia.org/wiki/Frequency_mixer) works follows standard RF circuit textbooks
