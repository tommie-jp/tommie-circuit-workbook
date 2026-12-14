---
book: fpga
chapter: 8
id: 8-27
title: When the Tang Nano 20K arrives — check the factory behavior, the programmer, the 6 LEDs and the 2 buttons in turn
tier: 100
source: 自作
board: BB
device: FPGA
ja: cac71b4ff19399b5dfa8cc954cd114a730b28f5e
---

# 8-27 When the Tang Nano 20K arrives — check the factory behavior, the programmer, the 6 LEDs and the 2 buttons in turn

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passed Verilator lint, a simulation on a PC checked the LED order and the buttons,
> and synthesis, place-and-route and bitstream generation were run on a PC. The USB connection and FPGA detection (step 2) and programming the SRAM with the LED and button behavior (step 3) were done on hardware (2026-12-12). The measurement with Logic and running on batteries (step 4) have not been checked.
> The "Values to check" are calculated values and values from the documentation, not measured values.

When you buy a Tang Nano 20K, check **whether the board is broken** before putting your own circuit on it.
This is so that, if something does not work later, you can tell "my Verilog" from "the board". There are 4 checks, lightest first.

1. **Just connect USB** — whether the LEDs chase with the circuit loaded at the factory
2. **Find it from the PC** — whether the FPGA can be seen beyond the programmer (BL616)
3. **Program a self-test** — look at the oscillator, the 6 LEDs, the 2 buttons and the 6 header pins connected to the LEDs
4. **Unplug USB** — whether the board runs on batteries fed into the header's `5V`

How to install the tools is in 8-3, the meaning of the 4 steps from synthesis to programming in 8-4, and the commands for the 20K in 8-25.
HDMI, SDRAM, the RGB LED, the TF card and the speaker are not looked at in this exercise (the exercises of chapter 15 check them).
There is no scope figure (what we look at is 0 or 1 and the order, so it is a Logic figure). There is no schematic either (the only added parts are the batteries and D<sub>1</sub>, and Fig. 1 is enough).

The commands are typed in WSL2 (Ubuntu) on Windows 11. The first line of each command box says where to type it: `# bash on WSL2` or `# PowerShell on Windows`. On a Linux PC, type only the bash boxes and skip the PowerShell boxes.

## 1. Connect USB and look at the factory behavior

Connect it to the PC with a USB-C cable. For a board without pin headers, this check can be done even before inserting it into a breadboard.

- According to Sipeed's unboxing page, the factory circuit is LiteX (a small computer built inside the FPGA. "What LiteX is" below), and **the LEDs chase when the power is turned on**
- According to the same page, a serial port appears on the PC, and opening it at 115 200 bps shows the LiteX terminal. Typing `leds 62` lights only 1 LED. Getting as far as the terminal was also checked here ("Example: VS Code's Serial Monitor…" below)
- If the LEDs do not chase, change the cable (is it charge-only?) and the USB port. A board whose flash has been rewritten does not chase, so go on to step 2

### What LiteX is

