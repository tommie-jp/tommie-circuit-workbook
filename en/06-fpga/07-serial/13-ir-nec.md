---
book: fpga
chapter: 7
id: 7-13
title: Receiving an Infrared Remote Control
tier: 200
source: 自作
board: BB
device: PICO
ja: 9bf777baaed9a7fe0cdf091bd5aa0980f1d4d270
---

# 7-13 Receiving an Infrared Remote Control

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation
> made it read 8 kinds of waveform imitating the output of the receiver module. Writing to the Pico 2 and measuring with the receiver module and the AD3 have not been done.
> The "Values to check" are simulation values and calculated values.

TV and air conditioner remote controls blink infrared light at 38 kHz and send values by the lengths of "the time it blinks" and "the time it is off".
On the receiving side, the **receiver module** (such as the TSOP38438) extracts the 38 kHz blinking and **drives its output to 0 only while the light is blinking** (active low).
In this exercise the Soft-FPGA counts how long each 0 and each 1 lasts in the receiver module's output and reads the **NEC format**, widely used in Japan.

Like the WS2812 of 7-12, it is a method that "represents a value by a length of time", but this is the **receiving side**, and the lengths are long, 0.56 ms (milliseconds).
A 13 µs (microsecond) clock can count it 43 times, so the Soft-FPGA on the Pico 2 reads it easily.

## NEC format

The shape as seen at the output (0 = light is arriving).

| Part | Length of 0 | Length of 1 | Clocks of 13 µs (window to tell apart) |
| --- | --- | --- | --- |
| leader | 9 ms | 4.5 ms | 0: 692 (615–769), 1: 346 (308–385) |
| bit 0 | 0.5625 ms | 0.5625 ms | 0: 43 (23–62), 1: 43 (23–62) |
| bit 1 | 0.5625 ms | 1.6875 ms | 1: 130 (100–154) |
| last | 0.5625 ms | — | one after the 32 bits |
| repeat | 9 ms | 2.25 ms, followed by 0 for 0.5625 ms | 1: 173 (154–192) |

- The 32 bits are 4 bytes, **address, inverted address, command, inverted command**, each sent least significant bit first. Errors are found by checking against the inverted copies
- When a button is held down, a repeat comes about every 110 ms (meaning the same button is still pressed)
- The windows are about ±10–20 % of the standard lengths (a decision of this exercise). They allow for the error of the remote's resonator and for the receiver module changing the length of the 0 (±5 cycles = ±132 µs in the datasheet)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/13-ir-nec.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Receiver OUT to GP14, GP15 toggles on each good read
parts:
  MCU: pico2 5,7 mirror
  V33: vcc 2,4.2 3.3V
  IR: port 8,10.6
  LED: port 8,11
  G1: ground 9.5,10.2
  U2:
    type: device
    at: 15,7
    label: TSOP38438
    pins: [VS, OUT, GND]
  V33: vcc 12,6 3.3V
  IR: port 12,7
  G2: ground 12,8.4
  AD:
    type: device
    at: 15,11
    label: AD3
    pins: [DIO0, DIO1, GND]
  IR: port 12,10.58
  LED: port 12,11
  G3: ground 12,12.4
wires:
  - MCU.3V3 -| 2,4.2
  - MCU.GP14 |- 8,10.6
  - MCU.GP15 |- 8,11
  - MCU.GND18 -- 9.5,10.2
  - U2.VS -| 12,6
  - U2.OUT |- 12,7
  - U2.GND -| 12,8.4
  - AD.DIO0 |- 12,10.58
  - AD.DIO1 |- 12,11
  - AD.GND -| 12,12.4
style:
  pitch: 1.2
  grid: on
```

</details>

- Terminals with the same name are connected (drawn the same way as 6-2). The receiver module is the TSOP38438 (Vishay, 38 kHz, pin 1 OUT, pin 2 GND, pin 3 VS)
- Power is the 3V3 of the Pico 2. The TSOP38438 runs at 2.0–5.5 V, and the 1 of its output is pulled up to VS by an internal 30 kΩ, so with a 3.3 V supply it can go straight into GP14
- GP15 is an output that toggles each time a frame is read (the same goes to the LED on the Pico 2 board, GP25). The AD3 reads the OUT of the receiver module on DIO0 and GP15 on DIO1

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | runs the Soft-FPGA. Powered from USB |
| U2 | TSOP38438 (Vishay, 38 kHz receiver module) | 1 | receives infrared and turns it into 0 and 1 |
| — | an NEC-format remote control | 1 | a remote from a TV or similar at hand. It cannot be read unless it is NEC |
| — | breadboard (half, 30 columns) | 1 | |
| — | jumper wires | about 9 | |
| AD | Analog Discovery 3 | 1 | reads OUT and GP15 with Logic |

- The supply is **3.3 V** (the Pico 2 pins, 0-3), not the book's default of 5 V. If the receiver module ran at 5 V, the 1 of its output would be 5 V and could not go into GP14
- The datasheet recommends adding a resistor and capacitor to VS when the supply has strong ripple. This exercise connects it with short wires from the 3V3 of the Pico 2 and leaves them out
- Without an NEC-format remote, you can also try it by making the waveform of Fig. 3 on a DIO with Patterns of the AD3, removing the receiver module, and feeding it into GP14

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/breadboard/13-ir-nec.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 TSOP38438 in columns 26-28, OUT (26) to GP14 (23)
board: half
parts:
  MCU: pico2 @ h5
  U2: sip3 @ f26 TSOP38438
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO1, DIO0]
wires:
  - a9 -- +t9 red
  - +t30 -- +b30 red
  - j22 -- -b22 black
  - i23 -- i26 yellow
  - j27 -- -b27 black
  - j28 -- +b28 red
  - AD.GND -- -b20 black
  - AD.DIO1 -- j24 green
  - AD.DIO0 -- j26 yellow
```

