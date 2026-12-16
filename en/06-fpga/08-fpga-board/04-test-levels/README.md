---
title: "Side note: kinds of FPGA tests — how far each one tells you, and what it cannot"
ja: 9316044854d4c6637fd6455499f3ac000a05744f
---

# Side note: kinds of FPGA tests — how far each one tells you, and what it cannot

A side note to [8-4 Blinking an LED](../04-blink-flow.md). It is not an exercise, so it does not appear in the contents or the progress table.

"It passed in simulation" and "it ran on hardware" cover different ground. The tests used in this book are compared here, in order of how close they are to the real thing.

- **Find logic mistakes inside the PC.** It is fast, every signal is visible, and the result is the same every time
- **A real FPGA is worth testing even with nothing connected outside.** Simulation cannot fully check synthesis and place-and-route errors, the PLL, or clock domain crossings
- **Voltages and outside parts stay unknown until you connect them and measure**

## Comparison by kind

| Kind | What you need | What it tells you | What it cannot tell you | Example in this book |
| --- | --- | --- | --- | --- |
| 1. Simulator on a PC (Verilator, Icarus Verilog) | PC | whether the logic does what you meant. Every signal can be seen clock by clock | synthesis and place-and-route errors, real delays, the inside of the PLL, voltages | [3-3](../../03-simulation/03-self-check.md), [3-4](../../03-simulation/04-exhaustive.md) |
| 2. Synthesis and place-and-route reports on a PC | PC | whether it fits in the FPGA, the estimated maximum frequency, registers that disappeared | whether the logic is right, whether the real part behaves that way | [8-8](../08-synth-report.md), [9-3](../../09-timing/03-fmax-report.md) |
| 3. Soft-FPGA (Pico 2) | Pico 2, outside circuit | whether the same Verilog works with real switches and LEDs connected | FPGA synthesis, place-and-route and PLL, fast circuits | [8-6](../06-same-verilog-on-fpga.md), [8-7](../07-speed-soft-vs-fpga.md) |
| 4. Real FPGA, no outside circuit | board and USB | whether the programmed circuit works correctly inside: synthesis, place-and-route, initial values, PLL, parts on the board | anything beyond the pins. Only the signals you built a recorder for are visible | [8-16](../16-internal-la.md), [15-3](../../15-tang-nano/03-sdram-20k.md) |
| 5. Real FPGA, reading back its own pins | same as 4 | in addition to 4, the high and low levels after the output circuit | wrong pin numbers, voltages, the shape of the edges | [16-5](../../16-ethernet-10base-t/05-arp-ping.md) |
| 6. Real FPGA, outputs wired to inputs | jumper wires | in addition to 5, the pin numbers and the input circuit | outside parts, how it gets along with other equipment | — |
| 7. Real FPGA, with the outside circuit | outside circuit, AD3 | voltages, waveforms, values and wiring of the outside parts | behavior with partners, temperatures and supplies you did not try | [8-17](../17-drive-strength.md), [8-20](../20-level-shift.md) |
| 8. Real FPGA, with the real partner | a router, a PC and so on | whether it can talk to the other equipment | why it fails when it does (go back to 7 or below to look) | `ping` in [16-5](../../16-ethernet-10base-t/05-arp-ping.md) |

This book has no example of 6 yet.

## Choosing by the mistake you want to find

○ finds it, △ depends on the conditions, × does not find it.

| Mistake to find | 1. Simulator | 2. Synthesis reports | 4. Hardware, no outside circuit | 5 and 6. Read-back and loopback | 7 and 8. Hardware with outside circuit |
| --- | --- | --- | --- | --- | --- |
| logic mistakes | ○ | × | ○ | ○ | △ only the pins are visible |
| mistakes on rare inputs | ○ only for the inputs you tried | × | △ many can be tried quickly, but the cause is hard to trace | △ | △ |
| forgotten reset, initial values | △ hidden when the testbench applies a reset | × | ○ | ○ | ○ |
| not fast enough | × | ○ estimate | △ only for that one board at that temperature | △ | △ |
| errors of the synthesis and place-and-route tools | × | × | ○ | ○ | ○ |
| PLL settings | × | △ only the set values | ○ count it with another clock | ○ | ○ |
| clock domain crossing | △ only mistakes in the order of events | × | △ keep it running on a clock from another crystal. Rare events can still be missed | △ | △ |
| pin numbers | × | × | × | △ found if you use a wire | ○ |
| voltage, edges, noise | × | × | × | × | ○ |
| values and wiring of outside parts | △ as far as the model of the part goes | × | × | × | ○ |
| misreading the standard | × the testbench misreads it the same way | × | × same | × same | ○ with the real partner |

Kind 3, the Soft-FPGA, is left out of the table. It finds logic mistakes and problems in the outside circuit, but its synthesis, PLL and pin numbers are not those of the FPGA.

## Cases that really happened in this book

| Exercise | Test that passed | Test that found it later | What was different |
| --- | --- | --- | --- |
| [8-26](../26-usb-uart.md), [15-9](../../15-tang-nano/09-ms5351-clock.md) | simulation | hardware | the testbench applies a reset first, which hid the fault that the circuit was never reset |
| [10-13](../../10-memory-arithmetic/13-dual-port-ram.md) | simulation | hardware, no outside circuit | when a write and a read overlapped on different clocks, a word with mixed bits was read. 2 times in 130 test runs |
| [16-5](../../16-ethernet-10base-t/05-arp-ping.md) | a test with the single `ping` of the text | a test with an added `ping` whose checksum overflows | a circuit broken on purpose passed with the `ping` of the text. **What was missing was not hardware but the input signals** |
| [16-5](../../16-ethernet-10base-t/05-arp-ping.md) | simulation, and a hardware test whose partner runs on the same clock | a hardware test that keeps sending from a partner on another crystal, no outside circuit | a circuit that uses the received signal without flip-flops lost replies only with the partner on another crystal |

Even if the same test runs both in simulation and on hardware, a mistake that the input signals do not touch is not found.

## The order to work in

1. Get the logic right in the simulator. Also see that a circuit broken on purpose fails (the proof that the test works)
2. Look at the frequency and the size in the synthesis and place-and-route reports
3. Run it inside the FPGA alone, before connecting the outside circuit
4. Read back the output pins, or loop them back with a wire
5. Connect the outside circuit and measure voltages and waveforms with the AD3
6. Connect it to the real partner

When it does not work, go back one step. If it has passed up to 3, the suspects narrow down to what lies beyond the pins.

**When it passes, write which kind of test it passed.** "Tested" alone does not say whether the voltages were checked or only the logic.
This book keeps them apart with dates: `measured:` for an exercise whose outside circuit was built and measured, and `hwtest:` for one checked only inside the FPGA.
