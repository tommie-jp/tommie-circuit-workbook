---
book: fpga
chapter: 5
id: 5-26
title: Using $display, $finish and $readmemh on the Pico — build to check, and embed the ROM in initial
tier: 100
source: 自作
board: —
device: PICO
ja: 2cc1a61593ca6e9f8fcdd4c8e66c6db067db5e3e
---

# 5-26 Using $display, $finish and $readmemh on the Pico — build to check, and embed the ROM in initial

> [!WARNING]
> **This exercise has not been run on hardware.** What was checked is only the Verilator conversion and the Pico SDK build in Docker on a PC (that a `.uf2` is produced),
> and the result of reading the runtime source. Where the text says "if it ran on the Pico 2 it would do this", that is from reading the source and was not checked on hardware.

This exercise has no wiring diagram and no Analog Discovery 3 figure. It only builds on a PC, and nothing is assembled.

In 5-13, how each part of the Verilator runtime is handled on the Pico 2 was decided. In this exercise, what happens when `$display`, `$finish` and `$readmemh` are written in Verilog
is checked by actually building. So that a ROM can be held even on the Pico 2, which has no files, `$readmemh` is replaced by an `initial` statement.

## Checking by actually building

The following three Verilog files were built with the same steps as 5-1 (`verilate.sh` → Pico SDK). The main loop is the same for all: one `static` model, repeating `eval()` on the falling and rising edges.
The main loop of `p_none` has the following form, and the LED on GP14 shows the lowest bit of `count`.

```cpp
#include "pico/stdlib.h"
#include "Vp_none.h"
static Vp_none top;
int main() {
    gpio_init(14); gpio_set_dir(14, GPIO_OUT);
    top.rst = 1; top.clk = 0; top.eval(); top.clk = 1; top.eval();   // reset
    top.rst = 0;
    while (true) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
        gpio_put(14, top.count & 1);
    }
}
```

`p_disp` uses `static VerilatedContext ctx; static Vp_disp top{&ctx};` and changes the loop condition to `while (!ctx.gotFinish())` (after the loop it waits with `tight_loop_contents()`).
`p_rom` and `p_rom2`, instead of a reset, step `top.addr` through 0–15 on each pass and output the lowest bit of `data`.
None of them calls `stdio_init_all()` (so that the sizes in the table show only what the supporting work adds).

`p_none.v` (a 4-bit counter that uses no supporting work):

```verilog
module p_none (
    input        clk,
    input        rst,
    output [3:0] count
);
    reg [3:0] r;
    assign count = r;
    always @(posedge clk)
        if (rst) r <= 4'd0;
        else     r <= r + 4'd1;
endmodule
```

`p_disp.v` (uses `$display` and `$finish`):

```verilog
module p_disp (
    input        clk,
    input        rst,
    output [3:0] count
);
    reg [3:0] r;
    assign count = r;
    always @(posedge clk) begin
        if (rst) r <= 4'd0;
        else     r <= r + 4'd1;
        if (r == 4'd9) begin
            $display("count reached %0d", r);
            $finish;
        end
    end
endmodule
```

`p_rom.v` (reads the ROM with `$readmemh`):

```verilog
module p_rom (
    input        clk,
    input  [3:0] addr,
    output reg [7:0] data
);
    reg [7:0] rom [0:15];
    initial $readmemh("rom.hex", rom);
    always @(posedge clk) data <= rom[addr];
endmodule
```

All three were converted not with Verilator's `--lint-only` but with the same `-Wall --no-timing --no-trace` as `verilate.sh` of 5-1, and passed with no warnings.

| Circuit | `.uf2` | text | bss | Difference from `p_none` (text) |
| --- | --- | --- | --- | --- |
| `p_none` | 93 184 bytes | 50 184 bytes | 2 452 bytes | — |
| `p_disp` (`$display` + `$finish`) | 121 856 bytes | 64 524 bytes | 2 892 bytes | +14 340 bytes |
| `p_rom` (`$readmemh`) | 105 984 bytes | 56 568 bytes | 2 480 bytes | +6 384 bytes |

