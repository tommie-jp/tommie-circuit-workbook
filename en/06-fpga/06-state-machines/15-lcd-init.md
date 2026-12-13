---
book: fpga
chapter: 6
id: 6-15
title: Initialization sequence for a character LCD
tier: 200
source: 自作
board: BB
device: PICO
ja: 7c8fa5fb7bbb78965ba079a6c185ea407d94a0de
---

# 6-15 Initialization sequence for a character LCD

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was checked in a simulation on a PC, and the Pico 2 program was checked as far as building the `.uf2`.
> Writing it to the Pico 2, the LCD display, and measuring with the AD3 have not been done. The "Values to check" are simulation values, not measured values.

Most 16-character × 2-line character LCDs run on the Hitachi HD44780 or a compatible controller IC.
To show characters, an initialization is needed after power-on: **commands sent in a fixed order with fixed waits**.
This exercise writes that sequence in a ROM table as in 6-12 and sends it with a state machine (FSM) that steps through the table one row at a time. Changing the sequence only means rewriting the table.

Six signals are enough (the 4-bit connection).

| Signal | Meaning |
| --- | --- |
| RS | 0 for a command, 1 for a character |
| E | The LCD takes in RS and D7–D4 where E falls from 1 to 0 |
| D7–D4 | One word (8 bits) is sent in two halves, the upper 4 bits and then the lower 4 bits |
| RW | Tied to GND, so the LCD is only written. Nothing is read from the LCD (instead of reading whether it is busy, wait a fixed time) |

## Sequence and waits

