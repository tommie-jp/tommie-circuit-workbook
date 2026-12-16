---
book: fpga
chapter: 6
id: 6-5
title: State encoding — binary, one-hot, Gray
tier: 100
source: 自作
board: —
device: SIM
ja: e31e7725cbe8cf2a11074d10aa461c8e693b504a
---

# 6-5 State encoding — binary, one-hot, Gray

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs only in Verilator on a PC, so there is nothing to build.

6-1 and 6-4 assigned 3-bit numbers to the states `S0`–`S4` with `localparam`.
This assignment is called the **state encoding**. With the same state diagram, a different encoding changes the number of registers, the next-state logic and the output logic.

This exercise writes the Moore machine of 6-4 (5 states, the state diagram is Fig. 1 of 6-4) with three encodings and compares three things.

- That the behavior is the same (a 100,000-bit test)
- How many times the bits of the state register toggle (a count from the simulation)
- The size of the synthesized circuit (the FF and LUT counts from yosys, moved to 6-20)

## The three encodings

| State | Binary (3 bits) | One-hot (5 bits) | Gray (3 bits) |
| --- | --- | --- | --- |
| S0 | 000 | 00001 | 000 |
| S1 | 001 | 00010 | 001 |
| S2 | 010 | 00100 | 011 |
| S3 | 011 | 01000 | 010 |
| S4 | 100 | 10000 | 110 |

- Binary: number the states in order from 0. The fewest bits (3 bits for 5 states)
- One-hot: one bit per state. Only the bit of the present state is 1. As many bits as states
- Gray: a code in which neighbors in numbering order differ in only one bit (shift the binary number one bit right and take the exclusive OR)

To test "in this state", binary and Gray compare all 3 bits, while one-hot only needs to look at 1 bit.
So one-hot uses more flip-flops but tends to make the combinational logic smaller.

## Verilog

### seq_enc.v — choosing the encoding with `ENC`

The only change from `seq_moore.v` of 6-4 is how the state constants are made. The `case` and the output logic are the same.

```verilog
// Detects the sequence 1011 (Moore machine, the same 5 states as 6-4). ENC selects the state encoding.
//   ENC = 0: binary (000 001 010 011 100)
//   ENC = 1: one-hot (00001 00010 00100 01000 10000)
//   ENC = 2: Gray (000 001 011 010 110)
module seq_enc #(
    parameter ENC = 0
) (
    input        clk,
    input        rst,
    input        din,
    output       detect,
    output [4:0] state       // contents of the state register (upper bits padded with 0)
);
    localparam integer SW = (ENC == 1) ? 5 : 3;   // width of the state register

    // code of the i-th state (lower 5 bits; a code of width SW uses the lower SW bits)
    function [4:0] code(input integer i);
        case (ENC)
            1:       code = 5'b00001 << i;
            2:       code = i[4:0] ^ (i[4:0] >> 1);
            default: code = i[4:0];
        endcase
    endfunction

    localparam [4:0] C0 = code(0), C1 = code(1), C2 = code(2), C3 = code(3), C4 = code(4);
    localparam [SW-1:0] S0 = C0[SW-1:0],   // no clue
                        S1 = C1[SW-1:0],   // latest bit is 1
                        S2 = C2[SW-1:0],   // latest bits are 10
                        S3 = C3[SW-1:0],   // latest bits are 101
                        S4 = C4[SW-1:0];   // latest bits are 1011 (detected)

    reg [SW-1:0] st;
    reg [SW-1:0] next;

    always @(posedge clk)
        if (rst) st <= S0;
        else     st <= next;

    always @(*) begin
        next = st;
        case (st)
            S0:      next = din ? S1 : S0;
            S1:      next = din ? S1 : S2;
            S2:      next = din ? S3 : S0;
            S3:      next = din ? S4 : S2;
            S4:      next = din ? S1 : S2;
            default: next = S0;          // fall into an undefined code: go back to S0
        endcase
    end

    assign detect = (st == S4);
    assign state  = {{(5 - SW){1'b0}}, st};
endmodule
```

- `code(i)` returns the code of the `i`-th state. `ENC` = 1 gives one-hot, 2 gives Gray, anything else binary
- The width of the state register `SW` is 5 only for one-hot and 3 for the others. `localparam [SW-1:0]` makes the widths match for use in the `case`
- `next = st;` and `default` from 6-1 stay. The `default` line goes back to S0 when the machine falls into an undefined code

Verilator lint passes all three encodings without warnings (`verilator --lint-only -Wall -GENC=0 seq_enc.v`, `-GENC=1`, `-GENC=2`, checked).

### seq_onehot.v — writing it the one-hot way

