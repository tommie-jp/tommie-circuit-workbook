---
book: fpga
chapter: 4
id: 4-3
title: Swapping in your own Verilog and building it
tier: 50
source: 自作
board: —
device: WEB
ja: 4ccf205ee717d22d267e0348cb5c04c78567172c
---

# 4-3 Swapping in your own Verilog and building it

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

Replace `counter.v` of 01-counter with a circuit that divides the clock (a clock divider) and run it in the browser.
A divider counts a number of clocks and makes one pulse; 2-7 uses it to blink an LED at 1 Hz. Here you use only the idea, ahead of time, and watch the waveform in soft-fpga.

The goal of the swap is to **change only `counter.v`, without touching the harness (`harness.cpp`) or the screen (`index.html`)**.
For that, the module name (`counter`) and the ports (`clk` `rst` `count[7:0]`) stay the same, because the harness reads `top->count` and the build steps point to `counter.v`.

## States

Inside the divider are `phase`, a number that counts from 0 to `DIV - 1`, the pulse `tick`, and `led` and `ticks`.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/03-own-verilog-build.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

[*] --> COUNT : rst
COUNT : increment phase by 1
COUNT --> COUNT : until phase reaches DIV-1
COUNT --> TICK : phase == DIV-1\n(tick = 1)
TICK : toggle led\nincrement ticks by 1\nreturn phase to 0
TICK --> COUNT : next clock
@enduml
```

</details>

With `DIV = 4`, `tick` is 1 only once every 4 clocks, and `led` toggles every 4 clocks.

## Verilog

Replace the contents of `examples/01-counter/verilog/counter.v` with the following.

```verilog
// Divider: led toggles every DIV clocks. The ports are the same as the original counter,
// so harness.cpp and the build steps need no change.
module counter #(parameter DIV = 4) (
    input         clk,
    input         rst,
    output [7:0]  count
);
    localparam [3:0] LAST = DIV - 1;

    reg [3:0] phase;    // counts 0 .. DIV-1
    reg       led;      // toggles every DIV clocks (period is 2 * DIV clocks)
    reg [5:0] ticks;    // number of ticks

    wire tick = (phase == LAST);

    always @(posedge clk or posedge rst)
        if (rst) begin
            phase <= 4'd0;
            led   <= 1'b0;
            ticks <= 6'd0;
        end else begin
            phase <= tick ? 4'd0 : phase + 4'd1;
            if (tick) begin
                led   <= ~led;
                ticks <= ticks + 6'd1;
            end
        end

    assign count = {ticks, tick, led};
endmodule
```

- The 8 bits of the output `count` are, from the bottom, `led`, `tick` and the 6 bits of `ticks`. On the soft-fpga screen, `b0` is `led`, `b1` is `tick`, and `b7`–`b2` are `ticks`
- `LAST` is a 4-bit constant so that lint gives no warning about a comparison of different widths
- `DIV` can be 1 to 15. `phase` is 4 bits, so for 16 or more, widen `phase` as well

## Procedure

1. Get soft-fpga (0-2). Replace `examples/01-counter/verilog/counter.v` with the contents above
2. Run lint

   ```bash
   # bash on WSL2
   verilator --lint-only -Wall examples/01-counter/verilog/counter.v
   ```

3. Run it on the PC to see whether the swap took effect (optional)

   ```bash
   # bash on WSL2
   cmake -S examples/01-counter -B /tmp/b1
   cmake --build /tmp/b1
   /tmp/b1/sim
   ```

   `cxx/main_linux.cpp` for the PC is a self-test that assumes the original counter. With the divider swapped in,
   two lines, `FAIL: count after 100 steps` and `FAIL: count restarts at 1 after reset`, appear, and it ends with `2 check(s) failed`.
   A counter would read 100 after 100 clocks, but the divider gives a different value. These two FAILs show that the swap took effect

4. Build for the browser (the command of 4-1)

   ```bash
   # bash on WSL2
   docker compose -f docker/compose.yml run --rm build-wasm scripts/build-wasm.sh
   ```

5. Start a web server and open the page

   ```bash
   # bash on WSL2
   examples/01-counter/web/doStartWebServer.sh
   ```

   Open `http://localhost:8081/` in the browser and press Run.
   The screen loads the shared parts (`js/rtlscope-la.js` and others) from `web/js/`. This script links the repository's `js/` to `web/js` and then
   starts the server. Just typing `python3 -m http.server` in `web/` leaves the parts unloadable, and the screen shows an initialization error ending in `setupLa is not defined`

The details of the build steps are kept in the soft-fpga repository (`scripts/build-wasm.sh`, `examples/01-counter/web/doStartWebServer.sh`). To return to the original counter, type `git checkout examples/01-counter/verilog/counter.v` and build again.

## What the screen should show

