---
book: fpga
chapter: 10
id: 10-14
title: Holding the board in 64 bits — bitboard operations
tier: 200
source: 自作
board: —
device: SIM
ja: 2794614e12ed3a9f70d72509c7748af2661025fe
---

# 10-14 Holding the board in 64 bits — bitboard operations

A Reversi board (the same game as Othello) has 8 × 8 = 64 squares, and each square is one of "own disc, opponent's disc, empty".
Holding it as two 64-bit numbers (`own` and `opp`) lets **all 64 squares be handled together in one logic operation**. This representation is called a **bitboard**.

In this exercise the three basic bitboard operations, **shifting the whole board by one square** (without wrapping around at the edge), **counting discs** (popcount) and **legal moves** (squares where a disc can be played),
are written as combinational logic and checked on 10 000 random boards against a plain reference that walks square by square. The Reversi accelerator of 12-1 adds the discs to flip and the best move on top of this.

This exercise runs only in Verilator on a PC. Nothing is built, so it has no wiring diagram and no Analog Discovery 3.

## Overview

The bit number is row × 8 + column (a1 = 0, h1 = 7, a2 = 8, h8 = 63, as in 12-1).

```text
  a b c d e f g h        number
8 . . . . . . . .        56 57 58 59 60 61 62 63
...
4 . . . O X . . .        24 25 26 27 28 29 30 31
...
1 . . . . . . . .         0  1  2  3  4  5  6  7
```

- **Shifting**: one column to the right (east) has a number 1 larger, so `b << 1` moves every disc one square east. North (one row up) is `b << 8`, northeast `b << 9`
- **Edge handling**: shifting a disc in column h (7, 15, …) east puts it in column a of the next row (8, 16, …). A disc that should fall off the board wraps around to the opposite edge.
  So after shifting east, northeast or southeast, AND with the mask `NOT_A` = FEFE…FE, which clears column a. Westward shifts use `NOT_H` = 7F7F…7F, which clears column h.
  For north and south, discs that run over fall outside the 64 bits, so no mask is needed
- **Counting**: the number of 1 bits (popcount) adds up the 64 bits one by one. In the circuit it becomes a tree of adders
- **Empty**: `empty = ~(own | opp)`. **Adjacent squares**: shift the opponent's discs in the 8 directions, OR them, and AND with empty (candidate squares for legal moves)
- **Legal moves**: for direction d, shift own discs toward d and AND with the opponent's discs (opponent discs next to own). Repeating "shift toward d, AND with the opponent's discs, OR it in" 5 times
  gives the runs of opponent discs that continue from an own disc toward d. One more shift toward d ANDed with empty gives the squares where a disc played would sandwich them. The OR of the 8 directions is the set of legal moves.
  Synthesis unrolls the loop into shifts, ANDs and ORs for 8 directions × 7 steps, and **the answer for every square comes out of one block of combinational logic**

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/14-bitboard.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 From the 64 bits of own and opp, shifts, ANDs and ORs give empty, adjacent and legal moves; popcount counts them

rectangle "own (64 bits)" as O #E8F0FE
rectangle "opp (64 bits)" as P #E8F0FE
rectangle "empty\n~(own | opp)" as E #FFF8E1
rectangle "shift\n8 directions, edge masks" as S #FFF8E1
rectangle "legal\n8 directions × 7 steps" as L #E6F4EA
rectangle "adj" as A #E6F4EA
rectangle "popcount\nn_own, n_opp, n_legal" as N #F3E5F5

