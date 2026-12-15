---
book: nanovna
chapter: 8
id: 8-11
title: Wilkinson divider (microstrip, 2.4 GHz)
tier: 200
source: 自作
board: CB
device: V2
ja: 9b49a35e383e61792f16a764c37804fe35a987c4
---

# 8-11 Wilkinson divider (microstrip, 2.4 GHz)

> **The values come from the equations and LTspice (lossless transmission lines) and have not been measured on hardware.** The relative permittivity of 4.4 and the loss tangent of 0.02 for FR4 are assumptions.

A part that splits one signal equally into two (or, the other way, combines two into one) is a **power divider**. A divider made of three resistors loses 6 dB, but a
**Wilkinson divider** splits into 3 dB each without loss, **and it also separates the two outputs from each other (isolation)**.
It is used to feed two antennas for 2.4 GHz Wi-Fi or BLE, to combine antennas and to split an LO.
In this exercise, build one on a copper-clad FR4 board with **two 70.7 Ω lines of λ/4 (λ is lambda; a quarter wavelength) and one 100 Ω resistor**,
and see the 3 dB split and the isolation between the outputs with the NanoVNA V2.

## Equations checked in this experiment

Two arms (characteristic impedance Z<sub>a</sub>, length λ/4) branch from port P1 (input), and the ends of the arms are P2 and P3 (outputs). R<sub>w</sub> joins the ends of the arms.

- **Feeding P1**: P2 and P3 have the same voltage, so no current flows in R<sub>w</sub>. One arm transforms 50 Ω to Z<sub>a</sub>² / 50 as a λ/4 line (the
  λ/4 transformer of 5-8). Two in parallel give Z<sub>a</sub>² / 100. The condition for this to be 50 Ω is **Z<sub>a</sub> = √2 × 50 = 70.7 Ω**. The power splits in half, **S21 = S31 = −3.01 dB**
- **Feeding P2**: the wave that goes round the arms to P3 and the wave that goes through R<sub>w</sub> to P3 are in antiphase and cancel. The condition is **R<sub>w</sub> = 2 × 50 = 100 Ω**.
  **S32 = 0 (−∞ dB)**, and the reflection back to P2 is 0 too. Half of the power into P2 goes to P1 and half turns into heat in R<sub>w</sub>
- λ/4 holds only at that one frequency. Away from it S11 and S32 rise (−21 dB at 2.0 GHz and 2.8 GHz, LTspice)

On FR4 (1.6 mm thick, relative permittivity 4.4), 50 Ω is **3.06 mm** wide and 70.7 Ω is **1.6 mm** wide (71.0 Ω in the line labels of the figure).
λ/4 of the 1.6 mm line at 2.4 GHz is about **17.6 mm** (90° in the arm labels of Fig. 2).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/11-wilkinson-divider.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Wilkinson divider (2.4 GHz, 70.7 Ω 1/4-wave arms)
parts:
  J1: sma 2,4 mirror P1
  T1: tline 5,2 9,2 70.7 l=$\mathrm{17mm}$
  T2: tline 5,6 9,6 70.7 l=$\mathrm{17mm}$
  RW: resistor 10,2 10,6 100
  J2: sma 13,2 P2
  J3: sma 13,6 P3
  GJ1: ground 2,5
  GJ2: ground 13,3
  GJ3: ground 13,7
wires:
  - J1.1 -- 4,4
  - 4,4 -- 4,2 -- 5,2
  - 4,4 -- 4,6 -- 5,6
  - 9,2 -- 10,2 -- J2.1
  - 9,6 -- 10,6 -- J3.1
  - J1.2 -- 2,5
  - J2.2 -- 13,3
  - J3.2 -- 13,7
