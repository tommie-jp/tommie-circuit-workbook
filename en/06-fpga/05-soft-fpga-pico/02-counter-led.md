---
book: fpga
chapter: 5
id: 5-2
title: Running a counter on the Pico 2 to light an LED
tier: 50
source: 自作
board: BB
device: PICO
ja: 2d8e5c0f956ee9bda754fc4f21025dabd0abd371
---

# 5-2 Running a counter on the Pico 2 to light an LED

> [!WARNING]
> **This exercise has not been built on hardware.** We checked the `.uf2` build and counted loops by running the same main loop on a PC.
> It has not been written to a Pico 2 and the blinking has not been measured. The blink rate in "Values to check" is to be measured and written into the table.

`blink.v` of 2-7 was a circuit that blinks an LED once every `CLK_HZ` clocks.
On an FPGA, putting the board's crystal frequency into `CLK_HZ` (27 MHz on the Tang Nano 9K) gives exactly 1 Hz.

The Soft-FPGA on the Pico 2 has no clock like a crystal. As seen in 5-1, one clock advances each time the main loop goes around.
The time for one pass is set by the amount of computation and is not known before writing the code. This exercise runs with a provisional value of 100 000 in `CLK_HZ`
and checks with the Logic of the AD3 that **the blinking is not 1 Hz**. From the measured blink rate, the clock frequency on the Pico 2 can be worked out.

## Blink rate and clock

`blink.v` inverts the LED every HALF = `CLK_HZ` / 2 clocks (`BLINK_HZ` = 1). One blink period is 2 × HALF = `CLK_HZ` clocks.
One pass of the main loop is one clock, so with f<sub>clk</sub> the clock frequency on the Pico 2, the following holds (calculated value).

```text
blink frequency f_led = f_clk / CLK_HZ
f_clk = CLK_HZ x f_led = 100 000 x f_led
```

| Time for one pass of the main loop (assumed value) | f<sub>clk</sub> | Blinking (calculated value) |
| --- | --- | --- |
| 10 µs | 100 kHz | 1 Hz (`CLK_HZ` = 100 000 fits exactly in this case) |
| 5 µs | 200 kHz | 2 Hz |
| 20 µs | 50 kHz | 0.5 Hz |

How many µs one pass takes is not fixed to any row of this table. Get f<sub>clk</sub> from the measured f<sub>led</sub> with the equation above.

## Logic diagram and Verilog

The circuit is Fig. 1 of 2-7 (the LED inverts each time the counter counts HALF) and `blink.v` of 2-7 as it is. It is not rewritten.
The only change for running on the Pico 2 is `CLK_HZ`, set by passing `-GCLK_HZ=100000` to Verilator.

