---
book: fpga
chapter: 5
id: 5-3
title: Connecting Verilog inputs and outputs to GPIO — read the inputs, eval, write the outputs
tier: 50
source: 自作
board: BB
device: PICO
ja: 7f93167a700f7231732a5a664fb03526c5822bbb
---

# 5-3 Connecting Verilog inputs and outputs to GPIO — read the inputs, eval, write the outputs

> [!WARNING]
> **This exercise has not been built on hardware.** We did the Verilog lint, the `.uf2` build, and ran the same main loop on a PC to check the inputs and outputs.
> It has not been written to a Pico 2 and measured. The delay from input to output is to be measured and written into the table.

`blink.v` of 5-2 had only one output and no input. In this exercise the Verilog gets two inputs and two outputs,
connected to GPIO pins of the Pico 2. The main loop repeats these three steps.

1. **Read**: read the input pins with `gpio_get` and put them into the Verilog input port (`top.sw`)
2. **eval**: take `clk` from 0 → 1, calling `eval()` twice, to advance the circuit by one clock
3. **Write**: put the Verilog output port (`top.led`) out on the output pins with `gpio_put`

The Verilog side does not know the pin numbers. Which port goes to which pin is decided on the C++ side (Table 1).

## Pin mapping (Table 1)

| Verilog port | Direction | GPIO (pin number) | Part | When 1 |
| --- | --- | --- | --- | --- |
| `sw[0]` | input | GP17 (pin 22) | SW1 (switch 1 of the DIP switch) | the switch is ON (the pin is L) |
| `sw[1]` | input | GP16 (pin 21) | SW2 (switch 2 of the DIP switch) | the switch is ON (the pin is L) |
| `led[0]` | output | GP14 (pin 19) | R1, D1 | the LED lights (the pin is H) |
| `led[1]` | output | GP15 (pin 20) | R2, D2 | the LED lights (the pin is H) |
| `clk` | — | not connected to a pin | `tick()` in the main loop | — |
| `rst` | — | not connected to a pin | 1 for only 2 clocks at startup | — |

- One side of the DIP switch goes to GND, and the pin is pulled H by the Pico 2's internal pull-up.
  `read_sw()` in C++ inverts it and passes "ON = 1" to the Verilog
- Do not use the internal pull-down to make "ON = H". The A2 revision of the RP2350 chip has a fault where an input pin stays around 2 V
  and the internal pull-down does not bring it to L (erratum RP2350-E9 in the datasheet). The internal pull-up is not affected by this fault
- The pins were chosen in an order where the breadboard wires do not cross (Soft-FPGA-TD4 has the DIP switch on GP10–GP13 and the LEDs on GP2–GP5).
  To change the pins, edit only Table 1 and the two arrays in `main.cpp`

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/plantuml/03-gpio-io.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The three steps of the main loop. Read → eval (2 D-FFs copy sw to led) → write

rectangle "GP17, GP16\n(DIP switch)" as PIN_IN #E6F4EA
rectangle "1. Read\nread_sw()\ninvert L to 1" as RD #E8F0FE
rectangle "2. eval (io_reg.v)\n2 D-FFs\non the rising edge of clk\nled <= sw" as FF #FFF8E1
rectangle "3. Write\nwrite_led()\n1 to H" as WR #E8F0FE
rectangle "GP14, GP15\n(LED)" as PIN_OUT #E6F4EA

PIN_IN --> RD
RD --> FF : top.sw
FF --> WR : top.led
WR --> PIN_OUT
WR ..> RD : next pass
@enduml
```

</details>

`io_reg.v` is a 2-bit register (two D flip-flops, 2-1) that copies `sw` to `led` on every rising edge of the clock.
Read, eval and write happen in order in one pass, so a value read in a pass appears on the pins at the end of that pass.

## Verilog

```verilog
// io_reg.v: copy the 2 inputs sw to the 2 outputs led on every rising clock edge
module io_reg (
    input  wire       clk,
    input  wire       rst,
    input  wire [1:0] sw,
    output reg  [1:0] led
);
    always @(posedge clk)
        if (rst)
            led <= 2'b00;
        else
            led <= sw;
