---
book: nanovna
chapter: 2
id: 2-7
title: TDR (time domain) settings
tier: 100
source: 自作 (メニューの名前は NanoVNA-D (DiSlord 版) のファームウェア)
board: —
device: H4
ja: c50a840b70c8db562bcb4c24c6ac104e8d1c5f2d
---

# 2-7 TDR (time domain) settings

The NanoVNA sweeps the frequency and measures S11. An inverse Fourier transform of that S11 gives
a picture of **the time from sending a pulse until the reflection comes back**. This is **TDR** (Time Domain
Reflectometry). Multiply the time by the speed and you can read where in the cable the reflection happened (the distance).
How good the TDR picture is **depends on the sweep settings**. Look at a 3 m cable with its end open
in two ways, with different settings. Measuring the length of a cable is 5-1, and the position of a break is 5-4.

## Settings and equations

| What is set | Equation | Decided by |
| --- | --- | --- |
| frequency step Δf (Δ is delta) | (stop − start) / (points − 1) | range and points |
| maximum visible distance | VF × c / (2 × Δf) | **the finer Δf, the farther** (increase the points) |
| distance resolution (rough guide) | VF × c / (2 × (stop − start)) | **the wider the range, the finer** (raise the stop) |
| distance to a reflection | VF × c × t / 2 | half the round-trip time t |

c = 3.0 × 10⁸ m/s, and VF is the velocity factor (5-2). The division by 2 is because the trip is there and back. With a window
applied (WINDOW below), the resolution is wider than this rough guide.

## Operation on the H4

| # | Action | Content |
| --- | --- | --- |
| 1 | Decide the range and points, and do SOLT | calibrate at the near end of the cable (where the cable to be measured plugs in) (1-5) |
| 2 | DISPLAY → FORMAT S11 (REFL) → LINEAR | TDR applies to the S11 trace. Magnitude is the easiest to read |
| 3 | DISPLAY → TRANSFORM → TRANSFORM ON | the horizontal axis changes to time |
| 4 | In the same menu choose LOW PASS IMPULSE / LOW PASS STEP / BANDPASS | table below |
| 5 | Choose WINDOW from MINIMUM / NORMAL / MAXIMUM | MINIMUM gives a narrow peak but small side peaks at its foot. MAXIMUM gives a clean foot but a wide peak |
| 6 | Enter the VF of the cable in VELOCITY F. as a percentage (66 and so on) | the distance shown by the markers is set by this value |

| Transform | Start frequency | What it shows |
| --- | --- | --- |
| BANDPASS | anything | only the position of the reflection (it cannot tell open from short) |
| LOW PASS IMPULSE | **set it low**. The user guide says 50 kHz. Matching it further to **stop ÷ points** makes the frequencies run start × 1, 2, 3 … (rough guide) | the position and sign of the reflection (open points up, short points down) |
| LOW PASS STEP | same as above | changes in the line impedance (steps up and down) |

The `vna` figures in this textbook are drawn on the same idea as BANDPASS (the position of the peak is the place of the reflection;
open and short are not told apart).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/circuit/07-tdr-settings.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 3 m coax at the end of CH0 (end open)
points:
  open: 7,1.88
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  T1: tline 4,1.88 open 50
wires:
  - M1.CH0 -| 4,1.88
notes:
  - text 5.5,2.5 blue center: 3 m, VF 0.66
  - text 7.5,1.5 blue: end open
```

</details>

- T1 is 3 m of 50 Ω coax (one with a polyethylene dielectric such as RG-58, VF 0.66). Nothing is connected to its end, so
  check says "T1.2 is not connected to anything". **Leaving the end open is intended**

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

This exercise has no wiring diagram: it is about the settings for measuring a coaxial cable, and there is no circuit to build (the end of the cable is just left open).

| Item | Fig. 2 | Fig. 3 |
| --- | --- | --- |
| Range | 1 MHz–900 MHz | 1 MHz–300 MHz |
| Points | 401 | 101 |
| Δf | 2.2475 MHz | 2.99 MHz |
| Maximum visible distance | 44.0 m | 33.1 m |
| Resolution (rough guide) | 0.11 m | 0.33 m |
| Calibration | SOLT over each range (1-4) | same as left |
| Display | S11 TDR, VF 0.66 | same as left |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/07-tdr-settings-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-900M 401
title: Fig. 2 1–900 MHz, 401 points — open 3 m peak is narrow
dut:
  - line 50 3m vf 0.66
  - open
traces:
  - S11 tdr vf 0.66
```

</details>

Reduce the range to 300 MHz and the points to 101. The cable is the same.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/07-tdr-settings-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 1–300 MHz, 101 points — same peak 3 times wider
dut:
  - line 50 3m vf 0.66
  - open
traces:
  - S11 tdr vf 0.66
```

</details>

- In both, the peak stands at **3 m** (round trip 30.3 ns). The position does not depend on the settings
- Fig. 3 has 1/3 of the range, so **the peak is about 3 times wider**. Two reflections close together (a connector and a
  discontinuity just past it, for example) melt into one peak with the settings of Fig. 3
- The maximum visible distance is 44.0 m in Fig. 2 and 33.1 m in Fig. 3. **The reflection from a cable longer than the maximum
  folds back and appears nearer** (for a long cable, increase the points or narrow the range to make Δf
  finer; but narrowing the range lowers the resolution)
- If the VF is entered wrong, the position of the peak (the distance) shifts by that ratio. How to measure the VF is in 5-2

## Values to check

| What to look at | Fig. 2 | Fig. 3 | Equation |
| --- | --- | --- | --- |
| peak position (check reading) | 3.009 m (30.42 ns) | 3.005 m (30.37 ns) | 3 m (round trip 2 × 3 / (0.66 × c) = 30.3 ns) |
| maximum visible distance | 44.0 m | 33.1 m | VF × c / (2Δf) |
| rough guide to resolution | 0.11 m | 0.33 m | VF × c / (2 × range) |

(Calculated values. The peak position is slightly off 3 m because of the step between time points.)

**To see far, use points; to see finely, use range.** Decide them to suit the length of the cable being measured, within the limits of the H4 (1.5 GHz; the points are
101–401 depending on the firmware version).

## Verification with LTspice (not applicable)

This exercise is about time-domain settings, and there is no circuit to calculate (an inverse Fourier transform of S11 is not a reading of a SPICE AC analysis). The equations were checked by arithmetic.
Δf = 899 MHz ÷ 400 = 2.2475 MHz (Fig. 2) and 299 MHz ÷ 100 = 2.99 MHz (Fig. 3). Maximum visible distance VF × c / (2Δf) = 0.66 × 3.0 × 10⁸ ÷ (2 × 2.2475 MHz) = 44.0 m, and 33.1 m for Fig. 3.
Rough guide to resolution VF × c / (2 × range) = 0.66 × 3.0 × 10⁸ ÷ (2 × 899 MHz) = 0.11 m, and 0.33 m for Fig. 3. Round-trip time 2 × 3 m ÷ (0.66 × c) = 30.3 ns. All agree with the text.
The open line (`line 50 3m vf 0.66` + open in Fig. 2 and Fig. 3) is the same model as `sim/10-port-extension.cir` of 1-10, which confirmed that S11 stays at 0 dB and only the phase turns.

## Sources

Original work. The menu names are those of the
[NanoVNA-D (DiSlord version)](https://github.com/DiSlord/NanoVNA-D) firmware.
Setting the low-pass start to 50 kHz, and the stop frequency and points deciding the resolution and the visible length, come from the time-domain section of the
[NanoVNA user guide (cho45)](https://cho45.github.io/NanoVNA-manual/).