`ENC = 1` in `seq_enc.v` still compares the state with all 5 bits.
For one-hot, writing directly "the condition for this bit to become 1 next" gives a smaller circuit.

```verilog
// Detects the sequence 1011 (Moore machine), written the one-hot way.
// One bit per state name; write directly "the condition for this bit to become 1 next"
module seq_onehot (
    input        clk,
    input        rst,
    input        din,
    output       detect,
    output [4:0] state
);
    // st[0] = S0 no clue, st[1] = S1 latest bit 1, st[2] = S2 latest bits 10,
    // st[3] = S3 latest bits 101, st[4] = S4 latest bits 1011 (detected)
    reg [4:0] st;

    wire [4:0] next;
    assign next[0] = ~din & (st[0] | st[2]);          // 0 arrived in S0 or S2
    assign next[1] =  din & (st[0] | st[1] | st[4]);  // 1 arrived in S0, S1 or S4
    assign next[2] = ~din & (st[1] | st[3] | st[4]);  // 0 arrived in S1, S3 or S4
    assign next[3] =  din & st[2];                    // 1 arrived in S2
    assign next[4] =  din & st[3];                    // 1 arrived in S3

    always @(posedge clk)
        if (rst) st <= 5'b00001;
        else     st <= next;

    assign detect = st[4];
    assign state  = st;
endmodule
```

- The states `S0`–`S4` correspond to `st[0]`–`st[4]`. For example, `next[3]` (becoming S3) is true only when the machine is in S2 and a `1` arrives
- `detect` just reads `st[4]` and needs no comparison
- There is no `default`. A code with two or more bits set in `st` stays as it is (see "Recovering from a broken code" below)

Verilator lint passes without warnings (`verilator --lint-only -Wall seq_onehot.v`, checked).

## Test — running the four circuits with the same input

Run binary, one-hot and Gray (`seq_enc`) and `seq_onehot` with the same 100,000 random bits. Count three things.

- Whether the detection agrees with the reference (whether the latest 4 bits are `1011`, delayed by one clock)
- The number of clocks on which the state changed, and how many state register bits toggled then
- What happens after an undefined code is forced in

```verilog
// Runs binary, one-hot and Gray with the same 100,000 input bits.
// Checks that detection agrees with the reference (latest 4 bits) and counts how often the state register bits changed.
// Finally forces in one undefined code and watches it return to S0 on the next clock
module tb_enc;
    reg clk;
    reg rst;
    reg din;
    wire d0, d1, d2, d3;
    wire [4:0] s0, s1, s2, s3;

    seq_enc #(.ENC(0)) u0 (.clk(clk), .rst(rst), .din(din), .detect(d0), .state(s0));
    seq_enc #(.ENC(1)) u1 (.clk(clk), .rst(rst), .din(din), .detect(d1), .state(s1));
    seq_enc #(.ENC(2)) u2 (.clk(clk), .rst(rst), .din(din), .detect(d2), .state(s2));
    seq_onehot u3 (.clk(clk), .rst(rst), .din(din), .detect(d3), .state(s3));

    initial clk = 1'b0;
    always #5 clk = ~clk;

    reg [3:0] hist;
    reg       ref_moore;
    reg [4:0] p0, p1, p2, p3;
    integer   k, cyc, bad, flips0, flips1, flips2, flips3, moves0, moves1, moves2, moves3;

    function integer popcount(input [4:0] v);
        integer k;
        begin
            popcount = 0;
            for (k = 0; k < 5; k = k + 1) popcount = popcount + {31'd0, v[k]};
        end
    endfunction

    initial begin
        rst = 1'b1; din = 1'b0; hist = 4'b0; ref_moore = 1'b0;
        cyc = 0; bad = 0; flips0 = 0; flips1 = 0; flips2 = 0; flips3 = 0; moves0 = 0; moves1 = 0; moves2 = 0; moves3 = 0;
        repeat (2) @(posedge clk);
        #1 rst = 1'b0;
        p0 = s0; p1 = s1; p2 = s2; p3 = s3;
        repeat (100000) begin
            din = ($random & 1) != 0;
            hist = {hist[2:0], din};
            @(posedge clk);
            #1;
            // din was taken in on this rising edge; detection shows in the state one clock later
            ref_moore = (hist == 4'b1011);
            if (d0 !== ref_moore || d1 !== ref_moore || d2 !== ref_moore || d3 !== ref_moore) bad = bad + 1;
            flips0 = flips0 + popcount(s0 ^ p0); if (s0 != p0) moves0 = moves0 + 1;
            flips1 = flips1 + popcount(s1 ^ p1); if (s1 != p1) moves1 = moves1 + 1;
            flips2 = flips2 + popcount(s2 ^ p2); if (s2 != p2) moves2 = moves2 + 1;
            flips3 = flips3 + popcount(s3 ^ p3); if (s3 != p3) moves3 = moves3 + 1;
            p0 = s0; p1 = s1; p2 = s2; p3 = s3;
            cyc = cyc + 1;
        end
        $display("bits %0d, mismatches with reference %0d", cyc, bad);
        $display("            width  state moves  bit flips  flips/move");
        $display("binary      %0d      %0d        %0d      %0.3f", 3, moves0, flips0, flips0 * 1.0 / moves0);
        $display("one-hot     %0d      %0d        %0d      %0.3f", 5, moves1, flips1, flips1 * 1.0 / moves1);
        $display("gray        %0d      %0d        %0d      %0.3f", 3, moves2, flips2, flips2 * 1.0 / moves2);
        $display("onehot-2   %0d      %0d        %0d      %0.3f", 5, moves3, flips3, flips3 * 1.0 / moves3);
        if (bad == 0) $display("PASS"); else $display("FAIL");

        // force in undefined codes (as if a cosmic ray or a supply glitch corrupted the state register)
        din = 1'b0;
        u0.st = 3'd7;      // binary 111
        u1.st = 5'b00011;  // one-hot with two bits set
        u2.st = 3'd5;      // Gray 101
        u3.st = 5'b00011;  // two bits set in the one-hot-style version too
        #1;
        $display("forced:   binary %b  one-hot %b  gray %b  onehot-2 %b", u0.st, u1.st, u2.st, u3.st);
        for (k = 0; k < 5; k = k + 1) begin
            @(posedge clk); #1;
            $display("clk +%0d:  binary %b  one-hot %b  gray %b  onehot-2 %b", k + 1, u0.st, u1.st, u2.st, u3.st);
            din = ($random & 1) != 0;
        end
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_enc tb_enc.v seq_enc.v seq_onehot.v
./obj_dir/Vtb_enc
```

