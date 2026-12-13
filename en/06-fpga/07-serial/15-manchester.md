---
book: fpga
chapter: 7
id: 7-15
title: Manchester Code
tier: 200
source: 自作
board: BB
device: PICO
ja: a9eb450f9c33b5110b059917d9644fb7dfa0961e
---

# 7-15 Manchester Code

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation
> sent 256 characters at each sender speed up to ±40 %. Writing to the Pico 2 and measuring with the AD3 have not been done.
> The "Values to check" are simulation values and calculated values.

In UART (7-1, 7-2), both sides agreed on the same baud rate, and the receiver looked for the middle of each bit with only its own clock.
The error builds up over one character, so the allowed error was about ±5 % (7-6).

**Manchester code** splits each bit into a first half and a second half and **always changes the line in the middle of the bit**. The receiver can re-align to this middle transition
on every bit, so it can recover the sender's clock from the line (clock recovery). The error does not build up, and the allowed error is large.
In exchange, the line changes up to twice as often as UART (the same bit rate needs twice the bandwidth).

| Bit | First half | Second half | Middle transition |
| --- | --- | --- | --- |
| 0 | 1 | 0 | falling edge |
| 1 | 0 | 1 | rising edge |

(This polarity is the same as IEEE 802.3 (10BASE-T Ethernet). There is also a convention with the opposite polarity.)
When the same value repeats, there is also a transition at the bit boundary (for 0 → 0, 0 → 1 at the boundary). The receiver must **not read the boundary transitions**.

The frame of this exercise is, after an idle (0), **a start 1**, then 8 data bits (LSB first), and finally a return to 0. One bit is 16 clocks
(208 µs (microseconds), with the 13 µs clock), and half is 8 clocks. The received character is sent back in Manchester code (the same form as the echo back of 7-7).

The circuit and wiring are the same as 7-7 (DIO0 of the AD3 sends to GP14, and DIO1 reads the echo from GP15). This exercise uses the same board as the previous one
and changes only the Verilog and how the AD3 sends, so for the schematic and wiring diagram see 7-7.

## How it receives — re-aligning to the middle transition

1. When it sees a rising edge while idle (0), it takes it as the **middle** of the start 1 and starts counting the counter `cnt` from 1
2. Transitions up to 3/4 bit (12 clocks) are bit boundaries, so they are ignored
3. A transition that comes at 12–20 clocks is taken as the middle of the next bit. **A rising edge is a 1, a falling edge a 0.** `cnt` goes back to 1 (re-alignment)
4. If no transition comes by 20 clocks (5/4 bit), it is an error (`err`) and it goes back to idle

```verilog
            if (!busy) begin
                if (x && !x_d) begin busy <= 1'b1; cnt <= 6'd1; nbit <= 4'd0; end   // middle of the start
            end else if (x != x_d && cnt >= WLO) begin          // middle of the next bit
                sh   <= {x, sh[6:1]};                          // a rising edge (x = 1) is a 1. LSB first
                cnt  <= 6'd1;
                nbit <= nbit + 4'd1;
                if (nbit == 4'd7) begin
                    busy <= 1'b0; data <= {x, sh}; valid <= 1'b1;
                end
            end else if (cnt == WHI) begin
                busy <= 1'b0; err <= 1'b1;                     // the middle transition does not come
            end else
                cnt <= cnt + 6'd1;
```

- `x` is the line value through 2 stages of FFs (9-2). The value after the change, `x`, is the bit value itself (1 after a rising edge)
- The transmitter `manch_tx` outputs `~b` in the first half and `b` from the middle. The whole is `sim/15-manchester.v` (transmitter, receiver and the top level `manch_echo_top`)

The Verilator lint gives 0 warnings with `-Wall -Wno-DECLFILENAME`. The Pico 2 pin assignment is the table of 7-7 as it is (`rxd` GP14, `txd` GP15, `led` GP25).
`led` becomes 1 on a receive error or when sending back could not keep up.

### The allowed error (calculation)

If one bit of the sender is S times as long as the receiver's, the middle transition comes 16 S clocks after the previous middle, and a boundary transition 8 S clocks after.

- The middle falls in the window (12–20 clocks): from 12 ≦ 16 S ≦ 20, **0.75 ≦ S ≦ 1.25** (±25 %)
- The boundary (8 S) is before the window: S < 1.5 (covered by the condition above)
- It re-aligns on every bit, so the error is not carried over to the next bit. It does not "build up over 10 bits" as UART does

## Run it — simulation on a PC

The testbench (`sim/15-manchester-tb.v`) sends each bit 208 µs × SKEW long in place of Patterns of the AD3 (with 3 bits of 0 after each frame).
It counts the characters `manch_echo_top` receives and the characters it sends back (read by a second `manch_rx`). For comparison, it also lists the number read when UART (8N1, also with 3 bits of gap) with the same error
is given to the `uart_rx` of 7-2.

```bash
# bash on WSL2
for sk in 1.0 0.95 1.05 0.9 1.1 0.8 1.2 0.75 1.25 0.7 1.3 0.6 1.4; do
  verilator --binary --timing --top-module tb_manch -GSKEW=$sk 15-manchester-tb.v 15-manchester.v 02-uart-rx.v
  ./obj_dir/Vtb_manch | grep SKEW
done
```