Assuming 1 clock = 1 ms, the first 20 clocks are drawn with the `logic` fence.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/logic/03-own-verilog-build.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 led toggles every 4 clocks, tick leads by 1
device: generic
window: 20ms
signals:
  CLK: dio0 clock 1kHz
  LED: dio1 edges 0s=0 3ms=1 7ms=0 11ms=1 15ms=0 19ms=1
  TICK: dio2 edges 0s=0 2ms=1 3ms=0 6ms=1 7ms=0 10ms=1 11ms=0 14ms=1 15ms=0 18ms=1 19ms=0
  T0: dio3 edges 0s=0 3ms=1 7ms=0 11ms=1 15ms=0 19ms=1
  T1: dio4 edges 0s=0 7ms=1 15ms=0
buses:
  Ticks: T1 T0 dec
cursors: [4.5ms, 12.5ms]
trigger: CLK rising at 0s
```

</details>

- `LED` (`b0`) becomes 1 at 3 ms and returns to 0 at 7 ms. The period is 8 clocks
- `TICK` (`b1`) is 1 for just 1 clock, starting 1 clock before LED changes. The first pulse is 2–3 ms, just before the rising edge at 3 ms
- `T0` is the least significant bit of `ticks`. It changes at the same time and in the same direction as `led`
- `T1` is the next bit of `ticks`. Its period is twice that of `T0`, and `Ticks` counts 0 → 1 → 2 → 3 (only the low 2 bits of `ticks` are shown)
- The two cursors are 8 ms apart, one period of `LED`
- The `count` lane of the soft-fpga screen shows these 8 bits in hexadecimal. After the 2 reset samples it reads `00` `00` `02` `05` `05` `05` `07` `08` …

## Values to check

Swapped into 01-counter of soft-fpga ac6b663 (2026-10-12) and actually run with the Verilator 5.048 and Emscripten 5.0.7 container and Playwright's Chromium.

| Where to look | Value | Kind |
| --- | --- | --- |
| lint (`-Wall`) | no warnings | checked by running it |
| PC self-test (`/tmp/b1/sim`) | 2 `FAIL`s (`count after 100 steps` and `count restarts at 1 after reset`) | checked by running it |
| `count` after 100 clocks (call `step()` 100 times in the browser and read it) | 101 (`ticks` = 25, `tick` = 0, `led` = 1) | checked by running it |
| Toggles of `led` in the first 20 clocks | at clocks 4, 8, 12, 16, 20 | checked by running it |
| Clocks where `tick` is 1 | 3, 7, 11, 15, 19 | checked by running it |
| `count` of the last 8 samples after calling `step()` 6000 times in the browser | 104, 104, 106, 109, 109, 109, 111, 112 | checked by running it |

In binary, the browser sequence reads: 104 is `ticks`=26, `tick`=0, `led`=0; 106 has `tick`=1; 109 is `ticks`=27, `led`=1; 112 is `ticks`=28, `led`=0. They change in the same direction as the lanes on the screen.
`ticks` is 6 bits, so it wraps at 64. 6000 clocks give 6000 ÷ 4 = 1500 ticks, and the remainder of 1500 divided by 64 is 28.

## Verification by simulation (including items out of scope)

In `examples/01-counter` of soft-fpga ac6b663, only `counter.v` was replaced with the divider of the text and run again with Verilator 5.042 for the PC
(`sim/03-own-verilog-build.v`, `sim/03-own-verilog-build-tb.cpp`). `sim/03-own-verilog-build-tb.cpp` is a short C++ program that calls `step()` of `harness.cpp` and
reads the ring buffer; it was built in place of `main_linux.cpp`. The Emscripten and browser parts were not run.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | no warnings | no warnings | Agrees |
| PC self-test (the original `main_linux.cpp`) | 2 `FAIL`s (`count after 100 steps`, `count restarts at 1 after reset`), `2 check(s) failed` | the same two | Agrees |
| `step` where `led` toggles | 4, 8, 12, 16, 20 | 4, 8, 12, 16, 20 (and 24) | Agrees |
| `step` where `tick` is 1 | 3, 7, 11, 15, 19 | 3, 7, 11, 15, 19 (and 23) | Agrees |
| `count` after 100 clocks | 101 (`ticks` 25, `tick` 0, `led` 1) | 101 (25, 0, 1) | Agrees |
| Sequence of `count` on the screen | `00 00 02 05 05 05 07 08` after the 2 reset samples | the same | Agrees |
| Last 8 samples after 6000 clocks | 104, 104, 106, 109, 109, 109, 111, 112 | the same | Agrees |
| Edges of LED, TICK, T0, T1 in Fig. 1 | LED rises at 3 ms, and so on | match the bits of the `count` sequence above (bit0 is led, bit1 is tick, bit2 and bit3 are T0 and T1) | Agrees |
| Browser build, web server, screen display | steps 4 and 5 | needs Emscripten and a browser | Out of scope |

## Sources

Original work. The target of the swap is `examples/01-counter` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga).
The build uses `scripts/build-wasm.sh` and `docker/Dockerfile.wasm` of the same repository.
