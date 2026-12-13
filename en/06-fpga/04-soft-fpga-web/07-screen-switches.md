---
book: fpga
chapter: 4
id: 4-7
title: Putting buttons and switches on the screen — feeding inputs from JS
tier: 100
source: 自作
board: —
device: WEB
ja: 0bcea68019aae9ba2cf2d2cd36d2011c49537963
---

# 4-7 Putting buttons and switches on the screen — feeding inputs from JS

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

In 5-4 you switched Verilog inputs with a DIP switch and watched the outputs on LEDs.
In soft-fpga in the browser, **buttons on the screen drive the Verilog input ports** instead.

First you read the path from the pedestrian button of 02-traffic-fsm (4-4) to the `btn` input.
Then you add an example to a copy of soft-fpga that shows AND, OR and the number of presses with 2 switches and 1 button on the screen.

## Path of the pedestrian button (02-traffic-fsm)

Between the press and a 1 arriving at `btn`, there are 3 layers to pass.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/07-screen-switches.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

participant "screen button\n(index.html)" as ui
participant "WebAssembly function\n(harness.cpp)" as wasm
participant "Verilog\n(traffic_fsm)" as rtl

ui -> wasm : click calls Module._press_btn()
note right of wasm : pending_btn = 1\n(only remembered)
ui -> wasm : next redraw while running calls Module._sim_run_n(n)
note right of wasm : calls step() n times
wasm -> rtl : on the first step()\ntop->btn = pending_btn (1)\npending_btn = 0
wasm -> rtl : clk 0 → 1 (eval)
note right of rtl : btn_req <= 1
wasm -> rtl : on the second and later step()\ntop->btn = 0
@enduml
```

</details>

- `index.html` only calls `Module._press_btn()` on the button's `click`. The only C++ functions JS can call are those listed in `EXPORTED_FUNCTIONS` at build time (`scripts/build-wasm-02.sh` has `"_press_btn"`)
- `press_btn()` in `harness.cpp` only sets `pending_btn` to 1 and does not touch the Verilog
- While running, the screen calls `Module._sim_run_n(n)` on every redraw, which runs `step()` n times inside C++. n is the value of the speed slider (1–300, 30 on opening)
- `step()` advances 1 clock. At its head it does `top->btn = pending_btn;` and immediately returns `pending_btn = 0;`, so `btn` is 1 only for the first clock after the press
- The Verilog side remembers the 1-clock pulse in `btn_req` (`if (btn) btn_req <= 1'b1;`)

A button is an event, "it was pressed", so it becomes a 1-clock pulse.
A switch is a state, "which way it is now", so JS keeps feeding the same value on every clock until it changes it. The next example puts the two side by side.

## The example to add (90-switches)

Make `examples/90-switches` in a copy of soft-fpga. 90 is a number that does not collide with the original examples.

### Verilog

`examples/90-switches/verilog/sw_gates.v`

```verilog
// Takes 2 switches and 1 button on the screen as inputs.
// sw is the switches (each press swaps 0 and 1, and the value stays); btn is the button (1 for just 1 clock).
module sw_gates (
    input        clk,
    input        rst,
    input  [1:0] sw,
    input        btn,
    output       y_and,
    output       y_or,
    output [3:0] o_presses
);
    reg [3:0] presses;     // number of button presses (returns to 0 at 16)

    assign y_and     = sw[1] & sw[0];
    assign y_or      = sw[1] | sw[0];
    assign o_presses = presses;

    always @(posedge clk) begin
        if (rst)
            presses <= 4'd0;
        else if (btn)
            presses <= presses + 4'd1;
    end
endmodule
```

- `y_and` and `y_or` are combinational logic (the same job as the AND and OR of `gates.v` in 5-4). When a switch changes, they change without waiting for a clock
- `presses` is a counter driven by the clock. It increments only on a clock where `btn` is 1

Lint (`verilator --lint-only -Wall sw_gates.v`) passes with no warnings (checked).

### C++ (the harness)

`examples/90-switches/cxx/harness.cpp`. It follows the `harness.cpp` of 02-traffic-fsm, without the ring buffer.

```cpp
#include "Vsw_gates.h"
#include "verilated.h"
#ifdef __EMSCRIPTEN__
#include <emscripten.h>
#else
#define EMSCRIPTEN_KEEPALIVE
#endif
#include <stdint.h>

static Vsw_gates* top;
static uint8_t  sw_state    = 0;  // switches: keep feeding the same value until JS changes it
static uint8_t  pending_btn = 0;  // button: feed 1 for the next clock only
static uint32_t cycles      = 0;

static void tick() {
    top->clk = 0; top->eval();
    top->clk = 1; top->eval();
}

extern "C" {

EMSCRIPTEN_KEEPALIVE void sim_init() {
    top = new Vsw_gates();
    top->sw = 0; top->btn = 0;
    top->rst = 1; tick();
    top->rst = 0; top->clk = 0; top->eval();
    sw_state = 0; pending_btn = 0; cycles = 0;
}

EMSCRIPTEN_KEEPALIVE void step() {
    top->sw     = sw_state;
    top->btn    = pending_btn;
    pending_btn = 0;
    tick();
    cycles++;
}

EMSCRIPTEN_KEEPALIVE void set_sw(uint32_t v) { sw_state = v & 0x3u; }
EMSCRIPTEN_KEEPALIVE void press_btn()        { pending_btn = 1; }

// bit0 = y_and, bit1 = y_or, bits[7:4] = presses
EMSCRIPTEN_KEEPALIVE uint32_t get_out() {
    return (uint32_t)(top->y_and & 1u)
         | (uint32_t)(top->y_or  & 1u) << 1
         | (uint32_t)(top->o_presses & 0xFu) << 4;
}

EMSCRIPTEN_KEEPALIVE uint32_t get_cycles() { return cycles; }

} // extern "C"
```