Follow the "initializing with the 4-bit connection" sequence of the [HD44780U datasheet](https://www.sparkfun.com/datasheets/LCD/HD44780.pdf). Use the values of the row for a 3.3 V supply (from 2.7 V).

| Step | RS | 4 bits sent | Meaning | Wait in the datasheet | Wait in this exercise |
| --- | --- | --- | --- | --- | --- |
| (power) | — | — | From power-on until the LCD starts running | 40 ms or more | 50 ms |
| 1 | 0 | 3 | Set the 8-bit connection (1st time) | 4.1 ms or more | 5 ms |
| 2 | 0 | 3 | (same) (2nd time) | 100 µs or more | 1 ms |
| 3 | 0 | 3 | (same) (3rd time) | 37 µs or more | 1 ms |
| 4 | 0 | 2 | Set the 4-bit connection | 37 µs or more | 1 ms |
| 5, 6 | 0 | 2, 8 | 0x28: 4 bits, 2 lines, 5 × 8 dots | 37 µs or more | 1 ms |
| 7, 8 | 0 | 0, 8 | 0x08: display off | 37 µs or more | 1 ms |
| 9, 10 | 0 | 0, 1 | 0x01: clear the screen | not in the table (assumption: 1.52 ms) | 5 ms |
| 11, 12 | 0 | 0, 6 | 0x06: move right after each write | 37 µs or more | 1 ms |
| 13, 14 | 0 | 0, C | 0x0C: display on (no cursor) | 37 µs or more | 1 ms |
| 15–24 | 1 | 4, 8 / 4, 5 / 4, C / 4, C / 4, F | the 5 characters of `HELLO` | 43 µs or more | 1 ms |

- The first three `3`s first bring the LCD to the 8-bit connection, whether it woke up in the 8-bit or the 4-bit connection. Just after power-on the LCD is in the 8-bit connection, so `3` and `2` make one word with only the 4 wires
- The time for clearing the screen (0x01) is blank in the datasheet table. Take the 1.52 ms of Return Home next to it as a rough guide (assumption) and wait 5 ms
- The datasheet times are for an internal oscillator at 270 kHz, and the oscillator may run slower at a low supply voltage. This exercise uses a 1 kHz clock, so every wait is several times the datasheet value or more. The E width (450 ns or more at 3.3 V) is also 1 ms

## Verilog

The contents of `sim/15-lcd-init.v`. One ROM word is {RS, 4 bits to send, ms to wait after sending}.

```verilog
// Initialize a character LCD (HD44780 compatible) with the 4-bit connection and write HELLO.
// The sequence is a ROM table (6-12). 1 word = {RS, 4 bits to send, ms to wait after sending}. The clock is 1 kHz
module lcd_init #(
    parameter POWER_MS = 50            // from power-on to the first send (datasheet: 40 ms or more)
) (
    input            clk,              // 1 kHz (fixed by 5-7)
    input            rst,
    output reg       rs,               // 0 = command, 1 = character
    output reg       e,                // the LCD takes in on the falling edge
    output reg [3:0] d,                // D7-D4
    output           done
);
    localparam N = 24;                 // number of steps
    reg [10:0] rom [0:N-1];
    initial begin
        //           RS  4 bits   wait ms
        rom[ 0] = {1'b0, 4'h3, 6'd5};  // set the 8-bit connection (1st time). Wait 4.1 ms or more
        rom[ 1] = {1'b0, 4'h3, 6'd1};  // same (2nd time). 100 µs or more
        rom[ 2] = {1'b0, 4'h3, 6'd1};  // same (3rd time)
        rom[ 3] = {1'b0, 4'h2, 6'd1};  // set the 4-bit connection
        rom[ 4] = {1'b0, 4'h2, 6'd1};  // 0x28: 4 bits, 2 lines, 5x8 dots
        rom[ 5] = {1'b0, 4'h8, 6'd1};
        rom[ 6] = {1'b0, 4'h0, 6'd1};  // 0x08: display off
        rom[ 7] = {1'b0, 4'h8, 6'd1};
        rom[ 8] = {1'b0, 4'h0, 6'd1};  // 0x01: clear the screen. Wait 1.52 ms or more
        rom[ 9] = {1'b0, 4'h1, 6'd5};
        rom[10] = {1'b0, 4'h0, 6'd1};  // 0x06: move right after each write
        rom[11] = {1'b0, 4'h6, 6'd1};
        rom[12] = {1'b0, 4'h0, 6'd1};  // 0x0C: display on (no cursor)
        rom[13] = {1'b0, 4'hC, 6'd1};
        rom[14] = {1'b1, 4'h4, 6'd1};  // 'H' = 0x48
        rom[15] = {1'b1, 4'h8, 6'd1};
        rom[16] = {1'b1, 4'h4, 6'd1};  // 'E' = 0x45
        rom[17] = {1'b1, 4'h5, 6'd1};
        rom[18] = {1'b1, 4'h4, 6'd1};  // 'L' = 0x4C
        rom[19] = {1'b1, 4'hC, 6'd1};
        rom[20] = {1'b1, 4'h4, 6'd1};  // 'L'
        rom[21] = {1'b1, 4'hC, 6'd1};
        rom[22] = {1'b1, 4'h4, 6'd1};  // 'O' = 0x4F
        rom[23] = {1'b1, 4'hF, 6'd1};
    end

    localparam [2:0] POWER = 3'd0,     // the wait just after power-on
                     SETUP = 3'd1,     // put out RS and D (E = 0)
                     PULSE = 3'd2,     // E = 1
                     HOLD  = 3'd3,     // set E = 0 and wait
                     DONE  = 3'd4;
    reg [2:0]  st;
    reg [4:0]  step;
    reg [5:0]  wait_ms;
    reg [5:0]  t;
    wire [10:0] w = rom[step];

    always @(posedge clk)
        if (rst) begin
            st <= POWER; step <= 5'd0; t <= 6'd0; wait_ms <= 6'd0;
            rs <= 1'b0; e <= 1'b0; d <= 4'h0;
        end else
            case (st)
                POWER: if (t == POWER_MS - 1) begin t <= 6'd0; st <= SETUP; end
                       else t <= t + 6'd1;
                SETUP: begin rs <= w[10]; d <= w[9:6]; wait_ms <= w[5:0]; st <= PULSE; end
                PULSE: begin e <= 1'b1; st <= HOLD; t <= 6'd0; end
                HOLD:  begin
                           e <= 1'b0;
                           if (t == wait_ms) begin
                               t <= 6'd0;
                               if (step == N - 1) st <= DONE;
                               else begin step <= step + 5'd1; st <= SETUP; end
                           end else t <= t + 6'd1;
                       end
                default: ;                     // DONE: stop
            endcase

    assign done = (st == DONE);
endmodule
```

- The states go POWER (50 ms after power-on) → SETUP (put out RS and D) → PULSE (E = 1) → HOLD (set E = 0 and wait), around once for each of the 24 rows of the table, and stop at DONE
- D is put out in SETUP and does not change while E is 1 or after it falls. The LCD takes in on the falling edge of E, so D is settled before and after it (the datasheet setup of 60–195 ns and hold of 10–20 ns are met in units of 1 ms)
- 4 clocks per word (with a 1 ms wait). The 24 rows take about 100 ms, and with the 50 ms after power-on it finishes in about 150 ms

The Verilator lint passes with no warnings (`verilator --lint-only -Wall lcd_init.v`, checked).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/circuit/15-lcd-init.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 4-bit LCD on GP16-GP21, copy on GP2-GP7
parts:
  U1: pico2 14,6 mirror
  LCD:
    type: device
    at: 6.5,7.4
    label: LCD
    turn: mirror
    pins: [D7, D6, D5, D4, E, RS, V0, VDD, RW, VSS]
  D7: port 9.5,5.53
  D6: port 9.5,5.95
  D5: port 9.5,6.37
  D4: port 9.5,6.78
  E: port 9.5,7.2
  RS: port 9.5,7.62
  V0: port 9.5,8.03
  3V3: port 9.5,8.45
  G0: ground 9.5,9.6
  D7: port 11.5,7.4
  D6: port 11.5,7.8
  D5: port 11.5,8.2
  D4: port 11.5,8.6
  E: port 11.5,9.4
  RS: port 11.5,9.8
  3V3: port 11.5,3.8
  G1: ground 10.5,3.4
  VR1: potentiometer 2,5 4,5
  3V3: port 1,5
  G2: ground 5,5.6
  V0: port 3,3.4
  M0: port 16.5,3.4
  M1: port 16.5,3.8
  M2: port 16.5,4.2
  M3: port 16.5,4.6
  M4: port 16.5,5.4
  M5: port 16.5,5.8
  AD:
    type: device
    at: 22.5,5
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, GND]
  M0: port 20.5,3.75
  M1: port 20.5,4.17
  M2: port 20.5,4.58
  M3: port 20.5,5
  M4: port 20.5,5.42
  M5: port 20.5,5.83
  G3: ground 20.5,6.8
