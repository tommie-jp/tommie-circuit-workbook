---
book: fpga
chapter: 5
id: 5-20
title: Leaving the fast part to PIO — sending UART
tier: 200
source: 自作
board: BB
device: PICO
ja: c083472e9f2d698442f5133172997e5642af626a
---

# 5-20 Leaving the fast part to PIO — sending UART

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built up to the `.uf2`, the Verilog and the main loop were checked on a PC and the PIO program in a PIO emulator, but it has not been written to a real board.
> The characters the AD3 reads and the length of one bit are design and calculated values, not measured.

In 7-1, the whole UART transmitter was written in Verilog, and one bit was timed with 16 clocks of the Soft-FPGA. Even 4800 bps needs one clock of 13 µs, close to the limit measured in 5-9.
At 115 200 bps one bit is 8.68 µs, much shorter than the computation of one clock, and the Soft-FPGA cannot time it.

So the work is split. **What to send (the slow part) is decided by Verilog**, and **timing the bits (the fast part) is done by the PIO of the Pico 2**. PIO is an I/O block that runs a small instruction list on its own clock, unaffected by how long the CPU computes.
The Soft-FPGA clock stays at 1 kHz with the timer of 5-7.

| Decision | Content |
| --- | --- |
| Circuit (`hello_pio.v`) | `hello_top` of 7-1 with `uart_tx` removed. Every 0.5 s it hands over the 4 characters of `Hi\r\n` one at a time, raising `start` for one clock |
| Soft-FPGA clock | 1 kHz (as in 5-7, a timer interrupt with a half period of 500 µs). CLK is GP16 |
| PIO | `tx8n1.pio` (6 instructions). One bit = 8 PIO cycles. The divider gives 115 200 bps |
| TX pin | GP17 (AUX of 5-5). Read with DIO1 of the AD3 |
| Joint | After the rising-edge `eval()`, if `start` is 1, put `data` into the PIO transmit box (FIFO). If the box is full, set `full` to 1 to make the circuit wait |

## Why there are no figures

There is no schematic and no wiring diagram. The breadboard of Fig. 1 and Fig. 2 of 5-5 is used as it is; the AUX (GP17) wire is just read as TX.
The LEDs and the DIP switch are not used in this exercise.

## Parts

Same as 5-5. The power is 3.3 V (Pico 2 GPIO; why not 5 V is in 0-3).

## Verilog

`hello_pio.v`:

```verilog
// Every 0.5 s, hand the 4 characters of "Hi\r\n" to the PIO one at a time (hello_top of 7-1 with uart_tx removed)
module hello_pio #(
    parameter CLK_HZ = 1000        // Soft-FPGA clock (1 kHz with the timer of 5-7)
) (
    input            clk,
    input            rst,
    input            full,         // the PIO transmit box is full
    output reg [7:0] data,         // character to hand over
    output reg       start         // hand over data in the clock where this is 1
);
    localparam integer HALF = CLK_HZ / 2;                 // clocks in 0.5 s
    localparam integer W    = $clog2(HALF);

    reg [W-1:0] tcnt;    // counts 0.5 s
    reg [2:0]   idx;     // number of the next character to hand over. 4 means done

    function [7:0] msg(input [2:0] i);
        case (i)
            3'd0:    msg = "H";
            3'd1:    msg = "i";
            3'd2:    msg = 8'h0D;    // \r
            default: msg = 8'h0A;    // \n
        endcase
    endfunction

    always @(posedge clk)
        if (rst) begin
            tcnt  <= {W{1'b0}};
            idx   <= 3'd4;           // do not hand over
            start <= 1'b0;
            data  <= 8'h00;
        end else begin
            start <= 1'b0;
            if (tcnt == HALF[W-1:0] - 1'b1) begin
                tcnt <= {W{1'b0}};
                idx  <= 3'd0;        // start handing over one line every 0.5 s
            end else
                tcnt <= tcnt + 1'b1;

            if (idx != 3'd4 && !full && !start) begin
                data  <= msg(idx);
                start <= 1'b1;
                idx   <= idx + 3'd1;
            end
        end
endmodule
```

