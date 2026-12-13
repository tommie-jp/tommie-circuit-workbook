---
book: fpga
chapter: 6
id: 6-9
title: Vending machine
tier: 200
source: 自作
board: —
device: WEB
ja: acae8a870b07dbc35428c91a2bd2dc698f8df3a5
---

# 6-9 Vending machine

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs on soft-fpga in the browser, so there is nothing to build.

Write, as a state machine, the control of a vending machine that sells a single drink for 150 yen.
It takes 10, 50 and 100 yen coins, gives one drink when the total reaches 150 yen, and returns the change in 50 and 10 yen coins. Pressing the return button gives back all the money put in.

What differs from the state machines of 6-1 to 6-7 is that **there are more amounts to remember than states**.
The amount inside can be 0 to 240 yen, 25 possibilities, and making all of them states would fill the state diagram with arrows.
So, as in 6-8, the procedure (which step it is in now) goes into 3 states and the amount into a 5-bit register.

| State | What it does | Where it goes next |
| --- | --- | --- |
| COLLECT | takes coins and adds them to the amount. Opens the coin slot (`accept` = 1) | VEND at 150 yen or more, CHANGE on the return button |
| VEND | gives one drink (`vend` = 1) and subtracts 150 yen from the amount. One clock only | CHANGE |
| CHANGE | returns the change one coin per clock. 50 yen if 50 yen or more is left, otherwise 10 yen | COLLECT when it reaches 0 yen |

- The amount is held in units of 10 yen. 150 yen is 15, and the largest is 240 yen (24), a 100 yen coin put in on top of 140 yen; it fits in 5 bits
- Coins are taken to arrive as one-clock pulses (assuming the output of the coin sorter is shaped that way; an assumption). The slot is closed outside COLLECT, so coins in that time are not taken
- Returning the largest coins first gives the fewest coins. With only 50 and 10 yen, there is at most one 50 yen coin (two for the return button) and at most four 10 yen coins

## State diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/09-vending.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 Three states. The amount is in a register and used in the arrow conditions

