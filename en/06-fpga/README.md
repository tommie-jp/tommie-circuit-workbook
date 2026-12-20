---
title: The FPGA book
ja: 6810f460709156645fbde7de838c3e13123fe07d
---

# The FPGA book

> [!WARNING]
> This book was written by an AI (Claude) and has not been reviewed by a human expert. Circuits, numbers and procedures
> may be wrong. Check them yourself before you build.

**Work in progress.** The 50 Essential exercises are all written. In the Introductory and Intermediate tiers, these are finished: Chapter 11 (building a CPU) up to 11-12, Chapter 12 (projects), Chapter 13 (booting Linux), Chapter 14 (booting UNIX V6), Chapter 15 (the parts on the Tang Nano boards) up to 15-10, and Chapter 16 (10BASE-T) (11-13 to 11-18 on RISC-V, 15-11 and 15-12 are only planned). The rest of the other chapters are only titles in the plan, `plan.yaml` ("Written" in the contents below).
The Pico 2 and Tang Nano exercises from Chapter 5 on **have not been built on hardware**. They were checked by simulation on a PC and by
building and synthesis, and the numbers to be measured on hardware are left open as "fill in after measuring". Titles and their order will still change.

One Verilog source runs in three places, **the browser → a Raspberry Pi Pico 2 → a real FPGA**, and
the same signals are measured with Logic of the Analog Discovery 3 and compared. Chapters 0–16.

