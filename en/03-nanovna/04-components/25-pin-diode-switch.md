---
book: nanovna
chapter: 4
id: 4-25
title: PIN diode / RF switch
tier: 200
source: 自作
board: PF
device: H4
ja: 2db90c16aa374f3dc1dc712ba8fe18f5bce99e77
---

# 4-25 PIN diode / RF switch

A **PIN diode** is a diode with a lightly doped I (intrinsic) layer between the P-type and N-type regions.
With DC flowing, charge collects in the I layer, and at high frequencies the diode looks like **a small resistance set by the amount of DC**. With a reverse
voltage the I layer empties, and the diode looks like **a small capacitor**. It does not rectify, so it is used in **RF switches** that open and close a signal path
with DC, and in attenuators whose attenuation is set by DC. Transmit/receive switching, antenna switching and
the switching between S11 and S21 inside a VNA use the same principle (today IC RF switches are common).

This exercise uses the rectifier diode **1N4007** as a PIN diode. To withstand high voltage, the 1N4007 has a thick layer
close to an I layer, and above a few MHz it behaves like a PIN diode (a trick often used for transmit/receive switching in amateur
shortwave radio. How well it works depends on the part and the frequency, so this exercise checks it). Measure and compare S21 in the shortwave band (1–30 MHz)
in the **on** state with 10 mA forward and in the **off** state with 5 V reverse.

The models (equivalent circuits) used in this exercise are as follows (rough guides).

| State | Model of D1 | Basis |
| --- | --- | --- |
| On (10 mA forward) | resistance 1 Ω + 7 nH of the pins | the RF resistance set by the forward current. 1 Ω is an estimate, a value to read on the real part |
| Off (5 V reverse) | capacitance 15 pF + 7 nH of the pins | the junction capacitance of the 1N4007 measured in 4-13 (15 pF at 4 V, the typical value in the datasheet) |

This exercise looks at S parameters, so it has no oscilloscope figure (the figures are VNA screens).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/25-pin-diode-switch.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Series RF switch with a 1N4007 used as a PIN diode
parts:
  J1: sma 2,6 mirror CH0
  C1: capacitor 3,6 5,6 100n
  D1: diode 6,6 9,6 1N4007
  C2: capacitor 10,6 12,6 100n
  J2: sma 13,6 CH1
  L1: inductor 6,3 6,5 100u
  L2: inductor 9,7 9,9 100u
  R1: resistor 4,3 6,3 430
  S1: spdt 3,3 mirror
  VCC: vcc 2,1 5V
  VEE: vee 2,4 5V
  G1: ground 2,7
  G2: ground 13,7
  G4: ground 9,9
wires:
  - J1.1 -- 3,6
  - 5,6 -- 6,6
  - 9,6 -- 10,6
  - 12,6 -- J2.1
  - J1.2 -- 2,7
  - J2.2 -- 13,7
  - 6,5 -- 6,6
  - 9,6 -- 9,7
  - S1.in -- 4,3
  - S1.1 -| 2,1
  - S1.2 -| 2,4
```

</details>

- **The anode of D1 is on the CH0 side (left)**. With S1 at +5 V, (5 − 0.75) / 430 ≈ 9.9 mA flows through
  R1 → L1 → D1 → L2 → GND and the switch is on. With S1 at −5 V, the anode of D1 is at −5 V and the cathode at 0 V,
  so 5 V is applied in reverse and the switch is off (no current flows)
- L1 and L2 (100 µH) are **chokes**: they pass DC and block RF. At 1 MHz X = 628 Ω. Higher up they resonate with the winding capacitance
  (taken as 3 pF) at 9.2 MHz, and above that they still have 1.8 kΩ at 30 MHz
- C1 and C2 (100 nF) block DC. They are there **to keep ±5 V out of the VNA ports**: do not remove them
- The power supply is the AD3 Supplies (V+ = +5 V, V− = −5 V). Connect the AD3 GND to the board GND

## Wiring diagram

Add D1, the two chokes, the bias resistor R1 and S1 to the series fixture of 3-1. The GND strip runs around row 5
to take L2 to GND.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/25-pin-diode-switch.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 PIN switch (1N4007) and bias chokes in the fixture
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/ceramic b10 d10 100n
  D1: diode/do41 f10 i10 1N4007
  C2: capacitor/ceramic k10 m10 100n
  L1: inductor/axial f14 f11 100u
  L2: inductor/axial i9 i6 100u
  R1: resistor b14 e14 430
  S1: slide-switch a16 b16 c16
  AD3:
    type: device
    at: "022"
    label: AD3
    pins: GND V+ V-
wires:
  - a10 -- b10
  - d10 -- f10
  - i10 -- k10
  - m10 -- x10
  - f10 -- f11
  - f14 -- e14
  - i10 -- i9
  - b16 -- b14
  - AD3.V+ -- a16 red
  - AD3.V- -- b18 blue
  - b18 -- d18 blue
  - d18 -- d16 blue
  - d16 -- c16 blue
  - AD3.GND -- 011 black
  - 09 -- 05 black
  - 05 -- i5 black
  - i5 -- i6 black
  - i5 -- y5 black
  - y5 -- y9 black
```

</details>

- D1 has its stripe (cathode) toward the right (i10). Bend the pins to the f10–i10 spacing and keep them short
- L1 and L2 are axial micro inductors (with color codes). Stand them upright, away from the RF line (row 10)
- The middle pin of S1 (b16) goes to R1. a16 is V+ and c16 is V−

## Parts

