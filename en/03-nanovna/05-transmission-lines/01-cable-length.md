---
book: nanovna
chapter: 5
id: 5-1
title: Cable S21 and length (TDR)
tier: 50
source: 自作
board: —
device: H4
ja: cc8c3833136603ac457f8442015da219504a13ac
---

# 5-1 Cable S21 and length (TDR)

Whether the far end of a coaxial cable is open or shorted can be read from the phase of S11, but **how long
the cable is** is hard to read from a frequency-domain plot. **TDR (time-domain reflectometry)**, the inverse
Fourier transform of S11, puts the peak right at the distance. This exercise checks it with a 5 m coaxial
cable (far end open).

## Schematic

Connect the 5 m cable to CH0 and leave the far end open.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/01-cable-length.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 5 m cable with its far end open
parts:
  J1: sma 2,2 mirror
  G1: ground 2,3
wires:
  - J1.1 -- 8,2
  - J1.2 -- 2,3
notes:
  - text 2,1 center: CH0
  - text 5,5 center: 5 m coaxial cable
  - text 8.2,2: open
```

</details>

The far end (b8) is connected to nothing and is left open on purpose.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures the cable itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 1 MHz–900 MHz |
| Points | 401 (TDR needs an evenly spaced sweep) |
| Calibration | SOLT. Open / Short / Load / Thru at the root of the cable (the SMA of CH0) |
| Display | S11 TDR (velocity factor 0.66) and Log Mag |

The screen you should see (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/01-cable-length.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-900M 401
title: Fig. 2 TDR peak at the 5 m end (Log Mag flat at 0 dB)
dut:
  - line 50 5m vf 0.66
  - open
traces:
  - S11 tdr vf 0.66
  - S11 logmag
notes:
  - text 450M 0dB: total reflection, 0 dB (open or short)
```

</details>

## Values to check

The horizontal axis of the TDR is distance (converted with the velocity factor). The position of the peak is the
distance to the far end of the cable. With this model and sweep, `check` reports the peak at **4.99 m**. The
difference from 5 m is the discretization error of 401 points, and the value nearly matches the physical length of the cable.

| Item | Value |
| --- | --- |
| Peak position | about 5 m (calculated 4.99 m, the physical length itself) |
| S11 Log Mag | 0 dB (total reflection. An ideal lossless line, so constant at every frequency) |

What this shows:

- **Reading the position of the TDR peak gives the length of the cable.** Even for a coiled cable whose
  end you cannot see, you can find its length and the state along the way
- Log Mag (S11), on the other hand, is **always 0 dB as long as the reflection is total**. Open and short both
  give the same 0 dB, so Log Mag alone tells neither "open or short" nor "how long". This is why
  TDR is needed
- The range visible along the horizontal axis is set by the point spacing of the sweep (1 / point spacing). With this sweep
  (point spacing 2.25 MHz) you can see up to about 44 m round trip (calculated value). To see farther,
  increase the number of points or narrow the range

## Verification with LTspice

The TDR peak (the reflection converted to the time domain) does not come out of an LTspice AC analysis directly, so it was checked by arithmetic (not applicable). The one-way delay of the lossless line is TD = 5 m / (0.66 × 2.998×10<sup>8</sup> m/s) = 25.3 ns.
The reflection from the open end comes back after the 50.5 ns round trip, which is 5 m as a distance. The 4.99 m (50.40 ns) of `check` agrees within the offset from the discretization of 401 points.
The visible range is 1 / point spacing (2.2475 MHz) = 445 ns round trip, that is 0.66 × 2.998×10<sup>8</sup> × 445 ns / 2 ≈ 44 m, which agrees with "about 44 m" in the text.

## Sources

Original work.

See also: [Coaxial cable (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/同軸ケーブル), [Transmission line (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/伝送線路)
