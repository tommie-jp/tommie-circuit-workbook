---
book: fpga
chapter: 5
id: 5-15
title: Adding a 7-segment display and a push button
tier: 100
source: 自作
board: BB
device: PICO
ja: 0c859915c54d209795eeb4ba1d3e0bc55255d6dd
---

# 5-15 Adding a 7-segment display and a push button

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes lint and the Pico 2 program builds as far as the `.uf2`.
> The main loop was moved to a PC and checked with button inputs ("Verification by simulation"). The button bounce in Fig. 4 is **a shape placed as an example**, not a measured waveform.

5-3 connected two switches and two LEDs to GPIO. This exercise **counts 0–9 with one push button and shows the count on a one-digit 7-segment LED display**.
The main loop is the same "read → eval → write" as in 5-3. The check on the emulator and the measurements of current, bounce and delay are split off into 5-27.

The circuit stacks three parts. The only new file is `seg_counter.v`, which joins them.

| Part | Role | From |
| --- | --- | --- |
| `edge_detect` | Makes `press`, which is 1 for one clock only at the moment the button is pressed | 2-10 |
| `count` (4 bits) | Goes up by 1 on each `press`. After 9 it returns to 0 | this exercise |
| `seg7_decoder` | Turns 0–9 into the on/off pattern of the 7 segments | 1-8 |

The button is **a signal that changes independently of the clock**, but this main loop reads the pin only once per clock, and the value does not change during the clock.
So the caution of 2-10 (take an outside signal through two stages) is not needed (on a real FPGA it is taken through two stages; see 9-2).

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/plantuml/15-seg7-button.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 A button rising edge advances count by 1, seg7_decoder drives the 7-segment display. count also goes to the AD3
rectangle "GP26\n(push button)" as PIN_IN #E6F4EA
rectangle "1. Read\ngpio_get\ninvert L to 1" as RD #E8F0FE
rectangle "edge_detect\n(2-10)\npress at the moment of pressing" as ED #FFF8E1
rectangle "count (4 bits)\n+1 on press\n0 after 9" as CNT #FFF8E1
rectangle "seg7_decoder\n(1-8)\nseg[6:0]" as DEC #FFF8E1
rectangle "3. Write\nseg → GP9-GP12, GP16-GP18\ncount → GP19-GP22" as WR #E8F0FE
rectangle "7-segment, AD3" as PIN_OUT #E6F4EA

