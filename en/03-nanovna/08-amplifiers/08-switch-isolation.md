---
book: nanovna
chapter: 8
id: 8-8
title: Isolation of a Relay / PIN Switch
tier: 100
source: 自作。G5V-2 のピンとコイルの定格は OMRON のデータシート
board: PF
device: H4
ja: 55e6fffcee4b768718a0ca807b55bf2925731084
---

# 8-8 Isolation of a Relay / PIN Switch

A switch that routes signals is judged by two things: **how much leaks through when it is off (open)** (isolation) and
**how much is lost when it is on** (insertion loss). Both read as S21.
The example is the small signal relay OMRON **G5V-2** (2 poles, changeover, DIP package). In the second half,
a calculation compares what the same numbers become for a semiconductor switch (a PIN diode).

An open contact becomes **a small capacitor of two pieces of metal facing each other**. As the frequency rises,
its reactance falls and the leakage grows.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## Equations checked in this experiment

The leakage through a series capacitance C between two 50 Ω ports: **|S21| ≈ 2π (π is pi) f C × 100 Ω** (it grows 20 dB per decade).

**Assuming C = 1 pF** for the open contact and the capacitance between the pins gives −24 dB at 100 MHz.
If this assumption holds, a signal relay already leaks 1/16 of the voltage at 100 MHz.

**Drop the output to GND with the second pole**: the G5V-2 has two poles, so the NC contact of the second pole
(the normally closed side, closed when no current flows in the coil) **shorts the output to GND**.
The leaked signal escapes to GND, and the part that reaches CH1 drops a great deal. Assuming the inductance left in the shorting wire is
10 nH, this improves things by 18 dB at 100 MHz and 38 dB at 10 MHz (calculated values).
The higher the frequency, the larger the reactance of this 10 nH, and the weaker the short.

**When on**: assuming 15 nH for the inductance of the closed contact and the path through the pins (about 2 cm),
S21 is −0.33 dB and S11 is −11 dB at 300 MHz. The insertion loss is small, but **the reflection becomes noticeable
from around 100 MHz**.

**Coil**: the 5 V version of the G5V-2 has a 100 mA coil (50 Ω, 0.5 W). The high-sensitivity version (G5V-2-H1) takes 30 mA.
SW1 switches it from the USB 5 V. D1 (1N4148) diverts the back EMF when the coil is switched off.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/08-switch-isolation.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 G5V-2 pole 1 passes, pole 2 grounds the output
parts:
  J1: sma 2,5 mirror CH0
  K1: relay 6,5 r90
  J2: sma 11,5 CH1
  D1: diode 4,1 7,1 1N4148
  SW1: switch 7,2 9,2 l=$\mathrm{SW1}$
  BAT: battery 11,2 11,4 5 l=$\mathrm{BAT}$
  GJ1: ground 2,6
  GA2: ground 4,3
  GCOM2: ground 5,6
  GBAT: ground 11,4
  GJ2: ground 11,6
wires:
  - J1.1 -| K1.COM1
  - J1.2 -- 2,6
  - K1.NO1 -| 9,5
  - 9,5 -- 11,5 -- J2.1
  - J2.2 -- 11,6
  - K1.NC2 -| 9,5
  - K1.COM2 -| 5,6
  - K1.A2 |- 4,2
  - 4,2 -- 4,3
  - 4,2 -- 4,1
  - K1.A1 |- 7,2
  - 7,2 -- 7,1
  - 9,2 -- 11,2
```

</details>

- First pole: from COM1 through the NO contact (NO1) to J2. It closes when current flows in the coil
- Second pole: the NC contact (NC2) to the output (the J2 side), COM2 to GND. Only when no current flows in the coil
  (the first pole is open) does it drop the output to GND
- The unused pins NC1 and NO2 connect to nothing. The wiring diagram lists them in `unused:` to keep them out of the ERC "not connected" report

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/08-switch-isolation.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (G5V-2, 2 edge SMAs)
unused: [K1.NC1, K1.NO2]
parts:
  J1: sma/female-edge a10 09
  K1: relay d14
  D1: diode b14 b12 1N4148
  SW1: switch a17 c17
  BAT: battery d17 g17 5
  J2: sma/female-edge x10 y9
wires:
  - a10 -- g10
  - g10 -- g11
  - k11 -- k10
  - k10 -- m10
  - m10 -- x10
  - i14 -- i15
  - i15 -- m15
  - m15 -- m10
  - d11 -- b11 red
  - b11 -- a11 red
  - a11 -- a17 red
  - b12 -- b11 red
  - c17 -- d17 red
  - b14 -- b15 black
  - b15 -- d15 black
  - d14 -- d15 black
  - d15 -- g15 black
  - g14 -- g15 black
  - g15 -- g16 black
  - g17 -- g16 black
  - g16 -- y16 black
  - y16 -- y11 black
  - 09 -- b9 black
  - b9 -- b8 black
  - b8 -- r8 black
  - r8 -- r9 black
  - r9 -- y9 black
```

