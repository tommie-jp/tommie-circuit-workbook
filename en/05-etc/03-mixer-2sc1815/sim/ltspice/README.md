---
title: Cross-check with LTspice
ja: a65f06f6204079246daf6f928d54815bf5427347
---

# Cross-check with LTspice

The ngspice results were cross-checked with LTspice (the Windows version, run from WSL). The netlists are the same as the ones `compare_gain.py` and `diff_output.py` write,
with `.tran 0 1.4m 0 25n` and `.options plotwinsize=0` added at the end (so that the waveform is not thinned out).
In both simulators the size at 455 kHz was read from an FFT of the last 1 ms with a Hann window (`amp` in `compare_gain.py`).

| Netlist | Conditions | ngspice | LTspice |
| --- | --- | --- | --- |
| `fet_r7.cir` | 3SK291, LO +7 dBm, R7 2 kΩ | +1.24 dB | +1.20 dB |
| `fet_nor7.cir` | 3SK291, LO +7 dBm, no R7 | +6.27 dB | +6.20 dB |
| `single_r7.cir` | one transistor, LO +7 dBm, R7 2 kΩ | +10.58 dB | +10.56 dB |
| `single_nor7.cir` | one transistor, LO +7 dBm, no R7 | +15.80 dB | +15.76 dB |
| `diffnew_r7.cir` | differential pair (3-2), LO 0 dBm, R7 2 kΩ | +0.34 dB (at the mirror output, RF is −35.9 dB relative to the IF) | +0.33 dB (−36.1 dB) |
| `diffnew_nor7.cir` | differential pair (3-2), LO 0 dBm, no R7 | +5.05 dB (−40.6 dB) | +5.03 dB (−40.6 dB) |

RF −30 dBm, source 0 Ω. The gain is the power at IF OUT (50 Ω) ÷ the available power of the RF. The differences are within 0.1 dB.
