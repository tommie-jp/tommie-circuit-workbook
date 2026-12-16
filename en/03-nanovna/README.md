---
title: The NanoVNA and tinySA book
ja: cbcdebf2dbe441f3aee489b3feb450252198f837
---

# The NanoVNA and tinySA book

> [!WARNING]
> This book was written by an AI (Claude) and has not been reviewed by a human expert. Circuits, numbers and procedures
> may be wrong. Check them yourself before you build.

This book measures the frequency characteristics of parts and circuits with a VNA (the standard is the LiteVNA64, 50 kHz–6.3 GHz), and Chapter 11
uses a spectrum analyzer (the example is the tinySA Ultra). It starts with calibration and the display (Chapters 1–2) and fixtures (Chapter 3),
then widens what it measures: parts → transmission lines → filters → antennas → amplifiers. Chapter 9 collects
good practice in the GHz bands.

- **Device marks**: LV64 = LiteVNA64 (the standard, 50 kHz–6.3 GHz). H4 = NanoVNA-H4 (up to 1.5 GHz) and
  V2 = NanoVNA V2 (up to 3 / 4.4 GHz) are historical models, kept for comparison.
  **All Essential exercises can also be done with the H4**. The device column of the contents is the model used when the figure was drawn. Many of the H4 exercises
  have not been rewritten for the LiteVNA64 yet (the procedure is the same, and you can measure with the LiteVNA64 as it is)
- **Board marks**: PF = a fixture of perfboard and edge-mount SMA connectors (a rough guide is up to about 300 MHz),
  CB = a microstrip fixture on a copper-clad board (above that), — = no fixture
  (a cable or an antenna is connected directly)
