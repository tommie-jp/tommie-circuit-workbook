---
book: fpga
chapter: 2
id: 2-20
title: Ghosting on a 7-segment display — blanking between digits
tier: 200
source: 自作
board: BB
device: PICO
ja: 5e395b5e315cf80f82624d9fede767c32d745d6a
---

# 2-20 Ghosting on a 7-segment display — blanking between digits

> [!WARNING]
> **This exercise is not yet tested on hardware.** The Verilog passed Verilator lint and the PC simulation tests, and the Pico 2 program was checked to build as far as the `.uf2`,
> but it has not been flashed and run. The lighting of the 7-segment display, the measurement with the AD3 and how the ghosting looks have not been checked.
> The "Values to check" are design values, simulated values and calculated values, not measured values.

This exercise covers why ghosting happens in the multiplexed display of 2-15, and the remedy of blanking everything between digits (`BLANK = 1` of `dyn7seg`).

## Schematic and wiring diagram

The circuit, parts and Pico 2 pins are the same as in 2-15 (Fig. 1 of 2-15 is the schematic and Fig. 2 the wiring diagram). It is the same board as the previous exercise, so they are not repeated.
The Verilog (`BLANK` in `dyn7seg.v`), the tests, the blanking version of the program (`seg215b.cpp`, `seg215b.uf2`) and its build are also in 2-15.

## Ghosting

In a multiplexed display, **at the instant the digit switches, the pattern of the previous digit can appear faintly on the next digit** (or the pattern of the next digit on the previous one). This is called ghosting.
For example, on the `1` digit of `0215`, segments a, g, e and d of the neighboring `2` light up faintly, and the `1` looks like a `7` or a `3`.

### Why it happens

Because the digit to light (`dig`) and the pattern (`seg`) **do not change at the same instant** on the pins. While they are out of step, one is new and the other is old.

| Source of the offset | What happens | In 2-15 |
| --- | --- | --- |
| The program writes `dig` and `seg` separately | If `dig` is written first, the next digit lights with the old pattern. If something such as `eval()` is in between, the offset is that long | does not happen, because all 12 pins are written at once (expected) |
| The transistor turns off slowly | A saturated 2SC1815 stays on for a while after its base goes L (storage time). Meanwhile the previous digit lights with the new pattern | an offset on the order of µs should remain (estimate; the datasheet value has not been checked) |
| In Verilog, `seg` and `dig` are made on different clocks | If one is delayed by one clock in a register, a pattern that is a whole clock off appears (not ghosting, but a shifted display) | does not happen, because both `seg` and `dig` are made from `pos` |

The brightness of the ghost can be estimated as **offset time ÷ time one digit is lit**. In 2-15 each digit is lit for 1 ms, so an offset of 1 µs gives 0.1 % of the normal brightness, 10 µs gives 1 % and 100 µs gives 10 % (calculated values).
In a dark place it is expected to become visible above a few percent, but this has not been checked.

An example that causes it on purpose: if only `dig` is written at the rising edge of the interrupt and only `seg` at the falling edge, the offset is half a period, 500 µs.
The new digit lights with the previous digit's pattern for the first half of its 1 ms, and the ghost brightness is 50 % (calculated value) — the two numbers should look superimposed.

```cpp
// bad example (do not try): write dig and seg half a period apart
static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    top.clk = g_clk;
    top.eval();
    if (g_clk) gpio_put_masked(dig_mask, to_pins(0, top.dig));   // digit first
    else       gpio_put_masked(seg_mask, to_pins(top.seg, 0));   // pattern 500 µs later
    return true;
}
```

(`dig_mask` and `seg_mask` are the masks for the 4 and 8 pins. This example has not been built)

### Remedies

1. **Change `seg` and `dig` at the same instant**. In Verilog, make them from the same register (`pos`); in the program, write all 12 pins at once. The main version of 2-15 does this
2. **Put a time with everything off (blanking) between switches**. Turn off the previous digit, change the pattern, and then turn on the next digit. Even if the transistor turns off slowly, `seg` is all 0 during that time, so nothing lights

Remedy 2 written in Verilog is `BLANK = 1`, which blanks everything for the one clock after each lit clock. As in `dig_b` of the 2-15 tests, a lit clock and a blank clock alternate.
But on the Soft-FPGA the clock is 1 ms, so the blank time is also 1 ms, and the following price is paid instead.

