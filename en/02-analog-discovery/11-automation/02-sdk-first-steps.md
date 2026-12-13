---
book: analog-discovery
chapter: 11
id: 11-2
title: First steps with the WaveForms SDK (Python)
tier: 100
source: 公式 (Digilent Getting Started with WaveForms SDK) + 自作
board: BB
ja: 5e35c014d198bddc70deca6d9f721780a57c20f0
---

# 11-2 First steps with the WaveForms SDK (Python)

Up to 11-1, Script drove the instruments from **the Script Editor inside WaveForms itself** (JavaScript-like).
Here you step outside and drive the AD3 directly from **an external Python process, with WaveForms not
running**, through the SDK (the `dwf` library, C functions called via `ctypes`). The same RC low-pass as 11-1 (R = 1 kΩ (kilohm), C = 100 nF,
f<sub>c</sub> ≈ 1.59 kHz) is driven and measured from Python alone.

**The SDK has no convenient measurement functions** like `Scope1.channel[0].measure("Amplitude")` in the Script Editor —
the SDK returns the raw ADC sample array itself, so you calculate the
amplitude yourself, for example as (maximum − minimum) / 2. This pattern of "taking the raw data
and processing it yourself" leads on to 11-3 and later (batch measurement, matplotlib).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/circuit/02-sdk-first-steps.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Driving and measuring an RC low-pass from Python
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 1-, 2-, 2+, W1, 1+]
  R1: resistor 3,3 6,3 1k
  C1: capacitor 9,3 12,3 100n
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

Exactly the same RC low-pass as 11-1. 1+ is the input (W1) and 2+ is the output (the midpoint of R and C).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/breadboard/02-sdk-first-steps.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (same as 11-1)
board: half
parts:
  R1: resistor c5 c10 1k
  C1: capacitor d10 d14 100n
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