- **All three built and linked.** The lack of `fopen` and `printf` in the newlib of the Pico SDK does not stop the link
- Writing one `$display` pulls in the formatting functions (`_vl_vsformat` and others), and text grew by about 14 KB. It fits in the flash (4 MB)
- Writing `$readmemh` pulls in the file-reading machinery and adds about 6 KB. What happens when it runs is in the next subsection

### What happens when it runs (from reading the source)

- **`$display`**: `VL_PRINTF` is `printf`. If `stdio_init_all()` is called, output goes by default to UART0 (GP0 is TX, GP1 is RX) (`pico2.h` of the Pico SDK).
  If it is not called, the output goes nowhere. Output to USB is in 5-14
- **`$finish`**: `vl_finish` only prints a message and sets `gotFinish(true)`; it does not stop the program. Stopping is up to the main loop (`while (!ctx.gotFinish())`).
  The main loop of `p_disp` is written that way. If the loop keeps running without stopping, `eval()` continues after `$finish`
- **`$stop`, `$fatal` and fatal diagnostics**: `vl_fatal` prints a message and calls `std::exit(1)`. `_exit` of the Pico SDK repeats `__breakpoint()` forever.
  In other words it **hangs**. With no debugger connected, the LED looks as if it stopped
- **`$readmemh`**: `fopen("rom.hex")` fails because `_open` of the Pico SDK returns -1.
  `VlReadMem` gives the warning "`$readmem file not found`" and carries on. **The ROM stays at its initial value (0), and the circuit runs with an empty ROM**.
  The warning goes to stdio like `$display`, so without stdio output it goes unnoticed

## Replacing `$readmemh` with an `initial` statement

If the ROM contents are embedded in the Verilog at build time, no file is needed. This is the same form as `TD4.v` of the TD4 (5-8), which writes its ROM with `initial begin rom[...] = ...; end`.
Here is a small script that makes the contents of the `initial` from a hex file.

```python
#!/usr/bin/env python3
"""hex2init.py — turn a hex file for $readmemh into a sequence of Verilog initial statements.

Usage: python3 hex2init.py rom.hex rom > rom_init.vh
  One value per line of hex. Everything after '//' is a comment. '@' address directives are not supported (refused).
"""
import sys


def main(path, name):
    values = []
    with open(path) as f:
        for lineno, line in enumerate(f, 1):
            text = line.split("//")[0].strip()
            if not text:
                continue
            if text.startswith("@"):
                sys.exit(f"{path}:{lineno}: '@' address directives are not supported")
            values.extend(text.split())
    width = max(len(v) for v in values) * 4
    for i, v in enumerate(values):
        print(f"{name}[{i}] = {width}'h{v};")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("usage: hex2init.py rom.hex rom > rom_init.vh")
    main(sys.argv[1], sys.argv[2])
```

```bash
# bash on WSL2
python3 hex2init.py rom.hex rom > rom_init.vh
```

When `rom.hex` has 16 lines of values (`00` `11` … `FF`), the output is 16 lines, `rom[0] = 8'h00;` … `rom[15] = 8'hFF;`.
On the Verilog side, `` `include `` it inside the `initial`.

```verilog
module p_rom2 (
    input        clk,
    input  [3:0] addr,
    output reg [7:0] data
);
    reg [7:0] rom [0:15];

    initial begin
`include "rom_init.vh"
    end

    always @(posedge clk) data <= rom[addr];
endmodule
```

This also converted with `-Wall` and no warnings, and the Pico SDK build passed.

| Circuit | `.uf2` | text | Difference from `p_none` (text) |
| --- | --- | --- | --- |
| `p_rom2` (replaced by `initial`) | 92 672 bytes | 50 000 bytes | −184 bytes |

The text is 6 568 bytes smaller than the `$readmemh` version (`p_rom`), and no file-reading machinery is needed.
Verilator's `--public-flat-rw` would also allow writing to the internal array from C++, but it is not used here
(with the ROM contents on the Verilog side, the same `.v` can be reused in Verilator on a PC, in the browser (Chapter 4) and on a real FPGA (Chapter 8)).

