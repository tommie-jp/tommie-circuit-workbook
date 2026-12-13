---
book: fpga
chapter: 7
id: 7-3
title: Reading UART Characters with the AD3 Protocol
tier: 50
source: 自作
board: BB
device: PICO
ja: e488a138a865bead4b4e559dc324ff16cfdb9996
---

# 7-3 Reading UART Characters with the AD3 Protocol

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation ran for 5.6 s
> and read the 11 lines sent with a 4800 bps receiver. The misreadings with a wrong Baud were also produced by simulation.
> Writing to the Pico 2 and receiving with the AD3 Protocol have not been done.

With Logic in 7-1, the characters were seen as the highs and lows of the line and the UART decoding added to Logic.
The UART of the AD3 **Protocol** (protocol analyzer) reads the line and shows **only the sequence of characters**. It is used the same way as a terminal (serial monitor).

In this exercise, the Pico 2 sends one line `CNT=n` (n repeats 0–9) every 0.5 s.
Protocol reads the characters, and they are compared with the characters of the Logic decoding (`decode:` of `logic`).
What appears when the Baud is not set correctly is also produced by simulation.

The clock and baud rate are **13 µs (microseconds) and 4800 bps**, the same as 7-1.

## The line to send

| Character | `C` | `N` | `T` | `=` | `1` | CR | LF |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Hex | 0x43 | 0x4E | 0x54 | 0x3D | 0x31 | 0x0D | 0x0A |

- The digit is made by adding n to `'0'` (0x30). For n = 1 it is 0x31
- CR (0x0D) and LF (0x0A) end the line. A terminal moves to the next line on these 2 characters

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/03-uart-protocol.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pico 2 GP15 sends, AD3 DIO0 (Protocol RX) receives
parts:
  MCU: pico2 3,6 mirror
  G1: ground 5,9
  AD:
    type: device
    at: 8.5,10
    label: AD3
    pins: [DIO0, GND]
  G2: ground 7,10.8
wires:
  - MCU.GND18 |- 5,9
  - MCU.GP15 |- AD.DIO0
  - AD.GND |- 7,10.2 -- 7,10.8
style:
  pitch: 1.2
  grid: on
```

</details>

- The same circuit as 7-1. GP15 of the Pico 2 is the sending line (TXD), and DIO0 of the AD3 is the receiving side
- The UART of Protocol uses DIO0 as RX. The AD3 drives nothing (the TX DIO is not used)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/breadboard/03-uart-protocol.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Same as 7-1, GP15 to AD3 DIO0, GND to GND
board: half
parts:
  MCU: pico2 @ h5
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO0]
wires:
  - AD.GND -- j22 black
  - AD.DIO0 -- j24 yellow
```

</details>

- The same wiring as 7-1. Yellow from DIO0 to GP15 (column 24), black to GND (column 22)
- The signal is 4800 bps, within the range of the breadboard (3 MHz or below)

## Verilog

The `uart_tx.v` of 7-1 is used as it is, and a top level `count_top.v` that changes the characters sent is added.

