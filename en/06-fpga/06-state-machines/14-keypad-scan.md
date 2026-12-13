---
book: fpga
chapter: 6
id: 6-14
title: Scanning a keypad
tier: 200
source: 自作
board: BB
device: PICO
ja: bbfa0a820f0873987f74ab1a8e8de3103d518f00
---

# 6-14 Scanning a keypad

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was checked in a simulation on a PC, and the Pico 2 program was checked as far as building the `.uf2`.
> Writing it to the Pico 2, trying it by pressing keys, and measuring with the AD3 have not been done. The "Values to check" are simulation values, not measured values.

Reading 16 keys, as on a calculator or a telephone, one wire per key takes 16 pins.
A keypad puts the keys at the crossings of a grid of 4 rows × 4 columns and reads the 16 keys with 4 row wires and 4 column wires, 8 in all.
Pressing a key connects its row wire to its column wire.

The way to read it is **scanning**. Pull the rows L one at a time in turn, and look at which column is L at that moment.
If C1 is L while R1 is L, the key being pressed is the one at the crossing of R1 and C1.
This exercise makes the scan a state machine (FSM) and decides pressed and released with the same idea as the debouncing of 6-3 (accept a value once it has stayed the same).

| Key number (row × 4 + column) | C0 | C1 | C2 | C3 |
| --- | --- | --- | --- | --- |
| R0 | 0 (`1`) | 1 (`2`) | 2 (`3`) | 3 (`A`) |
| R1 | 4 (`4`) | 5 (`5`) | 6 (`6`) | 7 (`B`) |
| R2 | 8 (`7`) | 9 (`8`) | 10 (`9`) | 11 (`C`) |
| R3 | 12 (`*`) | 13 (`0`) | 14 (`#`) | 15 (`D`) |

The characters in parentheses are an example of the printing on a common 4 × 4 membrane keypad. The order of the row and column wires differs from product to product, so check it in the documents of the one you bought or with a multimeter (assumption).

## Decisions

- The clock is **1 kHz**, by the method of 5-7. The scan moves one row per clock, so one scan of 4 rows takes 4 ms
- The columns are pulled up inside the Pico 2. A column with no key pressed is H; only the column of a key pressed on the row being pulled L is L
- A row is either "pulled L" or "released". It never drives H, because when two keys in the same column are pressed at once, an H row and an L row are connected through the keys and the pins fight. On the Pico 2 only the row being pulled L is an output (value 0); the others go back to inputs
- **When the same result lasts for 5 scans (20 ms)**, the key is accepted as pressed and `valid` is put out for 1 clock. A release is also accepted once it lasts for 5 scans. This removes the key bounce (a few ms; 6-3)
- If two or more keys are pressed in one scan, the one with the smaller number is taken. Pressing three keys can make a key that is not pressed look pressed (ghosting); preventing it takes a diode on each key. This exercise does not cover it

## Verilog

The contents of `sim/14-keypad-scan.v`.

