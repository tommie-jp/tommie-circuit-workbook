---
title: "Side note: why the Q of 8-21 levels off at 11 — the resistance made by the collector-base capacitance"
ja: 2240902a814e8b14ce67ce451ae48cebc7aa0063
---

# Side note: why the Q of 8-21 levels off at 11 — the resistance made by the collector-base capacitance

A side note to [8-21 Matching 50 Ω with the Link Winding of a Tuned Load — the Turns Ratio Changes the Selectivity (Q), and the Gain Has an Optimum Number of Turns (7 MHz)](../21-tuned-load-link.md). It is not an exercise, so it does not appear in the contents or the progress table.

The main line of the Intermediate tier (turns ratio and matching) does not need it, but where the "about 1.5 kΩ" of the exercise comes from is set down here.

With only the coil loss (15 kΩ) and r<sub>o</sub> (23 kΩ), Q<sub>L</sub> should keep rising as the link is reduced.

| Link | Turns ratio 23:n | Reflected resistance R<sub>r</sub> | R<sub>r</sub> ∥ R<sub>p</sub> ∥ r<sub>o</sub> | Q<sub>L</sub> (this equation) | 3 dB width (this equation) |
| --- | --- | --- | --- | --- | --- |
| 2 turns | 11.5 | 6.6 kΩ | 3.85 kΩ | 41 | 170 kHz |
| 4 turns | 5.75 | 1.65 kΩ | 1.40 kΩ | 15 | 480 kHz |
| 8 turns | 2.9 | 413 Ω | 395 Ω | 4.2 | 1.7 MHz |

**However, the Q<sub>L</sub> of this table is not reached.** In a common emitter at 7 MHz, the current that returns from the output to the base through the collector-base capacitance C<sub>ob</sub> (2 pF)
appears at the output multiplied by g<sub>m</sub>, and **the effect is the same as a resistance of about 1.5 kΩ connected in parallel with the collector** (the real part of the output admittance y<sub>22</sub>.
Calculation: with Z ≈ 100 Ω ∥ C<sub>π</sub> on the base side, Re[jωC<sub>ob</sub> (1 + g<sub>m</sub>Z)] ≈ 1 / 1.5 kΩ, where ω is omega). This is a load 10 times heavier than the coil loss (15 kΩ), and
the Q<sub>L</sub> in the table of the exercise (11.5, 7.7 and 3.3) is the value with this 1.5 kΩ included.

**To raise the Q, the right way is not to reduce the link but to change to a circuit that removes this load (common base, cascode, neutralization)**.
This is also why the RF stages of real receivers are built that way.
