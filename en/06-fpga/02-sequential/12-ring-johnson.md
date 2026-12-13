---
book: fpga
chapter: 2
id: 2-12
title: Ring counter and Johnson counter
tier: 200
source: 自作
board: —
device: SIM
ja: ba9b612e61ffd4da89d36995f896589915b708e8
---

# 2-12 Ring counter and Johnson counter

Feed the last stage of the shift register of 2-6 back into the first stage and it becomes a ring. Put a single 1 inside, and the 1 moves to the next stage every clock;
with 4 stages it is back where it started after 4 clocks. This is a **ring counter**. At any time exactly one bit is 1 (one-hot),
so no decoder is needed to read the state. The 4 lines that select the digit in the multiplexed display of 2-15 (`dig`) have the same form: only one is 1, and it moves in turn.
2-15 made them by decoding the binary `pos`, but with a ring counter the FF outputs are `dig` directly.

Put one NOT in the line that feeds back and it becomes a **Johnson counter** (a twisted ring). Ones fill in from the left, and when all are 1, zeros fill in.
With 4 stages it goes round 8 states. Compared with the binary counter of 2-4 (16 states with 4 stages), it has half as many states and twice as many as the ring counter.

| Way of counting | States with 4 FFs | Gate to read one state | Bits that change per clock |
| --- | --- | --- | --- |
| Binary counter (2-4) | 16 | 4-input AND | 1–4 |
| Ring counter | 4 | none (the bit itself) | 2 |
| Johnson counter | 8 | 2-input AND | 1 |

The third column is the key point: every state can be read with a 2-input gate, so the reading circuit is shallow. The fourth column leads to the Gray code of 2-14.

The trouble is the **unused states**. 4 bits have 16 values; the ring counter uses only 4 and the Johnson counter only 8.
If it enters one of the other values right after power-up or because of noise, it never gets out. In this exercise it is put into an unused state on purpose to check this,
and a form that recovers by itself (`ring4_fix`) is also written.

Nothing is built in this exercise, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/circuit/12-ring-johnson-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Ring counter. Q3 goes back to D0. Reset puts in 0001
parts:
  CLK: port 2,8
  U1:
    type: ic3
    at: 6,5
    label: D-FF
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 14,5
    label: D-FF
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 22,5
    label: D-FF
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 30,5
    label: D-FF
    pins: [D, CLK, Q]
  Q0: port 10,3
  Q1: port 18,3
  Q2: port 26,3
  Q3: port 37,5
wires:
  - 2,8 -- 6,8 -- U1.CLK
  - 6,8 -- 14,8 -- U2.CLK
  - 14,8 -- 22,8 -- U3.CLK
  - 22,8 -- 30,8 -- U4.CLK
  - U1.Q -- 10,5
  - 10,5 -- U2.D
  - U2.Q -- 18,5
  - 18,5 -- U3.D
  - U3.Q -- 26,5
  - 26,5 -- U4.D
  - 10,5 -- 10,3
  - 18,5 -- 18,3
  - 26,5 -- 26,3
  - U4.Q -- 34,5
  - 34,5 -- 37,5
  - 34,5 -- 34,1 -- 3,1 -- 3,5
  - 3,5 -- U1.D
style:
  pitch: 1.2
```

</details>

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/circuit/12-ring-johnson-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Johnson counter. NOT Q3 goes to D0. Starts at 0000
parts:
  CLK: port 2,8
  U1:
    type: ic3
    at: 6,5
    label: D-FF
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 14,5
    label: D-FF
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 22,5
    label: D-FF
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 30,5
    label: D-FF
    pins: [D, CLK, Q]
  G1: not 18,1 r180
  Q0: port 10,3
  Q1: port 18,3
  Q2: port 26,3
  Q3: port 37,5
wires:
  - 2,8 -- 6,8 -- U1.CLK
  - 6,8 -- 14,8 -- U2.CLK
  - 14,8 -- 22,8 -- U3.CLK
  - 22,8 -- 30,8 -- U4.CLK
  - U1.Q -- 10,5
  - 10,5 -- U2.D
  - U2.Q -- 18,5
  - 18,5 -- U3.D
  - U3.Q -- 26,5
  - 26,5 -- U4.D
  - 10,5 -- 10,3
  - 18,5 -- 18,3
  - 26,5 -- 26,3
  - U4.Q -- 34,5
  - 34,5 -- 37,5
  - 34,5 -- 34,1 -- G1.in
  - G1.out -- 3,1 -- 3,5
  - 3,5 -- U1.D
style:
  pitch: 1.2
```

</details>

The only difference between Fig. 1 and Fig. 2 is the NOT (G1) on the line running back along the top. Both are drawn without the reset and without `load`, which puts in values for the test.

## Verilog