```verilog
// Scan a 4 x 4 keypad. Pull one row L per clock (1 ms) and read the columns.
// Accept a key as pressed when it lasts for 5 scans (20 ms), and a release when it also lasts for 5 scans
module keypad_scan #(
    parameter STABLE = 5               // how many repeats to accept (1 scan = 4 clocks)
) (
    input            clk,              // 1 kHz (fixed by 5-7)
    input            rst,
    input      [3:0] col_n,            // columns C0-C3. Only the column of a pressed key is L (pulled up inside the Pico 2)
    output     [3:0] row_n,            // rows R0-R3. 0 = pull L, 1 = release (high impedance)
    output reg [3:0] code,             // number of the pressed key = row x 4 + column
    output           pressed,          // 1 while pressed
    output reg       valid             // 1 only on the clock where the press is accepted
);
    reg  [1:0] r;                      // the row being pulled L now
    always @(posedge clk)
        if (rst) r <= 2'd0;
        else     r <= r + 2'd1;
    assign row_n = ~(4'b0001 << r);

    // the column pressed on this row (the lowest one)
    wire       any = ~&col_n;
    wire [1:0] c   = !col_n[0] ? 2'd0 : !col_n[1] ? 2'd1 : !col_n[2] ? 2'd2 : 2'd3;

    // the key found in one scan (R0-R3). Keep the first one found
    reg        hit;
    reg  [3:0] key;
    wire       scan_hit = hit | any;
    wire [3:0] scan_key = hit ? key : {r, c};
    always @(posedge clk)
        if (rst || r == 2'd3) begin hit <= 1'b0; key <= 4'd0; end
        else if (any && !hit) begin hit <= 1'b1; key <= {r, c}; end

    // how many times the scan result has repeated
    reg        last_hit;
    reg  [3:0] last_key;
    reg  [2:0] same;
    wire       repeat_now = (scan_hit == last_hit) && (!scan_hit || scan_key == last_key);
    wire [2:0] same_next  = repeat_now ? ((same == STABLE - 1) ? same : same + 3'd1) : 3'd0;
    wire       settled    = (same_next == STABLE - 1);   // this scan made STABLE in a row
    always @(posedge clk)
        if (rst) begin
            last_hit <= 1'b0; last_key <= 4'd0; same <= 3'd0;
        end else if (r == 2'd3) begin
            last_hit <= scan_hit; last_key <= scan_key; same <= same_next;
        end

    // state machine: released (UP) and pressed (DOWN)
    localparam UP = 1'b0, DOWN = 1'b1;
    reg st;
    always @(posedge clk)
        if (rst) begin
            st <= UP; code <= 4'd0; valid <= 1'b0;
        end else begin
            valid <= 1'b0;
            if (r == 2'd3 && settled)
                case (st)
                    UP:   if (scan_hit)  begin st <= DOWN; code <= scan_key; valid <= 1'b1; end
                    DOWN: if (!scan_hit) st <= UP;
                endcase
        end
    assign pressed = (st == DOWN);
endmodule
```

- `r` advances by one every clock. `row_n` is 0 (pulled L) only on row `r`
- The columns are read at the rising edge 1 clock after that row is pulled L. The Soft-FPGA on the Pico 2 reads the column pins just before the rising edge, so it reads 1 ms after changing the row. The time constant of the pull-up (about 50 kΩ) and the wiring capacitance (assumed to be a few tens of pF) is a few µs, well within 1 ms
- The scan result is gathered at the rising edge that reads R3 (`r == 3`). `same` is how many times the same result has repeated
- The state machine has only two states, UP (released) and DOWN (pressed). Holding the key down still gives `valid` only once

The Verilator lint passes with no warnings (`verilator --lint-only -Wall keypad_scan.v`, checked).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/circuit/14-keypad-scan.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Scan GP16-GP26, copy to GP2-GP9, key to GP10-GP13
parts:
  U1: pico2 9,6 mirror
  KP:
    type: device
    at: 2.5,7.8
    label: KEYS
    turn: mirror
    pins: [C3, C2, C1, C0, R3, R2, R1, R0]
  C3: port 4.5,6.55
  C2: port 4.5,6.97
  C1: port 4.5,7.38
  C0: port 4.5,7.8
  R3: port 4.5,8.22
  R2: port 4.5,8.63
  R1: port 4.5,9.05
  R0: port 4.5,9.47
  C3: port 6.5,5.8
  C2: port 6.5,6.6
  C1: port 6.5,7.4
  C0: port 6.5,7.8
  R3: port 6.5,8.2
  R2: port 6.5,8.6
  R1: port 6.5,9.4
  R0: port 6.5,9.8
  G0: ground 6.5,3.4
  M0: port 11.5,3.4
  M1: port 11.5,3.8
  M2: port 11.5,4.2
  M3: port 11.5,4.6
  M4: port 11.5,5.4
  M5: port 11.5,5.8
  M6: port 11.5,6.2
  M7: port 11.5,6.6
  K0: port 11.5,7.4
  K1: port 11.5,7.8
  K2: port 11.5,8.2
  K3: port 11.5,8.6
  AD:
    type: device
    at: 18.5,6
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, DIO9, DIO10, DIO11, GND]
  M0: port 16.5,3.5
  M1: port 16.5,3.92
  M2: port 16.5,4.33
  M3: port 16.5,4.75
  M4: port 16.5,5.17
  M5: port 16.5,5.58
  M6: port 16.5,6
  M7: port 16.5,6.42
  K0: port 16.5,6.83
  K1: port 16.5,7.25
  K2: port 16.5,7.67
  K3: port 16.5,8.08
  G1: ground 16.5,9
