---
book: analog-discovery
chapter: 11
id: 11-3
title: Batch measurement of 10 parts
tier: 200
source: 自作 (SDK の関数は Digilent の WaveForms SDK と公式の Python サンプル)
board: BB
ja: 6b7fdb678c900fa5285ef8fc6845575530a248af
---

# 11-3 Batch measurement of 10 parts

Measure 10 resistors you bought (1 kΩ (kilohm), tolerance ±5 %) by swapping them in one at a time, write the results to a table (CSV), and count the mean, the spread and the ones out of tolerance.
If you read the WaveForms screen for each one and copy it by hand, you make copying mistakes even with 10. To the Python (WaveForms SDK) of 11-2,
add a loop that **measures and writes one row each time you swap a part and press Enter**. The method is a voltage divider: put a reference resistor R1 (1 kΩ, ±1 %) in series with the resistor under test R2,
and work out R2 from the ratio of the voltage across R2 to the W1 sine wave.

Since v<sub>2</sub> / v<sub>1</sub> = R<sub>x</sub> / (R1 + R<sub>x</sub>), **R<sub>x</sub> = R1 × v<sub>2</sub> / (v<sub>1</sub> − v<sub>2</sub>)**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/circuit/03-batch-measurement.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Measuring the divider of R1 and R2 with the SDK
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 1-, 2-, 2+, W1, 1+]
  R1: resistor 3,3 6,3 1k
  R2: resistor 9,3 12,3 1k
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 14,3
  - 6,3 -- 9,3
  - AD.2+ -| 6,3
  - AD.2- -| 14,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

- The RC low-pass of 11-1 with C replaced by the resistor under test R2. R1 is the reference: use a 1 % metal film resistor (the accuracy of the measured value is set by R1)
- W1 is 1 V<sub>p</sub> at 1 kHz. If R2 is 1 kΩ, v<sub>2</sub> is 0.5 V<sub>p</sub> and the current is 0.5 mA<sub>p</sub>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/breadboard/03-batch-measurement.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Swap R2 (columns 10 to 14) one at a time
board: half
parts:
  R1: resistor c5 c10 1k
  R2: resistor d10 d14 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- -t8 black
  - AD.2+ -- a10 blue
  - AD.2- -- -t12 black
  - a14 -- -t14 black
```

</details>

- The wiring is the same as 11-1. Insert R2 where C1 was (`d10` to `d14`). Only R2 is pulled out and pushed in, so R1 and the wires stay untouched
- W1 can keep running while you swap parts (it is 1 V and 0.5 mA, so touching it does not harm the parts)

## Instrument settings

Close WaveForms (it cannot hold the AD3 at the same time as the SDK). Save the following script as `batch.py` and, in the same folder as the `dwfconstants.py` bundled with WaveForms,
type `python batch.py`.

| Item | Value |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V |
| Scope | 10000 points at 100 kHz (0.1 s = 100 periods of 1 kHz), range 5 V, CH1 and CH2 |
| How the amplitude is found | Take out only the 1 kHz component (a one-point DFT). The (maximum − minimum) / 2 of 11-2 easily picks up noise peaks |
| Output | `batch.csv` (number, resistance, deviation), and on the screen the mean, standard deviation, minimum, maximum and the numbers out of tolerance |

```python
import csv
import ctypes
import math
import statistics
import time
from sys import platform

if platform.startswith("win"):
    dwf = ctypes.cdll.dwf
elif platform.startswith("darwin"):
    dwf = ctypes.cdll.LoadLibrary("/Library/Frameworks/dwf.framework/dwf")
else:
    dwf = ctypes.cdll.LoadLibrary("libdwf.so")
import dwfconstants as constants  # constants file bundled with the WaveForms SDK

R_REF = 1000.0      # reference resistor R1 [Ω] (1 % metal film)
F_TEST = 1000.0     # test frequency [Hz]
FS = 100e3          # sampling [Hz]
N = 10000           # points (0.1 s = 100 periods of 1 kHz)
COUNT = 10          # number of parts
TOL = 0.05          # tolerance ±5 %


