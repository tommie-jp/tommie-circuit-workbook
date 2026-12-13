---
book: fpga
chapter: 5
id: 5-22
title: Imitating gates with a netlist table — a method without Verilog
tier: 200
source: 自作
board: —
device: PICO
ja: a5c1356b385b2d3b03656ae37c9d4fe40987063e
---

# 5-22 Imitating gates with a netlist table — a method without Verilog

> [!WARNING]
> **This exercise has not been run on hardware.** The C version was built up to a `.uf2` for the Pico 2, and the text it prints was checked in the emulator (picoemu) and on a PC. The MicroPython version was checked with stubs on a PC.
> How many µs one time step of computation takes on the Pico 2 is not measured.

This exercise has no wiring diagram and no Analog Discovery 3. Nothing is connected to the pins; the result is read as text over USB serial, so nothing is built.

The other exercises of Chapter 5 turned Verilog into C++ with Verilator and ran it. Verilator's C++ **finishes computing the whole circuit in one clock**. There are no gate delays, and intermediate values cannot be seen.
This exercise tries another method. The circuit is held as a **netlist table** (which nets are the inputs of each gate and which net is its output), each gate changes its output **one time step later**, and the changes of the nets (events) are followed one time step at a time.
This method can be built straight from a schematic without Verilog, and it also shows **glitches caused by gate delays (hazards)**. The same idea as the author's [Software-Defined-FPGA](https://github.com/tommie-jp/Software-Defined-FPGA) (a prototype that walks a netlist table in C) is rewritten small for the full adder of 1-6.

## Logic diagram

Fig. 1 is the same full adder as Fig. 2 of 1-6. The net names are matched to the table of this exercise.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/22-gate-netlist.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Five table rows, output nets X1, S, G1, G2, COUT
parts:
  A: port 1,3
  B: port 1,11
  CIN: port 1,17
  X1: xor 8,3
  A1: and 8,7
  X2: xor 20,3
  A2: and 20,11
  O1: or 28,7
  S: port 34,3
  COUT: port 34,7
wires:
  - 1,3 -- 3,3
  - 3,3 -- 3,7
  - 3,3 |- X1.a
  - 3,7 |- A1.a
  - 1,11 -- 5,11
  - 5,11 -- 5,3
  - 5,3 |- X1.b
  - 5,11 |- A1.b
  - X1.out -- 14,3
  - 14,3 |- X2.a
  - 14,3 -- 14,11
  - 14,11 |- A2.a
  - 1,17 -- 17,17
  - 17,17 -- 17,3
  - 17,3 |- X2.b
  - 17,11 |- A2.b
  - A1.out -- 25,7
  - 25,7 |- O1.a
  - A2.out -- 25,11
  - 25,11 |- O1.b
  - X2.out -- 34,3
  - O1.out -- 34,7
notes:
  - text 12,2.2: X1
  - text 24,10.2: G2
  - text 12,6.2: G1
style:
  grid: off
  pitch: 1.2
```

</details>

## Netlist table

| Row | Kind | Input 1 | Input 2 | Output |
| --- | --- | --- | --- | --- |
| X1 | XOR | A | B | X1 |
| X2 | XOR | X1 | CIN | S |
| A1 | AND | A | B | G1 |
| A2 | AND | X1 | CIN | G2 |
| O1 | OR | G1 | G2 | COUT |

There are 8 nets (A, B, CIN, X1, S, G1, G2, COUT). Change the table and it becomes another circuit; the program does not need to change.

## How it advances

At each time step t, repeat the following two steps, and stop when not a single net changes.

1. Apply the scheduled values to the nets. Mark the nets whose value actually changed
2. Compute only the gates that have a marked net as an input, and schedule their output values for **the next time step**

Because only what follows a change is computed, this is called event-driven simulation. It behaves the same as gates with a Verilog `#1` delay (`xor #1` and so on) (checked below).
If a schedule is rewritten within one time step, the later value wins, so glitches shorter than one time step do not appear.

## Pico 2 program

C (Pico SDK) comes first, MicroPython second. Verilator is not used, so it can be written in MicroPython too.

