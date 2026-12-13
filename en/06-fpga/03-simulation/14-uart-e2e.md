---
book: fpga
chapter: 3
id: 3-14
title: End-to-end protocol regression — sending UART characters through
tier: 200
source: 自作
board: —
device: SIM
ja: 0b86d9df3c5ebb46e82d0e429b9d0c8147f5d7d8
---

# 3-14 End-to-end protocol regression — sending UART characters through

The tests so far put values on the circuit's input pins and compared the values on its output pins.
For communication circuits that is not enough. With reception, buffering and transmission connected, you want to see **whether the characters sent down the line come back correctly from the line**.
A test that goes all the way from entrance to exit is called an **E2E** (end-to-end) test.

In this exercise, the echo-back of 7-7 (a circuit that returns the characters it receives) is used as a closed box, and strings of characters are sent through it by a UART sender and receiver written in C++.
Several situations (cases) are put in a table and run together every time, to check that the results are the same as before. This is called a **regression test**.
Its purpose is to check, after every fix, that the fix has not broken the part you meant to fix or something else.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- The circuit under test is `echo_top` of 7-7 (containing `uart_tx` of 7-1 and `uart_rx` of 7-2). Without reading inside, it can be treated as "a box that receives 4800 bps 8N1 characters and returns them"
- **A UART sender and receiver in C++** are placed inside the testbench. The sender drives `rxd` at 16 clocks per bit; the receiver looks at `txd` every clock and
  reads a bit 8 clocks after the falling edge (the middle of the start bit) and every 16 clocks from there
- For each case, the string of characters sent is compared with the string returned. If all agree and the stop bits are 1 (no framing errors), it is PASS
- A case marked as a **known failure** is supposed to fail as things stand. If it fails, it is XFAIL (failed as expected); if it passes, XPASS (it got fixed, or the test broke).
  The regression test decides pass or fail by the number of "results different from expected" and returns it as the exit code
- The clock is 76,923 Hz (13 µs per clock), as in 7-7, and one bit is 16 clocks = 208 µs (4800 bps)

## Flow diagram

Fig. 1 is the flow of running one case.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/14-uart-e2e.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The C++ sender puts characters on rxd, the C++ receiver picks them up from txd, and they are compared with what was sent

rectangle "table of cases\n(characters, gap, known failure)" as CASES #FFF8E1
rectangle "C++ sender\n8N1, 16 clocks/bit" as TX #FFF8E1
rectangle "echo_top (7-7)\nuart_rx → buffer → uart_tx" as DUT #E6F4EA
rectangle "C++ receiver\nreads in the middle of each bit" as RX #FFF8E1
rectangle "compare\nPASS / FAIL / XFAIL / XPASS" as CMP

CASES --> TX
TX --> DUT : rxd
DUT --> RX : txd
RX --> CMP : characters returned
CASES --> CMP : characters sent
@enduml
```

</details>

## Testbench

The whole thing is in `sim/14-uart-e2e-tb.cpp`. The table of cases and the C++ receiver are shown.

```cpp
// tb_e2e.cpp (excerpt)
const std::vector<Case> cases = {
    {"text-gap4",    text, 4, false},       // the 14 characters of "Hello, FPGA!\r\n", 4 clocks between characters
    {"all256-gap4",  all,  4, false},       // the 256 characters 0x00 to 0xFF
    {"text-gap0",    text, 0, false},       // no gap between characters
    {"all256-gap0",  all,  0, true},        // 7-7: with a gap of 0, 3 characters are lost (known failure)
};