endmodule
```

The C++ is made with `verilate.sh` of 5-1, with the last line changed to the following. The `-Wall` lint passed with no warnings (Verilator 5.048).

```bash
# bash on WSL2
verilator --cc --no-timing --no-trace -Wall --prefix Vio_reg --Mdir v_io_reg io_reg.v
```

## Pico 2 program

The build is as in [the "Files" and "Build it" of 5-1](01-verilator-on-pico.md#files).
What changes is the last line of `verilate.sh` (above), the last line of `CMakeLists.txt` (next) and `main.cpp`.

```cmake
add_soft_fpga(io_reg_pico main.cpp io_reg)
```

`main.cpp`:

```cpp
// Run io_reg.v on the Pico 2. The input is the DIP switch, the output is the LEDs
#include "pico/stdlib.h"
#include "Vio_reg.h"

// Mapping of Verilog ports to GPIO (Table 1). The index is the bit number
static const uint PIN_SW[2]  = {17, 16};   // sw[0] = GP17 (SW1), sw[1] = GP16 (SW2)
static const uint PIN_LED[2] = {14, 15};   // led[0] = GP14 (D1), led[1] = GP15 (D2)

// 1. Read: turning a switch ON gives L (internal pull-up). Invert it to 1
static uint8_t read_sw() {
    uint8_t v = 0;
    for (int i = 0; i < 2; i++)
        if (!gpio_get(PIN_SW[i])) v |= 1u << i;
    return v;
}

// 3. Write: 1 gives H (the LED lights)
static void write_led(uint8_t v) {
    for (int i = 0; i < 2; i++)
        gpio_put(PIN_LED[i], (v >> i) & 1);
}

// 2. eval: twice, on the falling and the rising edge. This is one clock
static void tick(Vio_reg &top) {
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
}

int main() {
    for (int i = 0; i < 2; i++) {
        gpio_init(PIN_SW[i]);
        gpio_set_dir(PIN_SW[i], GPIO_IN);
        gpio_pull_up(PIN_SW[i]);
        gpio_init(PIN_LED[i]);
        gpio_set_dir(PIN_LED[i], GPIO_OUT);
    }

    VerilatedContext ctx;
    Vio_reg top{&ctx};

    top.rst = 1;                 // hold reset for 2 clocks
    tick(top);
    tick(top);
    top.rst = 0;

    while (true) {
        top.sw = read_sw();      // 1. read
        tick(top);               // 2. eval
        write_led(top.led);      // 3. write
    }
}
```

Built from an empty folder with the steps of 5-1, this gave `build/io_reg_pico.uf2` (92 672 bytes). **It has not been run on hardware.**

### Running the main loop on a PC

As in 5-2, the GPIO functions were replaced by PC stand-ins and `main.cpp` was run on a PC.
The input pin values (1 = H = OFF, 0 = L = ON) were changed each pass, and the output pins at the end of that pass were printed.

```text
loop 1: GP17=1 GP16=1 -> GP14=0 GP15=0
loop 2: GP17=0 GP16=1 -> GP14=1 GP15=0
loop 3: GP17=0 GP16=1 -> GP14=1 GP15=0
loop 4: GP17=1 GP16=0 -> GP14=0 GP15=1
loop 5: GP17=0 GP16=0 -> GP14=1 GP15=1
loop 6: GP17=1 GP16=1 -> GP14=0 GP15=0
```

- Only for the bits whose input pin was L (ON) did the output pin go H (lit). On the pins, input and output have opposite senses
- In the passes where the input changed (loops 2, 4, 5 and 6), the output changed within the same pass

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/03-gpio-io.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Two DIP switches and two LEDs on the Pico 2
parts:
  SW1: dip-switch4 4,7.02
  MCU: pico2 9,3 mirror
  R1: resistor 12,5 14,5 330
  D1: led 14,5 14,7 red
  R2: resistor 12,9 14,9 330
  D2: led 14,9 14,11 red
  G1: ground 1,8
  G2: ground 2,8
  G3: ground 14,7
  G4: ground 14,11
  G5: ground 6.5,1
wires:
  - SW1.B1 -- MCU.GP17
  - SW1.B2 -- MCU.GP16
  - SW1.A1 -| 1,8
  - SW1.A2 -| 2,8
  - MCU.GP14 -| 12,5
  - MCU.GP15 -| 11.5,9
  - 11.5,9 -- 12,9
  - MCU.GND38 -| 6.5,1
style:
  pitch: 1.2
```

</details>

