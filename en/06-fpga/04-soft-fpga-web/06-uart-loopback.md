---
book: fpga
chapter: 4
id: 4-6
title: Watching a UART loopback as a waveform
tier: 100
source: 自作
board: —
device: WEB
ja: 745f57e7250ccd94e2d2ca595d2ac937ac93e87c
---

# 4-6 Watching a UART loopback as a waveform

No wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

The soft-fpga example `03-uart` feeds the line `txd` from the UART transmitter (`uart_tx`) straight back into the input `rxd` of the receiver (`uart_rx`). This is called a loopback.
Characters typed into the field go onto the line one at a time, and the receiver picks them up and shows them in the receive history.

You read on a waveform the shape one character takes on the line (a frame).
One UART frame is 10 bits: **start bit (0) → 8 data bits (least significant bit first) → stop bit (1)**.
The line stays at 1 (idle) while nothing is sent, and the falling edge of the start bit signals the start of a character.
In Chapter 7 you read the same frame from a real UART with the Logic tool of the Analog Discovery 3.

## How it works

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/06-uart-loopback.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
left to right direction

rectangle "screen (JS)\nSend field" as js
rectangle "harness.cpp\nsend queue (up to 63 chars)" as q
rectangle "uart_tx\ntransmitter" as tx
rectangle "uart_rx\nreceiver" as rx
rectangle "harness.cpp\nring buffer\nreceive history" as ring

