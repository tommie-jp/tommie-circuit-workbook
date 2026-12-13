---
book: fpga
chapter: 2
id: 2-14
title: A Gray code counter
tier: 200
source: 自作
board: —
device: SIM
ja: 83a7fdd402b3d00460062c8ec10daa969b8c8320
---

# 2-14 A Gray code counter

The binary counter of 2-4 changes four bits at once going from 7 (0111) to 8 (1000).
"At once" holds only inside the model: in real flip-flops and wiring, each bit has a different delay. So when another circuit reads the value at the moment it changes,
it can see a mix of old and new bits (for example 1111 or 0000).

**Gray code** is an ordering in which neighboring numbers differ in only one bit. A counter that counts in Gray code,
when read at the moment it changes, shows only the old value or the new value. It has two uses.

- Passing a count to a circuit running on another clock. The read and write positions of an asynchronous FIFO are this, used in 9-8
- Encoding the states of a state machine so that only one bit changes (6-5)

Binary to Gray is an **XOR with the next higher bit**. The top bit stays as it is; the others are `G[i] = B[i] ^ B[i+1]`.
Written all at once, `g = b ^ (b >> 1)`. Going back from Gray to binary, accumulate XORs from the top bit down (`B[i] = B[i+1] ^ G[i]`).

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/circuit/14-gray-counter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Binary to Gray. G3 is B3, others XOR two neighbors
parts:
  B3: port 2,2
  B2: port 2,6
  B1: port 2,10
  B0: port 2,14
  X1: xor 12,4
  X2: xor 12,8
  X3: xor 12,12
  G3: port 18,2
  G2: port 18,4
  G1: port 18,8
  G0: port 18,12
wires:
  - 2,2 -- 4,2 -- 18,2
  - 4,2 |- X1.a
  - 2,6 -- 6,6 -- 8,6
  - 6,6 |- X1.b
  - 8,6 |- X2.a
  - 2,10 -- 6,10 -- 8,10
  - 6,10 |- X2.b
  - 8,10 |- X3.a
  - 2,14 -- 6,14
  - 6,14 |- X3.b
  - X1.out -- 18,4
  - X2.out -- 18,8
  - X3.out -- 18,12
style:
  grid: off
  pitch: 1.2