- The Pico 2 box is drawn mirrored left to right (`mirror`). The inputs GP17 and GP16 come to the left, and the outputs GP14 and GP15 to the right
- Of the four switches of the DIP switch SW1, only 1 and 2 are used. The A side is GND and the B side is the GPIO. 3 and 4 are not connected
- The pull-up resistors are inside the Pico 2 (`gpio_pull_up`), so they do not appear in the figure
- The LED current is about 3.9 mA per LED, the same as 5-2 (calculated value)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/03-gpio-io.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 DIP switches to GP17, GP16, LEDs to GP14, GP15
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  R1: resistor h26 h29 330
  D1: led f29(A) f30(K) red cap=above i=3.9mA vf=2.0V
  R2: resistor h33 h36 330
  D2: led f36(A) f37(K) red cap=above i=3.9mA vf=2.0V
  SW1: dip-switch4 @ e40
  PAT:
    type: device
    at: top
    label: AD3 Patterns
    pins: [DIO0, DIO1, GND]
  LOG:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO2, DIO3, GND]
wires:
  - MCU.GND38 -- -t7 black
  - -t3 -- -b3 black
  - i23 -- i26 yellow
  - j24 -- j25 orange
  - g25 -- g33 orange
  - j30 -- -b30 black
  - j37 -- -b37 black
  - MCU.GP17 -- a27 green
  - c27 -- c40 green
  - a24 -- a26 blue
  - d26 -- d41 blue
  - j40 -- -b40 black
  - j41 -- -b41 black
  - PAT.DIO0 -- a40 green
  - PAT.DIO1 -- a41 blue
  - PAT.GND -- -t44 black
  - LOG.DIO2 -- j26 yellow
  - LOG.DIO3 -- j33 orange
  - LOG.GND -- -b44 black
```

</details>

- The left half (GP14 → R1 → D1) is the same as Fig. 2 of 5-2. GP15 goes by the orange wires j24 → j25 and g25 → g33 to R2 (h33–h36). D2 is at f36 and f37
- The inputs are pins in the top row of the Pico 2. GP17 (pin 22, column 23) goes by the green wires a27 and c27 → c40 to switch 1 of SW1 (e40), and
  GP16 (pin 21, column 24) by the blue wires a24 → a26 and d26 → d41 to switch 2 (e41)
- SW1 sits across the gap at e40–e43 and f40–f43. Switch 1 is e40–f40, switch 2 is e41–f41. The lower side goes from j40 and j41 to the − rail
- The AD3 is drawn as two boxes. The top box is Patterns (outputs signals from DIO0 and DIO1), the bottom box is Logic (reads with DIO2 and DIO3).
  In reality it is one AD3, and one GND wire is enough
- The wire colors follow the net (GP17 green, GP16 blue, GP14 yellow, GP15 orange, GND black). The + supply is not used, so there is no red

## Instrument settings

The Patterns of the AD3 feeds square waves of fixed rate into the input pins, and Logic records the four inputs and outputs at the same time.
This measures the same pattern any number of times, better than flipping the DIP switch by hand.

| Instrument | Setting |
| --- | --- |
| Patterns | DIO0 as Clock 100 Hz, DIO1 as Clock 50 Hz. The AD3's DIO are 3.3 V signals, so they can go straight into the Pico 2 pins (0-3) |
| Logic | Enable DIO0–DIO3. Sampling 100 kS/s, 4 ms/div. Make two buses (IN = DIO1, DIO0; OUT = DIO3, DIO2; binary) |
| Logic trigger | Falling edge of DIO0 |

**While Patterns is used, keep switches 1 and 2 of the DIP switch OFF.** If they are ON, a pin that the AD3 drives H is shorted to GND by the switch.

Sampling at 100 kS/s is 1000 times the fastest signal, 100 Hz. A 40 ms window is 4000 samples, within the 32 768 samples per channel of the AD3.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/03-gpio-io.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Only bits with input L give output H
device: ad3
time: 4ms/div
sample: 100kHz
signals:
  GP17: dio0 pattern 10101010 bit 5ms
  GP16: dio1 pattern 1010 bit 10ms
  GP14: dio2 pattern 01010101 bit 5ms
  GP15: dio3 pattern 0101 bit 10ms
buses:
  IN: GP16 GP17 bin
  OUT: GP15 GP14 bin
cursors: [2.5ms, 12.5ms]
trigger: GP17 falling at 5ms
```

</details>