def amplitude(buf, f, fs):
    """Amplitude of the f component (one-point DFT). More robust to noise than max - min."""
    re = sum(v * math.cos(2 * math.pi * f * k / fs) for k, v in enumerate(buf))
    im = sum(v * math.sin(2 * math.pi * f * k / fs) for k, v in enumerate(buf))
    return 2 * math.hypot(re, im) / len(buf)


def capture(hdwf):
    dwf.FDwfAnalogInConfigure(hdwf, ctypes.c_bool(False), ctypes.c_bool(True))
    status = ctypes.c_byte()
    while True:
        dwf.FDwfAnalogInStatus(hdwf, ctypes.c_bool(True), ctypes.byref(status))
        if status.value == constants.DwfStateDone.value:
            break
    b1 = (ctypes.c_double * N)()
    b2 = (ctypes.c_double * N)()
    dwf.FDwfAnalogInStatusData(hdwf, ctypes.c_int(0), b1, ctypes.c_int(N))
    dwf.FDwfAnalogInStatusData(hdwf, ctypes.c_int(1), b2, ctypes.c_int(N))
    return list(b1), list(b2)


def resistance(v1, v2):
    """Solve the divider equation backwards: v2 / v1 = Rx / (R_REF + Rx)"""
    return R_REF * v2 / (v1 - v2)


def main():
    hdwf = ctypes.c_int()
    dwf.FDwfDeviceOpen(ctypes.c_int(-1), ctypes.byref(hdwf))
    if hdwf.value == 0:
        raise SystemExit("cannot open the AD3 (close WaveForms, or check the USB)")
    ch = ctypes.c_int(0)
    node = constants.AnalogOutNodeCarrier
    dwf.FDwfAnalogOutNodeEnableSet(hdwf, ch, node, ctypes.c_bool(True))
    dwf.FDwfAnalogOutNodeFunctionSet(hdwf, ch, node, constants.funcSine)
    dwf.FDwfAnalogOutNodeFrequencySet(hdwf, ch, node, ctypes.c_double(F_TEST))
    dwf.FDwfAnalogOutNodeAmplitudeSet(hdwf, ch, node, ctypes.c_double(1.0))
    dwf.FDwfAnalogOutConfigure(hdwf, ch, ctypes.c_bool(True))
    dwf.FDwfAnalogInChannelEnableSet(hdwf, ctypes.c_int(-1), ctypes.c_bool(True))
    dwf.FDwfAnalogInChannelRangeSet(hdwf, ctypes.c_int(-1), ctypes.c_double(5.0))
    dwf.FDwfAnalogInBufferSizeSet(hdwf, ctypes.c_int(N))
    dwf.FDwfAnalogInFrequencySet(hdwf, ctypes.c_double(FS))
    time.sleep(0.5)

    rows = []
    for no in range(1, COUNT + 1):
        input(f"insert part {no} and press Enter: ")
        b1, b2 = capture(hdwf)
        rx = resistance(amplitude(b1, F_TEST, FS), amplitude(b2, F_TEST, FS))
        rows.append((no, rx))
        print(f"  {no:2d}: {rx:8.1f} Ω")
    dwf.FDwfDeviceClose(hdwf)
    report(rows, 1000.0)