The files and commands for building this exercise are as in [the "Files" and "Build it" of 5-1](01-verilator-on-pico.md#files).
`verilate.sh` passes `-GCLK_HZ=100000`, and `main.cpp` outputs the LED on GP14. Write the `build/blink_pico.uf2` made in 5-1 (92 160 bytes) to the Pico 2.

### Counting the main loop on a PC

Before writing to the Pico 2, the same `main.cpp` was run on a PC. The Pico SDK's `gpio_init`, `gpio_put` and others were replaced by
stand-ins that run on a PC (functions that only remember the value written and the count), and the code was built for the PC with Verilator's `--exe --build`.
The number of calls to `gpio_put` is the number of passes of the main loop (= the number of clocks).

```text
LED=1 at loop 50000 (50000 loops after previous)
LED=0 at loop 100000 (50000 loops after previous)
LED=1 at loop 150000 (50000 loops after previous)
LED=0 at loop 200000 (50000 loops after previous)
```

The LED inverted every 50 000 passes, and one blink period was 100 000 passes (= `CLK_HZ`). This matches the equation above.
The time for one pass on the PC differs from the Pico 2, so only the number of passes is looked at here.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/02-counter-led.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 GP14 through 330 Ω and an LED to GND
parts:
  MCU: pico2 9,3 mirror
  R1: resistor 12,5 14,5 330
  D1: led 14,5 14,7 red
  G1: ground 14,7
  G2: ground 6.5,1
wires:
  - MCU.GP14 -| 12,5
  - MCU.GND38 -| 6.5,1
style:
  pitch: 1.2
```

</details>

- The Pico 2 box is drawn mirrored left to right (`mirror`). GP14 (pin 19) comes to the right, so the signal flows from left to right
- The LED current is (3.3 − 2.0) / 330 ≈ 3.9 mA (calculated value, with V<sub>F</sub> of the red LED taken as 2.0 V). The same as 0-3
- 330 Ω is an E24 value. The power comes from the USB of the Pico 2
- The GND of the Pico 2 (pin 38) and the GND of the LED are the same GND. In the wiring diagram they are joined by the − rail

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/02-counter-led.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Watching the LED on GP14 with AD3 Logic (DIO0)
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  R1: resistor h26 h29 330
  D1: led f29(A) f30(K) red cap=above i=3.9mA vf=2.0V
  LOG:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, GND]
wires:
  - MCU.GND38 -- -t7 black
  - -t3 -- -b3 black
  - i23 -- i26 yellow
  - j30 -- -b30 black
  - LOG.DIO0 -- j26 yellow
  - LOG.GND -- -b34 black
```

</details>

- `pico2 @ h5` is placed as in 0-3 and 0-4. GP14 (pin 19) is at h in column 23
- From GP14, a yellow wire i23 → i26 goes to R1 (h26–h29). The other end of R1 is the LED anode (f29); the cathode (f30) goes from j30 to the bottom − rail
- GND goes from the GND of the Pico 2 (pin 38) to the top − rail. The top and bottom − rails are joined by a black wire in column 3
- DIO0 of the AD3 goes into j26, in the same column 26 as GP14. It sees the voltage of GP14 itself, before the LED
- This wiring is the same as the left half of the breadboard of 5-3 and 5-4. 5-3 adds one more LED and a DIP switch here

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0. Start at 5 kS/s sampling and 500 ms/div. If the blinking is fast, make time/div finer |
| Logic trigger | Rising edge of DIO0 |
| Cursors | Put X1 and X2 in the middle of two neighboring H levels. ΔX is the blink period, 1/ΔX is f<sub>led</sub> |

5 kS/s is 5000 times the 1 Hz of the provisional value, so even if the blinking is as fast as 1 kHz, the sampling is more than 4 times the blink rate.
A 5 s window is 25 000 samples, within the 32 768 samples per channel of the AD3.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/02-counter-led.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 At 10 µs per clock GP14 blinks at 1 Hz
device: ad3
time: 500ms/div
sample: 5kHz
signals:
  GP14: dio0 pattern 0101010101 bit 500ms
cursors: [750ms, 1750ms]
trigger: GP14 rising at 500ms
```

</details>

Fig. 3 is the screen expected when one pass of the main loop takes exactly 10 µs, and **it is not a measured screen**.
On hardware the period shifts from 1 s. The amount of that shift is what this exercise wants to see.

## Values to check

Calculated values, and columns to fill in after measuring.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| LED | blinks | `blink.v` runs on the Pico 2 and is output on GP14 |
| LED current | about 3.9 mA (calculated value) | within the rough guide for the current of one GPIO |
| 1/ΔX on Logic (f<sub>led</sub>) | measure and write it in (not necessarily 1 Hz) | the provisional `CLK_HZ` does not give 1 Hz |
| f<sub>clk</sub> = 100 000 × f<sub>led</sub> | calculate from the measured f<sub>led</sub> and write it in | how many µs one clock of `blink.v` takes on the Pico 2 (1 / f<sub>clk</sub>) |

Rewriting `CLK_HZ` to the measured f<sub>clk</sub> brings the blinking close to 1 Hz. But changing the circuit or the program also changes the time for one pass.
A proper way to measure the clock is in 5-5, how it changes with the size of the circuit in 5-6, and how to fix it to a constant interval in 5-7.

## Verification by simulation (including items out of scope)

The checks run on a PC used the local Verilator 5.042. The size of the `.uf2` was rebuilt with the Docker of the text. The main loop has the same form as `main.cpp` of the text (5-1),
with the calls to `gpio_put` replaced by a stand-in that counts them, and was run on a PC (sim/02-counter-led-pc.cpp; the stand-in `pico/stdlib.h` is in sim/pcstub/).
`blink.v` is the one of 2-7. The build assumptions are the same as 5-1.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| LED inversion (`CLK_HZ` = 100 000) | every 50 000 passes, one period is 100 000 passes (4 lines) | `LED=1 at loop 50000`, `0 at 100000`, `1 at 150000`, `0 at 200000` (each 50 000 passes later) | Agrees |
| Blinking with a 10 µs pass of the main loop | 100 kHz → 1 Hz | 1 / (100 000 × 10 µs) = 1 Hz (calculated) | Agrees as a calculated value |
| With 5 µs / 20 µs | 2 Hz / 0.5 Hz | 200 kHz ÷ 100 000 = 2 Hz, 50 kHz ÷ 100 000 = 0.5 Hz (calculated) | Agrees as a calculated value |
| LED current | about 3.9 mA | (3.3 − 2.0) ÷ 330 = 3.9 mA (calculated) | Agrees as a calculated value |
| Size of the `.uf2` | 92 160 bytes (same as 5-1) | 92 160 bytes (same as 5-1) | Agrees |

### Verification with the emulator (picoemu)

The `.uf2` was loaded into the RP2350 emulator [picoemu](https://github.com/danish9661/pico-emulator) (`danish9661/pico-emulator`, MIT, commit `b83786f`) and run on the Cortex-M33.
The exercises from 5-3 on were also checked the same way for the values set by logic (the subsection of the same name in each exercise). picoemu is a functional model, so **real-time quantities such as period, jitter and frequency are out of scope**.
As it was, the `.uf2` of 5-1 did not run, so sim/picoemu-m33.patch, which fixes the four points below in picoemu, was applied. The fixes are on the picoemu side, not in the program of the text. Separately, the `.uf2` of 5-6 stopped at startup, which revealed a mistake in `pico_tls.cpp` of 5-1, and it was fixed (5-23).

| # | Behavior of picoemu as it was | Fix |
| --- | --- | --- |
| 1 | It misreads `stlex` of `ldaex`/`stlex` (the SDK's exclusive access), the success flag never returns, and it retries forever where the startup check fails | Fix how `stlex` is read |
| 2 | After every instruction it restores the 64-bit VFP registers (`d0` on) to their previous values. The marker of Verilator's `VerilatedContext` (a 64-bit constant written with `vldr`/`vstr`) is lost, and the startup check stops | Do not restore (single-core behavior only) |
| 3 | It discards the `mcr`/`mrc` of the GPIO coprocessor (`gpio_put_masked`, `gpio_xor_mask`, `gpio_get_all` and others) as no-ops. The LEDs and AUX of 5-5 on do not work | Pass the reads and writes to the pins |
| 4 | `-gpio-trace` does not record writes through the GPIO coprocessor, and the time is always `#0` | Record them and add the emulator time (µs) |

Environment variables were also added that print PWM register writes (`PICOEMU_PWM_LOG=1`) and the number of `gpio_put` calls (`PICOEMU_PUT_LOG=<pin>`) to standard error.

```bash
# bash on WSL2
git clone https://github.com/danish9661/pico-emulator && cd pico-emulator
git checkout b83786f && git apply <this folder>/sim/picoemu-m33.patch && ./build.sh
./picoemu blink_pico.uf2 -arch m33 -clock 150 -gpio-trace blink.vcd -max-steps 30000000
python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 5-2
```

The VCD of `-gpio-trace` writes the changes of GP0–GP29 with the time (µs). Inputs are given with `-script` (in the form `5ms: gpio17 0`, in ms steps).

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| Does the `.uf2` run | (built only, in 5-1) | with the four fixes the main loop runs and GP14 changes | Runs |
| LED inversion (`CLK_HZ` = 100 000) | every 50 000 passes | GP14 is 1, 0, 1, 0 at passes 50 000, 100 000, 150 000, 200 000 of `gpio_put` (the startup `gpio_init` writes once, so the call number is +1) | Agrees |
| One pass of the main loop | not known before writing the code | about 228 instructions (11 363 819 instructions to the first inversion) | For reference |
| Blink period | measure and write it in | 305 ms (3.3 Hz) at 150 MHz. A value from picoemu's per-instruction cycle model | Out of scope (real time) |

What could not be checked:

- The LED blinking after writing to the Pico 2, and measuring the period with the AD3 (hardware). The measurement columns of "Values to check" stay empty

## Sources

Original work. `blink.v` is from 2-7. The way to build with the Pico SDK is 5-1, and
[tommie-jp/Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi), which 5-1 follows.
The Pico 2 pin numbers are from the Raspberry Pi Pico 2 pinout ([Pico-2-Pinout.pdf](https://datasheets.raspberrypi.com/pico/Pico-2-Pinout.pdf)).
How to use the Logic of the AD3 is in 0-4.