- The switches are remembered in `sw_state` and fed into `top->sw` on every `step()`. The button feeds `pending_btn` and then returns it to 0. These 2 lines are the only difference
- The inputs are written before `clk` goes to 0. Seen from the Verilog, the inputs change while the clock is low and are read on the next rising edge

### JS (the screen)

The input-related part of `examples/90-switches/web/index.html`.

```js
let sw = 0;                                   // state of the screen switches (2 bits)

function toggle(bit, el) {                    // switch: each press swaps 0 and 1
  sw ^= (1 << bit);
  el.classList.toggle('on', (sw >> bit) & 1);
  Module._set_sw(sw);
}
const sw0 = document.getElementById('sw0');
const sw1 = document.getElementById('sw1');
sw0.addEventListener('click', () => toggle(0, sw0));
sw1.addEventListener('click', () => toggle(1, sw1));
// button: pass only the "pressed" signal. btn = 1 for just 1 clock of the next step
document.getElementById('btn').addEventListener('click', () => Module._press_btn());

function loop() {
  Module._step();                             // advance 1 clock per redraw
  const o = Module._get_out();
  document.getElementById('led-and').classList.toggle('on', o & 1);
  document.getElementById('led-or').classList.toggle('on', (o >> 1) & 1);
  document.getElementById('presses').textContent = (o >> 4) & 0xF;
  document.getElementById('cycles').textContent = Module._get_cycles() + ' cycles';
  requestAnimationFrame(loop);
}
requestAnimationFrame(loop);
```

This JS goes inside `var Module = { onRuntimeInitialized: function () { Module._sim_init(); … } };`, which is followed by loading `<script src="sim.js"></script>` (the same form as the `index.html` of 02-traffic-fsm).
The screen has SW0, SW1 and BTN buttons, AND and OR circles (in place of LEDs) and the press count.

## Procedure

1. Copy soft-fpga (0-2). Put the 3 files above under `examples/90-switches/`
2. Copy the build script `scripts/build-wasm-02.sh` to make `scripts/build-wasm-90.sh`, and change the following 4 places
   - `EXAMPLE` to `examples/90-switches`
   - `OBJ_DIR` to `obj_dir_90` (do not mix it with the generated files of other examples)
   - the file passed to Verilator to `sw_gates.v`
   - the `EXPORTED_FUNCTIONS` list to only the 6 functions of this example. Also delete `${LA_EXPORTS}` (the names of the Logic Analyzer functions) at the end of the original line (this example has neither a ring buffer nor a Logic Analyzer).
     If it stays, the link tries to export functions that do not exist and stops with `symbol exported via --export not found` (checked)

     ```bash
     # bash on WSL2
     -s EXPORTED_FUNCTIONS="[\"_sim_init\",\"_step\",\"_set_sw\",\"_press_btn\",\"_get_out\",\"_get_cycles\"]" \
     ```

3. Run it with docker's `build-wasm` as in 4-3 (the first line below)
4. Start a web server in `examples/` and open `/90-switches/web/` (the second and third lines below)
5. Press SW0 and SW1 and watch the AND and OR circles light up according to the truth table of 5-4. Each press of BTN increments `presses` by 1

```bash
# bash on WSL2
docker compose -f docker/compose.yml run --rm build-wasm scripts/build-wasm-90.sh
cd examples
python3 -m http.server 8081
```

To check on the PC first, add `main_linux.cpp` (a small `main` that runs the 4 switch combinations and 3 button presses and prints the results),
build with `verilator --cc --exe --build sw_gates.v harness.cpp main_linux.cpp` and run it.

## What the screen should show

20 clocks run with the following scenario are drawn with the `logic` fence. The scale assumes 1 clock = 1 ms (as in 4-3 and 4-4).

- Turn SW0 on before clock 3, SW1 on before 7, and SW0 off before 17
- Press BTN at clocks 10 and 14

