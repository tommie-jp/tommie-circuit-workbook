---
title: Extra projects
ja: a26d68afd5fddf645956875d67a1615fbd3bce5e
---

# Extra projects

> [!WARNING]
> This book was written by an AI (Claude) and has not been reviewed by a human expert. Circuits, numbers and procedures
> may be wrong. Check them yourself before you build.

These projects combine the parts and the measurement methods of the other four books. Each chapter is one project.
Every exercise is in the **Advanced** tier (for readers who have finished the Intermediate tier of each book).

- Chapter 1, CPU-like circuit: a counter and a ROM step through addresses. 1-5 shows the principle of a memory that can replace the ROM (it builds one DRAM cell from a 2N7000 and watches the charge leak away). A DRAM array and its refresh are too heavy for the Intermediate tier and were left out (the reference circuit is in [archive/01-dram (in Japanese)](../../archive/01-dram/README.md))
- Chapter 2, a clock driven by the time signal of medium-wave radio: it detects the time signal of NHK Radio 1 (440 Hz × 3 + 880 Hz) and gives one pulse on the hour
- Chapter 3, 2SC1815 mixer: the easily available 2SC1815 converts medium wave (0.53–1.6 MHz) to an IF of 455 kHz. A single-transistor mixer and a differential pair (single balanced) are built and compared with the 3SK291 of Chapter 4. Input and output are 50 Ω and the supply is 5 V. The differential pair is the recommended one. 3-3 gives the reason why the diode ring (DBM) is not included
- Chapter 4, dual-gate FET mixer (reference): a mixer with the same specification built with the 3SK291. The part is hard to obtain and needs a large LO, so this chapter is for reference only. Its characteristics are shown by simulation
- Chapter 5, 10BASE-T Ethernet: with a router that is no longer in use as the partner, the PIO of a Raspberry Pi Pico 2 and discrete parts (resistors, 74HC14) send and receive 10BASE-T, up to answering ARP and ping. The signal is 10 MHz, so it is built on a perfboard
- Chapter 6, homebrew amateur radio (1) 7 MHz CW receiver: in order from the easiest to build, an indoor wire antenna, a tuned input circuit, an LM386 audio stage, a direct conversion receiver with the SA612 (the first receiver), a crystal VXO, a small loop, a regenerative receiver, a crystal ladder filter and a superheterodyne for CW. [6-1](06-ham-receiver/01-block.md) lists the exercises you need first and the order to follow. It only receives, so no license is needed
- Chapter 7, homebrew amateur radio (2) 7 MHz CW transmitter (planned): from a single crystal-oscillator transistor to a low-pass filter, two transistors, a class E final stage and a keyer. The experiments stay on a dummy load. You can practice measuring unwanted emissions (spurious) in [7-9](07-ham-transmitter/09-spurious-practice.md) before you build a transmitter (a signal generator stands in for the transmitter, so no radio waves are sent)
- Chapter 8, homebrew amateur radio (3) antennas and finishing (planned): an SWR bridge, a dipole and an EFHW, switching between transmit and receive, and assembly into a transceiver