```verilog
// Sends "CNT=n\r\n" every 0.5 s. n is one digit repeating 0-9. The top level to put on the Pico 2
module count_top #(
    parameter CLK_HZ = 76_923,
    parameter BAUD   = 4800
) (
    input  clk,
    input  rst,
    output txd       // GP15
);
    localparam integer HALF = CLK_HZ / 2;                 // clocks in 0.5 s
    localparam integer W    = $clog2(HALF);
    localparam [2:0]   LEN  = 3'd7;                        // characters per line

    reg [W-1:0] tcnt;
    reg [2:0]   idx;      // number of the next character to send. LEN = done
    reg [3:0]   n;        // the number to send (0-9)
    reg         start;
    reg [7:0]   data;
    wire        busy;

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(data), .start(start), .txd(txd), .busy(busy));

    // the i-th character. The digit is made by adding n to '0' (0x30)
    function [7:0] msg(input [2:0] i, input [3:0] v);
        case (i)
            3'd0:    msg = "C";
            3'd1:    msg = "N";
            3'd2:    msg = "T";
            3'd3:    msg = "=";
            3'd4:    msg = 8'h30 + {4'd0, v};
            3'd5:    msg = 8'h0D;    // \r
            default: msg = 8'h0A;    // \n
        endcase
    endfunction

    always @(posedge clk)
        if (rst) begin
            tcnt  <= {W{1'b0}};
            idx   <= LEN;            // do not send
            n     <= 4'd0;
            start <= 1'b0;
            data  <= 8'h00;
        end else begin
            start <= 1'b0;
            if (tcnt == HALF[W-1:0] - 1'b1) begin
                tcnt <= {W{1'b0}};
                idx  <= 3'd0;        // start sending one line every 0.5 s
            end else
                tcnt <= tcnt + 1'b1;

            if (idx != LEN && !busy && !start) begin
                data  <= msg(idx, n);
                start <= 1'b1;
                idx   <= idx + 3'd1;
                if (idx == LEN - 3'd1)            // after handing over the last character of the line, go to the next number
                    n <= (n == 4'd9) ? 4'd0 : n + 4'd1;
            end
        end
endmodule
```

- `msg` is a table of 7 characters. Only the 5th character (`i` = 4) changes with `n`
- On the clock where the last character of the line (LF) is handed over, `n` advances by 1. After 9 comes 0
- The way of sending is the same as `hello_top` of 7-1 (`start` for one clock when `busy` is 0)

The Verilator lint passes with no warnings (`verilator --lint-only -Wall --top-module count_top count_top.v uart_tx.v`, checked).

### Pico 2 pin assignment

The same as 7-1. `clk` is the timer interrupt every 13 µs (5-7), `rst` the first clock after start-up, and `txd` GP15.

## Run it — simulation on a PC

Run `count_top` for 5.6 s with the 13 µs clock and read the characters sent with 3 receivers.
Each receiver waits 1.5 bits after the falling edge and then reads once per bit (the same as the testbench of 7-1).

- 4800 bps: the correct setting. Prints each line
- 9600 bps and 2400 bps: stand-ins for a wrong Protocol Baud. Print the characters read in the 2nd line (1.0–1.1 s)

