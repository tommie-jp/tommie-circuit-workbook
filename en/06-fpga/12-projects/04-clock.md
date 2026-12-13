---
book: fpga
chapter: 12
id: 12-4
title: Clock — count 27 MHz, show the time on a 4-digit 7-segment display, and set it by the time signal
tier: 300
source: 自作
board: BB
device: FPGA
ja: e447f98351a6cc5c2e8596fd8fd02efa8a90b979
---

# 12-4 Clock — count 27 MHz, show the time on a 4-digit 7-segment display, and set it by the time signal

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passed a self-checking test that runs one full day in Verilator,
> and synthesis with yosys `synth_gowin` for the FPGA of the Tang Nano 9K (GW1NR-9). Place-and-route, programming and lighting the real display have not been checked.
> The "Values to check" are simulated and calculated values, not measured ones.

Put the building blocks made in Chapters 2 and 6 into one design and make a **clock that shows hours and minutes on a 4-digit 7-segment display**.
The exercises the blocks come from are:

| Block | Exercise | Role in this exercise |
| --- | --- | --- |
| Frequency divider | 2-7 | counts 27 MHz and makes a pulse every 0.5 s |
| Clock enable | 2-5 | makes the rates for seconds, digit switching and button reading without dividing the clock |
| Decimal counter and carry | 2-9 | counts seconds, minutes and hours as 6 decimal digits |
| 7-segment decoder | 1-8 | turns 0–9 into a–g |
| Multiplexed display | 2-15 | lights the 4 digits in turn, 1 ms each |
| Debouncing | 6-3 | reads the hour and minute buttons and the top-of-the-hour signal every 10 ms |
| Top-of-the-hour signal | 6-13 | sets the seconds to 0 with the 880 Hz top-of-the-hour pulse of the time signal |

One second is made by counting the **27 MHz oscillator** on the Tang Nano 9K 27 000 000 times. `CLK_HZ` is a `parameter`, so
when an external 32.768 kHz (2^15 Hz) watch oscillator is fitted, setting `CLK_HZ` to 32 768 is all the same circuit needs (section "Drift per day").

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Display | 4 digits of hours and minutes (`HH.MM`). The point (dp) of the hours ones digit follows the seconds: on for 0.5 s, off for 0.5 s | a 4-digit 7-segment display has no colon, so the point shows the seconds |
| 7-segment display | OSL40562-LR (0.56 inch, 4 digits, common cathode) | the segments of the digits are joined inside the part, so the outside wiring is only 8 segment lines and 4 digit lines |
| Digit common (cathode) | pulled to GND by an NPN transistor 2SC1815 | up to 8 segments' worth of current gathers in one digit. One FPGA pin does not take it |
| Setting the time | the 2 push buttons of the Tang Nano 9K. One advances the hour by 1, the other advances the minute by 1 and sets the seconds to 0 | they are on the board, so no wiring is needed |
| Snapping to the hour | when `sync_n` goes to 0: up to minute 29, 00 min 00 s of the current hour; from minute 30, 00 min 00 s of the next hour | the top-of-the-hour pulse of the time signal comes every hour. If the clock is within ±30 minutes, it lands on the right hour |
| Input of the top-of-the-hour signal | in this exercise, Patterns of the AD3 sends a 50 ms L pulse from DIO5 to try it | the circuit that receives the time signal (Chapter 2 of the extra projects, 05-etc) runs on 5 V. The FPGA pins are 3.3 V, so put the level shifter of 8-20 between them when connecting |
| Power supply | from USB-C to the Tang Nano 9K. Away from the PC, 3 AA batteries into `5V` of the board (8-3) | the 7-segment display and the transistors are driven by the 3.3 V of the FPGA pins. Only the battery voltage reaches the + rail, and it is not connected to the display side |

The FPGA pins are 3.3 V (0-3). All the pins used in this exercise are in the 3.3 V rows; the 1.8 V `IO79`–`IO86` are not used.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/plantuml/04-clock.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Count 27 MHz, keep s, min, h in decimal, light the 4 digits 1 ms each in turn

rectangle "clk\n27 MHz" as CLK
rectangle "tick 2 Hz\n(every 0.5 s)" as T2 #E6F4EA
rectangle "tick 1 kHz\n(every 1 ms)" as T1K #E6F4EA
rectangle "tick 100 Hz\n(every 10 ms)" as T100 #E6F4EA
rectangle "half\n(passes 1 in 2)" as HALF #FFF8E1
rectangle "button × 3\nhour, min, top of hour" as BTN #FFF8E1
rectangle "sec s10 s1\n(00–59)" as SEC #FFF8E1
rectangle "min m10 m1\n(00–59)" as MIN #FFF8E1
rectangle "hour h10 h1\n(00–23)" as HOUR #FFF8E1
rectangle "pos\n(digit number 0–3)" as POS #FFF8E1
rectangle "select 1 of 4\n→ seg7dec" as MUX #E6F4EA
rectangle "seg[7:0]\ndig[3:0]" as OUT
rectangle "sec" as SECOUT

