---
book: fpga
chapter: 7
id: 7-17
title: How Many bps Can the Soft-FPGA UART Reach
tier: 200
source: 自作
board: BB
device: PICO
ja: cb916bf37f72b60f4fb86ec7ab24d33c5c2e3412
---

# 7-17 How Many bps Can the Soft-FPGA UART Reach

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation
> sent 256 characters for each number of ticks (16, 8, 4) at sender errors from −8 % to +8 %.
> Writing to the Pico 2 and measuring with the AD3 have not been done. The upper limit of the Soft-FPGA clock (5-9) has not been measured, so the upper bps limit is "to be measured and written in".

The UART of 7-1 to 7-11 ran at 4800 bps with a 13 µs (microsecond, 76.923 kHz) clock. RUP (7-11) lists 9600 bps and above,
and the default of a PC terminal is often 9600 or 115200 bps. There are 2 knobs for making the Soft-FPGA UART faster.

1. **Reduce the number of ticks per bit (OS).** The receiver of 7-2 ticked one bit with 16 clocks. With 8 or 4, the same clock gives 2 or 4 times the bps
2. **Shorten the clock period T.** The Soft-FPGA clock has to be longer than the computation of one clock (`eval()`) (5-9)

The receiver's baud rate is 1 ÷ (OS × T), and the transmitter's is 1 ÷ (N × T) (N is the number of clocks per bit, `DIV` of 7-1).
The receiver needs the ticks, so **the receiver sets the upper limit**. This exercise uses simulation to find out what 1 costs, and writes the procedure for measuring 2 on hardware.

The circuit and wiring are the same as 7-7 (DIO0 of the AD3 sends to GP14, and DIO1 reads the echo from GP15). This exercise uses the same board as the previous one
and changes only the Verilog and the clock period, so for the schematic, wiring diagram and Logic figure see 7-7.

## A receiver with fewer ticks

`uart_rx_os` in `sim/17-uart-rx-os.v` is the `uart_rx` of 7-2 with its "16" made into the parameter `OS`. Every clock is one tick;
after seeing the falling edge of the start bit, it checks the middle of the start on tick `OS/2`, and from there reads every `OS` ticks.

```verilog
module uart_rx_os #(
    parameter OS = 16
) (
    ...
    localparam integer HALF_I = OS / 2 - 1;
    localparam integer LAST_I = OS - 1;
    ...
                S_START:
                    if (phase == HALF) begin
                        phase <= {PW{1'b0}}; nbit <= 3'd0;
                        state <= rx ? S_IDLE : S_DATA;
                    end else phase <= phase + 1'b1;
                S_DATA:
                    if (phase == LAST) begin
                        phase <= {PW{1'b0}};
                        shreg <= {rx, shreg[7:1]};
```

The Verilator lint gives 0 warnings with `-Wall -Wno-DECLFILENAME` for each of `OS` = 16, 8 and 4.

With the 13 µs clock, OS = 16 gives 4808 bps, 8 gives 9615 bps and 4 gives 19231 bps. Each is +0.16 % from 4800, 9600 and 19200 bps, so
by calculation **it can reach 19200 bps without changing the clock**. The question is whether coarser ticks make it weaker against error.

## Run it — the allowed error for each number of ticks

The testbench (`sim/17-uart-rx-os-tb.v`) has the same form as 7-6: one bit of the sender is (OS × 13 µs) × (1 + error), and it sends 0x00–0xFF with no gaps between characters.
The error changes from −8 % to +8 % in 0.25 % steps, and the characters received correctly are counted. For each error, the start time of sending is shifted slightly against the clock.

```bash
# bash on WSL2
for os in 16 8 4; do
  verilator --binary --timing --top-module tb_os -GOS=$os 17-uart-rx-os-tb.v 17-uart-rx-os.v
  ./obj_dir/Vtb_os
done
```

The range where all 256 characters were received correctly (an unbroken range) was extracted.

| OS | Baud rate (13 µs) | Error at which all 256 were received | Where it starts to break outside |
| --- | --- | --- | --- |
| 16 | 4808 bps | −4.25 to +5.50 % | 4 characters at −4.50 %, 179 at +5.75 % |
| 8 | 9615 bps | −3.75 to +5.50 % | 8 characters at −4.00 %, 204 at +5.75 % |
| 4 | 19231 bps | −2.50 to +5.75 % | 34 characters at −2.75 %, 204 at +6.00 % |

(Run with Verilator 5.042. All the lines are in the run output. The range for OS = 16 agrees with the −4.35 to +5.55 % of 7-6 within the 0.25 % steps.)

- **Coarser ticks narrow the range on the side where the sender is fast (−).** From 16 to 4, −4.25 % became −2.50 %. The + side hardly changes
- The reason is the delay of the receiver's reading time. It finds the falling edge of the start bit late by the 2-stage synchronizer (9-2) plus the coarseness of 1 tick.
  The delay is about 2 to 3 clocks; with 16 clocks per bit that is 1/6 bit or less, but with 4 clocks it can exceed 1/2 bit. The reading time moves toward the end of the bit,
  close to the end of a fast sender's bit
