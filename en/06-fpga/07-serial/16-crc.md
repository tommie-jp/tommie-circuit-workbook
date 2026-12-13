---
book: fpga
chapter: 7
id: 7-16
title: Computing a CRC in a Circuit
tier: 200
source: 自作
board: —
device: SIM
ja: cfac0ab4a9b0ce97c0b0c340dd5f0c86414f39f0
---

# 7-16 Computing a CRC in a Circuit

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation checked the check value and
> tried errors of 1 to 3 bits at every position. The "Values to check" are simulation values.

When noise gets onto a communication line, bits of the received character flip. The receiver of 7-2 notices an error if the stop bit is 0, but it does not notice a flip inside the 8 data bits.
A **CRC** (cyclic redundancy check) is a method that computes a short check value from the sequence of characters sent, appends it, and lets the receiver compute it again and compare.
Many communications use it: SMBus (a relative of I2C), SD cards, Ethernet, USB and others.

The computation is "the remainder of dividing the character sequence, seen as a binary polynomial, by a chosen polynomial (the generator polynomial)"; although it is a division, **subtraction is XOR**.
So the circuit is made of only a shift register (2-6) and XORs. This exercise writes the 8-bit CRC-8 in 2 ways: a circuit that computes one bit at a time and a circuit that computes one byte at a time.

This exercise goes as far as checking the Verilog on a PC, and is not built (`device: SIM`). It has no wiring diagram or Analog Discovery 3.

## The CRC-8 of this exercise

| Decision | Value |
| --- | --- |
| generator polynomial | x<sup>8</sup> + x<sup>2</sup> + x + 1 (the lower 8 bits without x<sup>8</sup>, 0x07 in hex) |
| initial value | 0x00 |
| input order | each byte from the most significant bit |
| final inversion | none |
| check value | the CRC of "123456789" (9 bytes) is 0xF4 |

This set is called CRC-8/SMBUS and is the same as the SMBus PEC (packet error check).

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/16-crc.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Bit-serial CRC-8 circuit, 8 FFs and 3 XORs
parts:
  DIN: port 1,5
  CLK: port 1,8
  X0: xor 4,4.8
  U0:
    type: ic3
    at: 8,5
    label: Q0
    pins: [D, CLK, Q]
  U1:
    type: ic3
    at: 14,5
    label: Q1
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 20,5
    label: Q2
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 25,5
    label: Q3
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 30,5
    label: Q4
    pins: [D, CLK, Q]
  U5:
    type: ic3
    at: 35,5
    label: Q5
    pins: [D, CLK, Q]
  U6:
    type: ic3
    at: 40,5
    label: Q6
    pins: [D, CLK, Q]
  U7:
    type: ic3
    at: 45,5
    label: Q7
    pins: [D, CLK, Q]
  X1: xor 11.4,4.8
  X2: xor 17.4,4.8
  CRC7: port 49,5
wires:
  - 1,5 -| X0.b
  - X0.out -| 6,5
  - 6,5 -- U0.D
  - U0.Q -| X1.b
  - X1.out -| U1.D
  - U1.Q -| X2.b
  - X2.out -| U2.D
  - U2.Q -- U3.D
  - U3.Q -- U4.D
  - U4.Q -- U5.D
  - U5.Q -- U6.D
  - U6.Q -- U7.D
  - U7.Q -- 48,5
  - 48,5 -- 49,5
  - 48,5 -- 48,1.5 -- 2.5,1.5 -- 2.5,4.6
  - 2.5,4.6 -| X0.a
  - 6,5 -- 6,3 -- 10.3,3
  - 10.3,3 |- X1.a
  - 10.3,3 -- 16.3,3
  - 16.3,3 |- X2.a
  - 1,8 -- 45,8
  - 8,8 -- U0.CLK
  - 14,8 -- U1.CLK
  - 20,8 -- U2.CLK
  - 25,8 -- U3.CLK
  - 30,8 -- U4.CLK
  - 35,8 -- U5.CLK
  - 40,8 -- U6.CLK
  - 45,8 -- U7.CLK
style:
  pitch: 1.2
```

</details>

- A shift register of 8 D-FFs (Q0–Q7) in a row. Each clock shifts one place to the right (to the higher position)
- The XOR of the incoming bit DIN and Q7, which falls off the top, is **fb** (feedback, the output of X0). fb goes into Q0 and is also XORed at the inputs of Q1 and Q2.
  The places where XORs sit correspond to the x<sup>0</sup>, x<sup>1</sup> and x<sup>2</sup> terms of the generator polynomial
- The figure leaves out the reset (`clr`, all 8 to 0) and the load enable (`en`). The CRC is all 8 bits Q7–Q0; only Q7 (CRC7) is drawn as a terminal

## Verilog

### One bit at a time

```verilog
module crc8_serial (
    input            clk,
    input            clr,        // when 1, sets crc to 0
    input            en,         // when 1, takes in one bit of din
    input            din,
    output reg [7:0] crc
);
    wire fb = din ^ crc[7];                          // the incoming bit and the bit falling off
    always @(posedge clk)
        if (clr)     crc <= 8'h00;
        else if (en) crc <= {crc[6:1], crc[0] ^ fb, fb} ^ {5'b0, fb, 2'b0};
