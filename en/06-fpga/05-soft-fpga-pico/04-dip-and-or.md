---
book: fpga
chapter: 5
id: 5-4
title: Checking AND and OR with a DIP switch and LEDs
tier: 50
source: 自作
board: BB
device: PICO
ja: b942e737024ad0255e88cd145b91ea613a6ca91f
---

# 5-4 Checking AND and OR with a DIP switch and LEDs

> [!WARNING]
> **This exercise has not been built on hardware.** We did the Verilog lint, the `.uf2` build, and ran the same main loop on a PC to check the truth table.
> It has not been written to a Pico 2 and the LEDs have not been watched.

In 1-1, the AND, OR and NOT written with `assign` (`gates.v`) were checked only with Verilator on a PC.
In this exercise the same `gates.v` runs on the Pico 2, the inputs are switched with a DIP switch, and the outputs are watched on LEDs.
The breadboard uses the same wiring as 5-3 as it is; only the `.uf2` that is written changes.

The difference from 5-3 is that the circuit has no clock. It is a combinational circuit, so the main loop is "read → `eval()` once → write".
The `tick()` that raises and lowers `clk` is not needed.

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/04-dip-and-or-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Logic diagram of AND, OR, NOT (Fig. 1 of 1-1)
parts:
  a: port 1,2
  b: port 1,8
  G1: not 8,2
  G2: and 8,5
  G3: or 8,8
  y_not: port 13,2
  y_and: port 13,5
  y_or: port 13,8
wires:
  - 1,2 -- 3,2
  - 3,2 -- 3,7
  - 3,2 |- G1.in
  - 3,5 |- G2.a
  - 3,7 |- G3.a
  - 1,8 -- 5,8
  - 5,8 -- 5,6
  - 5,6 |- G2.b
  - 5,8 |- G3.b
  - G1.out -- 13,2
  - G2.out -- 13,5
  - G3.out -- 13,8
style:
  grid: off
  pitch: 1.2
```

</details>

The ports map to the Pico 2 pins as follows. The pins are the same as Table 1 of 5-3.

| Verilog port | GPIO (pin number) | Part | When 1 |
| --- | --- | --- | --- |
| `a` | GP17 (pin 22) | SW1 (switch 1 of the DIP switch) | the switch is ON (the pin is L) |
| `b` | GP16 (pin 21) | SW2 (switch 2 of the DIP switch) | the switch is ON (the pin is L) |
| `y_and` | GP14 (pin 19) | R1, D1 | D1 lights |
| `y_or` | GP15 (pin 20) | R2, D2 | D2 lights |
| `y_not` | GP25 | the LED on the Pico 2 board | the board LED lights |

- As in 5-3, one side of the DIP switch goes to GND, and the switch is read with the Pico 2's internal pull-up and inverted. This is the same form as `main.cpp` of Soft-FPGA-TD4;
  no external pull-down resistors are used
- The first plan said "10 kΩ pull-down", but this was not done. Erratum RP2350-E9 in the RP2350 datasheet says that
  on the A2 revision of the chip the internal pull-down may not work, and an external one should be 8.2 kΩ or less. 10 kΩ does not meet this.
  The internal pull-up is not affected by this fault and needs no parts
- `y_not` goes to the LED on the Pico 2 board (GP25). No breadboard wiring is added. GP25 is not brought out to a pin on the board edge, so the AD3 does not measure it

## Verilog

`gates.v` of 1-1 is used as it is.

```verilog
// gates.v
module gates (
    input  wire a,
    input  wire b,
    output wire y_and,
    output wire y_or,
    output wire y_not
);
    assign y_and = a & b;
    assign y_or  = a | b;
    assign y_not = ~a;
endmodule
```

The C++ is made with `verilate.sh` of 5-1, with the last line changed to the following. The `-Wall` lint passed with no warnings (Verilator 5.048).

```bash
# bash on WSL2
verilator --cc --no-timing --no-trace -Wall --prefix Vgates --Mdir v_gates gates.v
```

## Pico 2 program

The build steps are the same as 5-1 ([the "Files" and "Build it" of 5-1](01-verilator-on-pico.md#files)).
What changes per exercise is the last line of `verilate.sh` (above), the last line of `CMakeLists.txt` and `main.cpp`.
The last line of `CMakeLists.txt` becomes the following.

```cmake
add_soft_fpga(gates_pico main.cpp gates)
```

`main.cpp`:

```cpp
// Run gates.v of 1-1 on the Pico 2. a and b are the DIP switch, the outputs are LEDs
#include "pico/stdlib.h"
#include "Vgates.h"

#define PIN_A    17   // SW1 (L when ON)
#define PIN_B    16   // SW2 (L when ON)
#define PIN_AND  14   // D1
#define PIN_OR   15   // D2
#define PIN_NOT  25   // the LED on the Pico 2 board

