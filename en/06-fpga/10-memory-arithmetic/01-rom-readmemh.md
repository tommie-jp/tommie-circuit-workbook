---
book: fpga
chapter: 10
id: 10-1
title: ROM — an array and $readmemh
tier: 50
source: 自作 (ROM の中身は Soft-FPGA-TD4 の TD4.v から)
board: —
device: SIM
ja: 87c24c228c7ee9f45864fc522d326d0bfca77f68
---

# 10-1 ROM — an array and $readmemh

A CPU runs by reading its program one word at a time from ROM (read-only memory).
The ROM of the 4-bit CPU TD4 (5-8, Chapter 11) is a small one: 16 words of 8 bits.
Put in an address (4 bits) and the word at that address (8 bits) comes out.

In this exercise the ROM is written as a Verilog **array**, and its contents are read from a separate file with `$readmemh`.
Changing the program then does not mean rewriting the Verilog.

This exercise runs only in Verilator on a PC. Nothing is built, so it has no wiring diagram and no Analog Discovery 3.

## Overview

- `reg [7:0] mem [0:15];` is "an array of 16 words of 8 bits". The `[7:0]` before the name is the width of one word; the `[0:15]` after it is the address range
- `$readmemh("prog.hex", mem);` reads a text file written in hexadecimal, one word per line, into the array from address 0 upward.
  Anything after `//` is skipped as a comment. The `h` means hexadecimal; for binary use `$readmemb`
- `$readmemh` goes inside an `initial` block. In simulation it is read once, before the run starts.
  When the design is put on an FPGA, the synthesis tool reads this file and builds the contents into the circuit
- Reading is the single line `assign data = mem[addr];`. There is no clock: change the address and the word changes at once.
  The TD4 ROM has this form. The form that reads on a clock edge is in 10-2 (RAM)

The `TD4.v` of Soft-FPGA-TD4 writes the 16 ROM words inside the Verilog, one line each, as `rom[4'b0000] = 8'b1011_0011;`.
This exercise moves the same 16 words into a file.

## Block diagram

Fig. 1 shows the ROM and its contents file. An address goes in and a word comes out. The file is read once, before the run starts.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/01-rom-readmemh.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Address addr[3:0]\n(the program counter in TD4)" as ADDR #E8F0FE
rectangle "ROM\nmem[0:15]\n8 bits × 16 words" as ROM #E6F4EA
rectangle "Word data[7:0]\n(an instruction in TD4)" as DATA #F3E5F5
file "prog.hex\nhex, one word per line" as HEX #FFF8E1

ADDR --> ROM
ROM --> DATA
HEX ..> ROM : $readmemh\n(once, before the run)
@enduml
```

</details>

## Verilog

```verilog
// rom16x8.v  ROM of 16 words x 8 bits. The contents are read from a file
module rom16x8 #(
    parameter INIT = "prog.hex"     // contents file (hex, one word per line)
) (
    input  wire [3:0] addr,
    output wire [7:0] data
);
    reg [7:0] mem [0:15];           // array of 16 words of 8 bits

    initial $readmemh(INIT, mem);   // fill the contents from the file before the run

    assign data = mem[addr];        // put in an address and the word comes out at once
endmodule
```

- The file name is a `parameter`. Writing `#(.INIT("other.hex"))` on the calling side puts another program into the same ROM

The contents file follows. It is the 16 words written in `TD4.v` of Soft-FPGA-TD4, converted to hexadecimal as they are.
It is a program that moves the LEDs back and forth; how to read the instructions is in Chapter 11.

```text
// prog.hex  TD4 program that moves the LEDs back and forth (one word per line, from address 0)
b3  // 0: OUT 0011
b6  // 1: OUT 0110
bc  // 2: OUT 1100
b8  // 3: OUT 1000
b8  // 4: OUT 1000
bc  // 5: OUT 1100
b6  // 6: OUT 0110
b3  // 7: OUT 0011
b1  // 8: OUT 0001
f0  // 9: JMP 0000
00  // a: (unused)
00  // b
00  // c
00  // d
00  // e
00  // f
```

## Testbench

The testbench steps the address from 0 to 15, one step per 1 µs, and compares each word with the expected value. The expected values are copied from `TD4.v`.
It checks that the contents read from the file are the same as the contents written directly in Verilog.