The rising edge of `CLK` is the `clk` 0 → 1 inside `step()`, and the inputs are drawn changing 0.5 ms before it (while low).
`presses` is 4 bits, but with only 2 presses only the low 2 bits (`P1` `P0`) are drawn.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/logic/07-screen-switches.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Switches stay, the button pulses 1 clock
device: generic
window: 20ms
signals:
  CLK: dio0 clock 1kHz
  SW1: dio1 edges 0s=0 6.5ms=1
  SW0: dio2 edges 0s=0 2.5ms=1 16.5ms=0
  BTN: dio3 edges 0s=0 9.5ms=1 10.5ms=0 13.5ms=1 14.5ms=0
  AND: dio4 edges 0s=0 6.5ms=1 16.5ms=0
  OR: dio5 edges 0s=0 2.5ms=1
  P1: dio6 edges 0s=0 14ms=1
  P0: dio7 edges 0s=0 10ms=1 14ms=0
buses:
  presses: P1 P0 dec
cursors: [8.25ms, 12.25ms]
trigger: BTN rising at 9.5ms
```

</details>

- `SW0` `SW1` keep their value after being pressed, and `AND` `OR` change at the same time as the switches (combinational logic)
- `BTN` is 1 for just 1 clock (1 ms), and `presses` increments on the `CLK` rising edge inside it (10 ms, 14 ms)
- At X1 (8.25 ms) SW0 and SW1 are both 1, so `AND` = 1 and `presses` = 0. At X2 (12.25 ms), after one press, `presses` = 1
- Turning SW0 off just before 17 ms returns only `AND` to 0; `OR` stays 1 because SW1 is 1

## Values to check

90-switches was added to a copy of soft-fpga and run as a PC simulation with Verilator 5.042 and in a browser built with Verilator 5.048 and Emscripten (Playwright's Chromium 153).
In the browser, Playwright did a `click` on SW0, SW1 and BTN and read the AND and OR circles and the `presses` field.
On 2026-10-13 it was run through again on a copy of soft-fpga ac6b663 (2026-10-12), and the numbers in the tables did not change. The 02-traffic-fsm row was checked on the public screen.

| Screen operation | AND | OR | `presses` | Kind |
| --- | --- | --- | --- | --- |
| right after opening | 0 | 0 | 0 | checked by running it |
| press SW0 | 0 | 1 | 0 | checked by running it |
| press SW1 | 1 | 1 | 0 | checked by running it |
| press SW0 again (off) | 0 | 1 | 0 | checked by running it |
| press BTN 3 times | 0 | 1 | 3 | checked by running it |

| Where to look | Value | Kind |
| --- | --- | --- |
| `step` where the outputs change in the scenario of Fig. 1 | OR = 1 at 3, AND = 1 at 7, `presses` = 1 at 10, 2 at 14, AND = 0 at 17 | checked by running it (PC and browser agree) |
| calling `press_btn()` twice before `step()` | `presses` increments only by 1 (3 → 4) | checked by running it |
| pedestrian button of 02-traffic-fsm | after a `click`, one call of `step()` (or one call of `sim_run_n(1)`) makes `btn_req` in the panel 1 | checked by running it |

- It counts only once because `pending_btn` is a single bit, "pressed or not". Pressing BTN twice within one redraw counts as once, but a human finger rarely presses that fast, so no count was kept
- A real button has contact bounce (the contacts open and close many times at the moment of pressing), so one press can count as many. The screen button does not bounce (the fix for real buttons is in 6-3)

## Verification by simulation (including items out of scope)

The `sw_gates.v` and the harness of the text (`sim/07-screen-switches.v`, `sim/07-screen-switches-harness.cpp`) were built with Verilator 5.042 on the PC, and the scenario was run from `sim/07-screen-switches-tb.cpp`.
The path of 02-traffic-fsm was checked by reading `harness.cpp` of ac6b663 (in the simulation of 4-4 too, `btn` is 1 only on the `step()` after `press_btn()`).
The JS and the screen (`index.html`, the Emscripten build) were not run.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | no warnings | no warnings | Agrees |
| right after opening | AND 0, OR 0, `presses` 0 | the same | Agrees |
| press SW0, press SW1, SW0 off | (0, 1), (1, 1), (0, 1) | the same | Agrees |
| press BTN 3 times | `presses` = 3 | 3 | Agrees |
| `step` where the outputs change in the scenario of Fig. 1 | OR = 1 at 3, AND = 1 at 7, `presses` = 1 at 10, 2 at 14, AND = 0 at 17 | the same | Agrees |
| `press_btn()` twice, then `step()` | `presses` increments only by 1 | 1 | Agrees |
| edges of Fig. 1 | the switches change 0.5 ms before the rising edge | match the scenario's `step` minus 0.5 ms | Agrees |
| pressing `btn_req` of 02-traffic-fsm from the screen | 1 after a `click` and one `step()` | the same, from reading `harness.cpp` | Agrees (the screen click is out of scope) |
| Emscripten link error with `EXPORTED_FUNCTIONS`, the AND and OR circles on the screen | steps 2 and 5 | needs Emscripten and a browser | Out of scope |

## Sources

Original work. The mechanism read here is `examples/02-traffic-fsm` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (`press_btn()`, `step()` and `sim_run_n()` in `cxx/harness.cpp`, `web/index.html`, `scripts/build-wasm-02.sh`).
90-switches was written for this exercise following that example (it is not in the soft-fpga repository).
