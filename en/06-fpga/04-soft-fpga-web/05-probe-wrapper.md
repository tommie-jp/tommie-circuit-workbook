---
book: fpga
chapter: 4
id: 4-5
title: Bringing a signal you want to see to the outside — a thin top-level wrapper
tier: 100
source: 自作
board: —
device: WEB
ja: 1733dcde204525f9a70e078230ae06288b26319c
---

# 4-5 Bringing a signal you want to see to the outside — a thin top-level wrapper

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

The soft-fpga screen can show only the values the C++ harness has read. What the harness can read easily is only the ports of the top-level module.
To show the state `state`, the traffic light of 4-4 added an observation output `o_state` inside the module.
So what do you do with a module someone else wrote, when an internal signal has no output?

This exercise brings out `clk_cnt`, the counter that measures the length of a bit inside the transmitter of 03-uart (4-6).
Neither `uart_top` nor `uart_tx` has a port that outputs `clk_cnt`.
Without touching the files inside, **write one more thin wrapper (a module that only wraps) at the top level and put the signal on its port**.

There is also a way to read the internal signal directly from C++. Its name, however, is chosen by Verilator and changes between versions.
The results of building with 3 versions of Verilator and comparing them are in 4-15.

## How it works

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/05-probe-wrapper.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
left to right direction

rectangle "uart_probe_top (thin wrapper)" as wrap {
  rectangle "uart_top (unchanged)" as core {
    rectangle "uart_tx\nclk_cnt" as tx
    rectangle "uart_rx\nclk_cnt" as rx
  }
}
rectangle "harness.cpp" as h
rectangle "screen (JS)" as js

tx --> h : o_tx_cnt\n(wrapper port)
core --> h : original ports\n(passed through)
h --> js : get_tx_cnt()
@enduml
```

</details>

- The wrapper places one `uart_top` and passes all the original ports straight through to the outside. So the harness works with its original reads; only the class name changes
- What is added is one line, `o_tx_cnt`, which reads and outputs `u_core.u_tx.clk_cnt` (`o_rx_cnt` for the receiver is written the same way)
- `u_core.u_tx.clk_cnt` is a hierarchical name (a path of instance names joined with `.`). Verilator resolves references of this form when it builds

## Verilog (the wrapper)

Place it as a new file, `examples/03-uart/verilog/uart_probe_top.v`. `uart_top.v` `uart_tx.v` `uart_rx.v` stay unchanged.

```verilog
// Thin wrapper: wraps uart_top with its contents and passes the ports straight through.
// Reads the bit counters clk_cnt of the transmitter and receiver, which are not brought out, by hierarchical name and makes them outputs.
module uart_probe_top #(
    parameter CLKS_PER_BIT = 16
) (
    input         clk,
    input         rst,
    input  [7:0]  tx_data,
    input         tx_valid,
    output        tx_ready,
    output [7:0]  o_rx_data,
    output        o_rx_valid,
    output        o_rx_error,
    output [1:0]  o_tx_state,
    output [1:0]  o_rx_state,
    output [2:0]  o_tx_bit,
    output [2:0]  o_rx_bit,
    output [7:0]  o_tx_data,
    output        o_txd,
    output        o_rxd,
    // the observation outputs added from here down
    output [15:0] o_tx_cnt,
    output [15:0] o_rx_cnt
);
    uart_top #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_core (
        .clk        (clk),
        .rst        (rst),
        .tx_data    (tx_data),
        .tx_valid   (tx_valid),
        .tx_ready   (tx_ready),
        .o_rx_data  (o_rx_data),
        .o_rx_valid (o_rx_valid),
        .o_rx_error (o_rx_error),
        .o_tx_state (o_tx_state),
        .o_rx_state (o_rx_state),
        .o_tx_bit   (o_tx_bit),
        .o_rx_bit   (o_rx_bit),
        .o_tx_data  (o_tx_data),
        .o_txd      (o_txd),
        .o_rxd      (o_rxd)
    );

    assign o_tx_cnt = u_core.u_tx.clk_cnt;
    assign o_rx_cnt = u_core.u_rx.clk_cnt;