R1 and C1 share their midpoint in column 10. 1+ goes to the input (column 5), 2+ to the midpoint of R1 and C1 (column 10), and 1−, 2− and the lower end of C1 to the GND rail.
No power supply is used. Only the W1 and Scope signals go to the breadboard (the current is at most 1 V / 1 kΩ = 1 mA, well within the breadboard's range).

## Instrument settings

Everything is set inside the Python script, so WaveForms itself need not be running
(the SDK takes hold of the device directly).

| Item | Value |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V |
| Scope | Sampling 1 MHz, buffer 8192 points (8.19 ms = about 8 periods of 1 kHz), range 5 V (the AD3 has two nominal ranges, 5 V and 50 V; 5 V is the ±2.5 V side. A 1 V sine wave is ±1 V, so it fits), CH1 and CH2 both enabled |
| Wait time | Wait 0.5 s after the settings before recording (until the waveform settles) |

```python
import ctypes
import math
import time
from sys import platform

# Load the library (the path differs by OS)
if platform.startswith("win"):
    dwf = ctypes.cdll.dwf
elif platform.startswith("darwin"):
    dwf = ctypes.cdll.LoadLibrary("/Library/Frameworks/dwf.framework/dwf")
else:
    dwf = ctypes.cdll.LoadLibrary("libdwf.so")

import dwfconstants as constants  # constants file bundled with the WaveForms SDK

hdwf = ctypes.c_int()
dwf.FDwfDeviceOpen(ctypes.c_int(-1), ctypes.byref(hdwf))  # open the first device found

# --- Wavegen: a 1 kHz, 1 V sine wave on W1 ---
channel = ctypes.c_int(0)  # channel 1 counts from 0
dwf.FDwfAnalogOutNodeEnableSet(hdwf, channel, constants.AnalogOutNodeCarrier, ctypes.c_bool(True))
dwf.FDwfAnalogOutNodeFunctionSet(hdwf, channel, constants.AnalogOutNodeCarrier, constants.funcSine)
dwf.FDwfAnalogOutNodeFrequencySet(hdwf, channel, constants.AnalogOutNodeCarrier, ctypes.c_double(1000.0))
dwf.FDwfAnalogOutNodeAmplitudeSet(hdwf, channel, constants.AnalogOutNodeCarrier, ctypes.c_double(1.0))
dwf.FDwfAnalogOutConfigure(hdwf, channel, ctypes.c_bool(True))

# --- Scope: CH1 and CH2 at range 5 V (the ±2.5 V side), 1 MHz, 8192 points (about 8 periods in 8.19 ms) ---
dwf.FDwfAnalogInChannelEnableSet(hdwf, ctypes.c_int(-1), ctypes.c_bool(True))
dwf.FDwfAnalogInChannelRangeSet(hdwf, ctypes.c_int(-1), ctypes.c_double(5.0))
dwf.FDwfAnalogInBufferSizeSet(hdwf, ctypes.c_int(8192))
dwf.FDwfAnalogInFrequencySet(hdwf, ctypes.c_double(1e6))

time.sleep(0.5)  # wait until the waveform settles

# --- record once ---
dwf.FDwfAnalogInConfigure(hdwf, ctypes.c_bool(False), ctypes.c_bool(True))
status = ctypes.c_byte()
while True:
    dwf.FDwfAnalogInStatus(hdwf, ctypes.c_bool(True), ctypes.byref(status))
    if status.value == constants.DwfStateDone.value:
        break

buf1 = (ctypes.c_double * 8192)()
buf2 = (ctypes.c_double * 8192)()
dwf.FDwfAnalogInStatusData(hdwf, ctypes.c_int(0), buf1, ctypes.c_int(8192))  # CH1 = input
dwf.FDwfAnalogInStatusData(hdwf, ctypes.c_int(1), buf2, ctypes.c_int(8192))  # CH2 = output

vin = (max(buf1) - min(buf1)) / 2   # calculate the amplitude yourself (there is no measure())
vout = (max(buf2) - min(buf2)) / 2  # several periods are recorded, so the peaks and troughs are caught
gain_db = 20 * math.log10(vout / vin)
print("Vin =", round(vin, 4), "V   Vout =", round(vout, 4), "V   Gain =", round(gain_db, 2), "dB")

dwf.FDwfDeviceClose(hdwf)
```

- `dwf.FDwfDeviceOpen` `FDwfAnalogOutNodeEnableSet` `FDwfAnalogOutNodeFunctionSet`
  `FDwfAnalogOutNodeFrequencySet` `FDwfAnalogOutNodeAmplitudeSet`
  `FDwfAnalogOutConfigure` `FDwfAnalogInChannelEnableSet`
  `FDwfAnalogInChannelRangeSet` `FDwfAnalogInBufferSizeSet`
  `FDwfAnalogInFrequencySet` `FDwfAnalogInConfigure` `FDwfAnalogInStatus`
  `FDwfAnalogInStatusData` `FDwfDeviceClose` are the actual function names of the
  WaveForms SDK published by Digilent (in the order of Getting Started with WaveForms SDK and the official
  Python samples). `constants` (`dwfconstants`) is the file bundled in the WaveForms
  installation folder, imported as it is
- The gain (dB) is `20 * log10(Vout / Vin)` — the same equation written as
  `20 * Math.log(vout / vin) / Math.LN10` in the 11-1 Script, written directly in Python with
  `math.log10`

Viewing the same two traces for 2 periods on the WaveForms Scope screen looks like this. The amplitude is (maximum − minimum) / 2, so read Vmax and Vmin.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/scope/02-sdk-first-steps.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 1 kHz, Vout (CH2) peaks at 0.85 V, below 1 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 100us, range: 500mV/div}
measure: [vmax, vmin]
```

</details>

The AD3 buffer is at most 32768 points per channel (65536 points when Scope uses only one channel),
so 8192 points fit. The code in this section **has not been run on an AD3** (not verified on hardware).
That the value of `FDwfAnalogInChannelRangeSet` means the peak-to-peak width also only follows how the official samples
write it, and has not been checked on the AD3.

## Values to check

Calculated. With the same f<sub>c</sub> = 1.5915 kHz as 11-1, the theoretical gain at f = 1 kHz is
−1.45 dB (the same row as the 11-1 table).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Vin (CH1 amplitude) | about 1.000 V | as set in Wavegen |
| Vout (CH2 amplitude) | about 0.847 V (= 10<sup>−1.45/20</sup>) | corresponds to the theoretical gain of −1.45 dB at 1 kHz |
| Vout/Vin converted to decibels | about −1.45 dB | should be the same as the value the Script Editor gave in 11-1 |

**The value measured with the WaveForms Script Editor and the value measured with external Python (SDK)
should agree.** The same hardware is only driven through two different entrances (built-in Script /
external SDK), and the physical quantity measured is the same. Confirming this agreement
is the reason you can leave batch measurement to the Python side from 11-3 on.

## Verification with LTspice

With the same RC low-pass as 11-1 (R 1 kΩ, C 100 nF), the 1 kHz value of `11-automation/sim/01-script-sweep.cir` was read. The gain is −1.445 dB (0.847 times), which agrees with −1.45 dB and 0.847 V in the text. The SDK code (Python) has not been run on hardware and is outside the scope of SPICE (as the text says, not verified on hardware).

## Sources

Official: [Getting Started with WaveForms SDK](https://digilent.com/reference/test-and-measurement/guides/waveforms-sdk-getting-started)
(Digilent). The function names and call order were checked against the company's published Python samples
([Digilent/WaveForms-SDK-Getting-Started-PY](https://github.com/Digilent/WaveForms-SDK-Getting-Started-PY)),
`device.py` / `wavegen.py` / `scope.py`. The AD3 nominal ranges (5 V and 50 V) and
buffer (up to 32768 points) are from Digilent's AD3 Specifications.