- **Soft-FPGA** turns Verilog into C++ with [Verilator](https://veripool.org/guide/latest/) and
  imitates the circuit by calculation where there is no FPGA. This book uses two of them:
  [soft-fpga](https://github.com/tommie-jp/soft-fpga), which shows the internal signals in the browser (Chapter 4), and
  [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4), which drives voltages on the pins of a Pico 2 (Chapter 5)
- **The pages that run in the browser are listed on [the top page of soft-fpga](https://tommie-jp.github.io/soft-fpga/)**.
  One table holds the counter, traffic light, UART, TD4, 6502, 8080, PDP-11 and Pong, and the RISC-V Linux of Chapter 13 (a separate repository).
  The WEB exercises link directly to their own pages
- **Read it as three blocks**: in Chapters 0–3 you write Verilog and check it on the PC (nothing to buy).
  In Chapters 4–7 you run it with Soft-FPGA (Pico 2). Chapters 8–12 are the real FPGA and applications
- **If the board arrives early, you can read 8-3 by itself first**. [8-3](08-fpga-board/03-tang-nano-20k-first-test.md) installs the tools and checks the factory behavior, the programmer, the LEDs and the buttons.
  It does not use anything made in Chapters 0–7
- **If the names of the tools confuse you, see [0-12](00-tools/12-fpga-tool-roles.md)**. It puts the roles of Yosys, nextpnr, gowin_pack, openFPGALoader, Verilator and others, and which tool reported an error, into one exercise
- **The route for the real FPGA**: 8 → 9 → 10 → 15 → 16 → the FPGA exercises of 11 (11-12, 11-17) → 12. Chapters 15 and 16 have late numbers, but you can go on to them without reading Chapters 11–14.
  To read only the Introductory part of Chapter 8, take 8-1 to 8-13 → 8-22 to 8-26 (8-14 to 8-21 are Intermediate)
- **The device mark says where it runs**: SIM = only Verilator on a PC, WEB = soft-fpga in the browser,
  PICO = Soft-FPGA on the Pico 2, FPGA = a real FPGA. An exercise without a mark has nothing to build
- **Chapter 13 is Linux**. It runs the RTL of an existing RV64GC core ([mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2)) in Verilator and
  boots Linux, then loads the state after booting back in the browser and looks inside the CPU that runs behind the shell. The tools are in
  [soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux). There is nothing to buy (only a PC and a browser)
- **Chapter 14 is UNIX V6**. It runs the RTL of an existing PDP-11 core ([cpus-pdp11](https://github.com/lisper/cpus-pdp11)) in the same way and
  boots UNIX V6 of 1975, and shows bus cycles, the MMU, system calls and process switches in the Logic Analyzer. The tools are in
  `examples/09-pdp11` of [soft-fpga](https://github.com/tommie-jp/soft-fpga). There is nothing to buy (only a PC and a browser)
- **Chapter 15 is the parts mounted on the Tang Nano boards**. Circuits use the PSRAM, SPI flash, TF card and LCD connector of the 9K and
  the SDRAM, RGB LED, clock generator IC and I2S amplifier of the 20K. **You can read it after Chapters 8–10** (its number is late, but Chapters 11–14 are not needed).
  An exercise on a part that only the 9K or only the 20K has is written for that board alone. The 20K exercises use only the parts on the board and no breadboard.
  How they relate to Sipeed's examples is in [the side note of 8-2](08-fpga-board/02-tang-nano-examples/README.md)
- **Chapter 16 is 10BASE-T**. It replaces the Pico 2 in the circuits of Chapter 5 of the extra projects (05-etc; transmission in 5-2, reception in 5-3) with a Tang Nano 20K and
  builds everything from link pulses to a UDP echo in hardware alone. The chapter lets you compare the PIO of the Pico 2 and Verilog on the same circuit. The last one, 16-7, sends FLP bursts and advertises full duplex.
  16-1 to 16-7 can also be built with the 9K (the folded subsection of each exercise). 16-8 leaves the same work to LiteEth of LiteX. It uses the SDRAM, so it is for the 20K only, and
  it tries ping, Etherbone and booting over TFTP with an RJ45 kit that contains pulse transformers (after 8-27).
  **You can read it after Chapters 8–10**. The outside circuit has not been built for any of its exercises yet.
  Only 16-5 has had the behavior inside the FPGA checked on hardware
- **What each kind of test can and cannot tell you** is collected in tables in the [side note to 8-4](08-fpga-board/04-test-levels/README.md). It compares the simulator, hardware without the outside circuit, and hardware with it
- **You need an FPGA board from Chapter 8 on**. 8-2 compares which one to buy, and 8-3 checks it when it arrives
  (the figures and procedures of this book are written for the Sipeed Tang Nano 20K. To build with the cheaper Tang Nano 9K, open the folded "Building it with the Tang Nano 9K" of each exercise.
  An exercise that uses something only one of the boards has is written for that board alone)
- **The supply is 3.3 V** (3V3 of the Pico 2, the pins of the FPGA). This differs from the 5 V default of the textbook because
  5 V on a pin destroys both the Pico 2 and the FPGA (0-3)
- **All header pins of the Tang Nano 20K are 3.3 V**. When you build with the 9K, `IO79` to `IO86` in the right column are 1.8 V
  (BANK3. The other IO pins are 3.3 V), so do not connect a 3.3 V circuit to these 8 pins (0-3, 8-2)
- **The instruments are Logic, Patterns and Protocol of the AD3**. Where the other books put an oscilloscope figure (`scope`) in every exercise,
  this book uses a logic analyzer figure (`logic`). SIM and WEB exercises have nothing to build, so they have
  no wiring diagram and no AD3
- **Board marks**: BB = breadboard, — = no board. Signals that go out to a breadboard are 3 MHz or less
  (a fast clock inside the FPGA is divided first. 8-13)
- **The clock of Soft-FPGA changes with the size of the circuit**. Chapter 5 shows how to measure it (5-5), how it depends on the size (5-6),
  how to hold it constant (5-7) and how to make it precise (5-11, 5-12)
- **The thread of clocks and timers**: a 1 Hz blink (2-7) → the seconds of a stopwatch (2-9) → a 99-second timer (6-7; running it on the Pico 2 is 6-17) →
  a clock (12-4). 12-4 compares how far the same clock drifts in one day on the Pico 2 and on the FPGA.
  Timers that run on the Pico 2 come after 5-7, which fixes the clock
- **Exercises left to other books**: the electronic dice is [01-circuits 10-19](../01-circuits/10-logic/19-dice.md),
  the rotary encoder is [8-15](../01-circuits/08-sensors/15-rotary-encoder.md) and [11-8](../01-circuits/11-microcontrollers/08-rotary-encoder-irq.md),
  the ALU is [05-etc 1-2](../05-etc/01-cpu/02-alu-like.md), and
  the frequency counter is [01-circuits 0-9](../01-circuits/00-measure/09-frequency-counter.md)

<!-- toc:start -->

Essential, Introductory, Intermediate and Advanced are the numbers of planned exercises, counted as nested sets (Introductory
includes Essential, Intermediate includes Introductory, and Advanced is everything). Written is the number of finished exercises.
A finished exercise is a link.

| Chapter | Title | Essential | Introductory | Intermediate | Advanced | Written |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | Tools and preparation | 5 | 8 | 12 | 12 | 12 |
| 1 | Writing combinational circuits in Verilog | 7 | 12 | 17 | 17 | 17 |
| 2 | Sequential circuits | 7 | 11 | 19 | 19 | 19 |
| 3 | Simulation and verification | 4 | 8 | 16 | 16 | 16 |
| 4 | Soft-FPGA in the browser | 4 | 8 | 15 | 15 | 15 |
| 5 | Soft-FPGA on the Pico 2 | 6 | 21 | 27 | 27 | 27 |
| 6 | State machines | 3 | 12 | 19 | 19 | 19 |
| 7 | Communication (UART, SPI, I2C) | 3 | 10 | 19 | 19 | 19 |
| 8 | A real FPGA | 7 | 23 | 39 | 40 | 40 |
| 9 | Timing | 2 | 6 | 15 | 15 | 15 |
| 10 | Memory and arithmetic | 2 | 4 | 13 | 13 | 13 |
| 11 | Building a CPU | 0 | 3 | 13 | 22 | 22 |
| 12 | Projects | 0 | 0 | 0 | 10 | 10 |
| 13 | Booting Linux — running RISC-V RTL on a PC and in the browser | 0 | 0 | 0 | 12 | 12 |
| 14 | Booting UNIX V6 — running PDP-11 RTL in the browser and on a PC | 0 | 0 | 0 | 13 | 13 |
| 15 | Using the parts on the Tang Nano boards — PSRAM of the 9K, SDRAM of the 20K, LCD, TF card | 0 | 0 | 11 | 12 | 10 |
| 16 | 10BASE-T on an FPGA — moving the circuits of Chapter 5 of the extra projects to the Tang Nano 20K, up to UDP in hardware | 0 | 0 | 0 | 8 | 8 |
| **Total** | | **50** | **126** | **235** | **289** | **287** |

## Chapter 0 Tools and preparation

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 0-1 | [FPGA versus Soft-FPGA — one lays out the circuit, the other imitates it by computation](00-tools/01-fpga-vs-soft-fpga.md) | Essential | — | |
| 0-2 | [Installing the tools — Verilator and the Pico SDK in Docker](00-tools/02-install-tools-docker.md) | Essential | — | SIM |
| 0-3 | [The 3.3 V rule — never put 5 V on the pins of the Pico 2 or the FPGA](00-tools/03-voltage-rule-3v3.md) | Essential | BB | PICO |
| 0-4 | [Connecting the AD3 Logic — set DIO to 3.3 V and share GND](00-tools/04-ad3-logic-connect.md) | Essential | BB | PICO |
| 0-5 | [The first one — see the waveform of a counter in soft-fpga in the browser](00-tools/05-first-counter-web.md) | Essential | — | WEB |
| 0-6 | [Tools for viewing waveforms — VCD and waveform viewers](00-tools/06-waveform-viewer.md) | Introductory | — | SIM |
| 0-7 | [Finding mistakes with the Verilator lint](00-tools/07-verilator-lint.md) | Introductory | — | SIM |
| 0-8 | [Installing the tools on Windows (MSYS2)](00-tools/08-msys2-windows.md) | Intermediate | — | SIM |
| 0-9 | [Write the Pico 2 with the Debug Probe and read the UART log](00-tools/09-debug-probe-uart.md) | Intermediate | BB | PICO |
| 0-10 | [Synthesizing for an FPGA with open tools — Yosys and nextpnr](00-tools/10-open-synthesis.md) | Intermediate | BB | FPGA |
| 0-11 | [Running regressions in CI — Verilator tests on GitHub Actions](00-tools/11-ci-regression.md) | Intermediate | — | SIM |
| 0-12 | [The roles of the FPGA tools — what Yosys, nextpnr, gowin_pack and openFPGALoader do](00-tools/12-fpga-tool-roles.md) | Introductory | — | |

## Chapter 1 Writing combinational circuits in Verilog

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 1-1 | [AND, OR and NOT with assign — the logic diagram beside the Verilog](01-combinational/01-assign-gates.md) | Essential | — | SIM |
| 1-2 | [module and port — make a circuit a box and call it](01-combinational/02-module-port.md) | Essential | — | SIM |
| 1-3 | [Bundles of bits — wide signals, concatenation and slicing](01-combinational/03-bit-vectors.md) | Essential | — | SIM |
| 1-4 | [Multiplexer — choose one of two with the conditional operator](01-combinational/04-multiplexer.md) | Essential | — | SIM |
| 1-5 | [always @(*) and case — a decoder](01-combinational/05-case-decoder.md) | Essential | — | SIM |
| 1-6 | [Half adder and full adder](01-combinational/06-adders.md) | Essential | — | SIM |
| 1-7 | [4-bit adder — four full adders in a row compared with the + operator](01-combinational/07-adder4.md) | Essential | — | SIM |
| 1-8 | [7-segment decoder](01-combinational/08-seg7-decoder.md) | Introductory | — | SIM |
| 1-9 | [Comparator — equality and magnitude](01-combinational/09-comparator.md) | Introductory | — | SIM |
| 1-10 | [Priority encoder](01-combinational/10-priority-encoder.md) | Introductory | — | SIM |
| 1-11 | [Signed numbers — two's complement and signed](01-combinational/11-signed.md) | Introductory | — | SIM |
| 1-12 | [parameter and generate — a part whose width can change](01-combinational/12-parameter-generate.md) | Introductory | — | SIM |
| 1-13 | [Writing that makes a latch by accident — if without else](01-combinational/13-latch-if.md) | Intermediate | — | SIM |
| 1-14 | [Barrel shifter](01-combinational/14-barrel-shifter.md) | Intermediate | — | SIM |
| 1-15 | [Carry-lookahead adder — comparing the number of stages with ripple](01-combinational/15-carry-lookahead.md) | Intermediate | — | SIM |
| 1-17 | [Three-state and bidirectional pins (inout)](01-combinational/17-tristate-inout.md) | Intermediate | — | SIM |
| 1-18 | [Rewriting with function and localparam](01-combinational/18-function-localparam.md) | Intermediate | — | SIM |

## Chapter 2 Sequential circuits

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 2-1 | [D flip-flop — always @(posedge clk)](02-sequential/01-d-flip-flop.md) | Essential | | SIM |
| 2-2 | [Nonblocking assignment — how it differs from blocking assignment, on waveforms](02-sequential/02-nonblocking.md) | Essential | | SIM |
| 2-3 | [Reset — synchronous and asynchronous](02-sequential/03-reset.md) | Essential | | SIM |
| 2-4 | [Binary counter](02-sequential/04-binary-counter.md) | Essential | | WEB |
| 2-5 | [Clock enable — running slower without dividing the clock](02-sequential/05-clock-enable.md) | Essential | | SIM |
| 2-6 | [Shift register](02-sequential/06-shift-register.md) | Essential | | SIM |
| 2-7 | [Dividing the clock to blink an LED at 1 Hz](02-sequential/07-blink-1hz.md) | Essential | | WEB |
| 2-8 | [Up/down counter with load](02-sequential/08-updown-load.md) | Introductory | — | SIM |
| 2-9 | [Decimal counter and carry — stopwatch seconds on a 2-digit 7-segment display](02-sequential/09-decimal-counter.md) | Introductory | — | WEB |
| 2-10 | [Rising-edge detection — making a 1-clock pulse](02-sequential/10-edge-detect.md) | Introductory | — | SIM |
| 2-11 | [PWM — a counter and a comparator](02-sequential/11-pwm.md) | Introductory | — | SIM |
| 2-12 | [Ring counter and Johnson counter](02-sequential/12-ring-johnson.md) | Intermediate | — | SIM |
| 2-13 | [LFSR — pseudo-random numbers](02-sequential/13-lfsr.md) | Intermediate | — | WEB |
| 2-14 | [A Gray code counter](02-sequential/14-gray-counter.md) | Intermediate | — | SIM |
| 2-15 | [Multiplexed driving of a 7-segment display](02-sequential/15-dynamic-7seg.md) | Intermediate | BB | PICO |
| 2-17 | [Why a divided signal is not used as a clock](02-sequential/17-divided-clock.md) | Intermediate | — | SIM |
| 2-18 | [Initial values — initial versus reset](02-sequential/18-initial-reset.md) | Intermediate | — | SIM |
| 2-19 | [Pipelining — cutting long combinational logic with registers](02-sequential/19-pipeline.md) | Intermediate | — | SIM |
| 2-20 | [Ghosting on a 7-segment display — blanking between digits](02-sequential/20-seven-seg-ghost.md) | Intermediate | BB | PICO |

## Chapter 3 Simulation and verification

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 3-1 | [Testbench — clock and reset from C++](03-simulation/01-testbench.md) | Essential | — | SIM |
| 3-2 | [Writing out a waveform and reading it](03-simulation/02-waveform.md) | Essential | — | SIM |
| 3-3 | [Comparing with expected values — a testbench that reports pass or fail itself](03-simulation/03-self-check.md) | Essential | — | SIM |
| 3-4 | [Trying every input — exhaustive test of an adder](03-simulation/04-exhaustive.md) | Essential | — | SIM |
| 3-5 | [Printing a log with $display](03-simulation/05-display.md) | Introductory | — | SIM |
| 3-6 | [A testbench written in Verilog, and Icarus Verilog](03-simulation/06-icarus-testbench.md) | Introductory | — | SIM |
| 3-7 | [cocotb — writing tests in Python](03-simulation/07-cocotb.md) | Introductory | — | SIM |
| 3-8 | [assert — writing down what must never happen](03-simulation/08-assert.md) | Introductory | — | SIM |
| 3-9 | [Testing with random numbers](03-simulation/09-random.md) | Intermediate | — | SIM |
| 3-10 | [Coverage — finding the lines not tested](03-simulation/10-coverage.md) | Intermediate | — | SIM |
| 3-11 | [X and Z — two-state and four-state simulators](03-simulation/11-x-and-z.md) | Intermediate | — | SIM |
| 3-12 | [Order within one time step, and races](03-simulation/12-race.md) | Intermediate | — | SIM |
| 3-13 | [Comparing with a reference model — a C++ model and the RTL](03-simulation/13-ref-model.md) | Intermediate | — | SIM |
| 3-14 | [End-to-end protocol regression — sending UART characters through](03-simulation/14-uart-e2e.md) | Intermediate | — | SIM |
| 3-15 | [A first step into formal verification — proving a property of a counter](03-simulation/15-formal.md) | Intermediate | — | SIM |
| 3-16 | [Measuring simulation speed — how many clocks per second](03-simulation/16-sim-speed.md) | Intermediate | — | SIM |

## Chapter 4 Soft-FPGA in the browser

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 4-1 | [How soft-fpga works — Verilog → Verilator → Emscripten → browser](04-soft-fpga-web/01-how-soft-fpga-works.md) | Essential | — | WEB |
| 4-2 | [Reading the 8 bits of a counter on a logic analyzer screen](04-soft-fpga-web/02-counter-logic-screen.md) | Essential | — | WEB |
| 4-3 | [Swapping in your own Verilog and building it](04-soft-fpga-web/03-own-verilog-build.md) | Essential | — | WEB |
| 4-4 | [A traffic light state machine — the current state lights up in the diagram](04-soft-fpga-web/04-traffic-fsm.md) | Essential | — | WEB |
| 4-5 | [Bringing a signal you want to see to the outside — a thin top-level wrapper](04-soft-fpga-web/05-probe-wrapper.md) | Introductory | — | WEB |
| 4-6 | [Watching a UART loopback as a waveform](04-soft-fpga-web/06-uart-loopback.md) | Introductory | — | WEB |
| 4-7 | [Putting buttons and switches on the screen — feeding inputs from JS](04-soft-fpga-web/07-screen-switches.md) | Introductory | — | WEB |
| 4-8 | [Ring buffer and TypedArray — not calling JS on every clock](04-soft-fpga-web/08-ring-buffer-typedarray.md) | Intermediate | — | WEB |
| 4-9 | [Running in a Web Worker — keeping the screen moving](04-soft-fpga-web/09-web-worker.md) | Intermediate | — | WEB |
| 4-10 | [When memory grows, views are cut off](04-soft-fpga-web/10-memory-growth-views.md) | Intermediate | — | WEB |
| 4-11 | [Looking inside the 6502 — microsequencer and bus](04-soft-fpga-web/11-6502-microsequencer-bus.md) | Intermediate | — | WEB |
| 4-12 | [8080 and CP/M — watching the I/O bus](04-soft-fpga-web/12-8080-cpm-io-bus.md) | Intermediate | — | WEB |
| 4-13 | [Publishing on GitHub Pages](04-soft-fpga-web/13-github-pages.md) | Intermediate | — | WEB |
| 4-14 | [A signal an instruction emulator does not have — counting T states](04-soft-fpga-web/14-count-t-states.md) | Intermediate | — | WEB |
| 4-15 | [Reading an internal signal directly from C++ — names that change with the Verilator version](04-soft-fpga-web/15-read-internal-signal.md) | Introductory | — | SIM |

## Chapter 5 Soft-FPGA on the Pico 2

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 5-1 | [How Verilog runs on the Pico 2 — building Verilator's C++ with the Pico SDK](05-soft-fpga-pico/01-verilator-on-pico.md) | Essential | — | PICO |
| 5-2 | [Running a counter on the Pico 2 to light an LED](05-soft-fpga-pico/02-counter-led.md) | Essential | BB | PICO |
| 5-3 | [Connecting Verilog inputs and outputs to GPIO — read the inputs, eval, write the outputs](05-soft-fpga-pico/03-gpio-io.md) | Essential | BB | PICO |
| 5-4 | [Checking AND and OR with a DIP switch and LEDs](05-soft-fpga-pico/04-dip-and-or.md) | Essential | BB | PICO |
| 5-5 | [Measuring the Soft-FPGA clock — how many µs one clock takes](05-soft-fpga-pico/05-clock-measure.md) | Introductory | BB | PICO |
| 5-6 | [The clock changes with the size of the circuit — comparing counters and the TD4](05-soft-fpga-pico/06-clock-vs-size.md) | Introductory | BB | PICO |
| 5-7 | [Fixing the clock — running at a fixed interval with a timer interrupt](05-soft-fpga-pico/07-clock-timer.md) | Essential | BB | PICO |
| 5-8 | [Running the 4-bit TD4 CPU — DIP switches for input, LEDs for output](05-soft-fpga-pico/08-td4.md) | Essential | BB | PICO |
| 5-9 | [The upper limit of a fixed clock — choose a period longer than the heaviest clock](05-soft-fpga-pico/09-clock-limit.md) | Introductory | BB | PICO |
| 5-10 | [Measuring the spread of the clock period (jitter)](05-soft-fpga-pico/10-clock-jitter.md) | Introductory | BB | PICO |
| 5-11 | [A precise clock — PWM hardware ticks, its interrupt steps the circuit](05-soft-fpga-pico/11-clock-pwm.md) | Introductory | BB | PICO |
| 5-12 | [Measuring crystal accuracy — output 1 Hz and read the ppm with the AD3](05-soft-fpga-pico/12-crystal-ppm.md) | Introductory | BB | PICO |
| 5-13 | [Getting the Verilator runtime through on the Pico — what to cut and what to replace](05-soft-fpga-pico/13-runtime-trim.md) | Introductory | — | PICO |
| 5-14 | [Sending internal signals over USB serial](05-soft-fpga-pico/14-usb-serial.md) | Introductory | BB | PICO |
| 5-15 | [Adding a 7-segment display and a push button](05-soft-fpga-pico/15-seg7-button.md) | Introductory | BB | PICO |
| 5-16 | [Running the same Verilog in the browser and on the Pico 2 and comparing the waveforms](05-soft-fpga-pico/16-browser-vs-pico.md) | Introductory | BB | PICO |
| 5-18 | [Stepping with a clock from outside](05-soft-fpga-pico/18-ext-clock-step.md) | Intermediate | BB | PICO |
| 5-19 | [Running on two cores — core 1 does nothing but eval](05-soft-fpga-pico/19-dual-core.md) | Intermediate | BB | PICO |
| 5-20 | [Leaving the fast part to PIO — sending UART](05-soft-fpga-pico/20-pio-uart-tx.md) | Intermediate | BB | PICO |
| 5-21 | [How many times faster does optimization make it](05-soft-fpga-pico/21-optimize-speed.md) | Intermediate | BB | PICO |
| 5-22 | [Imitating gates with a netlist table — a method without Verilog](05-soft-fpga-pico/22-gate-netlist.md) | Intermediate | — | PICO |
| 5-23 | [Choosing how to build with the Pico SDK — the other procedure and where thread_local lives](05-soft-fpga-pico/23-build-choice-tls.md) | Introductory | — | PICO |
| 5-24 | [Counting circuit size — yosys synthesis and one clock run on a PC](05-soft-fpga-pico/24-size-yosys-pc.md) | Introductory | — | SIM |
| 5-25 | [Using the input on the TD4 — add 1 to the DIP switch value and show it on the LEDs](05-soft-fpga-pico/25-td4-input.md) | Introductory | BB | PICO |
| 5-26 | [Using $display, $finish and $readmemh on the Pico — build to check, and embed the ROM in initial](05-soft-fpga-pico/26-system-tasks.md) | Introductory | — | PICO |
| 5-27 | [Checking the 7-segment display and push button — counting in the emulator, current and bounce on hardware](05-soft-fpga-pico/27-seg7-button-measure.md) | Introductory | BB | PICO |
| 5-28 | [Building a learning board on breadboards — four 7-segment digits, 8 LEDs and 8 switches](05-soft-fpga-pico/28-learning-board-bb.md) | Intermediate | BB | PICO |

## Chapter 6 State machines

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 6-1 | [Writing a state machine — the state register and the next-state case](06-state-machines/01-fsm-template.md) | Essential | — | SIM |
| 6-2 | [Traffic light — green, yellow, red and a pedestrian button](06-state-machines/02-traffic-light-pico.md) | Essential | BB | PICO |
| 6-3 | [Debouncing a push button](06-state-machines/03-debounce.md) | Essential | BB | PICO |
| 6-4 | [Sequence detection — finding 1011 (Moore and Mealy)](06-state-machines/04-sequence-detector.md) | Introductory | — | WEB |
| 6-5 | [State encoding — binary, one-hot, Gray](06-state-machines/05-state-encoding.md) | Introductory | — | SIM |
| 6-6 | [A state machine with time — long press and short press](06-state-machines/06-long-short-press.md) | Introductory | — | SIM |
| 6-7 | [99-second timer — three states (set, count, ring), buzzer at 0](06-state-machines/07-timer-99s.md) | Introductory | — | SIM |
| 6-8 | [Separating the state machine from the datapath — multiplication by repeated addition](06-state-machines/08-datapath-multiplier.md) | Introductory | — | SIM |
| 6-9 | [Vending machine](06-state-machines/09-vending.md) | Intermediate | — | WEB |
| 6-10 | [Handing data over with valid and ready](06-state-machines/10-valid-ready.md) | Intermediate | — | SIM |
| 6-11 | [Getting back from an undefined state](06-state-machines/11-undefined-state.md) | Intermediate | — | SIM |
| 6-12 | [A state machine made of a ROM — microprogramming](06-state-machines/12-microprogram.md) | Intermediate | — | SIM |
| 6-13 | [Moving the time-signal state machine to Verilog — three 440 Hz beeps, then 880 Hz](06-state-machines/13-time-signal.md) | Intermediate | BB | PICO |
| 6-14 | [Scanning a keypad](06-state-machines/14-keypad-scan.md) | Intermediate | BB | PICO |
| 6-15 | [Initialization sequence for a character LCD](06-state-machines/15-lcd-init.md) | Intermediate | BB | PICO |
| 6-17 | [Running the 99-second timer on the Pico 2 — the Soft-FPGA main loop and a fixed clock](06-state-machines/17-timer-99s-pico.md) | Introductory | BB | PICO |
| 6-18 | [Long and short press on the Pico 2 — one button and three LEDs](06-state-machines/18-long-short-press-pico.md) | Introductory | BB | PICO |
| 6-19 | [Building the 99-second timer — two 7-segment displays driven directly and a piezo sounder](06-state-machines/19-timer-99s-wiring.md) | Introductory | BB | PICO |
| 6-20 | [Counting the circuit size after synthesis — state encoding, and splitting into controller and datapath](06-state-machines/20-synthesis-size.md) | Introductory | — | SIM |

## Chapter 7 Communication (UART, SPI, I2C)

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 7-1 | [UART Transmitter — Baud Rate Divider and Shift Register](07-serial/01-uart-tx.md) | Essential | BB | PICO |
| 7-2 | [UART Receiver — Tick at 16 Times and Read the Middle of Each Bit](07-serial/02-uart-rx.md) | Essential | BB | PICO |
| 7-3 | [Reading UART Characters with the AD3 Protocol](07-serial/03-uart-protocol.md) | Essential | BB | PICO |
| 7-4 | [SPI Master](07-serial/04-spi-master.md) | Introductory | — | SIM |
| 7-5 | [I2C Master — Reading a Temperature Sensor](07-serial/05-i2c-master-temperature.md) | Introductory | — | SIM |
| 7-6 | [How Many Percent of Baud Rate Error Is Allowed](07-serial/06-baud-tolerance.md) | Introductory | — | SIM |
| 7-7 | [Echo Back — Return the Characters Received](07-serial/07-echo.md) | Introductory | BB | PICO |
| 7-8 | [SPI Slave — Imitating the 74HC595](07-serial/08-spi-slave-595.md) | Intermediate | BB | PICO |
| 7-9 | [I2C Slave](07-serial/09-i2c-slave.md) | Intermediate | BB | PICO |
| 7-10 | [Inserting a FIFO — Preventing Dropped Characters](07-serial/10-fifo-echo.md) | Intermediate | BB | PICO |
| 7-11 | [Parsing a Text Protocol — RUP](07-serial/11-rup.md) | Intermediate | BB | PICO |
| 7-12 | [WS2812 — Making 800 kHz Timing](07-serial/12-ws2812.md) | Intermediate | BB | FPGA |
| 7-13 | [Receiving an Infrared Remote Control](07-serial/13-ir-nec.md) | Intermediate | BB | PICO |
| 7-15 | [Manchester Code](07-serial/15-manchester.md) | Intermediate | BB | PICO |
| 7-16 | [Computing a CRC in a Circuit](07-serial/16-crc.md) | Intermediate | — | SIM |
| 7-17 | [How Many bps Can the Soft-FPGA UART Reach](07-serial/17-uart-max-bps.md) | Intermediate | BB | PICO |
| 7-18 | [Putting the SPI Master on the Pico 2 — Watching with the 74HC595 LEDs and the AD3](07-serial/18-spi-master-pico.md) | Introductory | BB | PICO |
| 7-19 | [Reading the I2C Temperature Sensor with the Pico 2 — Building with the LM75 and Watching with the AD3](07-serial/19-i2c-temperature-pico.md) | Introductory | BB | PICO |
| 7-20 | [Making Baud Rate Error with the Pico 2 and Seeing Whether the AD3 Can Read It](07-serial/20-baud-skew-pico.md) | Introductory | BB | PICO |

## Chapter 8 A real FPGA

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 8-1 | [Inside an FPGA — LUTs, flip-flops and routing](08-fpga-board/01-lut-ff-routing.md) | Essential | — | |
| 8-2 | [Recommended FPGA boards — compared by size, features, price and amount of information](08-fpga-board/02-recommended-boards.md) | Essential | — | FPGA |
| 8-3 | [When the Tang Nano 20K arrives — install the tools and check the factory behavior, the programmer, the LEDs and the buttons](08-fpga-board/03-tang-nano-20k-first-test.md) | Essential | BB | FPGA |
| 8-4 | [Blinking an LED — one round of synthesis, place-and-route and programming](08-fpga-board/04-blink-flow.md) | Essential | BB | FPGA |
| 8-5 | [Pin assignment — the constraints file](08-fpga-board/05-constraints.md) | Essential | BB | FPGA |
| 8-6 | [Running the same Verilog that ran on the Pico 2 on an FPGA](08-fpga-board/06-same-verilog-on-fpga.md) | Essential | BB | FPGA |
| 8-7 | [Comparing the speed of the Soft-FPGA and an FPGA with the AD3](08-fpga-board/07-speed-soft-vs-fpga.md) | Essential | BB | FPGA |
| 8-8 | [Reading the synthesis report — counts of LUTs and flip-flops](08-fpga-board/08-synth-report.md) | Introductory | — | FPGA |
| 8-9 | [Connecting a push button and a 7-segment display](08-fpga-board/09-button-seg7.md) | Introductory | BB | FPGA |
| 8-10 | [Making a clock with the PLL](08-fpga-board/10-pll.md) | Introductory | BB | FPGA |
| 8-11 | [Block RAM](08-fpga-board/11-block-ram.md) | Introductory | — | FPGA |
| 8-12 | [Programming that disappears at power-off, and programming that stays](08-fpga-board/12-sram-vs-flash.md) | Introductory | BB | FPGA |
| 8-13 | [Signals to the breadboard stay at 3 MHz or below — divide a fast clock before taking it out](08-fpga-board/13-divide-for-breadboard.md) | Introductory | BB | FPGA |
| 8-14 | [What fits in one LUT — functions of 4 inputs](08-fpga-board/14-lut4-function.md) | Intermediate | — | FPGA |
| 8-15 | [The dedicated carry circuit](08-fpga-board/15-carry-chain.md) | Intermediate | — | FPGA |
| 8-16 | [Putting a logic analyzer inside the FPGA](08-fpga-board/16-internal-la.md) | Intermediate | BB | FPGA |
| 8-17 | [Seeing pin drive strength and rise time in the waveform](08-fpga-board/17-drive-strength.md) | Intermediate | BB | FPGA |
| 8-18 | [Comparing the results of open tools and vendor tools](08-fpga-board/18-open-vs-vendor.md) | Intermediate | BB | FPGA |
| 8-19 | [Putting a picture on HDMI](08-fpga-board/19-hdmi.md) | Intermediate | BB | FPGA |
| 8-20 | [Connecting to 5 V circuits — level shifting](08-fpga-board/20-level-shift.md) | Intermediate | BB | FPGA |
| 8-21 | [Seeing the placement in a figure](08-fpga-board/21-placement.md) | Intermediate | BB | FPGA |
| 8-22 | [Running the TD4 on an FPGA — TD4.v unchanged, with a divided 5 Hz as its clock](08-fpga-board/22-td4-on-fpga.md) | Introductory | BB | FPGA |
| 8-23 | [Unused registers disappear in synthesis — why the 17 bits of the TD4 become 12](08-fpga-board/23-unused-registers.md) | Introductory | — | FPGA |
| 8-24 | [Loading ROM contents with $readmemh — block RAM or LUTs](08-fpga-board/24-rom-readmemh.md) | Introductory | — | FPGA |
| 8-25 | [Changing boards — moving the 20K blinker to the 9K. The same Verilog, with only the device, the constraints file and the button polarity changed](08-fpga-board/25-port-to-9k.md) | Introductory | BB | FPGA |
| 8-26 | [Talking to the PC over the board's USB serial — the echo of 7-7 at 27 MHz and 115 200 bps](08-fpga-board/26-usb-uart.md) | Introductory | BB | FPGA |
| 8-27 | [Building an SoC with LiteX — boot the BIOS in simulation and load your own C with serialboot](08-fpga-board/27-litex-soc.md) | Advanced | — | SIM |
| 8-28 | [8-28 (in Japanese)](../../06-fpga/08-fpga-board/28-beep.md) | Introductory | BB | FPGA |
| 8-29 | [8-29 (in Japanese)](../../06-fpga/08-fpga-board/29-beep-button.md) | Introductory | BB | FPGA |
| 8-30 | [8-30 (in Japanese)](../../06-fpga/08-fpga-board/30-melody.md) | Introductory | BB | FPGA |
| 8-31 | [8-31 (in Japanese)](../../06-fpga/08-fpga-board/31-morse.md) | Introductory | BB | FPGA |
| 8-32 | [8-32 (in Japanese)](../../06-fpga/08-fpga-board/32-morse-examples.md) | Introductory | BB | FPGA |
| 8-33 | [8-33 (in Japanese)](../../06-fpga/08-fpga-board/33-envelope.md) | Intermediate | BB | FPGA |
| 8-34 | [8-34 (in Japanese)](../../06-fpga/08-fpga-board/34-volume.md) | Intermediate | BB | FPGA |
| 8-35 | [8-35 (in Japanese)](../../06-fpga/08-fpga-board/35-reverb.md) | Intermediate | BB | FPGA |
| 8-36 | [8-36 (in Japanese)](../../06-fpga/08-fpga-board/36-chord.md) | Intermediate | BB | FPGA |
| 8-37 | [8-37 (in Japanese)](../../06-fpga/08-fpga-board/37-wave-table.md) | Intermediate | BB | FPGA |
| 8-38 | [8-38 (in Japanese)](../../06-fpga/08-fpga-board/38-karplus-strong.md) | Intermediate | BB | FPGA |
| 8-39 | [8-39 (in Japanese)](../../06-fpga/08-fpga-board/39-fm.md) | Intermediate | BB | FPGA |
| 8-40 | [8-40 (in Japanese)](../../06-fpga/08-fpga-board/40-grand.md) | Intermediate | BB | FPGA |

## Chapter 9 Timing

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 9-1 | [Setup and hold — the time around the clock edge when D must not move](09-timing/01-setup-hold.md) | Essential | — | SIM |
| 9-2 | [Receive an outside signal with two flip-flops](09-timing/02-sync-two-ff.md) | Essential | BB | FPGA |
| 9-3 | [Maximum operating frequency — reading the timing report](09-timing/03-fmax-report.md) | Introductory | — | FPGA |
| 9-4 | [Measuring propagation delay — a ring oscillator of inverters](09-timing/04-ring-oscillator.md) | Introductory | BB | FPGA |
| 9-5 | [Glitches — narrow pulses on a combinational output](09-timing/05-glitch.md) | Introductory | BB | FPGA |
| 9-6 | [Seeing metastability](09-timing/06-metastable.md) | Intermediate | BB | FPGA |
| 9-7 | [One bit crossing clocks](09-timing/07-cdc-bit.md) | Intermediate | — | FPGA |
| 9-8 | [A bus across clock domains — Gray code and an asynchronous FIFO](09-timing/08-async-fifo.md) | Intermediate | — | FPGA |
| 9-9 | [Writing timing constraints](09-timing/09-timing-constraints.md) | Intermediate | — | FPGA |
| 9-10 | [Raising the maximum frequency with a pipeline](09-timing/10-pipeline-fmax.md) | Intermediate | — | FPGA |
| 9-11 | [Releasing reset in step with the clock](09-timing/11-reset-sync.md) | Intermediate | — | FPGA |
| 9-13 | [Setup with an outside IC — input and output delays](09-timing/13-io-delay.md) | Intermediate | BB | FPGA |
| 9-14 | [Does Soft-FPGA have timing — order of computation and delay](09-timing/14-soft-fpga-timing.md) | Intermediate | BB | PICO |
| 9-15 | [A ring oscillator model — it does not oscillate in a simulation without delays](09-timing/15-ring-oscillator-model.md) | Introductory | — | SIM |
| 9-16 | [9-16 (in Japanese)](../../06-fpga/09-timing/16-ev-sim.md) | Intermediate | — | SIM |

## Chapter 10 Memory and arithmetic

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 10-1 | [ROM — an array and $readmemh](10-memory-arithmetic/01-rom-readmemh.md) | Essential | — | SIM |
| 10-2 | [RAM — reading and writing on the clock](10-memory-arithmetic/02-ram.md) | Essential | — | SIM |
| 10-3 | [FIFO](10-memory-arithmetic/03-fifo.md) | Introductory | — | SIM |
| 10-4 | [Multiplication — the operator, and repeated shift and add](10-memory-arithmetic/04-multiplier.md) | Introductory | — | SIM |
| 10-5 | [Fixed point](10-memory-arithmetic/05-fixed-point.md) | Intermediate | — | SIM |
| 10-6 | [Division](10-memory-arithmetic/06-divider.md) | Intermediate | — | SIM |
| 10-7 | [FIR filter](10-memory-arithmetic/07-fir.md) | Intermediate | BB | FPGA |
| 10-8 | [DDS — making a sine wave by adding to the phase](10-memory-arithmetic/08-dds.md) | Intermediate | BB | FPGA |
| 10-9 | [A 1-bit ΔΣ DAC — smooth it with an RC and view the spectrum on the AD3](10-memory-arithmetic/09-delta-sigma.md) | Intermediate | BB | FPGA |
| 10-10 | [A PWM DAC and its distortion](10-memory-arithmetic/10-pwm-dac.md) | Intermediate | BB | FPGA |
| 10-11 | [CORDIC](10-memory-arithmetic/11-cordic.md) | Intermediate | — | SIM |
| 10-13 | [A RAM with separate read and write ports](10-memory-arithmetic/13-dual-port-ram.md) | Intermediate | — | FPGA |
| 10-14 | [Holding the board in 64 bits — bitboard operations](10-memory-arithmetic/14-bitboard.md) | Intermediate | — | SIM |

## Chapter 11 Building a CPU

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 11-1 | [The structure of the TD4 — 4-bit registers, an adder and a ROM](11-cpu/01-td4-architecture.md) | Introductory | — | WEB |
| 11-2 | [Following the TD4 instructions one at a time in waveforms](11-cpu/02-td4-trace.md) | Introductory | — | WEB |
| 11-3 | [Writing a TD4 program — a timer](11-cpu/03-td4-timer.md) | Intermediate | BB | PICO |
| 11-4 | [Comparing the TD4 with one built from 74-series ICs](11-cpu/04-td4-vs-74hc.md) | Intermediate | — | |
| 11-5 | [Adding instructions to the TD4](11-cpu/05-td4-add-instructions.md) | Intermediate | — | SIM |
| 11-6 | [Writing an assembler](11-cpu/06-assembler.md) | Intermediate | — | SIM |
| 11-7 | [Reading the 6502 — running the Apple-I wozmon](11-cpu/07-wozmon.md) | Intermediate | — | WEB |
| 11-8 | [Running Integer BASIC on the 6502](11-cpu/08-integer-basic.md) | Advanced | — | WEB |
| 11-9 | [Running CP/M 2.2 on the 8080](11-cpu/09-cpm22.md) | Advanced | — | WEB |
| 11-10 | [Interrupts](11-cpu/10-interrupt.md) | Intermediate | — | SIM |
| 11-11 | [Designing your own 8-bit CPU](11-cpu/11-cpu8-design.md) | Intermediate | — | SIM |
| 11-12 | [Putting the 6502 on a real FPGA](11-cpu/12-6502-fpga.md) | Intermediate | BB | FPGA |
| 11-13 | [Turning C into RV32I machine code and printing Hello on PicoRV32 — a frame in which the CPU can be swapped](11-cpu/13-riscv-hello-picorv32.md) | Advanced | — | SIM |
| 11-14 | [Building a 4-instruction RV32I — Hello with only ADDI, LBU, SW and BEQ](11-cpu/14-rv4-four-instructions.md) | Advanced | — | SIM |
| 11-15 | [Widening your own RV32I to 8 instructions — running the Hello GCC produced](11-cpu/15-rv8-gcc-hello.md) | Advanced | — | SIM |
| 11-16 | [Running PicoRV32 on the Pico 2 Soft-FPGA — measuring instructions per second](11-cpu/16-picorv32-soft-fpga.md) | Advanced | BB | PICO |
| 11-17 | [Putting PicoRV32 on a real FPGA — comparing the same machine code with the Soft-FPGA](11-cpu/17-picorv32-fpga.md) | Advanced | BB | FPGA |
| 11-18 | [Running the same machine code on the RISC-V inside the Pico 2 (Hazard3)](11-cpu/18-hazard3-same-code.md) | Advanced | BB | PICO |
| 11-19 | [Showing the inside of TD4 on the browser screen — adding lanes to the harness](11-cpu/19-td4-browser-lanes.md) | Introductory | — | WEB |
| 11-20 | [Checking the 6502 FPGA on a PC — a testbench on the UART pins, and synthesis](11-cpu/20-6502-fpga-verify.md) | Intermediate | — | FPGA |
| 11-21 | [Why put a CPU on an FPGA — is it just a slow microcontroller, the standard cores, and uses without a CPU](11-cpu/21-why-cpu-on-fpga.md) | Advanced | — | |
| 11-22 | [11-22 (in Japanese)](../../06-fpga/11-cpu/22-td4-jtag-debugger.md) | Intermediate | — | FPGA |

## Chapter 12 Projects

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 12-1 | [Reversi accelerator — legal moves and flips in hardware](12-projects/01-reversi-accel.md) | Advanced | — | SIM |
| 12-2 | [Playing Reversi against a PC over UART](12-projects/02-reversi-uart.md) | Advanced | BB | PICO |
| 12-3 | [Pong — a game that runs on gates alone](12-projects/03-pong.md) | Advanced | — | WEB |
| 12-4 | [Clock — count 27 MHz, show the time on a 4-digit 7-segment display, and set it by the time signal](12-projects/04-clock.md) | Advanced | BB | FPGA |
| 12-5 | [DDS signal generator](12-projects/05-dds.md) | Advanced | BB | FPGA |
| 12-6 | [Building a Small Logic Analyzer](12-projects/06-logic-analyzer.md) | Advanced | BB | FPGA |
| 12-7 | [Pong and the TV screen — the size of the 1972 circuit and NTSC scanning](12-projects/07-pong-tv-ntsc.md) | Advanced | — | |
| 12-8 | [Playing Reversi from a PC — play against play.py and compare the circuit with C over 200 games](12-projects/08-reversi-play-pc.md) | Advanced | BB | PICO |
| 12-9 | [Reading the Reversi UART with Logic — adding the decoder and the 3 state lines](12-projects/09-reversi-uart-logic.md) | Advanced | BB | PICO |
| 12-10 | [Watching the Pong signals with the Logic Analyzer — stopping with a trigger while you play](12-projects/10-pong-logic-analyzer.md) | Advanced | — | WEB |

## Chapter 13 Booting Linux — running RISC-V RTL on a PC and in the browser

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 13-1 | [Touch RISC-V Linux in the Browser — a BusyBox Shell from a Saved State](13-linux/01-browser-linux-shell.md) | Advanced | — | WEB |
| 13-2 | [Boot Linux on Verilator — 330 Million Clocks, About 14 Minutes, to the Shell](13-linux/02-verilator-linux-boot.md) | Advanced | — | SIM |
| 13-3 | [Read the Boot Log — Where OpenSBI, the Kernel, init and the Shell Begin](13-linux/03-read-boot-log.md) | Advanced | — | SIM |
| 13-4 | [Drop --timing and Drive the Clock from C++ — the Same Behavior Clock for Clock](13-linux/04-clock-in-cpp.md) | Advanced | — | SIM |
| 13-5 | [Add UART Receive to the Model — How a Typed Character Reaches the Shell](13-linux/05-uart-rx.md) | Advanced | — | SIM |
| 13-6 | [Save and Restore the Model — --savable, and a Match with Simply Continuing](13-linux/06-save-restore.md) | Advanced | — | SIM |
| 13-7 | [Making the Save File Small — 336 MB Becomes 8.3 MB with gzip](13-linux/07-shrink-state.md) | Advanced | — | SIM |
| 13-8 | [Running It in Wasm — About 0.9 Times the Speed of the PC](13-linux/08-wasm.md) | Advanced | — | WEB |
| 13-9 | [Follow a Key Press to the Interrupt in Waveforms](13-linux/09-key-to-interrupt.md) | Advanced | — | WEB |
| 13-10 | [Watch ls Run in U Mode — System Calls and sret](13-linux/10-ls-user-mode.md) | Advanced | — | WEB |
| 13-11 | [The Register Panel — Rebuilding x0 to x31 from the Writeback Record](13-linux/11-register-panel.md) | Advanced | — | WEB |
| 13-12 | [The Wait from init to the Shell — Sleeping to the Next Tick after Each SD Read](13-linux/12-init-to-shell-wait.md) | Advanced | — | SIM |

## Chapter 14 Booting UNIX V6 — running PDP-11 RTL in the browser and on a PC

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 14-1 | [Touching PDP-11 UNIX V6 in the browser — from rkunix to login and ls](14-unix-v6/01-browser-unix-v6.md) | Advanced | — | WEB |
| 14-2 | [Booting UNIX V6 on a PC — running the Verilator model in a terminal and comparing it with SIMH](14-unix-v6/02-verilator-unix-v6.md) | Advanced | — | SIM |
| 14-3 | [Following the boot — boot ROM, block 0, kernel, first user mode](14-unix-v6/03-boot-trace.md) | Advanced | — | SIM |
| 14-4 | [Bus cycles of one instruction — reading fetch to write with istate](14-unix-v6/04-bus-cycle-istate.md) | Advanced | — | WEB |
| 14-5 | [Catching your own instruction with as, nm and od — a small loop on the waveform](14-unix-v6/05-as-db-loop.md) | Advanced | — | WEB |
| 14-6 | [Expression trigger — stopping at the clock where an expression of signals holds](14-unix-v6/06-expr-trigger.md) | Advanced | — | WEB |
| 14-7 | [The entry of a system call — into the kernel with the trap instruction, back with rtt](14-unix-v6/07-syscall-trap.md) | Advanced | — | SIM |
| 14-8 | [MMU — separating kernel and user with 8 pages](14-unix-v6/08-mmu-pages.md) | Advanced | — | SIM |
| 14-9 | [Clock interrupts and RK11 transfers — 60 Hz ticks and disk reads](14-unix-v6/09-clock-rk11.md) | Advanced | — | SIM |
| 14-10 | [swtch — seeing "You are not expected to understand this" on the waveform](14-unix-v6/10-swtch.md) | Advanced | — | SIM |
| 14-11 | [SETD — the first instruction of a C program is a trap that is ignored](14-unix-v6/11-setd-trap.md) | Advanced | — | SIM |
| 14-12 | [Making Hello with ed and cc — through the 1975 C compiler](14-unix-v6/12-ed-cc-hello.md) | Advanced | — | WEB |
| 14-13 | [Testing the CPU — instruction tests, boot tests, comparison with SIMH](14-unix-v6/13-cpu-tests.md) | Advanced | — | SIM |

## Chapter 15 Using the parts on the Tang Nano boards — PSRAM of the 9K, SDRAM of the 20K, LCD, TF card

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 15-1 | [Lighting the RGB LED (WS2812) on the 20K Board — the Circuit of 7-12 at 27 MHz](15-tang-nano/01-ws2812-onboard.md) | Intermediate | BB | FPGA |
| 15-2 | [Reading and Writing the PSRAM of the 9K — 64 Mbit of Memory inside the Package](15-tang-nano/02-psram-9k.md) | Intermediate | BB | FPGA |
| 15-3 | [Read and Write the SDRAM of the 20K — Initialization, Refresh, CAS Latency](15-tang-nano/03-sdram-20k.md) | Intermediate | BB | FPGA |
| 15-4 | [Frame Buffer — a 160 × 120 Picture in Block RAM, Sent to HDMI](15-tang-nano/04-framebuffer-hdmi.md) | Intermediate | BB | FPGA |
| 15-5 | [Drive a 40-Pin RGB LCD — 480 × 272 with a 9 MHz Dot Clock](15-tang-nano/05-rgb-lcd.md) | Intermediate | BB | FPGA |
| 15-6 | [Reading Data from the SPI Flash — Reading the Configuration Flash from Your Own Circuit](15-tang-nano/06-spi-flash-read.md) | Intermediate | BB | FPGA |
| 15-7 | [Reading a TF Card in SPI Mode — Initialization and One 512-Byte Block](15-tang-nano/07-tf-card-spi.md) | Intermediate | BB | FPGA |
| 15-8 | [See the Size Difference in Numbers — the Same Designs Synthesized for the 9K and the 20K](15-tang-nano/08-size-9k-vs-20k.md) | Intermediate | BB | FPGA |
| 15-9 | [Change the Frequency with the 20K's Clock Generator IC (MS5351) and Count It inside the FPGA](15-tang-nano/09-ms5351-clock.md) | Intermediate | BB | FPGA |
| 15-10 | [Make Sound with the 20K's I2S Amplifier — a Sine Table Sent at 46.875 kHz (about 48 kHz)](15-tang-nano/10-i2s-audio.md) | Intermediate | BB | FPGA |
| 15-11 | Putting RISC-V on the 20K with the SDRAM as main memory | Advanced | — | FPGA |
| 15-12 | Connecting a 1.14-inch SPI LCD to the 9K — initialization commands and color bands at 240 × 135 | Intermediate | BB | FPGA |

## Chapter 16 10BASE-T on an FPGA — moving the circuits of Chapter 5 of the extra projects to the Tang Nano 20K, up to UDP in hardware

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 16-1 | [Making 60 MHz and sending link pulses so a router links up — the circuit of 05-etc 5-2 with the Pico 2 replaced by a Tang Nano 20K](16-ethernet-10base-t/01-link-pulse.md) | Advanced | PF | FPGA |
| 16-2 | [Sending one frame — Manchester coding and CRC-32 in logic, the FCS checked in simulation](16-ethernet-10base-t/02-tx-frame.md) | Advanced | PF | FPGA |
| 16-3 | [Receiving — decoding Manchester by sampling 6 times at 60 MHz, checked by looping back the transmitter](16-ethernet-10base-t/03-rx-manchester.md) | Advanced | PF | FPGA |
| 16-4 | [Reading a frame — checking the destination MAC and CRC in logic, and printing the header over USB serial](16-ethernet-10base-t/04-rx-header.md) | Advanced | PF | FPGA |
| 16-5 | [Answering ARP and ping — an IP address held by a state machine alone](16-ethernet-10base-t/05-arp-ping.md) | Advanced | PF | FPGA |
| 16-6 | [UDP echo — sending a received datagram back unchanged](16-ethernet-10base-t/06-udp-echo.md) | Advanced | PF | FPGA |
| 16-7 | [Announcing full duplex with FLP bursts — auto-negotiation up to the Ack](16-ethernet-10base-t/07-flp-autoneg.md) | Advanced | PF | FPGA |
| 16-8 | [LiteEth on the 20K — isolation with a transformer RJ45, ping, Etherbone and TFTP boot](16-ethernet-10base-t/08-liteeth.md) | Advanced | PF | FPGA |

<!-- toc:end -->