`gates.c`:

```c
// 5-22 Imitate gates with a netlist table — compute a full adder with a table where each gate delays by 1 time step
#include <stdio.h>
#include "pico/stdlib.h"

#define PIN_LED 25                                  // board LED. Inverted each time the table is printed

enum { A, B, CIN, X1, S, G1, G2, COUT, NNET };      // net numbers
static const char *NAME[NNET] = {"A", "B", "CIN", "X1", "S", "G1", "G2", "COUT"};

typedef struct { char op; uint8_t a, b, y; } gate_t; // one row of the netlist table: kind, 2 inputs, output
static const gate_t NET[] = {
    {'^', A,  B,   X1},     // X1   = A xor B
    {'^', X1, CIN, S},      // S    = X1 xor CIN
    {'&', A,  B,   G1},     // G1   = A and B
    {'&', X1, CIN, G2},     // G2   = X1 and CIN
    {'|', G1, G2,  COUT},   // COUT = G1 or G2
};
#define NGATE (int)(sizeof NET / sizeof NET[0])

static uint8_t val[NNET];   // current values
static int8_t next[NNET];   // values that change at the next time step (-1 = nothing scheduled)

static uint8_t gate_out(const gate_t *g) {
    const uint8_t a = val[g->a], b = val[g->b];
    return g->op == '&' ? (a & b) : g->op == '|' ? (a | b) : (a ^ b);
}

// Set the inputs to a, b, c and advance 1 time step at a time until nothing changes. Return the time step of the last net change
static int settle(int a, int b, int c, bool log) {
    next[A] = (int8_t)a; next[B] = (int8_t)b; next[CIN] = (int8_t)c;
    int last = 0;
    for (int t = 0;; t++) {
        bool changed[NNET] = {false}, any = false;
        for (int n = 0; n < NNET; n++) {            // 1. apply the scheduled values
            if (next[n] >= 0 && next[n] != val[n]) {
                val[n] = (uint8_t)next[n];
                changed[n] = any = true;
                last = t;
                if (log) printf("  t=%d %s=%d\n", t, NAME[n], val[n]);
            }
            next[n] = -1;
        }
        if (!any) return last;
        for (int i = 0; i < NGATE; i++)             // 2. compute only gates whose inputs changed, schedule for the next time step
            if (changed[NET[i].a] || changed[NET[i].b])
                next[NET[i].y] = (int8_t)gate_out(&NET[i]);
    }
}

int main(void) {
    stdio_init_all();
    gpio_init(PIN_LED);
    gpio_set_dir(PIN_LED, GPIO_OUT);
    bool led = false;
    while (true) {
        for (int n = 0; n < NNET; n++) { val[n] = 0; next[n] = -1; }   // start from all 0 (a settled state)
        printf("A B CIN | S COUT | t\n");
        for (int v = 0; v < 8; v++) {
            const int t = settle(v >> 2 & 1, v >> 1 & 1, v & 1, false);
            printf("%d %d %d   | %d %d    | %d\n", v >> 2 & 1, v >> 1 & 1, v & 1, val[S], val[COUT], t);
        }
        printf("111 -> 011:\n");                  // only A from 1 to 0
        settle(0, 1, 1, true);
        gpio_put(PIN_LED, led = !led);
        sleep_ms(5000);                             // print the same table again every 5 s
    }
}
```

- `NET[]` is the netlist table. `gate_out` computes one row of the table. `settle` runs steps 1 and 2 of "How it advances"
- The table is scanned from the start each time to find the gates whose inputs changed. For a large circuit, first build a table per net of "the gates that have this net as an input" (a fanout table)
- The 8 input combinations are applied in order from 000, and the time step at which no net changes any more is printed as `t`. Finally, all net changes are printed for changing only A to 0 from 111
- Text printed before the USB terminal is opened is thrown away, so the same table is printed again every 5 s