</details>

- `pico2 @ h5` is the same orientation as 0-4. The TSOP38438 goes into f26–f28 with its round lens facing toward you (outward). Column 26 is OUT, column 27 GND and column 28 VS
- The yellow wire goes from OUT (i26) to GP14 (pin 19, i23). DIO0 of the AD3 is also on the OUT column (j26), and DIO1 on GP15 (pin 20, j24)
- From 3V3 (pin 36, column 9) to the top + rail, and at column 30 to the bottom + rail. VS goes to the bottom + rail, and GND (pin 18, column 22) and the GND of the TSOP to the bottom − rail
- The signals are several ms long, within the range of the breadboard (3 MHz or below)

## Verilog

The whole is `sim/13-ir-nec.v`. The parts that count the lengths of 0 and 1, and that read a bit when a 1 ends, are shown.

```verilog
            if (ir != ir_d) begin
                len <= 10'd1;                                   // count again on a change
                if (ir) begin                                   // a 0 (light) ended: len is the length of the 0
                    ...
                end else begin                                  // a 1 (no light) ended: len is the length of the 1
                    case (state)
                        S_DATA:
                            if (in(len, BIT_LO, BIT_HI) || in(len, ONE_LO, ONE_HI)) begin
                                sh   <= {in(len, ONE_LO, ONE_HI), sh[31:1]};   // bits come LSB first, so shift right
                                nbit <= nbit + 6'd1;
                                if (nbit == 6'd31) state <= S_LAST;
                            end else state <= S_IDLE;
```

- The input is received through 2 stages of FFs (9-2), and the counter `len` goes back to 1 at each change. The `len` just before a change is the length of the 0 or 1 that ended
- Lengths are **told apart by windows** (`in(len, lower, upper)`), not compared with exact values. If a length comes that fits no window, it goes back to waiting (`S_IDLE`)
- When the last 0 after the 32 bits ends, it compares the address with its inverse and the command with its inverse, and if both match, it issues `valid` for one clock and toggles `led`
- `len` stops at 1023 (13.3 ms). If nothing changes for longer than that, it goes back to waiting

The Verilator lint gives 0 warnings with `-Wall -Wno-DECLFILENAME`.

### Pico 2 pin assignment