wires:
  - LCD.D7 |- 9.5,5.53
  - LCD.D6 |- 9.5,5.95
  - LCD.D5 |- 9.5,6.37
  - LCD.D4 |- 9.5,6.78
  - LCD.E |- 9.5,7.2
  - LCD.RS |- 9.5,7.62
  - LCD.V0 |- 9.5,8.03
  - LCD.VDD |- 9.5,8.45
  - LCD.RW |- 9.5,8.87
  - LCD.VSS |- 9.5,9.28 -- 9.5,9.6
  - 9.5,8.87 -- 9.5,9.28
  - U1.GP21 |- 11.5,7.4
  - U1.GP20 |- 11.5,7.8
  - U1.GP19 |- 11.5,8.2
  - U1.GP18 |- 11.5,8.6
  - U1.GP17 |- 11.5,9.4
  - U1.GP16 |- 11.5,9.8
  - U1.3V3 |- 11.5,3.8
  - U1.GND38 |- 10.5,3 -- 10.5,3.4
  - 1,5 -- 2,5
  - 4,5 -- 5,5 -- 5,5.6
  - VR1.w -- 3,3.4
  - U1.GP2 |- 16.5,3.4
  - U1.GP3 |- 16.5,3.8
  - U1.GP4 |- 16.5,4.2
  - U1.GP5 |- 16.5,4.6
  - U1.GP6 |- 16.5,5.4
  - U1.GP7 |- 16.5,5.8
  - AD.DIO0 |- 20.5,3.75
  - AD.DIO1 |- 20.5,4.17
  - AD.DIO2 |- 20.5,4.58
  - AD.DIO3 |- 20.5,5
  - AD.DIO4 |- 20.5,5.42
  - AD.DIO5 |- 20.5,5.83
  - AD.GND |- 20.5,6.25 -- 20.5,6.8