</details>

- The pins of K1 are those of the real G5V-2 (8 of the DIP16 positions). Pin 1 (A1) is at the lower left
- Keep the signal wires (row i) short. Do not run J1 → COM1 and NO1 → J2 alongside other wires
  (the capacitance between parallel wires is also leakage)
- **When the second pole is not used**, remove the wire from NC2 to the output (the wire going down from row d to i13).
  Fig. 3 and Fig. 4 compare with and without this wire
- 5 V (red) runs from SW1 to pin 1 (A1) of K1. GND (black) runs along row c at the top and row k at the bottom,
  joined through the shells of J1 and J2

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz (the rough guide for the perfboard fixture, 3-6) |
| Points | 101 |
| Calibration | SOLT (at the ends of the cables) |
| Display | S21 Log Mag (S11 as well when on) |
| Averaging | When reading below −60 dB, average several sweeps |

The screen expected **when off, without the second pole** (the NC2 wire removed)
(the **equivalent circuit** with the contact at 1 pF).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/08-switch-isolation-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 Off, 1 pole, only −24 dB at 100 MHz (1 pF model)
dut:
  - series C 1p
traces:
  - S21 logmag
markers:
  - 10M
  - 100M
  - 300M
```

</details>

The screen expected **when off, with the second pole dropping the output to GND**. The settings are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/08-switch-isolation-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 4 Pole 2 grounds output, −42 dB at 100 MHz (1 pF+10 nH)
dut:
  - series C 1p
  - shunt R 0 esl 10n
traces:
  - S21 logmag
markers:
  - 10M
  - 100M
  - 300M
```

</details>

- Fig. 3 is close to a straight line rising to the right (20 dB per decade). At 300 MHz it is −15 dB: even though it is meant to be off,
  1/5 of the signal gets through
- In Fig. 4 the line goes below the bottom of the frame (−80 dB) below 11 MHz (marker 1 sticks to the bottom edge). The S21 dynamic range of the H4 is
  about 70 dB up to 300 MHz (9-4), so **the actual reading stops at the floor, around −70 dB**.
  The −82 dB (calculated value) at 10 MHz cannot be read
- When on (SW1 on), S21 is flat near 0 dB. This screen is not drawn;
  the table below gives the calculated values

## Values to check

Calculated values (the 1 pF contact, the 10 nH shorting wire and the 15 nH closed contact are assumptions).

| Frequency | Off (1 pole) | Off (pole 2 to GND) | On S21 | On S11 |
| --- | --- | --- | --- | --- |
| 10 MHz | −44.0 dB | −82.1 dB (below the floor) | 0.00 dB | −40.5 dB |
| 100 MHz | −24.1 dB | −42.1 dB | −0.04 dB | −20.6 dB |
| 300 MHz | −14.7 dB | −23.3 dB | −0.33 dB | −11.3 dB |

**For a PIN diode switch** (calculation only): assuming 0.2 pF for the capacitance of a PIN diode switched off by reverse bias
(it differs by part, so check the datasheet), the same equation gives

| Frequency | Off (1 PIN diode, 0.2 pF) |
| --- | --- |
| 10 MHz | −58.0 dB |
| 100 MHz | −38.0 dB |
| 300 MHz | −28.5 dB |

- Its capacitance is smaller than that of the open contact (assumed 1 pF), so **it isolates 14 dB better at the same frequency**.
  When on, a forward current (a few mA to 10 mA) makes it a resistance of a few Ω, and a bias tee (8-4) is needed to separate the DC
- In both cases, "adding a second stage that drops the output to GND" works better than "switching off with one element".
  The difference between the measured Fig. 3 and Fig. 4 is that effect

## Verification with LTspice

`sim/08-switch-isolation.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ).
It is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 10 MHz | S21 | −44.04 dB | −44.04 dB | Agrees |
| Fig. 3 | 100 MHz | S21 | −24.05 dB | −24.05 dB | Agrees |
| Fig. 3 | 300 MHz | S21 | −14.65 dB | −14.65 dB | Agrees |
| Fig. 4 | 10 MHz | S21 | −82.05 dB | −82.05 dB | Agrees |
| Fig. 4 | 100 MHz | S21 | −42.09 dB | −42.09 dB | Agrees |
| Fig. 4 | 300 MHz | S21 | −23.32 dB | −23.32 dB | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

- [OMRON, G5V-2 datasheet](https://omronfs.omron.com/en_US/ecb/products/pdf/en-g5v_2.pdf): pin arrangement, coil ratings (5 V version 100 mA and 50 Ω, high-sensitivity version 30 mA)
- The contact capacitance, the wire inductance and the PIN diode capacitance are assumed values. Replace them with measurements