```verilog
// tb_rom.v  step the address from 0 to 15 and compare each word with the expected value
module tb_rom;
    reg  [3:0] addr;
    wire [7:0] data;
    reg  [7:0] expected [0:15];
    integer i;
    integer ng;

    rom16x8 #(.INIT("prog.hex")) u (.addr(addr), .data(data));

    initial begin
        // expected values: the ROM contents written in TD4.v of Soft-FPGA-TD4
        expected[0] = 8'hb3; expected[1] = 8'hb6; expected[2]  = 8'hbc; expected[3]  = 8'hb8;
        expected[4] = 8'hb8; expected[5] = 8'hbc; expected[6]  = 8'hb6; expected[7]  = 8'hb3;
        expected[8] = 8'hb1; expected[9] = 8'hf0; expected[10] = 8'h00; expected[11] = 8'h00;
        expected[12] = 8'h00; expected[13] = 8'h00; expected[14] = 8'h00; expected[15] = 8'h00;

        $dumpfile("rom.vcd");
        $dumpvars(0, tb_rom);
        ng = 0;
        for (i = 0; i < 16; i = i + 1) begin
            addr = i[3:0];
            #1;                                   // step the address every 1 us
            $display("address %h: %h (%b)", addr, data, data);
            if (data !== expected[i]) ng = ng + 1;
        end
        if (ng == 0) $display("PASS: all 16 words match the expected values");
        else         $display("FAIL: %0d words differ", ng);
        $finish;
    end
endmodule
```

## Run it

Put `prog.hex` in the directory you run from (one level above `obj_dir`).

```bash
# bash on WSL2
verilator --lint-only -Wall rom16x8.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_rom rom16x8.v tb_rom.v
./obj_dir/Vtb_rom
```

The lint in the first line passed the ROM (`rom16x8.v`) with 0 warnings. Verilator 5.042 was used.
The run printed the following.

```text
address 0: b3 (10110011)
address 1: b6 (10110110)
address 2: bc (10111100)
address 3: b8 (10111000)
address 4: b8 (10111000)
address 5: bc (10111100)
address 6: b6 (10110110)
address 7: b3 (10110011)
address 8: b1 (10110001)
address 9: f0 (11110000)
address a: 00 (00000000)
address b: 00 (00000000)
address c: 00 (00000000)
address d: 00 (00000000)
address e: 00 (00000000)
address f: 00 (00000000)
PASS: all 16 words match the expected values
```

### Trying other files

With the same executable (`./obj_dir/Vtb_rom`), only `prog.hex` was changed, three ways.

| `prog.hex` | What the screen showed | Result |
| --- | --- | --- |
| `b3` at addresses 0 and 7 changed to `a5` | addresses 0 and 7 are `a5` | `FAIL: 2 words differ`. The contents changed without rebuilding |
| ends after 10 lines, at address 9 (`f0`) | addresses a–f are `00` | `PASS`. Nothing is said about the missing lines |
| no file | `%Warning: prog.hex:0: $readmem file not found`, then all `00` | `FAIL: 10 words differ`. The simulation does not stop |

- Verilator reads `$readmemh` at run time. To change only the contents, you do not need to rebuild with Verilator
- Words that were not read became 0. In TD4, 0 is read as the instruction `ADD A,0`
  (TD4.v decodes the upper 4 bits `0000` as the instruction that adds an immediate value to A).
  A short file is easy to miss, so the testbench compares every address with its expected value
- With no file, there is only one warning line and the simulation ran to the end. Do not miss the warning

## Simulated waveforms

The values of the run above are drawn in the same form as a logic analyzer screen. This is not a waveform measured on hardware.
A3–A0 are the bits of `addr` and D7–D0 the bits of `data`; read the bus values in hexadecimal.
The window is the first 10 µs, covering addresses 0–9, where the program is. Addresses 3 and 4 hold the same `b8`, so the DATA box runs on as one.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/01-rom-readmemh.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 ADDR steps every 1 us, prog.hex words on DATA
device: generic
time: 1us/div
signals:
  A3: pattern 0000000011111111 bit 1us
  A2: pattern 0000111100001111 bit 1us
  A1: pattern 0011001100110011 bit 1us
  A0: pattern 0101010101010101 bit 1us
  D7: pattern 1111111111000000 bit 1us
  D6: pattern 0000000001000000 bit 1us
  D5: pattern 1111111111000000 bit 1us
  D4: pattern 1111111111000000 bit 1us
  D3: pattern 0011110000000000 bit 1us
  D2: pattern 0110011000000000 bit 1us
  D1: pattern 1100001100000000 bit 1us
  D0: pattern 1000000110000000 bit 1us
buses:
  ADDR: A3..A0 hex
  DATA: D7..D0 hex
