---
title: "Side note: reading the tag resonance with the 7-25 loop"
ja: 5aec341bd03e70c7f88e0e4dd7c3ae12d8d3ee8e
---

# Side note: reading the tag resonance with the 7-25 loop

A side note to [7-25 RFID 13.56 MHz loop](../25-rfid-13mhz-loop.md). It is not an exercise, so it does not appear in the contents or the progress table.

A tag (an NFC sticker or card) forms a **parallel resonance** with its flat spiral coil and the input capacitance of its IC, and takes power from the magnetic field of this loop.
The tag has no terminals, so it cannot be connected directly to the VNA. Attach a small loop (2 turns, 3 cm in diameter, about 0.2 µH, rough guide) to CH0 and
lay the tag over it with one sheet of paper between them; through the coupling of the two coils, the resonance of the tag appears as a **peak of R** in S11.

The resonant frequency is f<sub>0</sub> = 1 / (2π√(L<sub>t</sub> C<sub>i</sub>)). Calculating with the input capacitance of the NTAG213, C<sub>i</sub> = 50.0 pF (typical value of the datasheet), and
a tag coil L<sub>t</sub> = 2.5 µH, a loss of 7.5 Ω (Q about 30) and a coupling coefficient k = 0.1 (all assumptions), it reads as follows (calculated values).

| Frequency | Z seen from the probe | Meaning |
| --- | --- | --- |
| 13.56 MHz | 0.5 + j18.5 Ω | Frequency of the reader |
| 14.01 MHz | 2.7 + j20.2 Ω | Half of the peak (lower side) |
| 14.24 MHz | 5.4 + j17.8 Ω | Resonance f<sub>0</sub> of the tag |
| 14.48 MHz | 2.7 + j15.4 Ω | Half of the peak (upper side) |

- f<sub>0</sub> = 14.24 MHz and the width at half the peak, 0.47 MHz, give Q ≈ 30. Tags are often tuned a little above 13.56 MHz (rough guide),
  because the resonance drops when the tag couples with the loop of the reader or with a neighboring tag
- The measured f<sub>0</sub> and C<sub>i</sub> give L<sub>t</sub> = 1 / ((2πf<sub>0</sub>)² C<sub>i</sub>). A different IC part number has a different C<sub>i</sub>
- The closer the tag, the higher and wider the peak, and its top moves too. Read f<sub>0</sub> with the tag as far away as the peak can still be read
- The dip of S11 is shallow, −1.66 dB. To see it in Log Mag, use a fine 0.5 dB/division
- `sim/25-rfid-13mhz-loop-tag.cir` of the exercise (an AC analysis with the two coils coupled by a K statement) confirmed that R and X agree at the four points of the table above
