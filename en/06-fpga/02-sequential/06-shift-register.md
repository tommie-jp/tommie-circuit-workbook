---
book: fpga
chapter: 2
id: 2-6
title: Shift register
tier: 50
source: 自作
device: SIM
ja: 23808fd25276e07b943435ef0ed45303b27aa535
---

# 2-6 Shift register

Connect D-FFs in a row and feed the Q of each stage into the D of the next. Then, at each rising edge of the clock, the contents move one stage over.
This is a **shift register**. A 1 put into the first stage moves Q0 → Q1 → Q2 → Q3, one stage per clock, and disappears after the last stage.

Just by feeding in one bit at a time (serial input), you get all 4 bits together. The other way round, it can also send 4 bits out one bit at a time.
It is the basis of serial communication (UART, SPI), and the UART transmitter of 7-1 uses it.

Nothing is built in this exercise, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/circuit/06-shift-register.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 4-stage shift register. Q3 is DIN of 4 clocks ago
parts:
  DIN: port 2,5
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
  Q0: port 10,2
  Q1: port 18,2
  Q2: port 26,2
  Q3: port 34,5
wires:
  - 2,5 -- U1.D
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
  - 10,5 -- 10,2
  - 18,5 -- 18,2
  - 26,5 -- 26,2
  - U4.Q -- 34,5
style:
  pitch: 1.2
```

</details>

Fig. 1 is drawn without the reset. In the Verilog, all 4 stages become 0 when `rst` is 1 (an AND sits in front of the D of each stage, 2-3).

## Verilog

```verilog
module shift4 (
    input        clk,
    input        rst,
    input        din,
    output [3:0] q
);
    reg [3:0] r;

    assign q = r;

    always @(posedge clk)
        if (rst) r <= 4'b0000;
        else     r <= {r[2:0], din};
endmodule
```

- `{r[2:0], din}` is the 4 bits made by placing `din` to the right of the lower 3 bits of `r` (concatenation, 1-3).
  `r[3]` is dropped, `r[2:0]` moves up by one, and `din` enters the lowest bit
- One line describes 4 flip-flops. Because it uses `<=`, all 4 see the values from just before the same rising edge (2-2).
  This is the "each stage one step behind" of 2-2 written in one line

## Run it

```verilog
module tb_shift4;
    reg clk;
    reg rst;
    reg din;
    wire [3:0] q;

    shift4 u (.clk(clk), .rst(rst), .din(din), .q(q));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    initial begin
        $dumpfile("shift4.vcd");
        $dumpvars(0, tb_shift4);
        rst = 1; din = 0;
        #12 rst = 0;         // 12 us: release the reset
        #8  din = 1;         // 20 us: give a 1 before the rising edge (25)
        #10 din = 0;         // 30 us: back to 0 after only one clock
        #100 $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall shift4.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_shift4 shift4.v tb_shift4.v
./obj_dir/Vtb_shift4
```

The testbench sets `din` to 1 for one clock only (it goes up at 20 µs and back at 30 µs, so only the rising edge at 25 µs catches it).

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/06-shift-register.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 The 1 on DIN moves one stage per clock
device: generic
time: 10us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0
  DIN: edges 0s=0 20us=1 30us=0
  Q0:  edges 0s=0 25us=1 35us=0
  Q1:  edges 0s=0 35us=1 45us=0
  Q2:  edges 0s=0 45us=1 55us=0
  Q3:  edges 0s=0 55us=1 65us=0
buses:
  Q: Q3..Q0 bin
cursors: [40us, 60us]
```

</details>

## Values to check (values obtained by running the simulation)

| Rising edge | `q` (Q3 Q2 Q1 Q0) | Stage holding the 1 |
| --- | --- | --- |
| 25 µs | 0001 | Q0 |
| 35 µs | 0010 | Q1 |
| 45 µs | 0100 | Q2 |
| 55 µs | 1000 | Q3 |
| 65 µs | 0000 | (gone) |

- The 1 moves one stage per clock. Cursor X1 = 40 µs shows Q = 0b0010 and X2 = 60 µs shows Q = 0b1000
- With 4 stages, the 1 reaches Q3 after 4 clocks and disappears after 5 clocks
- Give `din` a sequence of ones and zeros and the sequence flows unchanged from Q0 to Q3. The input from 4 clocks earlier appears on Q3 (a delay of 4 clocks)

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/06-shift-register.v` and the testbench in `sim/06-shift-register-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | 0 warnings | 0 warnings | Agrees |
| How the 1 moves | Q0 at 25 µs, Q1 at 35 µs, Q2 at 45 µs, Q3 at 55 µs, gone at 65 µs | Same (CLK, DIN and Q0–Q3 match the `edges` of Fig. 2) | Agrees |
| Q at the cursors | 0b0010 at 40 µs, 0b1000 at 60 µs | Same | Agrees |
| Connections of Fig. 1 | 4 D-FFs in series, common CLK | matches the netlist | Agrees |

## Sources

Original work. The concatenation `{ }` style follows the section on the concatenation operator in IEEE 1364-2005 (Verilog).

See also: [Shift register (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/シフトレジスタ)