int main() {
    const uint in_pins[]  = {PIN_A, PIN_B};
    const uint out_pins[] = {PIN_AND, PIN_OR, PIN_NOT};
    for (uint p : in_pins) {
        gpio_init(p);
        gpio_set_dir(p, GPIO_IN);
        gpio_pull_up(p);               // internal pull-up. The switch pulls to GND
    }
    for (uint p : out_pins) {
        gpio_init(p);
        gpio_set_dir(p, GPIO_OUT);
    }

    VerilatedContext ctx;
    Vgates top{&ctx};

    while (true) {
        top.a = !gpio_get(PIN_A);      // 1. read (invert ON = L to 1)
        top.b = !gpio_get(PIN_B);
        top.eval();                    // 2. eval (no clock)
        gpio_put(PIN_AND, top.y_and);  // 3. write
        gpio_put(PIN_OR,  top.y_or);
        gpio_put(PIN_NOT, top.y_not);
    }
}
```

Built from an empty folder with the steps of 5-1, this gave `build/gates_pico.uf2` (93 184 bytes). **It has not been run on hardware.**

### Running the main loop on a PC

As in 5-2 and 5-3, the GPIO functions were replaced by PC stand-ins, `main.cpp` was run, and the output pins were printed for the four combinations of a and b.

```text
GP17=1 GP16=1 (a=0 b=0) -> GP14(AND)=0 GP15(OR)=0 GP25(NOT)=1
GP17=1 GP16=0 (a=0 b=1) -> GP14(AND)=0 GP15(OR)=1 GP25(NOT)=1
GP17=0 GP16=1 (a=1 b=0) -> GP14(AND)=0 GP15(OR)=1 GP25(NOT)=0
GP17=0 GP16=0 (a=1 b=1) -> GP14(AND)=1 GP15(OR)=1 GP25(NOT)=0
```

This is the same as the truth table of 1-1.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/04-dip-and-or-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Two DIP switches and two LEDs on the Pico 2 (as 5-3)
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

- The same circuit as Fig. 2 of 5-3. D1 shows AND and D2 shows OR
- The LED current is (3.3 − 2.0) / 330 ≈ 3.9 mA per LED (calculated value, with V<sub>F</sub> of the red LED taken as 2.0 V). 330 Ω is an E24 value

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/04-dip-and-or.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Same wiring as 5-3. SW1 a, SW2 b, D1 AND, D2 OR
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

- The wiring is the same as Fig. 3 of 5-3. For the wire routes and holes, see the description in 5-3
- Switch 1 of the DIP switch SW1 (between e40 and f40) is a, switch 2 (between e41 and f41) is b
- Patterns of the AD3 feeds signals into the a and b pins, and Logic reads the AND and OR pins

## Instrument settings

First, without connecting the AD3, flip the DIP switch by hand through the four combinations and watch the LEDs. Then let Patterns of the AD3 switch a and b automatically
and fit the four combinations on one screen.

| Instrument | Setting |
| --- | --- |
| Patterns | DIO0 (the a pin, GP17) as Clock 50 Hz, DIO1 (the b pin, GP16) as Clock 100 Hz. The AD3's DIO are 3.3 V signals (0-3) |
| Logic | Enable DIO0–DIO3. Sampling 100 kS/s, 4 ms/div |
| Logic trigger | Falling edge of DIO0 (where a goes from 0 to 1) |

**While Patterns is used, keep switches 1 and 2 of the DIP switch OFF.** If they are ON, a pin that the AD3 drives H
is connected to GND through the switch (as in 5-3).

The pin voltages are the inverse of the values of a and b (L is 1). As the two Patterns signals go H, H → H, L → L, H → L, L,
a and b go 00 → 01 → 10 → 11. One combination every 5 ms, and the four combinations take 20 ms for one round.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/04-dip-and-or.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 AND is H only at 11, OR except at 00
device: ad3
time: 4ms/div
sample: 100kHz
signals:
  GP17: dio0 pattern 11001100 bit 5ms
  GP16: dio1 pattern 10101010 bit 5ms
  GP14: dio2 pattern 00010001 bit 5ms
  GP15: dio3 pattern 01110111 bit 5ms
cursors: [7.5ms, 17.5ms]
trigger: GP17 falling at 10ms
```

</details>

- GP17 and GP16 are input pins (L is 1), GP14 and GP15 are output pins (H is 1)
- The delay from input to output is drawn as 0 (as in 5-3; how to measure the delay is in the table of 5-3)
- The phase of the two Patterns signals (which one starts first) may differ between the figure and the hardware. Even then, the set of four signals at the cursors is the same as in the table below
- Cursor X1 (7.5 ms) is in the middle of a = 0, b = 1, and X2 (17.5 ms) in the middle of a = 1, b = 1