```text
SKEW  1.00: Manchester received 256, sent back 256 (of 256), LED = 0 | UART 256
SKEW  0.95: Manchester received 256, sent back 256 (of 256), LED = 0 | UART 230
SKEW  1.05: Manchester received 256, sent back 256 (of 256), LED = 0 | UART 256
SKEW  0.90: Manchester received 256, sent back 256 (of 256), LED = 0 | UART   8
SKEW  1.10: Manchester received 256, sent back 256 (of 256), LED = 0 | UART  16
SKEW  0.80: Manchester received 256, sent back   1 (of 256), LED = 1 | UART   2
SKEW  1.20: Manchester received 256, sent back 256 (of 256), LED = 0 | UART   0
SKEW  0.75: Manchester received 256, sent back   1 (of 256), LED = 1 | UART   0
SKEW  1.25: Manchester received 256, sent back 256 (of 256), LED = 0 | UART   0
SKEW  0.70: Manchester received   0, sent back   0 (of 256), LED = 1 | UART   0
SKEW  1.30: Manchester received   0, sent back   0 (of 256), LED = 1 | UART   1
SKEW  0.60: Manchester received   0, sent back   0 (of 256), LED = 1 | UART   0
SKEW  1.40: Manchester received   0, sent back   0 (of 256), LED = 1 | UART   0
```

(Run with Verilator 5.042. `SKEW` is one bit of the sender ÷ one bit of the receiver (208 µs).)

- **The Manchester receiver reads all 256 characters up to ±25 %, and fails at ±30 %.** This agrees with the calculated 0.75 to 1.25
- UART fails almost completely at ±10 % (at −5 % it misreads 26 characters, the same as the −4.35 to +5.55 % of 7-6)
- That only 1 character of the echo matches at 0.80 and 0.75 is not a receive error. The sender's frame (9 bits + a gap of 3 bits = 12 bits) becomes
  9.6 bits long at 0.8 times, shorter than the echo frame (9 bits + 1 bit of 0 = 10 bits), so the echo cannot keep up and drops characters (the same reason as 7-10).
  The testbench counts in character order, so once one character is dropped, none of the rest match

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Patterns (sending side) | set DIO0 to Custom, with Rate 9.615 kHz (one sample = half a bit, 104 µs), and line up the idle 0, the start `01`, the 16 samples of data (for 0xA5, from the LSB, `01 10 01 10 10 01 10 01`), `00`… Change the Rate by ±20 % and check whether the echo is the same character |
| Logic | enable DIO0 (sending line) and DIO1 (echo). Connect the grounds together (0-4) |
| Time base | 400 µs/div (4 ms over 10 divisions. The 1.87 ms of one frame and the echo fit). Sampling 1 MS/s |
| Trigger | rising edge of DIO0 (middle of the start) |

Check how to enter Custom in Patterns in Digilent's "Using the Pattern Generator", and first see on Logic that DIO0 has the same shape as Fig. 1.

## Expected Logic screen

The edges of one frame of 0xA5 of the simulation and of its echo are copied. The head of the frame sent (the start of the first half of the start bit) is taken as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/15-manchester.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Send 0xA5, the same 0xA5 returns ~1.8 ms later
device: ad3
time: 400us/div
start: -200us
sample: 1MHz
signals:
  RX: dio0 edges -200us=0 104us=1 208us=0 312us=1 520us=0 728us=1 936us=0 1040us=1 1144us=0 1352us=1 1560us=0 1768us=1 1872us=0
  TX: dio1 edges -200us=0 1915.2us=1 2019.2us=0 2123.2us=1 2331.2us=0 2539.2us=1 2747.2us=0 2851.2us=1 2955.2us=0 3163.2us=1 3371.2us=0 3579.2us=1 3683.2us=0
cursors: [156us, 1967.2us]
trigger: RX rising at 104us
```

</details>

- The rising edge at 104 µs is the middle of the start 1. From there a middle comes every 208 µs, with directions 1, 0, 1, 0, 0, 1, 0, 1 (0xA5 read from the LSB)
- The rising edge at 1040 µs is the **boundary** transition between two consecutive 0 bits (not read). The falling edge after it at 1144 µs is the middle of the 5th bit (0)
- It returns to 0 at 1872 µs. TX returns the same pattern from the rising edge at 1915.2 µs (the middle of the start)
- X1 (156 µs) and X2 (1967.2 µs) are in the middle of the second half of the start of the sent frame and of the echo. The 1811.2 µs of ΔX is the echo delay
  (it starts sending 2 to 3 clocks after reading the middle of the last bit, and the middle of the start comes half a bit later)

## Values to check

Simulation values and calculated values. Not measured on hardware.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| length of one bit and half a bit | 208 µs and 104 µs (16 and 8 clocks) | |
| echo delay (between the middles of the starts) | 1811.2 µs | |
| pattern of the echo | the same as the pattern sent | |
| error that can be read (change the Patterns Rate) | reads at ±25 %, not at ±30 % (0.75 to 1.25 times by calculation) | |
| UART with the same error | almost unreadable at ±10 % (7-6: −4.35 to +5.55 %) | |

## Verification by simulation

With Verilator 5.042, `sim/15-manchester.v` and `sim/15-manchester-tb.v` were run together with `sim/02-uart-rx.v` of 7-2.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `manch_echo_top`) | 0 warnings | 0 | Agrees |
| 13 errors | the output above | same | Agrees |
| edges of Fig. 1 | times of the `edge` lines | same times, same values | Agrees |

The combination of a real Pico 2 and AD3 has not been checked.

## Sources

Original work. The polarity of 0 and 1 (IEEE 802.3) and the idea of Manchester code follow
[Manchester code (Wikipedia)](https://en.wikipedia.org/wiki/Manchester_code).
How to use Patterns and Logic of the AD3: Digilent's "Using the Pattern Generator" and "Using the Logic Analyzer" (the site refuses automated fetches, so no URL is given).
