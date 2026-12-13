---
book: nanovna
chapter: 10
id: 10-6
title: Direct control with serial commands (Python)
tier: 200
source: 自作 (コマンドは NanoVNA-H のファームウェアのソース、呼び方は NanoVNA-Saver のソース)
board: —
device: H4
ja: 23db082ce6c5dc610a61f6136f012ecc18fcf83a
---

# 10-6 Direct control with serial commands (Python)

Over USB the NanoVNA-H4 appears to the PC as a **virtual serial port** and accepts text commands one line at a time (a shell).
NanoVNA-Saver sends these same commands behind the scenes. Sending them directly from Python, without Saver, lets you repeat sweeping, reading out and saving
**without pressing buttons**: the first step toward replacing what you saved by hand in Saver (2-5) with a program.

In this exercise, using the 20 dB pad of 0-3 as the example, read S11 and S21 with one `scan` and write them to an `.s2p` in the same form as Saver's.

## Commands used

Only the ones used in this exercise, from the command table of the NanoVNA-H firmware (`main.c`). Lines end in CR (`\r`).
The unit returns the characters sent as they are (echo), lists the answer lines separated by CR LF, and finally prints the prompt `ch>` (followed by one space).

| Command | What it does | Reply |
| --- | --- | --- |
| `version` | the firmware version | one line with the version |
| `scan start stop points outmask` | sweeps that range once and stops sweeping | what outmask selects, one line per point |
| `resume` | restarts the stopped sweep (the unit's screen moves again) | none |

outmask is chosen by adding: **1 = frequency (Hz), 2 = real and imaginary parts of S11 (data 0), 4 = real and imaginary parts of S21 (data 1)**.
With 7, each line has 5 numbers: `frequency S11real S11imag S21real S21imag`. Write the frequency as an integer in Hz (`1M` is not read).
The limit on points depends on the version (401 points on H4s of this family; 2-4). If the unit has a calibration applied, the values from `scan` are calibrated too.

- The commands of this exercise belong to **the NanoVNA-H / H4 family** (hugen79's version and DiSlord's version that branched from it).
  The NanoVNA V2 and the LiteVNA64 of its family talk in a binary way that reads and writes registers (rough guide; check the documentation for your version), so
  this script does not work with them as it is. To drive a LiteVNA64 from a PC, use Saver (which supports both)
- Saver version 0.7.1 or later sends `scan … 0b110` (S11 and S21) and `scan … 0b001` (frequency). This exercise uses `7`, which takes everything at once

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/circuit/06-serial-commands.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 20 dB pad of 0-3 (43, 11, 43 Ω) between CH0 and CH1
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 43
  R2: resistor 6,2 6,4 11
  R3: resistor 6,2 8,2 43
  J2: sma 10,2 CH1
  G1: ground 2,3
  G2: ground 6,4
  G3: ground 10,3
wires:
  - J1.1 -- 4,2
  - 8,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 10,3
notes:
  - text 7,3.6 blue left: NanoVNA USB to Python on the PC
```

</details>

This exercise has no wiring diagram: it uses the perfboard 20 dB pad of 0-3 (Fig. 2 of 0-3) as it is.

## Sweep settings

The instrument is the VNA (NanoVNA-H4 and Python on a PC). The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz (`scan 1000000 300000000 101 7`) |
| Points | 101 |
| Calibration | SOLT on the unit, saved to slot 0 (1-1, 1-6). The `scan` values are corrected by this calibration |
| Port | `COM5` or similar on Windows (see Device Manager), `/dev/ttyACM0` or similar on Linux (join the `dialout` group) |
| Display | S21 Log Mag, S11 Log Mag |

The screen you should see with the 20 dB pad. Opening the `.s2p` written by Python with Saver's Files ... → Load as sweep gives the same lines.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/vna/06-serial-commands.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 2 The 20 dB pad is flat, S21 −19.76 dB, S11 −31.19 dB
dut:
  - series R 43
  - shunt R 11
  - series R 43
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 10M
```

</details>

## Python script

Install pyserial (`pip install pyserial`). Close Saver first (only one program can open a port at a time), then
type `python vna_scan.py COM5 10-6-pad20.s2p`.

```python
import math
import sys

import serial  # pyserial

START, STOP, POINTS = 1_000_000, 300_000_000, 101   # [Hz], points (up to 401 on the H4, depending on the version)
MASK = 0b111            # scan outmask: 1 = frequency, 2 = S11 (data 0), 4 = S21 (data 1)
PROMPT = b"ch> "


def command(ser, cmd):
    """Send a one-line command and return the reply up to the prompt 'ch> ' as a list of lines (the first line is the echo of what was sent)."""
    ser.reset_input_buffer()
    ser.write((cmd + "\r").encode("ascii"))
    raw = ser.read_until(PROMPT)
    if not raw.endswith(PROMPT):
        raise TimeoutError(f"{cmd}: reply did not reach the prompt (check the port, cable and version)")
    lines = raw[: -len(PROMPT)].decode("ascii").split("\r\n")
    if lines and lines[0].strip() == cmd:
        lines = lines[1:]
    return [ln.strip() for ln in lines if ln.strip()]


def scan(ser):
    """Sweep once with scan and return a list of (frequency, S11, S21)."""
    rows = []
    for ln in command(ser, f"scan {START} {STOP} {POINTS} {MASK}"):
        v = ln.split()
        if len(v) != 5:
            raise ValueError(f"unreadable line: {ln}")
        rows.append((int(v[0]), complex(float(v[1]), float(v[2])), complex(float(v[3]), float(v[4]))))
    if len(rows) != POINTS:
        raise ValueError(f"only {len(rows)} points arrived (expected {POINTS})")
    return rows


def save_s2p(path, rows):
    """Write in the same form as Saver (# HZ S RI R 50). S12 and S22, not measured, are 0."""
    with open(path, "w", encoding="utf-8") as fp:
        fp.write("# HZ S RI R 50\n")
        for f, s11, s21 in rows:
            fp.write(f"{f} {s11.real} {s11.imag} {s21.real} {s21.imag} 0 0 0 0\n")


def run(ser, path):
    print("version:", " ".join(command(ser, "version")))
    rows = scan(ser)
    command(ser, "resume")                # the sweep is stopped after scan, so restart the unit's screen
    save_s2p(path, rows)
    f, s11, s21 = min(rows, key=lambda r: abs(r[0] - 10e6))
    print(f"saved {len(rows)} points to {path}. {f / 1e6:.3f} MHz: "
          f"S21 {20 * math.log10(abs(s21)):.2f} dB  S11 {20 * math.log10(abs(s11)):.2f} dB")


def main():
    port, path = sys.argv[1], sys.argv[2]           # e.g. COM5 or /dev/ttyACM0, 10-6-pad20.s2p
    with serial.Serial(port, timeout=5) as ser:     # a USB virtual serial port, so the speed (baud) has no effect
        run(ser, path)


if __name__ == "__main__":
    main()
```

- `read_until(b"ch> ")` reads until the prompt arrives or the `timeout` (5 seconds) runs out. A 101-point `scan` takes about 1.5 seconds according to Saver's README
  (one segment of 101 points). With a narrow IF bandwidth (2-9) or 401 points, lengthen the `timeout`
- The output form is the same as Saver's, so the scikit-rf of 10-2 reads it as it is
- `run(ser, path)` is separated from `main()` so that a fake object can be passed in place of the port to test it on a PC alone (below).
  To repeat, loop `run()` with `for` and put the loop number in the name. Recording while changing the temperature (4-27) can be looped in the same form

This script has **not yet been run** connected to a NanoVNA (not verified on hardware). On a PC, a fake port (with only `write`, `read_until` and `reset_input_buffer`) was made that
imitates the firmware's `scan` output (6 digits of `%f`, trailing space, CR LF, echo, prompt `ch>`) and returns the S parameters of the 20 dB pad,
and it was passed to `run()` (Python 3.12, pyserial 3.5).
The commands sent were `version`, `scan 1000000 300000000 101 7` and `resume`, in that order; it printed "saved 101 points to 10-6-pad20.s2p. 9.970 MHz:
S21 −19.76 dB  S11 −31.19 dB", and scikit-rf 2.2.0 read the written `.s2p` as 2 ports, 101 points.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1, R3 | carbon film resistor (1/4 W) | 43 Ω |
| R2 | carbon film resistor (1/4 W) | 11 Ω |
| J1, J2 | edge-mount SMA (female) | the perfboard of 0-3 |
| — | instruments | NanoVNA-H4, PC (Python 3, pyserial) |
| — | power supply | not used (USB power only) |

## Values to check

Calculated values (the ideal of the 20 dB pad of 0-3).

| What to look at | Value | What it shows |
| --- | --- | --- |
| reply to `version` | one line with the version | the script is talking to the port |
| number of lines returned | 101 | no points are missing (if any are, the script stops) |
| S21 at the point nearest 10 MHz (9.970 MHz) | −19.76 dB | the same as the value measured in Saver (the single-stage value of 2-9) |
| S11 at the same point | −31.19 dB | same as above |
| after `resume` | the unit's screen starts moving | the sweep was not left stopped |

- Overlaying an `.s2p` of the same DUT saved by Saver and the `.s2p` from this script with 10-2, they overlap if the calibration is the same. If they differ,
  check whether a Saver calibration (10-5) is applied only on the Saver side (the values from this script have only the unit's calibration)

## Verification with LTspice

`sim/06-serial-scan.cir` puts the pad of Fig. 1 through an AC analysis (a 50 Ω source and a 50 Ω termination). This is an ideal model, not a measurement.

<details><summary>Results table</summary>

| Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| 10 MHz | S21 / S11 | −19.76 dB / −31.19 dB | −19.76 dB / −31.19 dB (0.10285 / 0.02758) | Agrees |
| 9.970 MHz | S21 | −19.76 dB | −19.76 dB | Agrees |

</details>

It is also the same as the LTspice table of 0-3 (−19.76 dB).

## Sources

Original work. The command names, arguments, the meaning of outmask, the prompt `ch>` and the line separators are from
`main.c` (`cmd_scan` and the command table) of the [NanoVNA-H firmware](https://github.com/hugen79/NanoVNA-H).
The way Saver sends them is from the source of [NanoVNA-Saver](https://github.com/NanoVNA-Saver/nanovna-saver) (`Hardware/VNA.py`, `Hardware/NanoVNA.py`).
Serial reading and writing follow the [pySerial documentation](https://pyserial.readthedocs.io/en/latest/).