- Between 5.75 and 8 % on the plus side there are scattered points where all 256 are received (6.25 % for OS = 8, 6.25 and 7.50 % for OS = 4); this depends on how the start time of sending happens to fall. They are not counted in the range
- The error between the AD3 Protocol and the Pico 2 timer (5-7) is of the order of 0.1 % (measured in 5-12), so 19231 bps (+0.16 %) is within the range for OS = 4 (−2.50 to +5.75 %)

### Shortening the clock

One received bit is OS × T. The timer of 5-7 sets its period in µs, so T is a whole number of µs (calculated values).

| T | Baud rate at OS = 4 | Nearest standard | Error (calculated) | Range (−2.50 to +5.75 %) |
| --- | --- | --- | --- | --- |
| 13 µs | 19231 bps | 19200 | +0.16 % | inside |
| 7 µs | 35714 bps | 38400 | −7.0 % | outside |
| 6 µs | 41667 bps | 38400 | +8.5 % | outside |
| 3 µs | 83333 bps | 76800 / 115200 | — | hits no standard |
| 2 µs | 125000 bps | 115200 | +8.5 % | outside |

| T | Baud rate at OS = 8 | Nearest standard | Error (calculated) | Range (−3.75 to +5.50 %) |
| --- | --- | --- | --- | --- |
| 13 µs | 9615 bps | 9600 | +0.16 % | inside |
| 1 µs | 125000 bps | 115200 | +8.5 % | outside |

The sign of the error is "one bit of the sender ÷ one bit of the receiver − 1" (the same direction as the testbench). If the receiver (Soft-FPGA) is at 125000 bps and the PC at 115200 bps,
one bit of the PC is 8.5 % longer (+8.5 %).

- **With periods in whole µs, neither 38400 bps nor 115200 bps falls in the range.** The 19200 bps of 13 µs with OS = 4 is the upper limit that can be reached at a standard speed
- 115200 bps needs OS × T = 8.68 µs. It could probably be made with a timer that sets T finer than 1 µs (the hardware clock of the PWM of 5-11), but
  then T is 2.17 µs (OS = 4), and whether the computation of one clock is shorter than that is measured in 5-9
- The sending side (the `uart_tx` of 7-1) uses N clocks per bit, and can go faster than the receiver with N = 4 (19231 bps), 2 (38462 bps) and 1 (76923 bps).
  However, there is a 2-clock gap after each character (7-7), and the smaller N is, the larger the share of the gap (with N = 4, one character is 42 clocks, 5 % slow)

## Instrument settings and procedure

Replace the `uart_rx` of the FIFO echo back of 7-10 with `uart_rx_os #(.OS(4))` and the `BAUD` of `uart_tx` with 19200, and put it on the Pico 2 (the clock stays at 13 µs).

| Step | What to do |
| --- | --- |
| 1 | set the UART of the AD3 Protocol to 19200 bps, 8N1, and send a 200-character string. Do the same characters come back on Receive? |
| 2 | read one bit of DIO1 (the echo) on Logic. It should be 52 µs (4 clocks) |
| 3 | raise and lower the Protocol Rate from 19200 and find where the echo breaks down. By calculation, it breaks if the sender is faster than 19231 ÷ 0.975 ≈ 19720 bps or slower than 19231 ÷ 1.0575 ≈ 18190 bps (from the range −2.50 to +5.75 %) |
| 4 | measure the lower limit of the clock period with the procedure of 5-9, and calculate the bps for OS = 4 at that period. If some period hits a standard speed (the table) within ±2 %, repeat 1–3 at that period |

Whether the Protocol Rate setting in 1 bps steps takes effect, and its accuracy, have not been measured (7-7).

## Values to check

Simulation values and calculated values. Not measured on hardware.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| one bit at OS = 4, 13 µs | 52 µs (19231 bps) | |
| error at which all 256 are received with OS = 4 | −2.50 to +5.75 % | |
| echo back of 200 characters at 19200 bps | 200 characters come back (expected) | |
| lower limit of the Soft-FPGA clock period (5-9) | (measure and fill in) | |
| upper limit of the standard bps reachable at that period | (measure and fill in) | |

## Verification by simulation

With Verilator 5.042, `sim/17-uart-rx-os.v` and `sim/17-uart-rx-os-tb.v` were run with OS = 16, 8 and 4.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, OS = 16, 8, 4) | 0 warnings | 0 | Agrees |
| range for OS = 16 | −4.25 to +5.50 % | same | Agrees |
| range for OS = 8 | −3.75 to +5.50 % | same | Agrees |
| range for OS = 4 | −2.50 to +5.75 % | same | Agrees |
| table of periods and baud rates | 1 ÷ (OS × T) | calculation | not applicable (arithmetic) |
| upper limit on hardware | to be measured | not run | not applicable |

## Sources

Original work. The form of the receiver follows the `uart_rx.v` of 7-2, the way of counting errors follows 7-6, and the way of setting the clock period follows 5-7 and 5-9.