wires:
  - KP.C3 |- 4.5,6.55
  - KP.C2 |- 4.5,6.97
  - KP.C1 |- 4.5,7.38
  - KP.C0 |- 4.5,7.8
  - KP.R3 |- 4.5,8.22
  - KP.R2 |- 4.5,8.63
  - KP.R1 |- 4.5,9.05
  - KP.R0 |- 4.5,9.47
  - U1.GP26 |- 6.5,5.8
  - U1.GP22 |- 6.5,6.6
  - U1.GP21 |- 6.5,7.4
  - U1.GP20 |- 6.5,7.8
  - U1.GP19 |- 6.5,8.2
  - U1.GP18 |- 6.5,8.6
  - U1.GP17 |- 6.5,9.4
  - U1.GP16 |- 6.5,9.8
  - U1.GND38 |- 6.5,3 -- 6.5,3.4
  - U1.GP2 |- 11.5,3.4
  - U1.GP3 |- 11.5,3.8
  - U1.GP4 |- 11.5,4.2
  - U1.GP5 |- 11.5,4.6
  - U1.GP6 |- 11.5,5.4
  - U1.GP7 |- 11.5,5.8
  - U1.GP8 |- 11.5,6.2
  - U1.GP9 |- 11.5,6.6
  - U1.GP10 |- 11.5,7.4
  - U1.GP11 |- 11.5,7.8
  - U1.GP12 |- 11.5,8.2
  - U1.GP13 |- 11.5,8.6
  - AD.DIO0 |- 16.5,3.5
  - AD.DIO1 |- 16.5,3.92
  - AD.DIO2 |- 16.5,4.33
  - AD.DIO3 |- 16.5,4.75
  - AD.DIO4 |- 16.5,5.17
  - AD.DIO5 |- 16.5,5.58
  - AD.DIO6 |- 16.5,6
  - AD.DIO7 |- 16.5,6.42
  - AD.DIO8 |- 16.5,6.83
  - AD.DIO9 |- 16.5,7.25
  - AD.DIO10 |- 16.5,7.67
  - AD.DIO11 |- 16.5,8.08
  - AD.GND |- 16.5,8.5 -- 16.5,9
style:
  pitch: 1.2
  grid: on
```

</details>

- Instead of drawing wires, terminals with the same name are connected to each other
- The keypad (KP) is drawn as a part off the board. A film keypad with 8 wires coming out is connected to the breadboard with jumper wires
- Rows R0–R3 are GP16–GP19, and columns C0–C3 are GP20, GP21, GP22 and GP26 (pins on the upper side of the Pico 2 board)
- M0–M7 on GP2–GP9 are **copies** of the rows (M0–M3) and of the columns read (M4–M7). The program puts out the same values every clock. The lines to measure are moved to separate pins so that the keypad wires and the AD3 wires do not crowd into the same column of holes
- The key number K0–K3 (bits 0–3 of `code`) is on GP10–GP13. While a key is pressed, the LED on the Pico 2 board (GP25) is lit
- The AD3 Logic reads 12 lines. DIO0–DIO3 are the copies of the rows, DIO4–DIO7 the copies of the columns, and DIO8–DIO11 the key number

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Runs the Soft-FPGA. Powered from USB |
| KP | 4 × 4 membrane keypad (8 pins, 2.54 mm socket) | 1 | 16 keys |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires (8 male-female, 1 male-male) | | The keypad socket is female |
| AD | Analog Discovery 3 | 1 | Measures 12 lines with Logic |

The power supply is 3.3 V (the Pico 2 GPIO). The book's default of 5 V is not used because 5 V on a Pico 2 pin damages it (0-3).
The keypad needs no power supply. The only current is the one that flows from the pull-up through the pressed key into the L row, 3.3 V ÷ 50 kΩ ≈ 66 µA (estimate).
tommie-fence has no keypad part, so it is drawn as an instrument off the board (`type: device`).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/breadboard/14-keypad-scan.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Keypad into row a (top), AD3 Logic into row j
board: full
parts:
  MCU: pico2 @ h5
  KP:
    type: device
    at: top
    label: Keypad
    pins: [C3, C2, C1, C0, R3, R2, R1, R0]
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, DIO9, DIO10, DIO11]
wires:
  - KP.C3 -- a14 yellow
  - KP.C2 -- a16 yellow
  - KP.C1 -- a18 yellow
  - KP.C0 -- a19 yellow
  - KP.R3 -- a20 blue
  - KP.R2 -- a21 blue
  - KP.R1 -- a23 blue
  - KP.R0 -- a24 blue
  - j12 -- -b12 black
  - AD.GND -- -b6 black
  - AD.DIO0 -- j8 green
  - AD.DIO1 -- j9 green
  - AD.DIO2 -- j10 green
  - AD.DIO3 -- j11 green
  - AD.DIO4 -- j13 green
  - AD.DIO5 -- j14 green
  - AD.DIO6 -- j15 green
  - AD.DIO7 -- j16 green
  - AD.DIO8 -- j18 purple
  - AD.DIO9 -- j19 purple
  - AD.DIO10 -- j20 purple
  - AD.DIO11 -- j21 purple
```

