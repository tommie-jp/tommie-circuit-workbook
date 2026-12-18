---
book: fpga
chapter: 8
id: 8-24
title: Loading ROM contents with $readmemh — block RAM or LUTs
tier: 100
source: 自作
board: —
device: FPGA
hwtest: 2026-12-18
ja: 75e44faf67b0644a56cc876ed8cfe747daef33fd
---

# 8-24 Loading ROM contents with $readmemh — block RAM or LUTs

> [!WARNING]
> **This exercise is not built.** The numbers in the table are synthesis (yosys) results. Whether the initial contents can be read was checked by reading them inside a Tang Nano 20K
> (2026-12-18, "Values read on hardware"). Nothing was brought out to pins. The 9K was not tried. The Verilog was also run with Verilator to check it.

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

| How it is written | Result (yosys 0.70+16) |
| --- | --- |
| as is (`reg [7:0] mem [0:255];`) | LUT 33 + MUX2_LUT 26 + DFF 8 |
| with `(* rom_style = "block" *)` | SPX9 × 1 |

- yosys turns a memory without a write port (a ROM) into a LUT table. For 256 words that is about 33 LUTs
- With `(* rom_style = "block" *)` in front of the `reg`, it became one block RAM. `(* ram_style = "block" *)` gave the same result
- With the attribute, the first three words of the SPX9 initial-value parameter (`INIT_RAM_00`) were `03` `0a` `11`, the same as `rom.hex` (read from the contents of `top.json`).
  The initial contents of a block RAM are in the bitstream and are there from power-on
- Turning a small ROM into LUTs reads faster and uses no block. Making a large ROM `block` frees LUTs

## Values to check

Synthesis results, and values read inside the 20K. The tool is yosys 0.70+16. This exercise does not bring the ROM out to pins to look at it with Logic.

| Item | Value to check | Where it came from |
| --- | --- | --- |
| ROM addresses 0, 1, 2, 255 | `03` `0a` `11` `fc` | Verilator |
| 256-word × 8 ROM | 33 LUTs by default, 1 SPX9 with `rom_style = "block"` | yosys `stat` |
| Addresses 0, 1, 2, 255 right after programming | `03` `0a` `11` `fc` (both the LUT and the block RAM version) | Read inside the 20K ("Values read on hardware") |

### Values read on hardware

The `rom256` from the text (as is) and a copy with `(* rom_style = "block" *)` were put side by side in a Tang Nano 20K,
and addresses 0 to 255 were read over and over at 27 MHz (`npm run fpga:hw -- 8-24`, 2026-12-18).
`rom256.v` and `rom.hex` are unchanged from the text. The bitstream was written to SRAM (not to flash).
Inside the FPGA each value read was compared with `i × 7 + 3`, and the mismatches were counted for each ROM.

| Item | LUT version (as is) | Block RAM version (`rom_style = "block"`) |
| --- | --- | --- |
| Where it went (`stat` of that build) | LUTs | SPX9 × 1 (one block RAM in all) |
| Addresses 0, 1, 2, 255 in the first pass right after programming | `03` `0a` `11` `fc` | `03` `0a` `11` `fc` |
| Mismatches in 10 seconds of reads (1,054,688 passes, about 270 million words) | 0 | 0 |

- **The initial contents could be read from the very first pass after programming.** The same held for the LUT and the block RAM version. The initial contents are in the bitstream,
  and no step is needed to write them after the circuit starts
- The block RAM version, like the LUT version, gave its data one clock later (0 mismatches against the expectation for the same moment)
- Power-cycling and loading from flash was not tried
- In the deliberately broken circuit (address 0 of `rom.hex` changed from `03` to `04`), the first pass of both read `04` `0a` `11` `fc`,
  one mismatch appeared in every pass, and the test failed

## Verification by simulation

`rom256.v` from the text was run again with Verilator 5.042, Yosys 0.70+16. `rom.hex` was made from the lower 8 bits of `i × 7 + 3`.
The files sit next to those of 8-11: `sim/11-block-ram-rom.v` `sim/11-block-ram-rom.hex` `sim/11-block-ram-rom-tb.v`.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Lint (`rom256.v`) | 0 warnings | 0 | Agrees |
| ROM addresses 0, 1, 2, 255 | 03, 0a, 11, fc | same | Agrees |
| ROM synthesis (as is) | LUT 33 + MUX2_LUT 26 + DFF 8 | same | Agrees |
| ROM with `rom_style` / `ram_style = "block"` | SPX9 × 1 | same | Agrees |

## Sources

Original work.

- The `rom_style` / `ram_style` attributes: accepted by yosys `memory_libmap` (the result was checked with `stat`)
- Block RAM types (`SPX9` and others): `share/yosys/gowin/brams.txt` of the yosys in OSS CAD Suite (2026-10-14) ([original on GitHub](https://github.com/YosysHQ/yosys/blob/main/techlibs/gowin/brams.txt))
