---
book: nanovna
chapter: 5
id: 5-21
title: Discontinuity of a through hole (via)
tier: 200
source: 自作
board: CB
device: V2
ja: 011facfc0e25cfc8252287384f3ec5887f4ae853
---

# 5-21 Discontinuity of a through hole (via)

To take the top copper of a double-sided copper-clad board to the GND on the back, you drill a hole, pass a wire through it and solder it on the front and the back.
This **via** (through hole) is a short wire as long as the board is thick, 1.6 mm, and it has an **inductance** that cannot be ignored
at GHz. When a via takes a bypass capacitor or the GND of an antenna to ground,
what you thought was "connected to GND" becomes a reactance of a few Ω to more than ten Ω.

Take the end of a microstrip (5-15) to GND with one via, remove the line with port extension, and
read **the X of the via itself** up to 3 GHz with the V2. Also see how much it drops with two vias.
It is a copper-clad board because this exercise measures a quantity set by the GND plane on the back and the dimensions of the via.

## Equations checked in this experiment

Treat the via as a wire of length h (the board thickness) and diameter d, and the inductance is (h and d in mm, the answer in nH)

- **L ≈ 0.2 h (ln(4h / d) + 1)**. With h = 1.6 mm and d = 0.8 mm it is **0.99 nH** (rounded to 1 nH)
- With two side by side at spacing s, their shared magnetic flux (mutual inductance M ≈ 0.2 h (ln(2h / s) − 1 + s / h))
  keeps it from becoming half: **(L + M) / 2**. With s = 1.6 mm, M = 0.22 nH and two give **0.60 nH**

The reactance at frequency f is X = 2π (pi) f L. All of these are estimates (rough guides) that change with the thickness of the wire in the hole and the amount of solder.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/21-via-discontinuity.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 30 mm microstrip on CH0, via to GND (equivalent)
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 4,2 7,2 50 l=$\mathrm{TL}_1$
  L1: inductor 8,2 8,4 1n
  G1: ground 2,3
  G2: ground 8,4
wires:
  - J1.1 -- 4,2
  - 7,2 -- 8,2
  - J1.2 -- 2,3
notes:
  - text 5.5,2.7 center: 30 mm
  - text 8.6,3 left: via
```

</details>

- L1 is the **equivalent circuit** of the via (estimated at 1 nH for one, 0.6 nH for two close together)
- TL1 is the line of Fig. 2 (3.06 mm wide, 50 Ω, velocity factor 0.548)

## Wiring diagram

Cut two pieces of 40 mm × 20 mm from a 5×7 cm double-sided board.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/copper/21-via-discontinuity.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
title: Fig. 2 Line end to back GND
f: 2.4G
board:
  size: 40x20mm
  ground: back
sheets:
  - name: 1-via
    copper:
      L1: line 0,10 30,10 3.06mm
      V1: via 29,10
    parts:
      J1: sma left 10 CH0
  - name: 2-vias
    copper:
      L2: line 0,10 30,10 3.06mm
      V2: via 29,9.2
      V3: via 29,10.8
    parts:
      J2: sma left 10 CH0
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Board | Double-sided FR4, 1.6 mm thick, two pieces of 40 mm × 20 mm. The back is solid copper (GND) |
| Line | 3.06 mm wide on the front, 30 mm from the left edge. Peel off all the top copper except the line |
| Via | A 0.8 mm hole 1 mm before the end of the line. Pass tinned wire through, solder it to the line on the front and the ground plane on the back, and cut off the excess. Sheet 2 has two, 1.6 mm apart |
| Edge-mount SMA | Left edge. The center pin to the end of the line, the shell pins to the ground plane on the back |

- In the netlist of check, the center (pin 1) and the shell (pin 2) of J1 end up in the same GND because the via shorts the end.
  **The short is intended**
- Use a wire as thick as the hole and keep the solder on the front and back small (too much solder makes the wire thicker and shorter, L drops, and the comparison fails)

## Sweep settings

The instrument is a VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure (3 GHz is outside the range of the H4). The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 50 MHz–3 GHz |
| Points | 301 |
| Calibration | SOL (1 port), at the end of the CH0 cable, where the board's SMA plugs in |
| Port extension | Enter the delay of the line, 0.183 ns (30 mm ÷ (0.548 × c)) (1-10, 3-7) |
| Display | Reactance X of S11 |

**Before** port extension (the 30 mm of line still included). The screen you should see (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/21-via-discontinuity-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50M-3G 301
title: Fig. 3 Before port extension — the line hides the via
dut:
  - line 50 30mm vf 0.548
  - series L 1n
  - short
traces:
  - S11 x
markers:
  - 1G
  - 2.4G
  - 3G
```