| | `BLANK = 0` (main version) | `BLANK = 1` (blanking version) |
| --- | --- | --- |
| Period at which one digit lights | 4 ms (250 Hz) | 8 ms (125 Hz) |
| Duty cycle | 1/4 | 1/8 (half the brightness; lowering the resistors brings it back) |
| Time blanked | 0 | 1 ms at every switch |
| Ghosting (µs offset) | about 0.1 % remains (estimate) | none |

In the circuit of 2-15, remedy 1 brings the offset down to the order of µs, and the ghosting is expected to be about 0.1 % and invisible, so the main version of 2-15 uses `BLANK = 0`.
With a fast clock, as in the FPGA clock of 12-4, the blank time can be on the order of µs (about 1 % of the 1 ms lit time), and remedy 2 can be added with almost no loss of brightness.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | same as 2-15 (DIO0–DIO3 to `DRV1`–`DRV4`, DIO4 to `SA`, DIO5 to `SF`) |
| Blanking version (Fig. 1) | flash `seg215b.uf2`. Time base 2 ms/div (20 ms window), sample rate 100 kHz. Trigger on the rising edge of DIO0 (`DRV1`). Cursors at 8.5 ms and 16.5 ms (the middle of the second and third H of DIG1, so that they do not overlap the trigger mark at t = 0) |

To see the µs offset that causes ghosting (the storage time of the transistor), raise the sample rate to 10 MHz and read the return from L to H of the DIG1 cathode (collector). Logic cuts it at the DIO threshold, so use the oscilloscope (Scope) to see the shape of the waveform. This exercise does not go that far.

## Expected Logic screen

215 s after the reset, with the counter showing `0215`. Drawn from design values and simulated values (the tests of 2-15).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/20-seven-seg-ghost.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Blanking (BLANK = 1). 1 ms on, 1 ms off
device: ad3
time: 2ms/div
start: -2ms
sample: 100kHz
signals:
  DRV1: dio0 pattern 00100000001000000010 bit 1ms from -2ms
  DRV2: dio1 pattern 00001000000010000000 bit 1ms from -2ms
  DRV3: dio2 pattern 00000010000000100000 bit 1ms from -2ms
  DRV4: dio3 pattern 10000000100000001000 bit 1ms from -2ms
  SA: dio4 pattern 10101000101010001010 bit 1ms from -2ms
  SF: dio5 pattern 10100000101000001010 bit 1ms from -2ms
cursors: [8.5ms, 16.5ms]
trigger: DRV1 rising at 0s
```

</details>

- In the 1 ms between digits, `DRV` and `SA` `SF` are all L. The pattern changes during this time
- Each digit lights once every 8 ms. The cursor spacing of 8 ms is the period of one digit, and 1/ΔX (delta X) = 125 Hz. The lit time is still 1 ms, so the duty cycle is 1/8

## Values to check

Design values, simulated values and calculated values. Not measured on hardware.

| Item | Value | Where it came from |
| --- | --- | --- |
| Period of the blanking version | 8 ms (125 Hz), duty cycle 1/8 | the `on` line of the 2-15 tests, the cursors of Fig. 1 |
| Digit sequence of the blanking version | a lit clock and an all-off clock alternate (8 clocks per cycle) | the `dig_b` line of the 2-15 tests |
| Ghost brightness (with a 1 µs offset) | 0.1 % (calculated value) | offset ÷ 1 ms lit time |

What has not been checked: whether the ghosting is visible, and the storage time of the transistor.

## Verification by simulation

The tools and files are the same as in 2-15 (Verilator 5.042; `sim/15-dynamic-7seg.v`, `sim/15-dynamic-7seg-tb.v`, `sim/15-dynamic-7seg-fig-tb.v`).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`BLANK = 1`) | 0 warnings | 0 warnings | Agrees |
| `dig_b` of the blanking version | 1000 0000 0100 0000 ... | Same | Agrees |
| Number of lit clocks (blanking version) | 500 | Same | Agrees |
| The 6 lines of Fig. 1 | a and f of 0215 | Match | Agrees |

The bad-example program has not been built. Out of reach here: lighting on the Pico 2 and how the ghosting looks (they need hardware).

## Sources

Original work.

- Circuit, Verilog and program: 2-15 ([06-fpga/02-sequential/15-dynamic-7seg.md](15-dynamic-7seg.md))
- Absolute maximum ratings and hFE of the 2SC1815: Toshiba datasheet

See also: [Seven-segment display (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/7セグメントディスプレイ)
