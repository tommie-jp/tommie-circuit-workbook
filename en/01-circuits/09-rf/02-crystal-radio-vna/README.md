---
title: "Side note: 9-2 the tuned circuit on the VNA — the dip of parallel resonance"
ja: d315232b44140022b85b2b0b0c574588dfdf8770
---

# Side note: 9-2 the tuned circuit on the VNA — the dip of parallel resonance

A side note to [9-2 Germanium Radio](../02-crystal-radio.md). It is not an exercise, so it does not appear in the contents or the progress table.

With the LiteVNA64 in place of W1 and Scope, you can measure the resonant frequency and the sharpness of the tuned circuit (L1 in parallel with VC1) without a broadcast signal
(medium wave falls in its range, which starts at 50 kHz). Take the parallel pair of L1 and VC1 out of the circuit, insert it in **series**
between CH0 and CH1 as in the series fixture of 03-nanovna/03-fixtures/01-series-fixture.md (3-1), and sweep the Log Mag of S21 over 0.8–1.3 MHz.
At parallel resonance the impedance of L1 in parallel with VC1 becomes very large and the signal does not pass, so S21 has a deep dip only at f<sub>0</sub>.
The position of the dip is the tuned frequency, and it moves when you turn VC1.

The screen you should see (ideal model. A rough guide with VC1 = 100 pF and the loss of L1 taken as 158 kΩ in parallel (Q = 100), not a measurement).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/02-crystal-radio-vna/vna/README.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 0.8M-1.3M 401
title: Fig. 1 S21 of L1 250 µH ∥ VC1 100 pF — deep dip at f0
dut:
  - series L 250u cp 100p rp 158k
traces:
  - S21 logmag
markers:
  - 1.007M
```

</details>

- The dip is at f<sub>0</sub> = 1 / (2π√(250 µH × 100 pF)) ≈ 1.007 MHz. The figure reads about −64 dB at 1.007 MHz
- The narrower the dip, the smaller the loss of L1 (the higher the Q). The real one does not go as deep as −64 dB; the Q of the coil and leakage in the fixture make it shallower
- Turning VC1 over 20–260 pF moves the dip from about 2.2 MHz to 0.62 MHz (calculated values. It is lower by the stray capacitance of the wiring)