endmodule
```

`{crc[6:1], crc[0] ^ fb, fb}` puts fb into Q0, Q0 ^ fb into Q1, and the stage below into each of Q2–Q7, and the following `^ {5'b0, fb, 2'b0}` also XORs fb into Q2. The same as Fig. 1.

### One byte at a time

The 1-bit equation becomes the function `step`, which is called 8 times in a row. `for` is a way of writing 8 copies of the circuit side by side, so it advances one byte per clock (the combinational logic becomes 8 stages deep).

```verilog
    function [7:0] step(input [7:0] c, input b);
        reg f;
        begin
            f    = b ^ c[7];
            step = {c[6:0], 1'b0} ^ (f ? 8'h07 : 8'h00);
        end
    endfunction
    function [7:0] next(input [7:0] c, input [7:0] x);
        integer k;
        begin
            next = c;
            for (k = 7; k >= 0; k = k - 1) next = step(next, x[k]);   // from the MSB
        end
    endfunction
```

`step` is "shift left, and if a bit falls off, XOR 0x07", a different way of writing the same thing as the 1-bit equation.
The whole is `sim/16-crc8.v`. The Verilator lint gives 0 warnings with `-Wall -Wno-DECLFILENAME -Wno-MULTITOP` (because 2 modules are in one file).

## Testbench

`sim/16-crc8-tb.v` checks 3 things.

1. Put "123456789" through one bit at a time (72 clocks) and one byte at a time (9 clocks), and check that both give 0xF4
2. Put the 10 bytes with the CRC appended through again, and check that the CRC becomes 0 (with this the receiver can decide there is no error)
3. Of the 10 bytes = 80 bits, flip 1 bit (80 cases), 2 bits (3,160 cases) and 3 bits (82,160 cases) in every combination, and count the combinations where the CRC stays 0 (= the error is missed)

## Run it

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_crc8 16-crc8-tb.v 16-crc8.v
./obj_dir/Vtb_crc8 | grep -v edge
```

```text
"123456789": bit-serial 0xf4 (72 clocks), byte-wise 0xf4 (9 clocks)
CRC of the 10 bytes with CRC appended: 0x00
flips in 80 bits: 1 bit, missed 0 of 80; 2 bits, 0 of 3160; 3 bits, 0 of 82160
```

(Run with Verilator 5.042. The `edge` lines are the values at each clock of the first byte, the source of Fig. 2.)

- Both circuits gave the check value 0xF4. Writing the same equation in Python and computing it also gave 0xF4
- Appending the CRC makes the remainder 0. The receiver only needs to see "is it 0 after putting everything through"
- No flip of 1 to 3 bits within the 80 bits is missed. x<sup>8</sup> + x<sup>2</sup> + x + 1 is 0 at x = 1 (it is divisible by x + 1), so
  an odd number of flips is always found. All 2-bit flips were found at this length (80 bits). With 4 or more bits, some combinations can be missed (not counted in this exercise)

## Simulated waveforms

The value of `crc` when the first byte '1' (0x31 = 0011 0001) is fed in one bit at a time. The clock period was set to 10 µs (microseconds).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/16-crc.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 0x31 fed MSB first gives CRC 0x97 in 8 clocks
device: generic
time: 10us/div
start: 15us
signals:
  CLK: edges 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0
  DIN: edges 15us=0 43us=1 63us=0 93us=1 103us=0
  CRC: counter bits 8 on CLK rising sequence 0x00 0x00 0x07 0x09 0x12 0x24 0x48 0x97 0x29
buses:
  C: CRC7..CRC0 hex
cursors: [90us, 100us]
trigger: CLK rising at 25us
```

</details>

- DIN changes 2 µs before each rising edge and is taken in on the rising edge. On the 8 rising edges from 25 to 95 µs it is 0, 0, 1, 1, 0, 0, 0, 1 (0x31)
- On the 3rd (45 µs) a 1 goes in for the first time, and fb = 1, so the CRC is 0x07 (1 in Q0, Q1, Q2). The 4th to 7th are 0x09, 0x12, 0x24, 0x48
- On the 8th (95 µs), DIN = 1 and Q7 = 0, so fb = 1. 0x48 shifted left is 0x90, XORed with 0x07 gives 0x97
- X1 (90 µs) and X2 (100 µs) are before and after the 8th rising edge, and C changes from 0x48 to 0x97. The CRC of the single byte '1' is 0x97
- 105 µs is the first bit (0) of the next byte '2'. The 1 in Q7 of 0x97 falls off, so fb = 1, and 0x2E ^ 0x07 = 0x29

## Values to check (values obtained by running the simulation)

| What to look at | Value |
| --- | --- |
| CRC-8 of "123456789" (bit-serial, byte-wise) | 0xF4, 0xF4 |
| clocks taken | 72, 9 |
| CRC of the 10 bytes with the CRC appended | 0x00 |
| CRC of the single byte '1' (0x31) | 0x97 |
| flips missed (1, 2, 3 bits in 80 bits) | 0, 0, 0 |

## Verification by simulation

With Verilator 5.042, `sim/16-crc8.v` and `sim/16-crc8-tb.v` were run.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME -Wno-MULTITOP`) | 0 warnings | 0 | Agrees |
| check value | 0xF4 (2 ways) | same | Agrees |
| remainder with the CRC appended | 0x00 | same | Agrees |
| missed errors (1, 2, 3 bits) | 0, 0, 0 | same | Agrees |
| CRC sequence of Fig. 2 | 00 00 07 09 12 24 48 97 29 | same as the `edge` lines | Agrees |
| 0xF4 by another computation | the same equation in Python | 0xf4 | Agrees |

## Sources

Original work. The idea of the CRC, and that a generator polynomial divisible by x + 1 finds an odd number of errors, follow
[Cyclic redundancy check (Wikipedia)](https://en.wikipedia.org/wiki/Cyclic_redundancy_check).
The CRC-8/SMBUS parameters (polynomial 0x07, initial value 0, check value 0xF4) follow the
[Catalogue of parametrised CRC algorithms](https://reveng.sourceforge.io/crc-catalogue/1-15.htm).