```text
bits 100000, mismatches with reference 0
            width  state moves  bit flips  flips/move
binary      3      72090        106657      1.479
one-hot     5      72090        144180      2.000
gray        3      72090        94049      1.305
onehot-2   5      72090        144180      2.000
PASS
forced:   binary 111  one-hot 00011  gray 101  onehot-2 00011
clk +1:  binary 000  one-hot 00001  gray 000  onehot-2 00101
clk +2:  binary 001  one-hot 00010  gray 001  onehot-2 01010
clk +3:  binary 001  one-hot 00010  gray 001  onehot-2 10010
clk +4:  binary 001  one-hot 00010  gray 001  onehot-2 00010
clk +5:  binary 010  one-hot 00100  gray 011  onehot-2 00100
```

(Run with Verilator 5.042. The input after the forcing is random.)

- All four have 0 mismatches with the reference. Changing the encoding does not change the behavior seen from outside
- The state changed on 72090 clocks with every encoding. One-hot always toggles 2 bits per change (the 1 of the old state clears and the 1 of the new state sets). Binary and Gray toggle 1 to 3 bits depending on the transition, and their average is below 2
- Gray toggles fewer bits than binary. But this state diagram has arrows between states that are not neighbors in numbering order, such as S0 → S2 and S4 → S1. Gray guarantees one bit only between neighbors

The FF and LUT counts synthesized with yosys are in 6-20.

## Recovering from a broken code

The state register can hold combinations that are not defined codes (3 for binary and Gray, because 5 states are packed into 3 bits; 27 for one-hot, all 5-bit values except the 5 with exactly one bit set).
If a supply glitch or a cosmic ray corrupts the state register, it can land there. The test forced an undefined code into each.

| Encoding | Value forced in | Next clock | Afterwards |
| --- | --- | --- | --- |
| Binary | 111 | 000 (back to S0) | follows the input |
| One-hot (`seq_enc`) | 00011 | 00001 (back to S0) | follows the input |
| Gray | 101 | 000 (back to S0) | follows the input |
| One-hot style (`seq_onehot`) | 00011 | 00101 (still 2 bits) | 00010 after 4 clocks (back to 1 bit) |

- The three `seq_enc` versions return to S0 on the next clock through the `default` line. One-hot (`seq_enc`) also compares all 5 bits, so it falls into `default`
- In `seq_onehot`, which has no `default`, a code with 2 bits set moves along with the input with 2 bits still set,
  and returns to 1 bit when the two ones merge into the same state. With this input it recovered in 4 clocks, but **there is no guarantee that it recovers; it depends on the input**.
  To recover for sure, add a circuit that checks that exactly one bit is set
- Recovery from undefined states is covered in 6-11

## Simulated waveforms

