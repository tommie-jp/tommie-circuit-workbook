---
book: fpga
chapter: 1
id: 1-17
title: Three-state and bidirectional pins (inout)
tier: 200
source: 自作
board: —
device: SIM
ja: 19821f62452a6f95da5da9671ec38b07d5c7ec5d
---

# 1-17 Three-state and bidirectional pins (inout)

Until now, outputs always output 0 or 1. When two circuits share one line, or when one pin both sends and receives, as the SDA of I2C does,
a third state that **lets go of the line** (outputs nothing, neither 0 nor 1) is needed. This is three-state (Z, high impedance).
In Verilog it is written `1'bz`, and a bidirectional pin is declared `inout`.

A circuit in which two buffers share one line and a bidirectional pin are written, and the results are compared between a 4-value simulator (Icarus Verilog) and a 2-value simulator (Verilator).
Where Z remains after synthesis for the Tang Nano 9K is also checked.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- `assign y = oe ? a : 1'bz;` outputs `a` if `oe` is 1 and lets go of the line if it is 0. This part is called a three-state buffer
- Two drivers may be written on one line. Verilog decides the value on the line as follows
  - only one is driving: its value
  - nobody is driving: `z` (left released). With a pull-up (`pullup`) it is 1
  - two drive different values: `x` (undetermined). In hardware this is a short, and a large current flows. **It must not happen**
- An `inout` pin sets `oe` to 1 to output; to read, it sets `oe` to 0 to let go of the line and then reads the pin's value.
  Reading while driving returns your own value
- Never set two or more `oe` to 1 at the same time. Deciding whose turn it is to drive is the job of the circuit
- The SDA of I2C outputs only 0 and lets go for 1 (`assign sda = low ? 1'b0 : 1'bz;`, open drain), and the 1 is made by an external pull-up resistor (7-5)

## Logic diagram

Fig. 1 is a circuit that joins the outputs of two three-state buffers into one line, `bus`. R1 is the pull-up resistor that makes the line 1 when both let go.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/17-tristate-inout.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two 3-state buffers share one line (R1 is a pull-up)
parts:
  a0: port 2,5
  oe0: port 2,7
  U1:
    type: ic3
    at: 7,5
    label: 3-state
    pins: [A, OE, Y]
  a1: port 2,9.5
  oe1: port 2,11.5
  U2:
    type: ic3
    at: 7,9.5
    label: 3-state
    pins: [A, OE, Y]
  VCC: vcc 14,2.5 3.3V
  R1: resistor 14,2.5 14,5 10k
  bus: port 18,5
wires:
  - 2,5 -- U1.A
  - 2,7 -- 7,7 -- U1.OE
  - 2,9.5 -- U2.A
  - 2,11.5 -- 7,11.5 -- U2.OE
  - U1.Y -- 12,5
  - 12,5 -- 14,5
  - 14,5 -- 18,5
  - U2.Y -- 12,9.5
  - 12,9.5 -- 12,5
style:
  pitch: 1.2
```

</details>

- U1 and U2 are drawn as boxes. One line of Verilog, `oe ? a : 1'bz`, corresponds to one box
- The outputs can be connected directly because they are three-state buffers. Connecting ordinary outputs (which always output 0 or 1) makes a short when they differ
- The 10 kΩ of R1 is a rough guide; the testbench imitates it with `pullup` (a part that pulls the line weakly to 1)

## Verilog

```verilog
// tri_bus.v  two three-state buffers share one line, bus
module tri_bus (
    input  wire oe0,
    input  wire a0,
    input  wire oe1,
    input  wire a1,
    output wire bus
);
    assign bus = oe0 ? a0 : 1'bz;   // lets go of the line (Z) if oe0 is 0
    assign bus = oe1 ? a1 : 1'bz;   // a second driver on the same line
endmodule
```

```verilog
// bidir.v  bidirectional pin. Outputs dout if oe is 1; if 0, lets go and reads the outside value into din
module bidir (
    inout  wire pad,
    input  wire oe,
    input  wire dout,
    output wire din
);
    assign pad = oe ? dout : 1'bz;
    assign din = pad;
endmodule
```

- Two `assign`s can be written to one `wire` because a `wire` has rules for combining drivers. A `reg` cannot be written from two places
- `inout` only says that the port goes both ways. Whether it outputs or reads is decided by `oe`

## Testbench

Two `tri_bus`es are made: one with nothing on its line (`bus_f`), the other pulled up with `pullup (bus_p);`.
`{oe0, a0, oe1, a1}` is changed 8 times, once every 1 ms. In the second half, the `pad` of `bidir` is connected to an outside circuit (which outputs `ext_val` if `ext_oe` is 1) and a pull-up, and changed 6 times.

```verilog
// tb_tristate.v  (excerpt) bidir and the outside circuit on the same line
    bidir u_b (.pad(pad), .oe(oe), .dout(dout), .din(din));
    assign pad = ext_oe ? ext_val : 1'bz;
    pullup (pad);
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall tri_bus.v
verilator --lint-only -Wall bidir.v
iverilog -g2005 -o tri.vvp tri_bus.v bidir.v tb_tristate.v
vvp -n tri.vvp
```

The lint passed both with no warnings. The result of the Icarus Verilog run is as follows.