- A character is handed over when `full` is 0 and none was handed over in the previous clock. So characters go out **one every 2 clocks**, every 2 ms at 1 kHz
- One UART character is 10 bits = 86.8 µs and is sent well within the 2 ms. At this rate the box never fills

lint passes with no warnings (`verilator --lint-only -Wall -GCLK_HZ=1000 hello_pio.v`).

## PIO program

`tx8n1.pio`:

```text
; tx8n1.pio — send one character as 8N1 (1 start, 8 data, 1 stop). One bit = 8 cycles
.program tx8n1
.wrap_target
    pull block          ; wait for a character. While waiting the line is 1 (idle)
    set x, 7            ; count 8 bits
    set pins, 0 [7]     ; start bit 0 (8 cycles)
bitloop:
    out pins, 1 [6]     ; one data bit, lowest first (7 cycles)
    jmp x-- bitloop     ; 8 cycles up to here
    set pins, 1 [7]     ; stop bit 1 (8 cycles)
.wrap
```

| Section | Cycles | Line |
| --- | --- | --- |
| `pull` and `set x` | the wait for a character plus 2 cycles | 1 (idle or continuing stop) |
| Start bit | 8 | 0 |
| 8 data bits | 8 × 8 (7 for `out` and 1 for `jmp`) | lowest bit first |
| Stop bit | 8 (10 with the 2 of `pull` and `set x` when another character follows) | 1 |

The PIO clock is made by dividing the 150 MHz system clock by 150 000 000 ÷ (8 × 115 200) = 162.76.
The divider has an integer part and steps of 1/256, so it becomes 162 + 195/256 = 162.762, and the output is 115 199 bps (−0.0008 %, calculated value). One bit is 8.681 µs.
The error is far smaller than the tolerance (a few percent) seen in 7-6.

## Pico 2 program

The work folder and `board.h` stay as in 5-5. To build, see [the build steps of 5-1](01-verilator-on-pico.md).

`uart520.cpp`:

```cpp
// 5-20 Leaving the fast part to PIO — the 1 kHz Soft-FPGA decides the characters, the PIO times the bits
#include "board.h"
#include "hardware/pio.h"
#include "hardware/clocks.h"
#include "tx8n1.pio.h"
#include "Vhello_pio.h"

constexpr uint PIN_TX = PIN_AUX;    // GP17 -> DIO1 of the AD3
constexpr uint32_t BAUD = 115200;
constexpr int64_t HALF_US = 500;    // the Soft-FPGA clock is 1 kHz (5-7)

static Vhello_pio top;
static const PIO g_pio = pio0;
static const uint g_sm = 0;
static unsigned g_clk = 0;

static void tx_init() {
    const uint offset = pio_add_program(g_pio, &tx8n1_program);
    pio_sm_config c = tx8n1_program_get_default_config(offset);
    sm_config_set_out_pins(&c, PIN_TX, 1);
    sm_config_set_set_pins(&c, PIN_TX, 1);
    sm_config_set_out_shift(&c, true, false, 32);     // shift right (lowest bit first). No autopull
    sm_config_set_fifo_join(&c, PIO_FIFO_JOIN_TX);    // make the transmit box 8 deep
    sm_config_set_clkdiv(&c, (float)clock_get_hz(clk_sys) / (8.0f * BAUD));   // one bit = 8 cycles
    pio_gpio_init(g_pio, PIN_TX);
    pio_sm_set_pins_with_mask(g_pio, g_sm, 1u << PIN_TX, 1u << PIN_TX);     // start at idle 1
    pio_sm_set_pindirs_with_mask(g_pio, g_sm, 1u << PIN_TX, 1u << PIN_TX);
    pio_sm_init(g_pio, g_sm, offset, &c);
    pio_sm_set_enabled(g_pio, g_sm, true);
}

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    gpio_put(PIN_CLK, g_clk);
    top.full = pio_sm_is_tx_fifo_full(g_pio, g_sm);
    top.clk = g_clk;
    top.eval();
    if (g_clk && top.start) pio_sm_put(g_pio, g_sm, top.data);   // character into the PIO box
    return true;
}

int main() {
    board_init();
    tx_init();
    top.rst = 1;
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
    top.rst = 0;

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);
    while (true) tight_loop_contents();
}
```

