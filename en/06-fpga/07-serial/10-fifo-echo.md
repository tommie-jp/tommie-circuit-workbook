---
book: fpga
chapter: 7
id: 7-10
title: Inserting a FIFO — Preventing Dropped Characters
tier: 200
source: 自作
board: BB
device: PICO
ja: ebc03c41d4622e53d6c4116949049bdab46d575e
---

# 7-10 Inserting a FIFO — Preventing Dropped Characters

> [!WARNING]
> **Running inside a Tang Nano 20K, the character at which the 16-character FIFO starts to overflow and the number dropped have been checked** (2026-12-17, "Results on hardware" below).
> **The circuit of this exercise (Pico 2 and AD3) has not been built.** Writing to the Pico 2 and measuring with the AD3 have not been done.
> The "Values to check" are simulation values and calculated values.

The echo back of 7-7 dropped 3 characters when 256 characters were sent with no gaps, because the place where received characters wait held only 1 character.
In this exercise a **FIFO** (a queue where the first thing in is the first out, 10-3) is inserted between the receiver and the transmitter, enlarging the waiting place to 16 characters.

The conclusion first: **a FIFO only "postpones" the drops.** If the sender's characters keep coming faster than the receiver's transmitter sends,
the FIFO fills up some day. What the depth of the FIFO decides is "how many characters can be received in a row", and that number can be calculated.

The circuit and wiring are the same as 7-7 (GP14 of the Pico 2 receives, GP15 sends, DIO0 and DIO1 of the AD3).
This exercise uses the same board as the previous one and changes only the Verilog, so for the schematic, wiring diagram and Logic figure see 7-7.

## How it is connected

The "pend, 1 character" of Fig. 1 of 7-7 is replaced by `fifo8` (16 characters).

| Place | 7-7 | This exercise |
| --- | --- | --- |
| between receiver and transmitter | `pend` (1 character) and `pend_v` | `fifo8` (16 characters). Pushed on `valid`, popped when the transmitter is free |
| on overflow | `err` (LED on GP25) set to 1 | the same. A character received when full is discarded and `err` set to 1 |
| receiver and transmitter | `uart_rx` of 7-2, `uart_tx` of 7-1 | the same (unchanged) |

## Verilog

The whole is `sim/10-fifo-echo.v`. `fifo8` is the `fifo4x4` of 10-3 widened to 8 bits and 2<sup>AW</sup> words deep;
it keeps the write address `wptr` and the read address `rptr` one bit longer and tells full from empty by the difference in the top bit (the same as 10-3).

The key part of the top level is just this.

```verilog
    // if the transmitter is free and the FIFO has a character, copy the head to tx_data and discard it from the FIFO on the same clock
    wire take = !empty && !tx_busy && !tx_start;

    fifo8 #(.AW(AW)) u_fifo (
        .clk(clk), .rst(rst), .push(valid), .din(rdata), .pop(take),
        .dout(fdata), .full(full), .empty(empty), .count(level));

    always @(posedge clk)
        ...
            tx_start <= take;
            if (take) tx_data <= fdata;                         // copy the head before it is discarded
            if ((valid && full) || frame_err) err_r <= 1'b1;   // a character received when full is discarded
```

- The `valid` of `uart_rx` is used directly as `push`. The receiver issues `valid` for one clock per character, so each character goes in once
- On the clock of `take`, the head `fdata` is copied to `tx_data` and discarded by `pop` at the same time. On the next clock `tx_start` becomes 1 and sending begins.
  If `fdata` were connected to the transmitter without copying, `rptr` would already have moved by the time of `tx_start` and it would send **the next character** (the first mistake made when writing it)
- `level` (the number of characters inside) is an output for watching in the simulation, and is not brought out to a pin

The Verilator lint gives 0 warnings with `-Wall -Wno-DECLFILENAME` (`echo_fifo_top` as top, with the 2 files of 7-1 and 7-2 added).
The Pico 2 pin assignment is the table of 7-7 as it is (`level` is not assigned).

## Run it — simulation on a PC

The testbench (`sim/10-fifo-echo-tb.v`), as in 7-7, sends with no gaps between characters in place of the AD3 Protocol and reads the characters that come back.
The characters sent increase by 1 from 0x00 and wrap at 256, and jumps in the returned characters are counted as "dropped characters".

