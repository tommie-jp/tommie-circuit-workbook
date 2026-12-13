---
book: fpga
chapter: 7
id: 7-11
title: Parsing a Text Protocol — RUP
tier: 200
source: reversi-uart-protocol (RUP) ドラフト v0.2
board: BB
device: PICO
ja: 192b1e533c14718cc15002507b47e3c72dc2ecce
---

# 7-11 Parsing a Text Protocol — RUP

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation
> sent 14 kinds of line and checked the responses. Writing to the Pico 2 and measuring with the AD3 have not been done.
> The "Values to check" are simulation values and calculated values.

The echo back of 7-7 returned the characters it received as they were. In this exercise the received characters are **read as lines, their meaning is parsed**, and a response is returned.
What it reads is only the following lines of RUP ([reversi-uart-protocol](https://github.com/tommie-jp/reversi-uart-protocol), a human-readable text protocol for a homemade CPU and a PC
to play reversi over UART). It is the entry point for playing against a PC in 12-2.

| Line received | Meaning | Line returned |
| --- | --- | --- |
| `PI` CR LF | are you alive (ping) | `+PI` CR LF |
| `VE` CR LF | protocol version | `+VE02` CR LF |
| `MOd3` CR LF | the opponent placed at d3 | none (remembers the coordinates) |
| `SB` `SW` `PA` `EB` `EW` `ED` CR LF | notices of first player, second player, pass, end of game | none |
| `BO` + 64 characters CR LF | the board | none (discarded in this exercise) |
| CR LF only (empty line) | only Enter was pressed on the terminal | none |
| a line that does not follow the rules | | `-` + 2-digit number CR LF |

The numbers for lines that break the rules follow the RUP table: `-04` coordinate error (`MOz9`), `-02` lowercase command (`pi`),
`-03` a line ending that is not CR LF (`PI` LF), `-01` unknown command, `-00` anything else (here, a line that is too long).
One more: **if no character comes for 100 ms in the middle of a line, skip to the next LF** (the RUP inter-character timeout).

The speed is not the 9600 bps that RUP lists but **4800 bps**, the same as 7-1 to 7-7. With the 13 µs (microsecond) clock of the Soft-FPGA,
the receiver of 7-2 (ticking at 16 times) can read only up to 4800 bps (7-6, 7-17). RUP says "you may choose a speed at which the CPU runs stably".

The circuit and wiring are the same as 7-7 (GP14 of the Pico 2 receives, GP15 sends, DIO0 and DIO1 of the AD3). This exercise uses the same board as the previous one
and changes only the Verilog, so for the schematic and wiring diagram see 7-7.

## The 2 parts that parse a line

1. **Collect the line**: until LF comes, remember the number of characters before CR, `n` (capped at 5), and the first 4 characters `c0`–`c3`. Also remember whether CR came (`cr`) and whether something other than LF came after CR (`bad_eol`)
2. **Judge on LF**: choose one response from what was remembered (the combinational `verdict`). The response is handed one character at a time to the transmitter of 7-1

The judgments are applied from the top in order. The order matters: for example, `pi` is caught as "lowercase" before "unknown command".

```verilog
    always @* begin
        verdict = R_NONE;
        mo_ok   = 1'b0;
        if (!cr || bad_eol)                                  verdict = R_E03;   // LF only, or another character after CR
        else if (n == 3'd0)                                  verdict = R_NONE;  // empty line
        else if (n == 3'd1)                                  verdict = R_E01;   // only 1 character
        else if (is_cmd(c0, c1, "BO"))                       verdict = R_NONE;  // the board is discarded
        else if (n == 3'd5)                                  verdict = R_E00;   // too long
        else if (n >= 3'd2 && (is_low(c0) || is_low(c1)) && ...)  verdict = R_E02;   // lowercase
        else if (n == 3'd2 && is_cmd(c0, c1, "PI"))          verdict = R_PI;
        else if (n == 3'd2 && is_cmd(c0, c1, "VE"))          verdict = R_VE;
        ...
        else if (is_cmd(c0, c1, "MO")) begin
            if (n == 3'd4 && c2 >= "a" && c2 <= "h" && c3 >= "1" && c3 <= "8") mo_ok = 1'b1;
            else                                             verdict = R_E04;
        end else                                             verdict = R_E01;   // unknown command
    end
```

- In Verilog, `"PI"` is a 16-bit number (0x5049). `{c0, c1} == "PI"` compares the 2 characters at once
- **It does not remember the whole line.** The longest RUP line is the 68 characters of `BO`, but this exercise reads meaning only from the first 4 characters, so it keeps only 4 characters + the character count.
  `BO` is discarded whatever its character count. Keeping a whole line would need RAM (10-2) or the FIFO of 7-10
- The response characters are returned by the function `rchar(response number, character index)`. For `+VE02` CR LF, character 0 is `+`, character 6 is LF, and character 7 is 0 (end)

The whole is `sim/11-rup.v` (about 150 lines). If the next line ends while a response is still being sent, one response is kept waiting (`pend`).
The Verilator lint gives 0 warnings with `-Wall -Wno-DECLFILENAME` (`rup_top` as top, with the 2 files of 7-1 and 7-2 added).

### Pico 2 pin assignment

The same as the table of 7-7 (`rxd` GP14, `txd` GP15, `smp` GP16, `led` GP25). `led` lights on receiving a correct `MO` and goes out when an error is returned.
`mo_col` and `mo_row` (the coordinates) are outputs for watching in the simulation and are not brought out to pins.

## Run it — simulation on a PC

The testbench (`sim/11-rup-tb.v`) sends lines at 4800 bps in place of a terminal and prints the returned characters one line at a time.
Lines are 100 bits (20.8 ms) apart. The 100 ms timeout is checked by sending `P`, waiting 150 ms, and then sending `I` CR LF.

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_rup 11-rup-tb.v 11-rup.v 01-uart-tx.v 02-uart-rx.v
./obj_dir/Vtb_rup | grep -v edge
```

```text
send: PI\r\n
    response: +PI\r\n
send: VE\r\n
    response: +VE02\r\n
send: MOd3\r\n
    mo_col = 3 (d), mo_row = 2 (3), led = 1
send: MOz9\r\n
    response: -04\r\n
send: pi\r\n
    response: -02\r\n
send: PI\n
    response: -03\r\n
send: AA\r\n
    response: -01\r\n
send: \r\n (empty line)
send: SB\r\n
send: PIPI\r\n
    response: -01\r\n
send: PINGO\r\n
    response: -00\r\n
send: BO + 64 chars + \r\n
send: P, wait 150 ms, I\r\n
send: PI\r\n
    response: +PI\r\n
```

(Run with Verilator 5.042. The `edge` lines are the edges of the first `PI`, the source of Fig. 1.)

- Nothing is returned for the empty line, `SB`, `BO` and `MOd3`. `MOd3` put the coordinates into column 3 (d) and row 2 (the row of 3, counting from 0)
- With 150 ms between `P` and `I`, the `I` CR LF is discarded and nothing comes back (not `-01`). The next `PI` gets `+PI`
- `PIPI` was made `-01` as a 4-character unknown command, and `PINGO`, with 5 or more characters, `-00` as a line that is too long. RUP sets no number for either, so this is a decision of this exercise

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Protocol | UART. TX = DIO0, RX = DIO1, 4800 bps, 8 bits, no parity, 1 stop. Send `PI` and CR LF (0x0D 0x0A) with Send. How to enter CR LF differs between versions of WaveForms, so check that 0x0D 0x0A appear in the Logic decoding. `+PI` appears in Receive. The procedure is Digilent's "Using the Protocol Analyzer" |
| Logic | enable DIO0 (lines sent) and DIO1 (responses) and add 2 UART decoders (4800 bps, 8N1). Connect the grounds together (0-4) |
| Time base | 2 ms/div (20 ms over 10 divisions. The 4 characters sent and the 5 characters of the response fit). Sampling 1 MS/s |
| Trigger | falling edge of DIO0 (start bit of `P`) |

When trying it with a terminal (such as Tera Term), set the line ending sent to CR+LF (the RUP rule). With CR only or LF only, `-03` comes back.

## Expected Logic screen

The edges of the first `PI` CR LF of the simulation and of its response are copied. The falling edge of the start bit of `P` is taken as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/11-rup.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Send PI CR LF, +PI CR LF returns right after LF
device: ad3
time: 2ms/div
start: -1ms
sample: 1MHz
signals:
  RXD: dio0 edges -1ms=1 0s=0 1040us=1 1248us=0 1456us=1 1664us=0 1872us=1 2080us=0 2288us=1 2496us=0 2912us=1 3120us=0 3536us=1 3744us=0 3952us=1 4160us=0 4368us=1 4576us=0 4784us=1 5200us=0 6032us=1 6240us=0 6656us=1 6864us=0 7072us=1 7280us=0 8112us=1
  TXD: dio1 edges -1ms=1 8287.5us=0 8495.5us=1 8911.5us=0 9119.5us=1 9327.5us=0 9535.5us=1 9743.5us=0 10159.5us=1 10393.5us=0 11433.5us=1 11641.5us=0 11849.5us=1 12057.5us=0 12265.5us=1 12499.5us=0 12707.5us=1 12915.5us=0 13331.5us=1 13539.5us=0 13955.5us=1 14163.5us=0 14371.5us=1 14605.5us=0 14813.5us=1 15021.5us=0 15229.5us=1 15645.5us=0 16477.5us=1 16711.5us=0 17127.5us=1 17335.5us=0 17543.5us=1 17751.5us=0 18583.5us=1
decode:
  IN: uart RXD baud 4808 8N1 hex
  OUT: uart TXD baud 4808 8N1 hex
cursors: [6344us, 8391.5us]
trigger: RXD falling at 0s
```

</details>

- The decoding is shown in hexadecimal. The decoding speed of the figure is set to 4808 bps (one bit 208 µs). Both the testbench sender and the Pico 2 transmitter use one bit = 208 µs (16 clocks), and reading at 4800 bps (208.3 µs) mistakes the head of the 2nd character from a sender that leaves no gaps. IN is 0x50 (`P`), 0x49 (`I`), 0x0D (CR), 0x0A (LF), and OUT is 0x2B (`+`), 0x50, 0x49, 0x0D, 0x0A
- X1 (6344 µs) is in the middle of the start bit of LF, and X2 (8391.5 µs) in the middle of the start bit of the response `+`. The 2047.5 µs of ΔX is
  "from the head of LF to the head of the response", the same as the echo delay of the echo back of 7-7. The receiver (7-2) settles the character in the middle of the stop bit of LF (8216 µs), and
  the start bit of the response begins 71.5 µs later
- Response characters start every 2106 µs, 26 µs longer than the received characters (every 2080 µs). This is the transmitter gap of 7-1 (2 clocks) (the same as the calculation of 7-10)

## Values to check

Simulation values and calculated values. Not measured on hardware.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| response to `PI` | `+PI` CR LF | |
| response to `VE` | `+VE02` CR LF | |
| `MOd3`, `SB`, empty line, `BO`… | no response | |
| `MOz9`, `pi`, `PI` LF, `AA` | `-04`, `-02`, `-03`, `-01` | |
| from the head of LF to the head of the response (ΔX) | 2047.5 µs | |
| from the middle of the LF stop bit to the head of the response start bit | 71.5 µs | |
| from starting to send `PI` CR LF until the response ends | 18.79 ms (end of the last stop bit of the response) | |
| when stopped for 150 ms in the middle of a line | nothing comes back (discarded) | |

In 12-2, the board and moves are added to this way of reading lines, and it plays against a PC.

## Verification by simulation

With Verilator 5.042, `sim/11-rup.v` and `sim/11-rup-tb.v` were run together with `sim/01-uart-tx.v` of 7-1 and `sim/02-uart-rx.v` of 7-2.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `rup_top`) | 0 warnings | 0 | Agrees |
| responses to the 14 kinds of line | the output above | same | Agrees |
| coordinates of `MOd3` | column 3, row 2, `led` = 1 | same | Agrees |
| edges of Fig. 1 | times of the `edge` lines | same times, same values | Agrees |

The combination of a real Pico 2, the AD3 and terminal software has not been checked.

## Sources

The line rules (CR LF, 2-character uppercase commands, `+` and `-` responses, the response numbers, the 100 ms timeout, the 64 characters of `BO`) follow
the specification (draft v0.2) of [reversi-uart-protocol](https://github.com/tommie-jp/reversi-uart-protocol). The text is not copied; only the parts used in this exercise were rewritten.
The receiver and transmitter are the `uart_tx.v` and `uart_rx.v` of 7-1 and 7-2. How to use the Protocol of the AD3: Digilent's
"Using the Protocol Analyzer".