```verilog
// Ring counter: a single 1 goes round (4 states with 4 FFs)
module ring4 (
    input        clk,
    input        rst,
    input        load,
    input  [3:0] d,
    output [3:0] q
);
    reg [3:0] r;

    assign q = r;

    always @(posedge clk)
        if (rst)       r <= 4'b0001;            // start with a single 1
        else if (load) r <= d;
        else           r <= {r[2:0], r[3]};     // the top bit goes back to the bottom
endmodule

// Johnson counter: the top bit goes back inverted (8 states with 4 FFs)
module johnson4 (
    input        clk,
    input        rst,
    input        load,
    input  [3:0] d,
    output [3:0] q,
    output [7:0] s      // s[k] = state k (read with a 2-input AND)
);
    reg [3:0] r;

    assign q = r;

    always @(posedge clk)
        if (rst)       r <= 4'b0000;
        else if (load) r <= d;
        else           r <= {r[2:0], ~r[3]};

    assign s[0] = ~r[3] & ~r[0];   // 0000
    assign s[1] =  r[0] & ~r[1];   // 0001
    // ... s[2] to s[6] are also ANDs of two neighboring bits (sim/12-ring-johnson.v)
    assign s[7] =  r[3] & ~r[2];   // 1000
endmodule
```

- The only change from `{r[2:0], din}` of 2-6 is that `din` became `r[3]` (ring) or `~r[3]` (Johnson)
- `load` and `d` are inputs for the test that imitate entering an unused state. A real circuit does not need them
- Each of the 8 states of the Johnson counter has exactly one boundary between ones and zeros. The two bits on either side of the boundary decide the state, so `s[k]` is a 2-input AND

The self-recovering ring counter changes only the value put into the lowest bit.

```verilog
        else           r <= {r[2:0], (r[2:0] == 3'b000)};   // ring4_fix
```

It puts in a 1 only when the lower 3 bits are all 0, and a 0 otherwise. In the 4 correct states it goes round like `ring4` (0001 after 1000),
and even with two or more ones, each 0 that enters pushes the ones up and out.

## Run it

```verilog
// tb_ring_johnson.v
module tb_ring_johnson;
    reg        clk;
    reg        rst;
    reg        load;
    reg  [3:0] d;
    wire [3:0] q_ring;
    wire [3:0] q_fix;
    wire [3:0] q_john;
    wire [7:0] s_john;

    ring4     u_ring (.clk(clk), .rst(rst), .load(load), .d(d), .q(q_ring));
    ring4_fix u_fix  (.clk(clk), .rst(rst), .load(load), .d(d), .q(q_fix));
    johnson4  u_john (.clk(clk), .rst(rst), .load(load), .d(d), .q(q_john), .s(s_john));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    // 1 us after the rising edge, print the three values on one line
    task show(input integer n);
        begin
            repeat (n) begin
                @(posedge clk); #1;
                $display("t=%0t ring=%b fix=%b john=%b s=%b", $time, q_ring, q_fix, q_john, s_john);
            end
        end
    endtask

    // put the unused state v in for one clock
    task inject(input [3:0] v);
        begin
            load = 1; d = v;
            @(posedge clk); #1;
            load = 0;
            $display("-- load %b: ring=%b fix=%b john=%b", v, q_ring, q_fix, q_john);
        end
    endtask

    initial begin
        $dumpfile("ring_johnson.vcd");
        $dumpvars(0, tb_ring_johnson);
        rst = 1; load = 0; d = 4'b0000;
        #12 rst = 0;                      // 12 us: release before the rising edge (15)
        $display("-- reset: ring=%b john=%b", q_ring, q_john);
        show(9);
        inject(4'b0110);  show(5);
        inject(4'b0000);  show(4);
        inject(4'b0101);  show(8);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module ring4 ring_johnson.v      # likewise for ring4_fix and johnson4
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_ring_johnson ring_johnson.v tb_ring_johnson.v
./obj_dir/Vtb_ring_johnson
```

The three modules are in one file, so `/* verilator lint_off DECLFILENAME */` (which turns off the warning that the file name and module name differ) is written at the top of the file.
Lint gave 0 warnings for all three. The start of the output (the 9 clocks after the reset is released) is as follows.

```text
-- reset: ring=0001 john=0000
t=16000 ring=0010 fix=0010 john=0001 s=00000010
t=26000 ring=0100 fix=0100 john=0011 s=00000100
t=36000 ring=1000 fix=1000 john=0111 s=00001000
t=46000 ring=0001 fix=0001 john=1111 s=00010000
t=56000 ring=0010 fix=0010 john=1110 s=00100000
t=66000 ring=0100 fix=0100 john=1100 s=01000000
t=76000 ring=1000 fix=1000 john=1000 s=10000000
t=86000 ring=0001 fix=0001 john=0000 s=00000001
t=96000 ring=0010 fix=0010 john=0001 s=00000010
```

