---
title: Rules of the circuits book
ja: 35642d8592326c9b80e7b20d5f099d2568669ea4
---

# Rules of the circuits book

These are the rules that the exercises in [the circuits book (in Japanese)](../../01-circuits/README.md) follow. They are also a rough guide when you build an exercise or collect parts and instruments.

- [Usable range of each board](#usable-range-of-each-board-limits-used-in-this-textbook) (voltage, current and frequency, and the frequency ranges of transistors and part shapes)
- [Standard instruments and how to choose](#standard-instruments-and-how-to-choose-this-textbook)
- [Standard parts, microcontroller and languages](#standard-parts-microcontroller-and-languages-this-textbook)

## Usable range of each board (limits used in this textbook)

A board is drawn in a figure only for a circuit that fits in the ranges below. The numbers are **a rough guide chosen on the safe side, and they have not been measured**.
When a reader may doubt that a circuit fits, the exercise says why it does. A circuit that goes beyond the range moves to the next board.

| | Breadboard | Perfboard | Copper-clad board |
| --- | --- | --- | --- |
| Voltage | 12 V or less continuous (DC or AC RMS), 20 V or less at the peak | (same) | 12 V or less continuous |
| Current | 200 mA or less continuous and 300 mA or less at the peak for each wire through one hole. **500 mA or less for the whole board** | 500 mA or less continuous and 1 A or less at the peak for each wire or pad. 2 A or less for the whole board | Power 100 mW or less (transmission stays within the limits of a very-low-power radio station). Traces and islands at least 3 mm wide, current 500 mA or less, temperature rise 10 °C or less, gaps at least 0.3 mm |
| Frequency | The circuit built on the board runs at **3 MHz or less** | 10 MHz or less (1 MHz or less is safer. Up to 10 MHz only for a simple circuit with short wiring, a good GND and decoupling) | Above 10 MHz, up to 1 GHz |
| Standard boards | `half` → `full` → full + half → full + full (avoid `mini`) | 5×7 → 7×9 → 9×15 → 10×15 → 12×18 cm | FR-4, 1.6 mm, double-sided, 1 oz. 5×7 → 7×10 → 10×15 → 10×20 → 12×18 → 15×20 → 20×30 cm |

- High frequencies inside a module off the board (the oscillation of a DDS, 2.4 GHz radio) do not count, as long as only SPI and power pass through the board
- When a measurement sweep goes beyond the range (for example a VNA sweep up to 100 MHz), the exercise says that the part beyond the range is a rough guide that includes the stray capacitance of the board
- Mains power (100 V AC) is not used on any board
- **When the frequency limit puts a circuit on a copper-clad board, its low-frequency audio amplifier and power supply still go on a separate perfboard where possible** (when the circuit has an amplifier stage). Draw one figure per board and give the reason for the split in the exercise
- **Every exercise has a wiring diagram, an Analog Discovery 3 and an oscilloscope figure unless there is a particular reason not to** (the section on writing in CONTRIBUTING.md (in Japanese) lists the valid reasons). An exercise that does not use a breadboard says why (the frequency is above 3 MHz, the current is out of range, the result is meant to be kept, and so on). The same applies to exercises that use a perfboard or a copper-clad board

**Standard transistors and FETs and their frequency ranges** (a rough guide for this textbook. The values come from f<sub>T</sub> and the capacitances in the datasheets and have not been measured)

| Priority | Part | Use | Frequency range |
| --- | --- | --- | --- |
| 1 | 2SC1815 (NPN, TO-92, f<sub>T</sub> 80 MHz minimum) | Amplification (AF, IF, RF for AM) | 8 MHz or less (1/10 of f<sub>T</sub>) |
| 1 | 2SC1815 | Oscillation, detection, switching | 27 MHz or less (1/3 of f<sub>T</sub>). Not used around 80 MHz |
| 2 | 2N7000 (N-channel MOSFET, TO-92) | Switch, driver (PWM, LED, relay) | 100 kHz or less as standard, 1 MHz at most |
| 2 | 2N7000 | Analog amplification | 1 MHz or less. Not used for RF |
| 3 | 2SC3355L (NPN, TO-92, f<sub>T</sub> 7 GHz typical. Pins are B, E, C from the left, seen from the flat side) | Oscillation and amplification at 30–110 MHz | 1 GHz or less. The second choice is the 2N3904 (its f<sub>T</sub> falls at low current) |

- As a rough guide, the upper limit is 1/10 of f<sub>T</sub> for amplification (a current gain of about 10 remains) and 1/3 of f<sub>T</sub> for oscillation and switching (about 3 remains)
- An exercise that uses a part outside these ranges either changes the part or gives the reason for using it

**Part shapes and frequency ranges** (a rough guide for this textbook. The ESL is estimated at about 5 nH for the body and pins of a leaded part (two holes' worth at the 7 nH/cm of 4-7 of the NanoVNA book) and about 0.5 nH for a 1608 chip. The usable range is **1/4 of the self-resonant frequency (SRF) or less** (a value error of +7 %). These are calculated values and have not been measured)

In this table, "NanoVNA" followed by a number is an exercise of the NanoVNA book (03-nanovna).

| Part | 3 MHz or less | 3–30 MHz | 30–300 MHz | 300 MHz–1 GHz |
| --- | --- | --- | --- | --- |
| Resistor (leaded, 1/4 W carbon film or metal film) | Usable | Usable. For terminations and attenuators in a 50 Ω system use metal film with the shortest pins (5 nH is j0.9 Ω at 30 MHz) | Usable with the shortest pins. 5 nH is j9 Ω at 300 MHz, so a chip is safer in a 50 Ω system above 100 MHz | Chip (NanoVNA 4-20) |
| Ceramic capacitor (leaded, disc or multilayer) | Usable. The SRF of 0.1 µF is about 11 MHz (NanoVNA 4-2) | 330 pF or less (2.7 nF or less at 10 MHz) | Limited to 28 pF or less at 100 MHz and 3 pF or less at 300 MHz → chip | Chip 1608 or 1005 (3 pF or less at 1 GHz) |
| Film capacitor (leaded) | Usable (audio, time constants) | Not used. Change to ceramic (CH / C0G) | Not used | Not used |
| Electrolytic capacitor | 100 kHz or less where the value matters (time constants, filters). For supply decoupling, in parallel with a ceramic (NanoVNA 4-3) | Decoupling only, in parallel with a ceramic | (same as left) | (same as left) |
| Inductor (axial, color code) | 47 µH or less is safe. Use 100 µH only after measuring its SRF by the method of NanoVNA 4-4 | 1 µH or less (4.7 µH or less at 10 MHz). Q 40–60. Examples: 78FR33K (Q 40 at 25 MHz, SRF 335 MHz), 78FR56K (SRF 245 MHz) | Up to 100 MHz for 100 nH or less (the 5 nH of the pins is 5 % of the value). Above that, air-core or chip | Not used |
| Inductor (toroid, hand-wound) | FT37-61 (up to somewhat above 10 MHz). FT37-43 for chokes and transformers (NanoVNA 4-14) | T37-2 (2–30 MHz, A<sub>L</sub> 4.0 nH/turn²). As a rough guide, its Q is 2 to 3 times that of an axial inductor | Up to the range of T37-6 (10–50 MHz, A<sub>L</sub> 3.0 nH/turn²). Above that, air-core | Not used → air-core or a transmission line |
| Inductor (air-core, hand-wound) | Not suitable, too many turns | Usable. 10 turns of 0.5 mm wire at φ6 mm give 0.33–0.46 µH (winding length 8–5 mm). The spacing changes the value by about 20 %, so adjust it with a VNA | Standard. A few to 10 turns at φ5–6 mm | 1 to 3 turns, or a pattern on the board (NanoVNA 7-18) |
| Chip part (1608 / 2012 R, C, L) | Usable, but with no advantage (a perfboard needs a breakout board) | (same as left). The Q of a chip inductor is 20–50, equal to or lower than that of an axial one | Standard, soldered directly to a copper-clad board (NanoVNA 4-17) | Standard |
| Transistor package | TO-92 | TO-92 | TO-92 with the shortest pins (the 2SC3355L is usable up to 1 GHz in TO-92) | TO-92 (2SC3355L) or SOT-23. For GHz, an MMIC (NanoVNA 8-6) |

- The bands match the table of boards: a breadboard up to 3 MHz, a perfboard up to 10 MHz, and a copper-clad board above that.
  The perfboard fixture with edge-mount SMA connectors in the NanoVNA book can be trusted up to 30 MHz (3-6 of the NanoVNA book), so the 3–30 MHz filter (6-1 of the NanoVNA book) is built on that fixture
- "Usable" means that the value does not shift. Decoupling only needs a small |Z|, so a capacitor may work near its SRF (4-2 of the NanoVNA book)
- An exercise that uses a part outside the table shows a figure with the measured SRF or Q (4-2 and 4-4 of the NanoVNA book), or gives the reason
- Examples of the grounds: [the Bourns 78F series datasheet](https://www.bourns.com/docs/Product-Datasheets/78F_series.pdf) (Q and SRF of axial inductors),
  and "Comparison with parasitics included" in [6-1 of the NanoVNA book](../03-nanovna/06-filters/01-lc-lowpass.md) (a table that compares axial, hand-wound and chip inductors in LTspice)

## Standard instruments and how to choose (this textbook)

The standard instruments are the following models, which the author owns and which are widely used (the text gives a specification figure only when it has been verified).

| Kind | Standard | Reason |
| --- | --- | --- |
| Spectrum analyzer | tinySA Ultra ZS405 | The author owns it. Widely used |
| VNA | LiteVNA64 | (same) |
| USB instrument (oscilloscope, waveform generator, power supply) | Analog Discovery 3 (AD3) | (same). For checking three-phase power, the book also shows a way to measure with two Analog Discovery units |

### Which instrument to check with

| What to check | Instrument | Range |
| --- | --- | --- |
| The waveform in time matters (shape, rise, envelope, pulse) | The oscilloscope of the Analog Discovery | 10 MHz or less |
| The spectrum matters (carrier, harmonics, images, sidebands) | Analog Discovery at 10 MHz or less, tinySA above that | The tinySA covers 100 kHz–800 MHz in normal mode |
| S11, S21, impedance, SWR, LOGMAG, phase, Smith | VNA | The frequency range of the model |
| DC voltage, DC current, resistance | Multimeter. The power supply is Supplies of the Analog Discovery | |

- Check an RF output with both the oscilloscope and the tinySA. The oscilloscope of this textbook cannot show the waveform of an output above 10 MHz, so check that output by its spectrum on the tinySA
- When both the waveform and the spectrum matter, the exercise shows both if the frequency is 10 MHz or less
- State the difference in input impedance. The Analog Discovery has 1 MΩ and hardly loads the circuit. The tinySA and the VNA have 50 Ω, so do not connect them directly to a high-impedance node
- State the input limits. The input of the tinySA Ultra has an absolute maximum of +6 dBm, a recommended level of +0 dBm or less, and a DC limit of ±5 V. If the signal exceeds these, put an SMA attenuator in front first
- An exercise that produces a radio signal does not radiate it from an antenna: connect directly with a coaxial cable, or pick the signal up with a short wire nearby. Stay within the limits of a very-low-power radio station
- The "Instrument settings" section of each exercise starts with one line that names the chosen instrument and the reason
- Matching figures: `scope` for a waveform, `spectrum` for a spectrum, `vna` for S-parameters

## Standard parts, microcontroller and languages (this textbook)

The standard parts are leaded parts that are cheap, easy to buy and widely used. The text gives prices and availability only when they have been verified.

| Kind | Standard (first choice) | Second choice | Range of use |
| --- | --- | --- | --- |
| Small-signal diode | 1N4148 | | General-purpose switch and clipper. 100 V, 200 mA |
| Rectifier diode | 1N4007 | | 1 A, 1000 V |
| Schottky diode | 1N5819 | | 1 A, 40 V |
| Zener diode | 0.5 W type (5.1 V and others) | | Constant-voltage reference |
| Detector diode | 1N60 (germanium) | Schottky diode (SBD) | 1N60 at 30 MHz or less (AM, shortwave). SBD at 30 MHz–1 GHz. Both are rough guides |
| Op-amp | LM358 (dual, DIP-8) | MCP6002 (rail-to-rail) | Single 5 V supply. GBW about 1 MHz (10 kHz or less at a gain of 100), output up to about 1.5 V below Vcc, cannot drive a speaker directly |
| Op-amp (audio) | TL072 | | Needs a ± supply |
| Comparator | LM393 | | Open-collector output |
| LED | 5 mm round type in red, green, yellow, white | | Used at 5–10 mA |
| Resistor | 1/4 W carbon film ±5 % E24 | Metal film ±1 % | 1/2 to 1 W types when the power is high |
| Ceramic capacitor | Multilayer ceramic 0.1 µF, 50 V (X7R) | | Decoupling. NP0/C0G for small values at high frequency |
| Electrolytic capacitor | Aluminum, 16 V or 25 V | | Voltage rating at least twice the supply voltage. Tantalum is not used |
| Film capacitor | 0.01–1 µF | | Audio coupling |
| Timer | NE555 (DIP-8) | | |
| Logic | 74HC series | CD4000 series | Used at 5 V |
| Regulator | 78L05, 7805 | LDO | |
| Relay | G5V-1 (5 V) | | Coil current about 30 mA (about 100 mA for the 2-pole G5V-2) |
| **Microcontroller** | **Raspberry Pi Pico 2** | | 3.3 V |

- **The first language is C / C++ and the second is MicroPython. As standard, a program in this textbook is given in both languages**
- An exercise that uses a part outside the standard gives the reason