</details>

- Insert the Pico 2 at `@ h5` with the USB to the left (as in 6-2). In the upper row of pins (row c), pins 21, 22, 24 and 25 (GP16–GP19) are in columns 24, 23, 21 and 20, and pins 26, 27, 29 and 31 (GP20, GP21, GP22, GP26) in columns 19, 18, 16 and 14
- The 8 keypad wires (rows blue, columns yellow) go into row a of the upper block
- In the lower row of pins (row h), pins 4–7 (GP2–GP5) are in columns 8–11, pins 9–12 (GP6–GP9) in columns 13–16, and pins 14–17 (GP10–GP13) in columns 18–21. The AD3 Logic wires (copies green, number purple) go into row j of each column
- GND goes from pin 8 (column 12) to the lower − rail. The AD3 GND goes there too. The keypad does not use GND
- Pins 1–8 of the keypad socket are not necessarily in the order R0–R3, C0–C3 (the assumption above). To measure the keypad wires themselves, move AD3 DIO0–DIO7 to row b, next to row a

## Pico 2 program

It is put together as in 6-18 (5-3, 5-7). What is new is switching the row pins between "output, L" and "input (released)".

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | A timer interrupt every 500 µs puts in 0 and 1 in turn and evaluates (5-7). 1 kHz |
| `rst` | (no pin) | — | 1 only for the first 2 clocks after start-up |
| `row_n[3:0]` | GP16–GP19 | Output or input | Only a 0 row is an output (L); a 1 row is an input |
| `col_n[3:0]` | GP20, GP21, GP22, GP26 | Input | Internal pull-up enabled |
| Copies of `row_n` and `col_n` | GP2–GP5, GP6–GP9 | Output | Read with Logic |
| `code[3:0]` | GP10–GP13 | Output | Read with Logic |
| `pressed` | GP25 | Output | LED on the Pico 2 board |
| `valid` | (no pin) | — | Not used |

`keypad_pico.cpp`:

