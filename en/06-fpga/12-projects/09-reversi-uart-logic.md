---
book: fpga
chapter: 12
id: 12-9
title: Reading the Reversi UART with Logic — adding the decoder and the 3 state lines
tier: 300
source: 自作。プロトコルは tommie-jp/reversi-uart-protocol v0.2 (CC BY 4.0)
board: BB
device: PICO
ja: 59ff33bc5433d75b0b2421e633822de4350137b2
---

# 12-9 Reading the Reversi UART with Logic — adding the decoder and the 3 state lines

> [!WARNING]
> **This exercise has not been built on hardware.** The character sequences in the figures are drawn from the rules (115200 bps, 8N1), and the answer lines from the PC build of the main loop.
> No measurement with the AD3 has been done. The thinking time (the width of the H of BUSY-GP2) and the time until the LEDs are rewritten are provisional values, to be filled in by measuring.

In 12-2, the Reversi circuit of 12-1 was put on the Soft-FPGA of the Pico 2 and made to talk to a PC in the lines of the Reversi UART protocol.
Fig. 4 of 12-2 looked at one line, receiving `SB` and returning `MOd3`, with the Logic of the AD3.
This exercise reads the same board with the same AD3 wires, and draws the procedure for adding the UART decoder in WaveForms,
where the 3 state LEDs change over an exchange of 5 lines (Fig. 1), and one of those lines zoomed in (Fig. 2).

This exercise has no schematic, wiring diagram or figure of how to connect the Analog Discovery 3. The board and the AD3 wires are the same as in 12-2, and the figures of the previous exercise (Fig. 2 and Fig. 3 of 12-2) are not repeated.
The DIO to enable, the sampling and the trigger are as in the table of "Instrument settings" of 12-2.

## Instrument settings

Add the UART decoders (Fig. 4 of 12-2, and the RX, COPY and PICO rows of Fig. 2 of this exercise) in the Logic of WaveForms as follows.

1. Press the ▼ of the green **+** above the signal list, and choose **UART** from the list that appears. The "Add UART" window opens
2. Set **Name** to `COPY` and **Data** to **DIO 0**
3. Leave **Polarity** at Standard, **Bits** at 8, **Parity** at None and **Stop** at 1 (8N1)
4. Change **Baud** to **Manual** and enter **115200** in **Rate**. With the default Auto Arbitrary, Rate is gray and cannot be entered (it estimates the speed from the waveform)
5. Set **Format** to **ASCII** (ASCII is also the default). With Hexadecimal it shows hex: `S` = 0x53, `B` = 0x42
6. Close with **Add**. Repeat the same steps with Name `PICO` and Data **DIO 1**. When connected through the Debug Probe, also add Name `RX` with Data **DIO 6**

- The names and order of the window's fields and their default values were checked in the help bundled with WaveForms 3.24.4 ("4.6. UART" of `doc/logic.html` and its picture of the "Add UART" window). The choices of Format (ASCII, Decimal, Hexadecimal, Binary) and of Baud (Manual, Auto Standard, Auto Arbitrary) were checked against the names inside the program of the same version. They have not been checked on the screen with an AD3 connected
- Ticking **Bit labels** shows red dashed lines and numbers at the bit boundaries (S for start, P for stop). Use it when counting bit lengths
- CR (0x0D) and LF (0x0A) have no visible shape, so Fig. 4 of 12-2 draws them in hex. The help does not say how they appear in the ASCII display of WaveForms
- In the fences of Fig. 4 of 12-2 and of the figures of this exercise, the `ascii` at the end of the `decode:` lines is the same setting (writing `hex` draws hex)

The lane names of Fig. 4 of 12-2 and of Fig. 1 and Fig. 2 of this exercise are "signal name-Pico 2 pin" (for an LED, "LED number-state-pin"; the states are GAME, WHITE and ERR, as in Fig. 2 and Fig. 3 of 12-2) (names in a logic fence cannot contain parentheses, so the parts are joined with `-`). The mapping to the DIO of the AD3 is as follows.