- After `board_init` makes GP17 a CPU output, `pio_gpio_init` switches it to a PIO output
- `sm_config_set_fifo_join` gives the receive box to the transmit side, making the transmit box 8 deep instead of 4
- `pio_sm_put` waits when the box is full. The Verilog side looks at `full` and waits, so nothing waits inside the interrupt

Add the following to the end of `verilate.sh` and `CMakeLists.txt`. `pico_generate_pio_header` uses `pioasm` to turn `tx8n1.pio` into `tx8n1.pio.h` (the instruction list and `tx8n1_program_get_default_config`).

```bash
# bash on WSL2
verilator --cc --no-timing --no-trace -Wall --prefix Vhello_pio -GCLK_HZ=1000 --Mdir v_hello_pio hello_pio.v
```

```cmake
add_soft_fpga(uart520 uart520.cpp hello_pio)
pico_generate_pio_header(uart520 ${CMAKE_SOURCE_DIR}/tx8n1.pio)
target_link_libraries(uart520 hardware_pio)
```

Built with the steps of 5-1, this gave `build/uart520.uf2` (95 744 bytes). `arm-none-eabi-size` gives text 51 576 and bss 2 468 bytes. **It has not been run on hardware.**

## Instrument settings

The instruments are Logic and Protocol of the AD3.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO1 (TX) and DIO0 (CLK). Fig. 1 uses a 10 MHz sample rate and 10 µs/div. Add a UART decoder (115 200 bps, 8N1) on DIO1 |
| Logic trigger | Falling edge of DIO1 (start bit) |
| Cursors | The middle of the start bit (4.34 µs) and the middle of the next bit (13.02 µs). ΔX (delta X) is one bit |
| Protocol | UART, DIO1 as RX, 115 200 bps, 8N1. `Hi` appears one line every 0.5 s |
| Spacing of characters | Set the time base to 1 ms/div and count how many CLK periods apart the characters start |

## Expected Logic screen

Fig. 1 draws the bit sequence of 'H' checked in the PIO emulator, with the calculated bit length (8.68 µs).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/20-pio-uart-tx.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 'H' (0x48) from the PIO, 1 bit 8.68 µs
device: ad3
time: 10us/div
start: -10us
sample: 10MHz
signals:
  TX: dio1 pattern 10000100101 bit 8.6806us from -8.6806us
decode:
  Serial: uart TX baud 115200 8N1 ascii