```bash
# bash on WSL2
for c in "1.0 256 4" "0.99 256 4" "0.96 256 4" "1.04 256 4" "1.0 256 1" \
         "1.0 2000 4" "0.99 2000 4" "0.96 2000 4"; do set -- $c
  verilator --binary --timing --top-module tb_fifo_echo -GSKEW=$1 -GN=$2 -GAW=$3 \
            10-fifo-echo-tb.v 10-fifo-echo.v 01-uart-tx.v 02-uart-rx.v
  ./obj_dir/Vtb_fifo_echo | grep SKEW
done
```

```text
SKEW 1.00  FIFO 16 chars  sent  256: returned  256, dropped 0, FIFO max 4, err = 0 (first at char -1)
SKEW 0.99  FIFO 16 chars  sent  256: returned  256, dropped 0, FIFO max 6, err = 0 (first at char -1)
SKEW 0.96  FIFO 16 chars  sent  256: returned  256, dropped 0, FIFO max 14, err = 0 (first at char -1)
SKEW 1.04  FIFO 16 chars  sent  256: returned  256, dropped 0, FIFO max 1, err = 0 (first at char -1)
SKEW 1.00  FIFO  2 chars  sent  256: returned  254, dropped 2, FIFO max 2, err = 1 (first at char 162)
SKEW 1.00  FIFO 16 chars  sent 2000: returned 1991, dropped 9, FIFO max 16, err = 1 (first at char 1296)
SKEW 0.99  FIFO 16 chars  sent 2000: returned 1971, dropped 29, FIFO max 16, err = 1 (first at char 720)
SKEW 0.96  FIFO 16 chars  sent 2000: returned 1912, dropped 88, FIFO max 16, err = 1 (first at char 310)
```

(Run with Verilator 5.042. `SKEW` is one bit of the sender ÷ one bit of the receiver (208 µs). `char -1` means err was never set.)

- With 256 characters, all 256 come back in the 3 cases that dropped characters in 7-7 (no error, 1 % fast, 4 % fast). The FIFO filled up to at most 4, 6 and 14 characters
- With a 2-character FIFO, it fills up at the 162nd character even with 256 and drops 2
- **Sending 2000 characters in a row drops characters even with a 16-character FIFO**, from the 1296th character even with no speed error

## How many characters can be received in a row

Do the same calculation as "Why characters are dropped" in 7-7. The transmitter leaves a gap of 2 clocks (26 µs) after each character, so
the receiver takes 2080 + 26 = 2106 µs to return one character. If the sender keeps sending one character per 2080 µs, it falls 26 µs further behind with each character.
Each time the delay builds up to one character (2080 µs), the FIFO holds one more character, so
**characters that can be received in a row ≈ FIFO depth × 2080 µs ÷ (delay per character)**.

| Sender | Delay per character | Characters until one more | Character at which a 16-character FIFO overflows (calculated) | Simulation |
| --- | --- | --- | --- | --- |
| no error | 26 µs | 80 | 16 × 80 = 1280 | 1296th |
| 1 % fast | 26 + 20.8 = 46.8 µs | 44.4 | 711 | 720th |
| 4 % fast | 26 + 83.2 = 109.2 µs | 19.0 | 305 | 310th |

The simulation is a dozen or so characters longer because 1 to 2 characters are also held inside the transmitter and in `tx_data`.

- When a person types on a terminal, the characters are several ms or more apart, so a FIFO of a few characters is enough. **A FIFO is needed when characters come back to back, from a file or a paste**
- To receive any number of back-to-back characters, do not make the FIFO deeper; **make the exit faster than the entrance**. For this circuit, remove the transmitter gap (2 clocks).
  Even then, if the sender is faster (error on the + side), it overflows some day. Then flow control (RTS/CTS and similar, a line on which the receiver says "wait") is needed
- When the sender is slow (`SKEW 1.04`), the FIFO never fills beyond 1 character

## Instrument settings

The AD3 settings are the same as 7-7 (Protocol UART, 4800 bps, 8N1. Logic reads DIO0 and DIO1). Only the way of sending changes in this exercise.

| Step | What to do |
| --- | --- |
| 1 | put a 200-character string (such as `0123456789` 20 times) in Send of the Protocol UART and send it. There are no gaps between characters |
| 2 | check that the same 200 characters come back on Receive (DIO1) and that the LED on GP25 stays off |
| 3 | do the same with a 1500-character string. The circuit of 7-7 drops about one character in 80, and the circuit of this exercise should start dropping from around 1280 characters (calculated value) |
| 4 | raise the Rate from 4800 bps (4850 bps = 1 % fast) and repeat 3. Does the character where dropping starts come earlier? |