```

</details>

- T1 and T2 are the microstrip arms (the line symbols in the figure; the value is Z<sub>0</sub>). The GND of the arms is the ground plane on the back
- RW (100 Ω) joins **the ends of the arms by the shortest path**. Any line added here shifts the phase of the cancellation and spoils the isolation

## Wiring diagram

Double-sided copper-clad FR4 (1.6 mm thick, relative permittivity assumed to be 4.4). The whole back is GND.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/copper/11-wilkinson-divider.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
title: Fig. 2 Wilkinson divider
f: 2.4G
style:
  back: off
sheets:
  - name: divider
    board:
      size: 45x40mm
      ground: back
    copper:
      Lin: line 0,25 12,25 3.06mm
      A1: line 12,25 12,18.7 19,18.7 19,23 1.6mm
      A2: line 12,25 12,31.3 19,31.3 19,27 1.6mm
      O1: line 19,23 25,23 25,10 45,10 3.06mm
      O2: line 19,27 25,27 25,40 3.06mm
    parts:
      J1: sma left 25 P1
      J2: sma right 10 P2
      J3: sma bottom 25 P3
      RW: resistor/3216 20,25 r90 100
    notes:
      - dim 12,15.5 19,15.5
  - name: thru
    board:
      size: 68x16mm
      ground: back
    copper:
      L3: line 0,8 68,8 3.06mm
    parts:
      J4: sma left 8 CH0
      J5: sma right 8 CH1
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Input line (Lin) | 3.06 mm wide (50 Ω), 12 mm long |
| Arms (A1, A2) | **1.6 mm wide (71.0 Ω)**, 6.3 + 7 + 4.3 = **17.6 mm** along the center line (90° at 2.4 GHz). They branch up and down at the end of the input line |
| Output lines (O1, O2) | 3.06 mm wide. From the ends of the arms they go 6 mm to the right, then bend up and down to the edges with P2 and P3 |
| RW (100 Ω, 3216) | Placed vertically across the bases of the two output lines (1 mm from the ends of the arms). The space between the lines is about 1 mm |
| Thru (Fig. 2 (sheet 2)) | 3.06 mm wide and 68 mm long, the same as the center-line path from P1 to P2 (12 + 17.6 + 39 ≈ 68 mm). It is the reference for subtracting the loss of the lines |

- The three ports (P1 to P3) are joined by the same copper, so `check` says that both ends of RW are on the same copper (ERC). For a divider that is the correct form, so it is left as it is, knowingly
- **Each arm bends in 3 places**. The proper way is to cut the corners at 45° (they are right angles in this figure). A right-angle corner adds extra capacitance and lowers the center frequency a little
- A 1608 does not reach across the space between the lines, so RW is a 3216, 3.2 mm long. At 2.4 GHz the inductance of the resistor body (about 1 nH, rough guide) matters too

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RW | chip resistor (3216) | 100 Ω |
| J1–J5 | SMA connector (edge-mount) | — |
| — | 50 Ω SMA termination | 1 (fitted to the port that is not measured) |
| — | double-sided copper-clad FR4 board (1.6 mm thick) | 45 mm × 40 mm and 68 mm × 16 mm |

## Sweep settings

The instrument is the NanoVNA V2 (2.4 GHz is beyond the 1.5 GHz of the H4). The LiteVNA64 works the same way. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| What is measured | CH0 | CH1 | Terminated with 50 Ω |
| --- | --- | --- | --- |
| Split S21, input reflection S11 | P1 | P2 | P3 |
| Split S31 | P1 | P3 | P2 |
| Isolation S32, output reflection S22 | P2 | P3 | P1 |

| Item | Value |
| --- | --- |
| Range | 1–3 GHz |
| Points | 201 |
| Calibration | SOLT, at the ends of the CH0 and CH1 cables. Record the S21 of the thru (Fig. 2 (sheet 2)) first |

The screen for feeding P1 can be drawn with the two arms combined into one line. P2 and P3 have the same voltage, so no current flows in RW, and
**the 2 arms = one λ/4 line of 35.4 Ω (half of 70.7 Ω)**, with the termination of P3 as a 50 Ω in parallel just before CH1. λ/4 is written as 31.2 mm in air.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/11-wilkinson-divider.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 1G-3G 201
title: Fig. 3 S21 (P1 → P2), S11 of P1 (2 arms as 1, equiv.)
dut:
  - line 35.36 31.23mm vf 1
  - shunt R 50
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 2G
  - 2.4G
  - 2.8G
expect:
  - match: S21 LOGMAG
    why: a figure that shows S21 almost flat over the band next to the S11 dip on the same scale
```