```

</details>

Fig. 1 shows only the combinational part. In the Verilog below, the XOR outputs go into one more stage of registers (`g`).

## Verilog

```verilog
// gray_counter.v
module gray_counter #(
    parameter W = 4
) (
    input          clk,
    input          rst,
    output [W-1:0] bin,
    output [W-1:0] gray
);
    reg  [W-1:0] b;
    reg  [W-1:0] g;
    wire [W-1:0] b_next = b + 1'b1;

    assign bin  = b;
    assign gray = g;

    always @(posedge clk)
        if (rst) begin
            b <= {W{1'b0}};
            g <= {W{1'b0}};
        end else begin
            b <= b_next;
            g <= b_next ^ (b_next >> 1);    // binary -> Gray (Fig. 1)
        end
endmodule

// Gray -> binary (reading side). Accumulate XORs from the top bit down
module gray2bin #(
    parameter W = 4
) (
    input  [W-1:0] g,
    output [W-1:0] b
);
    genvar i;
    assign b[W-1] = g[W-1];
    generate
        for (i = W - 2; i >= 0; i = i - 1) begin : g_xor
            assign b[i] = b[i + 1] ^ g[i];
        end
    endgenerate
endmodule
```

- The key point is **driving the Gray value out of a register**. With a combinational `assign gray = b ^ (b >> 1);`, the XOR outputs move several times while the four bits of `b` change slightly apart, and narrow pulses (glitches, 9-5) appear. That defeats the purpose of Gray code
- `g` gets the converted next value of `b` (`b_next`). This way `g` and `b` change on the same rising edge, and `g` does not lag `b` by one clock
- `b[i]` of `gray2bin` uses the bit above it, `b[i + 1]`, so the XORs form a chain from the top (W − 1 stages). The `generate` of 1-12 lets you change the width

## Run it

The testbench (`sim/14-gray-counter-tb.v`) runs 16 clocks and, at each clock, counts the following.

- The number of bits that changed, in binary and in Gray (the total over 16 clocks and the maximum per clock)
- Whether the value converted back by `gray2bin` matches the binary value
- How many values can be read when the changing bits are mixed, old or new, in every combination (with k changing bits, 2^k combinations)

```bash
# WSL2 bash
verilator --lint-only -Wall --top-module gray_counter gray_counter.v   # same for gray2bin
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_gray_counter gray_counter.v tb_gray_counter.v
./obj_dir/Vtb_gray_counter
```

The two modules are in one file, so the file begins with `/* verilator lint_off DECLFILENAME */`. Lint passed with 0 warnings for both. The beginning and the end of the output are as follows.

```text
bin=0001 gray=0001  changed bits: bin 1 gray 1
bin=0010 gray=0011  changed bits: bin 2 gray 1
bin=0011 gray=0010  changed bits: bin 1 gray 1
bin=0100 gray=0110  changed bits: bin 3 gray 1
...
bin=1000 gray=1100  changed bits: bin 4 gray 1
...
bin=0000 gray=0000  changed bits: bin 4 gray 1
16 steps: bin toggles=30 (max 4 per step), gray toggles=16 (max 1 per step)
gray2bin mismatches=0
mixed read: bin up to 16 values (from 0111), gray up to 2 values (from 0000)
```

The same testbench also ran on Icarus Verilog 12.0 (`iverilog -g2012`, 3-6), and the last three lines were the same.
At first the number of ones was counted with `$countones`, but only Icarus Verilog gave a different count, so it was replaced by a counting function inside the testbench.

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/14-gray-counter.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 B changes 4 bits at 85 us, G only 1 bit
device: generic
time: 10us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0
  B0: edges 0s=0 15us=1 25us=0 35us=1 45us=0 55us=1 65us=0 75us=1 85us=0 95us=1
  B1: edges 0s=0 25us=1 45us=0 65us=1 85us=0
  B2: edges 0s=0 45us=1 85us=0
  B3: edges 0s=0 85us=1
  G0: edges 0s=0 15us=1 35us=0 55us=1 75us=0 95us=1
  G1: edges 0s=0 25us=1 65us=0
  G2: edges 0s=0 45us=1
  G3: edges 0s=0 85us=1
buses:
  Bin: B3..B0 bin
  Gray: G3..G0 bin
cursors: [80us, 90us]
```

</details>

## Values to check (values obtained by running the simulation)

| Number | Binary | Gray | Number | Binary | Gray |
| --- | --- | --- | --- | --- | --- |
| 0 | 0000 | 0000 | 8 | 1000 | 1100 |
| 1 | 0001 | 0001 | 9 | 1001 | 1101 |
| 2 | 0010 | 0011 | 10 | 1010 | 1111 |
| 3 | 0011 | 0010 | 11 | 1011 | 1110 |
| 4 | 0100 | 0110 | 12 | 1100 | 1010 |
| 5 | 0101 | 0111 | 13 | 1101 | 1011 |
| 6 | 0110 | 0101 | 14 | 1110 | 1001 |
| 7 | 0111 | 0100 | 15 | 1111 | 1000 |

| Item | Binary | Gray |
| --- | --- | --- |
| Total bits changed in 16 clocks | 30 | 16 |
| Maximum bits changed in one clock | 4 (7 → 8 and 15 → 0) | 1 |
| Values readable as a mix at the moment of change (maximum) | 16 (0111 → 1000) | 2 (old value or new value) |

- At cursor X1 = 80 µs, Bin = 0b0111 and Gray = 0b0100; at X2 = 90 µs, Bin = 0b1000 and Gray = 0b1100. On the rising edge at 85 µs between them, four bits changed in binary and only one, G3, in Gray
- Each Gray bit stays at 1 twice as long as the same binary bit (G0 changes every 20 µs, B0 every 10 µs). The number of changes in 16 clocks is 16 against 30 for binary, about half
- The step from 15 to 0 (1000 → 0000) also changes only one bit. If the count wraps around at a power-of-two length, the step between the end and the start is also one bit. If it goes back partway, like decimal 0–9, two or more bits change at the point where it goes back
- One changing bit does not guarantee that the value arrives correctly. It only means the reader gets either the old or the new value, and the reader cannot tell which. The asynchronous FIFO of 9-8 is used in a way that copes with this

## Verification by simulation

The tools are Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall` for each module) and Icarus Verilog 12.0. The circuit is in `sim/14-gray-counter.v` and the testbench in `sim/14-gray-counter-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one by one with the change times in the VCD written by the run.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (two modules) | 0 warnings | 0 warnings for both | Agrees |
| Binary and Gray table | 16 rows, 0–15 | the `bin=` `gray=` lines of the output | Agrees |
| Bits changed | binary 30, max 4; Gray 16, max 1 | `bin toggles=30 (max 4 per step), gray toggles=16 (max 1 per step)` (same on both simulators) | Agrees |
| Gray → binary | all match | `gray2bin mismatches=0` | Agrees |
| Values readable as a mix | binary 16, Gray 2 | `bin up to 16 values (from 0111), gray up to 2 values` | Agrees |
| Waveforms of Fig. 2 | `edges` of B0–B3 and G0–G3 | match the VCD | Agrees |
| Connections of Fig. 1 | G3 = B3, three XORs | match the netlist | Agrees |

"Values readable as a mix" counts every combination of the changing bits. How many actually appear in hardware depends on the wiring delays. It has not been measured on a real FPGA.

## Sources

Original work.

See also: [Gray code (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/グレイコード)