O --> E
P --> E
O --> L
P --> S
S --> A
E --> A
E --> L
P --> L
O --> N
P --> N
L --> N
@enduml
```

</details>

## Verilog

```verilog
// bitboard.v  hold the board in 64 bits and compute all 64 squares together with shifts, ANDs and ORs.
//   bit number is row x 8 + column (a1 = 0, h1 = 7, a8 = 56, h8 = 63). own is the side to move, opp the opponent
//   outputs: disc counts (n_own, n_opp), empty squares (empty), empty squares next to opponent discs (adj), legal moves (legal) and their count (n_legal)
module bitboard (
    input  wire [63:0] own,
    input  wire [63:0] opp,
    output wire [63:0] empty,
    output wire [63:0] adj,
    output wire [63:0] legal,
    output reg  [6:0]  n_own,
    output reg  [6:0]  n_opp,
    output reg  [6:0]  n_legal
);
    localparam [63:0] NOT_A = 64'hFEFE_FEFE_FEFE_FEFE;   // clears column a (0, 8, 16, ...)
    localparam [63:0] NOT_H = 64'h7F7F_7F7F_7F7F_7F7F;   // clears column h (7, 15, 23, ...)

    // shift the whole board one square toward direction d. For directions where the column moves right, NOT_A clears discs that ran over and wrapped to column a of the next row
    function [63:0] shift(input [63:0] b, input [2:0] d);
        case (d)
            3'd0: shift = (b << 1) & NOT_A;     // east (column + 1)
            3'd1: shift = (b >> 1) & NOT_H;     // west (column - 1)
            3'd2: shift =  b << 8;              // north (row + 1). Discs that run over the top fall outside the 64 bits
            3'd3: shift =  b >> 8;              // south (row - 1)
            3'd4: shift = (b << 9) & NOT_A;     // northeast
            3'd5: shift = (b << 7) & NOT_H;     // northwest
            3'd6: shift = (b >> 7) & NOT_A;     // southeast
            default: shift = (b >> 9) & NOT_H;  // southwest
        endcase
    endfunction

    // legal moves in direction d: from an own disc toward d, one or more opponent discs in a row, then an empty square
    function [63:0] legal_dir(input [63:0] o, input [63:0] p, input [63:0] e, input [2:0] d);
        reg [63:0] t;
        integer k;
        begin
            t = shift(o, d) & p;                   // opponent discs next to own discs
            for (k = 0; k < 5; k = k + 1)
                t = t | (shift(t, d) & p);         // extend as long as opponent discs continue (at most 6 can be sandwiched)
            legal_dir = shift(t, d) & e;
        end
    endfunction

    function [6:0] popcount(input [63:0] b);
        integer k;
        begin
            popcount = 7'd0;
            for (k = 0; k < 64; k = k + 1)
                popcount = popcount + {6'd0, b[k]};
        end
    endfunction

    assign empty = ~(own | opp);
    assign adj = (shift(opp, 3'd0) | shift(opp, 3'd1) | shift(opp, 3'd2) | shift(opp, 3'd3) |
                  shift(opp, 3'd4) | shift(opp, 3'd5) | shift(opp, 3'd6) | shift(opp, 3'd7)) & empty;
    assign legal = legal_dir(own, opp, empty, 3'd0) | legal_dir(own, opp, empty, 3'd1) |
                   legal_dir(own, opp, empty, 3'd2) | legal_dir(own, opp, empty, 3'd3) |
                   legal_dir(own, opp, empty, 3'd4) | legal_dir(own, opp, empty, 3'd5) |
                   legal_dir(own, opp, empty, 3'd6) | legal_dir(own, opp, empty, 3'd7);

    always @(*) begin
        n_own   = popcount(own);
        n_opp   = popcount(opp);
        n_legal = popcount(legal);
    end
endmodule
```

- The 8 directions and the edge handling are gathered in the single `case` of `shift`. Forgetting the mask on just one direction gives wrong answers on squares near the edge (the second board below)
- The `for` in `legal_dir` stops after 5 passes. At most 6 opponent discs can be sandwiched (columns b to g), and the first one + 5 extensions are enough
- The `for` and `reg` inside the functions become combinational logic laid out in sequence (there is no clock)

## Testbench

Four boards are set for 10 µs each and the results printed. For each board, the legal moves obtained when only the east shift skips the edge handling are also printed for comparison.
Then, on 10 000 random boards with 5/16 of the squares each as own and opponent discs, the legal moves, the adjacent squares and the total disc counts are checked against a reference (`reference`) that walks one square at a time in the 8 directions from each empty square. The whole testbench is in sim/14-bitboard-tb.v.

```verilog
show(64'h0000_0008_1000_0000, 64'h0000_0010_0800_0000);   // starting position (black to move)
show(64'h0000_0000_0000_0020, 64'h0000_0000_0000_00C0);   // f1 own, g1 and h1 opponent (a2 empty)
show(64'h0000_0000_00FF_0000, 64'h0000_0000_FF00_0000);   // row 3 all own, row 4 all opponent
show(64'h0000_081C_3E00_0000, 64'h0000_3422_0000_0000);   // a midgame-like position
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall bitboard.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_bb bitboard.v tb_bb.v
./obj_dir/Vtb_bb
```

The lint passed with 0 warnings (Verilator 5.042). The run printed the following.

```text
own=0000000810000000 opp=0000001008000000  discs 2 vs 2  legal 4 (0000102004080000)  adjacent empty 10  east without edge handling: 0000002000000000
own=0000000000000020 opp=00000000000000c0  discs 1 vs 2  legal 0 (0000000000000000)  adjacent empty 3  east without edge handling: 0000000000000100
own=0000000000ff0000 opp=00000000ff000000  discs 8 vs 8  legal 8 (000000ff00000000)  adjacent empty 8  east without edge handling: 0000000000000000
own=0000081c3e000000 opp=0000342200000000  discs 9 vs 5  legal 10 (0076434100000000)  adjacent empty 13  east without edge handling: 0000404000000000
PASS: 4 boards and 10000 random boards match the reference
```

## Simulated waveforms

The VCD was read and drawn in the same form as a logic analyzer screen. These are simulation values, not a waveform measured on hardware.
A 64-bit board does not fit on the screen, so only the three counts (7 bits each) are shown.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/14-bitboard.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Each new board changes all counts at once (no clock)
device: generic
time: 4us/div
signals:
  O6: edges 0s=0
  O5: edges 0s=0
  O4: edges 0s=0
  O3: edges 0s=0 20us=1
  O2: edges 0s=0
  O1: edges 0s=1 10us=0
  O0: edges 0s=0 10us=1 20us=0 30us=1
  P6: edges 0s=0
  P5: edges 0s=0
  P4: edges 0s=0
  P3: edges 0s=0 20us=1 30us=0
  P2: edges 0s=0 30us=1
  P1: edges 0s=1 20us=0
  P0: edges 0s=0 30us=1
  L6: edges 0s=0
  L5: edges 0s=0
  L4: edges 0s=0
  L3: edges 0s=0 20us=1
  L2: edges 0s=1 10us=0
  L1: edges 0s=0 30us=1
  L0: edges 0s=0
buses:
  N_OWN: O6..O0 dec
  N_OPP: P6..P0 dec
  N_LEGAL: L6..L0 dec
cursors: [5us, 35us]
```

</details>

## Values to check (values obtained by running the simulation)

| Time | Board | Discs (own vs opponent) | Legal moves | Adjacent empty | East without edge handling |
| --- | --- | --- | --- | --- | --- |
| 0–10 µs | starting position | 2 vs 2 | 4 (d3, c4, f5, e6) | 10 | f5 (the correct east move) |
| 10–20 µs | f1 own, g1 and h1 opponent | 1 vs 2 | 0 | 3 | **a2 (wrong)** |
| 20–30 µs | row 3 own, row 4 opponent | 8 vs 8 | 8 (all of row 5) | 8 | none |
| 30–40 µs | a midgame-like position | 9 vs 5 | 10 | 13 | g5, g6 |

- The legal moves of the starting position, 0000102004080000, are bits 19 (d3), 26 (c4), 37 (f5) and 44 (e6), the same as the figure of 12-1
- Second board: from f1 (5) eastward, opponent discs continue at g1 (6) and h1 (7). Shifting h1 east without a mask puts it at 8 = a2, which is empty, so it reports "a disc can be played there".
  With `NOT_A` applied, a2 disappears and there are 0 legal moves
- At cursor X1 = 5 µs in Fig. 2, N_LEGAL = 4; at X2 = 35 µs, N_LEGAL = 10. It changes at the moment the board is set, without waiting for a clock
- On all 10 000 random boards, the legal moves and adjacent squares matched the square-by-square reference, and own discs + opponent discs + empty = 64

## Putting it on the FPGA

```bash
# bash on WSL2
yosys -p "read_verilog bitboard.v; synth_gowin -top bitboard -json b.json; stat"
```

| Cell | yosys 0.33 (`/usr/bin/yosys`) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- | --- |
| ALU | 21 | 20 |
| LUT (LUT1 to LUT4) | 2 635 | 2 551 |
| MUX2_LUT | 1 768 | 1 675 |
| IBUF, OBUF | 128, 213 | 128, 213 |

- More than two thousand LUTs. Most are the 8 directions × 7 steps of the legal moves and the three popcounts (trees of 64-bit additions). That is about 30 % of the 8 640 LUTs of the Tang Nano 9K
- There are 341 inputs and outputs, which cannot go out to FPGA pins (the Tang Nano 9K has a few dozen usable). In practice, as in 12-1, it sits inside a CPU or other circuit, and the boards are passed in registers
- The numbers are synthesis results. Nothing was run on hardware

## Verification by simulation

sim/14-bitboard.v (`bitboard`) and sim/14-bitboard-tb.v (`tb_bb`) were run with Verilator 5.042, Yosys 0.33 and Yosys 0.70+16.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| discs, legal moves and adjacent empty of the 4 boards | the table above | same | Agrees |
| east without edge handling (second board) | a2 (0000…0100) | same | Agrees |
| 10 000 random boards | same as the reference | PASS | Agrees |
| bus values in Fig. 2 | 2/2/4, 1/2/0, 8/8/8, 9/5/10 | same as the VCD | Agrees |
| synthesis (0.33 / 0.70+16) | the table above | same | Agrees |

There is no hardware, so numbers that would come from hardware are not verified.

## Sources

Original work. Holding the board in 64 bits is widely used in chess and Reversi programs.

See also: [Bitboard (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ビットボード), [Bitboard (Wikipedia)](https://en.wikipedia.org/wiki/Bitboard), [Hamming weight (Wikipedia)](https://en.wikipedia.org/wiki/Hamming_weight)