CLK --> T2
CLK --> T1K
CLK --> T100
T2 --> HALF
HALF --> SEC : 1 s pulse
HALF --> SECOUT
SEC --> MIN : carry
MIN --> HOUR : carry
T100 --> BTN : read rate
BTN --> MIN : min +1, 00 on top of hour
BTN --> HOUR : hour +1, +1 from min 30
BTN --> SEC : set to 0
T1K --> POS
HOUR --> MUX
MIN --> MUX
POS --> MUX
MUX --> OUT
@enduml
```

</details>

- `tick` counts `CLK_HZ` and sets `en` to 1 for one clock at the rate `TICK_HZ`. Three are used: 2 Hz, 1 kHz and 100 Hz
- The seconds are made by passing only 1 of every 2 pulses of 2 Hz. The 0.5 s on the side that is not passed is "the second half of the second", and the point is off
- The carry of the seconds tens digit advances the minutes, and the carry of the minutes tens digit advances the hours. After 23 the hours go back to 00
- A pressed button sets `press` to 1 for one clock. The minute button and the top-of-the-hour signal set the seconds to 0

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/circuit/04-clock.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 12 FPGA pins drive 4-digit 7-seg via resistors, NPNs
parts:
  U1: tang-nano-9k 5,6
  SEC: port 3.5,6.5
  SYNC: port 3.5,6.75
  DRV1: port 3.5,7
  DRV2: port 3.5,7.25
  DRV4: port 3.5,7.5
  DRV3: port 3.5,7.75
  SA: port 3.5,8
  SF: port 3.5,8.25
  SB: port 3.5,8.5
  SE: port 6.5,7.25
  SD: port 6.5,7.75
  SDP: port 6.5,8
  SC: port 6.5,8.25
  SG: port 6.5,8.5
  G0: ground 6.5,9
  DS1: seg7x4 16,6 OSL40562-LR
  SA: port 11,1.6
  R1: resistor 11,1.6 12.5,1.6 220
  SB: port 11,2.3
  R2: resistor 11,2.3 12.5,2.3 220
  SC: port 11,3
  R3: resistor 11,3 12.5,3 220
  SD: port 11,3.7
  R4: resistor 11,3.7 12.5,3.7 220
  SE: port 11,4.4
  R5: resistor 11,4.4 12.5,4.4 220
  SF: port 11,5.1
  R6: resistor 11,5.1 12.5,5.1 220
  SG: port 11,5.8
  R7: resistor 11,5.8 12.5,5.8 220
  SDP: port 11,6.5
  R8: resistor 11,6.5 12.5,6.5 220
  DIG1: port 14.5,6.63
  DIG2: port 14.5,6.88
  DIG3: port 14.5,7.13
  DIG4: port 14.5,7.38
  DRV1: port 7.1,10
  R9: resistor 7.1,10 8.6,10 1k
  Q1: npn 9.5,10 2SC1815
  DIG1: port 9.5,9
  G1: ground 9.5,11
  DRV2: port 10.6,10
  R10: resistor 10.6,10 12.1,10 1k
  Q2: npn 13,10 2SC1815
  DIG2: port 13,9
  G2: ground 13,11
  DRV3: port 14.1,10
  R11: resistor 14.1,10 15.6,10 1k
  Q3: npn 16.5,10 2SC1815
  DIG3: port 16.5,9
  G3: ground 16.5,11
  DRV4: port 17.6,10
  R12: resistor 17.6,10 19.1,10 1k
  Q4: npn 20,10 2SC1815
  DIG4: port 20,9
  G4: ground 20,11
  AD:
    type: device
    at: 1,2.5
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, GND]
    turn: mirror
  DRV1: port 2.5,1.75
  DRV2: port 2.5,2
  DRV3: port 2.5,2.25
  DRV4: port 2.5,2.5
  SEC: port 2.5,2.75
  SYNC: port 2.5,3
  G5: ground 2.5,3.6
wires:
  - U1.IO35 |- 3.5,6.5
  - U1.IO41 |- 3.5,6.75
  - U1.IO42 |- 3.5,7
  - U1.IO51 |- 3.5,7.25
  - U1.IO53 |- 3.5,7.5
  - U1.IO54 |- 3.5,7.75
  - U1.IO55 |- 3.5,8
  - U1.IO56 |- 3.5,8.25
  - U1.IO57 |- 3.5,8.5
  - U1.IO70 |- 6.5,7.25
  - U1.IO48 |- 6.5,7.75
  - U1.IO49 |- 6.5,8
  - U1.IO31 |- 6.5,8.25
  - U1.IO32 |- 6.5,8.5
  - U1.GND |- 6.5,8.75 -- 6.5,9
  - 12.5,1.6 -- 14.8,1.6 -- 14.8,4.63 -| DS1.a
  - 12.5,2.3 -- 14.6,2.3 -- 14.6,4.88 -| DS1.b
  - 12.5,3 -- 14.4,3 -- 14.4,5.13 -| DS1.c
  - 12.5,3.7 -- 14.2,3.7 -- 14.2,5.38 -| DS1.d
  - 12.5,4.4 -- 14,4.4 -- 14,5.63 -| DS1.e
  - 12.5,5.1 -- 13.8,5.1 -- 13.8,5.88 -| DS1.f
  - 12.5,5.8 -- 13.6,5.8 -- 13.6,6.13 -| DS1.g
  - 12.5,6.5 -- 13.4,6.5 -- 13.4,6.38 -| DS1.dp
  - 14.5,6.63 -| DS1.DIG1
  - 14.5,6.88 -| DS1.DIG2
  - 14.5,7.13 -| DS1.DIG3
  - 14.5,7.38 -| DS1.DIG4
  - 8.6,10 -- Q1.B
  - 9.5,9 -- Q1.C
  - Q1.E -- 9.5,11
  - 12.1,10 -- Q2.B
  - 13,9 -- Q2.C
  - Q2.E -- 13,11
  - 15.6,10 -- Q3.B
  - 16.5,9 -- Q3.C
  - Q3.E -- 16.5,11
  - 19.1,10 -- Q4.B
  - 20,9 -- Q4.C
  - Q4.E -- 20,11
  - AD.DIO0 |- 2.5,1.75
  - AD.DIO1 |- 2.5,2
  - AD.DIO2 |- 2.5,2.25
  - AD.DIO3 |- 2.5,2.5
  - AD.DIO4 |- 2.5,2.75
  - AD.DIO5 |- 2.5,3
  - AD.GND |- 2.5,3.25 -- 2.5,3.6
```

</details>

- Instead of drawing wires, **terminals with the same name (a white circle and a name) are connected**. `SA` from a pin of U1 connects to `SA` at the left of R1
- The pin names of U1 are the FPGA pin numbers in Sipeed's pinout diagram with `IO` in front (`IO42` is FPGA pin 42). They are the same numbers as in the constraint file (`clock.cst`)
- The segments (a–g, dp) are anodes shared by the 4 digits. Only the DIGk of the digit to light is pulled to GND by its transistor
- `DRV1`–`DRV4` are `dig[3]`–`dig[0]` of the FPGA. The transistor of a digit set to 1 turns on, and the cathode of that digit goes to GND
- The AD3 reads `DRV1`–`DRV4` on DIO0–DIO3 and `SEC` on DIO4, and sends `SYNC` (the top-of-the-hour signal) from DIO5
- Pins not in the figure: the 27 MHz clock (pin 52) and the push buttons of the board (pins 3 and 4) are connected to the FPGA on the board