## Values to check

Results of running on a PC, and readings of the expected screen. Not measured on hardware.

| a (SW1) | b (SW2) | GP17 | GP16 | D1 (AND, GP14) | D2 (OR, GP15) | Board LED (NOT, GP25) |
| --- | --- | --- | --- | --- | --- | --- |
| OFF (0) | OFF (0) | H | H | off | off | lit |
| OFF (0) | ON (1) | H | L | off | lit | lit |
| ON (1) | OFF (0) | L | H | off | lit | off |
| ON (1) | ON (1) | L | L | lit | lit | off |

| Measure | Expected value | What it shows |
| --- | --- | --- |
| DIP switch by hand through the four combinations | the LEDs light as in the table above (result of running on a PC) | `gates.v` works on the Pico 2 the same as in 1-1 |
| Logic cursor X1 (7.5 ms) | GP17 = 1, GP16 = 0, GP14 = 0, GP15 = 1 (Fig. 4) | with a = 0, b = 1, AND is 0 and OR is 1 |
| Logic cursor X2 (17.5 ms) | GP17 = 0, GP16 = 0, GP14 = 1, GP15 = 1 (Fig. 4) | with a = 1, b = 1, both AND and OR are 1 |
| Logic ΔX (delta) | 10.00 ms (Fig. 4) | the cursors are two combinations apart |

Even for a combinational circuit, on the Pico 2 the output does not change until the main loop reads, computes and writes.
Compared with gates on an FPGA, where the output changes within nanoseconds of a change at the input, this is where the Soft-FPGA differs.
How much it differs is found by measuring the delay with the procedure in the table of 5-3.

## Verification by simulation (including items out of scope)

The checks run on a PC used the local Verilator 5.042. The size of the `.uf2` was rebuilt with the Docker of the text. `gates.v` was linted, and the `main.cpp` of the text was run on a PC with stand-in GPIO, given the four input combinations
(sim/04-dip-and-or.v, sim/04-dip-and-or-pc.cpp).
The `.uf2` and `arm-none-eabi-size` values were rebuilt from the `.cpp` and `.v` of the text with the Docker images of the text (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 and `arm-none-eabi-gcc` 13.2.1 in `wb-pico-sdk`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | no warnings | 0 warnings | Agrees |
| Four combinations run on a PC | as in `text` of the text (AND, OR, NOT for a, b = 00, 01, 10, 11) | all 4 lines the same | Agrees |
| The table of "Values to check" | as in the truth table | the LEDs for the four combinations are the same as the result above | Agrees |
| a and b read from the phase of the two Patterns signals | a = 0, b = 1 at X1 (7.5 ms), a = 1, b = 1 at X2 (17.5 ms) | dividing the 50 Hz and 100 Hz square waves into four combinations, 7.5 ms is GP17 = H, GP16 = L and 17.5 ms is L, L (calculated) | Agrees |
| Size of the `.uf2` | 93 184 bytes | 93 184 bytes | Agrees |

### Verification with the emulator (picoemu)

`gates_pico.uf2` was loaded into picoemu (`danish9661/pico-emulator` at `b83786f` with sim/picoemu-m33.patch applied; steps in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)) and run on the Cortex-M33. The inputs were given with `-script` (in ms steps).
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 5-4`. picoemu is a functional model, so real-time quantities such as period, jitter and frequency were left out of scope.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| D1 (AND, GP14) for a, b = 00, 01, 10, 11 | 0, 0, 0, 1 | 0, 0, 0, 1 | Agrees |
| D2 (OR, GP15) for the same four | 0, 1, 1, 1 | 0, 1, 1, 1 | Agrees |
| Board LED (NOT a, GP25) for the same four | lit, lit, off, off | 1, 1, 0, 0 | Agrees |
| Phase of the two Patterns signals | a = 0, b = 1 at 7.5 ms, a = 1, b = 1 at 17.5 ms | picoemu has no Patterns, so a and b were given with `-script` (the phase itself is out of scope) | Out of scope |

What could not be checked:

- How the LEDs light after writing to the Pico 2, and the AD3 screen (hardware)

## Sources

Original work. `gates.v` and the logic diagram are from 1-1. The form of pulling the DIP switch to GND and reading it with the internal pull-up is
`verilator-TD4/main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4).
The internal pull-down fault and the value of 8.2 kΩ or less are from Appendix D.5.1 RP2350-E9 of Raspberry Pi's
[RP2350 Datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf).
That the Pico 2 board LED is GP25 is from `main.cpp` of Soft-FPGA-TD4 (`LED_PIN = 25`) and `src/boards/include/boards/pico2.h` of Pico SDK 2.2.0 (`PICO_DEFAULT_LED_PIN 25`).