- IN and OUT are the pin voltages in order (H = 1). Against IN going 0b11 → 0b10 → 0b01 → 0b00, OUT goes 0b00 → 0b01 → 0b10 → 0b11, the opposite bit by bit
- Fig. 4 is drawn with the delay from input to output taken as 0 (not yet measured). A delay shorter than 40 µs (1/100 of one 4 ms/div division)
  cannot be told apart on this screen, so make the scale finer with the procedure in the next table and measure it
- The cursors are in the middle of the GP17 bits (2.5 ms and 12.5 ms). ΔX (delta) is 10 ms and 1/ΔX is 100 Hz, the frequency of DIO0 of Patterns

## Values to check

Calculated values, results of running on a PC, and columns to fill in after measuring.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| SW1 ON | D1 lights (result of running on a PC) | the path `sw[0]` → `led[0]` works |
| SW2 ON | D2 lights (result of running on a PC) | the path `sw[1]` → `led[1]` works |
| IN and OUT on Logic | opposite bit by bit (Fig. 4) | the inversion (`read_sw`) and the register (`io_reg.v`) work |
| From the falling edge of the input to the rising edge of the output | measure and write it in. Set the trigger to the falling edge of GP17, 10 µs/div, sampling 10 MS/s, put the cursors on the edges of GP17 and GP14 and read ΔX | the time for read → eval → write |
| Minimum and maximum of that delay (trigger many times) | measure and write it in | the input can change anywhere in a pass, so the delay is up to one pass longer. The difference between the maximum and the minimum is a rough guide to the time for one pass of the main loop |

When the DIP switch is flipped by hand, the contact can go between H and L several times at the moment of switching (contact bounce).
The main loop is fast, so that back and forth appears as it is on the LED pin too. This can be seen by watching GP17 on Logic. Debouncing is covered in Chapter 6.

## Verification by simulation (including items out of scope)

`io_reg.v` was linted with the local Verilator 5.042, and the `main.cpp` of the text was run on a PC with stand-in GPIO
(sim/03-gpio-io.v, sim/03-gpio-io-pc.cpp; `while (true)` replaced by 6 passes, with the input pins given each pass).
The size of the `.uf2` is the value rebuilt with the Docker images of the text (Verilator 5.048, Pico SDK 2.2.0).

| Item | Result | Verdict |
| --- | --- | --- |
| lint (`-Wall`) | 0 warnings | Agrees |
| 6 passes run on a PC | the same as the 6 lines of `text` in the text | Agrees |
| Pin numbers (GP14, GP15, GP16, GP17 = pins 19, 20, 21, 22) | the same as the standard Pico pinout | Agrees |
| Size of the `.uf2` | 92 672 bytes | Agrees |
| LED current | (3.3 − 2.0) ÷ 330 = 3.9 mA (calculated) | Agrees as a calculated value |

### Verification with the emulator (picoemu)

`io_reg_pico.uf2` was loaded into the same picoemu as [5-2](02-counter-led.md#verification-with-the-emulator-picoemu), and the inputs were given with `-script` (in ms steps).
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 5-3`. Real time is out of scope (as in 5-2).

| Item | picoemu result | Verdict |
| --- | --- | --- |
| SW1 ON (GP17 L) lights D1 | GP17 set L at 5 ms makes GP14 H, and set back H at 15 ms makes it L | Agrees |
| SW2 ON (GP16 L) lights D2 | GP16 set L at 10 ms makes GP15 H, and set back H at 20 ms makes it L | Agrees |
| Both ON light both, both OFF turn both off | from 10 to 15 ms GP14 and GP15 are both H; while nothing is given and afterwards, both are L | Agrees |
| Delay from input to output | only the value of the cycle model comes out | Out of scope (real time) |

What could not be checked:

- The delay from input to output. It is a column for measuring hardware with the AD3, and a PC value means nothing, so it was not taken
- The internal pull-down fault (RP2350-E9) is quoted from the datasheet and was not checked here

## Sources

Original work. The way of reading the DIP switch with the internal pull-up and inverting it follows
`verilator-TD4/main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4).
The internal pull-down fault is from Appendix D.5.1 RP2350-E9 of Raspberry Pi's
[RP2350 Datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf)
(it appears on the A2 revision; Appendix C says it was fixed in the A3 revision. For an external pull-down, it says 8.2 kΩ or less).
The Pico 2 pin numbers are from [Pico-2-Pinout.pdf](https://datasheets.raspberrypi.com/pico/Pico-2-Pinout.pdf). Patterns and Logic of the AD3 are in 0-4 and
Chapter 7 of the Analog Discovery book.
