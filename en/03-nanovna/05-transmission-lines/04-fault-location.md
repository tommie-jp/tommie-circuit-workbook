---
book: nanovna
chapter: 5
id: 5-4
title: Locating an open or a short (TDR)
tier: 50
source: 自作
board: —
device: H4
ja: e0970d23af40adb56f0cdaa8165d490e995a2e7e
---

# 5-4 Locating an open or a short (TDR)

When the cable to an antenna misbehaves, you want to find out, without cutting the cable, "is it broken somewhere,
or are the center conductor and the shield touching somewhere?" The TDR of 5-1 gives that distance from **the
position of the peak**. For a break (open) and for a short, the peak is at the same position and its shape also
looks the same: this exercise checks that weakness of TDR too.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/04-fault-location.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A cable broken (open) at 4 m
parts:
  J1: sma 2,2 mirror
  G1: ground 2,3
wires:
  - J1.1 -- 8,2
  - J1.2 -- 2,3
notes:
  - text 2,1 center: CH0
  - text 5,5 center: broken at 4 m (open beyond)
  - text 8.2,2: open
```

</details>

The end (b8) stands for the point beyond the break and is left open on purpose.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures the cable itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 1 MHz–900 MHz |
| Points | 401 (TDR needs an evenly spaced sweep) |
| Calibration | SOLT. Open / Short / Load / Thru at the root of the cable (the SMA of CH0) |
| Display | S11 TDR (velocity factor 0.66) |

The screen you should see (ideal model), for a break (open).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/04-fault-location-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-900M 401
title: Fig. 2 Broken (open) at 4 m — the TDR peak stands at 4 m
dut:
  - line 50 4m vf 0.66
  - open
traces:
  - S11 tdr vf 0.66
```

</details>

At the same distance, but with **the center conductor shorted to the shield** instead of a break.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/04-fault-location-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-900M 401
title: Fig. 3 Shorted at 4 m — peak at 4 m, upward, as for open
dut:
  - line 50 4m vf 0.66
  - short
traces:
  - S11 tdr vf 0.66
```

</details>

## Values to check

| Item | Open (break) | Short |
| --- | --- | --- |
| Peak position | about 4 m | about 4 m (the same) |
| Peak shape (this TDR) | upward peak | upward peak (cannot be told apart) |

What this shows:

- **As long as you can read the peak position, you get the distance to the fault for both a break and a short.**
  Measuring at the root gives a good idea without climbing onto the roof or opening the wall
  the cable runs through
- On the other hand, this TDR (the inverse Fourier transform of the band-pass S11 as it is) **does not tell open from
  short**: the direction and height of the peak are almost the same. To tell them apart you need a step-response
  TDR that includes low frequencies (a dedicated instrument), or a separate check of the DC resistance with a
  multimeter
- In practice it is quicker to "check continuity with a multimeter first, then find only the distance with TDR".
  Split the roles: TDR is the tool **for finding the distance**, and continuity is checked with another tool

## Verification with LTspice

The TDR peak does not come out of an LTspice AC analysis directly, so it was checked by arithmetic (not applicable). The one-way delay of the lossless line is TD = 4 m / (0.66 × 2.998×10<sup>8</sup> m/s) = 20.2 ns, and
the 40.4 ns round trip corresponds to a distance of 4 m. Open and short both reflect with a magnitude of 1 (only the sign is opposite), and this TDR looks only at the magnitude, so the peak position and shape are the same. As the text says.

## Sources

Original work.

See also: [Time-domain reflectometry (Wikipedia)](https://en.wikipedia.org/wiki/Time-domain_reflectometry), [Network analyzer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ネットワーク・アナライザ)
