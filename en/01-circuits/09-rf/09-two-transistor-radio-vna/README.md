---
title: "Side note: 9-9 the tuned circuit on the VNA — the parallel resonance of the bar antenna"
ja: 55b9606dc758d8ae62fbeaaf32877d9bc6c792ca
---

# Side note: 9-9 the tuned circuit on the VNA — the parallel resonance of the bar antenna

A side note to [9-9 Two-Transistor Radio — RF Amplification + AF Amplification](../09-two-transistor-radio.md). It is not an exercise, so it does not appear in the contents or the progress table.

With the LiteVNA64 in place of W1, you can measure just the parallel pair of the bar antenna's primary (about 530 µH) and the tuning capacitance (about 48 pF, VC1 and C<sub>T</sub> together)
without a broadcast signal. Take this parallel pair out of the circuit, insert it in **series** between CH0 and CH1, and sweep the Log Mag of S21 over 0.8–1.2 MHz.
At parallel resonance the impedance becomes very large and the signal does not pass, so there is a deep dip only at f<sub>0</sub>.
The series fixture of 03-nanovna/03-fixtures/01-series-fixture.md (3-1) can be used.

The screen you should see (ideal model. A rough guide with the loss of the coil taken as 333 kΩ in parallel (Q = 100), not a measurement).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/09-two-transistor-radio-vna/vna/README.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 0.8M-1.2M 401
title: Fig. 1 S21 of T1 pri. 530 µH ∥ 48 pF — deep dip at f0
dut:
  - series L 530u cp 48p rp 333k
traces:
  - S21 logmag
markers:
  - 0.998M
```

</details>

- The dip is at f<sub>0</sub> = 1 / (2π√(530 µH × 48 pF)) ≈ 0.998 MHz, and the figure reads about −70 dB at 0.998 MHz. It moves when you turn VC1
- The real one is not as deep as the figure. The Q of the coil, the placement of the bar antenna and leakage in the fixture make it shallower, and it also moves when a hand or metal comes near

## Verification with LTspice

The dip was checked by formula (no simulation was run). f<sub>0</sub> = 1/(2π√(LC)) = 0.998 MHz and the depth is 2Z<sub>0</sub>/(R<sub>p</sub> + 2Z<sub>0</sub>) = −70.5 dB, which agree with the readings of Fig. 1 (0.998 MHz, about −70 dB).