[LiteX](https://github.com/enjoy-digital/litex) is an open-source tool (BSD-2-Clause) that assembles a small computer (SoC) inside the FPGA from a CPU, memory, a UART, timers and so on.

- When the board (pins, clock) and the contents of the SoC are written in Python, LiteX makes the Verilog and the constraints file, calls the synthesis tools, and even builds the BIOS that runs on the CPU
- The factory circuit of the 20K is built from the 20K definition that comes with LiteX (in Sipeed's instructions, one command line after installing a RISC-V compiler). This definition contains a circuit that chases the 6 LEDs in turn (`LedChaser`). This circuit is why the LEDs chase in step 1
- The terminal belongs to the BIOS. `leds` is a command that writes a value to the LED register, and 62 is 111110 in binary. The LEDs light at 0, so only 1 lights (read from the LiteX source, not seen on hardware)
- The model that boots Linux in 13-2 also uses the same LiteX UART and timer
- Installing LiteX on a PC, building an SoC yourself, and running your own C on a simulation that needs no board (`litex_sim`) were done in the [side note: building an SoC yourself with LiteX (in Japanese)](../../../06-fpga/08-fpga-board/27-litex/README.md)

## 2. Find the FPGA from the PC

```bash
# bash on WSL2
lsusb | grep 0403:6010
openFPGALoader -b tangnano20k --detect
```

- openFPGALoader treats the 20K's programmer as `ft2232` (USB ID `0403:6010`) (the tables of `--list-boards` and `--list-cables`). If the 1st line shows that ID, the PC sees the programmer
- `--detect` reads the FPGA's part number (IDCODE) through the programmer. The 20K's FPGA is `0x0000081b`, and if the name `GW2A(R)-18(C)` appears, it reaches the FPGA (the table of `--list-fpga`). On the PC here (openFPGALoader v1.1.1) the following lines appeared (2026-12-12)

  ```text
  Jtag frequency : requested 6.00MHz    -> real 6.00MHz
  index 0:
      idcode 0x81b
      manufacturer Gowin
      family GW2A
      model  GW2A(R)-18(C)
      irlength 8
  ```

- If it appears in `lsusb` but `--detect` stops with `unable to open ftdi device: -4 (usb_open() failed)`, the udev rules are not installed (an ordinary user cannot open the programmer). Install `99-openfpgaloader.rules` from the openFPGALoader repository and reload the rules. The user must be in the `plugdev` group (see with `id`)

  ```bash
  # bash on WSL2
  sudo cp 99-openfpgaloader.rules /etc/udev/rules.d/
  sudo udevadm control --reload-rules && sudo udevadm trigger
  ```

- If it is not found, suspect the udev rules and, on WSL2, the usbipd settings (8-3). If that fails, try updating the programmer's firmware as on Sipeed's page

### When nothing appears in `lsusb` on WSL2

WSL2 does not see Windows USB devices by itself. usbipd-win on the Windows side hands the devices to WSL2 one by one.

1. In PowerShell on Windows, type the following and look for the line of `0403:6010` (`USB Serial Converter A, USB Serial Converter B`). If there is no such line, Windows does not see the board either. Change the cable (is it charge-only?) and the USB port

   ```powershell
   # PowerShell on Windows
   usbipd list
   ```

2. Share it with the `BUSID` of that line (e.g. `2-11`. It changes with the port used). Type this in **an administrator PowerShell**, only the first time. `STATE` becomes `Shared`

   ```powershell
   # PowerShell on Windows (run as administrator)
   usbipd bind --busid 2-11
   ```

3. In an ordinary PowerShell (not administrator), attach it to WSL2

   ```powershell
   # PowerShell on Windows
   usbipd attach --wsl --busid 2-11
   ```

4. In bash on WSL2, type the following. It is fine if the line `Future Technology Devices International, Ltd FT2232C/D/H Dual UART/FIFO IC` appears

   ```bash
   # bash on WSL2
   lsusb | grep 0403:6010
   ```

- **Replugging releases the `attach`** (`bind` remains). If you replug for each programming, keep `usbipd attach --wsl --busid 2-11 --auto-attach` open in PowerShell on Windows. From bash on WSL2, `sh sim/27-usb-attach.sh` does the same (it finds the BUSID from the line of `0403:6010`. Stop it with Ctrl+C)
- While it is attached, Windows cannot see it. When programming with the Windows version of the Gowin IDE, type `usbipd detach --busid 2-11` in PowerShell on Windows to give it back
- On 2026-12-12, steps 1 to 4 were done on the author's PC (usbipd-win, WSL2 with Ubuntu 24.04), and the line above was seen in `lsusb`

### Finding the serial port (`/dev/ttyUSB*`)

After the `attach`, Linux's `ftdi_sio` driver sees the programmer as the 2 ports of an FT2232 and makes 2 serial ports.
The one connected to the FPGA UART (8-26) is **the 2nd (`if01`)**, and the 1st (`if00`) is the programming (JTAG) port.

```bash
# bash on WSL2
ls -l /dev/serial/by-id/
```

On the PC here the following lines appeared (2026-12-12). `2025030317` is a per-board number and changes with the board.

```text
usb-SIPEED_USB_Debugger_2025030317-if00-port0 -> ../../ttyUSB0
usb-SIPEED_USB_Debugger_2025030317-if01-port0 -> ../../ttyUSB1
```

| Port | End of the by-id name | Use |
| --- | --- | --- |
| `/dev/ttyUSB0` | `-if00-port0` | Programming (JTAG). Used by openFPGALoader. Do not open it in a terminal |
| `/dev/ttyUSB1` | `-if01-port0` | The FPGA UART. This is the one to open in a terminal (`miniterm` and so on) |

- The `ttyUSB` number changes if another USB serial device was connected first or after replugging. To open it by a fixed name, use `/dev/serial/by-id/usb-SIPEED_USB_Debugger_…-if01-port0`
- If there is no `/dev/serial/by-id/` and no `ttyUSB` appears, the `attach` has not been done yet (3 above). If it appears in `lsusb` but no `ttyUSB` appears, look for the line `FTDI USB Serial Device converter now attached to ttyUSB…` with `dmesg | tail`
- The port is owned by `root:plugdev` (read and write up to the group). If the user is in the `plugdev` or `dialout` group (see with `id`), it can be opened without `sudo`

### Example: opening the factory LiteX terminal with VS Code's Serial Monitor

The LiteX terminal of step 1 can also be opened with the VS Code extension [Serial Monitor](https://marketplace.visualstudio.com/items?itemName=ms-vscode.vscode-serial-monitor) (Microsoft).
Installed in VS Code connected to WSL2, it shows a "Serial Monitor" tab in the bottom panel. Choose as follows there and press "Start Monitoring".

| Field | Value to choose |
| --- | --- |
| Monitor Mode | Serial |
| View Mode | Text |
| Port | `/dev/ttyUSB1 - SIPEED` (`ttyUSB0` is the JTAG port, so do not choose it) |
| Baud rate | 115200 |
| Line ending | CRLF |

When it is open and you press Enter, the `litex>` prompt appears. Typing `help` in the bottom field and sending it returns the list of BIOS commands.
On the PC here (a 20K as shipped) it was as follows (2026-12-12).

```text
---- Opened the serial port /dev/ttyUSB1 ----
---- Sent utf8 encoded message: "help\r\n" ----
help

LiteX BIOS, available commands:

leds                     - Set Leds value
buttons                  - Get Buttons value
flush_l2_cache           - Flush L2 cache
flush_cpu_dcache         - Flush CPU data cache
crc                      - Compute CRC32 of a part of the address space
ident                    - Identifier of the system
help                     - Print this help

serialboot               - Boot from Serial (SFL)
reboot                   - Reboot
boot                     - Boot from Memory

mem_cmp                  - Compare memory content
mem_speed                - Test memory speed
mem_test                 - Test memory access
mem_copy                 - Copy address space
mem_write                - Write address space
mem_read                 - Read address space
mem_list                 - List available memory regions

sdram_mr_write           - Write SDRAM Mode Register
sdram_test               - Test SDRAM
sdram_init               - Initialize SDRAM (Init + Calibration)


litex>
litex>
```

- The list has `leds` and `buttons`, so the `leds 62` of step 1 (light only 1 LED) can be typed from this terminal. `buttons` reads the state of the 2 buttons
- The 3 `sdram_` commands handle the SDRAM inside the package of the 20K's FPGA
- If the list appears, the round trip PC → USB serial (`ttyUSB1`) → LiteX inside the FPGA → PC works. The echo of 8-26 uses the same port
- If no characters come back at all, check that Port is not `ttyUSB0` and that Baud rate is 115200. A board whose flash has been rewritten has no LiteX, so nothing comes back. If it is none of these, replug USB ("When only the UART path stops" in the [side note (in Japanese)](../../../06-fpga/08-fpga-board/27-uart-limit/README.md))

- `serialboot` in the list is a command that sends C built on the PC over the USB serial into main memory and runs it. How it works (with a figure) and how to type it are in "How `serialboot` works" in the [side note: building an SoC yourself with LiteX (in Japanese)](../../../06-fpga/08-fpga-board/27-litex/README.md). **On a real 20K, no C of our own has been loaded yet**
- Memory commands such as `mem_test` can test whether the FPGA, the SDRAM in the package and the USB serial work together. The result here (`mem_test` of the 8 MiB SDRAM gave `Memtest OK`) and how to type it are in the [side note: testing the board with the factory LiteX terminal (in Japanese)](../../../06-fpga/08-fpga-board/27-litex-bios/README.md)

## 3. Program a self-test

It lights the 6 LEDs one at a time in turn every 0.5 seconds. While button S1 is held, all 6 light, and while S2 is held, all 6 go out.

```verilog
// Self-test for when the Tang Nano 20K arrives. Lights the board's 6 LEDs one at a time in turn every 0.5 seconds; the 2 buttons light all or turn all off
module top #(
    parameter STEP = 13_500_000        // clocks to keep one LED lit (0.5 s at 27 MHz. 3 s per round of 6)
) (
    input        clk,                  // pin 4. The board's 27 MHz
    input        s1,                   // pin 88. Button S1 (1 when pressed). All 6 light while held
    input        s2,                   // pin 87. Button S2 (1 when pressed). All 6 go out while held
    output [5:0] led_n                 // pins 15 to 20. Board LEDs (lit by 0)
);
    localparam integer W = $clog2(STEP);
    reg [W-1:0] cnt;
    reg [2:0]   pos;                   // 0 to 5. Which LED to light now

    initial begin                      // no reset. The values right after programming are set here
        cnt = {W{1'b0}};
        pos = 3'd0;
    end

    always @(posedge clk)
        if (cnt == STEP[W-1:0] - 1'b1) begin
            cnt <= {W{1'b0}};
            pos <= (pos >= 3'd5) ? 3'd0 : pos + 3'd1;   // returns to 0 even if it starts at 6 or 7
        end else
            cnt <= cnt + 1'b1;

    wire [5:0] walk = 6'b000001 << pos;                  // only one 1
    wire [5:0] led  = s1 ? 6'b111111 : s2 ? 6'b000000 : walk;

    assign led_n = ~led;
endmodule
```

- The buttons are not used for reset, so **the LEDs run without pressing a button**
- One LED is 0.5 s and one round 3.000 s. If 10 rounds timed with a watch take 30 s, the 27 MHz oscillator is working

The constraints file `top.cst` (the numbers are the same as in Sipeed's example. The buttons are `PULL_MODE=DOWN` as in 8-25).

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "s1" 88;
IO_PORT "s1" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "s2" 87;
IO_PORT "s2" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "led_n[0]" 15;
IO_PORT "led_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 16;
IO_PORT "led_n[1]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[2]" 17;
IO_PORT "led_n[2]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[3]" 18;
IO_PORT "led_n[3]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[4]" 19;
IO_PORT "led_n[4]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[5]" 20;
IO_PORT "led_n[5]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

Synthesis through programming can be done with the single script `sim/27-build.sh`. The Verilog and constraints above are copied in `sim/` (`27-tang-nano-20k-first-test-top.v`, `27-tang-nano-20k-first-test.cst`).

```bash
# bash on WSL2 (in this exercise's folder 06-fpga/08-fpga-board)
sh sim/27-build.sh                    # synthesis, place-and-route, bitstream and programming
NOLOAD=1 sh sim/27-build.sh           # with no board, stop after making top.fs
sh sim/27-build.sh top.v top.cst      # use your own edited top.v and top.cst
```

- It first prints the tool versions (Yosys, nextpnr-himbaechel, Apicula of gowin_pack, openFPGALoader). When writing down results, write the versions too
- The products (`top.json`, `pnr.json`, `top.fs`) go to `/tmp/build-8-27` (can be changed with `OUT=…`)
- It stops if a tool is not found. Add the `bin` of OSS CAD Suite to `PATH` (0-10)

Inside, the script types the following 4 steps in order. Typing them by hand is the same.

```bash
# contents of 27-build.sh (excerpt. In the folder holding top.v and top.cst)
yosys -p "read_verilog top.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

On 2026-12-12, this was run through the last line on the author's PC (WSL2, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63, gowin_pack (Apicula 0.35.dev3) of OSS CAD Suite 2026-10-14, openFPGALoader v1.1.1), and `Done` appeared after `Load SRAM ... 100.00%`. The script `sim/27-build.sh` also got through programming on the same day. This writes to the SRAM inside the FPGA (8-12). **The flash is not rewritten, so turning the power off and on returns to the factory LiteX.**
The place-and-route result was LUT4 58 / 20,736, DFF 27, IOB 9, the estimated maximum frequency 292.57 MHz, and `top.fs` 4,618,782 bytes.

The following lines appear along the way, but neither is an error.

- 55 lines from `Info: Cell O_sdram_clk not found` to `IO_sdram_dq[31]`: the package of the 20K's FPGA contains SDRAM, and nextpnr tries to apply the fixed placement of its pins. This circuit does not use the SDRAM, so it only reports that there is no part with that name (`Info` lines)
- `UserWarning: Numpy is not available` from `gowin_pack` (also `Msgspec` and `fastcrc`): a notice that the Python inside OSS CAD Suite lacks the parts that make it faster. The contents of `top.fs` do not change (the same 4,618,782 bytes).
  To silence it, install the 3 into the Python (3.11) inside OSS CAD Suite. `pip3` is in `py3bin`, not `bin` (it is not found with the `PATH` that adds `bin`).
  After replacing OSS CAD Suite with a newer dated version, install them again

  ```bash
  # bash on WSL2
  ~/tools/oss-cad-suite/py3bin/pip3 install numpy msgspec fastcrc
  NOLOAD=1 sh sim/27-build.sh 2>&1 | sed -n '/== 3/,$p'    # gone if no UserWarning appears under == 3
  ```

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/27-tang-nano-20k-first-test.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 1 Batteries and the AD3 Logic on the Tang Nano 20K
board: full
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, GND]
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - AD.DIO0 -- j15 yellow
  - AD.DIO1 -- j16 green
  - AD.DIO2 -- j24 blue
  - AD.DIO3 -- j25 orange
  - AD.DIO4 -- j26 purple
  - AD.DIO5 -- j27 brown
  - AD.GND -- j29 black
expect:
  - match: (FPGA
    why: This circuit lights the board LEDs; the AD3 DIO only reads the same signals as inputs, so nothing conflicts
```

</details>

- The board is inserted from column 10. The LED pins line up on the lower row as `IO15` `IO16` (columns 15 and 16) and `IO17` `IO20` `IO19` `IO18` (columns 24 to 27. Not in number order)
- Connect DIO0 to DIO5 of the AD3 in this order from the left so the wires do not cross, and connect GND to `GND` (column 29).
  **DIO3 is `led_n[5]` and DIO5 is `led_n[3]`, swapped**, so in Logic name the lines and reorder them. Set the AD3's DIO to 3.3 V (0-4).
  **If 0 and 1 can be read here, the soldering of these 6 header pins and `GND` is checked too**
- The battery + goes into column 1, and through the Schottky diode D<sub>1</sub> (1N5819. `c1` is the anode, the band side is `c5`) to the upper + rail.
  Connect the board's `5V` (column 10) to the + rail and `GND` (column 11) to the − rail
- D<sub>1</sub> stops the USB 5 V from flowing into the batteries when USB and the batteries are connected at the same time (the same idea as 01-circuits 11-11).
  What reaches `5V` is about 4.2 V (the batteries' 4.5 V − about 0.3 V. Calculated value)
- Without batteries, leave out the batteries and D<sub>1</sub> and go as far as step 3

## Instrument settings

| Item | Setting |
| --- | --- |
| Logic | Enable DIO0 to DIO5. Names: DIO0 to 2 are `led_n0` to `2`, DIO5, 4, 3 are `led_n3`, `4`, `5`. The DIO is 3.3 V. Share GND (0-4) |
| Time base | 500 ms/div (5 s window). 500 ms before the trigger |
| Sampling | 1 kS/s (changes every 0.5 s) |
| Trigger | falling edge of DIO0 (the moment the 1st LED lights) |

## Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/27-tang-nano-20k-first-test.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 0 (lit) walks led_n[0] to [5], 0.5 s each, 3 s round
device: ad3
time: 500ms/div
start: -500ms
sample: 1kHz
signals:
  led_n0: dio0 edges -500ms=1 0s=0 500ms=1 3000ms=0 3500ms=1
  led_n1: dio1 edges -500ms=1 500ms=0 1000ms=1 3500ms=0 4000ms=1
  led_n2: dio2 edges -500ms=1 1000ms=0 1500ms=1 4000ms=0
  led_n3: dio5 edges -500ms=1 1500ms=0 2000ms=1
  led_n4: dio4 edges -500ms=1 2000ms=0 2500ms=1
  led_n5: dio3 edges -500ms=0 0s=1 2500ms=0 3000ms=1
cursors: [250ms, 3250ms]
trigger: led_n0 falling at 0s
```

</details>

The two cursors are placed in the middle of the 0 of `led_n[0]`, one round apart. ΔX (delta X) is one round of 3.000 s.
If a line never goes to 0, suspect the soldering of that pin's header.

## 4. Unplug USB and run on batteries

With Fig. 1 as it is, unplug the USB cable.

- If the LEDs keep chasing, the board is running on the batteries fed into the `5V` pin (the SRAM contents remain as long as the power is not cut)
- Removing the batteries too and reconnecting them erases the SRAM and returns to the factory LiteX (the same chasing as in step 1)
- **Whether power can be fed from the `5V` pin, whether the board's internal supplies come up at about 4.2 V, and whether USB and the batteries may be connected at the same time have not been checked** (the board's schematic has not been read. Chapter 15 uses the same wiring, so check it here first).
  If it stops when USB is unplugged, change to 4 NiMH cells (4.8 V) or power it from USB-C

## Values to check

Calculated values and values from the documentation. What was seen on hardware is step 2 and the 3 rows of step 3 checked by eye (2026-12-12).

| Step | Item | Value to check | Hardware (look and write) |
| --- | --- | --- | --- |
| 1 | Right after connecting USB | The LEDs chase (Sipeed's unboxing page) | |
| 2 | `lsusb` | The line of `0403:6010` appears | Appeared (2026-12-12) |
| 2 | `--detect` | `GW2A(R)-18(C)` (IDCODE `0x0000081b`) | `GW2A(R)-18(C)`, `idcode 0x81b` (2026-12-12) |
| 3 | LEDs | Light one at a time in turn. 0.500 s each, 3.000 s per round (30 s for 10 rounds) | Lit one at a time in turn (seen by eye. The time was not measured with Logic) |
| 3 | While S1 is held | All 6 light | Lit |
| 3 | While S2 is held | All 6 go out | Went out |
| 3 | Logic | Fig. 2. `led_n0` to `led_n5` are 0 for 0.5 s each in turn, ΔX = 3.000 s | |
| 4 | Unplug USB | The LEDs keep chasing | |
| 4 | Reconnect the batteries too | Returns to the factory chasing | |

- Whether the LEDs light in the order of their placement has not been checked. Even if the order jumps, it is fine if each of the 6 lights once
- If all 6 stay lit, S1 is stuck at 1; if all stay off, S2 is (the button polarity is reversed or it is faulty. The basis for reading the polarity as "1 when pressed" is in 8-25). When all stay off, also suspect a failed programming. If pressing changes nothing, the buttons are probably wired to pull to GND

## Verification by simulation

`sim/27-tang-nano-20k-first-test-top.v`, `sim/27-tang-nano-20k-first-test.cst` and `sim/27-tang-nano-20k-first-test-tb.v` were run through Verilator 5.053 (lint), Icarus Verilog 14.0 (test), Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3).
The place-and-route and `gowin_pack` rows were rerun on 2026-12-12 with `NOLOAD=1 sh sim/27-build.sh` and gave the same numbers
(a test that runs 4.6 s at 27 MHz and presses S1 from 3.2 s and S2 from 3.7 s for 0.2 s each).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 0 warnings | 0 | Agrees |
| LED order | one at a time from `led_n[0]` to `[5]` | 111110 → 111101 → … → 011111 → 111110 | Agrees |
| Time per LED, per round | 0.500 s, 3.000 s | every 0.500013 s, 3.000078 s (from rounding the half period of the test clock) | Agrees |
| While S1 is held | all 6 light | 000000 at 3.2 to 3.4 s | Agrees |
| While S2 is held | all 6 go out | 111111 at 3.7 to 3.9 s | Agrees |
| Place-and-route | LUT4 58, DFF 27, IOB 9, 292.57 MHz | same (the frequency changes with the tool version) | Agrees |
| `gowin_pack` | 4,618,782 bytes | 4,618,782 bytes | Agrees |

The IDs and names of step 2 were seen in the tables of openFPGALoader v1.1.1. Step 2 (`lsusb` and `--detect`) and step 3 (programming, LEDs, S1, S2) were done on hardware on 2026-12-12. Not checked: step 1 (factory behavior), the Logic measurement of step 3, and step 4 (batteries).

## Sources

Original work.

- Factory LiteX, LEDs chasing at power-on, the 115 200 bps terminal and the `leds` command: Sipeed's [Tang Nano 20K Unbox](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html).
  The LiteX source is [litex of TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/tree/main/litex) (how to build is in `how_to_build.md`)
- What LiteX is: [the LiteX README](https://github.com/enjoy-digital/litex). The 20K definition is litex-boards'
  [`targets/sipeed_tang_nano_20k.py`](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py),
  the `leds` command is [`bios/cmds/cmd_bios.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/cmds/cmd_bios.c),
  and the LED polarity is [`cores/led.py`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/cores/led.py)
- Board specifications (BL616, LEDs light at 0, 2 buttons): Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- Pin numbers: [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example)'s
  [`led/blink_leds/src/blink_leds.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/led/blink_leds/src/blink_leds.cst) (clock, LEDs) and
  [`hdmi/src/hdmi.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/hdmi/src/hdmi.cst) (buttons)
- Programmer handling and IDCODE: `--list-boards`, `--list-cables` and `--list-fpga` of [openFPGALoader](https://github.com/trabucayre/openFPGALoader)
- Commands for the 20K: `examples/Makefile` of [Apicula](https://github.com/YosysHQ/apicula)