</details>

- **S21 is −3.01 dB at 2.4 GHz** and −3.05 dB at 2.0 and 2.8 GHz, almost flat. The equal power split works over a wide bandwidth
- **S11 has a deep dip at 2.4 GHz** and is −21 dB at 2.0 and 2.8 GHz. The bandwidth of the match sets the usable bandwidth of the divider
- The isolation S32 is a quantity of the odd excitation (P2 and P3 at opposite voltages), and a `dut:` of this form cannot draw it. The LTspice values are in the table below

## Values to check

Calculated values of ideal lines (LTspice, the design values of 70.7 Ω and 90°). On a real board S21 is lower by the loss of FR4 (about 0.08 dB/cm assuming a loss tangent of 0.02, so about 0.55 dB over the roughly 7 cm from P1 to P2).

| Frequency | S21 (= S31) | S11 | S22 | Isolation S32 |
| --- | --- | --- | --- | --- |
| 2.0 GHz | −3.05 dB | −20.8 dB | −41.4 dB | −20.7 dB |
| 2.4 GHz | −3.01 dB | −76 dB (ideal dip. −77 dB in Fig. 3) | −82 dB | −82 dB (ideal dip) |
| 2.8 GHz | −3.05 dB | −20.8 dB | −41.4 dB | −20.7 dB |

- The S21 of a real board is around −3.5 dB (the ideal −3.01 dB and the loss of the lines). Subtract the S21 of the thru and it returns to −3.0 to −3.1 dB
- **Compare S21 and S31 after removing the difference in length of the output lines.** The line to P2 (O1) is 39 mm and the line to P3 (O2) is 19 mm, 20 mm apart, so
  even with equal arms the phase of S31 leads that of S21 by about 105° (calculated at 2.4 GHz, effective relative permittivity 3.3), and S31 is larger by about 0.16 dB (assuming 0.08 dB/cm).
  As a rough guide, the difference that remains is 0.2 dB or less, and a few degrees or less in phase. If it is larger, the length or width of the arms differs between the two sides
- **The isolation dip becomes as shallow as 20–30 dB** (on a real board the parasitics of RW and the capacitance of the corners spoil the cancellation). If the dip is shifted
  below 2.4 GHz, the arms are electrically long (the relative permittivity is larger than assumed. Check it with 5-15)
- With arms of 71.0 Ω that are 2° too long electrically (92°), S11 at 2.4 GHz is −37.7 dB and S32 is −38.1 dB (LTspice). Even 2° of error stops the dip at this depth

## Verification with LTspice

`sim/11-wilkinson-divider.cir` runs Fig. 1 through `.ac` (lossless transmission lines T, source 2 V and 50 Ω, unused ports terminated with 50 Ω).
The arms were run in two ways: the design values (70.7 Ω, 90°), and 71.0 Ω for a width of 1.6 mm with a length 2° too long (92°). Loss, corners and the parasitics of RW are not included. It is not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| S21, S31 (2.4 GHz) | −3.01 dB (equation) | −3.010 dB, −3.010 dB | Agrees |
| S11 (2.4 GHz) | 0 (equation) | −76.4 dB | Agrees (what is left of the rounding in the calculation) |
| S32 (2.4 GHz) | 0 (equation) | −82.2 dB | Agrees |
| S12 (P2 → P1, 2.4 GHz) | −3.01 dB (equation) | −3.010 dB | Agrees |
| S11 (2.0 GHz, 2.8 GHz) | −20.81 dB, −20.80 dB of Fig. 3 | −20.81 dB, −20.81 dB | Agrees |
| S11, S32 (2.4 GHz, 71.0 Ω, 92°) | — | −37.7 dB, −38.1 dB | As in Values to check |

</details>

## Sources

Original work. The form of the divider follows the 1960 paper by E. J. Wilkinson ("An N-Way Hybrid Power Divider", IRE Trans. MTT-8).

See also: [Wilkinson power divider (Wikipedia)](https://en.wikipedia.org/wiki/Wilkinson_power_divider), [Microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip)