cursors: [0.5us, 9.5us]
```

</details>

## Values to check (values obtained by running the simulation)

| Address | Word (hex) | Word (binary) | TD4 instruction |
| --- | --- | --- | --- |
| 0 | b3 | 1011 0011 | OUT 0011 |
| 1 | b6 | 1011 0110 | OUT 0110 |
| 2 | bc | 1011 1100 | OUT 1100 |
| 3 | b8 | 1011 1000 | OUT 1000 |
| 4 | b8 | 1011 1000 | OUT 1000 |
| 5 | bc | 1011 1100 | OUT 1100 |
| 6 | b6 | 1011 0110 | OUT 0110 |
| 7 | b3 | 1011 0011 | OUT 0011 |
| 8 | b1 | 1011 0001 | OUT 0001 |
| 9 | f0 | 1111 0000 | JMP 0000 |
| a–f | 00 | 0000 0000 | (unused) |

- In Fig. 2, cursor X1 = 0.5 µs reads ADDR = 0x0, DATA = 0xB3, and X2 = 9.5 µs reads ADDR = 0x9, DATA = 0xF0
- DATA changes at the same moment ADDR changes. It does not wait for a clock
- D7, D5 and D4 stay 1 through addresses 0–9, and D6 is 1 only at address 9 (JMP). This is because the upper 4 bits are the kind of instruction (`1011` = OUT, `1111` = JMP)

### What synthesis makes of it

What does this ROM become on an FPGA? It was synthesized only (no further steps) with the synthesis tool Yosys 0.33 for the Tang Nano 9K family (Gowin).

```bash
# bash on WSL2
yosys -p "read_verilog rom16x8.v; synth_gowin -top rom16x8; stat"
```

The cell count report was as follows (excerpt).

```text
   Number of memories:               0
   Number of cells:                 18
     IBUF                            4
     LUT3                            4
     LUT4                            2
     OBUF                            8
```

- There are 0 memories: the ROM became 6 LUTs (cells that look logic up in a table). IBUF and OBUF are the pin input and output cells
- For a small ROM with fixed contents, the synthesis tool reads `prog.hex` and turns it into logic equations.
  Three of the 8 bits (D7, D5, D4) have the same equation, and the rest also fit in a few LUTs
- When the contents change, start again from synthesis. It is not read at run time as in simulation
- Place-and-route and a check on a real Tang Nano 9K were not done (not run)

## Verification by simulation

`rom16x8.v`, `tb_rom.v` and `prog.hex` were taken from the text and run again with Verilator 5.042 and Yosys 0.33.
They are kept as sim/01-rom-readmemh.v (circuit), sim/01-rom-readmemh-tb.v (testbench) and sim/01-rom-readmemh.hex (contents of `prog.hex`).
The testbench reads `prog.hex`, so put the file under that name in the directory you run from.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| words at addresses 0–9 | b3 b6 bc b8 b8 bc b6 b3 b1 f0 | same | Agrees |
| words at addresses a–f | 00 | 00 | Agrees |
| check result | PASS: all 16 words match the expected values | same | Agrees |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| changed to `a5` | FAIL: 2 words differ | FAIL: 2 words differ | Agrees |
| file that ends after 10 lines | PASS (a–f are 00) | PASS | Agrees |
| no file | one warning line, then FAIL: 10 words differ | same | Agrees |
| synthesis (`synth_gowin`) | 0 memories, 4 LUT3, 2 LUT4, 4 IBUF, 8 OBUF | same (18 cells) | Agrees |
| Fig. 2 (D6 is 1 only at address 9, D3 is 1 at addresses 3–6) | as in the text | same when read again from the word at each address | Agrees |

| Synthesis (Yosys 0.70+16) | same | 0 memories, 4 LUT3, 2 LUT4, 4 IBUF, 8 OBUF (18 cells) | Agrees |
| Place-and-route (nextpnr-himbaechel 0.11.1-63, provisional pin numbers) | (not in the text) | 6 LUT4 (the 4 LUT3 and the 2 LUT4), 0 block RAM, ALU and DFF, `No Fmax available` (no sequential logic) | Supplement |

Run again with Yosys 0.70+16 and nextpnr 0.11.1-63. The pins were assigned provisionally for this check (the text has no constraints file). There is no hardware, so numbers that would come from it are not verified.

## Sources

Original work. The 16 ROM words are copied from `verilator-TD4/TD4.v` of [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)
(MIT License. This TD4.v is the TD4.v of [asfdrwe/simpleTD4](https://github.com/asfdrwe/simpleTD4) adapted for Verilator).
How to write `$readmemh` follows the system tasks of IEEE 1364-2005 (Verilog) (Section 17, loading memory from a file).
The Verilator manual is at [https://verilator.org/guide/latest/](https://verilator.org/guide/latest/).