| Lane | AD3 | Pico 2 pin | Content | Figures |
| --- | --- | --- | --- | --- |
| COPY-GP4 | DIO0 | GP4 (TX of UART1) | copy of the line received from the PC. The decoder row is COPY | Fig. 4 of 12-2, Fig. 2 |
| TX-GP0 | DIO1 | GP0 (TX of UART0) | answer of the Pico 2. The decoder row is PICO | Fig. 4 of 12-2, Fig. 2 |
| BUSY-GP2 | DIO2 | GP2 | H from receiving a line until starting to send the answer (time marker) | Fig. 4 of 12-2, Fig. 2 |
| D1-GAME-GP16 | DIO3 | GP16 | game in progress (LED D1, green) | Fig. 4 of 12-2, Fig. 1, Fig. 2 |
| D2-WHITE-GP17 | DIO4 | GP17 | game in progress and I am white (LED D2, yellow) | Fig. 4 of 12-2, Fig. 1, Fig. 2 |
| D3-ERR-GP18 | DIO5 | GP18 | returned an error to the last line (LED D3, red) | Fig. 4 of 12-2, Fig. 1, Fig. 2 |
| RX-GP1 | DIO6 | GP1 (RX of UART0) | the characters the PC sent, as they are. Visible **only when connected through the Debug Probe** (over USB nothing comes on the wire). The decoder row is RX | Fig. 4 of 12-2, Fig. 2 |

When connected through the Debug Probe, adding DIO6 on GP1 (the Probe → Pico 2 wire itself) also lets you read the time the characters the PC sent arrived.
The copy (DIO0) comes out after the Pico 2 has finished receiving, so the arrival time cannot be read from it. When connected over USB, the arrival time cannot be measured with Logic.

## Expected Logic screen

### Looking at the 3 state lines over a long window

The PC sends the 5 lines `SW` `MOd3` `MOz9` `PI` `EW` 4 ms apart (the interval was chosen as an example. play.py sends as soon as it has the answer, so the lines come closer together).
Each change is placed at the moment the line's LF has been received (the end of the stop bit of the last character of the line). The time to examine the line (tens of µs, estimate) cannot be seen at this scale.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/09-reversi-uart-logic-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 SW starts, MOz9 errs, PI clears, EW ends
device: ad3
time: 2ms/div
start: 0s
sample: 100kHz
signals:
  D1-GAME-GP16: dio3 edges 0s=0 1ms=1 17ms=0
  D2-WHITE-GP17: dio4 edges 0s=0 1ms=1 17ms=0
  D3-ERR-GP18: dio5 edges 0s=0 9ms=1 13ms=0
cursors: [1ms, 5ms, 9ms, 13ms, 17ms]
trigger: D1-GAME-GP16 rising at 1ms
```

</details>

- The lane names and their pins are as in the table of "Instrument settings" above
- The lines exchanged are not drawn in the figure but written in the next table. At 2 ms/div one character is about 3 px, so the UART wires (`RX-GP1`, `COPY-GP4`, `TX-GP0`) would be filled solid and no characters would fit in the decoder boxes. Read the characters zoomed in to 100 µs/div as in Fig. 2

| Cursor | Time (LF received) | RX (line the PC sent, with the Debug Probe) | COPY (copy) | PICO (answer of the Pico 2) | D1 GAME | D2 WHITE | D3 ERR |
| --- | --- | --- | --- | --- | --- | --- | --- |
| X1 | 1 ms | `SW` | `SW` | (no answer) | 🟢 on | 🟡 on | ⚫ |
| X2 | 5 ms | `MOd3` | `MOd3` | `MOc3` | 🟢 | 🟡 | ⚫ |
| X3 | 9 ms | `MOz9` | `MOz9` | `-04 bad coord` | 🟢 | 🟡 | 🔴 on |
| X4 | 13 ms | `PI` | `PI` | `+PI` | 🟢 | 🟡 | ⚫ off |
| X5 | 17 ms | `EW` | `EW` | (no answer) | ⚫ off | ⚫ off | ⚫ |

The cursors are the names of the vertical lines of Fig. 1 (X1–X5). 🟢 🟡 🔴 are on, ⚫ is off. Each row shows the LEDs after that line is received, and the cells with a word are what that line changed

- RX finishes sending at the time LF is received, and COPY and PICO come out right after it (the same order as Fig. 4 of 12-2). The answers of PICO were obtained by feeding the same 5 lines to the PC build of the main loop (`sim/02-reversi-uart-pcstub`)
- The `SW` at 1 ms turns on D1 (green) and D2 (yellow). The Pico 2 is white, so it returns no answer
- The `MOd3` at 5 ms is a legal move, so the Pico 2 returns its own move `MOc3`, and the state does not change
- The `MOz9` at 9 ms is a miswritten coordinate, so it returns `-04 bad coord` and D3 (red) turns on. The `PI` at 13 ms returns `+PI`, so D3 turns off
- The `EW` at 17 ms ends the game, and D1 and D2 turn off
- The cursors X1–X5 are at 1, 5, 9, 13 and 17 ms (all where LF was received). The table under the figure shows, for each one, the values of D1–D3 at that time and the difference from X1 (the start of the game) (the difference of X5, 16 ms, is the length of the game in this example)
- GP2 (BUSY) is not in this figure. Its pulse is tens of µs wide (provisional value), and at 2 ms/div it would be filled solid and unreadable. Measure the width at the scale of Fig. 4 of 12-2

### Zooming in on one line

Around 13 ms (`PI`) of Fig. 1, zoomed in to 100 µs/div. Read it in 2 levels: Fig. 1 is the upper level (the whole), Fig. 2 the lower level (the character timing of one line).
The times are placed as in Fig. 4 of 12-2 (the time to examine the line, 0.035 ms, and the 0.002 ms until the LEDs are rewritten are provisional values).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/09-reversi-uart-logic-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 13 ms of Fig. 1 zoomed, PI in, +PI out, ERR off
device: ad3
time: 100us/div
start: 12.6ms
axis: ms
sample: 1MHz
signals:
  RX-GP1: dio6 pattern 11000001010101001001010101100001001010000111 bit 8.681us from 12.635398ms
  COPY-GP4: dio0 pattern 11000001010101001001010101100001001010000111 bit 8.681us from 12.989638ms
  TX-GP0: dio1 pattern 110110101001000001010101001001010101100001001010000111 bit 8.681us from 13.017638ms
  BUSY-GP2: dio2 edges 0s=0 13ms=1 13.035ms=0
  D1-GAME-GP16: dio3 high
  D2-WHITE-GP17: dio4 high
  D3-ERR-GP18: dio5 edges 0s=1 13.037ms=0
decode:
  RX: uart RX-GP1 baud 115200 8N1 ascii
  COPY: uart COPY-GP4 baud 115200 8N1 ascii
  PICO: uart TX-GP0 baud 115200 8N1 ascii
cursors: [13ms, 13.035ms]
trigger: BUSY-GP2 rising at 13ms
```

