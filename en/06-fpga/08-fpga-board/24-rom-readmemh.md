---
book: fpga
chapter: 8
id: 8-24
title: Loading ROM contents with $readmemh — block RAM or LUTs
tier: 100
source: 自作
board: —
device: FPGA
ja: 326da20618958d86026e95e2cc2b7320486efad3
---

# 8-24 Loading ROM contents with $readmemh — block RAM or LUTs

> [!WARNING]
> **This exercise needs no hardware.** Every number is a synthesis (yosys) result. Nothing was programmed or measured.
> The Verilog was run with Verilator to check it.

8-11 read, in the synthesis report, how to write a RAM that goes into block RAM. This exercise loads initial contents into a ROM, which has no write port,
and reads whether it goes into block RAM or becomes LUTs.

**This exercise is not built.** There is no wiring diagram, no Analog Discovery 3 and no `logic` figure.
It is about where memory is placed, and it builds no circuit that uses pins.

## Loading the initial contents — `$readmemh`

The ROM contents are read from a hexadecimal file with `$readmemh` (10-1). Here a 256-word × 8 ROM is made from a file whose contents are the lower 8 bits of `i × 7 + 3` (`rom.hex`:
03, 0a, 11, 18 … from address 0).

```verilog
// 256-word x 8-bit ROM. Its contents are read from rom.hex
module rom256 (
    input            clk,
    input      [7:0] addr,
    output reg [7:0] dout
);
    reg [7:0] mem [0:255];

    initial $readmemh("rom.hex", mem);

    always @(posedge clk) dout <= mem[addr];
endmodule
```

Lint gives 0 warnings. Reading addresses 0, 1, 2 and 255 gave `03` `0a` `11` `fc` (the lower 8 bits of 255 × 7 + 3 = 1788 are 0xfc).

The synthesis result was **LUTs, not block RAM**.

| How it is written | yosys 0.33 | yosys 0.69 |
| --- | --- | --- |
| as is (`reg [7:0] mem [0:255];`) | LUT 33 + MUX2_LUT 26 + DFF 8 | LUT 33 + MUX2_LUT 26 + DFF 8 |
| with `(* rom_style = "block" *)` | SPX9 × 1 | SPX9 × 1 |

- yosys turns a memory without a write port (a ROM) into a LUT table. For 256 words that is about 33 LUTs
- With `(* rom_style = "block" *)` in front of the `reg`, it became one block RAM. `(* ram_style = "block" *)` gave the same result (checked with yosys 0.33)
- With the attribute, the first three words of the SPX9 initial-value parameter (`INIT_RAM_00`) were `03` `0a` `11`, the same as `rom.hex` (read from the contents of `top.json`).
  The initial contents of a block RAM are in the bitstream and are there from power-on
- Turning a small ROM into LUTs reads faster and uses no block. Making a large ROM `block` frees LUTs

## Values to check

All are synthesis results, not values measured on hardware. The tools are yosys 0.33 and 0.69+274.

| Item | Value to check | Where it came from |
| --- | --- | --- |
| ROM addresses 0, 1, 2, 255 | `03` `0a` `11` `fc` | Verilator |
| 256-word × 8 ROM | 33 LUTs by default, 1 SPX9 with `rom_style = "block"` | yosys `stat` |

This exercise does not look at the ROM contents on hardware with Logic.

## Verification by simulation

`rom256.v` from the text was run again with Verilator 5.042, Yosys 0.33 and Yosys 0.70+16. `rom.hex` was made from the lower 8 bits of `i × 7 + 3`.
The files sit next to those of 8-11: `sim/11-block-ram-rom.v` `sim/11-block-ram-rom.hex` `sim/11-block-ram-rom-tb.v`.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Lint (`rom256.v`) | 0 warnings | 0 | Agrees |
| ROM addresses 0, 1, 2, 255 | 03, 0a, 11, fc | same | Agrees |
| ROM synthesis (as is) | LUT 33 + MUX2_LUT 26 + DFF 8 | same | Agrees |
| ROM with `rom_style` / `ram_style = "block"` | SPX9 × 1 | same | Agrees |
| ROM as is (0.70+16) | LUT 33 + MUX2_LUT 26 + DFF 8 | same | Agrees |

## Sources

Original work.

- The `rom_style` / `ram_style` attributes: accepted by yosys `memory_libmap` (the result was checked with `stat`)
- Block RAM types (`SPX9` and others): `share/yosys/gowin/brams.txt` of the yosys in OSS CAD Suite (2026-10-10) ([original on GitHub](https://github.com/YosysHQ/yosys/blob/main/techlibs/gowin/brams.txt))