style:
  pitch: 1.2
  grid: on
```

</details>

- Instead of drawing wires, terminals with the same name are connected to each other
- The LCD is a 16-pin module, and 10 pins are used: VSS, VDD, V0, RS, RW, E and D4–D7. D0–D3 and the backlight (A, K) are not connected
- V0 is the darkness of the characters (contrast). VR1 (10 kΩ) makes a voltage between 0 and 3.3 V for it; turn it until the characters are visible
- M0–M5 on GP2–GP7 are **copies** of RS, E and D4–D7. The program puts out the same values at the same time. The lines to measure are moved to separate pins so that the LCD wires and the AD3 wires do not crowd into the same column of holes

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Runs the Soft-FPGA. Powered from USB |
| LCD | 16-character × 2-line character LCD (HD44780 compatible, **one that runs on 3.3 V**, 16 pins) | 1 | Shows the characters |
| VR1 | Trimmer potentiometer 10 kΩ (B10K) | 1 | Character darkness |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires (10 male-female, about 10 male-male) | | Connect to the 16-pin header of the LCD |
| AD | Analog Discovery 3 | 1 | Measures 6 lines with Logic |

The power supply is 3.3 V (3V3 of the Pico 2). The book's default of 5 V is not used because 5 V on a Pico 2 pin damages it (0-3).
The HD44780U runs on 2.7–5.5 V, but some modules need 5 V to drive the liquid crystal. When buying, choose one that says it runs on 3.3 V (assumption; the part number is not decided).
With a 5 V module, RW is at GND so the Pico 2 only drives the pins, but check in the datasheet whether the LCD reads a 3.3 V H as H.
tommie-fence has no LCD part, so it is drawn as an instrument off the board (`type: device`).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/breadboard/15-lcd-init.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 LCD into row a (top), AD3 Logic into row j (bottom)
board: full
parts:
  MCU: pico2 @ h5
  VR1: potentiometer d40(1) d41(W) d42(3) 10k
  LCD:
    type: device
    at: top
    label: Char LCD (16x2)
    pins: [D7, D6, D5, D4, E, RS, VSS, VDD, RW, V0]
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO0, DIO1, DIO2, DIO3, DIO4, DIO5]
wires:
  - a7 -- -t7 black
  - a9 -- +t9 red
  - a40 -- +t40 red
  - a42 -- -t42 black
  - -t63 -- -b63 black
  - LCD.D7 -- a18 yellow
  - LCD.D6 -- a19 yellow
  - LCD.D5 -- a20 yellow
  - LCD.D4 -- a21 yellow
  - LCD.E -- a23 blue
  - LCD.RS -- a24 white
  - LCD.VSS -- -t30 black
  - LCD.VDD -- +t32 red
  - LCD.RW -- -t34 black
  - LCD.V0 -- a41 orange
  - j12 -- -b12 black
  - AD.GND -- -b6 black
  - AD.DIO0 -- j8 green
  - AD.DIO1 -- j9 green
  - AD.DIO2 -- j10 green
  - AD.DIO3 -- j11 green
  - AD.DIO4 -- j13 green
  - AD.DIO5 -- j14 green
```

</details>

