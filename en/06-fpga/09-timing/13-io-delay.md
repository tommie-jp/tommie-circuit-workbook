---
book: fpga
chapter: 9
id: 9-13
title: Setup with an outside IC — input and output delays
tier: 200
source: 自作
board: BB
device: FPGA
ja: 3a34f55bc9aab882f5881550f815ea0558039583
---

# 9-13 Setup with an outside IC — input and output delays

> [!WARNING]
> **This exercise has not been built on hardware.** Synthesis, place-and-route and bitstream generation were run on a local PC, and **a model of the 74HC595 with assumed values**
> was run in Icarus Verilog. Programming and measurement with the AD3 were not done. The pin and wiring delays (2 ns, 3 ns) are chosen values,
> and the measured column of "Values to check" is left empty.

The windows (setup and hold) of 9-3 to 9-10 concern FFs **inside** the FPGA, and the tool checked them for you.
When a signal goes from an FPGA pin to **an outside IC**, the FF of that IC has a window too. The tool knows nothing about it
(as in 9-9, this tool does not accept `set_output_delay`). Read the numbers in the data sheet and **do the addition yourself**.

In this exercise the Tang Nano 20K sends 8 bits to a 74HC595 (an 8-bit shift register, 7-8) and at the same time reads back the previous 8 bits from QH' (pin 9) of the 74HC595.
Two things are checked with numbers: the window on the sending side (setup of SER) and the delay on the receiving side (SRCLK to QH').

## Overview

- The 74HC595 takes in SER (pin 14) on the rising edge of SRCLK (pin 11). SER must be stable from **the setup time before** the rising edge
- In the [SN74HC595 data sheet](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf) (SCLS041J), the SN74HC595 (−40–85 °C) column gives
  setup (SER before SRCLK↑) as 125 ns at V<sub>CC</sub> = 2 V and 25 ns at 4.5 V, and hold as 0 ns.
  **No 3.3 V value is listed**, so the estimate uses the slower 2 V value (rough guide)
- If SER and SRCLK **change on the same rising edge of the same clock**, SER and SRCLK change almost together at the 74HC595 input.
  Which arrives first is decided by the difference in pin and wiring delays (a few ns), and either way the window is broken
- The correct way is to **change SER on the falling edge of SRCLK** (SPI mode 0, 7-4). With SRCLK at 27 MHz divided by 16 (1.6875 MHz),
  there is half a period = 296.3 ns from the change of SER to the rising edge
- The returning QH' changes inside the 74HC595 t<sub>pd</sub> (up to 200 ns at 2 V) after the rising edge of SRCLK. The FPGA reads it on the next rising edge (592.6 ns later)

## Verilog

The full text is `sim/13-io-delay.v`. One bit is split into 16 clocks: SRCLK is L during 0–7 and H during 8–15. Only the key part is shown.

```verilog
// hc595_tx.v (excerpt)  EARLY = 1 is the correct way, 0 the bad example
            if (ph == 4'd0) begin
                srclk <= 1'b0;
                if (EARLY) ser <= sh[7];              // change on the falling edge: 296 ns until the rising edge
            end
            if (ph == 4'd8) begin
                srclk <= 1'b1;
                if (!EARLY) ser <= sh[7];             // bad example: changes at the same time as the rising edge
                rx <= {rx[6:0], qh};                  // QH' has had 592 ns since the previous rising edge
            end
```

After sending 8 bits, it sets RCLK (pin 12) H for just 296 ns to copy them to the 74HC595's output stage.
The top level `top_io` (`sim/13-io-delay-top.v`) sends 0xA5 and 0x3C alternately every 75.9 µs and shows the upper 6 bits of the value read back on the board's LEDs.
The pins are SER on IO27 (header position 08), SRCLK on IO74 (position 02), RCLK on IO77 (position 05) and QH' on IO73 (position 01, input). The constraints are in `sim/13-io-delay-20k.cst`.
IO75 (position 03) is not used, because on the board it goes to the boot selection (BOOT) of the BL616 (8-2). IO85 (position 04) is also avoided, because on the board it goes to the TF card slot.

## Testbench

`sim/13-io-delay-model.v` is a model of the 74HC595: when the window (setup 125 ns) is broken it makes the captured bit X, and it outputs QH' 200 ns late
(the 2 V values in the data sheet). The testbench `sim/13-io-delay-tb.v` sends 0xA5 then 0x3C, sets the pin and wiring delay of each line to 2 ns or 3 ns (assumed values), and compares 3 cases.

| Circuit | How it sends | SER delay | SRCLK delay |
| --- | --- | --- | --- |
| correct side | change on the falling edge (EARLY = 1) | 3 ns | 2 ns |
| bad side A | at the same time as the rising edge (EARLY = 0) | 3 ns (arrives 1 ns late) | 2 ns |
| bad side B | at the same time as the rising edge (EARLY = 0) | 2 ns (arrives 1 ns early) | 3 ns |

```bash
# bash on WSL2
iverilog -g2012 -Wall -o io.out hc595_tx.v hc595_model.v tb_io.v
vvp -n io.out
```

```text
correct side: Q = 3c, read back a5, window broken 0 times
bad side A: Q = 9e, read back 52, window broken 0 times
bad side B: Q = x0x111x0, window broken 10 times
correct side, minimum from SER to the SRCLK rising edge 295.3 ns
```

- The correct side got 0x3C, and the 0xA5 sent before came back from QH'. From SER to the rising edge is 296.3 ns minus the 1 ns wiring difference, 295.3 ns
- Bad side A does not break the window (SER changes **after** the rising edge, and hold 0 ns is kept), but every bit took in **the previous bit**.
  It became 0x9E, 0x3C shifted right by one with the previous 1 put in, and the readback became 0x52, 0xA5 shifted by one
- Bad side B broke setup on every bit where SER changed (10 out of 16 bits). In the model those bits became X. In a real IC they are undetermined, 0 or 1
- **The same circuit splits two ways, shifted or broken, on a 1 ns difference in wiring.** Neither can be seen in a simulation world with zero delay

## Synthesis and place-and-route

3 of the 4 steps for the 20K in 8-25 (`synth_gowin -family gw2a`, `--device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C`, `gowin_pack -d GW2A-18C`)
went through Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 (`--freq 27`) and gowin_pack (Apicula 0.37.dev29) from the OSS CAD Suite (programming not done).
LUT4 69, ALU 24, DFF 40, IOB 11. `Max frequency` is 323.00 MHz (PASS at 27.00 MHz).
**This number covers only paths inside the FPGA**; the delay from the pins to the 74HC595 is not included.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/13-io-delay-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 IO27, IO74, IO77 to the 74HC595, pin 9 back to IO73
parts:
  U1: tang-nano-20k 6,5.2 mirror
  QH: port 9.5,1.6
  G2: ground 3,4
  U2: ic 17,7 74HC595
  QH: port 20,9
  V1: vcc 17,3 3.3V
  G1: ground 17,12
  AD:
    type: device
    at: 8,13
    label: AD3
    pins: [DIO2, DIO0, DIO1, DIO3, GND]
    turn: mirror
  QH: port 10.5,15
  G3: ground 9.5,15.5
wires:
  - U1.IO73 -- 9.5,1.6
  - U1.IO27 -- 12,4.4 -- 12,6.5
  - 12,6.5 |- U2.SER
  - U1.IO74 -- 11.5,2 -- 11.5,7
  - 11.5,7 |- U2.SRCLK
  - U1.IO77 -- 11,3.2 -- 11,7.5
  - 11,7.5 |- U2.RCLK
  - U1.GND39 -| 3,4
  - U2.QH' |- 20,9
  - U2.VCC |- 17,3
  - U2.SRCLR |- 17.5,3
  - 17,3 -- 17.5,3
  - U2.GND |- 17,11
  - U2.OE |- 17.5,11
  - 17.5,11 -- 17,11 -- 17,12
  - AD.DIO2 -| 11,7.5
  - AD.DIO0 -| 11.5,7
  - AD.DIO1 -| 12,6.5
  - AD.DIO3 -| 10.5,15
  - AD.GND -| 9.5,15.5
style:
  pitch: 1.2
```

</details>

- In Fig. 1, the IO27 line crosses the IO74 and IO77 lines but is not connected to them (no dot). The same goes for the lines of DIO0–DIO2 of the AD3
- SRCLR (pin 10) of the 74HC595 is tied to 3.3 V so it never clears. OE (pin 13) is tied to GND so the outputs are always enabled (as in 7-18)

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Power and programming over USB-C |
| U2 | 74HC595 (SN74HC595N or similar, 16-pin DIP) | 1 | the outside IC. An 8-bit shift register |
| C1 | 0.1 µF (multilayer ceramic) | 1 | bypass capacitor for the 74HC595 supply |
| — | breadboard (full, 63 columns) | 1 | |
| — | jumper wires | 19 | 4 for signals, 9 for power and GND, 5 for the AD3, 1 to take the battery + to `5V` |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | power supply when running away from the PC (8-3) |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | Logic reads SRCLK, SER, RCLK, QH' |

The supply is **3.3 V** (the 3V3 of the Tang Nano 20K), not the book's default 5 V, so that no 5 V reaches the FPGA pins (0-3).
The supply voltage range of the 74HC595 in the data sheet is 2–6 V, so it runs at 3.3 V. Set the AD3 DIO to 3.3 V (0-4).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/13-io-delay-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Tang Nano 20K j10-j17 to the 74HC595, AD3 on row j
board: full
parts:
  U1: tang-nano-20k @ b10
  U2: dip16 @ e35 r180 74HC595
  C1: capacitor/ceramic h42 h44 100n
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO0, DIO2, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- a10 red [v-10, h100, v10]
  - a25 -- +t25 red
  - a11 -- -t11 black
  - +t63 -- +b63 red
  - -t63 -- -b63 black
  - j17 -- g40 yellow [v12, h10, v64, h280, v-146]
  - j11 -- i37 green [v12, h10, v80, h427, v-122]
  - j14 -- h38 orange [v12, h10, v72, h354, v-134]
  - j10 -- i35 blue [v12, h10, v88, h466, v-110]
  - j42 -- +b42 red
  - j36 -- +b36 red
  - j39 -- -b39 black
  - a35 -- -t35 black
  - j44 -- -b44 black
  - AD.DIO3 -- j35 blue
  - AD.DIO0 -- j37 green
  - AD.DIO2 -- j38 orange
  - AD.DIO1 -- j40 yellow
  - AD.GND -- -b46 black
notes:
  - text: + rail is 3V3 (74HC595 supply). Battery ~4.2 V goes via D1 straight to the 5V pin (a10), not the + rail
```

</details>

- The Tang Nano 20K plugs in at `@ b10` as in 8-3, leaving columns 1–9 on the left for the batteries and the diode. Columns 10, 11, 14 and 17 of the lower row (row j) are IO73, IO74, IO77, IO27. On the upper row, column 11 is GND (position 39) and column 25 is 3V3 (`3V3_25`)
- The board reaches column 29, so the 74HC595 straddles the gap as in 7-18, notch to the right, at `@ e35 r180`. The lower row has pin 9 QH' (column 35) to pin 16 VCC (column 42); column 35 of the upper row is pin 8 GND
- The signal wires leave row j of the Tang Nano 20K toward the bottom of the breadboard and come up on the 74HC595 side (QH' blue, SRCLK green, RCLK orange, SER yellow).
  The AD3 wires use the same colors and plug into row j on the 74HC595 side (columns 35, 37, 38, 40)
- C1 sits between VCC (column 42) and column 44, which is tied to GND (h42, h44). The signals are 1.6875 MHz, within the breadboard's range (3 MHz or less)
- The battery wiring follows the same idea as 8-3 (D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time), but **the + rail in this figure is 3.3 V from 3V3, so the battery's roughly 4.2 V must not mix with it**.
  The battery + goes into column 1 (`a1`), through D<sub>1</sub> (anode at `b1`, the striped cathode at `b5`), and from `a5` straight to `5V` (position 40, `a10`) with a red wire.
  This wire does not plug into the holes of the + rail
- **Whether the board runs when powered through the `5V` pin has not been checked** (8-3). Programming needs the USB-C cable

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin map and constraints file for the 9K (Fig. 4, Fig. 5)</summary>

On the 9K (8-2), plug the board in at `@ b10` on a full breadboard and put the 74HC595 at `@ e41 r180`. The circuit is the same as Fig. 1; only the pin numbers differ.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/13-io-delay-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 4 9K, IO39, IO37, IO36 to 74HC595, pin 9 to IO38
parts:
  U1: tang-nano-9k 6,6 mirror
  QH: port 9.5,1.6
  G2: ground 3,10
  U2: ic 17,7 74HC595
  QH: port 20,9
  V1: vcc 17,3 3.3V
  G1: ground 17,12
  AD:
    type: device
    at: 8,13
    label: AD3
    pins: [DIO2, DIO0, DIO1, DIO3, GND]
    turn: mirror
  QH: port 10.5,15
  G3: ground 9.5,15.5
wires:
  - U1.IO38 -- 9.5,1.6
  - U1.IO39 -- 12,2.8 -- 12,6.5
  - 12,6.5 |- U2.SER
  - U1.IO37 -- 11.5,2 -- 11.5,7
  - 11.5,7 |- U2.SRCLK
  - U1.IO36 -- 11,2.4 -- 11,7.5
  - 11,7.5 |- U2.RCLK
  - U1.GND -| 3,10
  - U2.QH' |- 20,9
  - U2.VCC |- 17,3
  - U2.SRCLR |- 17.5,3
  - 17,3 -- 17.5,3
  - U2.GND |- 17,11
  - U2.OE |- 17.5,11
  - 17.5,11 -- 17,11 -- 17,12
  - AD.DIO2 -| 11,7.5
  - AD.DIO0 -| 11.5,7
  - AD.DIO1 -| 12,6.5
  - AD.DIO3 -| 10.5,15
  - AD.GND -| 9.5,15.5
style:
  pitch: 1.2
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/13-io-delay-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 5 With the 9K, Tang Nano 9K j10-j13 to the 74HC595
board: full
parts:
  U1: tang-nano-9k @ b10
  U2: dip16 @ e41 r180 74HC595
  C1: capacitor/ceramic h48 h50 100n
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO0, DIO2, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- a27 red [v-60, h440, v60]
  - a33 -- +t33 red
  - a32 -- -t32 black
  - +t63 -- +b63 red
  - -t63 -- -b63 black
  - j13 -- g46 yellow [v12, h10, v64, h480, v-146]
  - j11 -- i43 green [v12, h10, v80, h547, v-122]
  - j12 -- h44 orange [v12, h10, v72, h514, v-134]
  - j10 -- i41 blue [v12, h10, v88, h586, v-110]
  - j48 -- +b48 red
  - j42 -- +b42 red
  - j45 -- -b45 black
  - a41 -- -t41 black
  - j50 -- -b50 black
  - AD.DIO3 -- j41 blue
  - AD.DIO0 -- j43 green
  - AD.DIO2 -- j44 orange
  - AD.DIO1 -- j46 yellow
  - AD.GND -- -b52 black
notes:
  - text: + rail is 3V3 (74HC595 supply). Battery ~4.2 V goes via D1 straight to the 5V pin (a27), not the + rail
```

</details>

- The Tang Nano 9K is inserted from column 10 (`@ b10`); columns 10–13 of the lower row (row j) are IO38, IO37, IO36, IO39. On the upper row, column 32 is GND and column 33 is 3V3
- The 74HC595 straddles the gap as in 7-18, notch to the right, at `@ e41 r180`. The lower row has pin 9 QH' (column 41) to pin 16 VCC (column 48); column 41 of the upper row is pin 8 GND
- The signal wires leave row j of the Tang Nano 9K toward the bottom of the breadboard and come up at columns 37–40 to the right of the board (QH' blue, SRCLK green, RCLK orange, SER yellow).
  The AD3 wires use the same colors and plug into row j on the 74HC595 side (columns 41, 43, 44, 46)
- C1 sits between VCC (column 48) and column 50, which is tied to GND (h48, h50)
- The battery + goes into column 1 (`a1`), through D<sub>1</sub> (anode at `c1`, the striped cathode at `c5`), and from `a5` straight to `5V` (position 31, `a27`) with a red wire.
  This wire passes over the + rail but does not plug into its holes

| Signal | 20K pin | 9K pin |
| --- | --- | --- |
| `clk` (the board's 27 MHz) | 4 | 52 (8-25) |
| `qh` (from QH' of the 74HC595, DIO3) | IO73 (position 01) | IO38 (position 01) |
| `srclk` (DIO0) | IO74 (position 02) | IO37 (position 02) |
| `rclk` (DIO2) | IO77 (position 05) | IO36 (position 03) |
| `ser` (DIO1) | IO27 (position 08) | IO39 (position 04) |
| `led_n[0]`–`led_n[5]` (the board's LEDs) | 15, 16, 17, 18, 19, 20 (8-25) | 10, 11, 13, 14, 15, 16 |
| 3V3 (supply of the 74HC595) | position 25 `3V3_25` (column 25) | position 25 (column 33) |

The 11 `IO_LOC` lines of the constraints file change. The file is `sim/13-io-delay.cst`.

```text
IO_LOC "clk" 52;
IO_LOC "qh" 38;
IO_LOC "ser" 39;
IO_LOC "srclk" 37;
IO_LOC "rclk" 36;
IO_LOC "led_n[0]" 10;
IO_LOC "led_n[1]" 11;
IO_LOC "led_n[2]" 13;
IO_LOC "led_n[3]" 14;
IO_LOC "led_n[4]" 15;
IO_LOC "led_n[5]" 16;
```

- Synthesis and place-and-route went through with the 3 steps of 8-4 (`synth_gowin`, `GW1NR-LV9QN88PC6/I5`, `gowin_pack -d GW1N-9C`).
  LUT4 69, ALU 24, DFF 40, IOB 11 are the same as on the 20K, and `Max frequency` is 145.07 MHz (323.00 MHz on the 20K). Programming not done
- The pin delays of the 9K are not necessarily the same as the 20K. The 2 ns and 3 ns of this exercise are chosen values; measure and write them in for either board
- **`IO79`–`IO86` in the right row are 1.8 V**, so they are not used for the wires of this exercise (0-3). IO36–IO39 are 3.3 V
- The board name for programming is `tangnano9k` (not run)

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0 (SRCLK), DIO1 (SER), DIO2 (RCLK), DIO3 (QH'). DIO at 3.3 V |
| Time base | 600 ns/div (6 µs window). One transfer (8 bits = 4.74 µs plus RCLK) fits |
| Sampling | 125 MS/s (8 ns per sample). 74 times the 1.6875 MHz of SRCLK |
| Trigger | rising edge of DIO0 (SRCLK). Put the left edge of the window at −500 ns to show the change of SER before sending |

## Expected Logic screen

The second transfer of the correct side in the testbench (0x3C sent, 0xA5 returned) is drawn with the first SRCLK rising edge at 0 (simulation values).
The QH' delay is the model's 200 ns (the 2 V maximum); a real IC at 3.3 V should be shorter.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/13-io-delay.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 SER 296 ns before SRCLK, QH returns 0xA5
device: ad3
time: 600ns/div
start: -500ns
sample: 125MHz
signals:
  SRCLK: dio0 edges -500ns=0 0s=1 296.3ns=0 592.6ns=1 888.9ns=0 1185.2ns=1 1481.5ns=0 1777.8ns=1 2074.1ns=0 2370.4ns=1 2666.7ns=0 2963ns=1 3259.3ns=0 3555.6ns=1 3852ns=0 4148.3ns=1 4407.5ns=0
  SER:   dio1 edges -500ns=1 -296.3ns=0 888.9ns=1 3259.3ns=0
  RCLK:  dio2 edges -500ns=0 4444.6ns=1 4740.9ns=0
  QH:    dio3 edges -500ns=1 202ns=0 794.6ns=1 1387.2ns=0 2572.4ns=1 3165ns=0 3757.6ns=1 4350.3ns=0
cursors: [-148ns, 148ns]
trigger: SRCLK rising at 0s
```

</details>

## Values to check

Simulation and calculated values. Measure and write in the measured column. The data sheet numbers are the 2 V and 4.5 V columns of the SN74HC595 (−40–85 °C) (there is no 3.3 V column).

| Item | Data sheet (2 V / 4.5 V) | This circuit | Where it came from |
| --- | --- | --- | --- |
| Setup (SER → SRCLK↑) | at least 125 / 25 ns | 296.3 ns (− wiring difference). ΔX = 296 ns in Fig. 3 | calculated value and simulation. **Measure and write it in** (8 ns steps) |
| Hold (SRCLK↑ → SER) | at least 0 / 0 ns | 296.3 ns (not changed until the next falling edge) | calculated value |
| SRCLK H and L width | at least 100 / 20 ns | 296.3 ns (only the H of the last bit is 259.3 ns) | simulation |
| SRCLK↑ → RCLK↑ | at least 94 / 19 ns | 296.3 ns (4148.3 ns → 4444.6 ns) | simulation |
| Clock frequency | at most 5 / 25 MHz | 1.6875 MHz | calculated value |
| QH' delay (SRCLK↑ → QH') | at most 200 / 40 ns | the FPGA reads it 592.6 ns later (margin 392 ns or more) | calculated value. **Measure and write it in** |
| Value read back | — | sending 0x3C returns 0xA5 | simulation. On hardware, watch the LEDs |

The table also shows that SRCLK could be faster. With the 2 V values the tightest is setup (half period ≥ 125 ns), allowing up to 4 MHz.
However, signals brought out to the breadboard must be 3 MHz or less (README). If you speed it up, do not go back to the bad example's design of "changing on the same rising edge".

## Verification by simulation

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (Verilator 5.042, `-Wall`, `top_io`) | 0 warnings | 0 (`-Wno-DECLFILENAME` added; the low 2 bits of `rx` and `busy`, which do not go to the LEDs, are wrapped in `lint_off`) | Agrees |
| testbench (Icarus Verilog 12.0, `-Wall`) | the 4 lines of the `text` block in the text | the same | Agrees |
| times in Fig. 3 | transitions of SRCLK, SER, RCLK, QH' | VCD values minus 5796.4 ns (rounded to 0.1 ns) | Agrees |
| 20K synthesis and place-and-route (`sim/13-io-delay-20k.cst`) | LUT4 69, ALU 24, DFF 40, IOB 11, 323.00 MHz | the same (PASS at 27.00 MHz. Run twice) | Agrees |
| 20K `gowin_pack -d GW2A-18C` | a bitstream is produced | the `.fs` was produced (4,618,824 bytes) | Agrees |
| 9K synthesis and place-and-route (`sim/13-io-delay.cst`) | LUT4 69, ALU 24, DFF 40, IOB 11, 145.07 MHz | the same | Agrees |
| 9K `gowin_pack` | a bitstream is produced | the `.fs` was produced | Agrees |
| data sheet numbers | as in the table | read the tables in 6.6 Timing Requirements and 6.7 of SCLS041J | Agrees |

Numbers not checked: the window and delay of the 74HC595 at 3.3 V (not in the data sheet; estimated with the 2 V values), the pin delays of the Tang Nano 20K and 9K, the waveforms on hardware.

## Sources

Original work. The window and delays of the 74HC595 are from the tables in 6.6 and 6.7 of the [SN74HC595 data sheet](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf) (Texas Instruments, SCLS041J, revised October 2021).
The pin order and how SRCLR and OE are tied are from 7-18.

See also: [Serial Peripheral Interface (Wikipedia)](https://en.wikipedia.org/wiki/Serial_Peripheral_Interface), [Icarus Verilog](https://steveicarus.github.io/iverilog/)