## Parts

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | FPGA board. Powered from USB-C |
| DS1 | OSL40562-LR (0.56 inch, 4-digit 7-segment, common cathode, red) | 1 | display |
| R1–R8 | 220 Ω (E24), 1/4 W | 8 | set the current of segments a–g and dp |
| Q1–Q4 | 2SC1815 (NPN) | 4 | pull the cathodes of DIG1–DIG4 to GND |
| R9–R12 | 1 kΩ (E24), 1/4 W | 4 | set the base current of the transistors |
| — | breadboard (full, 63 columns) | 1 | |
| — | jumper wires | about 40 | the battery + goes to the `5V` pin through D<sub>1</sub>, so no extra wire is needed |
| BAT | 3 AA batteries and a battery holder (4.5 V) | 1 | power supply when running away from the PC (8-3). Insert the leads into the top + and − rails |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | stops the 5 V of USB from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | measures with Logic and sends the top-of-the-hour signal with Patterns |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V into an FPGA pin destroys it (0-3).
The 7-segment display is lit by the 3.3 V of the FPGA pins. Only the battery voltage (4.5 V), when running on batteries, reaches the top + rail of the breadboard.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/breadboard/04-clock.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 One breadboard, powered by USB-C or a battery
board: full
parts:
  U1: tang-nano-9k @ b1
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky +t18 a18 1N5819 cap=left:-1.2,0
  R7: resistor e28 f28 220 cap=above:0.6,0
  R3: resistor e29 f29 220 cap=above:0,-1
  R8: resistor e30 f30 220 cap=above:0,-2
  R4: resistor e31 f31 220 cap=above
  R5: resistor e32 f32 220 cap=above:0,-1
  R2: resistor e33 f33 220 cap=above:0,-2
  R6: resistor e34 f34 220 cap=above
  R1: resistor e35 f35 220 cap=above:0,-1
  Q3: transistor d36(B) d37(C) d38(E) 2SC1815 cap=above:0.2,0.6
  R11: resistor e36 f36 1k cap=right
  Q2: transistor c38(E) c39(C) c40(B) 2SC1815 cap=above:0,0.3
  R10: resistor e40 f40 1k cap=left
  Q1: transistor d41(B) d42(C) d43(E) 2SC1815 cap=above:-0.35,0.6
  R9: resistor e41 f41 1k cap=right
  DS1: seg7x4 @ b50
  Q4: transistor g56(E) g57(C) g58(B) 2SC1815 cap=right:0,-0.4
  R12: resistor h58 h60 1k cap=right
  AD:
    type: device
    at: bottom
    label: AD3
    pins: [GND, DIO4, DIO5, DIO2, DIO1, DIO0, DIO3]
wires:
  - BAT.+ -- +t10 red
  - BAT.- -- -t14 black
  - a23 -- -t23 black
  - e38 -- f38 black
  - j38 -- -b38 black
  - e43 -- f43 black
  - j43 -- -b43 black
  - j56 -- -b56 black
  - -t63 -- -b63 black
  - a22 -- a28 orange [v-41]
  - a21 -- a29 brown [v-49]
  - a20 -- a30 orange [v-63]
  - a19 -- a31 brown [v-71]
  - a17 -- a32 orange [v-79]
  - a33 -- a55 yellow [v-81]
  - a34 -- a52 gray [v-57]
  - a35 -- a51 yellow [v-49]
  - a37 -- a54 white [v-73]
  - a39 -- a53 white [v-65]
  - a42 -- a50 white [v-41]
  - g28 -- g54 orange [v-10]
  - g29 -- g53 brown
  - h30 -- h52 orange [v-10]
  - h31 -- h51 brown
  - i32 -- i50 orange [v-10]
  - h57 -- h55 white
  - j22 -- j33 yellow [v10]
  - j21 -- j34 gray [v18]
  - j20 -- j35 yellow [v26]
  - j19 -- j36 blue [v42]
  - j17 -- j40 blue [v62]
  - j16 -- j41 blue [v72]
  - j18 -- j39 blue [v52]
  - i39 -- i60 blue [v10, h420]
  - AD.GND -- -b12 black
  - AD.DIO4 -- j14 purple
  - AD.DIO5 -- j15 purple
  - AD.DIO2 -- i36 green
  - AD.DIO1 -- i40 green
  - i41 -- i45 blue
  - AD.DIO0 -- j45 green
  - AD.DIO3 -- j60 green