`CMakeLists.txt` (no Verilator needed. USB uses the Pico SDK with TinyUSB, as in 5-14):

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(gates C CXX ASM)
pico_sdk_init()
add_executable(gates gates.c)
target_link_libraries(gates pico_stdlib)
pico_enable_stdio_usb(gates 1)
pico_enable_stdio_uart(gates 0)
pico_add_extra_outputs(gates)
```

The build gave `build/gates.uf2` (61 440 bytes, text 34 480 bytes). There is no Verilator runtime, so it is about two thirds of the `.uf2` of 5-5. **It has not been run on hardware.**

MicroPython version (`gates.py`):

```python
# 5-22 Imitate gates with a netlist table (MicroPython version) — the same table and the same way of advancing as the C version
import time
from machine import Pin

A, B, CIN, X1, S, G1, G2, COUT = range(8)           # net numbers
NAME = ("A", "B", "CIN", "X1", "S", "G1", "G2", "COUT")
NET = (                                             # netlist table: kind, 2 inputs, output
    ("^", A, B, X1),        # X1   = A xor B
    ("^", X1, CIN, S),      # S    = X1 xor CIN
    ("&", A, B, G1),        # G1   = A and B
    ("&", X1, CIN, G2),     # G2   = X1 and CIN
    ("|", G1, G2, COUT),    # COUT = G1 or G2
)
val = [0] * 8               # current values
nxt = [-1] * 8              # values that change at the next time step (-1 = nothing scheduled)


def gate_out(op, a, b):
    x, y = val[a], val[b]
    return x & y if op == "&" else (x | y if op == "|" else x ^ y)


def settle(a, b, c, log=False):
    """Set the inputs to a, b, c and advance 1 time step at a time until nothing changes. Return the time step of the last net change"""
    nxt[A], nxt[B], nxt[CIN] = a, b, c
    last, t = 0, 0
    while True:
        changed = [False] * 8
        for n in range(8):                          # 1. apply the scheduled values
            if nxt[n] >= 0 and nxt[n] != val[n]:
                val[n] = nxt[n]
                changed[n] = True
                last = t
                if log:
                    print("  t=%d %s=%d" % (t, NAME[n], val[n]))
            nxt[n] = -1
        if not any(changed):
            return last
        for op, ia, ib, y in NET:                   # 2. compute only gates whose inputs changed, schedule for the next time step
            if changed[ia] or changed[ib]:
                nxt[y] = gate_out(op, ia, ib)
        t += 1


led = Pin(25, Pin.OUT)                              # board LED. Inverted each time the table is printed
while True:
    for n in range(8):                              # start from all 0 (a settled state)
        val[n], nxt[n] = 0, -1
    print("A B CIN | S COUT | t")
    for v in range(8):
        t = settle(v >> 2 & 1, v >> 1 & 1, v & 1)
        print("%d %d %d   | %d %d    | %d" % (v >> 2 & 1, v >> 1 & 1, v & 1, val[S], val[COUT], t))
    print("111 -> 011:")                            # only A from 1 to 0
    settle(0, 1, 1, log=True)
    led.value(not led.value())
    time.sleep_ms(5000)                             # print the same table again every 5 s
```

## Printed text

The terminal ("Reading with a terminal" in 5-14) shows the following every 5 s. The C version and the MicroPython version print the same text.

```text
A B CIN | S COUT | t
0 0 0   | 0 0    | 0
0 0 1   | 1 0    | 1
0 1 0   | 1 0    | 2
0 1 1   | 0 1    | 2
1 0 0   | 1 0    | 2
1 0 1   | 0 1    | 2
1 1 0   | 0 1    | 2
1 1 1   | 1 1    | 1
111 -> 011:
  t=0 A=0
  t=1 X1=1
  t=1 G1=0
  t=2 S=0
  t=2 G2=1
  t=2 COUT=0
  t=3 COUT=1