- Insert the Pico 2 at `@ h5` with the USB to the left (as in 6-2). In the upper row of pins (row c), pins 21 and 22 (GP16, GP17) are in columns 24 and 23, pins 24–27 (GP18–GP21) in columns 21–18, pin 36 3V3 in column 9, and pin 38 GND in column 7
- 3V3 goes to the top + rail (red) and GND to the top − rail (black). VDD of the LCD goes to the + rail, VSS and RW to the − rail
- VR1 is in row d of columns 40–42. Its two ends go to the + and − rails, and the middle (W) to V0 of the LCD (orange)
- The AD3 goes into row j of pins 4–7 (GP2–GP5, columns 8–11) and pins 9 and 10 (GP6, GP7, columns 13 and 14) in the lower row of pins (row h). The lower − rail is taken from pin 8 GND (column 12) and joined to the top − rail at the right end (column 63)
- To measure the LCD wires themselves, move AD3 DIO0–DIO5 to row b of the columns of the LCD wires

## Pico 2 program

It is put together as in 6-18 (5-3, 5-7). There are no inputs, only outputs.

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | A timer interrupt every 500 µs puts in 0 and 1 in turn and evaluates (5-7). 1 kHz |
| `rst` | (no pin) | — | 1 only for the first 2 clocks after start-up |
| `rs` `e` `d[3:0]` | GP16, GP17, GP18–GP21 | Output | To the LCD |
| Copies of the same 6 lines | GP2–GP7 | Output | Read with Logic |
| `done` | GP25 | Output | LED on the Pico 2 board |

`lcd_pico.cpp`:

```cpp
// 6-15 Initializing a character LCD — run lcd_init fixed at 1 kHz with the repeating timer of 5-7
#include "pico/stdlib.h"
#include "Vlcd_init.h"

constexpr uint PIN_RS   = 16;      // GP16: RS
constexpr uint PIN_E    = 17;      // GP17: E
constexpr uint PIN_D4   = 18;      // GP18-GP21: D4-D7
constexpr uint PIN_MON0 = 2;       // GP2-GP7: copies of RS, E, D4-D7 (watched with Logic)
constexpr uint PIN_DONE = 25;      // GP25: LED on the Pico 2 board. Lights when the initialization and the characters are done
constexpr int64_t HALF_US = 500;   // half period 500 µs → clock 1 kHz

static VerilatedContext ctx;
static Vlcd_init top{&ctx};
static unsigned g_clk = 0;

static void put_pins() {
    const unsigned v = top.rs | (top.e << 1) | (top.d << 2);   // 6 bits: RS, E, D4-D7
    gpio_put(PIN_RS, top.rs);
    gpio_put(PIN_E, top.e);
    for (uint i = 0; i < 4; i++) gpio_put(PIN_D4 + i, (top.d >> i) & 1u);
    for (uint i = 0; i < 6; i++) gpio_put(PIN_MON0 + i, (v >> i) & 1u);
    gpio_put(PIN_DONE, top.done);
}

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    top.clk = g_clk;
    top.eval();
    put_pins();
    return true;                                // call again
}

int main() {
    for (uint p : {PIN_RS, PIN_E, PIN_D4, PIN_D4 + 1, PIN_D4 + 2, PIN_D4 + 3, PIN_DONE}) {
        gpio_init(p);
        gpio_set_dir(p, GPIO_OUT);
    }
    for (uint i = 0; i < 6; i++) {
        gpio_init(PIN_MON0 + i);
        gpio_set_dir(PIN_MON0 + i, GPIO_OUT);
    }

    // hold reset for 2 clocks (E stays 0)
    top.rst = 1;
    for (int i = 0; i < 2; i++) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
    }
    top.rst = 0;
    put_pins();

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);   // negative period: interval between call starts (5-7)
    while (true) tight_loop_contents();
}
```

The build follows the same steps as 6-18, with the last line of `CMakeLists.txt` and `verilate.sh` replaced by the following.

```cmake
add_soft_fpga(lcd_pico lcd_pico.cpp lcd_init)
```

`verilate.sh`:

```bash
#!/bin/sh
# Turn the Verilog into C++ (type this inside the sfa-dev container)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc
verilator --cc --no-timing --no-trace -Wall --prefix Vlcd_init --top-module lcd_init --Mdir v_lcd_init \
  lcd_init.v
```

Building from an empty folder produced `build/lcd_pico.uf2` (94 720 bytes). `lcd_pico.cpp` gave no warnings. **It has not been run on hardware.**