```

</details>

- The Tang Nano 9K is inserted across the gap in rows b and i (`@ b1`). Pins 1–24 are the lower row (row i) and pins 25–48 the upper row (row b). Take wires from the one outer hole (rows a and j). The inner holes are under the board of the module and are not used
- The 7-segment display (DS1) also straddles the gap. Its body is 50 mm wide and sticks out about 7 columns to the left and right of the pin rows. The holes under the body (rows b–f) cannot be used, so take the wires of the upper pins from row a and of the lower pins from rows g–j
- R1–R8 are inserted vertically across the gap. The upper and lower halves are different nets, so one side goes to the FPGA and the other to the 7-segment display
- The order of the resistors reduces wire crossings. R7, R3, R8, R4, R5, which come from the pins of the upper FPGA row (e, d, dp, c, g), sit in columns 28–32 in the reverse order of the pins. The orange and brown wires on top nest inside each other, cross over the black GND wire of the FPGA (column 23) and run above the − rail. These 5 wires go together to the lower pins of the 7-segment display between rows f and i of the breadboard
- The wires to the upper pins of the 7-segment display (yellow and gray from R2, R6, R1; white from Q3, Q2, Q1) leave in the reverse order of the pins of the display (DIG1, a, f, DIG2, DIG3, b). But R6 and R1 (f, a) are placed on the left to match the order of the lower wires coming from the FPGA, so they cross the white wires of Q3 and Q2 above (routing them through the breadboard to come out on the right would pass over the labels of the transistors).
  The 6 wires cross above the − rail at set nesting heights, and make no other crossings
- Q3 and Q2 share the emitter column (column 38) (both are GND). The emitter columns (columns 38 and 43) are carried to the lower half by short black wires across the gap, and dropped from row j to the lower − rail. Dropping them to the upper − rail would cross the wires to the 7-segment display
- Only Q4 is at the lower right of the 7-segment display (row g of columns 56–58), and R12 is under it (row h of columns 58–60) (DIG4 is a lower pin of the display). The blue wire from the FPGA to R12 first enters from below at column 39, between the wires of R11 and R10, following the order of the FPGA pins, and from there runs between rows i and j to column 60.
  With this, the blue wires from the lower FPGA row (to R2, R6, R1, R11, R12, R10, R9) nest and do not cross
- DIO0 of the AD3 reads at row j of column 45, extended along row i to the right from the column of R9 (column 41), and DIO3 reads at the column of R12 (column 60). The green wires of DIO1 and DIO2 cross the blue wires from the FPGA to the resistors (the columns of R10 and R11 are inside the nest of blue wires, and no row is left in the breadboard to extend them to the right)
- Wire colors: black is GND only. Blue and white are the transistor paths (blue FPGA → base resistor, white collector → DIG of the 7-segment display). Yellow and gray are a, f, b; orange and brown are e, d, dp, c, g. Green and purple are the AD3. Red is the battery + only
- The upper and lower GND rails are joined by one wire at the right end (column 63)
- The battery wiring differs in shape from 8-3. In this figure the resistors and the wires to the 7-segment display fill the right of the Tang Nano 9K (columns 28–35), so D<sub>1</sub> cannot sit in columns 28–31 as in 8-3 (column 30 is the column of R<sub>8</sub>).
  So the battery + goes to the top + rail (column 10), and D<sub>1</sub> is inserted vertically from column 18 of the + rail to the column of `5V` of the board (`a18`) (the cathode, on the striped side, at `a18`). The battery − goes to the top − rail (column 14).
  The top + rail carries the 4.5 V of the batteries, but nothing else is connected to it. D<sub>1</sub> blocks reverse current when USB and the batteries are connected at the same time; about 4.2 V reaches `5V` (calculated value). Whether the board runs when fed from the `5V` pin has not been checked (8-3)
- No figure is drawn for building on the Tang Nano 20K. The order of the resistors and wires in this figure is fitted to the header layout of the 9K (where the `5V` and `GND` pins are), and the power pins are elsewhere on the 20K, so the layout would have to be redrawn from scratch. How to change the pins for the 20K is in 8-25 (clock on pin 4, buttons on pins 88 and 87 read 1 when pressed, avoid IO15–IO20 shared with the LEDs)
- The current is at most about 50 mA in one wire (a transistor collector), and under 0.1 A for the whole breadboard (estimate). The signals are 1 kHz or less, within the range of the breadboard (3 MHz or less)

## Verilog

There are 6 modules, one module per file (Verilator lint complains when the file name and the module name differ).

### tick.v — a pulse at a fixed rate

```verilog
// Count CLK_HZ and set en to 1 for one clock at the rate TICK_HZ (the clock enable of 2-5)
module tick #(
    parameter CLK_HZ  = 27_000_000,
    parameter TICK_HZ = 1
) (
    input      clk,
    input      rst,
    output reg en
);
    localparam N = CLK_HZ / TICK_HZ;
    localparam W = (N > 1) ? $clog2(N) : 1;

    localparam [W-1:0] LAST = N[W-1:0] - 1'b1;

    reg [W-1:0] cnt;

    always @(posedge clk)
        if (rst) begin
            cnt <= {W{1'b0}};
            en  <= 1'b0;
        end else if (cnt == LAST) begin
            cnt <= {W{1'b0}};
            en  <= 1'b1;
        end else begin
            cnt <= cnt + 1'b1;
            en  <= 1'b0;
        end
endmodule
```

### button.v — reading a push button

```verilog
// Take the push button (0 when pressed) through 2 stages; on each sample, 2 zeros in a row count as a press.
// Set press to 1 for one clock at the moment of the press
module button (
    input      clk,
    input      rst,
    input      sample,
    input      btn_n,
    output reg press
);
    reg [1:0] sync;
    reg [1:0] hist;
    reg       held;

    always @(posedge clk)
        if (rst) begin
            sync  <= 2'b11;
            hist  <= 2'b11;
            held  <= 1'b0;
            press <= 1'b0;
        end else begin
            sync  <= {sync[0], btn_n};
            press <= 1'b0;
            if (sample) begin
                hist <= {hist[0], sync[1]};
                if (hist == 2'b00 && !held) begin
                    held  <= 1'b1;
                    press <= 1'b1;
                end else if (hist == 2'b11) begin
                    held <= 1'b0;
                end
            end
        end
endmodule
```

- The 2 stages of `sync` take in the button signal, which changes without regard to the clock (9-2)
- The button is read every 10 ms, and 2 zeros in a row count as a press. Contact bounce (a few ms of chatter at the start of a press) is shorter than 10 ms, so it does not give the same value twice in a row
- `held` makes a press count only once even if the button is held. Advancing faster on a long press is the subject of 6-6

### digit.v — one decimal digit

```verilog
// One decimal digit that counts from 0 to last. inc advances it by 1; after last it returns to 0 and outputs carry
module digit (
    input            clk,
    input            rst,
    input            clr,
    input            inc,
    input      [3:0] last,
    output reg [3:0] q,
    output           carry
);
    assign carry = inc && (q == last);

    always @(posedge clk)
        if (rst || clr)  q <= 4'd0;
        else if (carry)  q <= 4'd0;
        else if (inc)    q <= q + 4'd1;
endmodule
```

Because `last` is an input, the same module makes the tens digits of seconds and minutes (0–5), the ones digits (0–9) and the hours tens digit (0–2).
Only the hours ones digit wraps at 3 when the tens digit is 2 (`h1_last`).

### seg7dec.v — 0–9 to a–g

```verilog
// Turn 0 to 9 into a-g of the 7-segment display (1-8). 1 lights the segment
module seg7dec (
    input      [3:0] n,
    output reg [6:0] seg    // {g, f, e, d, c, b, a}
);
    always @(*)
        case (n)
            4'd0:    seg = 7'b0111111;
            4'd1:    seg = 7'b0000110;
            4'd2:    seg = 7'b1011011;
            4'd3:    seg = 7'b1001111;
            4'd4:    seg = 7'b1100110;
            4'd5:    seg = 7'b1101101;
            4'd6:    seg = 7'b1111101;
            4'd7:    seg = 7'b0000111;
            4'd8:    seg = 7'b1111111;
            4'd9:    seg = 7'b1101111;
            default: seg = 7'b0000000;
        endcase
endmodule
```

### clock.v — the body of the clock

```verilog
module clock #(
    parameter CLK_HZ  = 27_000_000,
    parameter SCAN_HZ = 1_000,       // rate of digit switching. With 4 digits, each digit lights at 250 Hz
    parameter BTN_HZ  = 100          // rate of reading the buttons (every 10 ms)
) (
    input        clk,
    input        rst,
    input        btn_hour_n,         // 0 when pressed. Advances the hour by 1
    input        btn_min_n,          // 0 when pressed. Advances the minute by 1 and sets the seconds to 0
    input        sync_n,             // 0 when pressed. Snaps to the hour (top-of-the-hour pulse of the time signal)
    output [7:0] seg,                // {dp, g, f, e, d, c, b, a}. 1 lights
    output [3:0] dig,                // only the digit at 1 lights. dig[3] is the leftmost (hours tens digit)
    output       sec,                // 1 only for the first 0.5 s of each second
    output [23:0] now                // 6 digits of h, min, s {h10, h1, m10, m1, s10, s1}. Watched by the test
);
    wire en_half, en_scan, en_btn;

    tick #(.CLK_HZ(CLK_HZ), .TICK_HZ(2))       t_half (.clk(clk), .rst(rst), .en(en_half));
    tick #(.CLK_HZ(CLK_HZ), .TICK_HZ(SCAN_HZ)) t_scan (.clk(clk), .rst(rst), .en(en_scan));
    tick #(.CLK_HZ(CLK_HZ), .TICK_HZ(BTN_HZ))  t_btn  (.clk(clk), .rst(rst), .en(en_btn));

    wire p_hour, p_min, p_sync;

    button b_hour (.clk(clk), .rst(rst), .sample(en_btn), .btn_n(btn_hour_n), .press(p_hour));
    button b_min  (.clk(clk), .rst(rst), .sample(en_btn), .btn_n(btn_min_n),  .press(p_min));
    button b_sync (.clk(clk), .rst(rst), .sample(en_btn), .btn_n(sync_n),     .press(p_sync));

    // Keep hours, minutes and seconds as 6 decimal digits
    wire [3:0] s1, s10, m1, m10, h1, h10;
    wire c_s1, c_s10, c_m1, c_m10, c_h1;

    // Snap to the hour: before minute 30, 00 min of the current hour; from minute 30, 00 min of the next hour
    wire round_up = p_sync && (m10 >= 4'd3);
    wire clr_ms   = p_min || p_sync;
    wire inc_min  = !p_sync && ((c_s10 && !p_min) || p_min);
    wire inc_hour = (c_m10 && !p_sync) || p_hour || round_up;

    // Pass only 1 of every 2 ticks of 0.5 s to make 1 second. While half is 1 it is the first half of the second
    reg half;
    always @(posedge clk)
        if (rst)          half <= 1'b0;
        else if (en_half) half <= ~half;
    wire en_sec = en_half && !half;
    assign sec  = half;

    // Hours are 00-23. The hours ones digit wraps at 3 only when the tens digit is 2
    wire [3:0] h1_last = (h10 == 4'd2) ? 4'd3 : 4'd9;

    digit d_s1  (.clk(clk), .rst(rst), .clr(clr_ms), .inc(en_sec),   .last(4'd9),    .q(s1),  .carry(c_s1));
    digit d_s10 (.clk(clk), .rst(rst), .clr(clr_ms), .inc(c_s1),     .last(4'd5),    .q(s10), .carry(c_s10));
    digit d_m1  (.clk(clk), .rst(rst), .clr(p_sync), .inc(inc_min),  .last(4'd9),    .q(m1),  .carry(c_m1));
    digit d_m10 (.clk(clk), .rst(rst), .clr(p_sync), .inc(c_m1),     .last(4'd5),    .q(m10), .carry(c_m10));
    digit d_h1  (.clk(clk), .rst(rst), .clr(1'b0),   .inc(inc_hour), .last(h1_last), .q(h1),  .carry(c_h1));
    /* verilator lint_off PINCONNECTEMPTY */    // after hour 23 comes hour 0. The carry of the hours tens digit is not used
    digit d_h10 (.clk(clk), .rst(rst), .clr(1'b0),   .inc(c_h1),     .last(4'd2),    .q(h10), .carry());
    /* verilator lint_on PINCONNECTEMPTY */

    // Multiplexed display (2-15): shift the lit digit by one every 1 ms
    reg [1:0] pos;
    always @(posedge clk)
        if (rst)          pos <= 2'd0;
        else if (en_scan) pos <= pos + 2'd1;

    reg [3:0] shown;
    always @(*)
        case (pos)
            2'd0:    shown = h10;
            2'd1:    shown = h1;
            2'd2:    shown = m10;
            default: shown = m1;
        endcase

    wire [6:0] abc;
    seg7dec dec (.n(shown), .seg(abc));

    assign seg = {sec && (pos == 2'd1), abc};    // blink the point of the hours ones digit with the seconds
    assign dig = 4'b1000 >> pos;
    assign now = {h10, h1, m10, m1, s10, s1};
endmodule
```

- `dig` lights only the digit at 1. `dig[3]` is the leftmost digit (DIG1 of the OSL40562-LR), `dig[0]` the rightmost (DIG4)
- `now` is an outlet for the test to watch the 6 digits of hours, minutes and seconds. It does not go to an FPGA pin (`top.v` below)

### top.v — the top level for the Tang Nano 9K

```verilog
// Top level for the Tang Nano 9K. The reset button is used for setting the time, so the first 15 clocks after power-up are the reset
module top (
    input        clk,          // pin 52. The 27 MHz of the board
    input        btn_hour_n,   // button of the board (pin 4)
    input        btn_min_n,    // button of the board (pin 3)
    input        sync_n,       // top-of-the-hour signal (0 when pressed). In this exercise from DIO5 of the AD3
    output [7:0] seg,
    output [3:0] dig,
    output       sec
);
    reg [3:0] por;
    initial por = 4'd0;        // the FPGA starts from this initial value right after programming (2-18)
    always @(posedge clk)
        if (por != 4'hf) por <= por + 4'd1;
    wire rst = (por != 4'hf);

    /* verilator lint_off PINCONNECTEMPTY */    // now is only watched by the test. It does not go to a pin
    clock u (.clk(clk), .rst(rst), .btn_hour_n(btn_hour_n), .btn_min_n(btn_min_n), .sync_n(sync_n),
             .seg(seg), .dig(dig), .sec(sec), .now());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
```

The board buttons are used for setting the time, so there is no reset button. The first 15 clocks after power-up are the reset.
On a Gowin FPGA, an initial value given with `initial` is the value right after programming (the same in simulation).

### Pin assignment (`clock.cst`)

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn_hour_n" 4;
IO_PORT "btn_hour_n" PULL_MODE=UP;
IO_LOC "btn_min_n" 3;
IO_PORT "btn_min_n" PULL_MODE=UP;
IO_LOC "sync_n" 41;
IO_PORT "sync_n" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "seg[0]" 55;
IO_PORT "seg[0]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[1]" 57;
IO_PORT "seg[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[2]" 31;
IO_PORT "seg[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[3]" 48;
IO_PORT "seg[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[4]" 70;
IO_PORT "seg[4]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[5]" 56;
IO_PORT "seg[5]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[6]" 32;
IO_PORT "seg[6]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[7]" 49;
IO_PORT "seg[7]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dig[3]" 42;
IO_PORT "dig[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dig[2]" 51;
IO_PORT "dig[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dig[1]" 54;
IO_PORT "dig[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dig[0]" 53;
IO_PORT "dig[0]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "sec" 35;
IO_PORT "sec" IO_TYPE=LVCMOS33 DRIVE=8;
```

- Pin 52 is the 27 MHz oscillator of the board; pins 3 and 4 are the push buttons of the board (0 when pressed). Both are the same numbers as in the constraint files of Sipeed's examples (TangNano-9K-example)
- The buttons and `sync_n` are pulled up inside the FPGA (`PULL_MODE=UP`). They read 1 while not pressed
- The segment and digit pins are `DRIVE=8` (8 mA), larger than the current of one segment (about 5 mA)

## Run it

### Test that runs one day

Set `CLK_HZ` to 1000, treat one clock as 1 ms, and run one full day. `expect_now` says whether the hours, minutes and seconds are as expected (3-3).

```verilog
// Set CLK_HZ = 1000 and run one day with 1 clock = 1 ms
module tb_clock;
    reg clk = 0;
    reg rst = 1;
    reg btn_hour_n = 1;
    reg btn_min_n  = 1;
    reg sync_n     = 1;
    wire [7:0]  seg;
    wire [3:0]  dig;
    wire        sec;
    wire [23:0] now;
    integer errors = 0;

    clock #(.CLK_HZ(1000), .SCAN_HZ(1000), .BTN_HZ(100)) u (
        .clk(clk), .rst(rst), .btn_hour_n(btn_hour_n), .btn_min_n(btn_min_n), .sync_n(sync_n),
        .seg(seg), .dig(dig), .sec(sec), .now(now));

    always #1 clk = ~clk;                    // 1 period = 2 time units, treated as 1 ms

    task ms(input integer n);
        repeat (n) @(posedge clk);
    endtask

    task expect_now(input [23:0] want, input [8*24-1:0] what);
        if (now !== want) begin
            $display("NG %0s: %h (want %h)", what, now, want);
            errors = errors + 1;
        end else
            $display("ok %0s: %h", what, now);
    endtask

    // Compare only hours and minutes (the seconds advance while a button is pressed)
    task expect_hm(input [15:0] want, input [8*24-1:0] what);
        if (now[23:8] !== want) begin
            $display("NG %0s: %h (want %h__)", what, now, want);
            errors = errors + 1;
        end else
            $display("ok %0s: %h", what, now);
    endtask

    // Press and wait 50 ms, release and wait 50 ms. The first 6 ms of a press bounce every 1 ms
    localparam HOUR = 0, MIN = 1, SYNC = 2;

    task drive(input integer which, input reg v);
        case (which)
            HOUR:    btn_hour_n = v;
            MIN:     btn_min_n  = v;
            default: sync_n     = v;
        endcase
    endtask

    task press(input integer which);
        integer i;
        begin
            for (i = 0; i < 6; i = i + 1) begin drive(which, i[0]); ms(1); end
            drive(which, 1'b0); ms(50);
            drive(which, 1'b1); ms(50);
        end
    endtask

    initial begin
        ms(3); rst = 0;
        ms(10); expect_now(24'h000000, "after reset");    // checked 10 ms after the change of the second

        // The first second comes at 0.5 s (initial value of half). After that every 1000 ms
        ms(500);  expect_now(24'h000001, "0.5 s");
        ms(1000 * 3599); expect_now(24'h010000, "1 hour");
        ms(1000 * (23 * 3600 - 1)); expect_now(24'h235959, "23:59:59");
        ms(1000); expect_now(24'h000000, "midnight");

        // Minute button: minute +1, seconds to 0
        ms(1000 * 17);                       // 00:00:17
        press(MIN);  expect_now(24'h000100, "min button");
        // Hour button 23 times: hour 23. Once more gives hour 0
        repeat (23) press(HOUR);
        expect_hm(16'h2301, "hour x23");
        press(HOUR); expect_hm(16'h0001, "hour x24");

        // Snap to the hour: 12:29 -> 12:00, 12:31 -> 13:00, 23:45 -> 00:00
        repeat (12) press(HOUR);
        repeat (28) press(MIN);        // 12:29
        press(SYNC);     expect_hm(16'h1200, "sync 12:29");
        repeat (31) press(MIN);        // 12:31
        press(SYNC);     expect_hm(16'h1300, "sync 12:31");
        repeat (10) press(HOUR);
        repeat (45) press(MIN);        // 23:45
        press(SYNC);     expect_hm(16'h0000, "sync 23:45");

        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d", errors);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall clock.v tick.v button.v digit.v seg7dec.v
verilator --lint-only -Wall --top-module top top.v clock.v tick.v button.v digit.v seg7dec.v
verilator --binary --timing --top-module tb_clock tb_clock.v clock.v tick.v button.v digit.v seg7dec.v
./obj_dir/Vtb_clock
```

```text
ok after reset: 000000
ok 0.5 s: 000001
ok 1 hour: 010000
ok 23:59:59: 235959
ok midnight: 000000
ok min button: 000100
ok hour x23: 230102
ok hour x24: 000102
ok sync 12:29: 120001
ok sync 12:31: 130000
ok sync 23:45: 000000
PASS
```

Lint gives 0 warnings. Every test line is ok and the result is `PASS` (one day = 86.4 million clocks, about 14 seconds on my PC).

- The seconds of `hour x23` are `02` because one button press takes 106 ms. During the 23 presses, 2.4 s passed. The checks after the buttons compare only hours and minutes
- The `0.5 s` line: the first second comes 0.5 s after power-up (because counting starts at the boundary between the first and second half of a second). After that, every 1 s

### Checking the count of 27 MHz

With the default `CLK_HZ` (27 000 000), count how many clocks lie between second pulses and between digit switches.

```verilog
// With the default CLK_HZ (27 000 000), count how many clocks lie between second ticks and between digit switches
module tb_clock27m;
    reg clk = 0;
    reg rst = 1;
    wire [7:0]  seg;
    wire [3:0]  dig;
    wire        sec;
    wire [23:0] now;
    integer cycles = 0, last_sec = 0, last_dig = 0, n_dig = 0;
    reg [3:0] prev_dig = 4'b1000;

    clock u (.clk(clk), .rst(rst), .btn_hour_n(1'b1), .btn_min_n(1'b1), .sync_n(1'b1),
             .seg(seg), .dig(dig), .sec(sec), .now(now));

    always #1 clk = ~clk;

    always @(posedge clk) if (!rst) begin
        cycles <= cycles + 1;
        if (u.en_sec) begin
            $display("sec tick at clock %0d (%0d clocks after the previous one) now=%h", cycles, cycles - last_sec, now);
            last_sec <= cycles;
        end
        if (dig !== prev_dig) begin
            if (n_dig < 5) $display("dig %b -> %b at clock %0d (%0d clocks)", prev_dig, dig, cycles, cycles - last_dig);
            n_dig <= n_dig + 1;
            last_dig <= cycles;
            prev_dig <= dig;
        end
    end

    initial begin
        #6 rst = 0;
        #(2 * 82_000_000) $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_clock27m tb_clock27m.v clock.v tick.v button.v digit.v seg7dec.v
./obj_dir/Vtb_clock27m
```

```text
dig 1000 -> 0100 at clock 27001 (27001 clocks)
dig 0100 -> 0010 at clock 54001 (27000 clocks)
dig 0010 -> 0001 at clock 81001 (27000 clocks)
dig 0001 -> 1000 at clock 108001 (27000 clocks)
dig 1000 -> 0100 at clock 135001 (27000 clocks)
sec tick at clock 13500000 (13500000 clocks after the previous one) now=000000
sec tick at clock 40500000 (27000000 clocks after the previous one) now=000001
sec tick at clock 67500000 (27000000 clocks after the previous one) now=000002
```

The seconds switched every 27 000 000 clocks (= 1 s) and the digits every 27 000 clocks (= 1 ms).

### Synthesis

```bash
# bash on WSL2
yosys -p "read_verilog top.v clock.v tick.v button.v digit.v seg7dec.v; synth_gowin -top top; stat"
```

| Kind | Count |
| --- | --- |
| LUT (LUT1–LUT4) | 90 (19 + 13 + 9 + 49) |
| Flip-flops (DFFE, DFFR, DFFRE, DFFS, DFFSE) | 110 (4 + 64 + 30 + 6 + 6) |
| Carry circuits (ALU) | 86 |
| I/O buffers (IBUF, OBUF) | 4 + 13 |

The GW1NR-9 has 8640 LUTs and 6480 flip-flops (Sipeed's Tang Nano 9K page), so both fit in 1–2 %.
To program it, run place-and-route (nextpnr or the Gowin IDE) to make an `.fs`, and write it with `openFPGALoader` (8-4). For this exercise, making the `.fs` with nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3) was checked (Yosys 0.70+16 counted LUT 113 and ALU 90. Programming has not been done).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | connect DIO0–DIO3 to the digit signals (before the base resistors of the DIG1–DIG4 transistors) and DIO4 to `sec`. DIO at 3.3 V. Common GND (0-4) |
| Patterns | DIO5 as output. Normally H; only when "pressed", output L for 50 ms (in place of the top-of-the-hour signal). It is pulled up inside the FPGA, so `sync_n` stays H even with the AD3 removed |
| Watching the digit switching | time base 1 ms/div, sample rate 100 kS/s. Trigger on the rising edge of DIO0 |
| Watching the seconds | time base 500 ms/div, sample rate 1 kS/s. Trigger on the rising edge of DIO4 |

The sample rate is much faster than 4 times the fastest change to watch (1 ms of the digit switching, 0.5 s of the seconds).

## Expected Logic screen

### Digit switching

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/04-clock-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Digits lit 1 ms each in turn, 4 ms cycle
device: ad3
time: 1ms/div
start: -1ms
sample: 100kHz
signals:
  DIG1: dio0 pattern 01000100010 bit 1ms from -1ms
  DIG2: dio1 pattern 00100010001 bit 1ms from -1ms
  DIG3: dio2 pattern 00010001000 bit 1ms from -1ms
  DIG4: dio3 pattern 00001000100 bit 1ms from -1ms
cursors: [0.5ms, 4.5ms]
trigger: DIG1 rising at 0s
```

</details>

Each digit lights for 1 ms once every 4 ms (duty cycle 1/4). The cursor spacing of 4 ms is the period at which one digit lights, and 1/ΔX = 250 Hz.
The eye sees flicker only below a few tens of Hz, so at 250 Hz the 4 digits look lit at the same time.

### Seconds

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/04-clock-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 5 sec is 1 for the first 0.5 s of each 1 s
device: ad3
time: 500ms/div
start: -500ms
sample: 1kHz
signals:
  SEC: dio4 clock 1Hz
cursors: [250ms, 1250ms]
trigger: SEC rising at 0s
```

</details>

`sec` is 1 for the first 0.5 s of each 1 s. The point (dp) of the hours ones digit lights for the same time.

## Values to check

Simulated and calculated values. Not measured on hardware.

| Item | Value | Where it comes from |
| --- | --- | --- |
| Interval of the second pulse | 27 000 000 clocks = 1.000 s | the 27 MHz test |
| Interval of the digit switching | 27 000 clocks = 1 ms | the 27 MHz test |
| Period at which one digit lights | 4 ms (250 Hz), duty cycle 1/4 | cursors of Fig. 4 |
| Period of `sec` | 1 s, 1 for 0.5 s | cursors of Fig. 5 |
| After 23:59:59 | 00:00:00 | the one-day test |
| Snap to the hour at 12:29 | 12:00 | the one-day test |
| Snap to the hour at 12:31 | 13:00 | the one-day test |
| Snap to the hour at 23:45 | 00:00 | the one-day test |
| Current of one segment (during the 1 ms it is lit) | 4–6 mA (estimate) | calculation below |
| Current gathered in one digit (all 8 lit, "8.") | 30–50 mA (estimate) | (same) |
| Base current of the 2SC1815 | about 2.6 mA (estimate) | (3.3 − 0.75) / 1 kΩ |

The segment current is estimated as (H voltage of the FPGA − forward voltage of the LED − saturation voltage of the transistor) / 220 Ω.
The H voltage is 2.9–3.3 V at 8 mA drive (estimate, not checked in Gowin's documents), the forward voltage of the LED is 1.8–2.3 V in the OSL40562-LR table (at 20 mA; lower at 5 mA), and the saturation voltage is about 0.1 V.
(2.9 − 1.9 − 0.1) / 220 = 4.1 mA, (3.3 − 1.9 − 0.1) / 220 = 5.9 mA. On hardware, measure the voltage across the 220 Ω and add it here.

- Even at 5 mA while lit, one digit lights only 1/4 of the time, so the average is about 1.5 mA. If it is dim, change 220 Ω to 150 Ω (6–9 mA, within the table's maximum of 20 mA)
- The 30–50 mA gathered in one digit is within the 150 mA maximum collector current of the 2SC1815. Up to about 18 times the base current of 2.6 mA it saturates (a ratio well below the minimum hFE of 70 of the 2SC1815)

### Drift per day

The accuracy of the clock is set by the accuracy of the clock it counts. If the oscillator is off by ±k ppm, the clock drifts by ±0.0864 × k seconds per day (86 400 s) (calculated value).

| Clock | Drift per day (calculated value) |
| --- | --- |
| ±50 ppm | ±4.3 s |
| ±20 ppm (a common value for 32.768 kHz watch crystals) | ±1.7 s |

The ppm of the 27 MHz oscillator of the Tang Nano 9K could not be confirmed on Sipeed's page. As in 5-12, measure `sec` with the AD3 over a long time to get the ppm.
The top-of-the-hour signal sets the seconds back to 0 every hour, so the error never grows beyond one hour's drift (±0.18 s at ±50 ppm).

## Verification by simulation (including items out of scope)

The 8 Verilog files of the text (`tick.v` `button.v` `digit.v` `seg7dec.v` `clock.v` `top.v`
`tb_clock.v` `tb_clock27m.v`) were extracted and run again with Verilator 5.042 and Yosys 0.33. They are in sim/04-clock.v (`clock.v`), sim/04-clock-tick.v,
sim/04-clock-button.v, sim/04-clock-digit.v, sim/04-clock-seg7dec.v, sim/04-clock-top.v,
sim/04-clock-tb.v (`tb_clock`) and sim/04-clock-27m-tb.v (`tb_clock27m`).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `clock.v` and 5 others / `top` as top level) | 0 warnings | 0 / 0 | Agrees |
| one-day test (`tb_clock`) | all 11 lines ok, PASS (about 14 seconds here) | all 11 lines the same values, PASS (13.6 seconds) | Agrees |
| interval of the second pulse (27 MHz) | first 13 500 000, then 27 000 000 clocks | the same (13 500 000, 40 500 000, 67 500 000) | Agrees |
| digit switching | every 27 000 clocks | 27 001, then 27 000 | Agrees |
| synthesis LUT | 90 (19 + 13 + 9 + 49) | the same | Agrees |
| synthesis FF | 110 (4 + 64 + 30 + 6 + 6) | the same | Agrees |
| synthesis ALU, IBUF, OBUF | 86, 4, 13 | the same | Agrees |
| drift per day | ±4.3 s at ±50 ppm, ±1.7 s at ±20 ppm | 0.0864 × 50 = 4.32, 0.0864 × 20 = 1.73 | Agrees |
| base current | about 2.6 mA | (3.3 − 0.75) ÷ 1 kΩ = 2.55 mA | Agrees |

| synthesis (Yosys 0.70+16) | LUT 90 (19 + 13 + 9 + 49), FF 110, ALU 86, IBUF, OBUF 4, 13 | LUT 113 (LUT1 33 + LUT2 16 + LUT3 15 + LUT4 49), MUX2_LUT 30, FF 110 (4 + 64 + 30 + 6 + 6), ALU 90, IBUF 4, OBUF 13 | Close (version difference. More LUT and ALU. FF, IBUF, OBUF the same) |
| place-and-route (nextpnr-himbaechel 0.11.1-63, `--freq 27`) | (not in the text) | `Max frequency` 116.54–133.12 MHz (4 runs: `--seed` 1, 2, 3 and none; 120.98 MHz without a seed), all PASS at 27.00 MHz. LUT4 223, ALU 110, DFF 110, IOB 17 | Supplementary |
| `gowin_pack` | makes a bitstream (programming not done) | the `.fs` was made | Agrees |

Place-and-route was run with Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63 of the OSS CAD Suite (the constraint file of the text was placed at sim/04-clock.cst).
The LUT4 223 and ALU 110 of nextpnr read as LUT 113 plus ALU 110 (including those at the entry and exit of the carry chains).
Values not checked: lighting on hardware, the segment current (4–6 mA), the ppm of the oscillator, and the AD3 measurements of Fig. 4 and Fig. 5.

## Sources

Original work.

- Pinout and dimensions of the OSL40562-LR: page 2 of the OptoSupply datasheet (Akizuki Denshi Tsusho [https://akizukidenshi.com/goodsaffix/OSL40562-LR.pdf](https://akizukidenshi.com/goodsaffix/OSL40562-LR.pdf))
- Clock (pin 52) and buttons (pins 3 and 4) of the Tang Nano 9K, and how to write the constraint file: `led/src/9K_LED_project.cst` and `uart/src/top.cst` of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
- Number of LUTs and flip-flops of the GW1NR-9: Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- Maximum ratings and hFE of the 2SC1815: Toshiba datasheet