- **Shape of parts**: the table "Part shapes and frequency ranges" in
  [Usable range of each board of the circuits book](../01-circuits/rules.md#usable-range-of-each-board-limits-used-in-this-textbook)
  shows in which band leaded, chip and hand-wound parts can be used. Filters up to 30 MHz can be built with axial inductors and leaded ceramic capacitors (6-1)
- **Safety**: do not exceed the power that CH1 can take (put an attenuator at the output of an amplifier).
  Discharge an antenna before you connect it. Do not overtighten the SMA connectors
- **Figures of the screen** are ` ```vna ` fences. With an ideal model in `dut:`, the expected screen appears as a dashed line.
  Put the measured Touchstone file next to the exercise and name it in `data:`, and it is drawn over it as a solid line
- **Chapter 11 is the spectrum analyzer** (device mark SA). It is written as general use that applies to any model, and
  the example is the tinySA Ultra (ZS405). Figures of the screen are ` ```spectrum ` fences (an exercise without a figure gives the values to check in a table)
- **Chapter 12 is the Smith chart** (reading it, frequency sweeps, SWR circles, a demo board, matching). The Smith chart that 1-2 (the three calibration points) and 2-1 (display formats) touched on is read from the beginning, with ideal screens and a demo board on perfboard.
  **You may read it after Chapter 2** (its number is late, but the exercises from Chapter 3 on use the Smith chart). The map in 12-1 is Essential
- Measure time waveforms, FFTs and Bode plots below 10 MHz with
  [the Analog Discovery book](../02-analog-discovery/README.md)

<!-- toc:start -->

Essential, Introductory, Intermediate and Advanced are the numbers of planned exercises, counted as nested sets (Introductory
includes Essential, Intermediate includes Introductory, and Advanced is everything). Written is the number of finished exercises.
A finished exercise is a link.

| Chapter | Title | Essential | Introductory | Intermediate | Advanced | Written |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | Tools and safety | 3 | 5 | 7 | 7 | 7 |
| 1 | Calibration | 5 | 10 | 14 | 14 | 14 |
| 2 | Display and PC software | 5 | 10 | 11 | 11 | 11 |
| 3 | Fixtures | 6 | 10 | 14 | 14 | 14 |
| 4 | Frequency characteristics of parts | 8 | 16 | 28 | 28 | 28 |
| 5 | Transmission lines | 6 | 12 | 22 | 22 | 22 |
| 6 | Filters | 6 | 12 | 20 | 20 | 20 |
| 7 | Antennas | 6 | 12 | 21 | 21 | 21 |
| 8 | S-parameters of amplifiers and active circuits | 3 | 10 | 18 | 18 | 18 |
| 9 | Good practice in the GHz bands | 1 | 5 | 11 | 11 | 5 |
| 10 | Automation | 0 | 0 | 6 | 6 | 6 |
| 11 | Spectrum analyzer — the tinySA and instruments of the same kind | 0 | 5 | 13 | 15 | 15 |
| 12 | Smith chart — from reading it to matching | 1 | 4 | 6 | 6 | 6 |
| **Total** | | **50** | **111** | **191** | **193** | **187** |

## Chapter 0 Tools and safety

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 0-1 | [Models and ranges — LiteVNA64 (standard, up to 6.3 GHz) and H4 and V2 (for comparison), what each can measure](00-tools/01-device-range.md) | Essential | H4 | — |
| 0-2 | [Tightening SMA, torque and handling cables](00-tools/02-sma-care.md) | Essential | H4 | — |
| 0-3 | [Output level and the maximum input of CH1 — an attenuator on the amplifier output](00-tools/03-output-level.md) | Essential | H4 | — |
| 0-4 | [Static electricity and charged antennas — discharge before connecting](00-tools/04-esd-antenna-discharge.md) | Introductory | H4 | — |
| 0-5 | [Battery, charging and firmware updates](00-tools/05-battery-firmware.md) | Introductory | H4 | — |
| 0-7 | [Connector types (SMA / RP-SMA / U.FL / BNC / N) and adapters](00-tools/07-connector-types.md) | Intermediate | H4 | — |
| 0-8 | [Measurement repeatability — measure the same thing 10 times](00-tools/08-repeatability.md) | Intermediate | H4 | — |

## Chapter 1 Calibration

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 1-1 | [The 9 steps of SOLT and saving](01-calibration/01-solt.md) | Essential | H4 | — |
| 1-2 | [Checking the three calibration points on the Smith chart (Open / Short / Load)](01-calibration/02-cal-standards-smith.md) | Essential | H4 | — |
| 1-3 | [Thru and 0 dB of S21](01-calibration/03-thru.md) | Essential | H4 | — |
| 1-4 | [Recalibrate after changing the range — how it goes wrong if you do not](01-calibration/04-recalibrate-range.md) | Essential | H4 | — |
| 1-5 | [Why calibrate at the end of the cable (reference plane)](01-calibration/05-reference-plane.md) | Essential | H4 | — |
| 1-6 | [Calibration save slots and recalling them](01-calibration/06-cal-slots.md) | Introductory | H4 | — |
| 1-7 | [Quality of the calibration kit — supplied / homemade / commercial](01-calibration/07-cal-kit-quality.md) | Introductory | H4 | — |
| 1-8 | [Checking the 50 Ω of the Load at DC](01-calibration/08-load-dc-check.md) | Introductory | H4 | — |
| 1-9 | [How long a calibration stays valid — temperature and time](01-calibration/09-cal-lifetime.md) | Introductory | H4 | — |
| 1-10 | [Port extension (electrical length)](01-calibration/10-port-extension.md) | Introductory | H4 | — |
| 1-12 | [Offsets of the calibration standards (Open capacitance, Short inductance) and definitions](01-calibration/12-cal-standard-definitions.md) | Intermediate | V2 | — |
| 1-13 | [Calibration point count (101 vs 1001) and the segmented sweep of Saver](01-calibration/13-cal-points-segments.md) | Intermediate | H4 | — |
| 1-15 | [Enhanced response / 12-term calibration](01-calibration/15-enhanced-response.md) | Intermediate | V2 | — |
| 1-16 | [Verifying the calibration — with another Load and an attenuator](01-calibration/16-cal-verification.md) | Intermediate | H4 | PF |

## Chapter 2 Display and PC software

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 2-1 | [Trace formats — Log Mag / phase / Smith / SWR](02-display/01-trace-formats.md) | Essential | H4 | — |
| 2-2 | [Four markers and how to read them](02-display/02-markers.md) | Essential | H4 | — |
| 2-3 | [Sweep settings — start, stop, center, span](02-display/03-sweep-settings.md) | Essential | H4 | — |
| 2-4 | [Connecting to NanoVNA-Saver](02-display/04-nanovna-saver.md) | Essential | H4 | — |
| 2-5 | [Saving to Touchstone (.s1p / .s2p)](02-display/05-touchstone.md) | Essential | H4 | — |
| 2-6 | [R + jX and the polar display](02-display/06-rx-polar.md) | Introductory | H4 | — |
| 2-7 | [TDR (time domain) settings](02-display/07-tdr-settings.md) | Introductory | H4 | — |
| 2-8 | [Assigning the 4 traces (S11 / S21 × format)](02-display/08-four-traces.md) | Introductory | H4 | — |
| 2-9 | [Calibration and averaging in NanoVNA-Saver](02-display/09-saver-calibration-averaging.md) | Introductory | H4 | — |
| 2-10 | [Screenshots and records](02-display/10-screenshot-records.md) | Introductory | H4 | — |
| 2-12 | [NanoVNA-App](02-display/12-nanovna-app.md) | Intermediate | H4 | — |

## Chapter 3 Fixtures

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 3-1 | [Series Fixture — Putting a Part Between CH0 and CH1](03-fixtures/01-series-fixture.md) | Essential | H4 | PF |
| 3-2 | [Shunt Fixture](03-fixtures/02-shunt-fixture.md) | Essential | H4 | PF |
| 3-3 | [Thru Fixture — S21 of the Fixture Alone](03-fixtures/03-thru-fixture.md) | Essential | H4 | PF |
| 3-4 | [Homemade Calibration Kit — Open / Short / Load (50 Ω) on Perfboard](03-fixtures/04-diy-cal-kit.md) | Essential | H4 | PF |
| 3-5 | [Building a 10 dB Attenuator and Its S21 / S11](03-fixtures/05-attenuator.md) | Essential | H4 | PF |
| 3-6 | [The Frequency Limit of a Fixture — How Far to Trust It](03-fixtures/06-fixture-limit.md) | Essential | H4 | PF |
| 3-7 | [Removing the Electrical Length of a Fixture with Port Extension](03-fixtures/07-port-extension-fixture.md) | Introductory | H4 | PF |
| 3-8 | [De-embedding — Subtracting the S2P of the Fixture](03-fixtures/08-de-embedding.md) | Introductory | H4 | PF |
| 3-9 | [Repeatability of SMA Male / Female and Cables](03-fixtures/09-sma-repeatability.md) | Introductory | H4 | PF |
| 3-10 | [Commercial Test Boards Compared with a Homemade Fixture](03-fixtures/10-commercial-test-board.md) | Introductory | H4 | PF |
| 3-11 | [A Fixture Built Directly on Copper-Clad Board (Manhattan Style)](03-fixtures/11-manhattan-fixture.md) | Intermediate | H4 | CB |
| 3-12 | [Microstrip Fixture — Calculate the 50 Ω Width on FR4 and Build It](03-fixtures/12-microstrip-fixture.md) | Intermediate | H4 | CB |
| 3-13 | [GHz Fixture — Edge SMA + Short Microstrip](03-fixtures/13-ghz-fixture.md) | Intermediate | V2 | CB |
| 3-15 | [Fixture for Three-Terminal Parts (Transistors, SAW)](03-fixtures/15-three-terminal-fixture.md) | Intermediate | H4 | PF |

## Chapter 4 Frequency characteristics of parts

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 4-1 | [The \|Z\| of Resistors (Carbon and Metal Film)](04-components/01-resistor.md) | Essential | H4 | PF |
| 4-2 | [SRF and ESL of a Ceramic Capacitor](04-components/02-ceramic-capacitor.md) | Essential | H4 | PF |
| 4-3 | [ESR vs Frequency of an Electrolytic Capacitor](04-components/03-electrolytic-capacitor.md) | Essential | H4 | PF |
| 4-4 | [SRF and Q of a Coil](04-components/04-inductor.md) | Essential | H4 | PF |
| 4-5 | [Ferrite Bead — Where R and X Cross](04-components/05-ferrite-bead.md) | Essential | H4 | PF |
| 4-6 | [Crystal — fs / fp / Q / Equivalent Circuit](04-components/06-crystal.md) | Essential | H4 | PF |
| 4-7 | [Inductance of 1 cm of Wire](04-components/07-lead-inductance.md) | Essential | H4 | PF |
| 4-8 | [Decoupling in Parallel (0.1 µF + 10 µF)](04-components/08-decoupling.md) | Essential | H4 | PF |
| 4-9 | [C vs Voltage of a Varicap](04-components/09-varicap.md) | Introductory | H4 | PF |
| 4-10 | [Frequency Response of a Small Transformer](04-components/10-small-transformer.md) | Introductory | H4 | PF |
| 4-11 | [Common-Mode Choke](04-components/11-common-mode-choke.md) | Introductory | H4 | PF |
| 4-12 | [Ceramic Filter / SAW (as a Part)](04-components/12-ceramic-filter.md) | Introductory | H4 | PF |
| 4-13 | [Junction Capacitance of Diodes](04-components/13-junction-capacitance.md) | Introductory | H4 | PF |
| 4-14 | [Comparing Toroidal Core Materials](04-components/14-toroid-materials.md) | Introductory | H4 | PF |
| 4-15 | [S21 of a relay and a switch](04-components/15-relay-switch.md) | Introductory | H4 | PF |
| 4-16 | [Capacitance of perfboard wiring](04-components/16-perfboard-capacitance.md) | Introductory | H4 | PF / BB |
| 4-17 | [SRF of chip parts (0603 / 0805) in the GHz range](04-components/17-chip-srf-ghz.md) | Intermediate | V2 | CB |
| 4-18 | [GHz characteristics of ferrite beads](04-components/18-ferrite-bead-ghz.md) | Intermediate | V2 | CB |
| 4-19 | [Q of an air-core coil up to just below 1 GHz](04-components/19-air-coil-q.md) | Intermediate | H4 | CB |
| 4-20 | [Leaded and chip resistors (GHz)](04-components/20-lead-vs-chip-resistor.md) | Intermediate | V2 | CB |
| 4-21 | [Capacitor Q and the dielectric (C0G vs X7R)](04-components/21-c0g-vs-x7r-q.md) | Intermediate | H4 | PF |
| 4-22 | [Electrolytic vs OS-CON vs ceramic](04-components/22-elec-oscon-ceramic.md) | Intermediate | H4 | PF |
| 4-23 | [Inductance of a wirewound resistor](04-components/23-wirewound-resistor.md) | Intermediate | H4 | PF |
| 4-24 | [A cable as a component — capacitance / m and inductance / m](04-components/24-cable-lc-per-meter.md) | Intermediate | H4 | — |
| 4-25 | [PIN diode / RF switch](04-components/25-pin-diode-switch.md) | Intermediate | H4 | PF |
| 4-26 | [S21 and balance of a transformer balun](04-components/26-transformer-balun.md) | Intermediate | H4 | PF |
| 4-27 | [Temperature moves the f of a crystal](04-components/27-crystal-temperature.md) | Intermediate | H4 | PF |
| 4-28 | [Variation across 10 parts (a batch)](04-components/28-batch-variation.md) | Intermediate | H4 | PF |

## Chapter 5 Transmission lines

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 5-1 | [Cable S21 and length (TDR)](05-transmission-lines/01-cable-length.md) | Essential | H4 | — |
| 5-2 | [Velocity factor](05-transmission-lines/02-velocity-factor.md) | Essential | H4 | — |
| 5-3 | [Cable loss (1 m, 30 / 144 / 430 MHz)](05-transmission-lines/03-cable-loss.md) | Essential | H4 | — |
| 5-4 | [Locating an open or a short (TDR)](05-transmission-lines/04-fault-location.md) | Essential | H4 | — |
| 5-5 | [SWR and reflection — changing the termination](05-transmission-lines/05-swr-termination.md) | Essential | H4 | — |
| 5-6 | [The difference between 50 Ω and 75 Ω](05-transmission-lines/06-fifty-vs-seventy-five.md) | Essential | H4 | — |
| 5-7 | [Stubs (open and shorted)](05-transmission-lines/07-stub.md) | Introductory | H4 | — |
| 5-8 | [The λ/4 transformer](05-transmission-lines/08-quarter-wave-transformer.md) | Introductory | H4 | — |
| 5-9 | [A connector discontinuity (TDR)](05-transmission-lines/09-connector-discontinuity.md) | Introductory | H4 | — |
| 5-10 | [Measuring the characteristic impedance (from Zoc and Zsc)](05-transmission-lines/10-z0-from-zoc-zsc.md) | Introductory | H4 | — |
| 5-11 | [Cable temperature](05-transmission-lines/11-cable-temperature.md) | Introductory | H4 | — |
| 5-12 | [Parallel two-wire line (ladder line)](05-transmission-lines/12-ladder-line.md) | Introductory | H4 | — |
| 5-13 | [Cable loss at GHz (2.4 GHz)](05-transmission-lines/13-cable-loss-ghz.md) | Intermediate | V2 | — |
| 5-14 | [Loss of a U.FL pigtail](05-transmission-lines/14-ufl-pigtail.md) | Intermediate | V2 | — |
| 5-15 | [Microstrip Z₀ and the permittivity of FR4](05-transmission-lines/15-microstrip-z0-er.md) | Intermediate | V2 | CB |
| 5-16 | [Coplanar line](05-transmission-lines/16-coplanar.md) | Intermediate | V2 | CB |
| 5-17 | [Phase stability of semi-rigid and flexible cables](05-transmission-lines/17-phase-stability.md) | Intermediate | V2 | — |
| 5-18 | [What bending a cable changes](05-transmission-lines/18-cable-bend.md) | Intermediate | H4 | — |
| 5-19 | [Connector quality (brass vs gold-plated) at GHz](05-transmission-lines/19-connector-quality.md) | Intermediate | V2 | — |
| 5-20 | [TDR resolution and bandwidth (H4 vs V2)](05-transmission-lines/20-tdr-resolution.md) | Intermediate | V2 | — |
| 5-21 | [Discontinuity of a through hole (via)](05-transmission-lines/21-via-discontinuity.md) | Intermediate | V2 | CB |
| 5-22 | [A delay line seen through group delay](05-transmission-lines/22-delay-line.md) | Intermediate | H4 | — |

## Chapter 6 Filters

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 6-1 | [LC Low-Pass (7th Order)](06-filters/01-lc-lowpass.md) | Essential | H4 | PF |
| 6-2 | [LC High-Pass](06-filters/02-lc-highpass.md) | Essential | H4 | PF |
| 6-3 | [LC Band-Pass](06-filters/03-lc-bandpass.md) | Essential | H4 | PF |
| 6-4 | [Insertion Loss and Return Loss (S21 and S11)](06-filters/04-insertion-return-loss.md) | Essential | H4 | PF |
| 6-5 | [Design and Measurement — Butterworth vs Chebyshev](06-filters/05-design-vs-measured.md) | Essential | H4 | PF |
| 6-6 | [Notch](06-filters/06-notch.md) | Essential | H4 | PF |
| 6-7 | [Crystal Ladder Filter](06-filters/07-crystal-ladder.md) | Introductory | H4 | PF |
| 6-8 | [Group Delay](06-filters/08-group-delay.md) | Introductory | H4 | PF |
| 6-9 | [Diplexer](06-filters/09-diplexer.md) | Introductory | H4 | PF |
| 6-10 | [π Type and T Type](06-filters/10-pi-and-t.md) | Introductory | H4 | PF |
| 6-11 | [Effect of Component Tolerance](06-filters/11-component-tolerance.md) | Introductory | H4 | PF |
| 6-12 | [Ceramic Filters 455 kHz / 10.7 MHz](06-filters/12-ceramic-filter.md) | Introductory | H4 | PF |
| 6-13 | [SAW Filters 433 / 915 MHz](06-filters/13-saw-filter.md) | Intermediate | H4 | CB |
| 6-14 | [Microstrip LPF (Stepped Impedance, 1 GHz)](06-filters/14-stepped-impedance-lpf.md) | Intermediate | H4 | CB |
| 6-15 | [2.4 GHz Band-pass (Interdigital / Hairpin)](06-filters/15-hairpin-bpf.md) | Intermediate | V2 | CB |
| 6-16 | [2.4 GHz notch (stub)](06-filters/16-stub-notch-2g4.md) | Intermediate | V2 | CB |
| 6-17 | [Harmonic Filter for a QRP Transmitter (7 MHz, Looking at the 2nd and 3rd Harmonics)](06-filters/17-qrp-harmonic-lpf.md) | Intermediate | H4 | PF |
| 6-18 | [Coaxial Stub Notch (144 / 430 MHz)](06-filters/18-coax-stub-notch.md) | Intermediate | H4 | — |
| 6-21 | [How Input and Output Matching (Other Than 50 Ω) Distorts a Filter](06-filters/21-termination-mismatch.md) | Intermediate | H4 | PF |
| 6-22 | [Combline Model](06-filters/22-combline-model.md) | Intermediate | V2 | CB |

## Chapter 7 Antennas

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 7-1 | [Reading SWR and impedance](07-antennas/01-swr-impedance-reading.md) | Essential | H4 | — |
| 7-2 | [Tuning a dipole (144 MHz)](07-antennas/02-dipole-144mhz.md) | Essential | H4 | — |
| 7-3 | [Resonance of a whip (430 MHz)](07-antennas/03-whip-430mhz.md) | Essential | H4 | — |
| 7-4 | [L network matching](07-antennas/04-l-network-matching.md) | Essential | H4 | PF |
| 7-5 | [Bar antenna + variable capacitor (medium wave)](07-antennas/05-loopstick-varicap.md) | Essential | H4 | PF |
| 7-6 | [Antenna bandwidth (width at SWR 2)](07-antennas/06-antenna-bandwidth.md) | Essential | H4 | — |
| 7-7 | [Loop antenna](07-antennas/07-loop-antenna.md) | Introductory | H4 | — |
| 7-8 | [With and without a balun](07-antennas/08-balun.md) | Introductory | H4 | PF |
| 7-9 | [Trap](07-antennas/09-trap.md) | Introductory | H4 | PF |
| 7-10 | [λ/4 ground plane](07-antennas/10-ground-plane.md) | Introductory | H4 | — |
| 7-11 | [Effect of a hand and nearby objects](07-antennas/11-hand-effect.md) | Introductory | H4 | — |
| 7-12 | [Antennas for 433 / 920 MHz modules (LoRa)](07-antennas/12-lora-module-antenna.md) | Introductory | H4 | — |
| 7-13 | [2.4 GHz Wi-Fi / BLE whip](07-antennas/13-wifi-ble-whip.md) | Intermediate | V2 | — |
| 7-14 | [Inverted-F antenna on a board (PIFA)](07-antennas/14-pcb-ifa.md) | Intermediate | V2 | CB |
| 7-15 | [Patch antenna 2.4 GHz](07-antennas/15-patch-2g4.md) | Intermediate | V2 | CB |
| 7-18 | [Matching at 2.4 GHz (pi network, chip parts)](07-antennas/18-pi-match-2g4.md) | Intermediate | V2 | CB |
| 7-19 | [Slot antenna](07-antennas/19-slot-antenna.md) | Intermediate | V2 | CB |
| 7-21 | [Coupling between antennas — distance and polarization with S21](07-antennas/21-antenna-coupling-s21.md) | Intermediate | H4 | — |
| 7-22 | [Imitating radiation efficiency (Wheeler cap)](07-antennas/22-wheeler-cap.md) | Intermediate | H4 | — |
| 7-24 | [SWR through the coax vs SWR at the feed point (cable loss makes it look good)](07-antennas/24-swr-through-lossy-cable.md) | Intermediate | H4 | — |
| 7-25 | [RFID 13.56 MHz loop](07-antennas/25-rfid-13mhz-loop.md) | Intermediate | H4 | PF |

## Chapter 8 S-parameters of amplifiers and active circuits

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 8-1 | [Amplifier S21 (Gain vs Frequency)](08-amplifiers/01-amplifier-s21.md) | Essential | H4 | PF |
| 8-2 | [Input and Output S11 / S22](08-amplifiers/02-input-output-return-loss.md) | Essential | H4 | PF |
| 8-3 | [S-Parameters of an Attenuator](08-amplifiers/03-attenuator-s-parameters.md) | Essential | H4 | PF |
| 8-4 | [S-Parameters of a Transistor with Bias Tees](08-amplifiers/04-bias-tee-transistor.md) | Introductory | H4 | PF |
| 8-5 | [Stability (K Factor)](08-amplifiers/05-stability-k-factor.md) | Introductory | H4 | PF |
| 8-6 | [S21 / S11 of an LNA (MMIC)](08-amplifiers/06-mmic-lna.md) | Introductory | H4 | CB |
| 8-7 | [Port-to-Port Isolation of a Mixer](08-amplifiers/07-mixer-isolation.md) | Introductory | H4 | PF |
| 8-8 | [Isolation of a Relay / PIN Switch](08-amplifiers/08-switch-isolation.md) | Introductory | H4 | PF |
| 8-10 | [Directional Coupler](08-amplifiers/10-directional-coupler.md) | Intermediate | H4 | CB |
| 8-11 | [Wilkinson divider (microstrip, 2.4 GHz)](08-amplifiers/11-wilkinson-divider.md) | Intermediate | V2 | CB |
| 8-13 | [S11 of a Diode Detector](08-amplifiers/13-diode-detector-s11.md) | Intermediate | H4 | PF |
| 8-14 | [Output Matching of a Low-Power Power Amplifier](08-amplifiers/14-pa-output-match.md) | Intermediate | H4 | CB |
| 8-16 | [Matching the Input and Output at the Same Time](08-amplifiers/16-simultaneous-match.md) | Intermediate | H4 | PF |
| 8-18 | [Output Impedance of an Emitter Follower](08-amplifiers/18-emitter-follower-zout.md) | Intermediate | H4 | PF |
| 8-19 | [Broadband Feedback Amplifier — Bringing the Input and Output to 50 Ω with a Feedback Resistor and an Emitter Resistor (2N5109, 4:1 Transformer)](08-amplifiers/19-feedback-amplifier.md) | Intermediate | LV64 | PF |
| 8-20 | [Swapping the Collector Load — Comparing the S21 Gain and Bandwidth of a Resistor and a Choke (1.9 MHz Band)](08-amplifiers/20-collector-loads.md) | Introductory | LV64 | BB |
| 8-21 | [Matching 50 Ω with the Link Winding of a Tuned Load — the Turns Ratio Changes the Selectivity (Q), and the Gain Has an Optimum Number of Turns (7 MHz)](08-amplifiers/21-tuned-load-link.md) | Intermediate | LV64 | PF |
| 8-22 | [Making 50 Ω Look High with the Collector Load — Comparing the S21 Gain and Bandwidth of an LC Tuned Circuit and a Broadband Transformer (1.9 MHz Band)](08-amplifiers/22-impedance-transforming-loads.md) | Introductory | LV64 | BB |

## Chapter 9 Good practice in the GHz bands

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 9-1 | [Above 1.5 GHz — a thru to 3 GHz (how many dB the cables and connectors lose)](09-ghz/01-past-1-5ghz.md) | Essential | H4 | — |
| 9-2 | [GHz calibration — limits of the supplied kit and the reference plane](09-ghz/02-ghz-calibration.md) | Introductory | V2 | — |
| 9-3 | [Ground as a plane — the difference between perfboard and copper-clad board in S21](09-ghz/03-ground-plane.md) | Introductory | V2 | CB |
| 9-4 | [Dynamic range by band — measuring the H4 (70 / 60 / 40 dB) and the V2](09-ghz/04-dynamic-range.md) | Introductory | V2 | — |
| 9-5 | [Effect of hands, body and desk — when measuring things that radiate](09-ghz/05-hand-body-desk.md) | Introductory | V2 | — |
| 9-9 | Noise and averaging — reading an S21 of −60 dB in the GHz bands | Intermediate | V2 | — |
| 9-10 | Spurious response of the harmonic method — the steps of the H4 at 300 and 900 MHz | Intermediate | H4 | — |
| 9-12 | Wi-Fi interference — radio signals around you appear when you measure 2.4 GHz | Intermediate | V2 | — |
| 9-14 | TDR in the GHz bands (resolution) | Intermediate | V2 | — |
| 9-15 | Radiation from a microstrip (open end) | Intermediate | V2 | CB |
| 9-16 | Using measured S-parameters in a circuit simulator (QucsStudio) — matching a GHz LNA | Intermediate | V2 | — |

## Chapter 10 Automation

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 10-2 | [Plotting Touchstone with scikit-rf](10-automation/02-skrf-plot.md) | Intermediate | H4 | — |
| 10-3 | [Batch measurement of 10 parts](10-automation/03-batch-measurement.md) | Intermediate | H4 | PF |
| 10-5 | [Managing calibration data — per kit and cable](10-automation/05-cal-file-management.md) | Intermediate | H4 | — |
| 10-6 | [Direct control with serial commands (Python)](10-automation/06-serial-commands.md) | Intermediate | H4 | — |
| 10-7 | [Matching against the measurements of the AD book (1–10 MHz)](10-automation/07-ad-vs-vna.md) | Intermediate | H4 | PF |
| 10-8 | [Putting measured values on a tommie-fence figure as annotations](10-automation/08-annotate-measured.md) | Intermediate | H4 | — |

## Chapter 11 Spectrum analyzer — the tinySA and instruments of the same kind

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 11-1 | [Kinds of spectrum analyzer — swept, FFT and SDR, and how not to break one](11-spectrum-analyzer/01-kinds-and-safety.md) | Introductory | SA | — |
| 11-2 | [Center, span, RBW and reference level](11-spectrum-analyzer/02-center-span-rbw.md) | Introductory | SA | — |
| 11-3 | [Noise floor and attenuators — how small a signal can be seen](11-spectrum-analyzer/03-noise-floor-attenuator.md) | Introductory | SA | BB |
| 11-4 | [Measuring the output of the NanoVNA — frequency, power and harmonics](11-spectrum-analyzer/04-nanovna-output.md) | Introductory | SA | — |
| 11-5 | [Square-wave harmonics — 555 and CMOS oscillator circuits](11-spectrum-analyzer/05-square-wave-harmonics.md) | Introductory | SA | BB |
| 11-6 | [Output and harmonics of the FM transmitter](11-spectrum-analyzer/06-fm-transmitter-output.md) | Intermediate | SA | BB |
| 11-7 | [Sidebands of AM modulation](11-spectrum-analyzer/07-am-sidebands.md) | Intermediate | SA | BB |
| 11-8 | [Filter transmission with a signal generator + spectrum analyzer (scalar)](11-spectrum-analyzer/08-scalar-filter.md) | Intermediate | SA | PF |
| 11-9 | [Models that double as a signal generator — accuracy of the output](11-spectrum-analyzer/09-generator-accuracy.md) | Intermediate | SA | — |
| 11-10 | [Spurs and images — is the peak you see real?](11-spectrum-analyzer/10-spurs-and-images.md) | Intermediate | SA | — |
| 11-11 | [Zero span — looking along the time axis](11-spectrum-analyzer/11-zero-span.md) | Intermediate | SA | BB |
| 11-12 | [Receiving with an antenna — the FM broadcast band and 430 MHz](11-spectrum-analyzer/12-antenna-receive.md) | Intermediate | SA | — |
| 11-13 | [Controlling and logging from a PC](11-spectrum-analyzer/13-pc-logging.md) | Intermediate | SA | — |
| 11-14 | [Estimating the field strength of very-low-power radio — antenna factor and cable loss](11-spectrum-analyzer/14-field-strength.md) | Advanced | SA | — |
| 11-15 | [Measuring the self-resonance of a loop antenna with the NanoVNA — four ways to read S11 and S21](11-spectrum-analyzer/15-loop-self-resonance.md) | Advanced | SA | — |

## Chapter 12 Smith chart — from reading it to matching

| # | Exercise | Tier | Device | Board |
| --- | --- | --- | --- | --- |
| 12-1 | [A Map of the Smith Chart — Rim, Real Axis, R Circles, X Circles](12-smith-chart/01-map.md) | Essential | LV64 | BB |
| 12-2 | [Sweeping the Frequency Turns the Point — Series L Clockwise on the Upper Half, C on the Lower Half](12-smith-chart/02-sweep-rotation.md) | Introductory | LV64 | BB |
| 12-3 | [The Γ Circle and SWR — the Load's SWR Is the Distance from the Center, and Adding Line Goes Around the Circle](12-smith-chart/03-swr-circle.md) | Introductory | LV64 | BB |
| 12-4 | [Smith Chart Demo Board — Swap Between 8 Loads and Measure One Point at a Time](12-smith-chart/04-demo-board.md) | Introductory | LV64 | PF / BB |
| 12-5 | [Series and Shunt — Series Moves Along an R Circle, Shunt Along a G Circle](12-smith-chart/05-series-shunt.md) | Intermediate | LV64 | BB |
| 12-6 | [Building an L Match on the Smith Chart — Making 24 Ω Into 50 Ω](12-smith-chart/06-l-match.md) | Intermediate | LV64 | PF / BB |

<!-- toc:end -->