struct Receiver {                           // UART receiver in C++
    void step(int line) {                   // pass txd every clock
        if (count < 0) {
            if (prev == 1 && line == 0) { count = 0; bit = 0; shreg = 0; }   // start of the start bit
        } else {
            count++;
            if (count == kBit / 2 + bit * kBit) {                        // middle of the bit (kBit = 16)
                if (bit >= 1 && bit <= 8) shreg |= line << (bit - 1);
                if (bit == 9) {                                         // stop bit
                    if (line == 1) got.push_back(shreg);
                    else frame_errors++;
                    count = -1;
                }
                bit++;
            }
        }
        prev = line;
    }
};
```

- The sender puts the 10 bits `{stop, 8 data bits, start}` on `rxd`, from the bottom up, 16 clocks per bit. After each character it puts 1 for `gap` clocks
- Each case starts after `rst` is held at 1 for 4 clocks. The receiver runs only after the reset (so that `txd` during the reset is not mistaken for a character)
- After the last character is sent, it waits 30 bit times before comparing
- `rxd` and `txd` of the first case (`text-gap4`), up to 6 ms after the reset, are written to `trace.txt`. It was used for Fig. 2

## Run it

The three files of 7-7 are used as they are.

```bash
# bash on WSL2
E=../07-serial/sim
verilator --lint-only -Wall --top-module echo_top $E/07-echo.v $E/01-uart-tx.v $E/02-uart-rx.v
verilator -Wall --cc --exe --build --top-module echo_top \
          $E/07-echo.v $E/01-uart-tx.v $E/02-uart-rx.v tb_e2e.cpp
./obj_dir/Vecho_top ; echo "exit code $?"
```

Lint gave no warnings other than `DECLFILENAME` for the file names. The result was as follows, and the exit code was 0.

```text
PASS  text-gap4      sent  14, returned  14, frame errors 0, err=0
PASS  all256-gap4    sent 256, returned 256, frame errors 0, err=0
PASS  text-gap0      sent  14, returned  14, frame errors 0, err=0
XFAIL all256-gap0    sent 256, returned 253, frame errors 0, err=1, first difference at character 81 (sent 0x51, returned 0x52)
0 unexpected results out of 4
```

- The 14 characters with no gap (`text-gap0`) passed. The loss in 7-7 happens about 80 characters in, when the delay has built up to one character, so it does not happen with 14 characters
- For 256 characters (`all256-gap0`), 253 characters came back, the same as the result of 7-7, and character 81 (0x51) was missing. It is a known failure, so it is XFAIL and is not counted in the overall verdict
- All four cases took less than 0.01 seconds on this PC (WSL2)

### Breaking the transmitter to fail the regression

A copy of `uart_tx` of 7-1 was given a mistake that counts one clock fewer per bit (`sim/14-uart-e2e-bad-tx.v`). One bit becomes 15 clocks (195 µs), sending about 6 % fast.

```text
-    localparam integer LAST = DIV - 1;
+    localparam integer LAST = DIV - 2;
```

With `uart_tx` replaced by this file, the same regression test gave the following. The exit code was 1.

```text
FAIL  text-gap4      sent  14, returned  14, frame errors 0, err=0, first difference at character 0 (sent 0x48, returned 0x88)
FAIL  all256-gap4    sent 256, returned 256, frame errors 0, err=0, first difference at character 0 (sent 0x00, returned 0x80)
FAIL  text-gap0      sent  14, returned  14, frame errors 0, err=0, first difference at character 0 (sent 0x48, returned 0x88)
XFAIL all256-gap0    sent 256, returned 256, frame errors 0, err=0, first difference at character 0 (sent 0x00, returned 0x80)
3 unexpected results out of 4
```

- The receiver reads every 16 clocks, so against 15-clock bits it reads one clock later with each bit.
  By the time it reads the 8th bit it is 8 clocks (half a bit) off, and the 1 of the stop bit goes into the top data bit (0x00 → 0x80)
- A test that looks only at the number of characters and framing errors would let this mistake through. **Comparing the contents of the characters** is the job of an E2E test
- The fourth case stayed XFAIL. But it fails in a different way (not 253 characters with `err=1`, but all 256 characters wrong).
  A known-failure mark looks only at "it fails", so it can hide a new mistake. For a known failure, it is better to also write down how it fails (the number of characters returned and so on) and compare that too

## Instrument settings

Nothing is built, so no instrument is used. The first 5 ms of `text-gap4` with the correct circuit is drawn from `trace.txt` in Fig. 2, in the same form as a logic analyzer screen,
with a UART decode (4800 bps, 8N1). It is not a waveform measured on hardware. Time 0 is when the reset is released.
Cursor X1 is placed at the start of the start bit of the first character on `rxd` (429 µs), and X2 at the start of the start bit of the reply on `txd` (2,470 µs).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/14-uart-e2e.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 text-gap4 start. H, e in, H out
device: generic
window: 5ms
axis: ms
signals:
  rxd: edges 0us=1 429us=0 1261us=1 1469us=0 1885us=1 2093us=0 2301us=1 2561us=0 2769us=1 2977us=0 3185us=1 3393us=0 3809us=1 4225us=0 4433us=1 4693us=0
  txd: edges 0us=1 2470us=0 3302us=1 3510us=0 3926us=1 4134us=0 4342us=1 4602us=0
decode:
  RX: uart rxd baud 4800 8N1 ascii
  TX: uart txd baud 4800 8N1 ascii
cursors: [429us, 2470us]
```

