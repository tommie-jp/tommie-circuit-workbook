---
book: fpga
chapter: 12
id: 12-1
title: Reversi accelerator — legal moves and flips in hardware
tier: 300
source: 自作。ビットボードの 8 方向のずらし方は tommie-jp/Soft-FPGA-Reversi (MIT) の rtl/legal_bb.v・flip_calc.v を読んで書き直した
board: —
device: SIM
ja: bc8ae1968b91cd73e5603321ace882e7d5f7cd9e
---

# 12-1 Reversi accelerator — legal moves and flips in hardware

> [!WARNING]
> **This exercise was checked only by simulation on a PC.** The Verilog passes Verilator's lint, and the legal moves,
> flipped discs and chosen moves of 1000 random games (62 364 positions) were compared against a plain reference implementation.
> The synthesis figures are estimates from yosys `synth_gowin`; the design has not been put on a real FPGA.

What a Reversi-playing program (the same game as Othello) repeats most is the calculation of **where it can play (legal moves)** and
**which discs flip when it plays**. Written plainly, it walks 8 directions one square at a time from each of the 64 squares.
On a CPU that is thousands of comparisons and branches per position.

In this exercise these two calculations become a **one-clock combinational circuit**. The board is held as two 64-bit numbers (your discs and the opponent's discs),
and stacking "shift every disc on the board by one square" six times gives the answers for all 8 directions at once.
On top of that we add a **sequential circuit that checks the legal moves one per clock and chooses the best move**.
A circuit that the CPU hands "just the calculation" to, and that returns the answer quickly, is called an **accelerator**.

In 12-2 this circuit goes onto the Soft-FPGA of the Pico 2 and plays a PC over UART.
Nothing is built in this exercise, so it has no wiring diagram and no Analog Discovery 3 (a SIM exercise).

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Board representation | 64-bit `own` (discs of the side to move) and `opp` (opponent's discs). Index = row × 8 + column (a1 = 0, h1 = 7, a8 = 56, h8 = 63) | The bitboard of 10-14. Same order as the board in the Reversi UART protocol (a1, b1, … h1, a2, …), so 12-2 needs no reordering |
| Legal moves `legal` | Combinational circuit. Shifts of 8 directions × 7 stages, with AND and OR | Ready in one clock. The answer for all 64 squares arrives in the time of one CPU instruction |
| Flipped discs `flip` | Combinational circuit. Walks 8 directions from the single bit of the square `move` | Can be written as a circuit of the same shape as the legal moves |
| Best move | Sequential circuit. Checks the legal moves in increasing index, one per clock, and keeps the highest-scoring move | A circuit that checks all 64 squares at once needs 64 `flip_calc`. Reuse one and pay in time (the same trade-off as the multiplication of 10-4) |
| Score | 32 plus for a corner (a1, h1, a8, h8); otherwise the number of flipped discs | Not strong, but the rule is short and the test can get the same answer in C |
| Equal scores | The move with the smaller index (checked first) | The result is unique. The answer can match the reference implementation bit for bit |

The scoring rule does not aim at strong play. What this exercise looks at is **how many clocks a fixed calculation takes once it is a circuit**.

## Holding the board in 64 bits

```text
  a b c d e f g h        index (row × 8 + column)
1 . . . . . . . .         0  1  2  3  4  5  6  7
2 . . . . . . . .         8  9 10 11 12 13 14 15
3 . . . * . . . .        16 17 18 19 20 21 22 23
4 . . * O X . . .        24 25 26 27 28 29 30 31
5 . . . X O * . .        32 33 34 35 36 37 38 39
6 . . . . * . . .        40 41 42 43 44 45 46 47
7 . . . . . . . .        48 49 50 51 52 53 54 55
8 . . . . . . . .        56 57 58 59 60 61 62 63
```

The starting position. X is black (moves first), O is white, `*` marks black's legal moves (d3 = 19, c4 = 26, f5 = 37, e6 = 44).
Black's discs are e4 (28) and d5 (35), so `own = (1 << 28) | (1 << 35)` = `0x0000_0008_1000_0000`.

Shifting every disc on the board by one square takes a single 64-bit shift.

| Direction | Shift | Column cleared | Reason |
| --- | --- | --- | --- |
| East (column +1) | `<< 1` | column a | discs in column h wrap into column a of the next row, so clear them |
| West (column −1) | `>> 1` | column h | discs in column a wrap into column h of the previous row |
| South (row +1) | `<< 8` | none | discs pushed off the top or bottom fall out of the 64 bits |
| North (row −1) | `>> 8` | none | (same) |
| Southeast, southwest, northeast, northwest | `<< 9` `<< 7` `>> 7` `>> 9` | column a for eastward, column h for westward | clears the horizontal wrap |

Clearing takes one AND (`NOT_A = 0xFEFE…FE`, `NOT_H = 0x7F7F…7F`). A shift only moves wires, and uses no logic inside the FPGA.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/plantuml/01-reversi-accel.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Legal moves and flips are combinational; the best move is a sequential circuit checking legal moves one at a time

rectangle "own, opp\n(64 bits × 2)" as IN #E8F0FE
rectangle "move\n(6 bits)" as MV #E8F0FE
rectangle "legal_bb\n8 directions × 7 stages" as LEG #E6F4EA
rectangle "flip_calc\n(for move)" as FL #E6F4EA
rectangle "left\nlegal moves not yet checked" as LEFT #FFF8E1
rectangle "lowest 1\n→ cand" as LOW #E6F4EA
rectangle "flip_calc\n(for cand)" as FS #E6F4EA
rectangle "count\n→ gain" as POP #E6F4EA
rectangle "best, best_gain\nhighest-scoring move" as BEST #FFF8E1
rectangle "legal" as OL
rectangle "flip" as OF
rectangle "best, done" as OB

IN --> LEG
IN --> FL
MV --> FL
LEG --> OL
FL --> OF
LEG --> LEFT : copied at start
LEFT --> LOW
LOW --> FS
IN --> FS
FS --> POP
POP --> BEST : replace if score is higher
LOW --> LEFT : remove the checked move
BEST --> OB
@enduml
```

</details>

- Green boxes are combinational circuits, yellow boxes are registers. `legal` and `flip` come out without waiting for a clock
- On the clock where `start` is 1, `legal` is copied into `left`. From then on, each clock takes the lowest 1 of `left` (the legal move with the smallest index) as `cand`, checks it and removes it from `left`
- On the clock after `left` becomes empty, `done` goes to 1. **With n legal moves, `done` comes n + 1 clocks after the rising edge following start**

## Verilog

There are three modules, one module per file.

### legal_bb.v — legal moves

```verilog
// Produce the map of legal moves with a one-clock combinational circuit.
// The board is 64 bits. Index = row * 8 + column (a1 is 0, h1 is 7, a8 is 56, h8 is 63)
module legal_bb (
    input      [63:0] own,      // discs of the side to move
    input      [63:0] opp,      // opponent's discs
    output reg [63:0] legal     // 1 on squares where a move is legal
);
    localparam [63:0] NOT_A = 64'hFEFE_FEFE_FEFE_FEFE;   // clear column a (left edge)
    localparam [63:0] NOT_H = 64'h7F7F_7F7F_7F7F_7F7F;   // clear column h (right edge)

    // Move every disc on the board one square in direction d. Discs pushed off the edge are cleared
    function [63:0] step(input [63:0] x, input [2:0] d);
        case (d)
            3'd0:    step = (x << 1) & NOT_A;   // east (column +1)
            3'd1:    step = (x >> 1) & NOT_H;   // west (column -1)
            3'd2:    step =  x << 8;            // south (row +1)
            3'd3:    step =  x >> 8;            // north (row -1)
            3'd4:    step = (x << 9) & NOT_A;   // southeast
            3'd5:    step = (x << 7) & NOT_H;   // southwest
            3'd6:    step = (x >> 7) & NOT_A;   // northeast
            default: step = (x >> 9) & NOT_H;   // northwest
        endcase
    endfunction

    wire [63:0] empty = ~(own | opp);

    integer d, k;
    reg [63:0] run;     // opponent's discs continuing from own discs in direction d

    always @(*) begin
        legal = 64'd0;
        for (d = 0; d < 8; d = d + 1) begin
            run = step(own, d[2:0]) & opp;                  // neighbor is an opponent's disc
            for (k = 0; k < 5; k = k + 1)
                run = run | (step(run, d[2:0]) & opp);      // follow opponent's discs (up to 6)
            legal = legal | (step(run, d[2:0]) & empty);    // legal if the square beyond is empty
        end
    end
endmodule
```

- `run` is "the opponent's discs that continue without a gap in one direction from your own discs". The first stage takes the opponent's discs next to your discs, and the other 5 stages extend them one square at a time.
  The board is 8 squares wide, so at most 6 opponent discs can be sandwiched in one line. Six stages are enough
- Finally `run` is shifted one more square, and if that square is empty the move is legal. The answers of the 8 directions are collected with OR
- `for` is a way of writing repeated copies of a circuit, not an order of execution (1-5). Synthesized, it lays out 8 × 7 stages of shifts with AND and OR

### flip_calc.v — flipped discs

```verilog
// Produce the opponent's discs that flip when playing at move, with a one-clock combinational circuit.
// 0 for a move that cannot be played (occupied square, or nothing sandwiched)
module flip_calc (
    input      [63:0] own,
    input      [63:0] opp,
    input      [5:0]  move,
    output reg [63:0] flip
);
    localparam [63:0] NOT_A = 64'hFEFE_FEFE_FEFE_FEFE;
    localparam [63:0] NOT_H = 64'h7F7F_7F7F_7F7F_7F7F;

    function [63:0] step(input [63:0] x, input [2:0] d);   // same as legal_bb
        case (d)
            3'd0:    step = (x << 1) & NOT_A;
            3'd1:    step = (x >> 1) & NOT_H;
            3'd2:    step =  x << 8;
            3'd3:    step =  x >> 8;
            3'd4:    step = (x << 9) & NOT_A;
            3'd5:    step = (x << 7) & NOT_H;
            3'd6:    step = (x >> 7) & NOT_A;
            default: step = (x >> 9) & NOT_H;
        endcase
    endfunction

    wire [63:0] m = 64'd1 << move;     // only the square to play is 1

    integer d, k;
    reg [63:0] run;

    always @(*) begin
        flip = 64'd0;
        for (d = 0; d < 8; d = d + 1) begin
            run = step(m, d[2:0]) & opp;                    // opponent's discs next to the square to play
            for (k = 0; k < 5; k = k + 1)
                run = run | (step(run, d[2:0]) & opp);
            if ((step(run, d[2:0]) & own) != 64'd0)         // sandwiched if an own disc lies beyond
                flip = flip | run;
        end
        if (((own | opp) & m) != 64'd0)                     // cannot play on an occupied square
            flip = 64'd0;
    end
endmodule
```

- The same shape as `legal_bb`, except that the walk starts from the single square to play (`m`) instead of all your discs (`own`)
- If **one of your discs** lies beyond the opponent's discs that were followed, all of `run` in that direction flips
- The `step` function is copied into both files. In Verilog-2001 a function cannot be placed outside a module (combining them into one file with `` `include `` is another option)

### reversi_accel.v — choosing the best move

```verilog
// Reversi accelerator. Legal moves and flipped discs are combinational circuits;
// the best move is chosen by checking legal moves one per clock (one flip_calc does the checking)
module reversi_accel (
    input             clk,
    input             rst,
    input      [63:0] own,         // discs of the side to move (do not change while searching)
    input      [63:0] opp,         // opponent's discs
    input      [5:0]  move,        // the move whose flip you want
    input             start,       // search for the best move from the clock after this is 1
    output     [63:0] legal,       // legal moves (immediate)
    output     [63:0] flip,        // discs flipped by playing at move (immediate)
    output reg        busy,        // 1 while searching
    output reg        done,        // 1 only on the clock the search ends
    output reg        found,       // there was at least one legal move
    output reg [5:0]  best,        // chosen move
    output reg [4:0]  best_gain    // number of discs flipped by the chosen move
);
    localparam [63:0] CORNER = 64'h8100_0000_0000_0081;   // a1 h1 a8 h8

    legal_bb  u_legal (.own(own), .opp(opp), .legal(legal));
    flip_calc u_flip  (.own(own), .opp(opp), .move(move), .flip(flip));

    // Legal moves not yet checked. Check and remove them one by one from the smallest index
    reg  [63:0] left;
    wire [63:0] low = left & (~left + 64'd1);   // keep only the lowest 1

    reg [5:0] cand;             // index of low (position of the 1)
    integer i;
    always @(*) begin
        cand = 6'd0;
        for (i = 0; i < 64; i = i + 1)
            if (low[i]) cand = i[5:0];
    end

    wire [63:0] cflip;
    flip_calc u_scan (.own(own), .opp(opp), .move(cand), .flip(cflip));

    reg [4:0] gain;             // number of flipped discs (at most 19 for one move)
    always @(*) begin
        gain = 5'd0;
        for (i = 0; i < 64; i = i + 1)
            gain = gain + {4'd0, cflip[i]};
    end

    // Score = 32 for a corner + number flipped. On equal scores keep the move checked first (smaller index)
    wire [5:0] score = {(low & CORNER) != 64'd0, gain};
    reg  [5:0] best_score;

    always @(posedge clk) begin
        done <= 1'b0;
        if (rst) begin
            busy <= 1'b0; found <= 1'b0; best <= 6'd0; best_gain <= 5'd0;
            best_score <= 6'd0; left <= 64'd0;
        end else if (start) begin
            busy <= 1'b1; found <= (legal != 64'd0); best <= 6'd0; best_gain <= 5'd0;
            best_score <= 6'd0; left <= legal;
        end else if (busy) begin
            if (left == 64'd0) begin
                busy <= 1'b0;
                done <= 1'b1;
            end else begin
                if (score > best_score) begin
                    best_score <= score;
                    best       <= cand;
                    best_gain  <= gain;
                end
                left <= left & ~low;
            end
        end
    end
endmodule
```

- `left & (~left + 1)` is the standard trick that **keeps only the lowest 1** (a property of two's complement: `~left + 1` is `-left`). `left & ~low` removes that 1
- `cand` turns the position of the 1 in `low` into a 6-bit index. Only one bit of `low` is set, so the order of the search does not change the answer
- The number flipped, `gain`, counts the ones in `cflip` (a bit-counting circuit, which becomes a tree of adders). Even adding "squares to the edge − 1" over the 8 directions, one move flips at most 19 discs (on any square, checked by calculation), so 5 bits (up to 31) are enough
- The sixth bit of the score is "is it a corner". A corner move beats any non-corner move, however many discs it flips
- `own` and `opp` do not change during the search (while `busy`). Changing them would put the position out of step with the copy in `left`

All three pass lint with 0 warnings (Verilator 5.042, `-Wall`).

## Testbench

The reference implementation is **plain C++ that walks the board as 8 × 8 squares, one square at a time**. It is written completely differently from the circuit, so if both give the same answer we can say both are correct.
The testbench is C++ built together with the circuit by Verilator's `--cc --exe`, and it reports pass or fail itself.

| What is checked | How |
| --- | --- |
| Legal moves | Play 1000 random games to the end and compare `legal` with the reference implementation in every position on the way |
| Flipped discs | Compare `flip` for all 64 squares of the same position (including whether an illegal move gives 0) |
| Best move and clock count | Apply `start`, run until `done`, and compare `best`, `best_gain`, `found` and the number of clocks taken (number of legal moves + 1) |
| Number of positions (perft) | Count the number of move sequences of depth 1–8 from the starting position. Do the circuit and the reference implementation agree, and do they agree with the published numbers |

`01-reversi-accel-tb.cpp` (only the key parts are shown; the whole file is in `sim/`):

```cpp
// ---- reference implementation: the board as an 8×8 array, following 8 directions one square at a time ----
static const int DR[8] = {-1, -1, -1, 0, 0, 1, 1, 1};
static const int DC[8] = {-1, 0, 1, -1, 1, -1, 0, 1};

static int at(u64 b, int r, int c) { return (int)((b >> (r * 8 + c)) & 1u); }

static u64 ref_flip(u64 own, u64 opp, int idx) {
    int r0 = idx / 8, c0 = idx % 8;
    if (at(own | opp, r0, c0)) return 0;
    u64 all = 0;
    for (int d = 0; d < 8; d++) {
        u64 line = 0;
        int r = r0 + DR[d], c = c0 + DC[d];
        while (r >= 0 && r < 8 && c >= 0 && c < 8 && at(opp, r, c)) {
            line |= 1ull << (r * 8 + c);
            r += DR[d]; c += DC[d];
        }
        if (line && r >= 0 && r < 8 && c >= 0 && c < 8 && at(own, r, c)) all |= line;
    }
    return all;
}

// apply start for 1 clock and wait for done. clocks is the count from the rising edge after start until done becomes 1
static int hw_pick(u64 own, u64 opp, int* gain, int* clocks, int* found) {
    top->own = own; top->opp = opp;
    top->start = 1; tick(); top->start = 0;
    int n = 0;
    do { tick(); n++; } while (!top->done && n < 200);
    *clocks = n; *gain = top->best_gain; *found = top->found;
    return top->best;
}
```

- The random player picks one move from the reference implementation's legal moves each time. If it cannot play it passes, and when both sides pass in a row the game ends (the Reversi rule)
- perft is a number often used to test the move-generation part of a game program. It follows every move sequence to a fixed depth and counts the leaves.
  The numbers for Reversi at depths 1–8 are listed in OEIS A124004 (4, 12, 56, 244, 1 396, 8 200, 55 092, 390 216)

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall legal_bb.v
verilator --lint-only -Wall flip_calc.v
verilator --lint-only -Wall reversi_accel.v legal_bb.v flip_calc.v
verilator --cc --exe --build -O3 reversi_accel.v legal_bb.v flip_calc.v tb_accel.cpp -o tb_accel
./obj_dir/tb_accel
```

```text
start position: legal=0000102004080000 best=19 gain=1 clocks=5
random games: 1000, positions: 62364, flip checks: 3991296, pick checks: 62364, max clocks: 24
perft 1: accel 4, ref 4
perft 2: accel 12, ref 12
perft 3: accel 56, ref 56
perft 4: accel 244, ref 244
perft 5: accel 1396, ref 1396
perft 6: accel 8200, ref 8200
perft 7: accel 55092, ref 55092
perft 8: accel 390216, ref 390216
PASS
```

- The first line is the starting position. `legal = 0x0000102004080000` is the 4 bits 19, 26, 37 and 44 (d3, c4, f5, e6).
  Each flips only one disc and none is a corner, so the smallest index, d3 (19), is chosen. 4 legal moves take 5 clocks
- Over 1000 games, 62 364 positions, and 3 991 296 comparisons of flipped discs (positions × 64 squares), not one differed
- The longest search took 24 clocks (a position with 23 legal moves)
- Up to perft depth 8, the circuit, the reference implementation and OEIS give the same numbers. The 390 216 positions at depth 8 were counted with roughly 500 000 calls to `legal` and `flip`

## Simulated waveforms

The search for the best move in one endgame position is drawn as a waveform. Black is to move, and the legal moves are the 5 squares b6, c6, d8, f8 and h8.

```text
  a b c d e f g h
1 O . X O O O O O
2 X X X O X O O O
3 X X X X X O O O
4 X X X O X X X O
5 X X O X X X X O
6 X * * X X O O O
7 . X O O O O O O
8 . X X * X * O *
```

| Move | Index | Flipped | Corner | Score |
| --- | --- | --- | --- | --- |
| b6 | 41 | 2 | | 2 |
| c6 | 42 | 3 | | 3 |
| d8 | 59 | 3 | | 3 |
| f8 | 61 | 3 | | 3 |
| h8 | 63 | 2 | corner | 34 |

`own = 0x1602_197B_771F_1704`, `opp = 0x40FC_E084_88E0_E8F9`. On a nominal scale of 10 µs per clock,
the figure is drawn from the values of running `01-reversi-accel-wave-tb.v` with iverilog 12 and Verilator. It is not a waveform measured on hardware.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/01-reversi-accel.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Five legal moves, one per clock, done on clock 6
device: generic
time: 11us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1
  START: edges 0s=0 16us=1 26us=0
  BUSY: edges 0s=0 25us=1 85us=0
  DONE: edges 0s=0 85us=1 95us=0
  C5: edges 0s=0 25us=1 75us=0
  C4: edges 0s=0 45us=1 75us=0
  C3: edges 0s=0 25us=1 75us=0
  C2: edges 0s=0 55us=1 75us=0
  C1: edges 0s=0 35us=1 55us=0 65us=1 75us=0
  C0: edges 0s=0 25us=1 35us=0 45us=1 75us=0
  B5: edges 0s=0 35us=1
  B4: edges 0s=0 75us=1
  B3: edges 0s=0 35us=1
  B2: edges 0s=0 75us=1
  B1: edges 0s=0 45us=1
  B0: edges 0s=0 35us=1 45us=0 75us=1
buses:
  cand: C5..C0 dec
  best: B5..B0 dec
cursors: [30us, 90us]
```

</details>

| Rising edge | What happens | `cand` (move checked) | `best` (best so far) |
| --- | --- | --- | --- |
| 25 µs | sees `start` and copies the legal moves into `left`. `busy` = 1 | 41 (b6) | 0 |
| 35 µs | checked b6 (score 2). Higher than the best so far (0) | 42 (c6) | 41 |
| 45 µs | c6 (score 3) is higher | 59 (d8) | 42 |
| 55 µs | d8 (score 3) has the same score, so no replacement | 61 (f8) | 42 |
| 65 µs | f8 (score 3) is the same too | 63 (h8) | 42 |
| 75 µs | h8 (score 34, corner) is higher. `left` becomes empty | 0 | 63 |
| 85 µs | `left` is empty, so `done` = 1 and `busy` = 0 | 0 | 63 |

- Cursor X1 = 30 µs in Fig. 2 is where the search begins (`cand` = 41, `best` = 0). X2 = 90 µs is `done` = 1 with `best` = 63 (h8)
- From the rising edge that sees `start` (25 µs) to the rising edge of `done` (85 µs) is 6 clocks: 5 legal moves + 1, counted the same way as the testbench
- `cand` is combinational, so it points to the next move right after the rising edge where `left` changes. `best` changes on the rising edge after that move is checked
- By flipped discs alone, c6, d8 and f8 tie with 3, but the corner h8 wins. Of the equal scores, d8 and f8 lose to c6, which was checked first

## Values to check (values obtained by running the simulation)

| Item | Value | Where it comes from |
| --- | --- | --- |
| Until `legal` and `flip` come out | 0 clocks (combinational. When the inputs change they come out within the same clock) | how the circuit is built |
| Until the best move comes out | number of legal moves + 1 clocks. 5 for the starting position, 6 for the position of Fig. 2, 24 at most over 1000 games | testbench, Fig. 2 |
| Comparison over 1000 games, 62 364 positions | legal moves, flipped discs (3 991 296 times) and best moves all agree | testbench |
| perft depth 8 | 390 216 (same in the circuit, the reference implementation and OEIS A124004) | testbench |
| Best move of the position in Fig. 2 | h8 (63), 2 discs flipped | Fig. 2 |

- "0 clocks until the legal moves come out" means "usable at the next rising edge". On a real FPGA you check that the delay of the combinational circuit fits in one clock period (9-3)
- To find the legal moves of one position the reference implementation walks 64 squares × 8 directions. The circuit gives the same answer in one clock. This difference is why 12-2 has the Pico 2 call the circuit

## Putting it on the FPGA

The three circuits were run through `synth_gowin` of the synthesis tool (yosys).

```bash
# bash on WSL2
yosys -p "read_verilog reversi_accel.v legal_bb.v flip_calc.v; synth_gowin -top legal_bb; stat"
yosys -p "read_verilog reversi_accel.v legal_bb.v flip_calc.v; synth_gowin -top reversi_accel; stat"
```

| Circuit | LUT (LUT1–LUT4) yosys 0.33 | LUT yosys 0.70+16 | Flip-flops | ALU |
| --- | --- | --- | --- | --- |
| `legal_bb` | 867 | 1 246 | 0 | 0 |
| `flip_calc` | 5 691 | 5 568 | 0 | 0 |
| `reversi_accel` (all) | 8 887 | 5 686 | 79 | 75 |

- The LUT count is LUT1–LUT4 added together (MUX2_LUT5–8 not included). The FPGA of the Tang Nano 9K (GW1NR-9) has 8 640 LUTs (12-4)
- **Legal moves and flips are large as circuits.** `reversi_accel` takes about two thirds of the LUTs with yosys 0.70+16, and with 0.33 the count came out at enough to use up the LUTs.
  The same circuit differing by 1.5 times between tool versions is the same as the `*` of 10-4 (a difference in the tool's optimization)
- The large one is `flip_calc`, more than 4 times `legal_bb`. We think this is because the part that turns the square `move` into 64 wires (`1 << move`) and the part that selects the answers of the 8 directions are laid out 64 bits wide (the breakdown was not traced).
  Synthesizing `flip_calc` alone, 0.70+16 gave more LUTs than `reversi_accel`, which contains two of them. It depends on whether the tool optimizes across circuit boundaries
- Judging from these numbers, a circuit that checks the best move on all 64 squares at once (64 `flip_calc`) does not fit in the GW1NR-9. That is why one is reused and the search takes n + 1 clocks
- The 79 flip-flops are `left` 64, `best` 6, `best_gain` 5, the 3 of `busy`, `done` and `found`, and part of `best_score` (the tool removed the rest)
- The figures are synthesis estimates and have not been checked by place-and-route or on a real FPGA

## Verification by simulation

The Verilog and the testbench in the text were extracted and run again with Verilator 5.042, iverilog 12, and Yosys 0.33 and 0.70+16.
They are in `sim/01-reversi-accel-legal.v` (`legal_bb`), `sim/01-reversi-accel-flip.v` (`flip_calc`), `sim/01-reversi-accel.v` (`reversi_accel`),
`sim/01-reversi-accel-tb.cpp` (testbench) and `sim/01-reversi-accel-wave-tb.v` (the waveform of Fig. 2). Lint is run after copying the files to the module names
(Verilator complains when the file name and module name differ).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, the three circuits) | 0 warnings | 0 | Agrees |
| Starting position | `legal` = `0x0000102004080000`, d3 (19), 1 flipped, 5 clocks | same | Agrees |
| 1000 random games | 62 364 positions, flip 3 991 296 times, 0 differences, longest 24 clocks | same, PASS | Agrees |
| perft 1–8 | 4, 12, 56, 244, 1 396, 8 200, 55 092, 390 216 | same in the circuit and the reference implementation. Also the same as OEIS A124004 | Agrees |
| Waveform of Fig. 2 | `cand` 41, 42, 59, 61, 63, `best` 41→42→63, `done` at 85 µs | same table in iverilog and Verilator (`--binary --timing`), PASS: best=h8 gain=2 | Agrees |
| Synthesis `legal_bb` (0.33 / 0.70+16) | LUT 867 / 1 246 | LUT1 437 + LUT2 55 + LUT3 40 + LUT4 335 / 492 + 223 + 208 + 323 | Agrees |
| Synthesis `flip_calc` | LUT 5 691 / 5 568 | 4 111 + 206 + 318 + 1 056 / 3 183 + 536 + 555 + 1 294 | Agrees |
| Synthesis `reversi_accel` | LUT 8 887 / 5 686, FF 79, ALU 75 | 4 960 + 526 + 1 015 + 2 386 / 1 443 + 747 + 1 390 + 2 106, DFFR 2 + DFFRE 77, ALU 75 (both versions) | Agrees |

Not checked: place-and-route and the maximum frequency, and behavior on a real FPGA. 12-2 runs this circuit on the Soft-FPGA of the Pico 2.

## Sources

Original work. The way of holding the board in 64 bits and shifting it in 8 directions to get legal moves and flipped discs (the masks clearing columns a and h, the 6-stage walk) was written after reading
`rtl/legal_bb.v` and `rtl/flip_calc.v` of [tommie-jp/Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi) (MIT License),
and rewritten using `for` and functions. The sequential circuit that checks the best move one at a time and the scoring rule were added in this exercise.

- Order of board indexes (a1 = 0, row-major): §8 of [tommie-jp/reversi-uart-protocol](https://github.com/tommie-jp/reversi-uart-protocol) (CC BY 4.0)
- perft numbers: [OEIS A124004](https://oeis.org/A124004) (number of move sequences in Reversi up to move n)
