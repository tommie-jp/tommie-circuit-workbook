---
book: nanovna
chapter: 5
id: 5-7
title: Stubs (open and shorted)
tier: 100
source: 自作
board: —
device: H4
ja: 57eccdf741d50f6f9772b4b4648e9c3f3fdca811
---

# 5-7 Stubs (open and shorted)

A short cable that branches off the signal path and has a closed far end is a **stub**.
In 5-2 the velocity factor came from the notches of a stub with an open far end. Here **the far end of a cable of the
same length is switched between open and short**, and the exercise checks that the notches fall exactly in alternate
places. It uses a cable 1 m long with a velocity factor of 0.66 (the same one as in 5-2).

## Schematic

Join CH0 and CH1 directly with an SMA T adapter and plug the 1 m cable into the third port of the T
(the same idea as the parallel fixture of 3-2). The far end is open (Fig. 1) or shorted (Fig. 2).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/07-stub-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 An open stub (1 m) branched off with a T
points:
  open: 5,4
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  TL1: tline 5,2 open 50 l=$\mathrm{TL}_1$
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 5,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,4.2 center: open
  - text 5.3,3.5 left: 1 m, vf 0.66
```

</details>

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/07-stub-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 A shorted stub (1 m) branched off with a T
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  TL1: tline 5,2 5,4 50 l=$\mathrm{TL}_1$
  G1: ground 2,3
  G2: ground 8,3
  G3: ground 5,4
wires:
  - J1.1 -- 5,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5.3,3.5 left: 1 m, vf 0.66
```

</details>

- The shield of TL1 connects to the outside of the T (GND). The figure shows it with a single line symbol
- For the short, plug an SMA short plug (the Short of the calibration kit) onto the far end. For the open, plug in
  nothing. The far end of TL1 in Fig. 1 (d5) is left open on purpose
  (this is why check says "connected to nothing")

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it opens or shorts the far end of a coaxial cable and branches it off with a T adapter, so there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz (same as 5-2) |
| Points | 301 |
| Calibration | SOLT. Open / Short / Load / Thru at the ends of the two cables. Plug in the T afterwards |
| Display | S21 Log Mag |

The markers sit at the same 4 points in both figures (the two notches of the open stub and the two of the shorted stub).
The screen you should see (ideal model). Far end open.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/07-stub-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 301
title: Fig. 3 Open stub — dips at odd λ/4 (markers 1 and 3)
dut:
  - shunt line 50 1m vf 0.66 open
traces:
  - S21 logmag
markers:
  - 49.4658M
  - 98.9316M
  - 148.3973M
  - 197.8631M
```

</details>

Far end shorted. The sweep and markers are the same as in Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/07-stub-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 301
title: Fig. 4 Shorted stub — dips at λ/2 (markers 2, 4) and low f
dut:
  - shunt line 50 1m vf 0.66 short
traces:
  - S21 logmag
markers:
  - 49.4658M
  - 98.9316M
  - 148.3973M
  - 197.8631M
```

</details>

## Values to check

Calculated values. f₀ = vf·c / (4L) = 0.66 × 2.998×10⁸ / 4 ≈ 49.47 MHz (the frequency at which the length is exactly λ/4, with λ (lambda) the wavelength).
The Z at the entrance of the stub is **−jZ₀ cot βl (β is beta)** when open and **+jZ₀ tan βl** when shorted (βl = 2πl/λ, with π (pi)).
Where Z becomes 0 the signal escapes to ground, and S21 drops.

| Marker | Frequency | Length | S21 of the open stub | S21 of the shorted stub |
| --- | --- | --- | --- | --- |
| 1 | 49.47 MHz (f₀) | λ/4 | −111 dB (notch) | 0 dB (passes) |
| 2 | 98.93 MHz (2f₀) | λ/2 | 0 dB (passes) | −105 dB (notch) |
| 3 | 148.40 MHz (3f₀) | 3λ/4 | −114 dB (notch) | 0 dB (passes) |
| 4 | 197.86 MHz (4f₀) | λ | 0 dB (passes) | −106 dB (notch) |

- The notch depth is the ideal model computed **at exactly that frequency**. The trace in the figure steps over the
  bottom of the notch at the 301-point spacing (about 1 MHz), so it only appears to go down to −30 to −40 dB. A real cable also has
  loss, so the depth is finite and varies (as in 5-2). **What you read is the frequency of the notch**
- The shorted stub **also drops at low frequency (around 1 MHz)**. When the length is short compared with λ,
  the shorted stub is just a short wire (a small inductance) and lets the signal escape to ground

What this shows:

- **Switching between open and short swaps the notches and the passing points exactly**. A λ/4
  line turns the "open" at its far end into a "short" at its entrance, and a "short" into an "open".
  At λ/2 the state of the far end appears unchanged at the entrance
- Between its notches (f₀, 3f₀) the shorted stub looks open, the same as **nothing connected to
  the line**. This property makes a support that passes DC (it is shorted) yet does not get in the way at the
  chosen frequency (a λ/4 shorted stub). It is used to drain static at the feed point of an
  antenna
- With one 1 m cable the stub alternates between open and short every f₀, so to drop just one chosen
  point, the plain way is to **use the lowest notch**. Practical use of coaxial stub notches is covered in 6-18

## Verification with LTspice

`sim/07-stub.cir` runs the `dut:` model of the figures through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 49.4658 MHz | S21 | −110.99 dB | −109.65 dB | Agrees |
| Fig. 3 | 98.9316 MHz | S21 | 0.00 dB | 0.00 dB | Agrees |
| Fig. 3 | 148.3973 MHz | S21 | −113.50 dB | −90.73 dB | Agrees |
| Fig. 3 | 197.8631 MHz | S21 | 0.00 dB | 0.00 dB | Agrees |
| Fig. 4 | 49.4658 MHz | S21 | 0.00 dB | 0.00 dB | Agrees |
| Fig. 4 | 98.9316 MHz | S21 | −104.97 dB | −98.96 dB | Agrees |
| Fig. 4 | 148.3973 MHz | S21 | 0.00 dB | 0.00 dB | Agrees |
| Fig. 4 | 197.8631 MHz | S21 | −106.13 dB | −86.81 dB | Agrees |

</details>

All 8 points agree with the figure readings.

## Sources

Original work.

See also: [Transmission line (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/伝送線路), [Stub (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Stub_%28electronics%29)