[*] --> COLLECT : reset (amount 0)
COLLECT : accept = 1
COLLECT : amount += coin
VEND : vend = 1
VEND : amount -= 150
CHANGE : out50 if 50 yen or more, out10 if 10 yen or more
COLLECT --> VEND : amount >= 150
COLLECT --> CHANGE : return button
VEND --> CHANGE
CHANGE --> CHANGE : amount > 0
CHANGE --> COLLECT : amount = 0
@enduml
```

</details>

- On the clock after COLLECT reaches 150 yen, it moves to VEND. It checks the sum before it moves, so the clock that adds and the clock that vends are separate
- The arrow of CHANGE back to itself takes 50 or 10 off the amount each time it is taken. It goes round once per coin returned
- After VEND it always goes through CHANGE. With no change, it leaves CHANGE in one clock

## Verilog

The contents of `sim/09-vending.v`. Next to the 3 parts of 6-1 (the state register, the next-state `case` and the outputs), it has the amount register `amt` and the next amount `amt_next`.

```verilog
// Vending machine (one item at 150 yen). Takes 10, 50 and 100 yen; gives one item at 150 yen,
// and returns the change in 50 and 10 yen coins, one per clock. The amount is held in units of 10 yen
module vending (
    input        clk,
    input        rst,
    input        c10,          // a 10 yen coin came in (one-clock pulse)
    input        c50,          // 50 yen
    input        c100,         // 100 yen
    input        cancel,       // return button
    output       accept,       // 1 = coin slot open
    output       vend,         // 1 = give one item (one clock)
    output       out50,        // 1 = return one 50 yen coin
    output       out10,        // 1 = return one 10 yen coin
    output [4:0] amount,       // amount inside (units of 10 yen, 0-24)
    output [1:0] state
);
    localparam [4:0] PRICE = 5'd15;                 // 150 yen
    localparam [1:0] COLLECT = 2'd0,                // take money
                     VEND    = 2'd1,                // give one item
                     CHANGE  = 2'd2;                // return change

    reg [1:0] st, next;
    reg [4:0] amt, amt_next;

    wire [4:0] coin = (c10 ? 5'd1 : 5'd0) + (c50 ? 5'd5 : 5'd0) + (c100 ? 5'd10 : 5'd0);

    always @(posedge clk)
        if (rst) begin st <= COLLECT; amt <= 5'd0; end
        else     begin st <= next;    amt <= amt_next; end

    always @(*) begin
        next = st;
        amt_next = amt;
        case (st)
            COLLECT:
                if (amt >= PRICE)  next = VEND;            // enough
                else if (cancel)   next = CHANGE;          // return everything
                else               amt_next = amt + coin;
            VEND: begin
                amt_next = amt - PRICE;
                next = CHANGE;
            end
            CHANGE:
                if (amt >= 5'd5)      amt_next = amt - 5'd5;
                else if (amt != 5'd0) amt_next = amt - 5'd1;
                else                  next = COLLECT;
            default: begin next = COLLECT; amt_next = 5'd0; end
        endcase
    end

    assign accept = (st == COLLECT) && (amt < PRICE);
    assign vend   = (st == VEND);
    assign out50  = (st == CHANGE) && (amt >= 5'd5);
    assign out10  = (st == CHANGE) && (amt <  5'd5) && (amt != 5'd0);
    assign amount = amt;
    assign state  = st;
endmodule
```

- The outputs depend only on the state and the amount register, not on the coin inputs. An item never comes out on the clock a coin comes in (Moore machine, 6-4)
- `accept` is 0 even in COLLECT on the clock that reaches 150 yen. A coin on that clock is not added, so the slot is closed so that no coin is taken without being counted (money vanishing)
- `out50` and `out10` use the same expressions as the conditions that reduce the amount in CHANGE. The coins returned and the amount taken off cannot disagree
- Of the 2-bit states, `2'd3` is not used. `default` goes back to COLLECT and also clears the amount (recovery from an undefined state is 6-11)

## Test — does the money balance

Feed random coins for 200,000 clocks and check these three (`sim/09-vending-tb.v`):

1. Money taken = 150 yen × items given + change returned + amount left (money neither vanishes nor grows)
2. The amount on a clock that gives an item is 150 yen or more
3. One change does not return five or more 10 yen coins (no change that could be a 50 yen coin is given as 10 yen coins)

On each clock, 10, 50 and 100 yen coins each go in with a probability of 1/16, and the return button is pressed with a probability of 1/128.

```bash
# bash on WSL2
iverilog -o tb sim/09-vending-tb.v sim/09-vending.v && vvp -n tb
```

```text
clocks 200000, paid 1597370 yen, vends 8623, change 50x4269 10x9047, left 0 yen
cancels 1263, coins refused while closed 7650, max amount 240 yen
paid - (150*vends + change + left) = 0, rule errors 0
PASS
```

- The 1 597 370 yen taken is exactly 150 yen × 8623 items + 50 yen × 4269 coins + 10 yen × 9047 coins + 0 yen left
- The largest amount is 240 yen, so 5 bits were enough
- Coins were put in while the slot was closed 7650 times. They were not taken, so they are not in the money balance

## Viewing it on soft-fpga in the browser

With the procedure of 4-3, replace `counter.v` of `01-counter` of soft-fpga with the following (`sim/09-vending-counter.v`).
The 8-bit output width and the names `clk`, `rst` and `count` stay as they were, so the harness and the screen can be used as they are.
It holds a sequence of coins that repeats every 32 clocks and lays the vending machine outputs out on `count`.

```verilog
// For replacing 01-counter of soft-fpga. The ports are the same as the original counter (clk, rst, count[7:0]).
// Feed a fixed sequence of coins that repeats every 32 clocks into the vending machine and lay its outputs out on count
module counter (
    input        clk,
    input        rst,
    output [7:0] count
);
    reg  [4:0] phase;
    reg        c10, c50, c100, cancel;

    always @(posedge clk)
        if (rst) phase <= 5'd0;
        else     phase <= phase + 5'd1;

    // 100 + 10 + 50 = 160 yen (10 yen change), 100 + 100 = 200 yen (50 yen change), 50 yen in then return
    always @(*) begin
        {c10, c50, c100, cancel} = 4'b0000;
        case (phase)
            5'd2, 5'd12, 5'd14: c100   = 1'b1;
            5'd4:               c10    = 1'b1;
            5'd6, 5'd22:        c50    = 1'b1;
            5'd24:              cancel = 1'b1;
            default: ;
        endcase
    end

    wire       accept, vend, out50, out10;
    wire [4:0] amount;
    wire [1:0] state;
    wire       unused = &{1'b0, accept, state};   // outputs not shown on the screen (tells the lint they are unused)

    vending u_vm (.clk(clk), .rst(rst), .c10(c10), .c50(c50), .c100(c100), .cancel(cancel),
                  .accept(accept), .vend(vend), .out50(out50), .out10(out10),
                  .amount(amount), .state(state));

    // b0 = item, b1 = 50 yen, b2 = 10 yen, b7:b3 = amount (units of 10 yen)
    assign count = {amount, out10, out50, vend};
endmodule
```

- The lanes on the screen are `b0` for the item, `b1` for 50 yen, `b2` for 10 yen and `b7`–`b3` for the amount (units of 10 yen)
- Put `vending.v` in `verilog/` too. The `verilator --cc` line of `scripts/build-wasm.sh` of soft-fpga points only to `counter.v`,
  so add `vending.v` next to it (the same for `SOURCES` of the PC CMake)

The Verilator lint passes with no warnings (`verilator --lint-only -Wall --top-module counter counter.v vending.v`, checked).
The build for the browser (it needs emsdk) and the display on the screen have not been checked in this exercise.
The PC harness of soft-fpga (`cxx/main_linux.cpp`) is a self-test that checks the values of the original counter, so it does not agree after the replacement. The waveforms were read from the next test.

## Simulated waveforms

`counter` was run with `sim/09-vending-counter-tb.v` and the values on each clock were printed. The scale takes one clock as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/09-vending.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 160 yen, 200 yen, then 50 yen and return
device: generic
window: 30ms
signals:
  CLK: clock 1kHz
  C100: edges 0s=0 2ms=1 3ms=0 12ms=1 13ms=0 14ms=1 15ms=0
  C50: edges 0s=0 6ms=1 7ms=0 22ms=1 23ms=0
  C10: edges 0s=0 4ms=1 5ms=0
  CANCEL: edges 0s=0 24ms=1 25ms=0
  VEND: edges 0s=0 8ms=1 9ms=0 16ms=1 17ms=0
  OUT50: edges 0s=0 17ms=1 18ms=0 25ms=1 26ms=0
  OUT10: edges 0s=0 9ms=1 10ms=0
  ST: counter bits 2 on CLK rising sequence 0 0 0 0 0 0 0 0 1 2 2 0 0 0 0 0 1 2 2 0 0 0 0 0 0 2 2 0 0 0 0 0
  AMT: counter bits 5 on CLK rising sequence 0 0 0 10 10 11 11 16 16 1 0 0 0 10 10 20 20 5 0 0 0 0 0 5 5 5 0 0 0 0 0 0
buses:
  State: ST1 ST0 dec
  Amount_x10yen: AMT4..AMT0 dec
cursors: [7.5ms, 9.5ms]
trigger: CLK rising at 0s
```

</details>

- 100, 10 and 50 yen come in at 2, 4 and 6 ms, and the amount grows 10 → 11 → 16 (160 yen). X1 (7.5 ms) is the clock that reaches 160 yen, still in COLLECT (0)
- At 8 ms it moves to VEND (1) and `VEND` is 1. At 9 ms it is in CHANGE (2) and returns one 10 yen coin (X2 = 9.5 ms, amount 1 = 10 yen). ΔX = 2 ms is the 2 clocks from reaching the price to returning the 10 yen coin
- The second time is 200 yen, with one 50 yen coin at 17 ms. The third time, 50 yen goes in, the return button is pressed at 24 ms, and the 50 yen coin comes back at 25 ms
- CHANGE stays one more clock on the clock where the change is done and the amount is 0 (10, 18 and 26 ms), then goes back to COLLECT

## Values to check

Values obtained by actually running Icarus Verilog (12.0) and Verilator (5.042) on a PC.

| What to look at | Value |
| --- | --- |
| lint (`-Wall`) | 0 warnings for both `vending` and `counter` |
| test of 200,000 clocks | money balance off by 0 yen, rules broken 0 times (`PASS`) |
| largest amount | 240 yen (24 in 5 bits) |
| from putting in 160 yen until the 10 yen coin comes back (Fig. 2) | 2 clocks from the clock that reached the price (VEND, CHANGE) |
| length of one round that sells one item (the first one in Fig. 2) | from 2 ms, when 100 yen goes in, to 11 ms, back in COLLECT |

## Verification by simulation (including items out of scope)

`vending`, the test and `counter` for soft-fpga in the text are copies of `sim/09-vending.v`, `sim/09-vending-tb.v` and `sim/09-vending-counter.v`, and these were run.
The values of Fig. 2 were copied from the output of `sim/09-vending-counter-tb.v`, written from the description (it holds the reset for one clock and then runs).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall`) | no warnings | 0 for both `vending` and `counter` | Agrees |
| test of 200,000 clocks (Icarus Verilog 12.0) | the 4 lines of the text | the same 4 lines | Agrees |
| the same test (Verilator 5.042, `--binary --timing`) | `PASS` | `PASS`. The `$random` sequence differs from Icarus, so the counts differ (8549 items) | Agrees |
| the 32 clocks of Fig. 2 | values of the lanes and the 2 buses | the same on every clock | Agrees |

What could not be checked:

- the display on soft-fpga in the browser (needs emsdk and a build of soft-fpga)
- running on the PC harness of soft-fpga (its self-test is for the original counter)

## Sources

Original work. The vending machine is a standard state machine exercise; here the states are cut down to the 3 steps of the procedure and the amount is put in a register (the split of 6-8).
The file replaced is `examples/01-counter` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga).
See also: [Finite-state machine (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/有限オートマトン)