`t=` is printed in ns (16000 is 16 µs). In `s` only one bit is 1, and its position moves up by one each time.

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/12-ring-johnson.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Ring R cycles in 4 clocks, Johnson J in 8
device: generic
time: 10us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0
  R0: edges 0s=0 5us=1 15us=0 45us=1 55us=0 85us=1 95us=0
  R1: edges 0s=0 15us=1 25us=0 55us=1 65us=0 95us=1
  R2: edges 0s=0 25us=1 35us=0 65us=1 75us=0
  R3: edges 0s=0 35us=1 45us=0 75us=1 85us=0
  J0: edges 0s=0 15us=1 55us=0 95us=1
  J1: edges 0s=0 25us=1 65us=0
  J2: edges 0s=0 35us=1 75us=0
  J3: edges 0s=0 45us=1 85us=0
  S4: edges 0s=0 45us=1 55us=0
buses:
  Ring: R3..R0 bin
  John: J3..J0 bin
cursors: [40us, 80us]
```

</details>

R0 becomes 1 at 5 µs because 0001 is loaded at the first rising edge during the reset (Verilator sets values before the reset to 0, 2-18).

## Values to check (values obtained by running the simulation)

| Item | Ring counter | Johnson counter |
| --- | --- | --- |
| Clocks per cycle | 4 (40 µs) | 8 (80 µs) |
| How long one bit is 1 | 1 clock (10 µs), once every 4 clocks | 4 clocks (40 µs), once every 8 clocks. Duty cycle 50 % |
| Bits that change per clock | 2 (the 1 moves to the next bit) | 1 |

- Cursor X1 = 40 µs shows Ring = 0b1000, John = 0b0111, and X2 = 80 µs shows Ring = 0b1000, John = 0b1000. The ring went round once in the 4 clocks from X1 to X2
- Each bit of the Johnson counter is a square wave with a 50 % duty cycle at the clock divided by 8. J0–J3 are each shifted by one clock
- S4 is 1 only for the one clock from 45 to 55 µs. One 2-input AND (`r[3] & r[0]`) read 1111

Outputs after putting in an unused state (values after `load`).

| Value put in | `ring4` | `ring4_fix` | `johnson4` |
| --- | --- | --- | --- |
| 0110 | 0110 → 1100 → 1001 → 0011 → 0110 (keeps going round with two ones) | 0110 → 1100 → 1000 → 0001 (back in 3 clocks) | (enters the same ring as 0101 below) 0110 → 1101 → 1010 → 0100 → 1001 → 0010 |
| 0000 | stays 0000 (stops) | 0000 → 0001 (back in 1 clock) | 0000 → 0001 → 0011 (the correct ring) |
| 0101 | 0101 ↔ 1010 (goes round in 2 clocks) | 0101 → 0100 → 1000 → 0001 (back in 3 clocks) | 0101 → 1011 → 0110 → 1101 → 1010 → 0100 → 1001 → 0010 → 0101 (another ring of 8 clocks) |

- `ring4` keeps going round with the number of ones it was given. With no 1 it stops; with two, two ones go round. Only a reset brings it back
- The 16 values of `johnson4` split into the ring of the 8 correct states and a ring of the 8 unused states. Once it enters the unused ring (0101 back to 0101 in 8 clocks), it never gets out
- The ANDs of `s` also fire in the states of the unused ring. At 0101, `s` = 01001010, with three bits at 1 at the same time. The reading circuit misbehaves
- There are two remedies: always start from a correct state with a reset (2-3), and, like `ring4_fix`, write the next-state equation so that it recovers from unused states (6-11)

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall` for each module). The circuit is in `sim/12-ring-johnson.v` and the testbench in `sim/12-ring-johnson-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (3 modules) | 0 warnings | 0 warnings for all three | Agrees |
| 9 clocks after the reset | ring period 4, john period 8, `s` one bit at a time | as in the output above | Agrees |
| Waveforms of Fig. 3 | `edges` of R0–R3, J0–J3, S4 | match the VCD | Agrees |
| After putting in 0110 | ring goes round with two ones, fix reaches 0001 in 3 clocks | `ring=1001` `fix=1000` (126 µs), `fix=0001` (136 µs) | Agrees |
| After putting in 0000 | ring stops, fix reaches 0001 in 1 clock | `ring=0000` for all 4 clocks, `fix=0001` at 176 µs | Agrees |
| After putting in 0101 | john is back at 0101 after 8 clocks | `john=0101` at 296 µs | Agrees |
| Connections of Fig. 1 and Fig. 2 | a ring of 4 D-FFs; in Fig. 2 Q3 goes through a NOT to D0 | matches the netlist | Agrees |

## Sources

Original work.

See also: [Ring counter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/リングカウンタ), [Ring counter (Wikipedia)](https://en.wikipedia.org/wiki/Ring_counter)