def report(rows, nominal):
    with open("batch.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["number", "resistance (Ω)", "deviation (%)"])
        for no, rx in rows:
            w.writerow([no, f"{rx:.1f}", f"{(rx / nominal - 1) * 100:.2f}"])
    values = [rx for _, rx in rows]
    bad = [no for no, rx in rows if abs(rx / nominal - 1) > TOL]
    print(f"mean {statistics.mean(values):.1f} Ω  std dev {statistics.stdev(values):.1f} Ω")
    print(f"min {min(values):.1f} Ω  max {max(values):.1f} Ω  out of tolerance {bad or 'none'}")


if __name__ == "__main__":
    main()
```

- `amplitude()` multiplies the measured array by a 1 kHz cosine and sine, sums them, and takes the magnitude as the amplitude (one point of a DFT). It sums 100 periods, so noise at other frequencies cancels out
- The function names and call order in `capture()` are the same as 11-2. When the device cannot be opened (`hdwf` is 0), the script stops and gives the reason
- `report()` writes the CSV. 11-4 turns this CSV into a graph with matplotlib

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/scope/03-batch-measurement.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Measuring part 1 (1 kΩ) — CH2 is exactly half of CH1
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | gain 0.5, range: 500mV/div}
measure: [vpp]
```

</details>

The code in this section **has not been run on an AD3** (not verified on hardware). The divider back-calculation, the DFT amplitude and the CSV output
were checked on a PC by passing arrays of generated sine waves in place of the AD3 (950, 1000 and 1050 Ω were read as 950.0, 1000.0 and 1050.0 Ω).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Metal film resistor (1/4 W, ±1 %) | 1 kΩ (reference) |
| R2 | 10 resistors under test (carbon film, ±5 %) | 1 kΩ |
| — | Power supply | not used (only the 0.5 mA from W1) |
| — | Instrument | AD3 Wavegen (W1) and Scope (CH1 = W1, CH2 = R2). Python 3 and the WaveForms SDK on a PC |

## Values to check

Calculated.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| v<sub>2</sub> / v<sub>1</sub> (R2 = 950, 1000, 1050 Ω) | 0.4872, 0.5000, 0.5122 | even at the ±5 % ends, the ratio moves only ±2.5 % |
| readings of the 10 parts | within 950–1050 Ω | the numbers outside appear under `out of tolerance` |
| effect of the ±1 % of R1 | all readings shift 1 % in the same direction | does not affect the spread (standard deviation), only shifts the mean |
| a 0.1 % error in the amplitude reading | 0.2 % in the resistance reading | when R<sub>x</sub> = R1, an error in the ratio doubles in the resistance (the sensitivity is R1 / (R1 + R<sub>x</sub>) = 0.5) |

- **The measurement is best when R1 and R<sub>x</sub> are about the same** (a ratio near 0.5). To measure 10 kΩ parts, make R1 10 kΩ too
- To get the mean right, first measure one 0.1 % resistor, work back to the true value of R1, and write it into `R_REF` (calibration)
- The same loop also measures capacitance. Treat the ratio as a complex number and use C<sub>x</sub> = 1 / (2πf (π is pi) × R1 × |v<sub>2</sub> / (v<sub>1</sub> − v<sub>2</sub>)|)
  (10-3 of the NanoVNA book does the same batch with VNA Touchstone files)

## Verification with LTspice

`sim/03-batch-divider.cir` runs an AC analysis of Fig. 1, with R2 changed to 950, 1000 and 1050 Ω, and reads v<sub>2</sub> at 1 kHz (v<sub>1</sub> = 1 V).

<details><summary>Results table</summary>

| R2 | Ratio in the text | LTspice | R<sub>x</sub> worked back | Result |
| --- | --- | --- | --- | --- |
| 950 Ω | 0.4872 | 0.4872 (−6.246 dB) | 950 Ω | Match |
| 1000 Ω | 0.5000 | 0.5000 (−6.021 dB) | 1000 Ω | Match |
| 1050 Ω | 0.5122 | 0.5122 (−5.811 dB) | 1050 Ω | Match |

</details>

## Sources

Original work. The SDK functions and call order follow [Getting Started with WaveForms SDK](https://digilent.com/reference/test-and-measurement/guides/waveforms-sdk-getting-started) and
the official Python samples ([Digilent/WaveForms-SDK-Getting-Started-PY](https://github.com/Digilent/WaveForms-SDK-Getting-Started-PY)).