```

- S and COUT in the table are the same as the truth table of the full adder (1-6)
- `t` is the time step until the nets settle after changing from the inputs of the previous row. The gates are two levels deep (X1 → X2, A1 → O1), so 2 is common. For 001 and 111, X1 does not change and it settles at 1
- For 111 → 011, COUT is 1 both before and after, yet it drops to 0 for one time step at t=2

## Simulated waveforms

Fig. 2 turns the 111 → 011 text above into waveforms (one time step taken as 1 µs).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/22-gate-netlist.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 A from 1 to 0 drops COUT for one step
device: generic
time: 1us/div
start: -2us
signals:
  A: edges -2us=1 0s=0
  B: high
  CIN: high
  X1: edges -2us=0 1us=1
  G1: edges -2us=1 1us=0
  G2: edges -2us=0 2us=1
  S: edges -2us=1 2us=0
  COUT: edges -2us=1 2us=0 3us=1
cursors: [2.5us, 3.5us]
trigger: A falling at 0s
```

</details>

- When A falls, G1 becomes 0 one time step later, but G2 becomes 1 one more time step later because it goes through X1. During that one time step both inputs of the OR are 0 and COUT drops
- This glitch is called a **static hazard**. In Verilator's one-clock computation COUT stays 1 and it cannot be seen. In real gates the delays are in nanoseconds, and the width of the glitch is set by the difference of the gate delays

## Values to check

| What to look at | Expected value | What it shows |
| --- | --- | --- |
| The 8 rows of S and COUT | the same as the truth table of 1-6 (PC and picoemu values) | the circuit can be computed with a netlist table |
| Settling time step `t` | 0 for 000, 1 for 001 and 111, 2 for the others | the delay is as many steps as the number of levels |
| COUT for 111 → 011 | 0 at t=2, 1 at t=3 (one time step between the cursors of Fig. 2) | gate delays cause a glitch |
| Time for one time step of computation on the Pico 2 | (measure and write) µs | the speed difference from the Verilator method. Expected to be slower by the scanning of the table |

## Verification by simulation

The same full adder was written with Icarus Verilog gates (`xor #1`, `and #1`, `or #1`, a delay of one time step), and the same input sequence was applied every 10 time steps (sim/22-gate-netlist-tb.v; iverilog and vvp of Icarus Verilog 12.0, with the same output on 14.0).
It was compared with the output of the C table method by sim/22-gate-netlist-cmp.py.

| Item | C table method | Verilog `#1` gates | Verdict |
| --- | --- | --- | --- |
| S, COUT and settling time step of the 8 rows | the table above | all 8 rows the same | Agrees |
| Nets and time steps that change for 111 → 011 | t=0 A=0, t=1 X1=1 and G1=0, t=2 S=0, G2=1 and COUT=0, t=3 COUT=1 | the same 7 | Agrees |

## Verification with the program

| Layer | Tool | What was looked at | Result |
| --- | --- | --- | --- |
| A | `tests/pico/host/cases/05-22-gate-netlist.c` (SDK mock) | the table twice in 6 s, the text not one character different from "Printed text" above. GP25 (LED) inverts twice | Passed |
| A' | `tests/pico/upy/cases/05-22-gate-netlist.py` (`machine` stub) | the text of the MicroPython version is the same as the C version. The LED inverts twice | Passed |
| Build | the Docker image of the text (Pico SDK 2.2.0 in `wb-pico-sdk`, with TinyUSB) | `gates.uf2` is 61 440 bytes, text 34 480 bytes | Agrees |
| D | picoemu (version in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)), with a `.uf2` that drops the two USB lines and prints the text to UART0 | the printed text is the same as above and repeats | Agrees |

What could not be checked:

- The speed on real Pico 2 hardware (the time for one time step of computation). The picoemu time is a functional model, and real time is out of scope
- The text read in a USB terminal (hardware)

## Sources

Original work. The netlist table and the event-driven idea follow the author's [tommie-jp/Software-Defined-FPGA](https://github.com/tommie-jp/Software-Defined-FPGA) (commit `11ac8b3`; a prototype that holds a time wheel and a fanout table in C), rewritten to the size of this exercise.
The full adder is from 1-6. The Verilog gates with delay were run with Icarus Verilog.

See also: [Hazard (logic circuit) (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%83%8F%E3%82%B6%E3%83%BC%E3%83%89_(%E8%AB%96%E7%90%86%E5%9B%9E%E8%B7%AF)), [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)