js --> q : send_byte(char)
q --> tx : tx_data, tx_valid\n(only when tx_ready)
tx --> rx : txd = rxd\n(loopback)
rx --> ring : rx_data, rx_valid
tx --> ring : txd, tx_state
@enduml
```

</details>

- JS pushes characters into the C++ queue with `send_byte()`, and on every clock the harness hands one character from the queue to the transmitter if it is free (`tx_ready`)
- The queue has room for 64 characters, and one slot is kept empty to tell a full queue, so it can hold up to 63. The send field takes up to 32 characters, so everything typed arrives (all 11 characters of `Hello World` came out, checked on the public screen with Playwright)
- The harness records up to 64 received characters, and the screen shows everything added since the previous redraw
- soft-fpga before 2026-10-11 had a queue of 8 characters (holding 7), and the history showed only the last character per redraw. On an old copy, `Hello World` is cut to `Hello W`
- The length of one bit is the parameter `CLKS_PER_BIT` (default 16 clocks), so one frame is 10 × 16 = 160 clocks (calculated value). For a real FPGA with a 100 MHz clock at 115200 baud it would be 868 (the value in the soft-fpga design notes), but it is set to 16 to make the waveform easy to see

## Verilog (the transmitter)

`examples/03-uart/verilog/uart_tx.v` of soft-fpga as it is. The receiver `uart_rx.v` and `uart_top.v`, which connects the two, are in the same place.

```verilog
module uart_tx #(
    parameter CLKS_PER_BIT = 16
) (
    input            clk,
    input            rst,
    input      [7:0] tx_data,
    input            tx_valid,
    output reg       txd,
    output           tx_ready,
    output     [1:0] o_tx_state,
    output     [2:0] o_tx_bit,
    output     [7:0] o_tx_data
);
    localparam S_IDLE  = 2'd0;
    localparam S_START = 2'd1;
    localparam S_DATA  = 2'd2;
    localparam S_STOP  = 2'd3;

    localparam [15:0] FULL_CNT = CLKS_PER_BIT - 1;

    reg [1:0]  state;
    reg [2:0]  bit_idx;
    reg [15:0] clk_cnt;
    reg [7:0]  data_buf;

    assign tx_ready   = (state == S_IDLE);
    assign o_tx_state = state;
    assign o_tx_bit   = bit_idx;
    assign o_tx_data  = data_buf;

    always @(posedge clk) begin
        if (rst) begin
            state    <= S_IDLE;
            txd      <= 1'b1;
            bit_idx  <= 3'd0;
            clk_cnt  <= 16'd0;
            data_buf <= 8'd0;
        end else begin
            case (state)
                S_IDLE: begin
                    txd <= 1'b1;
                    if (tx_valid) begin
                        data_buf <= tx_data;
                        clk_cnt  <= FULL_CNT;
                        state    <= S_START;
                    end
                end
                S_START: begin
                    txd <= 1'b0;
                    if (clk_cnt == 16'd0) begin
                        clk_cnt <= FULL_CNT;
                        bit_idx <= 3'd0;
                        state   <= S_DATA;
                    end else begin
                        clk_cnt <= clk_cnt - 16'd1;
                    end
                end
                S_DATA: begin
                    txd <= data_buf[bit_idx];
                    if (clk_cnt == 16'd0) begin
                        clk_cnt <= FULL_CNT;
                        if (bit_idx == 3'd7) begin
                            state <= S_STOP;
                        end else begin
                            bit_idx <= bit_idx + 3'd1;
                        end
                    end else begin
                        clk_cnt <= clk_cnt - 16'd1;
                    end
                end
                S_STOP: begin
                    txd <= 1'b1;
                    if (clk_cnt == 16'd0) begin
                        state   <= S_IDLE;
                        bit_idx <= 3'd0;
                    end else begin
                        clk_cnt <= clk_cnt - 16'd1;
                    end
                end
                default: begin
                    state <= S_IDLE;
                    txd   <= 1'b1;
                end
            endcase
        end
    end
endmodule
```

- The states are IDLE (0), START (1), DATA (2) and STOP (3). `clk_cnt` counts from 15 to 0 to make the 16 clocks of one bit
- `txd` is a register, so **it changes on the clock after the state changes**. On the waveform it lags the change of `tx_state` by 1 clock
- The data is `data_buf[bit_idx]`, and `bit_idx` advances from 0 to 7, so the least significant bit goes out first
- The receiver waits half a bit (8 clocks) after the falling edge and then reads the line every 16 clocks. It reads in the middle of each bit, so it does not pick up wobble at the boundaries

Lint of the 3 files together (`verilator --lint-only -Wall uart_top.v uart_tx.v uart_rx.v --top-module uart_top`) passes with no warnings (checked).

## Procedure

1. Open [https://tommie-jp.github.io/soft-fpga/03-uart/](https://tommie-jp.github.io/soft-fpga/03-uart/). To build it yourself, use `scripts/build-wasm-03.sh` of soft-fpga (run it with docker's `build-wasm` as in 4-3).
   To open it locally, first make the link with `ln -sfn ../../../js examples/03-uart/web/js` (4-5)
2. Set the speed slider (1–500, 60 on opening) to 1 and press Run. Each redraw advances 1 clock
3. Type `A` in the field and press Send. A frame flows along the `txd` lane
4. When the frame reaches the right edge, press Run again to stop (Pause). At the opening zoom of 1x, 1 clock is 1 pixel on the Logic Analyzer, and the window 1200 pixels wide holds the latest 976 clocks. All 160 clocks of one frame fit
5. `> 0x41 'A'` appears in the receive history. Sending `Hi` shows `0x48 'H'` and `0x69 'i'` one after the other

`RX Data` in the panel under the waveform is the last character received. `rx_error` becomes 1 when the stop bit is 0 (this does not happen in a loopback).

The Logic Analyzer lanes are set by `js/sft-uart-la-defs.js` of soft-fpga; on opening, the following 9 are visible from the top.

| Lane | Contents |
| --- | --- |
| `FRAME` | decoding. Boxes for the transmitted frame (`TX 'A'`) in the upper row and the received frame (`RX 'A'`) in the lower row |
| `txd` `rxd` | the transmit and receive lines. Same shape, since it is a loopback |
| `tx_rdy` | `tx_ready`. 1 when the transmitter is IDLE |
| `rx_vld` | `rx_valid`. 1 only on the clock that finishes receiving a character |
| `tx_state` `rx_state` | the state shown by name: IDLE, START, DATA, STOP |
| `tx_data` `rx_data` | the character in the transmit buffer and the last character received (hexadecimal) |

`tx_valid`, `rx_err` (`rx_error`), `tx_bit`, `rx_bit` and `rst` are hidden; press the round tabs above the lanes to show them.

## What the screen should show

Assuming `A` (0x41 = 0100 0001 in binary) is sent just after reset, the first 300 clocks are drawn with the `logic` fence.
The screen has no unit of time, so 1 clock is taken as 1 µs (changed from the 1 ms of 4-3 and 4-4 so that the decoder's baud can be written as an integer).
Then 1 bit = 16 µs, and the decoder's `baud 62500` (1 ÷ 16 µs, calculated value) is the number that fits this scale.
`rxd` is the same line as `txd`, and `clk` would fill in solid at about 2 pixels per clock, so neither is drawn. The harness records one sample per clock, so `sample:` is not needed.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/logic/06-uart-loopback.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 One frame of A (0x41), LSB first
device: generic
time: 30us/div
start: -30us
signals:
  TXD: dio0 edges 0s=1 2us=0 18us=1 34us=0 114us=1 130us=0 146us=1
  TS1: dio1 edges 0s=0 17us=1 161us=0
  TS0: dio2 edges 0s=0 1us=1 17us=0 145us=1 161us=0
  RS1: dio3 edges 0s=0 11us=1 155us=0
  RS0: dio4 edges 0s=0 3us=1 11us=0 139us=1 155us=0
buses:
  tx_state: TS1 TS0 dec
  rx_state: RS1 RS0 dec
decode:
  RX: uart TXD baud 62500 8N1 hex
cursors: [26us, 42us]
trigger: TXD falling at 2us
```

</details>

- `TXD` falls to 0 at 2 µs (clock 2), and the start bit lasts 16 clocks until 18 µs
- The next 8 bits are, from the least significant, 1, 0, 0, 0, 0, 0, 1, 0 (the binary of 0x41 read from the right). The bits that are 1 are bit 0 (18–33 µs) and bit 6 (114–129 µs)
- The 1 of the stop bit from 146 µs continues straight into idle. The decoder's box reads 0x41 (`A` in ASCII)
- The numbers of `tx_state` `rx_state` are 0 = IDLE to 3 = STOP (the screen shows names). The receiver enters START later (3 µs) and returns to IDLE in the middle of the stop bit (155 µs)
- X1 (26 µs) is the middle of bit 0 and X2 (42 µs) the middle of bit 1 (`TXD` = 1 and 0). The 16 µs between them is one bit, and 1/ΔX (Δ, delta) = 62.5 kHz is the 62500 baud of the assumed scale

## Values to check

03-uart of soft-fpga was run both as a PC simulation with Verilator 5.042 (with a `main` added that sends one character `A`) and
in a browser built with Verilator 5.048 and Emscripten (Playwright's Chromium 153), with the same results.
In the browser, `Module._step()` was called 200 times after `Module._send_byte(0x41)`, and the transitions of `txd` were picked from the ring buffer.
On 2026-10-13, the public screen of soft-fpga ac6b663 (2026-10-12) (Playwright 1.63) gave the same numbers. `step` is counted as in 4-4 (0 just after reset).

| Where to look | `step` number | Kind |
| --- | --- | --- |
| `tx_valid` is 1 (a character is handed over from the queue) | 1 | checked by running it |
| `txd` falls to 0 (start of the start bit) | 2 | checked by running it |
| Start of data bit *k* | 18 + 16 *k* (bit 0 is 18, bit 7 is 130) | checked by running it |
| Transitions of `txd` (0x41) | 0 at 2, 1 at 18, 0 at 34, 1 at 114, 0 at 130, 1 at 146 | checked by running it |
| Start of the stop bit | 146 | checked by running it |
| Transmitter returns to IDLE (`tx_ready` = 1) | 161 | checked by running it |
| Receiver reads bit *k* (`rx_bit` advances) | 27 + 16 *k* (bit 0 is 27, bit 7 is 139) | checked by running it |
| `rx_valid` is 1, `rx_data` = 0x41 | 155 | checked by running it |
| Length of one frame | 160 clocks (2–161) | matches the calculated value |

- The receiver reads near the middle, on the 9th clock from the start of each bit (18 → 27 for bit 0)
- The 2 characters of `Hi` in step 5 and the `TX 'A'` `RX 'A'` boxes in `FRAME` in steps 2–4 were checked by operating the public screen of ac6b663 with Playwright

## Verification by simulation (including items out of scope)

`examples/03-uart` of soft-fpga ac6b663 was built with Verilator 5.042 on the PC, and one character `A` (0x41) was sent and read back.
It is read by `sim/06-uart-loopback-tb.cpp` (a short C++ program that calls `send_byte()` and `step()` of `harness.cpp` in place of `main_linux.cpp` and reads the ring buffer).
The `uart_tx.v` of the text matched the original. The browser screen (`FRAME` boxes, receive history, zoom) was not run.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (3 files, `-Wall`) | no warnings | no warnings | Agrees |
| original self-test (`main_linux.cpp`) | (not stated) | `OK: all checks passed` | Agrees |
| `tx_valid` is 1 | step 1 | step 1 | Agrees |
| transitions of `txd` (0x41) | 0 at 2, 1 at 18, 0 at 34, 1 at 114, 0 at 130, 1 at 146 | the same | Agrees |
| start of the stop bit, return to IDLE | 146, 161 (`tx_ready` = 1) | 146, 161 | Agrees |
| receiver reads bit *k* | 27 + 16 *k* (bit 0 is 27, bit 7 is 139) | `rx_bit` changes at 27, 43, 59, …, 123; the receiver enters STOP at 139 | Agrees |
| `rx_valid`, `rx_data` | step 155, 0x41 | step 155, 0x41 | Agrees |
| length of one frame | 160 clocks (2–161) | 2–161 | Agrees |
| sending `Hi` | `0x48 'H'` and `0x69 'i'` | the same 2 characters | Agrees |
| `Hello World` | all 11 characters arrive | 11 characters `Hello World` | Agrees |
| send queue | holds up to 63 characters | 70 characters pushed, 63 arrived | Agrees |
| edges of `tx_state` and `rx_state` in Fig. 1 | TS 1–161, RS 3, 11, 139, 155 | the same | Agrees |
| speed slider, 1x zoom, `FRAME` display, public page | screen operations | needs a browser | Out of scope |

## Sources

Original work. The example and the Verilog are `examples/03-uart` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga)
(the design is `docs/03-uart/01-実装計画.md` of the same repository). The screen is [03-uart](https://tommie-jp.github.io/soft-fpga/03-uart/).