</details>

**After** port extension (only the one via is left). The sweep and markers are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/21-via-discontinuity-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50M-3G 301
title: Fig. 4 After — 1 via (1 nH), X 15.1 Ω at 2.4 GHz
dut:
  - series L 1n
  - short
traces:
  - S11 x
markers:
  - 1G
  - 2.4G
  - 3G
```

</details>

## Values to check

Calculated values (from the estimate that treats a via as a series L).

| Frequency | X of Fig. 3 (before extension) | X of Fig. 4 (1 via, 1 nH) | 2 vias (0.6 nH) |
| --- | --- | --- | --- |
| 1 GHz | 162.5 Ω | **6.3 Ω** | 3.8 Ω |
| 2.4 GHz | −4.8 Ω | **15.1 Ω** | 9.0 Ω |
| 3 GHz | 38.9 Ω | **18.8 Ω** | 11.3 Ω |

- The X of Fig. 3 is the small X of the via turned a long way by the 30 mm line (158° at 2.4 GHz, the line label in Fig. 2).
  **When the reference plane is away from the via, the via cannot be read**. Move the reference plane to the base of the via with port extension
- Fig. 4 is a straight line with X proportional to frequency. **The slope gives L = X / (2π f)** (15.1 Ω at 2.4 GHz is 1.0 nH)
- 15 Ω at 2.4 GHz is not small compared with 50 Ω. **Take a bypass capacitor to GND with one via and
  the 1 nH of the via adds to the ESL of the capacitor (4-8)**, lowering the self-resonant frequency
- Two vias still give 0.6 nH, not half (0.5 nH), because two vias close together cannot cancel each other's magnetic flux.
  **Placing many vias apart from each other** works better (the rows of vias of the coplanar line, 5-16)
- If the X of the real board reads larger than the estimate, suspect the port extension value or the velocity factor of the line (use the value measured in 5-15)

## Verification with LTspice

`sim/21-via-discontinuity.cir` runs the `dut:` models of the figures through an LTspice AC analysis (50 Ω source, end shorted. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (line + 1 nH) | 1 GHz | X | 162.5 Ω | 162.54 Ω | Agrees |
| Fig. 3 | 2.4 GHz | X | −4.8 Ω | 4.76 Ω (magnitude) | Agrees |
| Fig. 3 | 3 GHz | X | 38.9 Ω | 38.89 Ω | Agrees |
| Fig. 4 (1 nH) | 1 GHz / 2.4 GHz / 3 GHz | X | 6.3 / 15.1 / 18.8 Ω | 6.28 / 15.08 / 18.85 Ω | Agrees |
| 2 vias (0.6 nH) | 1 GHz / 2.4 GHz / 3 GHz | X | 3.8 / 9.0 / 11.3 Ω | 3.77 / 9.05 / 11.31 Ω | Agrees |

</details>

im() in .meas returns the value without its sign, so magnitudes are compared (the sign of Fig. 3 at 2.4 GHz is negative from the reading of check).
The estimates of L and M (0.99 nH, 0.22 nH, 0.60 nH) are arithmetic with the equations above.

## Sources

Original work. The inductance of the via is an estimate from the approximation for the self-inductance of a round wire (the same form as the via equation of H. W. Johnson and M. Graham, *High-Speed Digital Design*, Prentice Hall, 1993).

See also: [Via (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Via_(electronics))