endmodule
```

- Leaving even one original port empty (like `.o_tx_bit()`) makes `-Wall` lint warn `PINCONNECTEMPTY` (empty pin) (checked). That is another reason to pass them all through
- Name the file `uart_probe_top.v`, the same as the module. If it differs, `-Wall` warns `DECLFILENAME`
- Lint of the 4 files together (`verilator --lint-only -Wall uart_probe_top.v uart_top.v uart_tx.v uart_rx.v --top-module uart_probe_top`) passes with no warnings on Verilator 4.200, 5.042 and 5.048 alike (checked)
- A hierarchical reference is **a construct for simulation**. When the synthesis tool Yosys 0.70+16 read the same 4 files, it took `u_core.u_tx.clk_cnt` as an unknown wire and warned that `o_tx_cnt` was "connected to nothing" (checked). Remove this wrapper when you put the design on a real FPGA (Chapter 6)

## Connecting it (harness, build, screen)

In your copy of soft-fpga, change the following 3 places. Each only renames something in an original line or adds 1–2 lines.

1. `examples/03-uart/cxx/harness.cpp` — change the class and add a read function

   ```cpp
   #include "Vuart_probe_top.h"          // originally "Vuart_top.h"
   static Vuart_probe_top* top;          // originally Vuart_top*
   // inside sim_init() too, change to new Vuart_probe_top()

   EMSCRIPTEN_KEEPALIVE uint32_t get_tx_cnt() { return top->o_tx_cnt; }
   ```

2. `scripts/build-wasm-03.sh` — add `uart_probe_top.v` at the head of the files passed to Verilator, change `--top-module uart_top` to `--top-module uart_probe_top`, and add `_get_tx_cnt` to the `EXPORTED_FUNCTIONS` list.
   This list is written inside `"…"`, and the quotes around each name are written `\"`. Insert `\"_get_tx_cnt\",` after `\"_get_ring_size\",` and before `${LA_EXPORTS}`
3. `examples/03-uart/web/index.html` — add one line to the panel under the waveform (the panel listing `TX Data` through `rx_error`), and fill in the value on every redraw (inside `loop()`)

   ```html
   <div><span class="label">tx_cnt  : </span><span class="val" id="r-txcnt">-</span></div>
   ```

   ```js
   document.getElementById('r-txcnt').textContent = Module._get_tx_cnt();
   ```

Then, as in 4-3, run `scripts/build-wasm-03.sh` with docker's `build-wasm`, start a web server in `examples/03-uart/web/` and open the page.

```bash
# bash on WSL2
docker compose -f docker/compose.yml run --rm build-wasm scripts/build-wasm-03.sh
ln -sfn ../../../js examples/03-uart/web/js
cd examples/03-uart/web
python3 -m http.server 8081
```

The `ln` on the second line is a symbolic link that shows the screen's Logic Analyzer parts (`js/` at the repository root) as `web/js`.
`index.html` loads `js/rtlscope-la.js` and others, but 03-uart has no script that makes this link. Without it the parts give 404 and nothing on the screen works (the Console shows `setupLa is not defined`).

When you send a character with Send, `tx_cnt` in the panel under the waveform counts down from 15 to 0, and after 0 it returns to 15.

## What the screen should show

Assuming `A` (0x41) is sent just after reset, `TXD` and `tx_cnt` of the first 20 clocks are drawn with the `logic` fence.
As in 4-3 and 4-4, the scale assumes 1 clock = 1 ms. `clk_cnt` is 16 bits, but its values are 0–15, so only the low 4 bits (`C3`–`C0`) are drawn.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/logic/05-probe-wrapper.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 tx_cnt counts down 15 to 0, one bit long
device: generic
window: 20ms
signals:
  CLK: dio0 clock 1kHz
  TXD: dio1 edges 0s=1 2ms=0 18ms=1
  C: dio2..dio5 counter on CLK rising sequence 0 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 0 15 14 13 12
buses:
  tx_cnt: C3..C0 dec