```cpp
// 6-14 Scanning a keypad — run keypad_scan fixed at 1 kHz with the repeating timer of 5-7
#include "pico/stdlib.h"
#include "Vkeypad_scan.h"

constexpr uint PIN_ROW[4] = {16, 17, 18, 19};  // rows R0-R3. Pull L or release (make an input)
constexpr uint PIN_COL[4] = {20, 21, 22, 26};  // columns C0-C3. Internal pull-up
constexpr uint PIN_MON0   = 2;       // GP2-GP9: copies of the rows and columns (watched with Logic)
constexpr uint PIN_CODE0  = 10;      // GP10-GP13: key number (4 bits)
constexpr uint PIN_PRESSED = 25;     // GP25: LED on the Pico 2 board
constexpr int64_t HALF_US = 500;     // half period 500 µs → clock 1 kHz

static VerilatedContext ctx;
static Vkeypad_scan top{&ctx};
static unsigned g_clk = 0;

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    if (g_clk) {                                // read only once, before the rising edge
        unsigned c = 0;
        for (uint i = 0; i < 4; i++) c |= (gpio_get(PIN_COL[i]) ? 1u : 0u) << i;
        top.col_n = c;
    }
    top.clk = g_clk;
    top.eval();
    for (uint i = 0; i < 4; i++) {
        // only a 0 row is an output (L); the others go back to inputs and are released. Two keys pressed at once do not make rows fight
        gpio_set_dir(PIN_ROW[i], ((top.row_n >> i) & 1u) ? GPIO_IN : GPIO_OUT);
        gpio_put(PIN_MON0 + i, (top.row_n >> i) & 1u);       // copy of the row
        gpio_put(PIN_MON0 + 4 + i, (top.col_n >> i) & 1u);   // copy of the column read
        gpio_put(PIN_CODE0 + i, (top.code >> i) & 1u);
    }
    gpio_put(PIN_PRESSED, top.pressed);
    return true;                                // call again
}

int main() {
    for (uint i = 0; i < 4; i++) {
        gpio_init(PIN_ROW[i]);
        gpio_put(PIN_ROW[i], 0);                // always L when made an output
        gpio_set_dir(PIN_ROW[i], GPIO_IN);
        gpio_init(PIN_COL[i]);
        gpio_set_dir(PIN_COL[i], GPIO_IN);
        gpio_pull_up(PIN_COL[i]);
    }
    for (uint p = PIN_MON0; p < PIN_CODE0 + 4; p++) {   // GP2-GP13 are outputs
        gpio_init(p);
        gpio_set_dir(p, GPIO_OUT);
    }
    gpio_init(PIN_PRESSED);
    gpio_set_dir(PIN_PRESSED, GPIO_OUT);

    // hold reset for 2 clocks
    top.col_n = 0xF;
    top.rst = 1;
    for (int i = 0; i < 2; i++) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
    }
    top.rst = 0;

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);   // negative period: interval between call starts (5-7)
    while (true) tight_loop_contents();
}
```

The build follows the same steps as 6-18, with the last line of `CMakeLists.txt` and `verilate.sh` replaced by the following.

```cmake
add_soft_fpga(keypad_pico keypad_pico.cpp keypad_scan)
```

`verilate.sh`:

```bash
#!/bin/sh
# Turn the Verilog into C++ (type this inside the sfa-dev container)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc
verilator --cc --no-timing --no-trace -Wall --prefix Vkeypad_scan --top-module keypad_scan --Mdir v_keypad_scan \
  keypad_scan.v
```

Building from an empty folder produced `build/keypad_pico.uf2` (95 744 bytes). `keypad_pico.cpp` gave no warnings. **It has not been run on hardware.**

## Run it — simulation on a PC

The test `sim/14-keypad-scan-tb.v` models the keypad as "if the row of the pressed key is L, make its column L" and presses the 16 keys one at a time.
For 5 ms at the start and end of each press, the contact randomly closes and opens every 0.5 ms (bounce). Each key is held for 100 ms, and the press time is shifted by 1 ms against the scan each time.

```bash
# bash on WSL2
iverilog -g2012 -o tb sim/14-keypad-scan.v sim/14-keypad-scan-tb.v && vvp -n tb
```

```text
16 keys with 5 ms bounce: valid 16, wrong code 0, keys not exactly once 0
press to valid: 16..27 ms
PASS
```

- For all 16 keys, `valid` came exactly once even with bounce, and the number was right
- From the start of the press to `valid` is 16–27 ms. 5 scans (20 ms) plus the bounce time and which row was being scanned when the key was pressed

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0–DIO11. The DIO are 3.3 V. Share GND (0-4). DIO0–DIO7 are the copies of the rows and columns |
| Bus | Make DIO11–DIO8 one bus (decimal) to read the key number |
| Time base | 8 ms/div (80 ms over 10 divisions). Sampling 100 kS/s (8000 samples in 80 ms) |
| Trigger | Falling edge of DIO5 (C1). Press key 5 to stop |

The fastest change is the 1 ms of the rows, and 100 kS/s is 100 times that. The copies change only once per clock, so to see the time for a column to return to H through the pull-up after its row is released (estimated at a few µs), move the DIO to row b.

## Expected Logic screen