## Run it — simulation on a PC

The test `sim/15-lcd-init-tb.v` connects a model that imitates how the HD44780 takes in data. It takes in D7–D4 on the falling edge of E, makes one word from each transfer until it receives `2`, and one word from every two transfers after that.
At the same time it checks the "wait in the datasheet" of the table above, the E width (450 ns), and that RS and D do not change while E is 1.

```bash
# bash on WSL2
iverilog -g2012 -o tb sim/15-lcd-init.v sim/15-lcd-init-tb.v && vvp -n tb
```

```text
    53.000 ms  8-bit  RS=0 0x30
    61.000 ms  8-bit  RS=0 0x30
    65.000 ms  8-bit  RS=0 0x30
    69.000 ms  8-bit  RS=0 0x20
    77.000 ms  4-bit  RS=0 0x28
    85.000 ms  4-bit  RS=0 0x08
    93.000 ms  4-bit  RS=0 0x01
   105.000 ms  4-bit  RS=0 0x06
   113.000 ms  4-bit  RS=0 0x0c
   121.000 ms  4-bit  RS=1 0x48
   129.000 ms  4-bit  RS=1 0x45
   137.000 ms  4-bit  RS=1 0x4c
   145.000 ms  4-bit  RS=1 0x4c
   153.000 ms  4-bit  RS=1 0x4f
done at 154.000 ms
E pulses 24, commands 9, chars 5, display  on, line 1 "HELLO           "
timing violations 0, smallest margin 2900.0 us
```

- The times are the falling edges of E (0 ms is counted as in Fig. 3). The first four are taken in one transfer each in the 8-bit connection, and 0x20 switches to 4 bits
- 9 command words (four in 8 bits and five in 4 bits) and 5 character words; `HELLO` is on line 1 and the display is on
- No datasheet wait is broken. The smallest margin is 2.9 ms: every wait is at least 2.9 ms longer than the datasheet time

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 (RS), DIO1 (E) and DIO2–DIO5 (D4–D7). The DIO are 3.3 V. Share GND (0-4) |
| Bus | Make DIO5–DIO2 one bus (hexadecimal) |
| Time base | 12 ms/div (120 ms over 10 divisions). Put the left edge of the screen at 40 ms (12 ms before the trigger). Sampling 100 kS/s (12 000 samples in 120 ms) |
| Trigger | The first rising edge of DIO1 (E). Pulling RUN of the Pico 2 to GND and releasing it (or plugging the USB in again) starts over from the beginning |

The fastest change is the 1 ms of E, and 100 kS/s is 100 times that. At 20 ms per division the 1 ms of E becomes 3 px on the screen and does not look like a pulse.

## Expected Logic screen

`sim/15-lcd-init-wave-tb.v` wrote out 160 ms after the reset was released, and 40–160 ms was copied.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/15-lcd-init.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 50 ms, 3-3-3-2, then 5 commands + 5 chars
device: ad3
time: 12ms/div
start: 40ms
sample: 100kHz
signals:
  RS: dio0 edges 0s=0 115ms=1
  E: dio1 edges 0s=0 52ms=1 53ms=0 60ms=1 61ms=0 64ms=1 65ms=0 68ms=1 69ms=0 72ms=1 73ms=0 76ms=1 77ms=0 80ms=1 81ms=0 84ms=1 85ms=0 88ms=1 89ms=0 92ms=1 93ms=0 100ms=1 101ms=0 104ms=1 105ms=0 108ms=1 109ms=0 112ms=1 113ms=0 116ms=1 117ms=0 120ms=1 121ms=0 124ms=1 125ms=0 128ms=1 129ms=0 132ms=1 133ms=0 136ms=1 137ms=0 140ms=1 141ms=0 144ms=1 145ms=0 148ms=1 149ms=0 152ms=1 153ms=0
  D4: dio2 edges 0s=0 51ms=1 67ms=0 91ms=1 99ms=0 127ms=1 131ms=0 151ms=1
  D5: dio3 edges 0s=0 51ms=1 75ms=0 103ms=1 107ms=0 151ms=1
  D6: dio4 edges 0s=0 103ms=1 107ms=0 111ms=1 119ms=0 123ms=1
  D7: dio5 edges 0s=0 75ms=1 79ms=0 83ms=1 87ms=0 111ms=1 115ms=0 119ms=1 123ms=0 135ms=1 139ms=0 143ms=1 147ms=0 151ms=1