```verilog
`timescale 1ns / 1ps
// Runs count_top for 5.6 s with the 13 µs clock and reads the characters sent with 3 receivers.
// 4800 bps (the correct setting) and the wrong 9600 bps and 2400 bps (when the Protocol Baud is wrong)
module tb_count;
    reg clk;
    reg rst;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;
    end
    wire txd;
    count_top dut (.clk(clk), .rst(rst), .txd(txd));

    // characters read with a wrong Baud in the 2nd line (1.0-1.1 s), printed together at the end
    reg [7:0] got [0:1][0:31];
    reg       bad [0:1][0:31];
    integer   ngot [0:1];
    initial begin ngot[0] = 0; ngot[1] = 0; end

    // receiver: waits 1.5 bits after the falling edge, then reads once per bit.
    task automatic rx_loop(input real baud);
        real    bit_ns;
        integer b;
        reg [7:0] ch;
        begin
            bit_ns = 1.0e9 / baud;
            forever begin
                @(negedge txd);
                #(bit_ns * 1.5);
                for (b = 0; b < 8; b = b + 1) begin ch[b] = txd; #(bit_ns); end
                if (baud == 4800.0) begin
                    if (ch >= 8'h20 && ch < 8'h7F) $write("%c", ch);
                    else                            $write("<%02h>", ch);
                    if (ch == 8'h0A) $write("   (%7.3f s)\n", $realtime / 1.0e9);
                end else if ($realtime > 1.0e9 && $realtime < 1.1e9) begin
                    got[baud == 9600.0 ? 0 : 1][ngot[baud == 9600.0 ? 0 : 1]] = ch;
                    bad[baud == 9600.0 ? 0 : 1][ngot[baud == 9600.0 ? 0 : 1]] = !txd;
                    ngot[baud == 9600.0 ? 0 : 1] = ngot[baud == 9600.0 ? 0 : 1] + 1;
                end
            end
        end
    endtask

    initial rx_loop(4800.0);
    initial rx_loop(9600.0);
    initial rx_loop(2400.0);

    integer j, k;
    initial begin
        rst = 1'b1;
        #26000 rst = 1'b0;
        #5600000000.0;
        for (k = 0; k < 2; k = k + 1) begin
            $write("2nd line read at %s bps:", k == 0 ? "9600" : "2400");
            for (j = 0; j < ngot[k]; j = j + 1)
                $write(" %02h%s", got[k][j], bad[k][j] ? "!" : "");
            $write("   (! = stop bit was 0)\n");
        end
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_count tb_count.v count_top.v uart_tx.v
./obj_dir/Vtb_count
```

```text
CNT=0<0d><0a>   (  0.515 s)
CNT=1<0d><0a>   (  1.015 s)
CNT=2<0d><0a>   (  1.515 s)
CNT=3<0d><0a>   (  2.015 s)
CNT=4<0d><0a>   (  2.515 s)
CNT=5<0d><0a>   (  3.015 s)
CNT=6<0d><0a>   (  3.515 s)
CNT=7<0d><0a>   (  4.015 s)
CNT=8<0d><0a>   (  4.515 s)
CNT=9<0d><0a>   (  5.015 s)
CNT=0<0d><0a>   (  5.515 s)
2nd line read at 9600 bps: 1e! 86  98  60! 66! fe  98  e0  98  1e! 98  80    (! = stop bit was 0)
2nd line read at 2400 bps: 6c! cf! 4a! f8    (! = stop bit was 0)
```

- At 4800 bps, `CNT=0` to `CNT=9` were read in order every 0.5 s, and after the 10th line it went back to `CNT=0` (run with Verilator 5.042). The time is when the last LF of the line had been read
- Read at 9600 bps, the 7-character line becomes 12 characters, and 4 of them carry `!` (stop bit was 0). It reads each bit at half the length, so it finds 2 characters' worth inside one character
- Read at 2400 bps, it becomes 4 characters, and 3 carry `!`. The next character arrives while one character is still being read
- In both, not one of the values read matches the `CNT=1` that was sent

If the Protocol screen shows garbled characters, or characters appear without lines arriving, suspect the Baud.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Protocol | UART. RX = DIO0, Baud = 4800, Bits = 8, Parity = None, Stop = 1 (8N1). Press Receive to keep receiving. Switch the display between Text (characters) and Hex (hexadecimal) |
| Logic | enable DIO0. Add 2 UART decoders (both DIO0, 4800 bps, 8N1. One ASCII, the other hexadecimal). The DIO are 3.3 V. Connect the grounds together (0-4) |
| Time base (Logic) | 2 ms/div (20 ms over 10 divisions. One line of 7 characters, 14.7 ms, fits). Sampling 1 MS/s |
| Trigger (Logic) | falling edge of DIO0. Show 2 ms before the trigger |

The names of the UART items of Protocol, and running it together with Logic, are the same as 7-3 and 7-6 of the Analog Discovery book
(`en/02-analog-discovery/07-logic/03-uart-pico.md`, `en/02-analog-discovery/07-logic/06-uart-echo.md`).

## Characters expected on Protocol

One line is added every 0.5 s. The Text display shows them as follows (the characters read in the simulation are copied).

```text
CNT=0
CNT=1
CNT=2
CNT=3
```

On the Hex display, one line is 7 bytes, such as `43 4E 54 3D 31 0D 0A` (the line with n = 1).

## Expected Logic screen

The edge times of the 2nd line of the simulation (`CNT=1`) are copied. The first falling edge of the line is taken as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/03-uart-protocol.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 One line "CNT=1" and CR LF, 2.106 ms per char
device: ad3
time: 2ms/div
start: -2ms
sample: 1MHz
signals:
  TXD: dio0 edges -2ms=1 0us=0 208us=1 624us=0 1456us=1 1664us=0 1872us=1 2106us=0 2522us=1 3146us=0 3562us=1 3770us=0 3978us=1 4212us=0 4836us=1 5044us=0 5252us=1 5460us=0 5668us=1 5876us=0 6084us=1 6318us=0 6526us=1 6734us=0 6942us=1 7774us=0 8190us=1 8424us=0 8632us=1 8840us=0 9464us=1 9880us=0 10296us=1 10530us=0 10738us=1 10946us=0 11154us=1 11570us=0 12402us=1 12636us=0 13052us=1 13260us=0 13468us=1 13676us=0 14508us=1
decode:
  ASCII: uart TXD baud 4800 8N1 ascii
  HEX: uart TXD baud 4800 8N1 hex
cursors: [104us, 2210us]
trigger: TXD falling at 0s
```

</details>

- The upper decoding is ASCII and the lower hexadecimal. `C` = 0x43, `N` = 0x4E, …, CR = 0x0D, LF = 0x0A
- X1 (104 µs) and X2 (2.210 ms) are in the middle of the start bits of the 1st and 2nd characters. ΔX (Δ is delta) = 2.106 ms is the interval of one character, and 1/ΔX = 474.8 Hz is the number of characters that can be sent per second (474.8 characters/s)
- The interval of one character, 2.106 ms, is 10 bits (2.080 ms) plus the gap of 26 µs (2 clocks) between characters (7-1)
- If the sequence of characters on Protocol is the same as this decoding, the Protocol settings (Baud, 8N1, RX DIO) are right

## Values to check

Simulation values and calculated values. Not measured on hardware. Look at the Protocol display and the Logic decoding and add the results to the table.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| Protocol Text display | one line each of `CNT=0` to `CNT=9` every 0.5 s | |
| Hex of one line (n = 1) | 43 4E 54 3D 31 0D 0A | |
| interval of one character | 2.106 ms (ΔX of Fig. 3) | |
| length of one line (7 characters) | 14.716 ms (calculated value. 6 × 2.106 + 2.080) | |
| characters that can be sent per second | 474.8 characters/s (1/ΔX). A little fewer than 4800 bps ÷ 10 bits = 480 characters/s (because of the gaps) | |
| with Baud at 9600 | one line turns into 12 characters, 4 with stop bit errors (simulation) | |
| with Baud at 2400 | one line turns into 4 characters, 3 with stop bit errors (simulation) | |

How Protocol shows a stop bit error (a mark or a color) is to be checked on the WaveForms screen and written in.

## Verification by simulation

With Verilator 5.042, `count_top.v` and `tb_count.v` were extracted from the text and run again together with the `uart_tx.v` of 7-1.
They are kept as `sim/03-uart-protocol.v` and `sim/03-uart-protocol-tb.v` (the transmitter is `sim/01-uart-tx.v`).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `count_top` as top) | 0 warnings | 0 | Agrees |
| lines read at 4800 bps | `CNT=0` to `CNT=9` and back to `CNT=0`, every 0.5 s from 0.515 s | the same 11 lines (0.515 … 5.515 s) | Agrees |
| 2nd line read at 9600 bps | 12 characters, 4 with `!` | the same sequence | Agrees |
| 2nd line read at 2400 bps | 4 characters, 3 with `!` | the same sequence | Agrees |
| edges of Fig. 3 (the `C` part) | 208, 624, 1456, 1664, 1872 µs, the 2nd character from 2106 µs | the same, laid out from the LSB of 0x43 | Agrees |

The AD3 Protocol screen needs hardware and has not been checked.

## Sources

Original work. How to use the Protocol of the AD3: Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer).
The character values are from the ASCII table (0x30 is `0`, 0x41 is `A`).
