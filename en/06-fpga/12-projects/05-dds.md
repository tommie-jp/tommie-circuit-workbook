---
book: fpga
chapter: 12
id: 12-5
title: DDS signal generator
tier: 300
source: 自作
board: BB
device: FPGA
ja: 320d994db07d4c04c8603173fd40d50a40a76403
---

# 12-5 DDS signal generator

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was run in Verilator through a test that reports its own pass or fail, and the 65 536 output values were put through an FFT in Python to check the spectrum.
> Synthesis for the Tang Nano 20K FPGA (GW2AR-18) and for the 9K FPGA (GW1NR-9) with yosys `synth_gowin`, place-and-route with nextpnr and the bitstream with `gowin_pack` all went through. Programming the board, the R-2R output and measurement with the AD3 have not been done.
> The "Values to check" are simulated and calculated values (the values for the R-2R and the oscilloscope input capacitance are estimates), not measured values.

**DDS** (Direct Digital Synthesis) is a method that keeps adding a fixed number every clock to a number that represents the phase, and looks up a sine table with that phase to make the wave.
The basics are covered in exercise 10-8 (DDS — making a sine wave by adding to the phase) (it did not exist yet when this exercise was written). This exercise puts it together into one signal generator.
To build it with the Tang Nano 9K, open "Building it with the Tang Nano 9K" after the wiring diagram (8-2).

- Run a 32-bit **phase accumulator** on the **27 MHz** clock of the Tang Nano 20K
- Look up a **sine table of 1024 words × 8 bits** held in block RAM with the top 10 bits of the phase. The table is made in Python and read with `$readmemh` (10-1, 8-24)
- Turn 8 pins into a voltage of 0–3.3 V with an **R-2R resistor network** (10 kΩ and 20 kΩ)
- Set the frequency by choosing one of 4 presets (1 kHz, 10 kHz, 100 kHz, 1 MHz) with the board's button, or by sending 8 hex digits from the PC over UART
- Look at the output wave with the AD3 Scope, and at quantization and spurs (lines that stand at frequencies other than the wanted one) with Spectrum

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Phase accumulator | 32 bits | The frequency step is 27 MHz ÷ 2^32 = 0.00629 Hz. For ordinary use the step does not matter |
| Table | 1024 words × 8 bits, one period (looked up with the top 10 bits of the phase) | Fits in one block RAM (SPX9 of 8-11). The spur from truncating to 10 bits is about −60 dBc, smaller than the 8-bit quantization noise (SINAD 49.9 dB) |
| DAC | 8-bit R-2R. R = 10 kΩ, 2R = 20 kΩ (both E24, 1 % metal film) | The effect of the pin output resistance (tens of Ω) is small next to 20 kΩ (see "R-2R values" below) |
| Upper limit of the output frequency | 3 MHz or below on a breadboard. With these resistors the amplitude starts to fall from about 0.5 MHz | The bandwidth is set by the R-2R output resistance (10 kΩ) and the oscilloscope input capacitance (see "R-2R values" below) |
| Frequency setting | The button (pin 88) steps through the presets. UART (9600 bps) takes `ftw` as 8 hex digits + newline | The button needs no wiring. The UART uses `uart_rx` of 7-2 at 27 MHz, 9600 bps (−0.12 % in the table of 7-6) |
| Sync output | `sync` = a square wave that is 1 in the first half of the phase (0 to π (pi)), on pin 71 (header position 23) | Used as the oscilloscope trigger. It rises where the sine crosses the middle going up |
| Power supply | From USB-C to the Tang Nano 20K. Away from the PC, 3 AA batteries to the board's `5V` (8-3) | The R-2R runs from the 3.3 V of the pins. Only the battery voltage comes to the + rail, and it is not connected to the R-2R |

The FPGA pins are 3.3 V (0-3). All header pins of the 20K are 3.3 V (8-2).

### Choosing the frequency

Call the phase accumulator `phase` and the number added each clock `ftw` (frequency tuning word). `phase` goes once around in 2^32 (2π of phase).
One turn takes 2^32 ÷ `ftw` clocks, so the output frequency f<sub>out</sub> is

f<sub>out</sub> = `ftw` × f<sub>clk</sub> ÷ 2^32, `ftw` = round(f<sub>out</sub> × 2^32 ÷ f<sub>clk</sub>)

With f<sub>clk</sub> = 27 MHz, raising `ftw` by 1 raises f<sub>out</sub> by 0.006286 Hz. This is the frequency resolution.

| Wanted frequency | `ftw` (decimal) | `ftw` (hex) | Output frequency (calculated) |
| --- | --- | --- | --- |
| 440 Hz | 69 992 | 00011168 | 439.9996 Hz |
| 1 kHz (preset 0) | 159 073 | 00026D61 | 1000.0009 Hz |
| 10 kHz (preset 1) | 1 590 729 | 001845C9 | 10 000.0023 Hz |
| 100 kHz (preset 2) | 15 907 286 | 00F2B9D6 | 99 999.9982 Hz |
| 1 MHz (preset 3) | 159 072 863 | 097B425F | 1 000 000.0012 Hz |

By the sampling theorem, only frequencies below half of f<sub>clk</sub> (13.5 MHz) can be produced, and in practice 4 or more points per period (6.75 MHz or below) is a rough guide.
This exercise keeps to the range of the breadboard (3 MHz or below).

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/plantuml/05-dds.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Add ftw to the phase every clock, look up the sine table with its top 10 bits, and make a voltage with the R-2R

rectangle "clk\n27 MHz" as CLK
rectangle "button\n(pin 88)" as BTN
rectangle "UART receive\n9600 bps" as RX
rectangle "ftw_cmd\n4 presets\n8 hex digits + newline" as CMD #FFF8E1
rectangle "phase\n32 bits\nphase + ftw" as ACC #FFF8E1
rectangle "sine table\n1024 words × 8 bits\n(block RAM)" as ROM #E6F4EA
rectangle "dac[7:0]" as DAC
rectangle "R-2R\n10 kΩ / 20 kΩ" as R2R #E6F4EA
rectangle "output\n0 to 3.3 V" as OUT
rectangle "sync\n(pin 71)" as SYNC

CLK --> ACC
BTN --> CMD : next preset
RX --> CMD : characters
CMD --> ACC : ftw
ACC --> ROM : phase[31:22]
ACC --> SYNC : inverted phase[31]
ROM --> DAC
DAC --> R2R
R2R --> OUT
@enduml
```

</details>

- `phase` wraps around at 2^32. One wrap is one period, and `sync` rises once each time
- The table is looked up with the top 10 bits of `phase` (`phase[31:22]`). The lower 22 bits are there only for the fineness of the frequency
- The table output is registered on the clock (8-11). `dac` lags `phase` by 1 clock (37 ns)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/circuit/05-dds-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 An R-2R network turns 8 pins into 0 to 3.3 V
parts:
  U1: tang-nano-20k 3,8.5 mirror
  G0: ground 1.5,7.3
  RT: resistor 5,3 5,5 20k
  GT: ground 5,5
  R0: resistor 7,3 7,5 20k
  R1: resistor 9,3 9,5 20k
  R2: resistor 11,3 11,5 20k
  R3: resistor 13,3 13,5 20k
  R4: resistor 15,3 15,5 20k
  R5: resistor 17,3 17,5 20k
  R6: resistor 19,3 19,5 20k
  R7: resistor 21,3 21,5 20k
  R8: resistor 7,3 9,3 10k
  R9: resistor 9,3 11,3 10k
  R10: resistor 11,3 13,3 10k
  R11: resistor 13,3 15,3 10k
  R12: resistor 15,3 17,3 10k
  R13: resistor 17,3 19,3 10k
  R14: resistor 19,3 21,3 10k
  SYNC: port 1,10.5
  AD:
    type: device
    at: 25,3
    label: AD3
    pins: [1+, 2+, 1-, 2-, GND]
  SYNC: port 23,2.75
  G1: ground 23.5,4
wires:
  - 5,3 -- 7,3
  - U1.IO73 -- 7,6.25 -- 7,5
  - U1.IO74 -- 9,6.5 -- 9,5
  - U1.IO77 -- 11,7.25 -- 11,5
  - U1.IO27 -- 13,8 -- 13,5
  - U1.IO28 -- 15,8.25 -- 15,5
  - U1.IO25 -- 17,8.5 -- 17,5
  - U1.IO26 -- 19,8.75 -- 19,5
  - U1.IO29 -- 21,9 -- 21,5
  - U1.IO71 -- 1,10.5
  - U1.GND39 -| 1.5,7.3
  - 21,3 -- 22,3 |- AD.1+
  - AD.2+ -- 23,2.75
  - AD.1- -- 23.5,3
  - AD.2- -- 23.5,3.25
  - AD.GND -- 23.5,3.5
  - 23.5,3 -- 23.5,3.25 -- 23.5,3.5 -- 23.5,4
```