With the same input as 6-4 (24 clocks), the state registers of the three encodings are shown side by side. Nominal scale of 1 ms per clock.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/05-state-encoding.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Same input, different state bits per code
device: generic
window: 24ms
signals:
  CLK: clock 1kHz
  B2: edges 0s=0 5ms=1 6ms=0 8ms=1 9ms=0 21ms=1 22ms=0
  B1: edges 0s=0 3ms=1 5ms=0 6ms=1 8ms=0 9ms=1 10ms=0 13ms=1 16ms=0 19ms=1 21ms=0 22ms=1
  B0: edges 0s=0 2ms=1 3ms=0 4ms=1 5ms=0 7ms=1 8ms=0 11ms=1 13ms=0 14ms=1 15ms=0 18ms=1 19ms=0 20ms=1 21ms=0 23ms=1
  H4: edges 0s=0 5ms=1 6ms=0 8ms=1 9ms=0 21ms=1 22ms=0
  H3: edges 0s=0 4ms=1 5ms=0 7ms=1 8ms=0 14ms=1 15ms=0 20ms=1 21ms=0 23ms=1
  H2: edges 0s=0 3ms=1 4ms=0 6ms=1 7ms=0 9ms=1 10ms=0 13ms=1 14ms=0 15ms=1 16ms=0 19ms=1 20ms=0 22ms=1 23ms=0
  H1: edges 0s=0 2ms=1 3ms=0 11ms=1 13ms=0 18ms=1 19ms=0
  H0: edges 0s=1 2ms=0 10ms=1 11ms=0 16ms=1 18ms=0
  G2: edges 0s=0 5ms=1 6ms=0 8ms=1 9ms=0 21ms=1 22ms=0
  G1: edges 0s=0 3ms=1 10ms=0 13ms=1 16ms=0 19ms=1
  G0: edges 0s=0 2ms=1 4ms=0 6ms=1 7ms=0 9ms=1 10ms=0 11ms=1 14ms=0 15ms=1 16ms=0 18ms=1 20ms=0 22ms=1 23ms=0
buses:
  Binary: B2 B1 B0 bin
  Gray: G2 G1 G0 bin
cursors: [4.5ms, 5.5ms]
trigger: CLK rising at 0s
```

</details>

- X1 (4.5 ms) is S3 and X2 (5.5 ms) is S4. Binary goes from `011` to `100`, toggling 3 bits. Gray goes from `010` to `110`, 1 bit, and one-hot toggles 2 bits: `H3` falls and `H4` rises
- The state changed on 20 of the 24 clocks. The number of bits that toggled in this window is binary 32, one-hot 40, Gray 25

## Values to check

Values obtained by actually running Verilator (5.042) and yosys (0.70+16) on a PC.

| Measure | Value |
| --- | --- |
| lint (`-Wall`) | 0 warnings for all four |
| 100,000-bit test | 0 mismatches with the reference for all four |
| Clocks on which the state changed | 72090 (the same for every encoding) |
| Bits toggled per change | binary 1.479, Gray 1.305, one-hot 2.000 |
| Undefined code forced in | the three `seq_enc` versions return to S0 on the next clock. `seq_onehot` moves with 2 bits set and returns to 1 bit after 4 clocks |

## Verification by simulation

The text's `seq_enc.v`, `seq_onehot.v` and the test `tb_enc` were extracted and rerun with Verilator 5.042. The synthesis (yosys) is checked in 6-20. The originals are `sim/05-state-encoding.v`, `sim/05-state-encoding-onehot.v` and `sim/05-state-encoding-tb.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `-GENC=0/1/2`, `seq_onehot`) | no warnings for all four | 0 warnings | Agrees |
| 100,000-bit test | 0 mismatches with the reference, `PASS` | 0, `PASS` | Agrees |
| Clocks on which the state changed | 72090 | 72090 | Agrees |
| Bits toggled / change | binary 1.479, one-hot 2.000, Gray 1.305 (totals 106657, 144180, 94049) | the same | Agrees |
| Undefined code forced in | the three `seq_enc` versions return to S0 on the next clock, `seq_onehot` returns to 1 bit after 4 clocks | as in the table (after 1 clock 000, 00001, 000; `seq_onehot` 00101 → 01010 → 10010 → 00010) | Agrees |

## Sources

Original work. One-hot encoding and writing directly "the condition for this bit to become 1 next" are common practice in digital circuit design.
The Gray code follows the definition: shift the binary number one bit right and take the exclusive OR.
The Verilog is based on `seq_moore.v` of 6-4.

See also: [One-hot (Wikipedia)](https://en.wikipedia.org/wiki/One-hot), [Gray code (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/グレイコード)