```text
# t_ms oe0 a0 oe1 a1 bus_f bus_p
0 0 0 0 0 z 1
1 1 0 0 0 0 0
2 1 1 0 0 1 1
3 0 0 1 0 0 0
4 0 0 1 1 1 1
5 0 0 1 0 0 0
6 0 0 0 0 z 1
7 1 0 1 1 x x
# step oe dout ext_oe ext_val pad din
0 1 0 0 0 0 0
1 1 1 0 0 1 1
2 0 0 0 0 1 1
3 0 0 1 0 0 0
4 0 0 1 1 1 1
5 1 0 1 1 x x
```

Running the same testbench on Verilator (`--binary --timing`), only the `z` and `x` rows differed.

| Row | Icarus Verilog (4 values) | Verilator (2 values) |
| --- | --- | --- |
| `bus_f` in rows 0 and 6 (nobody drives) | `z` | `0` |
| `bus_f` and `bus_p` in row 7 (0 and 1 collide) | `x` | `1` |
| `pad` and `din` in row 5 of the second half (own 0 and outside 1 collide) | `x` | `1` |

Verilator holds values only as 0 and 1, so it cannot represent Z and X. Collisions and released lines alike become a plausible 0 or 1 and **pass silently**.
To check a three-state line, see that no `z` or `x` comes out in a 4-value simulator (3-11).

## Simulated waveforms

This exercise is not built, so no instrument is used. Fig. 2 draws rows 0–6 of the pulled-up `bus_p` in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with one row taken as 1 ms. Row 7, the collision, is not drawn, because a logic analyzer shows it only as 0 or 1.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/17-tristate-inout.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 The a whose oe is 1 appears on bus_p
device: generic
window: 7ms
axis: ms
signals:
  oe0: pattern 0110000 bit 1ms
  a0: pattern 0010000 bit 1ms
  oe1: pattern 0001110 bit 1ms
  a1: pattern 0000100 bit 1ms
  bus_p: pattern 1010101 bit 1ms
cursors: [0.5ms, 6.5ms]
```

</details>

- X1 (0.5 ms) and X2 (6.5 ms) are where nobody drives. `bus_p` is 1 because of the pull-up.
  `bus_f`, without a pull-up, was `z` here (it cannot be drawn on the screen)

## Values to check (results of the run)

| Time | Who drives | `bus_f` (nothing connected) | `bus_p` (pull-up) |
| --- | --- | --- | --- |
| 0–1 ms (X1) | nobody | z | 1 |
| 1–3 ms | U1 (a0 = 0 → 1) | 0 → 1 | 0 → 1 |
| 3–6 ms | U2 (a1 = 0 → 1 → 0) | 0 → 1 → 0 | 0 → 1 → 0 |
| 6–7 ms (X2) | nobody | z | 1 |
| 7–8 ms | U1 drives 0, U2 drives 1 | x | x |

| Step | State of the bidirectional pin | `pad` | `din` |
| --- | --- | --- | --- |
| 0, 1 | it drives itself (`oe` = 1) | 0, 1 | 0, 1 (its own value comes back) |
| 2 | nobody drives | 1 (pull-up) | 1 |
| 3, 4 | the outside drives (`ext_val` = 0, 1) | 0, 1 | 0, 1 |
| 5 | both drive (0 and 1) | x | x |

Synthesized for the Tang Nano 9K (`synth_gowin` of Yosys 0.70+16), Z remained only at the pins.

| Circuit | Synthesis result | How to read it |
| --- | --- | --- |
| `bidir` | 1 `IOBUF`, 1 LUT1 | the buffer of the bidirectional pin. The LUT1 inverts `oe` into `OEN` of the `IOBUF` (outputs at 0) |
| `tri_bus` | 1 `TBUF`, 1 LUT3, 1 LUT2 | the two drivers inside are merged into a LUT3 (which a to output) and a LUT2 (`OEN` to 1 when both let go), and only the `TBUF` at the output pin outputs Z |

- During synthesis Yosys said `Yosys has only limited support for tri-state logic at the moment.`
  It is safe not to use three-state lines inside the FPGA: write the inside as a multiplexer chosen by `oe` (1-4) and write Z only at the pins
- The numbers above are from before place-and-route; the behavior of the real pins was not checked

## Verification by simulation

The tools are Icarus Verilog 12.0, Verilator 5.042 and Yosys 0.70+16. The circuit is in `sim/17-tristate-inout.v`, the testbench in `sim/17-tristate-inout-tb.v`.
The modules are side by side in one file, so the lint was run per module with `-Wno-DECLFILENAME` added.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`tri_bus`, `bidir`) | no warnings | no warnings | Agrees |
| 14 lines of Icarus Verilog | as shown in the text | the same | Agrees |
| 14 lines of Verilator | `z` becomes 0, `x` becomes 1 | the same (the other lines agree with Icarus Verilog) | Agrees |
| `synth_gowin` (`bidir`) | 1 IOBUF, 1 LUT1 | 1 IOBUF, 1 LUT1 (plus 2 IBUF, 1 OBUF) | Agrees |
| `synth_gowin` (`tri_bus`) | 1 TBUF, 1 LUT3, 1 LUT2 | the same (plus 4 IBUF) | Agrees |
| pattern of Fig. 2 | rows 0–6 | matches the run | Agrees |

When building with Verilator, the warning that only the testbench module has a `` `timescale `` (`TIMESCALEMOD`) was let through with `-Wno-fatal`.

## Sources

Original work.

See also: [Three-state logic (Wikipedia)](https://en.wikipedia.org/wiki/Three-state_logic)