</details>

- In the R-2R, each `dac[k]` enters a node through 20 kΩ (R<sub>k</sub>), and the nodes are joined by 10 kΩ (R<sub>8</sub>–R<sub>14</sub>). The leftmost node goes to GND through 20 kΩ (R<sub>T</sub>)
- The voltage of the rightmost node is V<sub>out</sub> = 3.3 V × `dac` ÷ 256 (when a pin's H is exactly 3.3 V). `dac` = 255 gives 3.287 V, 128 gives 1.650 V
- Looking left from any node gives 20 kΩ ‖ 20 kΩ = 10 kΩ, so the weight doubles at each node to the right. The resistance seen from the output (output resistance) is R = 10 kΩ
- The pin names of U1 are the FPGA pin numbers on the Sipeed pinout diagram with `IO` in front (8-25). The figure mirrors U1 left to right so that the column of positions 01–20 faces right. Positions 06, 07 and 15–18 also connect to the board's LEDs, so they are not used. IO75 (position 03) is wired on the board to the BL616's boot strap (BOOT), so it is not used (8-2). IO85 (position 04) goes to the TF card slot and IO52, IO53 (positions 21 and 22) to the HDMI EDID lines (pulled up on the board), so they are avoided too (8-2)
- The AD3 watches the output on 1+ and `sync` on 2+. 1− and 2− are GND
- Pins not in the figure: the 27 MHz clock (pin 4), the button (pin 88, 1 when pressed) and the USB serial receive line (pin 70) are connected to the FPGA on the board (8-25)

### R-2R values

Two conditions decide the resistors.

1. **Pin output resistance**: an FPGA pin is not an ideal voltage source; it has an output resistance of tens of Ω (estimated at 25–50 Ω; not checked against the Gowin documents).
   In series with 2R, it shifts the weights. Assuming the same output resistance on all 8 pins, the node equations were solved (calculated values)
2. **Bandwidth**: the R-2R output looks like a voltage source behind a 10 kΩ (= R) resistor. The AD3 input (1 MΩ ‖ 24 pF, AD3 specification) and the capacitance of the breadboard and wires (a few pF, estimate) connect to it.
   Taking about 30 pF in total, the cutoff frequency of the first-order low-pass is f<sub>c</sub> = 1 ÷ (2π × R × 30 pF)

| R / 2R | Max DNL, pin output resistance 25 Ω | Max DNL, 50 Ω | f<sub>c</sub> (30 pF) | At 1 MHz | At 3 MHz |
| --- | --- | --- | --- | --- | --- |
| 10 kΩ / 20 kΩ (this exercise) | 0.10 LSB | 0.21 LSB | 531 kHz | −6.6 dB | −15.2 dB |
| 1.5 kΩ / 3 kΩ | 0.68 LSB (estimate) | 1.35 LSB (estimate) | 3.5 MHz | −0.3 dB | −2.4 dB |
| 1 kΩ / 2 kΩ | 1.02 LSB | 2.03 LSB | 5.3 MHz | −0.2 dB | −1.0 dB |

DNL (differential nonlinearity) is how far the voltage step between neighboring codes is from 1 LSB (3.3 V ÷ 256 = 12.9 mV). Past 1 LSB, the voltage can drop at the next code up (the output is no longer monotonic).
This exercise chose 10 kΩ / 20 kΩ for accuracy. In exchange, the amplitude halves (−6.6 dB) at 1 MHz. To get a flat output up to 3 MHz, change to 1.5 kΩ / 3 kΩ, or put a wide-band buffer after the R-2R (not covered in this exercise).
Even a 1 % resistor error can shift the top bit by about 1.3 LSB (128 LSB × 1 %), so use 0.1 % resistors to tighten the DNL.

## Parts

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Powered from USB-C, connected to the PC by USB serial |
| R0–R7, RT | 20 kΩ (E24), 1 %, 1/4 W | 9 | 2R of the R-2R |
| R8–R14 | 10 kΩ (E24), 1 %, 1/4 W | 7 | R of the R-2R |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | about 18 | including the 3 for the battery + |
| BAT | 3 AA batteries and battery box (4.5 V) | 1 | Power supply when running away from the PC (8-3) |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the 5 V from USB flowing into the batteries |
| AD | Analog Discovery 3 | 1 | Scope watches the output on 1 and `sync` on 2. Spectrum watches 1 |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V into an FPGA pin destroys it (0-3).
The R-2R runs from the 3.3 V of the FPGA pins. Only the battery voltage when running on batteries (about 4.2 V) comes to the + rail of the breadboard.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/breadboard/05-dds-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 R-2R on right half, 20K fed by USB-C or battery
board: full
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 3x AA 4.5V
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  R7: resistor e33 f33 20k
  R6: resistor e36 f36 20k
  R5: resistor e39 f39 20k
  R4: resistor e42 f42 20k
  R3: resistor e45 f45 20k
  R2: resistor e48 f48 20k
  R1: resistor e51 f51 20k
  R0: resistor e54 f54 20k
  RT: resistor d54 d57 20k
  R14: resistor c33 c36 10k
  R13: resistor b36 b39 10k
  R12: resistor c39 c42 10k
  R11: resistor b42 b45 10k
  R10: resistor c45 c48 10k
  R9: resistor b48 b51 10k
  R8: resistor c51 c54 10k
  AD:
    type: device
    at: top
    label: AD3
    pins: [GND, 1-, 2-, 2+, 1+]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - a57 -- -t57 black
  - j21 -- j33 purple [h10, v12, h220]
  - j20 -- j36 blue [h10, v19, h300]
  - j19 -- j39 green [h10, v26, h380]
  - j18 -- j42 yellow [h10, v33, h460]
  - j17 -- j45 orange [h10, v40, h540]
  - j14 -- j48 brown [h10, v47, h660]
  - j11 -- j51 gray [h10, v54, h780]
  - j10 -- j54 white [h10, v61, h860]
  - AD.GND -- -t22 black
  - AD.1- -- -t24 black
  - AD.2- -- -t26 black
  - AD.2+ -- a27 pink
  - AD.1+ -- a33 green
```

</details>

- The Tang Nano 20K straddles the gap in rows b and h, starting at column 10, leaving columns 1–9 on the left free for the batteries and diode (`@ b10`, as in 8-3). Positions 01–20 are the lower row (row h), leaving 2 holes, rows i and j, outside. Take each wire from row j
- The 8 `dac` wires come from IO73, IO74, IO77 (positions 01, 02, 05) and 8–12 (IO27, IO28, IO25, IO26, IO29). IO75 (position 03) reaches the BL616 BOOT and IO85 (position 04) the TF card (8-2), so after position 02 the assignment jumps to 05; IO15, IO16 (positions 06 and 07) and 15–18 (IO17–IO20) also connect to the board's LEDs (8-25), so after pin 5 it jumps to pin 8
- The R-2R is laid out mirrored from the schematic. R<sub>7</sub> of `dac[7]` (position 12, column 21) is at column 33 on the left, and R<sub>0</sub> of `dac[0]` (position 01, column 10) at column 54 on the right. This nests the 8 wires. The inner wires (purple) run shallow and the outer wires (white) run deeper toward the lower edge of the board, so no two wires cross
- The right edge of the 20K board comes to column 29, so the R-2R is built in columns 33–57
- The 2R resistors (R<sub>0</sub>–R<sub>7</sub>) stand vertically across the gap. The wires from the FPGA come to the lower half (f–j), and the upper half (a–e) holds the R-2R nodes. The R resistors (R<sub>8</sub>–R<sub>14</sub>) join the nodes, alternating between rows b and c
- R<sub>T</sub> goes from the node at column 54 to column 57. Column 57 goes down to the GND rail
- The output goes from the node at column 33 (the `dac[7]` node) to 1+ of the AD3. `sync` goes from column 27 of the upper half (position 23, `IO71`) to 2+. IO52, IO53 (positions 21 and 22) also reach the HDMI EDID lines, so they were avoided (8-2). The AD3 pins are ordered GND, 1−, 2−, 2+, 1+ from the left, in the order of the columns they plug into (no wires cross)
- Wire colors: black is GND only. The 8 wires from the FPGA to the R-2R are, from `dac[0]`, white, gray, brown, orange, yellow, green, blue, purple. Red is only the + from the batteries to the board's `5V`
- The current is at most about 0.11 mA per pin (3.3 V ÷ 30 kΩ). The signal is 3 MHz or below, within the range of the breadboard
- The battery wiring is the same as 8-3. The battery + goes into column 1, through D<sub>1</sub> (`b1` is the anode, `b5` the cathode) to the upper + rail, and from the + rail to the board's `5V` (position 40, column 10). The board's GND (position 39, column 11) goes to the upper − rail.
  D<sub>1</sub> blocks reverse current when USB and the batteries are connected at the same time. Whether the board runs when fed from the `5V` pin has not been checked (8-3). On batteries alone the frequency cannot be set by UART, so choose a preset with the button

### Building it with the Tang Nano 9K

<details><summary>9K schematic, wiring diagram, pin mapping and constraint file (Fig. 6, Fig. 7)</summary>

The 9K (8-2) straddles the gap in rows b and i (`@ b10`, as in Fig. 4 of 8-3). The batteries and diode go in columns 1–5 on the left.
The R-2R is built 6 columns to the right of the 20K figure (columns 39–63), and `dac` uses header positions 13–20 of the 9K.
As with the 20K, the schematic mirrors U1 left to right so that the column of positions 01–24 of the 9K faces right.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/circuit/05-dds-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 6 With Tang Nano 9K, R-2R turns 8 pins into a voltage
parts:
  U1: tang-nano-9k 3,6 mirror
  G0: ground 1.5,9.5
  RT: resistor 5,3 5,5 20k
  GT: ground 5,5
  R0: resistor 7,3 7,5 20k
  R1: resistor 9,3 9,5 20k
  R2: resistor 11,3 11,5 20k
  R3: resistor 13,3 13,5 20k
  R4: resistor 15,3 15,5 20k
  R5: resistor 17,3 17,5 20k
  R6: resistor 19,3 19,5 20k
  R7: resistor 21,3 21,5 20k
  R8: resistor 7,3 9,3 10k
  R9: resistor 9,3 11,3 10k
  R10: resistor 11,3 13,3 10k
  R11: resistor 13,3 15,3 10k
  R12: resistor 15,3 17,3 10k
  R13: resistor 17,3 19,3 10k
  R14: resistor 19,3 21,3 10k
  SYNC: port 1,8.5
  AD:
    type: device
    at: 25,3
    label: AD3
    pins: [1+, 2+, 1-, 2-, GND]
  SYNC: port 23,2.75
  G1: ground 23.5,4
wires:
  - 5,3 -- 7,3
  - U1.IO40 -- 7,6.25 -- 7,5
  - U1.IO35 -- 9,6.5 -- 9,5
  - U1.IO41 -- 11,6.75 -- 11,5
  - U1.IO42 -- 13,7 -- 13,5
  - U1.IO51 -- 15,7.25 -- 15,5
  - U1.IO53 -- 17,7.5 -- 17,5
  - U1.IO54 -- 19,7.75 -- 19,5
  - U1.IO55 -- 21,8 -- 21,5
  - U1.IO32 -- 1,8.5
  - U1.GND -| 1.5,9.5
  - 21,3 -- 22,3 |- AD.1+
  - AD.2+ -- 23,2.75
  - AD.1- -- 23.5,3
  - AD.2- -- 23.5,3.25
  - AD.GND -- 23.5,3.5
  - 23.5,3 -- 23.5,3.25 -- 23.5,3.5 -- 23.5,4
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/breadboard/05-dds-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 7 With Tang Nano 9K, R-2R on right half
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 3x AA 4.5V
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  R7: resistor e39 f39 20k
  R6: resistor e42 f42 20k
  R5: resistor e45 f45 20k
  R4: resistor e48 f48 20k
  R3: resistor e51 f51 20k
  R2: resistor e54 f54 20k
  R1: resistor e57 f57 20k
  R0: resistor e60 f60 20k
  RT: resistor d60 d63 20k
  R14: resistor c39 c42 10k
  R13: resistor b42 b45 10k
  R12: resistor c45 c48 10k
  R11: resistor b48 b51 10k
  R10: resistor c51 c54 10k
  R9: resistor b54 b57 10k
  R8: resistor c57 c60 10k
  AD:
    type: device
    at: top
    label: AD3
    pins: [GND, 2+, 1-, 2-, 1+]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - a63 -- -t63 black
  - j29 -- j39 purple [h10, v12, h180]
  - j28 -- j42 blue [h10, v19, h260]
  - j27 -- j45 green [h10, v26, h340]
  - j26 -- j48 yellow [h10, v33, h420]
  - j25 -- j51 orange [h10, v40, h500]
  - j24 -- j54 brown [h10, v47, h580]
  - j23 -- j57 gray [h10, v54, h660]
  - j22 -- j60 white [h10, v61, h740]
  - AD.GND -- -t29 black
  - AD.2+ -- a31 pink
  - AD.1+ -- a39 green
  - AD.1- -- -t36 black
  - AD.2- -- -t37 black
```

</details>

| Signal | 20K header (FPGA pin) | 9K header (FPGA pin) |
| --- | --- | --- |
| `dac[0]` to `dac[3]` | IO73, IO74, IO77, IO27 (positions 01, 02, 05, 08) | IO40, IO35, IO41, IO42 (positions 13–16) |
| `dac[4]` | IO28 (position 09) | IO51 (position 17) |
| `dac[5]` to `dac[7]` | IO25, IO26, IO29 (positions 10–12) | IO53, IO54, IO55 (positions 18–20) |
| `sync` | IO71 (position 23) | IO32 (position 27) |
| `rxd` (USB serial) | on the board (pin 70) | on the board (pin 18) |
| Button | on the board (pin 88, 1 when pressed) | on the board (pin 4, **0 when pressed**) |
| Clock (27 MHz) | on the board (pin 4) | on the board (pin 52) |

- On the 9K, positions 01–24 are the lower row; take each wire from the one hole in row j
- The R-2R is laid out mirrored from the schematic. R<sub>7</sub> of `dac[7]` (position 20) is at column 39 on the left, and R<sub>0</sub> of `dac[0]` (position 13) at column 60 on the right. This nests the 8 wires. The inner wires (purple) run shallow and the outer wires (white) run deeper toward the lower edge of the board, so no two wires cross
- The 2R resistors (R<sub>0</sub>–R<sub>7</sub>) stand vertically across the gap. The wires from the FPGA come to the lower half (f–j), and the upper half (a–e) holds the R-2R nodes. The R resistors (R<sub>8</sub>–R<sub>14</sub>) join the nodes, alternating between rows b and c
- R<sub>T</sub> goes from the node at column 60 to column 63. Column 63 goes down to the GND rail
- The output goes from the node at column 39 (the `dac[7]` node) to 1+ of the AD3. `sync` goes from column 31 of the upper half (position 27, `IO32`) to 2+. The AD3 pins are ordered GND, 2+, 1−, 2−, 1+ from the left, in the order of the columns they plug into (no wires cross)
- The battery wiring is the same as Fig. 4 of 8-3. The battery + goes into column 1, through D<sub>1</sub> (`c1` is the anode, `c5` the cathode) to the upper + rail, and from the + rail to the board's `5V` (column 27).
  D<sub>1</sub> blocks reverse current when USB and the batteries are connected at the same time. Whether the board runs when fed from the `5V` pin has not been checked (8-3). On batteries alone the frequency cannot be set by UART, so choose a preset with the button
- Connect Scope 1 to the node at column 39 and 2 to column 31 (`sync`)
- **`IO79`–`IO86` (BANK3) in the right row of the 9K are 1.8 V**, so they are not used (0-3). All the pins used are in 3.3 V banks
- The 9K button is 0 when pressed, so `top` is used as the top level as it is (`top20k` is not needed). The constraint file `dds.cst` (`sim/05-dds.cst`) is as follows

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn_n" 4;
IO_PORT "btn_n" PULL_MODE=UP;
IO_LOC "rxd" 18;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "dac[0]" 40;
IO_PORT "dac[0]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[1]" 35;
IO_PORT "dac[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[2]" 41;
IO_PORT "dac[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[3]" 42;
IO_PORT "dac[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[4]" 51;
IO_PORT "dac[4]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[5]" 53;
IO_PORT "dac[5]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[6]" 54;
IO_PORT "dac[6]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[7]" 55;
IO_PORT "dac[7]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "sync" 32;
IO_PORT "sync" IO_TYPE=LVCMOS33 DRIVE=8;
```

- Pin 52 (27 MHz) and pin 4 (button) are the same as 12-4. Pin 18 is the line from the board's USB serial (BL702) to the FPGA, the same number as in the Sipeed example (`uart` of TangNano-9K-example)
- The results of synthesis (Yosys 0.33), place-and-route and the bitstream for the 9K are in "Verification by simulation" below. Programming is `openFPGALoader -b tangnano9k` (not run)

</details>

## Verilog

`tick.v` and `button.v` of 12-4 (read the button every 10 ms) and `uart_rx.v` of 7-2 are used as they are. Three new files are written.

### dds.v — phase accumulator and sine table

```verilog
// DDS: add ftw to the phase accumulator every clock, and look up the sine table with the top AW bits of the phase.
// The output frequency is ftw × CLK_HZ / 2^PW. The table puts sine.hex (made by sine.py) into block RAM
module dds #(
    parameter PW = 32,      // number of bits of the phase accumulator
    parameter AW = 10,      // number of address bits of the table (1024 words)
    parameter DW = 8        // number of DAC bits
) (
    input               clk,
    input               rst,
    input      [PW-1:0] ftw,      // phase advance per clock (the frequency setting)
    output reg [DW-1:0] dac,      // value sent to the R-2R
    output              sync      // square wave that is 1 only in the first half of the phase (0 to pi). Used as the trigger
);
    reg [PW-1:0] phase;

    (* rom_style = "block" *)
    reg [DW-1:0] sine [0:(1 << AW) - 1];

    initial $readmemh("sine.hex", sine);

    always @(posedge clk)
        if (rst) phase <= {PW{1'b0}};
        else     phase <= phase + ftw;

    // register the read on the clock (8-11). This puts it into block RAM
    always @(posedge clk)
        dac <= sine[phase[PW-1 -: AW]];

    assign sync = ~phase[PW-1];
endmodule
```

- `phase[PW-1 -: AW]` is the way to write "`AW` bits downward from `PW-1`" (= `phase[31:22]`)
- With `(* rom_style = "block" *)` the 1024-word table becomes one block RAM (in 8-24, without it the table was turned into LUTs)
- `sync` is `~phase[31]`. It is 1 only while `phase` is 0 to 2^31 (phase 0 to π). At address 0 of the table (phase 0) the sine crosses the middle going up, so the rising edge of `sync` lines up with the middle of the sine's upward slope (apart from the 1-clock lag of `dac`)

### sine.py — making the table

```python
#!/usr/bin/env python3
"""Make the DDS sine table (sine.hex). Divide one period into 2^AW words and write them as DW-bit unsigned values.

    python3 sine.py            # 1024 words x 8 bits into sine.hex
    python3 sine.py 12 8 out.hex

Value is floor(M/2 + M/2 x sin(2 pi i / 2^AW) + 0.5), M = 2^DW - 1. Uses 0 to M.
"""
import math
import sys


def table(aw: int, dw: int) -> list[int]:
    n = 1 << aw
    m = (1 << dw) - 1
    return [math.floor(m / 2 + m / 2 * math.sin(2 * math.pi * i / n) + 0.5) for i in range(n)]


def main() -> None:
    aw = int(sys.argv[1]) if len(sys.argv) > 1 else 10
    dw = int(sys.argv[2]) if len(sys.argv) > 2 else 8
    out = sys.argv[3] if len(sys.argv) > 3 else "sine.hex"
    digits = (dw + 3) // 4
    words = table(aw, dw)
    with open(out, "w", encoding="ascii") as f:
        f.write(f"// sine {1 << aw} x {dw} bit (sine.py)\n")
        for w in words:
            f.write(f"{w:0{digits}x}\n")
    print(f"{out}: {len(words)} words, min {min(words)}, max {max(words)}, "
          f"[0] {words[0]:x} [{len(words) // 4}] {words[len(words) // 4]:x}")


if __name__ == "__main__":
    main()
```

```bash
# bash on WSL2
python3 sine.py
```

```text
sine.hex: 1024 words, min 0, max 255, [0] 80 [256] ff
```

Address 0 is 0x80 (128 = the middle), and address 256 (phase π/2) is 0xFF (255 = the top).

### ftw_cmd.v — setting the frequency

```verilog
// Decide the frequency setting (ftw).
//   UART: when a newline (CR or LF) comes after 8 hex digits, those 8 digits become ftw. With more than 8, the last 8
//   Button: each time next goes to 1, select the 4 presets (1 kHz, 10 kHz, 100 kHz, 1 MHz) in turn
module ftw_cmd #(
    parameter [31:0] P0 = 32'd159073,       // 1 kHz   (at 27 MHz)
    parameter [31:0] P1 = 32'd1590729,      // 10 kHz
    parameter [31:0] P2 = 32'd15907286,     // 100 kHz
    parameter [31:0] P3 = 32'd159072863     // 1 MHz
) (
    input             clk,
    input             rst,
    input       [7:0] rx_data,
    input             rx_valid,
    input             next,
    output reg [31:0] ftw
);
    reg [31:0] acc;     // shifts in the received hex digits from the left
    reg [3:0]  ndig;    // number of digits received in a row (stops at 8)
    reg [1:0]  sel;     // current preset

    wire is_dec = (rx_data >= "0") && (rx_data <= "9");
    wire is_hex = is_dec || ((rx_data >= "a") && (rx_data <= "f"))
                         || ((rx_data >= "A") && (rx_data <= "F"));
    wire [3:0] nib = is_dec ? rx_data[3:0] : rx_data[3:0] + 4'd9;    // 'a' = 0x61 → 1 + 9 = 10
    wire is_eol = (rx_data == 8'h0d) || (rx_data == 8'h0a);

    function [31:0] preset(input [1:0] k);
        case (k)
            2'd0:    preset = P0;
            2'd1:    preset = P1;
            2'd2:    preset = P2;
            default: preset = P3;
        endcase
    endfunction

    always @(posedge clk)
        if (rst) begin
            ftw  <= P0;
            sel  <= 2'd0;
            acc  <= 32'd0;
            ndig <= 4'd0;
        end else if (next) begin
            sel <= sel + 2'd1;
            ftw <= preset(sel + 2'd1);
        end else if (rx_valid) begin
            if (is_hex) begin
                acc <= {acc[27:0], nib};
                if (ndig != 4'd8) ndig <= ndig + 4'd1;
            end else begin
                if (is_eol && ndig == 4'd8) ftw <= acc;
                ndig <= 4'd0;                 // a newline or any other character resets the digit count to 0
            end
        end
endmodule
```

- Hex characters are `'0'`–`'9'` (0x30–0x39), `'a'`–`'f'` (0x61–0x66) and `'A'`–`'F'` (0x41–0x46). For a digit the lower 4 bits are used as they are; for a letter, adding 9 gives 10–15
- If a newline comes before 8 digits are complete, nothing happens (a typo does not make the frequency jump)
- A character that is not hex discards the digits so far

### top.v — the top level

The pin numbers in the comments of `top` are left as those of the 9K. On the 20K it is wrapped by `top20k` below.

```verilog
// Top level on the Tang Nano 9K. Runs the DDS at 27 MHz and sends 8 pins to the R-2R
module top (
    input        clk,        // pin 52. The board's 27 MHz
    input        btn_n,      // the board's button (pin 4). 0 when pressed. Next preset
    input        rxd,        // pin 18. From the board's USB serial (BL702) to the FPGA
    output [7:0] dac,        // to the R-2R. dac[7] is the MSB (pins 40, 35, 41, 42, 51, 53, 54, 55)
    output       sync        // pin 32. 1 only in the first half of the phase (oscilloscope trigger)
);
    reg [3:0] por;
    initial por = 4'd0;      // reset for the first 15 clocks after power-up (12-4)
    always @(posedge clk)
        if (por != 4'hf) por <= por + 4'd1;
    wire rst = (por != 4'hf);

    wire en_btn, press;
    tick   #(.CLK_HZ(27_000_000), .TICK_HZ(100)) t_btn (.clk(clk), .rst(rst), .en(en_btn));
    button b_next (.clk(clk), .rst(rst), .sample(en_btn), .btn_n(btn_n), .press(press));

    wire [7:0] rx_data;
    wire       rx_valid;
    /* verilator lint_off PINCONNECTEMPTY */    // frame_err and sample are not used
    uart_rx #(.CLK_HZ(27_000_000), .BAUD(9600)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd), .data(rx_data), .valid(rx_valid),
        .frame_err(), .sample());
    /* verilator lint_on PINCONNECTEMPTY */

    wire [31:0] ftw;
    ftw_cmd u_cmd (.clk(clk), .rst(rst), .rx_data(rx_data), .rx_valid(rx_valid), .next(press), .ftw(ftw));

    dds u_dds (.clk(clk), .rst(rst), .ftw(ftw), .dac(dac), .sync(sync));
endmodule
```

### top20k — the wrapper that puts it on the Tang Nano 20K

`top.v` is not changed; it goes inside a wrapper that inverts the button (`top20k`, `sim/05-dds-20k.v`; the same form as 11-12). The 20K button is 1 when pressed, so it is inverted into `btn_n`.

```verilog
// Wrapper that puts the top of 12-5 on the Tang Nano 20K. The 20K button is 1 when pressed, so invert it into btn_n
module top20k (
    input        clk,      // pin 4. 27 MHz
    input        btn,      // pin 88. S1 (1 when pressed)
    input        rxd,      // pin 70. From the board's USB serial (BL616) to the FPGA
    output [7:0] dac,      // header positions 01, 02, 05, 08-12 (FPGA pins 73, 74, 77, 27, 28, 25, 26, 29)
    output       sync      // header position 23 (FPGA pin 71)
);
    top u (.clk(clk), .btn_n(~btn), .rxd(rxd), .dac(dac), .sync(sync));
endmodule
```

### Pin assignment (`dds-20k.cst`)

The whole file is `sim/05-dds-20k.cst`.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "rxd" 70;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "dac[0]" 73;
IO_PORT "dac[0]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[1]" 74;
IO_PORT "dac[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[2]" 77;
IO_PORT "dac[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[3]" 27;
IO_PORT "dac[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[4]" 28;
IO_PORT "dac[4]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[5]" 25;
IO_PORT "dac[5]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[6]" 26;
IO_PORT "dac[6]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dac[7]" 29;
IO_PORT "dac[7]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "sync" 71;
IO_PORT "sync" IO_TYPE=LVCMOS33 DRIVE=8;
```

- Pin 4 (27 MHz) and pin 88 (button, 1 when pressed) are wired on the board (8-25). The button gets `PULL_MODE=DOWN` (to read 0 while not pressed). Pin 70 is the line from the board's USB serial (BL616) to the FPGA (8-25)
- The 8 `dac` pins and `sync` are `DRIVE=8` (8 mA). The current into the R-2R is about 0.11 mA, so this is more than enough
- Synthesis is `synth_gowin -family gw2a -top top20k`; how to change the device names is in 8-25. `-family` went through with Yosys 0.70+16 (OSS CAD Suite). Yosys 0.33 does not know this option, so it cannot be used to synthesize for the 20K.
  Synthesis, place-and-route and the bitstream went through with the 3 steps for the 20K (8-25) (see "Verification by simulation" below). Programming the 20K and the R-2R output have not been checked

## Run it

### Testing the frequency, button and UART

`tb_dds` runs `top` as it is at 27 MHz. It treats one clock as one period of 27 MHz, counts the rising edges of `sync` and compares them with the number expected from `ftw`.

```verilog
// Run top on a 27 MHz clock and check the frequency, button and UART settings.
// At the end write 65 536 clocks of dac for 2 cases, 1 MHz and 100 kHz (look at the spectrum with fft.py)
module tb_dds;
    reg  clk = 0;
    reg  btn_n = 1;
    reg  rxd = 1;
    wire [7:0] dac;
    wire       sync;
    integer errors = 0;

    top dut (.clk(clk), .btn_n(btn_n), .rxd(rxd), .dac(dac), .sync(sync));

    always #1 clk = ~clk;                       // 1 period = 1 clock (treated as 27 MHz)

    task clocks(input integer n);
        repeat (n) @(posedge clk);
    endtask

    // count the rising edges of sync in n clocks and compare with the number expected from ftw
    task count_sync(input integer n, input [8*16-1:0] what);
        integer i, edges;
        reg prev;
        real want;
        begin
            edges = 0;
            prev  = sync;
            for (i = 0; i < n; i = i + 1) begin
                @(posedge clk);
                if (sync && !prev) edges = edges + 1;
                prev = sync;
            end
            want = n * (dut.ftw / 4294967296.0);
            if (edges < want - 1.0 || edges > want + 1.0) begin
                $display("NG %0s: ftw=%0d  %0d edges in %0d clocks (want %.2f)", what, dut.ftw, edges, n, want);
                errors = errors + 1;
            end else
                $display("ok %0s: ftw=%0d  %0d edges in %0d clocks (want %.2f) -> %.3f Hz",
                         what, dut.ftw, edges, n, want, dut.ftw * 27.0e6 / 4294967296.0);
        end
    endtask

    task expect_ftw(input [31:0] want, input [8*16-1:0] what);
        if (dut.ftw !== want) begin
            $display("NG %0s: ftw=%h (want %h)", what, dut.ftw, want);
            errors = errors + 1;
        end else
            $display("ok %0s: ftw=%h", what, dut.ftw);
    endtask

    // press for 50 ms, release for 50 ms (as in 12-4)
    task press;
        begin
            btn_n = 0; clocks(27_000 * 50);
            btn_n = 1; clocks(27_000 * 50);
        end
    endtask

    // send 1 character at 9600 bps (1 bit = 2812 clocks)
    task send(input [7:0] c);
        integer i;
        begin
            rxd = 0; clocks(2812);
            for (i = 0; i < 8; i = i + 1) begin rxd = c[i]; clocks(2812); end
            rxd = 1; clocks(2812 * 2);
        end
    endtask

    task send_str(input [8*20-1:0] s, input integer n);
        integer i;
        for (i = n - 1; i >= 0; i = i - 1) send(s[8*i +: 8]);
    endtask

    integer i, fd;
    reg [7:0] lo, hi;
    initial begin
        clocks(20);

        // 1. Right after power-up it is 1 kHz. Does one period produce 0 to 255?
        expect_ftw(32'd159073, "reset = 1 kHz");
        lo = 255; hi = 0;
        for (i = 0; i < 27_000; i = i + 1) begin
            @(posedge clk);
            if (dac < lo) lo = dac;
            if (dac > hi) hi = dac;
        end
        if (lo != 0 || hi != 255) begin
            $display("NG dac range: %0d..%0d", lo, hi); errors = errors + 1;
        end else
            $display("ok dac range: %0d..%0d", lo, hi);

        // 2. Count the frequency of the 4 presets over 0.1 s (2 700 000 clocks)
        count_sync(2_700_000, "1 kHz");
        press; expect_ftw(32'd1590729,   "button 1");   count_sync(2_700_000, "10 kHz");
        press; expect_ftw(32'd15907286,  "button 2");   count_sync(2_700_000, "100 kHz");
        press; expect_ftw(32'd159072863, "button 3");   count_sync(2_700_000, "1 MHz");
        press; expect_ftw(32'd159073,    "button 4");

        // 3. UART: 8 hex digits + CR LF. Count 440 Hz over 1 s (27 000 000 clocks)
        send_str("00011168\r\n", 10); clocks(100);
        expect_ftw(32'h00011168, "uart 440 Hz");
        count_sync(27_000_000, "440 Hz");

        // 4. Forms that are not accepted
        send_str("1234567\r", 8);   clocks(100); expect_ftw(32'h00011168, "7 digits");
        send_str("0001116G\r", 9);  clocks(100); expect_ftw(32'h00011168, "not hex");
        send_str("ffff097B0000\r", 13); clocks(100); expect_ftw(32'h097B0000, "last 8 of 12");

        // 5. ftw = 2427 × 65 536 (close to 1.000 MHz). In 65 536 clocks the table goes around exactly 2427 times
        clocks(10);
        fd = $fopen("dds_samples.txt", "w");
        for (i = 0; i < 65536; i = i + 1) begin
            @(posedge clk);
            $fdisplay(fd, "%0d", dac);
        end
        $fclose(fd);
        $display("wrote dds_samples.txt (65536 samples, ftw=%h)", dut.ftw);

        // 6. ftw = 243 × 65 536 (100.1 kHz). Likewise into dds_samples_100k.txt
        send_str("00F30000\r", 9); clocks(100);
        expect_ftw(32'h00F30000, "uart 100.1 kHz");
        fd = $fopen("dds_samples_100k.txt", "w");
        for (i = 0; i < 65536; i = i + 1) begin
            @(posedge clk);
            $fdisplay(fd, "%0d", dac);
        end
        $fclose(fd);
        $display("wrote dds_samples_100k.txt (65536 samples, ftw=%h)", dut.ftw);

        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d", errors);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
python3 sine.py
verilator --lint-only -Wall dds.v
verilator --lint-only -Wall ftw_cmd.v
verilator --lint-only -Wall --top-module top top.v dds.v ftw_cmd.v tick.v button.v uart_rx.v
verilator --binary --timing --top-module tb_dds tb_dds.v top.v dds.v ftw_cmd.v tick.v button.v uart_rx.v
./obj_dir/Vtb_dds
```

```text
ok reset = 1 kHz: ftw=00026d61
ok dac range: 0..255
ok 1 kHz: ftw=159073  100 edges in 2700000 clocks (want 100.00) -> 1000.001 Hz
ok button 1: ftw=001845c9
ok 10 kHz: ftw=1590729  1000 edges in 2700000 clocks (want 1000.00) -> 10000.002 Hz
ok button 2: ftw=00f2b9d6
ok 100 kHz: ftw=15907286  10000 edges in 2700000 clocks (want 10000.00) -> 99999.998 Hz
ok button 3: ftw=097b425f
ok 1 MHz: ftw=159072863  100000 edges in 2700000 clocks (want 100000.00) -> 1000000.001 Hz
ok button 4: ftw=00026d61
ok uart 440 Hz: ftw=00011168
ok 440 Hz: ftw=69992  440 edges in 27000000 clocks (want 440.00) -> 440.000 Hz
ok 7 digits: ftw=00011168
ok not hex: ftw=00011168
ok last 8 of 12: ftw=097b0000
wrote dds_samples.txt (65536 samples, ftw=097b0000)
ok uart 100.1 kHz: ftw=00f30000
wrote dds_samples_100k.txt (65536 samples, ftw=00f30000)
PASS
```

All 3 lint runs give 0 warnings. Every test is ok and the result is `PASS` (about 8 seconds on the author's PC).

- The rising edges of `sync` counted over 0.1 s match the calculation for all 4 presets (100, 1000, 10 000, 100 000). 440 Hz gives 440 in 1 s
- At 1 kHz right after power-up, `dac` produces 0 to 255 in one period
- A newline after 7 digits, or a non-hex character (`G`), leaves `ftw` unchanged. Sending 12 digits loads the last 8

### Looking at the spectrum

Run an FFT on the 65 536 points of `dac` written in steps 5 and 6 at the end of the test. Because `ftw` is set to k × 65 536, exactly k periods fit in 65 536 points, and no window is needed
(k = 2427 gives 0.999893 MHz, k = 243 gives 100.113 kHz).

```python
#!/usr/bin/env python3
"""Look at the spectrum of dds_samples.txt written by tb_dds (DAC values, 65 536 points at 27 MHz).

    python3 fft.py [dds_samples.txt]

No window is applied (ftw = k x 65 536, so exactly k periods fit in 65 536 points).
From what is left after removing the fundamental and DC, compute SINAD and ENOB; from the highest spur, SFDR.
Pass or fail is judged by the difference from the 8-bit ideal (SINAD 49.9 dB).
"""
import sys

import numpy as np

FS = 27e6
BITS = 8


def main() -> int:
    path = sys.argv[1] if len(sys.argv) > 1 else "dds_samples.txt"
    x = np.loadtxt(path)
    n = len(x)
    spec = np.abs(np.fft.rfft(x - x.mean())) ** 2
    k0 = int(np.argmax(spec))
    p_sig = spec[k0]
    rest = spec.copy()
    rest[0] = 0.0
    rest[k0] = 0.0
    p_noise = rest.sum()
    sinad = 10 * np.log10(p_sig / p_noise)
    enob = (sinad - 1.76) / 6.02
    order = np.argsort(rest)[::-1]
    print(f"samples {n}, fundamental bin {k0} = {k0 * FS / n / 1e6:.6f} MHz")
    print(f"SINAD {sinad:.2f} dB (ideal {6.02 * BITS + 1.76:.2f} dB for {BITS} bit), ENOB {enob:.2f} bit")
    print("largest spurs (dBc):")
    for k in order[:5]:
        print(f"  {k * FS / n / 1e6:9.6f} MHz  {10 * np.log10(rest[k] / p_sig):7.2f} dBc")
    sfdr = 10 * np.log10(p_sig / rest[order[0]])
    print(f"SFDR {sfdr:.2f} dBc")
    ok = enob > BITS - 0.5 and sfdr > 50.0
    print("PASS" if ok else "FAIL")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
```

```bash
# bash on WSL2
python3 fft.py dds_samples.txt
python3 fft.py dds_samples_100k.txt
```

```text
samples 65536, fundamental bin 2427 = 0.999893 MHz
SINAD 48.79 dB (ideal 49.92 dB for 8 bit), ENOB 7.81 bit
largest spurs (dBc):
   3.109268 MHz   -60.19 dBc
   1.109482 MHz   -60.21 dBc
   5.218643 MHz   -66.21 dBc
   3.218857 MHz   -66.22 dBc
  12.975540 MHz   -66.49 dBc
SFDR 60.19 dBc
PASS
```

```text
samples 65536, fundamental bin 243 = 0.100113 MHz
SINAD 48.79 dB (ideal 49.92 dB for 8 bit), ENOB 7.81 bit
largest spurs (dBc):
   5.584488 MHz   -60.19 dBc
   5.384262 MHz   -60.21 dBc
  11.068863 MHz   -66.21 dBc
  10.868637 MHz   -66.22 dBc
   4.074142 MHz   -66.49 dBc
SFDR 60.19 dBc
PASS
```

| Item | 0.999893 MHz | 100.113 kHz | 8-bit ideal |
| --- | --- | --- | --- |
| SINAD (signal ÷ all noise and distortion) | 48.79 dB | 48.79 dB | 49.92 dB (6.02 × 8 + 1.76) |
| ENOB (effective number of bits) | 7.81 bits | 7.81 bits | 8 bits |
| Highest spur | −60.19 dBc (3.109 MHz) | −60.19 dBc (5.584 MHz) | — |
| SFDR | 60.19 dBc | 60.19 dBc | — |

- **Quantization**: an 8-bit DAC, even an ideal one, puts noise 49.9 dB below the signal (the ideal SINAD). The simulated 48.79 dB is 1.1 dB worse. The difference is the spurs described next
- **Phase truncation**: of the 32-bit phase, only 10 bits look up the table, so the discarded 22 bits leave a periodic error in the phase, which becomes spurs.
  The rough size is −6.02 × 10 = −60.2 dBc, in good agreement with the simulated −60.19 dBc. Where they stand depends on `ftw` (at 1 MHz, 1.109 MHz and 3.109 MHz; at 100 kHz, 5.38 MHz and 5.58 MHz)
- With a 4096-word (12-bit) table the same test gave SINAD 49.91 dB and SFDR 67.94 dBc (run with `AW` in `dds.v` set to 12 and the table remade with `sine.py 12 8`).
  The phase-truncation spurs disappear and only the 8-bit quantization is left. It takes 2 block RAMs (SP × 2 in yosys)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Scope | Connect 1 to the R-2R output (the node at column 33) and 2 to `sync` (column 27) (columns 39 and 31 on the 9K). 1− and 2− to GND. Both 1 V/div, trigger on the rising edge of 2 at 1.65 V |
| Viewing 100 kHz | Press the button twice to get 100 kHz (it is 1 kHz right after power-up). Time base 2 µs/div |
| Spectrum | Watch 1. 0–10 MHz, 8192 FFT points (resolution 3.125 kHz), Flat Top window, unit dBm |
| Frequency for the spectrum | Send `097B0000` and a newline from the PC over UART (0.999893 MHz, the same `ftw` as the simulation) |

From the PC, set the USB serial port of the Tang Nano 20K to 9600 bps and send. The name it gets on Linux has not been checked. Below it is written as `/dev/ttyUSB1` (with the BL702 of the 9K it is one of the two that appear, often `/dev/ttyUSB1`; this has not been checked either).

```bash
# bash on WSL2
stty -F /dev/ttyUSB1 9600 raw
printf '097B0000\r' > /dev/ttyUSB1
python3 -c "print(f'{round(440 * 2**32 / 27e6):08X}')"     # ftw for 440 Hz → 00011168
```

## Expected Scope screen

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/scope/05-dds.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 100 kHz sine lags sync by about 10 degrees
time: 2us/div
trigger: ch2 rising 1.65V at -5div
ch1: {wave: sine 100kHz 1.64V offset 1.64V | delay 37ns | rc 300ns, range: 1V/div, position: -2div}
ch2: {wave: square 100kHz 1.65V offset 1.65V, range: 1V/div, position: -2div}
cursors: [0, 2.8us]
measure: [vpp, avg, freq]
```

</details>

- CH1 is the ideal wave of amplitude 1.64 V (127.5 LSB of `dac` × 12.9 mV), passed through the 1-clock lag of `dac` (37 ns) and the first-order low-pass of the R-2R's 10 kΩ and 30 pF (time constant τ (tau) = 300 ns, estimate). The sine lags because of the R-2R and the input capacitance
- At 100 kHz the amplitude drops by only 0.15 dB (Vpp 3.29 V → 3.22 V) and the phase lags by 10.7° (0.30 µs). Cursor X2 at 2.8 µs marks the top, which would be at 2.5 µs (1/4 period) with no lag
- One period is 270 clocks of 27 MHz, a staircase of 270 steps. One step is 37 ns, shorter than the τ of 10 kΩ and 30 pF (300 ns), so on the oscilloscope the steps are not visible and the sine looks smooth (estimate). To see the steps, change to 1 kHz and expand the vertical scale to 20 mV/div (one step is 12.9 mV)

## Expected Spectrum screen

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/spectrum/05-dds.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 5 0.999893 MHz line and truncation spurs (estimate)
device: ad3
sweep: 0-10MHz
samples: 8192
window: flattop
unit: dBm
ref: 15dBm
floor: -75dBm
signal:
  - sine 999.893kHz 7.71dBm
  - sine 1.109482MHz -53.22dBm
  - sine 3.109268MHz -61.55dBm
markers: [999.893kHz, 1.109482MHz, 3.109268MHz]
```

</details>

The height of each line is an estimate: the simulated dBc plus the following 3 terms.

| Line | Simulation (dBc) | Low-pass of R-2R and 30 pF | Hold sinc | Height in the figure |
| --- | --- | --- | --- | --- |
| 0.999893 MHz (the wanted line) | 0 | −6.58 dB | −0.02 dB | 7.71 dBm |
| 1.109482 MHz | −60.21 | −7.30 dB | −0.02 dB | −53.22 dBm |
| 3.109268 MHz | −60.19 | −15.48 dB | −0.19 dB | −61.55 dBm |

The figure's markers read 7.71, −53.21 and −61.36 dBm. 3.109 MHz reads 0.2 dB high because the line falls between FFT points and the top of the Flat Top window is very slightly not flat (a difference in reading on the figure, not in the signal).

- The reference is 14.32 dBm, the sine of amplitude 1.64 V from `dac` converted to power in 50 Ω (the dBm of the AD3 Spectrum is the voltage read as if into 50 Ω)
- **Hold sinc**: the DAC holds the same voltage until the next clock, so a component at frequency f is multiplied by sin(πf/f<sub>clk</sub>) ÷ (πf/f<sub>clk</sub>). At 1 MHz it is −0.02 dB, small
- The floor (−75 dBm) is an estimate that spreads the quantization noise over the resolution width of one AD3 bin (−34.5 dBm spread evenly over 13.5 MHz and read with the Flat Top noise bandwidth of 11.8 kHz → −65 dBm, allowing for the low-pass −7 dB at 1 MHz and the further drop higher up). On hardware, rewrite it after comparing with the AD3's own floor
- Outside the figure: a DC line (1.64 V) stands at 0 Hz. An **image** stands at 27 MHz − 1 MHz = 26 MHz, at about −47.8 dBm after the sinc (−28.3 dB) and the low-pass (−33.8 dB) (estimate; the bandwidth of the AD3 input is not counted)
- There is also a −66 dBc spur at 5.2 MHz, but the low-pass takes it down 20 dB, to −72 dBm, buried in the floor (estimate)

## Values to check

Simulated and calculated values. Not measured on hardware.

| Item | Value | Where it comes from |
| --- | --- | --- |
| Frequency resolution | 27 MHz ÷ 2^32 = 0.006286 Hz | calculation |
| Presets 1 kHz, 10 kHz, 100 kHz, 1 MHz | `sync` 100, 1000, 10 000, 100 000 times in 0.1 s | test |
| `00011168` over UART | 440 times in 1 s (439.9996 Hz) | test |
| Range of `dac` in one period | 0–255 | test |
| Output voltage | 0–3.287 V (amplitude 1.64 V, middle 1.64 V) | calculation (3.3 V × `dac` ÷ 256) |
| SINAD, ENOB | 48.79 dB, 7.81 bits (ideal 49.92 dB) | FFT (`fft.py`) |
| Phase-truncation spur (SFDR) | −60.19 dBc (rough guide −60.2 dBc) | FFT and calculation |
| SFDR with a 4096-word table | 67.94 dBc | FFT |
| R-2R bandwidth | f<sub>c</sub> = 531 kHz (30 pF estimate) | calculation |
| Vpp at 100 kHz | 3.22 V (Fig. 4) | ideal wave of the scope figure |
| Height of the 0.999893 MHz line | 7.71 dBm (Fig. 5, estimate) | calculation |
| Max DNL of the R-2R (output resistance 25–50 Ω) | 0.10–0.21 LSB | calculation solving the node equations |

Numbers to check on hardware: the output Vpp and lag (100 kHz, 1 MHz), the line heights and spurs on Spectrum, and the AD3 floor.
Put the measured CSV next to the exercise file and overlay it on Fig. 4 and Fig. 5 with `data:`.

## Verification by simulation (including items out of scope)

The Verilog and Python of the text were extracted and run with Verilator 5.042, Python 3.12 (numpy 1.26), Yosys 0.33, Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63.
They are kept as `sim/05-dds.v` (`dds.v`), `sim/05-dds-ftw-cmd.v` (`ftw_cmd.v`), `sim/05-dds-top.v` (`top.v`), `sim/05-dds-tb.v` (`tb_dds.v`),
`sim/05-dds-sine.py` (`sine.py`), `sim/05-dds-sine.hex` (`sine.hex`), `sim/05-dds-fft.py` (`fft.py`), `sim/05-dds.cst` (`dds.cst`).
Copies of `tick.v` and `button.v` of 12-4 and `uart_rx.v` of 7-2 are kept as `sim/05-dds-tick.v`, `sim/05-dds-button.v` and `sim/05-dds-uart-rx.v` (same contents as the originals).
To run them, rename the copies to the original names (`dds.v`, `sine.hex` and so on) and gather them in one directory (because `$readmemh` reads `sine.hex`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `dds.v`, `ftw_cmd.v`, `top` as top level) | 0 warnings | 0 / 0 / 0 | Agrees |
| Test (`tb_dds`) | all 16 lines ok, PASS | all 16 lines ok, PASS (7.5 seconds) | Agrees |
| FFT (0.999893 MHz, 100.113 kHz) | SINAD 48.79 dB, SFDR 60.19 dBc | same, PASS | Agrees |
| 4096-word table | SINAD 49.91 dB, SFDR 67.94 dBc | same (run in another directory with `AW` set to 12) | Agrees |
| 9K synthesis (Yosys 0.33) | (table below) | LUT 134 (26 + 30 + 30 + 48), FF 170 (DFF 4 + DFFE 4 + DFFR 62 + DFFRE 85 + DFFS 4 + DFFSE 11), ALU 123, SPX9 1, IBUF 3, OBUF 9 | Supplementary |
| 9K synthesis, 4096 words (Yosys 0.33) | 2 block RAMs | SP × 2 (other counts the same) | Agrees |
| 9K place-and-route (`--freq 27`) | (not in the text) | `Max frequency` 96.46–103.95 MHz (4 runs: `--seed` 1, 2, 3 and unspecified; 99.03 MHz unspecified), all PASS at 27.00 MHz. LUT4 341, ALU 148, DFF 170, BSRAM 1 / 26, IOB 12 | Supplementary |
| 9K `gowin_pack` | a bitstream is produced (programming not done) | `.fs` produced | Agrees |
| 20K synthesis, place-and-route, `.fs` (the `sim/05-dds-20k.v` wrapper and `sim/05-dds-20k.cst`, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63) | goes through | LUT4 393, DFF 170, BSRAM 1 / 46, IOB 12, max frequency 196.46 MHz (PASS at 27 MHz, one run with `--seed` unspecified; run again after moving the pins off IO85 (position 04) and IO52 (position 21), it was 189.25 MHz before) | Agrees |
| R-2R DNL | 0.10, 0.21 LSB with 10 kΩ; 1.02, 2.03 LSB with 1 kΩ | the node equations of 8 nodes solved with numpy | calculation |
| Heights in Fig. 5 | 7.71, −53.22, −61.55 dBm | 14.32 dBm + dBc + low-pass + sinc | calculation |

The GW1NR-9 has 8640 LUTs and 6480 flip-flops, so both stay within 2–4 %. On the 20K (GW2AR-18) it is LUT4 393 / 20 736 and DFF 170 / 15 552, both under 2 %.
Numbers not checked: the hardware output, the pin output resistance (25–50 Ω), the input capacitance (30 pF), the AD3 measurements of Fig. 4 and Fig. 5, and programming and output on the 20K.

## Sources

Original work.

- Clock (pin 4), button (pin 88, 1 when pressed) and USB serial receive (pin 70) of the Tang Nano 20K: the constraint files of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (8-25)
- Clock (pin 52), button (pin 4) and USB serial receive (pin 18) of the Tang Nano 9K: `led/src/9K_LED_project.cst` and `uart/src/top.cst` of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
- AD3 input (1 MΩ ‖ 24 pF): Digilent's Analog Discovery 3 specification
- Rough size of the DDS phase-truncation spur (−6.02 dB × number of table address bits): Analog Devices, "A Technical Tutorial on Digital Signal Synthesis" (1999)
- Number of LUTs and flip-flops of the GW1NR-9: Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
