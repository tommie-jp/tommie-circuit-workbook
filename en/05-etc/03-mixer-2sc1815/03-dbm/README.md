---
title: "Side note: what was left out of the comparison in 3-3 — the diode ring (DBM)"
ja: d559f563b6df7970ef80a02b98dceef9f9b196a2
---

# Side note: what was left out of the comparison in 3-3 — the diode ring (DBM)

A side note to [3-3 Comparing three mixers by simulation — conversion gain, leakage and P1dB](../03-compare.md). It is not an exercise, so it does not appear in the contents or the progress table.

The **diode ring** (double-balanced mixer, DBM), built from 4 Schottky diodes and 2 toroidal wideband transformers,
is a standard in receiver textbooks, but it is not included in this book. There are 3 reasons.

- **It does not fit the specification of 5 V, medium wave and 50 Ω.** It is a passive circuit, so its conversion gain is negative: −3.9 dB even with ideal switches, and −6 to −7 dB for real ones.
  The LO must be +7 dBm or more (enough power to open and close the diodes firmly). It is in a different class from the 3 mixers in the table of the exercise (0 to +1.5 dB, LO −10 to +7 dBm),
  and it depends the most on having an IF amplifier after it. Its advantage, a high P1dB (about +10 to +15 dBm), is of use only where strong stations are near
- **It is far harder to build.** You wind 2 toroidal cores with trifilar windings (3 wires wound together) and match the characteristics of the 4 diodes.
  It cannot be inserted into a breadboard; the transformers are laid flat on a perfboard and 6 wires are brought out. The parts for the figures exist
  (`transformer-ct2` for the schematic, and `transformer-ct2/toroid` with the part number `FT37-43` for the wiring diagram), so drawing it is not hard. The hard part is the work of winding
- **The principle is already explained in [9-12](../../../01-circuits/09-rf/12-balanced-mixer.md).** That exercise explains the −3.9 dB loss of the diode ring and then uses
  an IC with a Gilbert cell (SA612), which does the same job with transistors. The differential pair of 3-2 is half of that Gilbert cell, so
  this book also shows how "balance" works

If you want to try one, do not make it an exercise in building. Buy a ready-made DBM module (such as the Mini-Circuits ADE-1), use it as the DUT of
[8-7](../../../03-nanovna/08-amplifiers/07-mixer-isolation.md) of the NanoVNA book (port-to-port isolation of a mixer), and make it an exercise in measuring the conversion loss and P1dB.
To make an exercise of building your own ring mixer, the way of winding (number of turns, how the wires are combined) and the choice of diodes must be decided first. The parts for the figures exist.