## Values to check

**Not run on hardware.** The table shows values from building in Docker on a PC (Verilator 5.048, Pico SDK 2.2.0).

| What to check | What to type | What came out |
| --- | --- | --- |
| Conversion (`-Wall`) | `sh verilate.sh` (inside `sfa-dev:local`) | no warnings for `p_none`, `p_disp`, `p_rom` or `p_rom2` |
| Growth of text when `$display` + `$finish` are added | `arm-none-eabi-size` | +14 340 bytes (50 184 → 64 524) |
| Growth of text when `$readmemh` is added | the same | +6 384 bytes (50 184 → 56 568) |
| When `$readmemh` is changed to `initial` | the same | 50 000 bytes (184 bytes less than `p_none`) |

## Verification by simulation (including items out of scope)

The checks run on a PC used the local Verilator 5.042. `p_none.v`, `p_disp.v`, `p_rom.v`, `p_rom2.v` and `hex2init.py` were extracted from the text,
turned into C++ with `-Wall --no-timing --no-trace`, and run with Verilator on the PC and with the Pico SDK
(sim/13-runtime-trim-*.v, -disp-tb.cpp, -rom-tb.cpp). The main loop was written as described in the text (one static model, `eval()` on the falling and rising edges).
The `.uf2` and `arm-none-eabi-size` values were rebuilt from the `.cpp` and `.v` of the text with the Docker images of the text (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 and `arm-none-eabi-gcc` 13.2.1 in `wb-pico-sdk`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Conversion (`-Wall`) | no warnings for all 4 | no warnings | Agrees |
| `$display` and `$finish` | prints a message and sets `gotFinish`. The main loop stops it | prints `count reached 9`, and `gotFinish` = 1 at the 10th clock | Agrees |
| `$readmemh` (`rom.hex` present) | the ROM is read | the 16 values 0, 17, 34 … 255 were read | Agrees |
| `$readmemh` (`rom.hex` absent) | gives a warning and carries on, the ROM stays 0 | prints `$readmem file not found` and all 16 values are 0 | Agrees |
| `hex2init.py` | 16 lines of `rom[i] = 8'hXX;` | 16 lines (`rom[0] = 8'h00;` … `rom[15] = 8'hFF;`) | Agrees |
| `p_rom2` (replaced by `initial`) | the same contents as `p_rom` | all 16 values the same as `p_rom` | Agrees |
| `_exit` and `_open` | `_exit` is an endless loop of `__breakpoint()`, `_open` is −1 | as in `newlib_interface.c` | Agrees |
| `.uf2` (`p_none`) | 93 184 bytes, text 50 184, bss 2 452 | 93 184 bytes, text 50 184, bss 2 452 | Agrees |
| `.uf2` (`p_disp`) | 121 856 bytes, text 64 524, bss 2 892 | 121 856 bytes, text 64 524, bss 2 892 | Agrees |
| `.uf2` (`p_rom`) | 105 984 bytes, text 56 568, bss 2 480 | 105 984 bytes, text 56 568, bss 2 480 | Agrees |
| `.uf2` (`p_rom2`) | 92 672 bytes, text 50 000 | 92 672 bytes, text 50 000 | Agrees |
| text with `$display` added | +14 340 bytes | +14 340 bytes | Agrees |
| text with `$readmemh` added | +6 384 bytes | +6 384 bytes | Agrees |
| text after changing to `initial` | −184 bytes | −184 bytes | Agrees |

What could not be checked:

- Where the output of `$display` goes on the Pico 2, and the hang at `exit` (hardware). From reading the source only

## Sources

Original work. The runtime mechanisms are from the [Verilator User's Guide](https://veripool.org/guide/latest/) and `verilated.cpp` and `verilated.h` of Verilator 5.048.
`_exit`, `_open` and the default UART of the Pico SDK are from `pico_clib_interface/newlib_interface.c` and `boards/pico2.h` of Pico SDK 2.2.0.
How to fix the runtime is in 5-13.