First check that Send of Protocol really leaves no gaps between characters (on Logic, whether the next start bit comes right after the stop bit).
If there are gaps, subtract them from the "delay per character" of the calculation.

## Values to check

Simulation values and calculated values. Not measured with the Pico 2 and AD3.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| echo when 200 characters are sent in a row | 200 characters, LED stays off (0 dropped in 256) | |
| character where dropping starts (4800 bps) | 1296th (1280 by calculation) | |
| character where dropping starts (1 % fast) | 720th (711 by calculation) | |
| characters dropped in 2000 (4800 bps) | 9 | |
| delay per character | 26 µs (the 2-clock transmitter gap) | |

## Verification by simulation

With Verilator 5.042, `sim/10-fifo-echo.v` and `sim/10-fifo-echo-tb.v` were run together with `sim/01-uart-tx.v` of 7-1 and `sim/02-uart-rx.v` of 7-2.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `echo_fifo_top`) | 0 warnings | 0 | Agrees |
| 256 characters (16-character FIFO, 4 errors) | 256 characters, max 4, 6, 14, 1 | same | Agrees |
| 256 characters (2-character FIFO) | 254 characters, err at the 162nd | same | Agrees |
| 2000 characters (16-character FIFO, 3 cases) | 1991, 1971, 1912 characters; 1296th, 720th, 310th | same | Agrees |

## Results on hardware

Two automatic hardware tests ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md) (in Japanese)) were run on a Tang Nano 20K, both at 27 MHz and 16 clocks per bit.
This is 351 times faster than in the text, but the clocks per bit are the same, so the character counts come out the same.

**Sending in a row until it overflows** (2026-12-17, `npm run fpga:hw -- 7-10-long`). The sender was also made inside the FPGA and sent with no gaps.

| Sender and FIFO | Overflow starts at | Returned | Dropped | Most in the FIFO |
| --- | --- | --- | --- | --- |
| no difference, 2000 characters | 1296th | 1991 | 9 | 16 |
| 1 % fast, 2000 characters | 720th | 1971 | 29 | 16 |
| 4 % fast, 2000 characters | 310th | 1912 | 88 | 16 |
| 4 % slow, 2000 characters | no overflow | 2000 | 0 | 1 |
| no difference, 256 characters, 2-character FIFO | 162nd | 254 | 2 | 2 |

**All 4 columns are the same as the simulation** (4 % slow with 2000 characters is a condition not in the text). A circuit broken to say full at 15 characters overflowed from the 1215th with no difference, and failed.

**Waveforms clock by clock** (2026-12-16, `npm run fpga:hw -- 7-10`). 11 correct characters and 1 with no stop bit were put in with no gaps, and 2,048 clocks of waveforms were recorded.
12 characters do not overflow the 16-character FIFO, so a circuit with the FIFO cut to 2 characters and only the transmitter slowed to 24 clocks per bit was put beside it.

| Where to look | Expected | Hardware |
| --- | --- | --- |
| echo of the circuit in the text (16 characters) | the 11 correct characters | all 11 came back in the same order |
| gap between returned characters | 2 clocks | 2 clocks |
| character with no stop bit | discarded, `err` becomes 1 | as expected |
| characters dropped with a 2-character FIFO and a slow transmitter | the 7th and the 10th (calculated) | 2 characters were dropped. The 7th was missing from the echo |
| `err` on overflow | becomes 1 at the end of the 7th character and stays | as expected |
| waveforms of both circuits (2,048 clocks) | same as the simulation | same on every clock |

- No character after the 10th comes back before the recording ends, so the 10th was seen from the number of characters that went into the FIFO (9 of 11)
- The circuit with the head of the FIFO wired straight to the transmitter (`.data(fdata)`) sent the next character on hardware too, and failed

Not checked: operation with the Pico 2 and AD3 (4800 bps), and the light of the LED.

## Sources

Original work. The form of the FIFO is the `fifo4x4` of 10-3, and the receiver and transmitter are the `uart_tx.v` and `uart_rx.v` of 7-1 and 7-2.
How to use the Protocol of the AD3: Digilent's
"Using the Protocol Analyzer".

See also: [FIFO (computing and electronics) (Wikipedia)](https://en.wikipedia.org/wiki/FIFO_(computing_and_electronics))