buses:
  Data: D7 D6 D5 D4 hex
cursors: [53ms, 61ms]
trigger: E rising at 52ms
```

</details>

- Until 52 ms is the wait after power-on; nothing is sent
- X1 (53 ms) is the falling edge of E for the first `3`, and X2 (61 ms) the second. ΔX = 8 ms is the "4.1 ms or more" wait (the 5 ms wait, the 2 clocks of SETUP and PULSE, and the 1 ms of E)
- At 115 ms RS goes to 1, and from there on come the 10 transfers of `HELLO` (`4` `8` `4` `5` `4` `C` `4` `C` `4` `F`)
- Only after the clear-screen command (93 ms → next at 101 ms) is the gap longer

## Values to check

Simulation values. Not measured on hardware. On hardware, read the times of E with Logic, see whether `HELLO` appears on the LCD, and add them to the table.

| Measure | Simulation | Hardware (measure and fill in) |
| --- | --- | --- |
| First E (wait after power-on) | rises at 52 ms (datasheet: 40 ms or more) | |
| Between the 1st and 2nd `3` (ΔX in Fig. 3) | 8 ms (datasheet: 4.1 ms or more) | |
| E width | 1 ms (datasheet: 450 ns or more) | |
| Time the characters are finished (`done`) | 154 ms | |
| Broken datasheet waits | 0 (smallest margin 2.9 ms) | |
| LCD display | `HELLO` on line 1 (model) | |
| Size for the Tang Nano 9K (`synth_gowin`) | FF 24, LUT 102 | |

## Verification by simulation (including items out of scope)

`lcd_init` in the text is a copy of `sim/15-lcd-init.v`, the test is `sim/15-lcd-init-tb.v`, and Fig. 3 was copied from the output of `sim/15-lcd-init-wave-tb.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall`) | no warnings | 0 | Agrees |
| test (Icarus Verilog 12.0) | the 17 lines in the text | the same 17 lines | Agrees |
| same test (Verilator 5.042, `--binary --timing`) | `HELLO`, 0 violations, margin 2.9 ms | the same | Agrees |
| the 160 ms of Fig. 3 | lane and bus values | the same on every clock (`done` goes 1 at 154 ms) | Agrees |
| size (`yosys -p "read_verilog 15-lcd-init.v; synth_gowin -top lcd_init; stat"`) | FF 24, LUT 102 | DFF 5, DFFRE 19, LUT1 61, LUT2 22, LUT3 4, LUT4 15 (plus ALU 11 and MUX2_LUT5–7 75) | Agrees |
| `.uf2` build (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 in `wb-pico-sdk`) | 94 720 bytes | 94 720 bytes. 0 warnings in the `.cpp` | Agrees |

Not checked:

- Writing to the Pico 2, the display and character darkness of a real LCD, and measuring with the AD3
- The part number of an LCD that runs on 3.3 V (not decided). Whether some compatible ICs have different sequence times has not been checked either
- The LCD model imitates only how data is taken in and the waits; it does not imitate the character shapes or the display contents
- Checking with picoemu (5-2). Not run for this exercise

## Sources

Original work. The initialization sequence and waits are from the Hitachi [HD44780U datasheet](https://www.sparkfun.com/datasheets/LCD/HD44780.pdf) (the 4-bit figure of "Initializing by Instruction" and the instruction table).
Putting the sequence in a ROM table is from 6-12, fixing the clock from 5-7, and the Pico 2 build from 5-1 and 6-18.
See also: [Hitachi HD44780 LCD controller (Wikipedia)](https://en.wikipedia.org/wiki/Hitachi_HD44780_LCD_controller)
