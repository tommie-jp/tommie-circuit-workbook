---
title: "Side note: 3-5 the crystal on the VNA — series resonance and parallel resonance"
ja: dce927348e65d45d7b2990d93612ca1737b36e16
---

# Side note: 3-5 the crystal on the VNA — series resonance and parallel resonance

A side note to [3-5 Crystal oscillation — CMOS inverter plus crystal](../05-crystal-oscillator.md). It is not an exercise, so it does not appear in the contents or the progress table.

Before building the crystal into the oscillator circuit, you can check its own resonance with S21 of the LiteVNA64 (its lower limit is 50 kHz, so 4 MHz is in range).
Insert the crystal in series between CH0 and CH1, as in the series fixture of 3-1 of the NanoVNA book, and after calibration sweep the Log Mag of S21 over 3.99–4.02 MHz.
At the series resonance f<sub>s</sub> the signal passes well, and at the parallel resonance f<sub>p</sub> just above it the signal does not pass.
The frequency of the oscillator circuit falls between these two (at the point set by the 22 pF load capacitors). Details of how to measure and read are in
03-nanovna/04-components/06-crystal.md (4-6).

The screen you should see (ideal model. A rough guide that assumes C<sub>m</sub> = 31.66 fF, L<sub>m</sub> = 50 mH, R<sub>m</sub> = 50 Ω and C<sub>0</sub> = 5 pF as typical values of a 4 MHz HC-49/U, not a measurement).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/05-crystal-vna/vna/README.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 3.99M-4.02M 401
title: Fig. 1 S21 of a 4 MHz crystal — fs passes, fp blocks
dut:
  - series C 31.66f esl 50m esr 50 cp 5p
traces:
  - S21 logmag
markers:
  - 4.0002M
  - 4.0128M
```

</details>

f<sub>p</sub> = f<sub>s</sub>·√(1 + C<sub>m</sub>/C<sub>0</sub>) ≈ 4.0128 MHz, about 13 kHz above f<sub>s</sub>.
The figure reads −3.6 dB at f<sub>s</sub> (4.000 MHz) (it does not reach 0 dB because R<sub>m</sub> = 50 Ω sits in series between the two 50 Ω),
and −82 dB at f<sub>p</sub> (4.013 MHz).
The marking on the crystal (4.000 MHz) is the frequency with the load capacitance attached (here about 11 pF, C1 and C2 in series),
so it is correct for it to lie between the f<sub>s</sub> and f<sub>p</sub> measured on the crystal alone.