**The route through Chapters 6–8 (homebrew amateur radio).** Nine projects, from a medium-wave crystal radio to a 7 MHz CW transceiver, are placed in order from the easiest to build.
The stages are divided by whether you send radio waves and whether you need a license. How the difficulty is counted (a score table of 6 items) and the score of each exercise are in ["The route" of 6-1](06-ham-receiver/01-block.md#the-route--from-a-medium-wave-radio-to-a-transceiver).

![The route of homebrew amateur radio](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/plantuml/01-block-1.svg)

![Building order and difficulty](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/graph/01-block.svg)

| Stage | What you build (main route, in order) | Exercises | License |
| --- | --- | --- | --- |
| ① Listen to medium wave | 1 crystal radio → 2 one-transistor radio | 01-circuits 9-2, 9-3 | Not needed |
| ② Listen to 7 MHz | 3 antenna and tuning → 4 direct conversion receiver (the first receiver) | 6-2, 6-3, 6-5 | Not needed |
| ③ Send into a dummy load | 5 dummy load and power meter → 6 one-transistor transmitter and low-pass filter → 7 two transistors, 0.3 W, and keying | 7-2 to 7-6 (planned) | Assumes a person with an operator license and a station license (the promises of [7-1](07-ham-transmitter/01-rules.md)) |
| ④ Make contacts | 8 SWR bridge and dipole → 9 transceiver | 8-1 to 8-4 (planned) | Operator license and station license |

**For the clock of Chapter 2, choose the route by whether you want to learn logic or to make a clock.** Only 2-7 is built entirely from logic ICs.
Its circuit is larger than the upper limit, so it is kept with the mark "Advanced (large)" (large means the size of the circuit).

| Priority | Exercise | How it is built | Tier |
| --- | --- | --- | --- |
| Learn logic | [2-5 oscillator and divider](02-radio-clock/05-oscillator.md) → [2-6 seconds counter](02-radio-clock/06-seconds.md) | Logic ICs of the 74HC and CD4000 series, built and checked one unit at a time | Advanced |
| Finish a clock in logic | [2-7 clock](02-radio-clock/07-clock.md) | Adds minutes, hours, the window check, synchronization and the display to the boards of 2-5 and 2-6 (31 ICs) | Advanced (large) |
| Make a clock | [2-8 microcontroller version](02-radio-clock/08-mcu.md) | A program on the Raspberry Pi Pico 2 (C / C++ and MicroPython) | Advanced |
| Make a clock (FPGA) | [12-4 clock](../06-fpga/12-projects/04-clock.md) of 06-fpga | Verilog | Advanced |

Schematics and similar figures are written as fences. Block diagrams are written in ` ```plantuml `, and
on GitHub they are shown as an image line (an SVG on Pages) like the other figures.

<!-- toc:start -->

Essential, Introductory, Intermediate and Advanced are the numbers of planned exercises, counted as nested sets (Introductory
includes Essential, Intermediate includes Introductory, and Advanced is everything). Written is the number of finished exercises.
A finished exercise is a link.

| Chapter | Title | Essential | Introductory | Intermediate | Advanced | Written |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | CPU-like circuit | 0 | 0 | 0 | 7 | 7 |
| 2 | A clock driven by the time signal of medium-wave radio | 0 | 0 | 0 | 12 | 12 |
| 3 | 2SC1815 mixer | 0 | 0 | 0 | 3 | 3 |
| 4 | Dual-gate FET mixer (reference) | 0 | 0 | 0 | 2 | 2 |
| 5 | 10BASE-T Ethernet | 0 | 0 | 0 | 6 | 3 |
| 6 | Homebrew amateur radio (1) 7 MHz CW receiver | 0 | 0 | 0 | 10 | 10 |
| 7 | Homebrew amateur radio (2) 7 MHz CW transmitter | 0 | 0 | 0 | 10 | 2 |
| 8 | Homebrew amateur radio (3) antennas and finishing | 0 | 0 | 0 | 5 | 0 |
| **Total** | | **0** | **0** | **0** | **55** | **39** |

## Chapter 1 CPU-like circuit

| # | Exercise | Tier | Board |
| --- | --- | --- | --- |
| 1-1 | [A 4-bit CPU-like circuit — counter, memory and instructions](01-cpu/01-cpu-like.md) | Advanced | BB |
| 1-2 | [A 4-bit ALU-like circuit — addition and subtraction (two's complement)](01-cpu/02-alu-like.md) | Advanced | BB |
| 1-3 | [A register — storing 4 bits in D flip-flops](01-cpu/03-register.md) | Advanced | BB |
| 1-4 | [A CPU-like circuit — adding an ACC and an adder to the PC and ROM to do sums](01-cpu/04-cpu-mimic.md) | Advanced | BB |
| 1-5 | [A DRAM cell — storing 1 bit in one 2N7000 and one capacitor, and watching it leak away](01-cpu/05-dram-cell.md) | Advanced | BB |
| 1-6 | [Memory from DIP switches — rewriting the word at address 5 with switches](01-cpu/06-dip-switch-memory.md) | Advanced | BB |
| 1-7 | [Building the memory from SRAM — splitting the bus with a 74HC245 and writing by hand](01-cpu/07-sram-memory.md) | Advanced (large) | BB |

## Chapter 2 A clock driven by the time signal of medium-wave radio

| # | Exercise | Tier | Board |
| --- | --- | --- | --- |
| 2-1 | [Block diagram for detecting the time signal of medium-wave radio](02-radio-clock/01-block.md) | Advanced | — |
| 2-2 | [Medium-wave radio reception and AM detection — two RF amplifier stages with the 2SC1815](02-radio-clock/02-radio.md) | Advanced | BB / PF |
| 2-3 | [Detecting the time-signal tones — band-pass filters for 440 Hz and 880 Hz and threshold comparison](02-radio-clock/03-detect.md) | Advanced | BB / PF |
| 2-4 | [State machine for the time signal — count 440 Hz three times and give the on-the-hour pulse at 880 Hz](02-radio-clock/04-state-machine.md) | Advanced | — |
| 2-5 | [Oscillator and divider — turning a 32.768 kHz crystal into an 8 Hz clock and a one-second TICK](02-radio-clock/05-oscillator.md) | Advanced | BB / PF |
| 2-6 | [Seconds counter — two 74HC163 ICs count 00 to 59 and give a carry to the minutes](02-radio-clock/06-seconds.md) | Advanced | BB |
| 2-7 | [Clock — count 32.768 kHz into hours, minutes and seconds, and set it with the on-the-hour pulse](02-radio-clock/07-clock.md) | Advanced (large) | BB |
| 2-8 | [Microcontroller version — everything after ① reception done with the FFT and a program on a Raspberry Pi Pico 2](02-radio-clock/08-mcu.md) | Advanced | BB / PF |
| 2-9 | [Building the time-signal state machine on boards — wiring diagrams of the four units and testing with the AD3](02-radio-clock/09-state-machine-build.md) | Advanced | BB / PF |
| 2-10 | [Assembly — joining the perfboards of reception, detection and the state machine](02-radio-clock/10-assembly.md) | Advanced | PF |
| 2-11 | [Building the clock on perfboards — three boards for the window check and the synchronization and setting](02-radio-clock/11-clock-perfboard.md) | Advanced (large) | PF |
| 2-12 | [Comparing antennas — effective height of a ferrite bar, an air-core loop and a long wire](02-radio-clock/12-antenna-compare.md) | Advanced | BB |

## Chapter 3 2SC1815 mixer

| # | Exercise | Tier | Board |
| --- | --- | --- | --- |
| 3-1 | [A one-transistor mixer — turning medium wave into a 455 kHz IF with a 2SC1815](03-mixer-2sc1815/01-mixer.md) | Advanced | BB |
| 3-2 | [A differential-pair mixer — canceling RF with a 2SC1815 differential pair and a current mirror](03-mixer-2sc1815/02-balanced.md) | Advanced | BB |
| 3-3 | [Comparing three mixers by simulation — conversion gain, leakage and P1dB](03-mixer-2sc1815/03-compare.md) | Advanced | — |

## Chapter 4 Dual-gate FET mixer (reference)

| # | Exercise | Tier | Board |
| --- | --- | --- | --- |
| 4-1 | [A dual-gate FET mixer — turning medium wave into a 455 kHz IF with a 3SK291](04-mixer-dual-gate-fet/01-mixer.md) | Advanced | BB / PF |
| 4-2 | [Looking at the mixer by simulation — conversion gain, impedance and FFT](04-mixer-dual-gate-fet/02-simulation.md) | Advanced | — |

## Chapter 5 10BASE-T Ethernet

| # | Exercise | Tier | Board |
| --- | --- | --- | --- |
| 5-1 | [Seeing the link pulses — the 10BASE-T pairs of a retired router on the oscilloscope](05-ethernet-10base-t/01-link-pulse.md) | Advanced | — |
| 5-2 | [Transmit — sending link pulses and frames with only the PIO of a Raspberry Pi Pico 2 and resistors, and making the router link](05-ethernet-10base-t/02-tx-link-pulse.md) | Advanced | PF |
| 5-3 | [Receiver circuit — turning the differential signal back into 3.3 V logic with a 100 Ω termination and a 74HC14, and reading it with a logic analyzer](05-ethernet-10base-t/03-rx-front-end.md) | Advanced | PF |
| 5-4 | Reading a frame — decode Manchester with the PIO and print the MAC and IP headers over USB serial | Advanced | PF |
| 5-5 | Answering ARP and ping — give the Pico 2 an IP address and measure the response time on the oscilloscope | Advanced | PF |
| 5-6 | Adding a pulse transformer — change to an RJ45 with built-in transformers for isolation and compare the waveforms | Advanced | PF |

## Chapter 6 Homebrew amateur radio (1) 7 MHz CW receiver

| # | Exercise | Tier | Board |
| --- | --- | --- | --- |
| 6-1 | [Block diagram of a 7 MHz CW receiver — background and what changes from medium wave](06-ham-receiver/01-block.md) | Advanced | — |
| 6-2 | [First antenna — checking a 5 m indoor wire and a counterpoise with the tinySA](06-ham-receiver/02-wire-antenna.md) | Advanced | — |
| 6-3 | [Input tuned circuit — tuning a T37-2 toroidal coil to 7 MHz with the NanoVNA](06-ham-receiver/03-input-tuning.md) | Advanced | PF |
| 6-4 | [Audio stage — 46 dB with an LM386, passing only the region around the 700 Hz of CW](06-ham-receiver/04-audio-lm386.md) | Advanced | BB |
| 6-5 | [Direct-conversion receiver — hearing 7 MHz CW with an SA612, an Si5351 and an LM386](06-ham-receiver/05-direct-conversion.md) | Advanced | PF / BB |
| 6-6 | [Replacing the local oscillator with a crystal VXO — pulling a 7.030 MHz crystal a few kHz without a microcontroller](06-ham-receiver/06-vxo.md) | Advanced | PF |
| 6-7 | [Tuned small loop — tuning a 60 cm loop to 7 MHz with a variable capacitor and nulling out noise](06-ham-receiver/07-small-loop.md) | Advanced | — |
| 6-8 | [Regenerative receiver — hearing shortwave broadcasts and CW with a one-transistor regenerative detector and an LM386](06-ham-receiver/08-regenerative.md) | Advanced | PF |
| 6-9 | [Crystal ladder filter — a CW passband from four 4.9152 MHz crystals, measured with the NanoVNA](06-ham-receiver/09-crystal-ladder-filter.md) | Advanced | PF |
| 6-10 | [Superheterodyne for CW — removing opposite-sideband interference with two SA612s and a crystal ladder filter](06-ham-receiver/10-cw-superhet.md) | Advanced | PF |

## Chapter 7 Homebrew amateur radio (2) 7 MHz CW transmitter

| # | Exercise | Tier | Board |
| --- | --- | --- | --- |
| 7-1 | [Before transmitting — the rules on licenses, warranty and spurious emissions, and the promise to experiment into a dummy load](07-ham-transmitter/01-rules.md) | Advanced | — |
| 7-2 | A 50 Ω dummy load and a power meter with a diode detector | Advanced | PF |
| 7-3 | A CW transmitter with one crystal-oscillator transistor — tens of mW into a dummy load | Advanced | PF |
| 7-4 | Low-pass filter — reduce the harmonics with 5 elements and compare before and after on the tinySA | Advanced | PF |
| 7-5 | Two transistors, oscillator and final stage — about 0.3 W with a 2N3866 | Advanced | PF |
| 7-6 | Shaping the keying — key clicks on the oscilloscope and the tinySA | Advanced | PF |
| 7-7 | A class E final stage with the Si5351 and the BS170 | Advanced | PF |
| 7-8 | A keyer on the Pico 2 — paddle input and speed setting | Advanced | BB |
| 7-9 | [Practicing the measurement of unwanted emissions — no radio waves, 3 signal generators standing in for a transmitter, measured with the tinySA](07-ham-transmitter/09-spurious-practice.md) | Advanced | — |
| 7-10 | Measuring the unwanted emissions of the transmitter — carrier, out-of-band domain and spurious domain in one record table | Advanced | — |

## Chapter 8 Homebrew amateur radio (3) antennas and finishing

| # | Exercise | Tier | Board |
| --- | --- | --- | --- |
| 8-1 | Building an SWR bridge and comparing it with the values of a NanoVNA | Advanced | PF |
| 8-2 | Adjusting a half-wave dipole and an EFHW (49:1 transformer) with a NanoVNA | Advanced | — |
| 8-3 | Switching between transmit and receive (semi break-in) and the sidetone | Advanced | PF |
| 8-4 | Assembly — a 7 MHz CW transceiver with the receiver and the transmitter on one board | Advanced | PF |
| 8-5 | Reading CW with a Pico 2 — FFT of the sound, and marks turned into letters | Advanced | BB |

<!-- toc:end -->