How to build it is in 5-3 and 5-7 (the model is `verilator-TD4/main.cpp` in [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | changed 0 → 1 and evaluated by a timer interrupt **every 13 µs** (5-7) |
| `rst` | (no pin) | — | 1 for the first clock after start-up only |
| `ir_n` | GP14 | input | no pull-up (the receiver module has 30 kΩ inside) |
| `led` | GP15 and GP25 | output | GP25 is the LED on the Pico 2 board |
| `addr`, `cmd`, `valid`, `rep` | (no pin) | — | only watched in the simulation |

## Run it — simulation on a PC

The testbench (`sim/13-ir-nec-tb.v`) makes the output of the receiver module. `SCALE` shifts all the times of the remote,
and `WIDEN` makes the 0 longer (and the 1 shorter by the same amount). It sends commands 0x40–0x47 to address 0x00.

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_ir 13-ir-nec-tb.v 13-ir-nec.v
./obj_dir/Vtb_ir | grep -v edge
```

```text
    valid: addr 0x00 cmd 0x45 (108.141 ms)
standard: valid 1
    rep (162.454 ms)
    rep (272.447 ms)
repeat: rep 2
    valid: addr 0x00 cmd 0x46 (383.702 ms)
10 % fast: valid 1
    valid: addr 0x00 cmd 0x47 (528.573 ms)
10 % slow: valid 1
    valid: addr 0x00 cmd 0x44 (666.764 ms)
0 longer by 130 us: valid 1
    valid: addr 0x00 cmd 0x40 (804.693 ms)
0 shorter by 130 us: valid 1
inverse does not match: valid 0
20 % slow: valid 0
20 % fast: valid 0
```

(Run with Verilator 5.042. The `edge` lines are the edges of the first frame, the source of Fig. 3. Times are from the start of the simulation.)

- It reads even if the times are off by ±10 %, and even if the receiver module changes the 0 by ±130 µs
- A frame whose command inverse does not match (`0xBB` for `0x45`) is discarded. At ±20 % the lengths fall outside the windows and it cannot read (the leader 0 becomes 10.8 ms and 7.2 ms, outside the 8–10 ms window)
- Both repeats became `rep`

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0 (OUT) and DIO1 (GP15). Connect the grounds together (0-4) |
| Time base | 8 ms/div (80 ms over 10 divisions. The 67.5 ms of one frame and the GP15 edge after it fit). Sampling 100 kS/s (56 samples in 0.56 ms) |
| Trigger | falling edge of DIO0 (start of the leader). Press a button on the remote once |

## Expected Logic screen

The edges of the first frame of the simulation (address 0x00, command 0x45) are copied. The falling edge of the leader is taken as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/13-ir-nec.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 One frame, address 0x00, command 0x45
device: ad3
time: 8ms/div
start: -4ms
sample: 100kHz
signals:
  IR: dio0 edges -4ms=1 0s=0 9000us=1 13500us=0 14062.5us=1 14625us=0 15187.5us=1 15750us=0 16312.5us=1 16875us=0 17437.5us=1 18000us=0 18562.5us=1 19125us=0 19687.5us=1 20250us=0 20812.5us=1 21375us=0 21937.5us=1 22500us=0 23062.5us=1 24750us=0 25312.5us=1 27000us=0 27562.5us=1 29250us=0 29812.5us=1 31500us=0 32062.5us=1 33750us=0 34312.5us=1 36000us=0 36562.5us=1 38250us=0 38812.5us=1 40500us=0 41062.5us=1 42750us=0 43312.5us=1 43875us=0 44437.5us=1 46125us=0 46687.5us=1 47250us=0 47812.5us=1 48375us=0 48937.5us=1 49500us=0 50062.5us=1 51750us=0 52312.5us=1 52875us=0 53437.5us=1 54000us=0 54562.5us=1 56250us=0 56812.5us=1 57375us=0 57937.5us=1 59625us=0 60187.5us=1 61875us=0 62437.5us=1 64125us=0 64687.5us=1 65250us=0 65812.5us=1 67500us=0 68062.5us=1
  LED: dio1 edges -4ms=0 68098.2us=1
cursors: [4.5ms, 41.906ms]
trigger: IR falling at 0s
```

</details>

- 0–9 ms is the leader 0, and 9–13.5 ms the leader 1. After that, each 1 between the short 0 separators is a 0 if short and a 1 if long
- The first 8 bits (13.5–22.5 ms) all have a short 1, address 0x00. The next 8 bits (22.5–40.5 ms) all have a long 1, 0xFF (the inverse)
- The 8 bits of the command (40.5–52.875 ms) are, from the least significant bit, 1, 0, 1, 0, 0, 0, 1, 0, which is 0x45. The last 8 bits are its inverse, 0xBA
- GP15 (LED) becomes 1 35.7 µs (at 68.098 ms) after the last 0 ends at 68.0625 ms
- X1 (4.5 ms) is in the middle of the leader 0, and X2 (41.906 ms) in the middle of the long 1 of the least significant bit of the command (both kept away from the edges)

## Values to check

Simulation values and calculated values. Not measured on hardware. Read with the Logic cursors and add the results to the table.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| leader 0 and 1 | 9 ms and 4.5 ms (standard. The simulation was made to the standard) | |
| length of a bit 0 | 0.5625 ms (the receiver module may change it by ±132 µs) | |
| length of a 1 (bit 0, bit 1) | 0.5625 ms, 1.6875 ms | |
| length of one frame | 68.0625 ms (to the end of the last 0) | |
| from the end of the last 0 until GP15 changes | 35.7 µs (2 to 3 clocks) | |
| range of error that can be read | reads at ±10 %, not at ±20 % (simulation) | |
| interval of repeats | about 110 ms (standard) | |
| address and command of your remote | (measure and fill in) | |

## Verification by simulation

With Verilator 5.042, `sim/13-ir-nec.v` and `sim/13-ir-nec-tb.v` were run.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `ir_nec`) | 0 warnings | 0 | Agrees |
| 8 kinds of frame and repeat | the output above | same | Agrees |
| edges of Fig. 3 | times of the `edge` lines | same times, same values | Agrees |

The combination of a real Pico 2, receiver module and remote has not been checked.

## Sources

Original work. The lengths of the leader, bits and repeat and the byte order of the NEC format follow SB-Projects'
[NEC Protocol](https://www.sbprojects.net/knowledge/ir/nec.php). The pins, supply range, output polarity,
change of the 0 length (±5 cycles) and internal pull-up (30 kΩ) of the receiver module: Vishay's [TSOP382.., TSOP384.. datasheet](https://www.vishay.com/docs/82491/tsop382.pdf).

See also: [Consumer IR (Wikipedia)](https://en.wikipedia.org/wiki/Consumer_IR)