cursors: [4.34us, 13.02us]
trigger: TX falling at 0s
```

</details>

- 'H' is 0x48 = 0100 1000. It is sent lowest bit first, so after the start 0 come 0, 0, 0, 1, 0, 0, 1, 0, and last the stop 1
- The 4 characters are 2 ms apart, and at 1 ms/div one character is a thin block about 6 px wide. Count the spacing of characters in CLK periods and read the bits on the scale of Fig. 1

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Length of one bit (ΔX of Fig. 1) | 8.68 µs (calculated value 8.681 µs) | The PIO times 115 200 bps |
| Characters read by Protocol | a line of `Hi` every 0.5 s (value from the PC simulation) | Verilog decides what to send |
| Spacing of character starts | 2.000 ms (2 Soft-FPGA clocks; design value) | The rate at which characters are handed over is set by the Soft-FPGA clock |
| CLK period | 1.000 ms (design value) | The Soft-FPGA stays at 1 kHz. It can be much slower than the 13 µs of 7-1 |
| Delay from the CLK rising edge to the start of a character | (write after measuring) µs | The time for `eval()` and putting the character into the box |
| Measured length of one bit | (write after measuring) µs | Differs from the calculated value by the crystal error (5-12) |

In 7-17 the Soft-FPGA alone times the bits, and the highest bps it reaches is measured. With the split of this exercise, the PIO decides the bps, and the speed of the Soft-FPGA affects only the number of characters (how many per second).

## Verification by simulation (including items out of scope)

The check was split into three. All of them used tools on my PC, not hardware.

1. Verilog and the main loop: Verilator 5.042 on my PC turned `hello_pio.v` (`-GCLK_HZ=1000`) into C++, and the `uart520.cpp` of the text was run on the PC for 1500 clocks with stand-in GPIO and timer (`sim/pcstub/`) and a stand-in that only records the PIO (`sim/20-pio-uart-tx-pc.cpp`; the same `sed` as 5-5, plus a line that deletes the 3 PIO includes)
2. PIO: the 6 instruction words that `pioasm` (built from Pico SDK 2.2.0) produced from `tx8n1.pio` were run in the PIO emulator [rp2040-pio-emulator](https://pypi.org/project/rp2040-pio-emulator/) 0.88.0, and the line was decoded as 8N1 (`sim/20-pio-uart-tx-pio.py`)
3. Build: the Docker image of the text (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 and `arm-none-eabi-gcc` 13.2.1 in `wb-pico-sdk`)

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`hello_pio.v`, `-Wall`) | no warnings | no warnings | Agrees |
| When characters are handed over | 4 characters every 0.5 s, every other clock | 0x48, 0x69, 0x0D, 0x0A at rising edges 501, 503, 505, 507, the same 4 characters at 1001 to 1007 | Agrees |
| Divider value | 150 MHz ÷ (8 × 115 200) | 162.760 is passed to `sm_config_set_clkdiv` | Agrees |
| Transmit box | 8 deep (`PIO_FIFO_JOIN_TX`) | passed | Agrees |
| PIO instructions | 6 words | `pioasm` output is 6 words (0x80a0 0xe027 0xe700 0x6601 0x0043 0xe701) | Agrees |
| Reading the PIO line as 8N1 | `H` `i` CR LF | 0x48, 0x69, 0x0D, 0x0A | Agrees |
| Run lengths on the line for 'H' (cycles) | 8 cycles per bit | 32 of 0 (start and 3 bits), 8 of 1, 16 of 0, 8 of 1, 8 of 0, 10 of the stop 1 | Agrees |
| Rounding of the divider and bps | 162 + 195/256, 115 199 bps | the same, from a calculation that imitates the rounding of SDK 2.2.0 (nearest 1/256) | Agrees |
| Size of the `.uf2` | 95 744 bytes, text 51 576 and bss 2 468 bytes | the same | Agrees |

### Verification with the emulator (picoemu) (not applicable)

When `uart520.uf2` was loaded into picoemu (version in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)), changes of the PIO output were recorded on GP17, but one bit was about 17 µs (about twice the calculated value), and the frame of the first 'H' could not be read.
We take it that the timing and divider of the picoemu PIO model do not match the hardware, so the PIO sequence counts as checked by the rp2040-pio-emulator result above, and the picoemu result was not used (an unverified view).

What could not be checked:

- The real GP17 waveform, the delay from CLK to a character, and the characters read by the AD3 Protocol (hardware)

## Sources

Original work. `hello_pio.v` is based on `hello_top` of 7-1. The PIO instructions, `pioasm` and `pico_generate_pio_header` are from the PIO chapter of the [RP2350 Datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf) and `hardware_pio` of the Raspberry Pi Pico SDK.
The idea of sending UART with PIO is also in `pio/uart_tx` of [pico-examples](https://github.com/raspberrypi/pico-examples) (the instruction sequence was written for this book).

See also: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)
