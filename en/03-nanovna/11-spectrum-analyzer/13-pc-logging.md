---
book: nanovna
chapter: 11
id: 11-13
title: Controlling and logging from a PC
tier: 200
source: 自作
board: —
device: SA
ja: 9153a312970dbcdbbb767efcb59680bee9cf0f76
---

# 11-13 Controlling and logging from a PC

Connected by USB, the tinySA appears to the PC as a **serial port** and can be controlled with text commands (`scan`, `rbw`, `marker` and so on).
Rather than copying the 450 points of the screen one picture at a time, this exercise **takes the result of a sweep into the PC as a table of numbers and stores it with a time stamp**.
It is the same idea as controlling the NanoVNA over serial in Chapter 10 (10-6), with a one-hour record of the FM broadcast band as the example.

Ready-made software also exists. tinySA-App (Windows, official) and QtTinySA (Python, also runs on Linux) can copy and
save the screen, and from a PC they can sweep with more than 450 points (official FAQ. tinySA-App up to 30000 points).
Writing your own is for when you want to repeat a fixed sweep at fixed times and keep the results.

This exercise looks at the spectrum on the tinySA, so it does not use an oscilloscope figure.

## How to connect

- Connect the tinySA to the PC by USB. Neither Windows nor Linux needs a driver (on Linux it is `/dev/ttyACM0` or similar)
- **Check with the CAL output first**: connect the CAL connector of the tinySA Ultra to the RF connector with a short SMA cable.
  The CAL output is a 30 MHz square wave whose fundamental is −35.6 dBm (official specification). It is a signal with a known reading, so
  you can check that the program takes in the right numbers
- After checking, remove the cable and connect the antenna of 11-12 instead

This exercise has no schematic or wiring diagram. It only connects the tinySA and the PC by USB, and CAL and RF with an SMA cable; there is no circuit to build.

## Commands (serial)

Only those used in this exercise, from the official USB page. A command is one line of text ending in CR. The reply ends with `ch>`.

| Command | What it does |
| --- | --- |
| `scan start stop points 3` | Sweeps once and returns, one line each, the frequency [Hz] and the reading [dBm] (3 = frequency 1 + measured value 2). Up to 450 points on the Ultra. Afterwards the sweep stays stopped, so restore it with `resume` |
| `rbw 100` | Sets RBW to 100 kHz (`auto` for automatic) |
| `caloutput 30` | Sets the CAL output to 30 MHz (`off` to stop it) |
| `scanraw start stop points` | A sweep with no limit on the number of points. The values are 2-byte numbers; on the Ultra **value ÷ 32 − 174 = dBm** |
| `capture` | A copy of the screen (on the Ultra 480 × 320 pixels, 2 bytes per pixel) |
| `ui off` | Stops the tinySA redrawing its screen while the PC controls it (faster. Touching the screen restores it) |

The USB ID is 0x0483 / 0x5740 (ST virtual COM port) for the tinySA and for the Ultra with old firmware,
and 0x1781 / 0x0A44 for the Ultra with new firmware (V1.4273 and later) (official USB page). The program looks for both.

## Program

Written in Python 3 with pyserial (`pip install pyserial`). It splits the reply to `scan` into lines and appends them to a CSV file in three columns:
time, frequency and dBm. **It has not yet been run on hardware** (the form of the reply is assumed to be as the official page describes, and
the reading was checked with a fake device (a pseudo-terminal on the PC) that returns that form).

```python
"""Control the tinySA over USB serial and append the sweep results to a CSV file (11-13)."""
import csv
import sys
import time
from datetime import datetime

import serial
from serial.tools import list_ports

TINYSA_IDS = {(0x0483, 0x5740), (0x1781, 0x0A44)}  # tinySA / tinySA Ultra (new firmware)
PROMPT = b"ch>"


def find_port():
    for p in list_ports.comports():
        if (p.vid, p.pid) in TINYSA_IDS:
            return p.device
    sys.exit("tinySA not found")


def command(ser, text):
    """Send one line and return the reply up to the ch> prompt as a list of lines."""
    ser.write((text + "\r").encode())
    reply = ser.read_until(PROMPT).decode(errors="replace")
    lines = reply.replace("\r", "").split("\n")
    return [s for s in lines[1:] if s and not s.startswith("ch>")]  # the first line is the echo of the command typed


def scan(ser, start, stop, points=450):
    """outmask 3 of scan = frequency (1) + measured value (2). One line = frequency [Hz] and dBm."""
    rows = command(ser, f"scan {start} {stop} {points} 3")
    command(ser, "resume")  # scan leaves the sweep stopped, so restore it
    return [(float(r.split()[0]), float(r.split()[1])) for r in rows]


def main(start, stop, interval_s, count, path):
    with serial.Serial(find_port(), timeout=30) as ser, open(path, "a", newline="") as f:
        command(ser, "")  # flush any half-typed line
        out = csv.writer(f)
        for _ in range(count):
            stamp = datetime.now().isoformat(timespec="seconds")
            for freq, dbm in scan(ser, start, stop):
                out.writerow([stamp, int(freq), dbm])
            f.flush()
            time.sleep(interval_s)


if __name__ == "__main__":
    # Example: the FM broadcast band every 10 minutes, 6 times (1 hour)
    main(76_000_000, 98_450_000, 600, 6, "fm-band.csv")
```