`sim/14-keypad-scan-wave-tb.v` pressed key 5 (R1, C1) from 10 to 50 ms with no bounce. 0 ms is where the reset is released.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/14-keypad-scan.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 C1 L only with R1 L, code 5 after 5 scans
device: ad3
time: 8ms/div
sample: 100kHz
signals:
  R0: dio0 pattern 0111 bit 1ms repeat
  R1: dio1 pattern 1011 bit 1ms repeat
  R2: dio2 pattern 1101 bit 1ms repeat
  R3: dio3 pattern 1110 bit 1ms repeat
  C0: dio4 high
  C1: dio5 edges 0s=1 13ms=0 14ms=1 17ms=0 18ms=1 21ms=0 22ms=1 25ms=0 26ms=1 29ms=0 30ms=1 33ms=0 34ms=1 37ms=0 38ms=1 41ms=0 42ms=1 45ms=0 46ms=1 49ms=0 50ms=1
  C2: dio6 high
  C3: dio7 high
  K0: dio8 edges 0s=0 32ms=1
  K1: dio9 low
  K2: dio10 edges 0s=0 32ms=1
  K3: dio11 low
buses:
  Code: K3..K0 dec
cursors: [13.5ms, 32.5ms]
trigger: C1 falling at 13ms
```

</details>

- R0–R3 go L in turn, 1 ms each. One round takes 4 ms
- After the key is pressed, C1 is L only while R1 is L (13, 17, 21, … ms). X1 (13.5 ms) is the first
- At 32 ms, when the 5th scan (from 29 ms) ends, the number 5 (`0101`) comes out. X2 (32.5 ms). ΔX (delta X) = 19 ms
- After the release at 50 ms, C1 no longer goes L. The number stays 5 until the next key is pressed. The release is accepted at 72 ms (`pressed` is the GP25 LED, so it does not appear in Logic)

## Values to check

Simulation values. Not measured on hardware. On hardware, read the row order, the column when a key is pressed, and the time the number comes out with Logic, and add them to the table.

| Measure | Simulation | Hardware (measure and fill in) |
| --- | --- | --- |
| Time one row is held L | 1 ms (4 ms for 4 rows) | |
| From the first C1 L to the number (ΔX in Fig. 3) | 19 ms | |
| From the press to `valid` (with 5 ms bounce) | 16–27 ms | |
| From the release to its acceptance (no bounce) | 22 ms (50 ms → 72 ms) | |
| Numbers of the 16 keys | all right (with 5 ms bounce) | |
| Size for the Tang Nano 9K (`synth_gowin`) | FF 21, LUT 62 | |

## Verification by simulation (including items out of scope)

`keypad_scan` in the text is a copy of `sim/14-keypad-scan.v`, the test is `sim/14-keypad-scan-tb.v`, and Fig. 3 was copied from the output of `sim/14-keypad-scan-wave-tb.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall`) | no warnings | 0 | Agrees |
| test (Icarus Verilog 12.0) | the 3 lines in the text | the same 3 lines | Agrees |
| same test (Verilator 5.042, `--binary --timing`) | `PASS` | `PASS`. The `$random` bounce differs, so the delay is 16–25 ms | Agrees |
| the 80 ms of Fig. 3 | lane and bus values | the same on every clock (`pressed` goes 1 at 32 ms and 0 at 72 ms) | Agrees |
| size (`yosys -p "read_verilog 14-keypad-scan.v; synth_gowin -top keypad_scan; stat"`) | FF 21, LUT 62 | DFFR 3, DFFRE 18, LUT1 36, LUT2 9, LUT3 8, LUT4 9 (plus ALU 3 and MUX2_LUT5–8 34) | Agrees |
| `.uf2` build (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 in `wb-pico-sdk`) | 95 744 bytes | 95 744 bytes. 0 warnings in the `.cpp` | Agrees |

Not checked:

- Writing to the Pico 2, the bounce and wire order of a real keypad, and measuring with the AD3
- How the voltage actually changes when a row pin switches between output and input (the time to return to H through the pull-up). It does not show in the copies
- Checking with picoemu (5-2). Not run for this exercise
- Behavior when two or more keys are pressed at once (the test pressed one key at a time)

## Sources

Original work. Scanning by pulling the rows L in turn and reading the columns is the standard way to read keyboards and keypads.
Debouncing is in 6-3, fixing the clock in 5-7, and the Pico 2 build in 5-1 and 6-18.
The way of running Verilog on the Pico 2 is from `verilator-TD4/main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4).
See also: [Keyboard matrix circuit (Wikipedia)](https://en.wikipedia.org/wiki/Keyboard_matrix_circuit)