| Part | Value | Reason, caution |
| --- | --- | --- |
| D1 | 1N4007 | in place of a PIN diode. A rectifier with 1000 V reverse breakdown voltage |
| L1, L2 | 100 µH (axial) | chokes. The self-resonance varies by part (3 pF and 9.2 MHz are rough guides) |
| R1 | 430 Ω | on current (5 − 0.75) / 430 ≈ 9.9 mA |
| C1, C2 | 100 nF (multilayer ceramic) | block DC |
| S1 | slide switch (1 pole, 2 throw) | switches between +5 V (on) and −5 V (off) |
| Power supply | ±5 V (AD3 Supplies) | dual supply to apply the reverse voltage when off |

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure.
The AD3 is used only as the power supply.

| Item | Value |
| --- | --- |
| Range | 1 MHz–30 MHz (shortwave band) |
| Points | 291 (every 0.1 MHz) |
| Calibration | SOLT. Open / Short / Load / Thru at the cable ends (the fixture's SMA connectors) |
| Display | Log Mag of S21. 0.1 dB/div for on, 10 dB/div for off |

**On** — the screen you should see.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/25-pin-diode-switch-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-30M 291
title: Fig. 3 On (10 mA forward) — 0.1 dB through loss (0.1 dB/div)
dut:
  - series C 100n
  - shunt L 100u esr 430 cp 3p
  - series R 1 esl 7n
  - shunt L 100u cp 3p
  - series C 100n
traces:
  - S21 logmag 0.1dB
markers:
  - 1M
  - 3.5M
  - 14M
  - 28M
expect:
  - match: S21 LOGMAG
    why: a figure that shows the drop at the low end as the X of the chokes falls
```

</details>

**Off** — the same sweep.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/25-pin-diode-switch-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-30M 291
title: Fig. 4 Off (15 pF) — −29.7 dB at 3.5 MHz, −11.9 dB at 28 MHz
dut:
  - series C 100n
  - shunt L 100u esr 430 cp 3p
  - series C 15p esl 7n
  - shunt L 100u cp 3p
  - series C 100n
traces:
  - S21 logmag
markers:
  - 1M
  - 3.5M
  - 14M
  - 28M
```

</details>

## Values to check

Calculated values (from the models above).

| Frequency | S21, on | S21, off | Difference between on and off (isolation) |
| --- | --- | --- | --- |
| 1 MHz | −0.25 dB | −40.83 dB | 40.6 dB |
| 3.5 MHz | −0.11 dB | −29.67 dB | 29.6 dB |
| 14 MHz | −0.09 dB | −17.67 dB | 17.6 dB |
| 28 MHz | −0.09 dB | −11.90 dB | 11.8 dB |

What it shows:

- **The on loss is 0.1 dB.** 1 Ω just sits in series in a 100 Ω loop (50 Ω each for CH0 and CH1), so
  20 log(100 / 101) = −0.09 dB. It drops to −0.25 dB at 1 MHz because the X of the chokes (628 Ω) falls and
  lets the signal escape to GND. For use at low frequencies, make the chokes larger
- **The off isolation gets worse with frequency.** The X of 15 pF is 3.0 kΩ at 3.5 MHz and 379 Ω at 28 MHz,
  falling in inverse proportion to frequency. The difference shrinks by about 6 dB per octave (12 dB over the two octaves from 3.5 to 14 MHz).
  The limit of a series switch is set by **its off capacitance**
- There are two ways to improve it: change to a real PIN diode with a small capacitance (parts on the order of 1 pF exist), or
  add **a second diode to GND** after the series D1 and turn only that one on in the off state (a series-shunt pair).
  The shunt diode sends the leakage to GND, so the isolation increases a lot
- The 1N4007 works as a PIN diode only from the frequency where the charge stored in the I layer cannot drain within one RF cycle.
  At much lower frequencies (a few hundred kHz) it rectifies RF as an ordinary diode and causes distortion.
  The model does not include this, so if the measured S21 near 1 MHz is worse than the model, that is the lower limit of this behavior

## Verification with LTspice

`sim/25-pin-diode-switch.cir` runs the `dut:` model of each figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination,
S21 = 2·V(out) / Vs). D1 is the linear model in the table above, without the nonlinearity (rectification) of a diode. This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | S21 | −0.25 dB | −0.25 dB | Agrees |
| Fig. 3 | 3.5 MHz | S21 | −0.11 dB | −0.11 dB | Agrees |
| Fig. 3 | 14 MHz | S21 | −0.09 dB | −0.09 dB | Agrees |
| Fig. 3 | 28 MHz | S21 | −0.09 dB | −0.09 dB | Agrees |
| Fig. 4 | 1 MHz | S21 | −40.83 dB | −40.83 dB | Agrees |
| Fig. 4 | 3.5 MHz | S21 | −29.67 dB | −29.67 dB | Agrees |
| Fig. 4 | 14 MHz | S21 | −17.67 dB | −17.67 dB | Agrees |
| Fig. 4 | 28 MHz | S21 | −11.90 dB | −11.90 dB | Agrees |

</details>

All 8 points agree with the figure readings.

## Sources

Original work. The junction capacitance of the 1N4007 is from the [Vishay 1N4001–1N4007 datasheet](https://www.vishay.com/docs/88503/1n4001.pdf) (15 pF at 4.0 V, 1 MHz).

See also: [PIN diode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/PINダイオード), [PIN diode (Wikipedia)](https://en.wikipedia.org/wiki/PIN_diode)