cursors: [2.25ms, 18.25ms]
trigger: TXD falling at 2ms
```

</details>

- `tx_cnt` becomes 15 at 1 ms (clock 1) and falls to 0 at 16 ms. At 17 ms it returns to 15
- `TXD` changes (at 2 and 18 ms) on the clock after `tx_cnt` returns to 15, because the transmitter's `txd` is a register and the line changes 1 clock after the state changes (4-6)
- X1 (2.25 ms) is the start of the start bit and X2 (18.25 ms) the start of bit 0; at both, `tx_cnt` = 14. The 16 ms between them is the length of one bit (`CLKS_PER_BIT` = 16)

## Values to check

The wrapper was connected to 03-uart in a copy of soft-fpga, built with Verilator 5.048 and Emscripten in docker, and run in a browser (Playwright's Chromium 153).
The 3 changes above went through as they are on a copy of soft-fpga ac6b663 (2026-10-12), and the numbers in the tables below were the same (measured again on 2026-10-13).
After `Module._send_byte(0x41)`, `Module._step()` was called once at a time, and `Module._get_tx_cnt()` was read after each call.
`step` is counted as in 4-4: 0 just after reset, 1 after the first call of `step`.

| `step` | `tx_cnt` | The transmitter at that moment | Kind |
| --- | --- | --- | --- |
| 1 | 15 | entered START | checked by running it |
| 2 | 14 | `txd` fell to 0 | checked by running it |
| 16 | 0 | last clock of the start bit | checked by running it |
| 17 | 15 | entered DATA | checked by running it |
| 18 | 14 | `txd` became 1, bit 0 | checked by running it |
| 33 | 15 | advanced to bit 1 | checked by running it |
| 40 | 8 | 8 appeared in `tx_cnt` of the panel under the waveform | checked by running it |

| Where to look | Value | Kind |
| --- | --- | --- |
| lint (`-Wall`, 4 files) | no warnings (4.200, 5.042, 5.048) | checked by running it |
| Length of one bit (interval between returns of `tx_cnt` to 15) | 16 clocks | checked by running it. Matches `CLKS_PER_BIT` |

## Verification by simulation (including items out of scope)

The wrapper of the text (`sim/05-probe-wrapper.v`) was added to the 3 files of `examples/03-uart` of soft-fpga ac6b663 and checked with Verilator 5.042.
`tx_cnt` was read by building `sim/05-probe-wrapper-tb.cpp` (`read_cnt.cpp` of 4-15) with `-DWAY_WRAP`.
Only Verilator 5.042 is installed, so lint on 4.200 and 5.048, and the Emscripten/browser build and screen, were not run again.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (4 files, `-Wall`) | no warnings | no warnings (5.042) | Agrees |
| Warning with an empty port | `PINCONNECTEMPTY` | the same warning appeared | Agrees |
| Warning with a different file name | `DECLFILENAME` | the same warning appeared | Agrees |
| Thin wrapper (5.042) | builds. `clk_cnt=14` at step 2, 13 at 3, 0 at 16 | the same | Agrees |
| Yosys 0.70+16 reading the wrapper | takes `u_core.u_tx.clk_cnt` as an unknown wire | an `implicitly declared` warning appeared at the 2 places of `clk_cnt` | Agrees |
| `step` and `tx_cnt` of the table (15 at 1, 14 at 2, 0 at 16, 15 at 17, 15 at 33, 8 at 40) | the table of values to check | matches the `tx_cnt` sequence of Fig. 1 (0, 15, 14 … 0, 15) and the countdown 15 → 0 (33 computed as 17 + 16, 40 as 33 + 7) | Agrees |
| Edges of `TXD` in Fig. 1 (0 at 2 ms, 1 at 18 ms) | the table of values to check | matches the run of 4-6 (`txd` is 0 at step 2 and 1 at 18) | Agrees |
| lint on 4.200 and 5.048, `tx_cnt` display in the browser, builds other than `bench` | as in the table | needs those versions, Emscripten and a browser | Out of scope |

## Sources

Original work. The wrapped example is `examples/03-uart` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga).
The example of observation outputs is `o_state` `o_timer` `o_btn_req` in `examples/02-traffic-fsm/verilog/traffic_fsm.v`.
Verilator 4.200 was run as `verilator/verilator:4.200` from Docker Hub.