PIN_IN --> RD
RD --> ED : btn
ED --> CNT : press
CNT --> DEC : count
DEC --> WR : seg
CNT --> WR : count
WR --> PIN_OUT
@enduml
```

</details>

## Verilog

`seg_counter.v` (written in this exercise):

```verilog
// seg_counter.v: counts 0-9 on each press of the push button and shows it on the 7-segment display
module seg_counter (
    input  wire       clk,
    input  wire       rst,
    input  wire       btn,      // 1 = being pressed
    output reg  [3:0] count,    // 0-9
    output wire [6:0] seg       // {g, f, e, d, c, b, a}. 1 lights the segment
);
    wire press;
    wire release_unused;

    edge_detect u_edge (
        .clk(clk), .rst(rst), .in(btn),
        .rise(press), .fall(release_unused)
    );

    always @(posedge clk)
        if (rst)
            count <= 4'd0;
        else if (press)
            count <= (count == 4'd9) ? 4'd0 : count + 4'd1;

    seg7_decoder u_dec (.d(count), .seg(seg));
endmodule
```

- Put `edge_detect.v` (2-10) and `seg7_decoder.v` (1-8) unchanged in the same folder
- `fall` is not used. Receiving it on the `release_unused` wire keeps `-Wall` from warning
- `seg` is 1 for lit. On a common-cathode display (the 5161AS below), a segment given a 1 lights

To turn it into C++, replace the last line of `verilate.sh` from 5-1 with the following. The `-Wall` lint gives no warnings (Verilator 5.048).

```bash
# bash on WSL2
verilator --cc --no-timing --no-trace -Wall --prefix Vseg_counter --Mdir v_seg_counter seg_counter.v edge_detect.v seg7_decoder.v
```

## Pin mapping (Table 1)

| Verilog port | Direction | GPIO (pin number) | Connects to | When 1 |
| --- | --- | --- | --- | --- |
| `btn` | input | GP26 (pin 31) | SW1 (push button) | the button is pressed (the pin is L) |
| `seg[0]` (a) | output | GP11 (pin 15) | R1 → a of DS1 | lit (the pin is H) |
| `seg[1]` (b) | output | GP12 (pin 16) | R2 → b of DS1 | lit |
| `seg[2]` (c) | output | GP16 (pin 21) | R3 → c of DS1 | lit |
| `seg[3]` (d) | output | GP17 (pin 22) | R4 → d of DS1 | lit |
| `seg[4]` (e) | output | GP18 (pin 24) | R5 → e of DS1 | lit |
| `seg[5]` (f) | output | GP10 (pin 14) | R6 → f of DS1 | lit |
| `seg[6]` (g) | output | GP9 (pin 12) | R7 → g of DS1 | lit |
| `count[0]` | output | GP22 (pin 29) | DIO1 of the AD3 | 1 |
| `count[1]` | output | GP21 (pin 27) | DIO2 of the AD3 | 1 |
| `count[2]` | output | GP20 (pin 26) | DIO3 of the AD3 | 1 |
| `count[3]` | output | GP19 (pin 25) | DIO4 of the AD3 | 1 |
| `clk` `rst` | — | not connected to a pin | the main loop feeds 0 and 1 | — |

- The push button sits between the pin and GND, and the internal pull-up pulls the pin H. Pressed, the pin is L; the C++ inverts it and passes "pressed = 1" to the Verilog (5-3)
- GP26 can also be an ADC input, but `gpio_init` makes it an ordinary GPIO
- The four `count` bits are copied out to **put a value inside the circuit on pins** (as in 5-5). It takes fewer wires than reading the 7 segment lines with Logic

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/15-seg7-button.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Pico 2 GPIO to a 7-segment display, button and AD3
parts:
  U1: pico2 12,6
  SEGg: port 6,5.2
  SEGf: port 6,6
  SEGa: port 6,8
  SEGb: port 6,8.8
  BTN: port 18,4
  CNT0: port 18,4.8
  CNT1: port 18,5.6
  CNT2: port 18,6.4
  CNT3: port 18,7.2
  SEGe: port 18,8
  SEGd: port 18,8.8
  SEGc: port 18,9.6
  GP: ground 10,10
  SEGa: port 22,2
  R1: resistor 22,2 25,2 330
  SEGb: port 22,3.2
  R2: resistor 22,3.2 25,3.2 330
  SEGc: port 22,4.4
  R3: resistor 22,4.4 25,4.4 330
  SEGd: port 22,5.6
  R4: resistor 22,5.6 25,5.6 330
  SEGe: port 22,6.8
  R5: resistor 22,6.8 25,6.8 330
  SEGf: port 22,8
  R6: resistor 22,8 25,8 330
  SEGg: port 22,9.2
  R7: resistor 22,9.2 25,9.2 330
  DS1: seg7 33,6
  GC: ground 31.2,10
  BTN: port 22,12
  SW1: button 22,12 22,14
  GB: ground 22,14
  AD:
    type: device
    at: 30,13
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, GND]
  BTN: port 26,11.8
  CNT0: port 26,12.5
  CNT1: port 26,13.2
  CNT2: port 26,13.9
  CNT3: port 26,14.6
  GA: ground 28.8,15.3
wires:
  - U1.GP9 -| 10.2,5.2
  - 10.2,5.2 -- 6,5.2
  - U1.GP10 -| 9.8,6
  - 9.8,6 -- 6,6
  - U1.GP11 -| 9.4,8
  - 9.4,8 -- 6,8
  - U1.GP12 -| 10.4,8.8
  - 10.4,8.8 -- 6,8.8
  - U1.GND18 -| 10,10
  - U1.GP26 -| 14,4
  - 14,4 -- 18,4
  - U1.GP22 -| 14.4,4.8
  - 14.4,4.8 -- 18,4.8
  - U1.GP21 -| 14.8,5.6
  - 14.8,5.6 -- 18,5.6
  - U1.GP20 -| 15.2,6.4
  - 15.2,6.4 -- 18,6.4
  - U1.GP19 -| 15.6,7.2
  - 15.6,7.2 -- 18,7.2
  - U1.GP18 -| 16,8
  - 16,8 -- 18,8
  - U1.GP17 -| 16.4,8.8
  - 16.4,8.8 -- 18,8.8
  - U1.GP16 -| 16.8,9.6
  - 16.8,9.6 -- 18,9.6
  - 25,2 -- 30,2
  - 30,2 |- DS1.a
  - 25,3.2 -- 29.4,3.2
  - 29.4,3.2 |- DS1.b
  - 25,4.4 -- 28.8,4.4
  - 28.8,4.4 |- DS1.c
  - 25,5.6 -- 28.4,5.6
  - 28.4,5.6 |- DS1.d
  - 25,6.8 -- 28.8,6.8
  - 28.8,6.8 |- DS1.e
  - 25,8 -- 29.4,8
  - 29.4,8 |- DS1.f
  - 25,9.2 -- 30,9.2
  - 30,9.2 |- DS1.g
  - DS1.COM1 -| 31.2,10
  - DS1.COM2 -| 31.2,10
  - AD.DIO0 -| 28.4,11.8
  - 28.4,11.8 -- 26,11.8
  - AD.DIO1 -| 28,12.5
  - 28,12.5 -- 26,12.5
  - AD.DIO2 -| 27.2,13.2
  - 27.2,13.2 -- 26,13.2
  - AD.DIO3 -| 27.6,13.9
  - 27.6,13.9 -- 26,13.9
  - AD.DIO4 -| 28,14.6
  - 28,14.6 -- 26,14.6
  - AD.GND -| 28.8,15.3
style:
  pitch: 1.2
```

</details>

- Ports with the same name are connected (`SEGa` and so on). Of the resistors, R1 is for a and R7 for g
- One resistor (330 Ω, E24) per segment. COM1 and COM2 go to GND
- The current is about 3.9 mA per segment, and about 27 mA in COM for "8" (calculated values; the basis and how to measure them are in 5-27)
- The AD3 reads the button voltage on DIO0 and the 4 bits of `count` on DIO1–DIO4

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/15-seg7-button.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 7-seg, 7 resistors, button right of Pico 2, AD3 above
board: full
parts:
  SW1: button @ e50
  MCU: pico2 @ g8
  W1:
    type: usb-cable
    from: MCU.USB
  DS1: seg7 @ d33 r180
  R3: resistor c34 c29 330 cap=below
  R4: resistor b36 b30 330 cap=above
  R5: resistor c37 c41 330 cap=below
  R2: resistor i33 i29 330 cap=above:-2,0
  R1: resistor j34 j30 330 cap=below
  R6: resistor i36 i40 330 cap=above:3,0
  R7: resistor j37 j41 330 cap=below
  AD:
    type: device
    at: top
    label: AD3 Logic
    pins: [GND, DIO1, DIO2, DIO3, DIO4, DIO0]
wires:
  - j52 -- -b52 black
  - a35 -- -t35 black
  - h20 -- -b20 black
  - -t60 -- -b60 black
  - a17 -- a52 purple
  - a27 -- a29 yellow
  - a26 -- a30 yellow
  - a24 -- a41 yellow
  - h23 -- h29 brown
  - h22 -- h30 orange
  - h21 -- h40 gray
  - h19 -- h41 blue
  - AD.GND -- -t1 black
  - AD.DIO0 -- a50 green
  - AD.DIO1 -- a19 green
  - AD.DIO2 -- a21 green
  - AD.DIO3 -- a22 green
  - AD.DIO4 -- a23 green
```

</details>

- Of the 7 lines, those from the **upper row** of the Pico 2 (GP16, GP17, GP18) leave from the top edge (row a), and those from the **lower row** (GP9–GP12) from the bottom edge (row h)
- The 7-segment display DS1 (5161AS) is turned 180 degrees (`r180`) and plugged into rows d to h. The upper row of pins is dp, c, COM1, d, e from the left, and the lower row is b, a, COM2, f, g from the left
- Each resistor runs 4–6 holes sideways from the column of a display pin, and the wire from the Pico 2 goes into the column at its far end. **Do not put a resistor pin and a wire end in the same hole**
- The wires from the Pico 2 to the resistors have different colors so they can be told apart (yellow c, d, e; brown b; orange a; gray f; blue g)
- The push button SW1 goes in columns 50–52 at the right end (the left of the Pico 2 is kept free for the USB cable)
- The purple wire runs from GP26 over the top of the board to the upper side of the push button (a52); the lower side goes to GND by a black wire (j52 → − rail)
- The green wires (DIO0–DIO4 of the AD3) go to the push button column and to GP22, GP21, GP20, GP19
- The top and bottom − rails are joined by the black wire at the right end. GND goes from GND13 (h20) to the bottom rail, and COM to the top rail
- Power comes from the USB of the Pico 2. The + rails are not used

## Parts

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Runs the Soft-FPGA. Powered over USB |
| DS1 | 7-segment LED 5161AS (red, common cathode, 0.56 inch, 1 digit) | 1 | Shows the digit |
| R1–R7 | 330 Ω, E24, 1/4 W | 7 | Set the segment current |
| SW1 | Tactile switch (4 pins) | 1 | Button that advances the count |
| — | Breadboard (full, 63 columns) | 1 | |
| AD | Analog Discovery 3 | 1 | Measures 5 lines with Logic |

The supply is 3.3 V (the GPIO of the Pico 2; why not 5 V is in 0-3).
The current is at most about 27 mA (calculated value), within the rough guide for the breadboard (5-27).

## Pico 2 program

The build is the same as in 5-1 (["Files" and "Build" in 5-1](01-verilator-on-pico.md#files)). Put `seg_counter.v`, `edge_detect.v` and `seg7_decoder.v` in the working folder,
and replace the last line of `verilate.sh` (above), the last line of `CMakeLists.txt` and the main-loop `.cpp`.

```cmake
add_soft_fpga(seg515 seg515.cpp seg_counter)
```

`seg515.cpp`:

```cpp
// 5-15 7-segment display and push button — runs seg_counter.v on the Pico 2
#include "pico/stdlib.h"
#include "Vseg_counter.h"

// Verilog ports to GPIO (Table 1). The index is the bit number
static const uint PIN_SEG[7] = {11, 12, 16, 17, 18, 10, 9};   // seg[0..6] = a b c d e f g
static const uint PIN_MON[4] = {22, 21, 20, 19};              // copy count[0..3] to the AD3
static const uint PIN_BTN    = 26;                            // L when pressed (internal pull-up)

static void write_pins(const uint *pins, int n, unsigned v) {
    for (int i = 0; i < n; i++) gpio_put(pins[i], (v >> i) & 1u);
}

static void tick(Vseg_counter &top) {
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
}

int main() {
    for (int i = 0; i < 7; i++) { gpio_init(PIN_SEG[i]); gpio_set_dir(PIN_SEG[i], GPIO_OUT); }
    for (int i = 0; i < 4; i++) { gpio_init(PIN_MON[i]); gpio_set_dir(PIN_MON[i], GPIO_OUT); }
    gpio_init(PIN_BTN);
    gpio_set_dir(PIN_BTN, GPIO_IN);
    gpio_pull_up(PIN_BTN);

    VerilatedContext ctx;
    Vseg_counter top{&ctx};

    top.rst = 1; top.btn = 0;
    tick(top);
    tick(top);
    top.rst = 0;

    while (true) {
        top.btn = gpio_get(PIN_BTN) ? 0 : 1;      // 1. read. L when pressed, so invert
        tick(top);                                // 2. eval
        write_pins(PIN_SEG, 7, top.seg);          // 3. write
        write_pins(PIN_MON, 4, top.count);
    }
}
```

Built by the steps of 5-1, `build/seg515.uf2` is 93 696 bytes, text 50 476 and bss 2 388 bytes (Verilator 5.048, Pico SDK 2.2.0). **It has not been run on hardware.**

- Even while the button is held L, `press` is 1 for only the one loop in which it was pressed, so the count advances only once
- With **contact bounce** (the contacts bounce and go between L and H several times), this circuit advances once per bounce (row 3 of the check below). How to remove it is in 6-3

## Instrument settings

The Logic of the AD3 records the button (DIO0) and the 4 bits of `count` (DIO1–DIO4) together.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0–DIO4. Sample rate 100 kS/s (10 µs per sample). Time base 3 ms/div. Make one bus (COUNT = DIO4, DIO3, DIO2, DIO1, hexadecimal) |
| Logic trigger | Falling edge of DIO0 (the moment the button is pressed) |

100 kS/s is about 100 times faster than the bounce (on the order of ms). The 30 ms window is 3000 samples, within 32 768 samples.
`count` changes one main-loop pass after the button (expected to be on the order of µs), which is within one sample, so it is drawn as 0.

## Expected Logic screen

Fig. 4 shows **two presses**. The first is a clean press, the second bounces once (the bounce width is an example).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/15-seg7-button.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 A clean press adds 1, a bouncing one adds 2 (example)
device: ad3
time: 3ms/div
start: -4ms
sample: 100kHz
signals:
  BTN: dio0 pattern 111100000011111101000000111111 bit 1ms from -4ms
  CNT0: dio1 pattern 000011111111111100111111111111 bit 1ms from -4ms
  CNT1: dio2 pattern 000000000000000011111111111111 bit 1ms from -4ms
  CNT2: dio3 pattern 000000000000000000000000000000 bit 1ms from -4ms
  CNT3: dio4 pattern 000000000000000000000000000000 bit 1ms from -4ms
buses:
  COUNT: CNT3 CNT2 CNT1 CNT0 hex
trigger: BTN falling at 0s
```

</details>

- The time BTN is L is the time the button is held. The first press is held for 6 ms, and COUNT goes 0 → 1
- The second press falls to L twice, at 12 ms and at 14 ms, and COUNT goes 1 → 2 → 3, **advancing by two**. The display passes 2 for an instant and shows 3
- COUNT equals the digit on the display, so **Logic reads the internal value without looking at the display**

## Values to check

The values in the table are results run on a PC. The picoemu results and the bounce, delay and current on hardware are in 5-27.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| The display | 0 at power-on. 1 after one press | The path push button → `edge_detect` → `count` → `seg7_decoder` → display works |
| 10 presses | 0 → 1 → … → 9 → 0 | The wrap after 9 |
| The COUNT bus (DIO1–DIO4) | Same as the digit on the display | The internal value is copied to pins |

## Verification by simulation (including items out of scope)

`seg_counter.v` was linted together with `edge_detect.v` (2-10) and `seg7_decoder.v` (1-8), and the `seg515.cpp` of the text was run on a PC with the same stand-in GPIO as in 5-3 (Verilator 5.042 on the local machine),
changing the button pin value per loop in three ways (`sim/15-seg7-button.v`, `sim/15-seg7-button-pc.cpp`).
The `.uf2` and `arm-none-eabi-size` come from a build with the Docker image of the text (the same as 5-9).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | no warnings | 0 warnings | Agrees |
| 10 loops released, 20 held, 20 released | stays 0 → 1 in the loop where pressed → still 1 after release | 0 in loop 1 (seg 0x3F), 1 in loop 11 (0x06), 1 from then on | Agrees |
| Bouncing press (L, H, L) | +1 on the first L, another +1 on the second L. **One press advances by two** | after 3 released loops, 1 in the L loop, then 2 in the next L loop after an H | Agrees |
| 2 loops released, 2 held, × 10 | 0 → 1 → … → 9 → 0 | 0, 1, …, 9, 0 (advancing in loops 3, 7, 11 … 39) | Agrees |
| Values of `seg` | 0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x6F (table of 1-8) | same | Agrees |
| Pin numbers | GP9 = pin 12 … GP26 = pin 31 | same as the standard Pico pinout | Agrees |
| Current for "8" | about 27 mA | 7 × (3.3 − 2.0) ÷ 330 = 27.6 mA (calculated) | Agrees as a calculated value |
| Size of the `.uf2` | 93 696 bytes, text 50 476, bss 2 388 | 93 696 bytes, text 50 476, bss 2 388 | Agrees |

Not verified: the check on picoemu, and the bounce, delay, pin voltages and COM current on hardware (5-27).

## Sources

Original work. `edge_detect` is from 2-10 and `seg7_decoder` from 1-8. The "read → eval → write" main loop and reading a DIP switch with the internal pull-up and inverting it are from 5-3
(modeled on `verilator-TD4/main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)).
The Pico 2 pin numbers are from [Pico-2-Pinout.pdf](https://datasheets.raspberrypi.com/pico/Pico-2-Pinout.pdf).
The pin order of the 5161AS 7-segment LED is from 10-7 of the circuits book and the parts list of breadboard-fence. How to use the Logic of the AD3 is in 0-4.