- One sweep is 450 lines. Every 10 minutes, 6 times, gives 2,700 lines in an hour
- After reading, send `resume`. Without it the screen of the tinySA stays frozen
- For long records, sending `ui off` first makes the sweep faster and reduces the gap between the PC time and the sweep time

## Instrument screen

**The values you should be able to read** when the CAL output (30 MHz) is connected to RF and `scan 0 449000000 450 3` is sent after `rbw 300`
(calculated values. The duty cycle of the square wave is assumed to be 50 %, with the odd harmonics in a 1/n series).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/13-pc-logging.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 1 CAL output 30 MHz — fundamental −35.6 dBm, x3 and x5
device: tinysa-ultra
unit: dBm
sweep: 0-449M 450
rbw: 300kHz
ref: -20dBm
signal: square 30MHz -37.7dBm
markers: [30M, 90M, 150M]
```

</details>

- 1 point = 1 MHz, so multiples of 30 MHz fall right on points. Line 31 of the reply to `scan` (counting from 0 Hz) is 30 MHz
- The `square` amplitude of −37.7 dBm in the figure is "the power of a sine wave of the same height", and the fundamental of the square wave stands at
  4/π (π (pi)) times that (+2.10 dB), −35.6 dBm

## Values to check

| What to check | Expected value |
| --- | --- |
| The 30 MHz line of the CSV | −35.6 dBm ± 2 dB (the absolute accuracy after calibration in the official specification) |
| The 90 MHz and 150 MHz lines | −45.1 dBm and −49.6 dBm (calculated values, assuming a 50 % duty cycle) |
| The even-multiple lines (60, 120 MHz) | Much lower than the fundamental (the closer the duty cycle is to 50 %, the lower) |
| `scanraw` value 4429 | 4429 ÷ 32 − 174 = −35.59 dBm |
| Number of lines in one sweep | 450 |

What it shows:

- If the CAL reading is the same on the screen marker and in the CSV, the capture is correct. Only then connect the antenna and start recording
- The recorded CSV can be plotted as the change of dBm over time for each station (each frequency) (read it with Python's table tools,
  as with scikit-rf in Chapter 10). Put through the field-strength formula of 11-12, it becomes the change of field strength over an hour

## Verification with LTspice (not applicable)

This exercise is about communication between a PC and an instrument, and there is no circuit to model in SPICE. The numbers were checked by arithmetic: the fundamental of a square wave is
4/π times a sine of the same amplitude (20 log₁₀ (4/π) = 2.10 dB), so −37.7 + 2.10 = −35.6 dBm. The 3 times and 5 times are −35.6 − 20 log₁₀ 3 = −45.14 dBm and
−35.6 − 20 log₁₀ 5 = −49.58 dBm (agreeing with the readings of the figure). The `scanraw` conversion is 4429 ÷ 32 − 174 = −35.59 dBm.
6 times every 10 minutes × 450 points = 2,700 lines. The reading of the program was checked by confirming that 450 lines can be read from a pseudo-terminal imitating the form of the reply on the official page
(not hardware).

## Sources

Original work. The commands, form of the reply, USB IDs and `scanraw` conversion are from the
[tinySA USB page](https://tinysa.org/wiki/pmwiki.php?n=Main.USBInterface), the CAL output (−35.6 dBm at 30 MHz) and
absolute accuracy (±2 dB) from the [specification](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification),
the PC software (tinySA-App, QtTinySA, Python libraries) from the [PC software page](https://tinysa.org/wiki/pmwiki.php?n=Main.PCSW),
and the limit on the number of points from the [FAQ](https://tinysa.org/wiki/pmwiki.php?n=Main.FAQ) (all checked on 2026-11-14).
Serial is [pySerial](https://pyserial.readthedocs.io/en/latest/).
