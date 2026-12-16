---
title: "Side note: how many bps the USB serial of the Tang Nano 20K carries — measuring the BL616 on hardware"
ja: f63abdd316cc39fa89caa15ad889c4fd42117458
---

# Side note: how many bps the USB serial of the Tang Nano 20K carries — measuring the BL616 on hardware

A side note to [8-26 Talking to the PC over the board's USB serial](../26-usb-uart.md). It is not an exercise, so it does not appear in the contents or the progress table.

How fast the `serialboot` of 8-27 (building an SoC with LiteX), which loads your own C over the USB serial, can be made is decided by the USB serial of the board (BL616). No upper limit was found in Sipeed's documents, so
test circuits were programmed into the FPGA and the limit was measured (2026-12-12, on the author's PC. The circuits and scripts are in [`06-fpga/08-fpga-board/26-uart-limit`](../../../../06-fpga/08-fpga-board/26-uart-limit)).

| Test | FPGA circuit | PC script | What to look at |
| --- | --- | --- | --- |
| PC → FPGA, one way | `sink` (counts the characters, their sum and the framing errors) | sends 200 000 random characters in a row | whether the count and the sum match |
| FPGA → PC, one way | `source` (sends a fixed sequence of 100 000 characters with no gaps) | receives and compares with the sequence | whether anything is missing or different |
| the shape of `serialboot` | `frame` (returns 1 character, the low 8 bits of the sum, for every 251 characters received) | sends 251 random characters and waits for the 1-character answer. 200 times | whether the answers match, and how many KB go through per second |
| echo | `wire` (a single wire, `txd = rxd`) | sends 64–256 characters at a time | whether the characters sent come back unchanged |

```bash
# bash on WSL2 (in 06-fpga/08-fpga-board/26-uart-limit. Example for 921 600 bps)
sh build.sh sink 921600   && python3 -I sink.py   /dev/ttyUSB1 921600 200000
sh build.sh source 921600 && python3 -I source.py /dev/ttyUSB1 921600
sh build.sh frame 921600  && python3 -I frame.py  /dev/ttyUSB1 921600 200
sh build.sh wire          && python3 -I echo.py   /dev/ttyUSB1 115200
```

The circuits divide 27 MHz in units of half a clock to make one bit (at 2 Mbps one bit is 13.5 clocks, which a whole number cannot give).

## Results

| Speed | PC → FPGA (200 000 characters) | FPGA → PC (100 000 characters), WSL2 | FPGA → PC, Windows | 251-character frame + 1-character answer, WSL2 |
| --- | --- | --- | --- | --- |
| 115 200 bps | all arrived | all arrived | all arrived | 9.8 KB/s |
| 230 400 bps | all arrived | all arrived | all arrived | 15.2 KB/s |
| 460 800 bps | all arrived | all arrived | **lost from character 73 155** | 20.9 KB/s |
| 921 600 bps | all arrived | all arrived (all 4 times) | **lost from character 41 240** | 41.9 KB/s |
| 1 000 000 bps | all arrived | **lost from about character 93 400** (all 4 times) | not tried | 41.9 KB/s |
| 1 500 000 bps | all arrived | **lost from character 65 118** | not tried | 41.9 KB/s |
| 2 000 000 bps | all arrived | **lost from character 51 205** | not tried | 41.8 KB/s |
| 3 000 000 bps | all arrived (on Windows too) | **lost from character 37 185** | **lost from character 18 392** | 41.8 KB/s |

- WSL2 is the path connected to Linux's `ftdi_sio` through usbipd-win; Windows is the path where Python (pyserial 3.5) opens the COM port (`COM7`) directly. Every cell is a single run unless noted
- **PC → FPGA did not lose a single character up to 3 Mbps.** This is the direction in which `serialboot` carries most of its data
- **FPGA → PC levels off at about 100 KB per second (WSL2) or about 35–40 KB per second (Windows) when the stream continues, and what exceeds that is lost.** The loss starts partway (the first 10 000 to 50 000 characters are correct). Probably the USB side cannot take the data in time and the buffer inside the BL616 overflows (the details have not been checked)
- **In the shape of `serialboot`, the speed levels off where one frame takes about 6 ms (WSL2).** Going above 921 600 bps leaves it at 41.9 KB/s, so nothing is gained. This is probably the wait until the 1-character answer reaches the PC. On Windows one frame takes 17 ms, and it was 14.8 KB/s at both 921 600 bps and 3 Mbps (a value that corresponds to 16 ms, the default latency of the FTDI driver)
- There were 0 wrong answers at every speed (200 frames × 8 speeds plus 2000 frames at 921 600 bps on WSL2, and 400 frames × 2 speeds on Windows)

## Values decided

| Use | Speed | Reason |
| --- | --- | --- |
| `serialboot` from WSL2 | 921 600 bps | the highest speed at which both directions pass without loss. The frame round trip also levels off here. 1 MB takes an estimated 25 seconds or so (about 4 times as fast as 115 200 bps) |
| `serialboot` from Windows | 230 400 bps | the highest speed at which FPGA → PC loses nothing. The frame round trip levels off at 17 ms, so a higher speed still gives only about 15 KB/s (about 70 seconds for 1 MB) |

- The estimated times come from the values of the `frame` test. The SFL of `litex_term` adds an address and a CRC to each frame, so the times will not be the same (**not measured with `litex_term`**)
- At 1 Mbps and above the sending of `serialboot` is still expected to get through, but when the BIOS puts out a long output (such as a large `mem_read` table), characters are lost on the PC side

## Sending and receiving at the same time drops characters

Sending 80 characters or more at once to `wire` (inside the FPGA there is only a single wire, `txd = rxd`) returned only the first 32 characters and the last 33.

| Characters sent at once | Characters returned |
| --- | --- |
| 64, 65 | all |
| 80, 96, 128, 129, 192, 256 | 65 (the first 32 + the last 33) |

- It is the same at 115 200 bps and 1 Mbps, and on WSL2 and Windows. The speed is not the cause: when the BL616 receives while it is sending, it drops received characters
- As the results table above shows, nothing is dropped when only one direction runs at a time. Uses that "send, then wait for the answer", such as `serialboot` and the BIOS terminal, are not affected
- When trying the echo of [8-26](../26-usb-uart.md) on the 20K, send at most 64 characters at a time

## When only the UART path stops

Once during the tests, programming (JTAG) still went through to `DONE`, but nothing came back over the UART (even after going back to the factory LiteX, it did not answer `ident`).
Unplugging the USB cable and plugging it in again fixed it.

- Before it stopped, a circuit whose transmit line (`txd`) was stuck at 0 had been programmed (0x00 was arriving at the PC without a break). Whether this was the trigger has not been isolated (it was seen once)
- On 2026-12-15 the same thing happened again after a circuit that kept sending 0x00 (the version of 8-26 without the automatic reset). Typing `reboot` in the BL616 terminal (15-9) also fixed it (USB disconnects once)
- If programming goes through but no characters come back, replug USB once before suspecting the circuit

## Tools and files

| File | Contents |
| --- | --- |
| `sink.v`, `source.v`, `frame.v`, `wire.v` | the test circuits (the top level is `top`). `DIV2` is the length of one bit (in half clocks) |
| `top.cst` | the 20K pins (clock 4, button 88, `rxd` 70, `txd` 69, LED 15) |
| `build.sh` | synthesis, place-and-route, bitstream and writing to SRAM. `NOLOAD=1` skips the writing |
| `sink.py`, `source.py`, `frame.py`, `echo.py` | the scripts on the PC side (Python 3 and pyserial). On Windows, write `COM7` or the like in place of `/dev/ttyUSB1` |

- The tools are the same as in 8-3 (Yosys, nextpnr-himbaechel and `gowin_pack` of OSS CAD Suite 2026-10-14, and openFPGALoader v1.1.1). The PC side uses pyserial 3.5
- The circuits are written to SRAM, so replugging USB brings the factory LiteX back
- To measure on Windows, program from WSL2 and then return the board to Windows with `usbipd detach --busid <BUSID>` (the contents of the FPGA stay as long as the power is on)

## Sources

Original work.

- UART pin numbers: [`platforms/sipeed_tang_nano_20k.py`](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/platforms/sipeed_tang_nano_20k.py) of litex-boards
- The frame size (251 characters) and the shape of the round trip: LiteX's [`tools/litex_term.py`](https://github.com/enjoy-digital/litex/blob/master/litex/tools/litex_term.py)