</details>

Fig. 2 is the start of `text-gap4`: `H` and `e` are sent on rxd, and `H` comes back on txd (4800 bps).

## Values to check

| Where to look | Value | How to read it |
| --- | --- | --- |
| Length of one character | 10 bits × 208 µs = 2,080 µs | from 429 µs of the first character on `rxd` to the start of the second at 2,561 µs is 2,132 µs (including the 4-clock = 52 µs gap between characters) |
| X1 → X2 | 2,041 µs | from the start of the sent character to the start of the reply. The receiver settles the character in the middle of the stop bit before sending, so it is about one character late |
| Decode | RX: `H`, `e`; TX: `H` | only frames that fit inside the 5 ms window can be decoded |
| Regression of the correct circuit | 3 PASS, 1 XFAIL, 0 unexpected results | exit code 0 |
| Regression of the circuit with the broken transmitter | 3 FAIL, 1 XFAIL, 3 unexpected results | exit code 1 |

- The Verilog testbench of 7-7 measures the same delay as 2,047.5 µs. The way the sender starts (the clock phase) differs, so they differ by about half a clock
- A regression against the Protocol tool of a real AD3 is done after the circuit is built in 7-7. The table of cases in this exercise can be used as it is as the procedure for the hardware test

## Verification by simulation

`sim/07-echo.v`, `sim/01-uart-tx.v` and `sim/02-uart-rx.v` of 7-7 (in sim/ of 07-serial) were run again with `sim/14-uart-e2e-tb.cpp` in Verilator 5.042.
The wrong circuit was made by replacing `01-uart-tx.v` with `sim/14-uart-e2e-bad-tx.v`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| 4 cases with the correct circuit | PASS, PASS, PASS, XFAIL (253 characters, character 81, err=1), exit code 0 | same | Agrees |
| Number of characters with the loss | 253, the same as 7-7 | same | Agrees |
| Broken circuit | 3 FAIL (0x48 → 0x88, 0x00 → 0x80), 1 XFAIL (256 characters), exit code 1 | same | Agrees |
| Times in Fig. 2 | rxd 429 µs, txd 2,470 µs | agree with `trace.txt` | Agrees |
| Decode in Fig. 2 | RX `H`, `e`; TX `H` | agrees with the decode of `check` | Agrees |
| lint | only `DECLFILENAME` | same | Agrees |

## Sources

Original work. The circuits under test are those of 7-1, 7-2 and 7-7 of this book.

See also: [UART (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/UART), [Regression testing (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E5%9B%9E%E5%B8%B0%E3%83%86%E3%82%B9%E3%83%88), [Verilator manual](https://www.verilator.org/guide/latest/)