</details>

- BUSY-GP2 goes H where `RX-GP1` has finished receiving the LF of `PI` (13.000 ms). Reception started at 12.653 ms (4 characters in 0.347 ms)
- `COPY-GP4` puts out the copy from 13.007 ms, after reception has finished. `TX-GP0` returns `+PI` from 13.035 ms, where BUSY-GP2 returns to L
- D3-ERR has been on since the error of `MOz9` at 9 ms. `PI` is not an erroneous line, so D3 turns off after the answer starts being sent (13.037 ms, provisional position)
- D1-GAME and D2-WHITE stay H, because a game is in progress and the Pico 2 is white
- ΔX (Δ is delta, 0.035 ms = 35 µs) is the time from receiving `PI` until the answer starts (provisional). It is measured the same way as Fig. 4 of 12-2
- The time-axis labels are put in ms with `axis: ms` (from logic-fence 0.3.0. Without it, at 100 µs/div one division is below 1, so the labels would be in µs). The readout table has 4 significant digits, so X2 is rounded to 13.04 ms and ΔX comes out as 35 µs

## Values to check

| Item | Value | Where it came from |
| --- | --- | --- |
| answers to the 5 lines (`SW` `MOd3` `MOz9` `PI` `EW`) | (no answer), `MOc3`, `-04 bad coord`, `+PI`, (no answer) | PC build of the main loop (`sim/02-reversi-uart-pcstub`) |
| changes of the 3 state lines | `SW` turns D1 and D2 on. `MOz9` turns D3 on, and `PI` turns it off. `EW` turns D1 and D2 off | (same). The order follows the same rules as layer A of 12-2 |
| difference from X1 to X5 in Fig. 1 | 16 ms (the length of the game in this example. The 4 ms sending interval was chosen as an example) | Fig. 1 |
| length of the 4 characters of `PI\r\n` | 0.347 ms (86.8 µs per character) | calculated value |
| from receiving `PI` until starting to return `+PI` | (to be measured) µs. The 35 µs of ΔX in Fig. 2 is a provisional value | ΔX of Fig. 2 |

What has not been checked: decoding on the AD3 (the window's fields of WaveForms were checked only against the help and the names in the program), and the width of BUSY-GP2 and the times the LEDs change on hardware.

## Sources

Original work.

- Rules for the lines: the README of [tommie-jp/reversi-uart-protocol](https://github.com/tommie-jp/reversi-uart-protocol) (draft v0.2, CC BY 4.0). §7 line format and answer codes
- Kinds of decoders of the Logic of the AD3 and the UART settings (Data, Polarity, Bits, Parity, Stop, Baud, Rate, Start, Format): the help bundled with WaveForms 3.24.4 ("3. Signal Grid" and "4.6. UART" of `doc/logic.html`). The list of decoders is Bus, SPI, SPI MOSI/MISO, I2C, UART, 1-Wire, CAN, GPIB, HDMI CEC, I2S, JTAG, LIN, Manchester, PWM, QuadDec, SAE J1850, SWD, USART PS/2, Custom, and there is no USB
