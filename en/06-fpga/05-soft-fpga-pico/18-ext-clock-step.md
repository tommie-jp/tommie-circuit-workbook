---
book: fpga
chapter: 5
id: 5-18
title: Stepping with a clock from outside
tier: 200
source: 自作
board: BB
device: PICO
ja: e2adea2f6a9269fd5f46ce35a0ea354f8cd0d04f
---

# 5-18 Stepping with a clock from outside

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built up to the `.uf2`, and the number of edges and the LED values were checked on a PC and in the emulator (picoemu), but it has not been written to hardware.
> The delay from edge to computation, the BUSY width and the frequency where edges start to be missed are **not measured** (fill in the empty cells after measuring).

In 5-7 and 5-11, a timer inside the Pico 2 set the Soft-FPGA clock. On a real FPGA, the clock **comes from outside** (the board's oscillator, another circuit, a push button).
In this exercise `eval()` is called once for each edge of a square wave coming from outside the Pico 2. Stop the outside clock and the circuit stops too; press a button once and it advances one step.

| Decision | Content |
| --- | --- |
| Outside clock (EXT) | into GP22. From DIO6 of the AD3: 1 kHz from Patterns, or one at a time with a StaticIO button |
| How it runs | interrupts on the rising and falling edges of GP22. At each edge, the pin value at that moment becomes `clk` and `eval()` is called once |
| Circuit | the 8-bit counter of 2-4 (`counter.v`, `-GW=8`). `count[3:0]` goes to the LEDs and GP18–GP21 |
| CLK pin (GP16) | a copy of the clock the circuit received. Put beside EXT to see missed edges |
| BUSY pin (GP17, AUX) | H only while `eval()` is computing |

As in 5-9, the condition is that **one computation is shorter than half a period of EXT**. If it is longer, two edges pile up before the interrupt comes.

## When edges are missed

The RP2350 GPIO remembers rising and falling edges as separate flags in a register. The interrupt handling of the Pico SDK reads and clears the flags, then calls the callback. If two edges (a rise and a fall) come during a computation, both flags are set at the next interrupt, and the pin value is back where it was.
This program decides by **the pin value**. If the value is the same as the circuit's clock, it does nothing. So a miss drops **a whole clock, not half a clock**, and the counter counts one less.
On Logic this shows as a difference between the numbers of rising edges of EXT and CLK.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/18-ext-clock-step.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 5-5 plus an outside clock from AD3 DIO6 to GP22
parts:
  U1: pico2 8,8 mirror
  R1: resistor 13,2 15,2 330
  D1: led 15,2 17,2
  R2: resistor 13,3.2 15,3.2 330
  D2: led 15,3.2 17,3.2
  R3: resistor 13,4.4 15,4.4 330
  D3: led 15,4.4 17,4.4
  R4: resistor 13,5.6 15,5.6 330
  D4: led 15,5.6 17,5.6
  G1: ground 17.6,6.4
  G3: ground 10.2,7.6
  SW1: dip-switch4 13,10
  G2: ground 15.4,11.2
  AD:
    type: device
    at: 2,10.4
    label: AD3
    pins: [DIO6, DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
    turn: mirror
wires:
  - U1.GP2 -| 10,2
  - 10,2 -- 13,2
  - U1.GP3 -| 10.5,3.2
  - 10.5,3.2 -- 13,3.2
  - U1.GP4 -| 11,4.4
  - 11,4.4 -- 13,4.4
  - U1.GP5 -| 11.5,5.6
  - 11.5,5.6 -- 13,5.6
  - 17,2 -- 17.6,2 -- 17.6,3.2
  - 17,3.2 -- 17.6,3.2 -- 17.6,4.4
  - 17,4.4 -- 17.6,4.4 -- 17.6,5.6
  - 17,5.6 -- 17.6,5.6 -- 17.6,6.4
  - U1.GND8 -| 10.2,7.6
  - U1.GP10 -| 9.8,9.4
  - 9.8,9.4 |- SW1.A1
  - U1.GP11 -| 10,9.8
  - 10,9.8 |- SW1.A2
  - U1.GP12 -| 10.2,10.2
  - 10.2,10.2 |- SW1.A3
  - U1.GP13 -| 10.4,10.6
  - 10.4,10.6 |- SW1.A4
  - SW1.B1 -| 15.4,9.4
  - SW1.B2 -| 15.4,9.8
  - SW1.B3 -| 15.4,10.2
  - SW1.B4 -| 15.4,10.6
  - 15.4,9.4 -- 15.4,9.8 -- 15.4,10.2 -- 15.4,10.6 -- 15.4,11.2
  - AD.DIO5 -- U1.GP21
  - AD.DIO4 -- U1.GP20
  - AD.DIO3 -- U1.GP19
  - AD.DIO2 -- U1.GP18
  - AD.GND -- U1.GND23
  - AD.DIO1 -- U1.GP17
  - AD.DIO0 -- U1.GP16
  - AD.DIO6 |- U1.GP22
notes:
  - text 9,12.6: GP10-GP13 pull-up (L when ON), GP22 pull-down
style:
  pitch: 1.2
```

</details>

- Only one wire, DIO6 → GP22, is added to Fig. 1 of 5-5. GP22 is pin 29 of the Pico 2
- GP22 uses the internal pull-down, so it is held L even with the AD3 removed. The AD3's DIO are 3.3 V and match the Pico 2 GPIO (0-4)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/18-ext-clock-step.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Breadboard of 5-5 plus one purple wire, DIO6 to GP22
board: full
parts:
  U1: pico2 @ g15
  R4: resistor g3 c3 330
  D4: led b3(A) b4(K) red i=4mA vf=2.0V
  R3: resistor g6 c6 330
  D3: led b6(A) b7(K) red i=4mA vf=2.0V
  R2: resistor g9 c9 330
  D2: led b9(A) b10(K) red i=4mA vf=2.0V
  R1: resistor g12 c12 330
  D1: led b12(A) b13(K) red i=4mA vf=2.0V
  SW1: dip-switch4 @ e37 r180
  AD:
    type: device
    at: top
    label: AD3 Logic
    pins: [DIO6, DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
wires:
  - j22 -- -b22 black
  - -t1 -- -b1 black
  - a4 -- -t4 black
  - a7 -- -t7 black
  - a10 -- -t10 black
  - a13 -- -t13 black
  - h18 -- h12 yellow
  - i19 -- i9 yellow
  - j20 -- j6 yellow
  - j21 -- j3 yellow [v15]
  - a37 -- -t37 black
  - a38 -- -t38 black
  - a39 -- -t39 black
  - a40 -- -t40 black
  - h31 -- h37 blue
  - i30 -- i38 blue
  - j29 -- j39 blue
  - j28 -- j40 blue [v15]
  - AD.DIO5 -- a28 green
  - AD.DIO4 -- a29 green
  - AD.DIO3 -- a30 green
  - AD.DIO2 -- a31 green
  - AD.GND -- -t32 black
  - AD.DIO1 -- a33 orange
  - AD.DIO0 -- a34 white
  - AD.DIO6 -- a26 purple

```

</details>

- What is added is one purple wire from DIO6 of the AD3 to a26 (GP22). The rest is the same as Fig. 2 of 5-5
- In this exercise DIO6 is the side the AD3 **drives** (Patterns or StaticIO). DIO0–DIO5 are the reading side

## Parts

The same as 5-5 (Pico 2, four 330 Ω resistors, four red LEDs, a 4-way DIP switch, a full-size breadboard, AD3) plus one jumper wire.
The supply is 3.3 V (the Pico 2 GPIO; why 5 V is not applied is in 0-3). The DIP switch is not used in this exercise.

## Pico 2 program

The working folder and `board.h` stay as in 5-5, and `counter.v` is the one from 2-4. For building, see ["Build it" in 5-1](01-verilator-on-pico.md#build-it).

`step518.cpp`:

```cpp
// 5-18 Step with a clock from outside — eval once for each edge of GP22
#include "board.h"
#include "Vcounter8.h"

constexpr uint PIN_EXT = 22;        // GP22: the clock coming from DIO6 of the AD3

static Vcounter8 top;
static unsigned g_clk = 0;          // the clock value passed to the circuit

static void on_edge(uint gpio, uint32_t) {
    if (gpio != PIN_EXT) return;
    const unsigned lv = gpio_get(PIN_EXT);   // decide by the current pin value
    if (lv == g_clk) return;                 // two edges in a row were missed and the value came back
    g_clk = lv;
    gpio_put(PIN_CLK, g_clk);                // copy of the clock the circuit received
    gpio_put(PIN_AUX, 1);                    // BUSY: H only while computing
    top.clk = g_clk;
    top.eval();
    if (g_clk) put_leds(top.count);          // count[3:0] to the LEDs
    gpio_put(PIN_AUX, 0);
}

int main() {
    board_init();
    gpio_init(PIN_EXT);
    gpio_set_dir(PIN_EXT, GPIO_IN);
    gpio_pull_down(PIN_EXT);        // falls to L even with the AD3 removed

    top.rst = 1;                    // reset for only 1 clock and stop at clk = 0
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
    top.rst = 0;
    put_leds(top.count);

    gpio_set_irq_enabled_with_callback(PIN_EXT, GPIO_IRQ_EDGE_RISE | GPIO_IRQ_EDGE_FALL,
                                       true, &on_edge);
    while (true) tight_loop_contents();     // all work is inside the interrupt
}
```

- `gpio_set_irq_enabled_with_callback` calls `on_edge` on both edges of GP22. The main loop does nothing
- What goes into `clk` is **the current pin value**, not "which edge came". The reason is in "When edges are missed" above
- `count` advances by 1 on a rising edge. The reset ends at `clk = 0`, so at the first rising edge of EXT `count` becomes 1

Add the following line at the end of `CMakeLists.txt` (`verilate.sh` keeps the `counter8` line of 5-5).

```cmake
add_soft_fpga(step518 step518.cpp counter8)
```

Built with the steps of 5-1, this gave `build/step518.uf2` (96 768 bytes). `arm-none-eabi-size` gives text 52 112 and bss 2 472 bytes. **It has not been run on hardware.**

## Instrument settings

DIO6 of the AD3 is the driving side, and the others are read with Logic. Patterns and StaticIO do not use the same DIO6 at the same time (open only one of them).

| Instrument | Setting |
| --- | --- |
| Patterns (run continuously) | DIO6 as Clock, 1 kHz, duty cycle 50 %. Fig. 3 is this |
| StaticIO (one step at a time) | DIO6 as Button (1 when pressed, 0 when released). Each press adds 1 to the binary number on the LEDs |
| Logic | Enable DIO6 (EXT), DIO0 (CLK), DIO1 (BUSY) and DIO2–DIO5 (MON0–MON3). Make MON3..MON0 a bus (hex). Sampling 1 MHz, 1 ms/div |
| Trigger | Rising edge of DIO6 |
| Cursors | In the middle of two consecutive H levels of EXT (250 µs and 1.25 ms). ΔX (delta) is one period of EXT |

To look for missed edges, raise the Patterns frequency from 1 kHz and compare the numbers of rising edges of EXT and CLK in the Logic window. The frequency where a difference starts to appear is the upper limit of this way of running.

## Expected Logic screen

Fig. 3 is the sequence of values checked on a PC and in the emulator (up by 1 at each rising edge of EXT). **The delay of CLK and MON from EXT is not measured, so it is not drawn** (they are drawn at the same time).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/18-ext-clock-step.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 count[3:0] steps at each EXT rise, 1 kHz
device: ad3
time: 1ms/div
start: -500us
sample: 1MHz
signals:
  EXT: dio6 clock 1kHz
  CLK: dio0 clock 1kHz
  MON0: dio2 edges -500us=0 0s=1 1ms=0 2ms=1 3ms=0 4ms=1 5ms=0 6ms=1 7ms=0 8ms=1 9ms=0
  MON1: dio3 edges -500us=0 1ms=1 3ms=0 5ms=1 7ms=0 9ms=1
  MON2: dio4 edges -500us=0 3ms=1 7ms=0
  MON3: dio5 edges -500us=0 7ms=1
buses:
  COUNT: MON3..MON0 hex
cursors: [250us, 1.25ms]
trigger: EXT rising at 0s
```

</details>

- At the rising edge at t = 0, `count` goes from 0 to 1. There are 10 rising edges up to 9 ms, and COUNT is 0xA
- Stop EXT and COUNT stops too. What sets the clock is the AD3, not the Pico 2

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Period of EXT (ΔX in Fig. 3) | 1.000 ms (the Patterns setting) | an outside signal sets the circuit's clock |
| Sequence of COUNT | up by 1 at each rising edge of EXT, back to 0 after 16 (PC and picoemu values) | one step per edge |
| One press of the StaticIO button | COUNT goes up by 1 | it can be moved one step at a time |
| Delay from an EXT edge to a CLK edge | (measure and write) µs | the time until the interrupt is entered |
| Width of the BUSY H level | (measure and write) µs | the time for one `eval()`. Should be close to the BUSY of 5-7 (expected) |
| Frequency where the rising-edge counts of EXT and CLK stop agreeing | (measure and write) kHz | the upper limit of this way of running. Compare with the limit of 5-9 |

Running from an outside clock involves neither the Pico 2's timer nor its crystal. The accuracy is set by the AD3's oscillator, the same form as feeding an oscillator clock to an FPGA board (Chapter 8).

## Verification by simulation (including items out of scope)

`counter.v` (2-4) was turned into C++ with the local Verilator 5.042, and the `board.h` and `step518.cpp` of the text were run on a PC with stand-in GPIO (sim/pcstub/) (sim/18-ext-clock-step-pc.cpp).
The PC version `step518_pc.cpp` was made with the same `sed` as 5-5 (`int main()` → `void target_main()`, `while (true)` → `while (g_run())`), and the GP22 interrupt was called from the stand-in.
The `.uf2` and `arm-none-eabi-size` are from a build with the Docker images of the text (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 and `arm-none-eabi-gcc` 13.2.1 in `wb-pico-sdk`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`counter.v -GW=8`, `-Wall`) | no warnings | no warnings | Agrees |
| 20 steps, one edge at a time | at each rising edge `count[3:0]` = steps mod 16, and the LEDs the same | 0 mismatches | Agrees |
| A rise and a fall pile up in one interrupt | a whole clock is dropped | `count` stays at 4. The next 3 steps give 5, 6, 7 | Agrees |
| Copy on CLK | the number given minus the one dropped pair, out of 24 pairs | 23 rising, 23 falling | Agrees |
| Size of the `.uf2` | 96 768 bytes, text 52 112, bss 2 472 bytes | the same | Agrees |

### Verification with the emulator (picoemu)

`step518.uf2` was loaded into picoemu (version and steps in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)), and `-script` set GP22 H and L every 1 ms for 20 rising edges.
The check is `python3 sim/18-ext-clock-step-emu.py ./picoemu step518.uf2`. picoemu did not pick up the change on the first line of the script, so a line that changes nothing was put at the top (a quirk of picoemu; the program of the text was not changed).

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| Copy on CLK (GP16) | the same number of edges as EXT | 20 rising, 20 falling | Agrees |
| GP18–GP21 and the LEDs (GP2–GP5, `rev4`) at each rising edge | steps mod 16 | 0 mismatches over all 20 steps | Agrees |
| Delay, BUSY width, upper-limit frequency | measure and write | only model values come out | Out of scope (real time) |

What could not be checked:

- The delay, the BUSY width and the frequency where edges start to be missed (hardware). The cells in "Values to check" stay empty
- How the StaticIO button of the AD3 is pressed (hardware)

## Sources

Original work. The GPIO edge interrupt is `hardware_gpio` of Raspberry Pi's Pico SDK (`gpio_set_irq_enabled_with_callback`), and how the edge flags are remembered is in the GPIO chapter of the RP2350 datasheet. `counter.v` is from 2-4, and the pin assignment from 5-5.

See also: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk), [RP2350 Datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf)
