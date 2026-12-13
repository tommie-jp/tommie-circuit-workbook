---
book: fpga
chapter: 12
id: 12-2
title: Playing Reversi against a PC over UART
tier: 300
source: 自作。プロトコルは tommie-jp/reversi-uart-protocol v0.2 (CC BY 4.0)。Pico SDK でのビルドは tommie-jp/Soft-FPGA-Reversi (MIT) に倣った
board: BB
device: PICO
ja: 2b818e7ba18895c63f5a8970510b9dae86bdbb0b
---

# 12-2 Playing Reversi against a PC over UART

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built as far as the `.uf2`, loaded on an RP2350 emulator (picoemu),
> and made to play 200 games over UART0. On a PC, the same program ran with a stand-in stdio and played 200 games against the PC-side program.
> Writing to a real Pico 2, playing against a PC over USB and the Debug Probe, and measuring with the AD3 have not been done.
> picoemu does not bring USB out, so the USB path has not been checked on picoemu either.
> The time entries in "Values to check" are to be filled in after measuring.

Put the Reversi accelerator made in 12-1 on the Pico 2 Soft-FPGA and **make it play against a PC**.
The PC connects through the Pico 2 **USB** port (a virtual serial port). One USB cable gives power, programming and play.
With a Raspberry Pi Debug Probe you can also connect to UART0 of the Pico 2 (GP0, GP1). With the same `.uf2`, either path talks the same way.
The PC sends one line at a time, such as "you start as black" or "the opponent played d3", and the Pico 2 returns its own move as one line.
The line rules follow the [Reversi UART protocol](https://github.com/tommie-jp/reversi-uart-protocol) (v0.2), made so that a homemade CPU can play against a PC.
Anything that speaks the same rules can play against it, whether the opponent is PC software or a CPU someone else built on an FPGA.

The work is split three ways.

| Work | Who does it | Reason |
| --- | --- | --- |
| Turn USB and UART bits into characters | the USB and UART blocks of the Pico 2 (hardware) and the SDK stdio | 7-1 and 7-2 wrote the UART in Verilog. This exercise focuses on the board calculation, so it leaves this to blocks the Pico 2 already has |
| Read a line and answer by the rules | the main loop in C | work that branches by comparing strings of characters. Work with many branches suits a CPU |
| Legal moves, stones to flip, best move | the circuit of 12-1 (Verilator C++) | work that checks 64 squares at the same time. It suits a circuit |

Soft-FPGA-Reversi writes even the line reading in Verilog (`rtl/proto.v`), but this exercise limits the circuit to the board calculation.
The UART is not read bit by bit at 115200 bps in Verilog because one clock of the Soft-FPGA can be slower than one bit, 8.7 µs (5-6).

The PC-side program (play.py), the procedure for a game, and the check that ran 200 games on a PC and on picoemu to compare the circuit build with the C build are split out into 12-8.

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Link to the PC | by default the Pico 2 USB port (CDC; the PC sees a serial port). With a Debug Probe you may also connect its UART terminals (3.3 V) to GP0 and GP1 | so it can be built without a Probe. The Probe is kept because it can program the Pico 2 and the AD3 can read the very line the PC sent |
| stdio | enable both `pico_enable_stdio_usb` and `pico_enable_stdio_uart`. Output goes to both USB and UART0, and input is taken from either | one `.uf2` serves both ways of connecting. UART0 has GP0 as TX and GP1 as RX, 115200 bps, 8N1 (the speed of the example in §4 of the protocol; the SDK default) |
| Line ending | send with `stdio_put_string(…, false, false)` and skip the stdio line-ending conversion (LF to CR LF) | the protocol allows only CR LF (§5). `printf("…\r\n")` would become `\r\r\n` through the conversion |
| Copy of the received line | send each received line as it is out of the UART1 TX (GP4, 115200 bps 8N1) | **the AD3 cannot read what is inside USB** (USB is differential D+ and D− at 12 Mbps; getting at the lines needs a cut cable or an adapter board. The list of Logic decoders in WaveForms 3.24.4 (19 kinds such as UART, SPI, I2C, CAN, I2S) has no USB either). To read the PC → Pico 2 lines with the AD3, the received characters are sent again over a UART |
| Time marker | GP2 is high from receiving the LF of a line until the answer starts to go out | USB has a frame every 1 ms, so the time at which the PC receives jitters. The time the Pico 2 spent thinking is measured by the width of this marker |
| GP1 | pull it up | without a Debug Probe GP1 (the UART0 RX) floats and may read noise as characters |
| Status LEDs | GP16 = game in progress (green), GP17 = game in progress and I am white (yellow), GP18 = returned an error (`-0x`) to the last line (red). Each lights an LED through 330 Ω, and the AD3 reads them too | shows the state of the main loop without looking at the PC screen. Using the pins of the upper row lets the LEDs sit in the free space on the right without crossing the AD3 wires |
| When to show the state | rewrite all three each time a line has been checked | the state changes only when a line arrives. The error LED goes out at the next line that is not an error (including lines with no answer) |
| Lines spoken | the required `SB` `SW` `MO` `PA` `EB` `EW` `ED` `VE` `PI`, plus `CA` and `XB`. `BO` (send the whole board) is not accepted | fewer of the lines the protocol leaves optional, and a shorter main loop |
| Move played | the best move of `reversi_accel` from 12-1 (corners first, then the move that flips the most) | already compared with the C reference implementation in 12-1 |
| Build without the circuit | without `SOFT_FPGA` defined, C functions give the same answers | checks that the circuit build and the C build produce the same game record, and compares speed |
| On waking | send one `RE` line | §11 of the protocol. On seeing `RE` the PC can send its last instruction again |
| Bad lines | answer with `-01` to `-06` | §7.3 of the protocol. It says a minimal FPGA design may use `-00` alone |

A decision not used in this exercise: dropping the line when 100 ms passes between characters (§6 of the protocol) is not implemented. A person typing at a terminal leaves 100 ms between characters, so it could not be tried by hand.

## Lines spoken

PC → Pico 2 (left) and Pico 2 → PC (right). Every line ends with CR LF (`\r\n`).

| The PC sends | Meaning | The Pico 2 returns |
| --- | --- | --- |
| `PI` | are you alive | `+PI` |
| `VE` | version | `+VE02wb-reversi-12-2` (`02` is the protocol version) |
| `CA` | list of lines it speaks | `+CA PI VE CA SB SW MO PA EB EW ED XB` |
| `SB` | you are black (first) | its own move, such as `MOd3` |
| `SW` | you are white (second) | nothing (waits for the opponent's move) |
| `MOe3` | the opponent played e3 | its own move, such as `MOf3`. `PA` if it cannot move |
| `PA` | the opponent passes | its own move or `PA` |
| `EB` `EW` `ED` | end (black wins, white wins, draw) | nothing |
| `XB` | extension: amount of thinking | `+XB moves=number of moves clocks=total circuit clocks us=total thinking time` |

Answers to bad lines: a lowercase command `-02`, a line without CR `-03`, a miswritten coordinate `-04`, an illegal move `-05`, `MO` or `PA` when no game is in progress `-06`, an unknown command `-01`, a line over 80 characters `-00`.
An empty line (only CR LF) is dropped silently. An unknown line starting with `X` (someone else's extension) is also dropped silently.

The first few lines exchanged (`>` on the left is from the PC, `<` from the Pico 2):

```text
< RE              the Pico 2 has woken
> PI
< +PI
> SB              you are black
< MOd3            the legal moves of the opening, d3, c4, f5, e6, score the same; d3 has the lowest number
> MOe3            the PC (white) plays e3
< MOf3            the Pico 2 plays f3
```

On the board a1 is the top left, and rows count 1–8 from the top (§8 of the protocol). This is the same order as the numbers of 12-1 (row × 8 + column), so `d3` is number 2 × 8 + 3 = 19.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/plantuml/02-reversi-uart.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The PC play.py and the Pico 2 talk one line at a time over USB or UART; the circuit of 12-1 does the board calculation

rectangle "PC\nplay.py\n(recounts the board to check)" as PC #E8F0FE
rectangle "Debug Probe\n(optional)\nUSB ⇔ UART 3.3 V" as DP
rectangle "USB (CDC)\ndefault link" as USB #E6F4EA
rectangle "UART0\nGP1 (RX), GP0 (TX)\n115200 bps" as UART #E6F4EA
rectangle "stdio\noutput to both USB and UART0,\ninput from both" as STDIO #E6F4EA
rectangle "main loop (C)\nreads lines, holds the board" as MAIN #FFF8E1
rectangle "AD3 Logic\nGP0, GP4 (copy), GP2 (marker)\nGP16-GP18 (status)" as AD #F3E5F5
rectangle "3 LEDs\ngame, white, error\n(GP16-GP18)" as LED #FFEBEE
rectangle "accel.cpp\naccel_legal / flip / pick" as ACC #FFF8E1
rectangle "reversi_accel\n(the Verilog of 12-1\nas Verilator C++)" as RTL #E6F4EA

PC --> USB : USB cable
PC --> DP : USB
DP --> UART : TX → GP1
UART --> DP : GP0 → RX
USB --> STDIO
UART --> STDIO
STDIO --> MAIN : one character at a time
MAIN --> AD : copy (UART1), marker, status
MAIN --> LED : status
MAIN --> ACC : own, opp
ACC --> RTL : eval(), clock
RTL --> ACC : legal, flip, best
@enduml
```

</details>

- The main loop takes characters from stdio one at a time and checks a line when an LF arrives. It does not tell whether a character came from USB or from UART0. The main loop holds the board (`black` and `white`, two 64-bit values)
- For the board calculation it calls only three functions, `accel_legal`, `accel_flip` and `accel_pick`. The main loop does not know whether a circuit or C is behind them
- Only `accel_pick`, which searches for the best move, runs the clock (number of legal moves + 1 clocks, 12-1). `accel_legal` and `accel_flip` are combinational circuits, so one `eval()` gives the answer

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/circuit/02-reversi-uart.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 reads 6 lines, 3 status LEDs, Debug Probe if any
parts:
  MCU: pico2 4,6 mirror
  TX0: port 6.4,2.4
  RX0: port 6.4,2.8
  G1: ground 6.4,3.2 r270
  BUSY: port 6.4,3.6
  COPY: port 6.4,4.4
  GAME: port 6.4,10.8
  WHITE: port 6.4,11.2
  ERR: port 6.4,11.6
  DP:
    type: device
    at: 14,2.8
    label: Debug Probe
    pins: [RX, TX, GND]
  TX0: port 11.6,2.4
  RX0: port 11.6,2.8
  G2: ground 11.6,3.2 r90
  AD:
    type: device
    at: 14,6
    label: AD3
    pins: [DIO1, DIO0, DIO2, DIO3, DIO4, DIO5, GND]
  TX0: port 11.6,4.8
  COPY: port 11.6,5.2
  BUSY: port 11.6,5.6
  GAME: port 11.6,6
  WHITE: port 11.6,6.4
  ERR: port 11.6,6.8
  G3: ground 11.6,7.2 r90
  GAME: port 9.6,8.4
  D1: led 9.6,8.4 11.1,8.4
  R1: resistor 11.1,8.4 12.6,8.4 330
  G4: ground 13.2,8.4 r270
  WHITE: port 9.6,9.8
  D2: led 9.6,9.8 11.1,9.8
  R2: resistor 11.1,9.8 12.6,9.8 330
  G5: ground 13.2,9.8 r270
  ERR: port 9.6,11.2
  D3: led 9.6,11.2 11.1,11.2
  R3: resistor 11.1,11.2 12.6,11.2 330
  G6: ground 13.2,11.2 r270
wires:
  - MCU.GP0 -- 6.4,2.4
  - MCU.GP1 -- 6.4,2.8
  - MCU.GND3 -- 6.4,3.2
  - MCU.GP2 -- 6.4,3.6
  - MCU.GP4 -- 6.4,4.4
  - MCU.GP16 -- 2.3,10 -- 2.3,10.8 -- 6.4,10.8
  - MCU.GP17 -- 2,9.6 -- 2,11.2 -- 6.4,11.2
  - MCU.GP18 -- 1.6,8.8 -- 1.6,11.6 -- 6.4,11.6
  - 11.6,2.4 -- DP.RX
  - 11.6,2.8 -- DP.TX
  - 11.6,3.2 -- DP.GND
  - 11.6,4.8 -- AD.DIO1
  - 11.6,5.2 -- AD.DIO0
  - 11.6,5.6 -- AD.DIO2
  - 11.6,6 -- AD.DIO3
  - 11.6,6.4 -- AD.DIO4
  - 11.6,6.8 -- AD.DIO5
  - 11.6,7.2 -- AD.GND
  - 12.6,8.4 -- 13.2,8.4
  - 12.6,9.8 -- 13.2,9.8
  - 12.6,11.2 -- 13.2,11.2
style:
  pitch: 1.2
```

</details>

- Instead of drawing wires, **ports with the same name (a white circle and a name) are connected** (the same notation as 12-4). `TX0` is GP0, `RX0` is GP1, `BUSY` is GP2 and `COPY` is GP4
- The PC does not appear in the schematic (it connects over USB, and power also comes from USB)
- The AD3 only reads 6 lines. DIO1 is Pico 2 → PC (GP0), DIO0 is the copy of the PC → Pico 2 lines (GP4), DIO2 is the time marker (GP2), and DIO3–DIO5 are the status (GP16–GP18)
- Each of the three status lines goes to GND through an LED and 330 Ω. Taking the V<sub>F</sub> (forward voltage) of the red, yellow and green LEDs as about 2.0 V, (3.3 V − 2.0 V) ÷ 330 Ω ≈ 3.9 mA (estimate). This stays within the default drive of a Pico 2 pin (4 mA)
- Connect the Debug Probe **if you have one**. The Probe TX (the Probe sends) goes to GP1 of the Pico 2 (receives), and GP0 of the Pico 2 (sends) goes to the Probe RX. **Cross send and receive**
- All GNDs are common. Every signal is 3.3 V, so no level shifting is needed

## Parts

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| MCU | Raspberry Pi Pico 2 | 1 | the Soft-FPGA (the circuit of 12-1) and the main loop |
| DP | Raspberry Pi Debug Probe (**if you have one**; it can be built without) | 1 | connects the PC USB to the Pico 2 UART (3.3 V). Can also program |
| — | breadboard (full, 63 columns) | 1 | changed from a half board (30 columns) to place the LEDs four columns apart to the right of the Pico 2 |
| — | jumper wires | 4 + instrument wires | one from GND of the Pico 2 (pin 3) to the − rail, three from GP16–GP18 to the LEDs. The 7 AD3 wires and the 3 wires of the Probe UART terminals (if any) plug their ends into the breadboard |
| D1, D2, D3 | LED 5 mm (green, yellow, red) | 3 | show the state. D1 is game in progress, D2 is I am white, D3 is error |
| R1, R2, R3 | 330 Ω (E24), 1/4 W | 3 | set the LED current (about 3.9 mA, estimate) |
| AD | Analog Discovery 3 | 1 | Logic reads the characters the Pico 2 sent, the copy of the received characters, the time marker and the three status lines |
| — | USB cable | 1 (2 with the Probe) | Pico 2 to PC (power, programming, play). Debug Probe to PC |

The supply is **3.3 V** (a Pico 2 pin), not the book's default 5 V, because 5 V into a Pico 2 pin breaks it (0-3).
Do not connect a 5 V USB-UART adapter.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/breadboard/02-reversi-uart.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 GND on − rail, LEDs 27-36, opt. Probe at i5, j6
board: full
parts:
  MCU: pico2 @ h5
  D1: led g27(A) g28(K) green cap=below:0,1 i=3.9mA vf=2.0V
  R1: resistor j28 -b28 330
  D2: led g31(A) g32(K) yellow cap=below:0,1 i=3.9mA vf=2.0V
  R2: resistor j32 -b32 330
  D3: led g35(A) g36(K) red cap=below:0,1 i=3.9mA vf=2.0V
  R3: resistor j36 -b36 330
  DP:
    type: device
    at: bottom
    label: Debug Probe (opt.)
    pins: [RX, GND, TX]
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO2, DIO0, DIO1, GND, DIO3, DIO4, DIO5]
wires:
  - j7 -- -b7 black
  - DP.RX -- i5 green [h0]
  - DP.GND -- -b3 black
  - DP.TX -- j6 yellow
  - AD.DIO1 -- j5 white [h10, v-130, h-240]
  - AD.DIO2 -- j8 purple
  - AD.DIO0 -- j10 orange
  - AD.GND -- -b19 black
  - b24 -- f27 pink [h50]
  - a23 -- f31 gray [v-10, h150]
  - a21 -- f35 brown [v-20, h290]
  - AD.DIO3 -- j27 blue
  - AD.DIO4 -- j31 blue
  - AD.DIO5 -- j35 blue
notes:
  - text h27 green bold: GAME
  - text h31 orange bold: WHITE
  - text h35 red bold: ERR
```

</details>

- `pico2 @ h5` is the same orientation as 7-3. In the lower row GP0 (pin 1) is column 5, GP1 (pin 2) column 6, GND (pin 3) column 7, GP2 (pin 4) column 8 and GP4 (pin 6) column 10. In the upper row GP16 (pin 21) is column 24, GP17 (pin 22) column 23 and GP18 (pin 24) column 21
- The three status lines run from rows a and b of the upper-row pins along the top edge of the board to columns 27, 31 and 35 on the right, cross the gap and plug into row f. The farther a wire goes, the farther out it runs, so they do not cross
- The bold word just below each LED is the state that LED shows (the same as the port names of Fig. 2)
- The LEDs lie across row g (anode on the left). From row j of the cathode column a 330 Ω resistor goes down to the − rail. DIO3–DIO5 of the AD3 plug in from below into row j of the anode columns of the LEDs (columns 27, 31, 35)
- The Pico 2 pins sit in row h and connect to the holes in rows i and j of the same column
- **Gather GND on the − rail (bottom).** One wire runs from GND of the Pico 2 (j7) to the − rail, and the GNDs of the AD3 and the Debug Probe plug into the rail
- DIO1 of the AD3 (white) runs between rows i and j into j5. It passes above the ends of the other wires (row j), so no wires cross
- Without a Debug Probe, just leave out the green, the yellow and the Probe's black wire
- Wire colors: green is Pico 2 → Probe (GP0), yellow is Probe → Pico 2 (GP1), black is GND. The AD3 wires are white (DIO1, GP0), orange (DIO0, copy), purple (DIO2, marker) and blue (DIO3–DIO5, status). The wires to the LEDs are pink, gray and brown. Red is not used (no power is distributed)
- The current is about 12 mA for the three LEDs (estimate). The rest are small signal currents. The signal is 115200 bps (one bit 8.7 µs), within the range of the breadboard (3 MHz or below)

## Pico 2 program

Make the working folder as in 5-1 (`stub_mutex.h` `cxx_minimal.cpp` `verilated.cpp` `pico_tls.cpp` and the `CMakeLists.txt` with `add_soft_fpga`).
Copy `reversi_accel.v` `legal_bb.v` `flip_calc.v` from 12-1 and add the two files below.

This exercise is written only in C and C++ (MicroPython cannot call the Verilator C++, 5-1).

### reversi.c — the main loop

```c
// 12-2 Playing Reversi against a PC over UART — main loop of the Pico 2
// Talks to the PC through stdio. stdio outputs to both USB (CDC) and UART0 (GP0 TX, GP1 RX, 115200 bps 8N1) and takes input from both.
// Without a Debug Probe only USB; with one, it talks the same way over the Probe UART too. Speaks part of the Reversi UART protocol v0.2.
// For the AD3, sends a copy of each received line out of UART1 (GP4), and holds GP2 high from the end of a line until the answer starts.
// Shows the internal state on GP16-GP18 with LEDs (game in progress, I am white, returned an error to the last line). The AD3 reads them too.
// The board calculation (legal moves, stones to flip, best move) is left to the three accel_* functions.
// In a build with SOFT_FPGA defined, accel.cpp answers with the circuit of 12-1 (Verilator C++);
// in a build without it, the C functions below give the same answers (for comparison and for tests on a PC).
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "pico/stdlib.h"
#include "hardware/uart.h"

#define BAUD      115200
#define PIN_RX0   1                     // UART0 RX (used by stdio). Do not let it float when no Probe is connected
#define COPY_UART uart1
#define PIN_COPY  4                     // UART1 TX: copy of the received line (for the AD3)
#define PIN_BUSY  2                     // high from the end of a line until the answer starts (for the AD3)
#define PIN_GAME  16                    // game in progress (green LED)
#define PIN_WHITE 17                    // game in progress and I am white (yellow LED)
#define PIN_ERR   18                    // returned an error (-0x) to the last line (red LED)
#define LINE_MAX  80                    // longest line received (without CR LF)

uint64_t accel_legal(uint64_t own, uint64_t opp);
uint64_t accel_flip(uint64_t own, uint64_t opp, unsigned move);
int      accel_pick(uint64_t own, uint64_t opp, unsigned *clocks);

#ifndef SOFT_FPGA
// ---- stand-in for the build without the circuit: the same answers as 12-1, in C ----
static const int DR[8] = {-1, -1, -1, 0, 0, 1, 1, 1};
static const int DC[8] = {-1, 0, 1, -1, 1, -1, 0, 1};

uint64_t accel_flip(uint64_t own, uint64_t opp, unsigned move) {
    if (((own | opp) >> move) & 1u) return 0;
    uint64_t all = 0;
    for (int d = 0; d < 8; d++) {
        uint64_t line = 0;
        int r = (int)move / 8 + DR[d], c = (int)move % 8 + DC[d];
        while (r >= 0 && r < 8 && c >= 0 && c < 8 && ((opp >> (r * 8 + c)) & 1u)) {
            line |= 1ull << (r * 8 + c);
            r += DR[d]; c += DC[d];
        }
        if (line && r >= 0 && r < 8 && c >= 0 && c < 8 && ((own >> (r * 8 + c)) & 1u)) all |= line;
    }
    return all;
}

uint64_t accel_legal(uint64_t own, uint64_t opp) {
    uint64_t l = 0;
    for (unsigned i = 0; i < 64; i++)
        if (accel_flip(own, opp, i)) l |= 1ull << i;
    return l;
}

int accel_pick(uint64_t own, uint64_t opp, unsigned *clocks) {   // corners first, then the move that flips the most
    int best = -1, best_score = -1;
    unsigned n = 0;
    for (unsigned i = 0; i < 64; i++) {
        uint64_t f = accel_flip(own, opp, i);
        if (!f) continue;
        n++;
        int score = __builtin_popcountll(f) + ((i == 0 || i == 7 || i == 56 || i == 63) ? 32 : 0);
        if (score > best_score) { best_score = score; best = (int)i; }
    }
    *clocks = n + 1;                    // the circuit takes number of legal moves + 1 clocks (12-1)
    return best;
}
#endif

// ---- game state ----
enum { IDLE, WAIT_OPP };
static int      state = IDLE;
static uint64_t black, white;
static int      me;                     // 0 = black, 1 = white
static unsigned moves;                  // number of times I thought
static unsigned long total_clocks;      // total clocks the circuit used to search
static uint64_t total_us;               // total time spent thinking
static bool     last_err;               // whether an error was returned to this line

static void send(const char *s) {       // send one line, ending in CR LF
    char buf[LINE_MAX + 3];
    int n = snprintf(buf, sizeof buf, "%s\r\n", s);
    gpio_put(PIN_BUSY, 0);              // start sending the answer
    last_err = (s[0] == '-');
    stdio_put_string(buf, n, false, false);  // no line-ending conversion (CR LF goes out as it is)
}

static void show_state(void) {          // show the state on the LEDs
    gpio_put(PIN_GAME, state == WAIT_OPP);
    gpio_put(PIN_WHITE, state == WAIT_OPP && me == 1);
    gpio_put(PIN_ERR, last_err);
}

static void copy_line(const char *line, unsigned len, bool had_cr) {  // copy the received line to UART1
    for (unsigned i = 0; i < len; i++) uart_putc_raw(COPY_UART, line[i]);
    if (had_cr) uart_putc_raw(COPY_UART, '\r');
    uart_putc_raw(COPY_UART, '\n');
}

static void new_game(int side) {
    black = (1ull << 28) | (1ull << 35);    // e4 d5
    white = (1ull << 27) | (1ull << 36);    // d4 e5
    me = side;
}

static void put_stone(uint64_t *own, uint64_t *opp, unsigned m, uint64_t f) {
    *own |= f | (1ull << m);
    *opp &= ~f;
}

static void think_and_move(void) {
    uint64_t *mine = me ? &white : &black, *theirs = me ? &black : &white;
    unsigned clocks = 0;
    uint64_t t0 = time_us_64();
    int m = accel_pick(*mine, *theirs, &clocks);
    if (m >= 0) put_stone(mine, theirs, (unsigned)m, accel_flip(*mine, *theirs, (unsigned)m));
    total_us += time_us_64() - t0;
    total_clocks += clocks;
    moves++;
    if (m < 0) {
        send("PA");                     // no square to play
    } else {
        char s[5] = {'M', 'O', (char)('a' + m % 8), (char)('1' + m / 8), 0};
        send(s);
    }
    state = WAIT_OPP;
}

static void opponent_move(const char *line, unsigned len) {
    if (len != 4 || line[2] < 'a' || line[2] > 'h' || line[3] < '1' || line[3] > '8') { send("-04 bad coord"); return; }
    unsigned m = (unsigned)(line[3] - '1') * 8u + (unsigned)(line[2] - 'a');
    uint64_t *mine = me ? &white : &black, *theirs = me ? &black : &white;
    uint64_t f = accel_flip(*theirs, *mine, m);
    if (!f) { send("-05 illegal move"); return; }
    put_stone(theirs, mine, m, f);
    think_and_move();
}

static void handle_line(const char *line, unsigned len, bool had_cr) {
    if (!had_cr) { send("-03 need CR LF"); return; }
    if (len == 0) return;                                   // drop an empty line silently
    if (len < 2) { send("-01 unknown"); return; }
    if (line[0] >= 'a' && line[0] <= 'z') { send("-02 lowercase"); return; }
    char c0 = line[0], c1 = line[1];
    if      (c0 == 'P' && c1 == 'I') send("+PI");
    else if (c0 == 'V' && c1 == 'E') send("+VE02wb-reversi-12-2");
    else if (c0 == 'C' && c1 == 'A') send("+CA PI VE CA SB SW MO PA EB EW ED XB");
    else if (c0 == 'X' && c1 == 'B') {
        char s[64];
        snprintf(s, sizeof s, "+XB moves=%u clocks=%lu us=%lu", moves, total_clocks, (unsigned long)total_us);
        send(s);
    }
    else if (c0 == 'S' && (c1 == 'B' || c1 == 'W')) {
        new_game(c1 == 'W');
        if (c1 == 'B') think_and_move();                     // black moves first
        else           state = WAIT_OPP;
    }
    else if (c0 == 'M' && c1 == 'O') { if (state == WAIT_OPP) opponent_move(line, len); else send("-06 not my game"); }
    else if (c0 == 'P' && c1 == 'A') { if (state == WAIT_OPP) think_and_move();         else send("-06 not my game"); }
    else if (c0 == 'E' && (c1 == 'B' || c1 == 'W' || c1 == 'D')) state = IDLE;
    else if (c0 == 'X') { }                                   // drop other extensions silently
    else send("-01 unknown");
}

int main(void) {
    stdio_init_all();                                         // USB and UART0 (GP0, GP1, 115200 8N1)
    gpio_pull_up(PIN_RX0);
    uart_init(COPY_UART, BAUD);
    uart_set_format(COPY_UART, 8, 1, UART_PARITY_NONE);
    gpio_set_function(PIN_COPY, GPIO_FUNC_UART);
    static const uint OUT_PINS[] = {PIN_BUSY, PIN_GAME, PIN_WHITE, PIN_ERR};
    for (unsigned i = 0; i < sizeof OUT_PINS / sizeof OUT_PINS[0]; i++) {
        gpio_init(OUT_PINS[i]);
        gpio_set_dir(OUT_PINS[i], GPIO_OUT);
    }
    send("RE");                                               // announce that it has woken

    char line[LINE_MAX];
    unsigned len = 0;
    bool cr = false, too_long = false;
    while (true) {
        int c = getchar_timeout_us(1000000);                  // one character from USB or UART0
        if (c == PICO_ERROR_TIMEOUT) continue;
        if (c == '\n') {                                     // end of the line
            gpio_put(PIN_BUSY, 1);
            last_err = false;
            copy_line(line, len, cr);
            if (too_long) send("-00 too long");
            else          handle_line(line, len, cr);
            gpio_put(PIN_BUSY, 0);                            // lines with no answer (SW, EB, ...) also go low here
            show_state();
            len = 0; cr = false; too_long = false;
        } else if (c == '\r') {
            cr = true;
        } else {
            if (len < LINE_MAX) line[len++] = (char)c;
            else                too_long = true;
            cr = false;
        }
    }
}
```

- The main loop's `black` and `white` hold the board. `accel_*` takes "the side to move" then "the opponent". To check the opponent's move, it passes the opponent's stones as `own` (`opponent_move`)
- `stdio_init_all` sets up USB and UART0, and `getchar_timeout_us` returns a character that arrived on either
- The main loop looks at characters one at a time, remembers a CR, and checks a line at the LF. If no CR came before the LF, it answers `-03`
- Only `send` sends. The fourth argument of `stdio_put_string`, `false`, stops the line-ending conversion (line ending in "Decisions")
- On receiving an LF it sets GP2 high and copies the received line to UART1 (`copy_line`). `send` sets GP2 low before it starts sending. For a line with no answer (`SW`, `EB`, ...) it goes low once the line has been checked
- `send` sets `last_err` when the line it sends starts with `-`. After a line is checked, `show_state` rewrites GP16–GP18. Game in progress is `state == WAIT_OPP` (the Pico 2 does its thinking and answering while handling the received line, so during a game it is always waiting for the opponent)
- Until the PC opens the port, output to USB is discarded (the SDK stdio_usb starts sending when it sees the PC raise DTR). The `RE` sent on waking does not arrive if the PC opens the port later. play.py starts with `PI`, so this does no harm
- `us` of `XB` is the total time spent calling `accel_pick` and `accel_flip` (µs from `time_us_64`). It does not include the time to send lines
- Inside `#ifndef SOFT_FPGA` the idea is the same as the reference implementation of 12-1 (follow 8 directions one square at a time). `clocks` gives, counted the same way, how many clocks the circuit would take

### accel.cpp — calling the circuit of 12-1

```cpp
// accel.cpp — calls reversi_accel of 12-1 (turned into C++ by Verilator) from the C main loop
#include <stdint.h>
#include "Vreversi_accel.h"

static VerilatedContext ctx;
static Vreversi_accel   top{&ctx};
static bool             ready = false;

static void tick() {
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
}

static void set_board(uint64_t own, uint64_t opp) {
    if (!ready) {                       // apply reset for one clock on the first call
        top.start = 0; top.rst = 1; tick(); top.rst = 0;
        ready = true;
    }
    top.own = own;
    top.opp = opp;
}

extern "C" uint64_t accel_legal(uint64_t own, uint64_t opp) {
    set_board(own, opp);
    top.eval();                         // combinational circuit: no waiting for a clock
    return top.legal;
}

extern "C" uint64_t accel_flip(uint64_t own, uint64_t opp, unsigned move) {
    set_board(own, opp);
    top.move = move;
    top.eval();
    return top.flip;
}

extern "C" int accel_pick(uint64_t own, uint64_t opp, unsigned *clocks) {
    set_board(own, opp);
    top.start = 1; tick(); top.start = 0;
    unsigned n = 0;
    do { tick(); n++; } while (!top.done);     // done after number of legal moves + 1 clocks
    *clocks = n;
    return top.found ? (int)top.best : -1;
}
```

- `extern "C"` makes names the C main loop can call (C++ mixes the argument types into function names, so as they are they are not visible from C)
- `accel_legal` and `accel_flip` just set the inputs and run `eval()` once (combinational circuits; the lower part of Fig. 1)
- `accel_pick` runs the circuit the same way as `hw_pick` of the 12-1 testbench. It puts in `start` for one clock and runs the clock until `done` becomes 1

### verilate.sh and CMakeLists.txt

`verilate.sh` (type it inside `sfa-dev:local`):

```bash
#!/bin/sh
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc
verilator --cc --no-timing --no-trace -Wall --prefix Vreversi_accel --Mdir v_reversi_accel reversi_accel.v legal_bb.v flip_calc.v
```

Below "the part from here down changes per exercise" in `CMakeLists.txt` (5-1):

```cmake
add_soft_fpga(reversi122 reversi.c reversi_accel)
target_sources(reversi122 PRIVATE accel.cpp)
target_compile_definitions(reversi122 PRIVATE SOFT_FPGA)
target_link_libraries(reversi122 hardware_uart)
pico_enable_stdio_usb(reversi122 1)          # send stdio to USB (CDC) as well
pico_enable_stdio_uart(reversi122 1)         # send stdio to UART0 (GP0, GP1) as well (for the Debug Probe and the AD3)

# C-only build for comparison
add_executable(reversi122_c reversi.c)
target_link_libraries(reversi122_c pico_stdlib hardware_uart)
pico_enable_stdio_usb(reversi122_c 1)
pico_enable_stdio_uart(reversi122_c 1)
pico_add_extra_outputs(reversi122_c)
```

- The main loop of `add_soft_fpga` may be a `.c` file. The setting that reads `stub_mutex.h` first applies only to C++ files (`$<COMPILE_LANGUAGE:CXX>` in 5-1)
- Defining `SOFT_FPGA` with `target_compile_definitions` removes the C functions of `reversi.c` and links the functions of `accel.cpp`
- Set both `pico_enable_stdio_usb` and `pico_enable_stdio_uart` to 1. With only one, the other way of connecting cannot talk

The build commands are the same two lines as [the "build" section of 5-1](../05-soft-fpga-pico/01-verilator-on-pico.md).
But **because it uses USB, build with a Pico SDK that includes TinyUSB** (5-14). The Pico SDK in `wb-pico-sdk` of 5-1 has no TinyUSB;
CMake warns "TinyUSB submodule has not been initialized" and silently produces a `.uf2` without USB.
Mounting a local Pico SDK 2.2.0 (`git clone --recurse-submodules`) with `-v "$HOME/pico-sdk":/psdk:ro -e PICO_SDK_PATH=/psdk` is done the same way as in 5-14.

| Output | Size | text | bss |
| --- | --- | --- | --- |
| `build/reversi122.uf2` (circuit build) | 158 720 bytes | 83 032 bytes | 5 532 bytes |
| `build/reversi122_c.uf2` (C-only build) | 67 072 bytes | 37 312 bytes | 3 848 bytes |

The circuit build is about 65 KB larger than `blink` of 5-1 (`.uf2` 92 160 bytes). The difference is the Verilator runtime, the C++ of the circuit, and the USB (TinyUSB) and UART blocks.
Before USB was added (UART0 only) the circuit build was 126 976 bytes and the C build 36 352 bytes, so the USB blocks added about 30 KB.
`arm-none-eabi-readelf -S` shows `.tdata` at 0 bytes and `.tbss` at 0x44 bytes, so the array in `pico_tls.cpp` of 5-1 is fine as it is. **Not yet tested on hardware.**

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0 (GP4, copy of the PC → Pico 2 lines), DIO1 (GP0, Pico 2 → PC), DIO2 (GP2, time marker) and DIO3–DIO5 (GP16–GP18, status). When connecting with the Debug Probe, also DIO6 (GP1, the PC → Pico 2 line itself). DIO at 3.3 V. Make GND common (0-4) |
| Sampling | 1 MHz (about 8 samples per bit of 8.68 µs), window 1 ms (100 µs/div) |
| Trigger | rising edge of DIO2 (where the Pico 2 received the LF of a line) |
| Decoding | add UART to Logic: DIO0 (name COPY) and DIO1 (name PICO), and with the Debug Probe also DIO6 (name RX). 115200 bps, 8N1, format ASCII (procedure in 12-9) |
| Value to measure | the high width of DIO2 (from receiving a line until the answer starts = the Pico 2 thinking time + the time to check the line). For the three status lines widen the window to 20 ms (2 ms/div) and see at which line they change (Fig. 1 of 12-9) |

Sampling is faster than four times the shortest change (one bit), following instrument-screen.

The procedure for adding the UART decoder, the list of lanes, and the figures of the three status lines and of one line magnified are split out into 12-9.

## Expected Logic screen

The PC sends `SB` and the Pico 2 returns `MOd3`. **The thinking time (35 µs high of BUSY-GP2 in the figure) is a provisional value**, to be rewritten after measuring.
The order of the characters and the bit length (8.68 µs) are fixed by the rules. The top lane `RX-GP1` (the very line the PC sent) shows only when connected with the Debug Probe, and stays high with USB. The other lanes look the same either way.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/02-reversi-uart.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 SB in, MOd3 out, BUSY high is think time
device: ad3
time: 100us/div
start: -400us
sample: 1MHz
signals:
  RX-GP1: dio6 pattern 110110010101001000010101011000010010100001 bit 8.681us from -354.6us
  COPY-GP4: dio0 pattern 110110010101001000010101011000010010100001 bit 8.681us from 0s
  TX-GP0: dio1 pattern 1010110010101111001010001001101011001100101011000010010100001 bit 8.681us from 36.319us
  BUSY-GP2: dio2 edges 0s=0 10us=1 45us=0
  D1-GAME-GP16: dio3 edges 0s=0 47us=1
  D2-WHITE-GP17: dio4 low
  D3-ERR-GP18: dio5 low
decode:
  RX: uart RX-GP1 baud 115200 8N1 ascii
  COPY: uart COPY-GP4 baud 115200 8N1 ascii
  PICO: uart TX-GP0 baud 115200 8N1 ascii
cursors: [10us, 45us]
trigger: BUSY-GP2 rising at 10us
```

</details>

- One character is 10 bits (1 start, 8 data, 1 stop), 86.8 µs. The 4 characters of `SB\r\n` take 347 µs and the 6 characters of `MOd3\r\n` take 521 µs to send
- Lane names are "signal name-Pico 2 pin". The DIO for each is in the Logic row of the table above
- The order is **`RX-GP1` finishes receiving `SB` (10 µs) → BUSY-GP2 goes high → thinking → `MOd3` on `TX-GP0` from 45 µs**. The `SB` on `COPY-GP4` is a copy sent again after receiving, not the time at which the PC sent it
- X1 (10 µs) and X2 (45 µs, provisional position) are the two ends of the BUSY-GP2 high. **ΔX (delta X) includes the thinking time of the Pico 2**
- D1 (game in progress) lights at `SB`. The main loop rewrites the LEDs after checking the line, so it lights after the answer starts to go out (47 µs in the figure, provisional position). It is black's turn and not an error, so D2 (white) and D3 stay off
- The copy (`COPY-GP4`) and the answer (`TX-GP0`) are on different UARTs, and the answer may start while the copy is being sent. `copy_line` only puts the copy in the UART1 transmit FIFO (32 characters) and does not wait for it to finish. If it waited, the copy time (347 µs for 4 characters) would enter the BUSY-GP2 width and the thinking time could not be measured. If the characters of the copy match the line the PC sent, the Pico 2 receives lines correctly
- If the decoded lines show the characters of the "Lines spoken" table above, the form of the protocol lines is right

## Values to check

| Item | Value | Where it came from |
| --- | --- | --- |
| answer to `PI` | `+PI` | PC test, picoemu (12-8) |
| answer to `SB` | `MOd3` | PC test, picoemu (12-8), layer A |
| answer after `SB` → `MOe3` | `MOf3` | (same) |
| time of one character | 86.8 µs (115200 bps, 10 bits) | calculated value |
| copy on UART1 (GP4) | not one character differs from those received (35 602 characters in 200 games) | layer A, picoemu (12-8) |
| marker on GP2 | goes high once per line and returns low before the answer starts | layer A |
| three status lines (GP16–GP18, LEDs D1–D3) | D1 lights at `SB` and goes out at `EB`. At `SW` D2 also lights. An error answer (`-0x`) lights D3, which goes out at the next line that is not an error. 12 changes in 15 lines, in the expected order | layer A |
| LED current | about 3.9 mA (each) | calculated ((3.3 V − 2.0 V) ÷ 330 Ω, V<sub>F</sub> is an estimate) |
| high width of BUSY (GP2) (from receiving `SB` until `MOd3` starts) | (to be measured) µs | ΔX of Fig. 4 |
| time to think once (circuit build) | (to be measured) µs | `us` of `XB` ÷ `moves` |
| time to think once (C build) | (to be measured) µs | (same) |

- Run on a PC, the time to think once was about 2.3–2.4 µs for the circuit build (Verilator C++) and about 0.7–0.85 µs for the C build (a local PC, Verilator 5.042; reference values).
  **On a PC, imitating the circuit with Verilator is slower than C.** The circuit calculates all 64 squares at once, but Verilator calculates all of them in turn.
  On a real FPGA `legal` comes out in 1 clock (37 ns at 27 MHz). How many times slower it is on the Pico 2 is to be measured with `XB` and written here

## Verification with the program

Here the program in the text ran on layer A (the SDK mock). The check that ran 200 games on a PC and the check that ran the whole `.uf2` on picoemu are in 12-8.

### Layer A — the SDK mock

Layer A of `npm run pico:test` (`tests/pico/host/cases/12-02-reversi-uart.c`). The `reversi.c` of the text is connected to the SDK mock and
run without `SOFT_FPGA` (C calculation). Fixed lines were fed into stdio, and the returned characters, the UART1 copy, and the changes of GP2 and GP16–GP18 were compared.
The lines fed are 15: a game as black (`SB` to `EB`) and bad lines, followed by a game as white (`SW` `EW`).
The mock does not separate USB and UART0 (both are the one stdio input and output).

| Check | Expected value | Result |
| --- | --- | --- |
| answers to `PI` `VE` `SB` `MOe3` `XB` | `RE` `+PI` `+VE02wb-reversi-12-2` `MOd3` `MOf3` `+XB moves=2 clocks=11 us=0` | Agrees (the mock clock does not advance while thinking, so `us=0`) |
| bad lines (`pi`, `PI` without CR, `MOz9`, `MOa1`, `PA` after the game ended, `ZZ`) | `-02` `-03` `-04` `-05` `-06` `-01`. No answer to an empty line | Agrees |
| line ending | answer lines end in CR LF as they are (no extra CR) | Agrees |
| UART1 | 115200 bps, 8N1, GP4 set to UART. The copy matches the received characters (15 lines). Nothing written directly to UART0 | Agrees |
| GP1 | pull-up | Agrees |
| GP2 | output. Goes high 15 times in 15 lines and ends low | Agrees |
| GP16–GP18 | output. 12 changes: D1↑ at `SB`, D3↑ at `pi`, D1↓ and D3↓ at `EB`, D3↑ at `PA`, D3↓ at the empty line, D3↑ at `ZZ`, D1↑, D2↑ and D3↓ at `SW`, D1↓ and D2↓ at `EW` | Agrees |

Not checked: behavior on a real Pico 2, reading from a PC terminal over USB and over the Debug Probe, the real time of `XB`, the high width of GP2 in Fig. 4, decoding with the AD3, and the brightness and actual current of the LEDs.

## Sources

Original work.

- Line rules: the README of [tommie-jp/reversi-uart-protocol](https://github.com/tommie-jp/reversi-uart-protocol) (draft v0.2, CC BY 4.0). §4 link layer, §5 characters and line endings, §7 line format and answer codes, §8 coordinates, §11 CPU states, §12 state transition table
- How to build Verilator C++ with the Pico SDK (`stub_mutex.h`, `cxx_minimal.cpp`, `verilated.cpp`): [tommie-jp/Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi) (MIT, commit `5be3b16`). The same as 5-1
- An example that writes even the line reading in Verilog: `rtl/proto.v` in the same repository (this exercise puts it in C)
- Use of the UART block (`uart_init` `uart_putc_raw` `gpio_set_function`): `hardware_uart` of the Raspberry Pi Pico SDK 2.2.0
- Setting stdio to output to both USB and UART (`pico_enable_stdio_usb` `pico_enable_stdio_uart`), line-ending conversion (`PICO_STDIO_DEFAULT_CRLF`), `stdio_put_string` and `getchar_timeout_us`: `pico_stdio` and `pico_stdio_usb` of the Pico SDK 2.2.0 (`stdio.h`, `stdio_usb.h`)
- Kinds of Logic decoders of the AD3 (19 kinds, no USB): the help bundled with WaveForms 3.24.4 (`doc/logic.html`, "3. Signal Grid"). The source for the UART settings is in 12-9
