---
book: analog-discovery
chapter: 11
id: 11-7
title: Long-term recording with a logger (1 day)
tier: 200
source: 自作 (SDK の関数は Digilent の WaveForms SDK と公式の Python サンプル)
board: BB
ja: e850900b16c018994f6b6e64b94a156d41d567a9
---

# 11-7 Long-term recording with a logger (1 day)

Record the room temperature every 10 seconds for 24 hours. The temperature is sensed by a voltage divider of an NTC thermistor (a part whose resistance falls as the temperature rises) and a resistor,
powered from V+ (5 V) of the AD3 Supplies; read the divider point (CH1) and V+ (CH2). **The temperature comes from the ratio CH1 / CH2**, so the temperature does not waver even if V+ wavers a little.

Over a day of recording, what counts is less the measuring method than **not stopping**. The Python in this exercise includes three things: it writes each line out to the file completely (if it stops partway, everything up to that point remains),
it reopens the device and carries on if the USB drops for a moment, and it aligns the write times to 10-second ticks (so it does not drift later by the reading time).
WaveForms also has an instrument called Data Logger, which is enough for a short recording.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/circuit/07-long-logger.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 NTC and R1 divider on V+, temperature from CH1/CH2
parts:
  VP: vsource 2,2 2,6 5
  G1: ground 2,6
  RT1: thermistor-ntc 5,1 5,3 10k
  R1: resistor 5,4 5,6 10k
  M1: voltmeter 8,3.5 8,6 l=$\mathrm{CH1}$
  M2: voltmeter 11,1 11,6 l=$\mathrm{CH2}$
wires:
  - 2,2 -- 2,1 -- 5,1 -- 11,1
  - 5,3 -- 5,3.5 -- 5,4
  - 5,3.5 -- 8,3.5
  - 2,6 -- 5,6 -- 8,6 -- 11,6
style:
  grid: on
  pitch: 1.2
```

</details>

- V<sub>P</sub> is V+ of the AD3 (5 V). RT1 is an NTC thermistor (10 kΩ (ohms) at 25 °C, B constant 3435 K assumed. Change it to the value in the data of the part you bought), and R1 is 10 kΩ
- At 25 °C the divider point (CH1) is 2.5 V and the current is 0.25 mA
- Temperature equation: R<sub>T</sub> = R1 × (V<sub>CH2</sub> / V<sub>CH1</sub> − 1), T = 1 / (1/T<sub>0</sub> + ln(R<sub>T</sub>/R<sub>0</sub>) / B) (T<sub>0</sub> = 298.15 K, R<sub>0</sub> = 10 kΩ, temperature in K)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/breadboard/07-long-logger.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 NTC (10 to 14), R1 (14 to 18), CH1 on column 14
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, 2+, GND, 1+, 1-, 2-]
  RT1: thermistor-ntc c10 c14 10k
  R1: resistor d14 d18 10k
wires:
  - AD.V+ -- +t4 red
  - AD.2+ -- +t7 orange
  - AD.GND -- -t9 black
  - AD.1+ -- a14 yellow
  - AD.1- -- -t21 black
  - AD.2- -- -t23 black
  - +t10 -- a10 red
  - a18 -- -t18 black
```

</details>

- V+ (red) goes to the top red rail and from column 10 to RT1 (columns 10 to 14). Column 18 of R1 (columns 14 to 18) goes to the top blue rail
- 1+ goes to column 14, the divider point, 2+ to the red rail (V+), and 1−, 2− and GND to the blue rail
- To measure the room temperature, move RT1 a little away from the board on longer leads, and place it where the exhaust of the AD3 or the PC does not reach it

## Instrument settings

No oscilloscope figure is included (this exercise reads a DC voltage every 10 seconds and looks at no waveform that changes with time). Instead, Fig. 3 draws how the CH1 voltage corresponds to the temperature.
Close WaveForms and type `python logger.py` with `logger.py` in the same folder as `dwfconstants.py`. A file `log-yyyymmdd-hhmm.csv` is created.

| Item | Value | Why |
| --- | --- | --- |
| Supplies | V+ 5 V (switched on inside the script) | power for the divider |
| One reading | mean of 1000 points at 10 kHz (0.1 s) | 0.1 s is 5 periods of 50 Hz and 6 periods of 60 Hz, so pickup from the mains averages out in either region |
| Range | 50 V (CH1 and CH2) | reads 5 V. The 5 V range of the AD3 only takes up to ±2.5 V |
| Interval and length | 10 s, 24 hours (8640 lines) | room temperature changes on the scale of minutes, so 10 s is enough |

```python
import ctypes
import datetime
import math
import time
from sys import platform

PERIOD_S = 10          # recording interval [s]
HOURS = 24             # recording length [h]
FS = 10e3              # sampling [Hz]
N = 1000               # points per reading (0.1 s = 5 periods of 50 Hz, 6 periods of 60 Hz)
R_FIX = 10e3           # R1 [Ω]
R0, T0, B = 10e3, 298.15, 3435.0   # NTC: 10 kΩ at 25 °C, B constant (change to the value in the part's data)


def ntc_celsius(v_t, v_plus):
    """NTC resistance from the divider ratio, temperature from the B-constant equation (V+ wavering cancels in the ratio)."""
    r_ntc = R_FIX * (v_plus / v_t - 1)
    return 1 / (1 / T0 + math.log(r_ntc / R0) / B) - 273.15


def open_device(dwf):
    hdwf = ctypes.c_int()
    dwf.FDwfDeviceOpen(ctypes.c_int(-1), ctypes.byref(hdwf))
    if hdwf.value == 0:
        raise OSError("cannot open the AD3")
    # Set Supplies V+ to 5 V (channel 0 is V+, node 0 is on/off, node 1 is the voltage)
    dwf.FDwfAnalogIOChannelNodeSet(hdwf, ctypes.c_int(0), ctypes.c_int(0), ctypes.c_double(1))
    dwf.FDwfAnalogIOChannelNodeSet(hdwf, ctypes.c_int(0), ctypes.c_int(1), ctypes.c_double(5.0))
    dwf.FDwfAnalogIOEnableSet(hdwf, ctypes.c_bool(True))
    dwf.FDwfAnalogInChannelEnableSet(hdwf, ctypes.c_int(-1), ctypes.c_bool(True))
    dwf.FDwfAnalogInChannelRangeSet(hdwf, ctypes.c_int(-1), ctypes.c_double(50.0))   # 50 V range, since 5 V is read
    dwf.FDwfAnalogInBufferSizeSet(hdwf, ctypes.c_int(N))
    dwf.FDwfAnalogInFrequencySet(hdwf, ctypes.c_double(FS))
    time.sleep(1.0)
    return hdwf


def read_means(dwf, hdwf, done):
    dwf.FDwfAnalogInConfigure(hdwf, ctypes.c_bool(False), ctypes.c_bool(True))
    status = ctypes.c_byte()
    while True:
        if dwf.FDwfAnalogInStatus(hdwf, ctypes.c_bool(True), ctypes.byref(status)) == 0:
            raise OSError("cannot read (USB unplugged?)")
        if status.value == done:
            break
    means = []
    for ch in (0, 1):
        buf = (ctypes.c_double * N)()
        dwf.FDwfAnalogInStatusData(hdwf, ctypes.c_int(ch), buf, ctypes.c_int(N))
        means.append(sum(buf) / N)
    return means


def main():
    if platform.startswith("win"):
        dwf = ctypes.cdll.dwf
    elif platform.startswith("darwin"):
        dwf = ctypes.cdll.LoadLibrary("/Library/Frameworks/dwf.framework/dwf")
    else:
        dwf = ctypes.cdll.LoadLibrary("libdwf.so")
    import dwfconstants as constants  # constants file bundled with the WaveForms SDK

    done = constants.DwfStateDone.value
    name = datetime.datetime.now().strftime("log-%Y%m%d-%H%M.csv")
    end = time.time() + HOURS * 3600
    hdwf = open_device(dwf)
    with open(name, "a", encoding="utf-8") as fp:
        fp.write("time,CH1 (V),CH2 (V),temperature (°C)\n")
        next_t = time.time()
        while time.time() < end:
            try:
                v_t, v_plus = read_means(dwf, hdwf, done)
                line = f"{datetime.datetime.now().isoformat(timespec='seconds')},{v_t:.4f},{v_plus:.4f},{ntc_celsius(v_t, v_plus):.2f}"
            except OSError as err:
                line = f"{datetime.datetime.now().isoformat(timespec='seconds')},,,# {err}"
                dwf.FDwfDeviceCloseAll()
                time.sleep(5)
                hdwf = open_device(dwf)          # reopen and carry on (stops here if it cannot open)
            fp.write(line + "\n")
            fp.flush()                           # if it stops partway, everything up to here remains
            print(line)
            next_t += PERIOD_S
            time.sleep(max(0, next_t - time.time()))
    dwf.FDwfDeviceCloseAll()


if __name__ == "__main__":
    main()
```

- `ntc_celsius()` is the temperature equation above. Even if V+ drops to 4.9 V, the ratio is the same and the result stays at 25.00 °C (checked on a PC)
- `read_means()` raises `OSError` when it cannot read. `main()` catches it, writes the reason on that line, waits 5 seconds and reopens the device
- `fp.flush()` writes out each line completely. The CSV header is `time,CH1 (V),CH2 (V),temperature (°C)` so that it can be read the way 11-4 does
- The channel and node numbers of `FDwfAnalogIOChannelNodeSet` (0 is V+, node 0 is on/off, node 1 is the voltage) follow how the official Python samples write it for the AD2. Not checked on the AD3 (rough guide)

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/graph/07-long-logger.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 CH1 vs °C — 2.50 V at 25 °C, about 47 mV/°C
x: Temperature °C 0..40
y: CH1 V 0..5
lines:
  CH1 V: 5/(1+exp(3435*(1/(x+273.15)-1/298.15)))
notes:
  - mark 15
  - mark 25
  - mark 30
```

</details>

The code in this section **has not been run on an AD3** (not verified on hardware). The temperature equation was run on a PC with the voltages of the 5 points in the table below,
and it was confirmed that they return to 0, 15, 25, 30 and 40 °C.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RT1 | NTC thermistor | 10 kΩ (25 °C), B constant 3435 K (assumption. Write the value from the part's data into `B`) |
| R1 | Metal film resistor (1/4 W, ±1 %) | 10 kΩ (the accuracy of the temperature is set by R1) |
| — | Power supply | V+ of the AD3 Supplies (5 V, 0.25 mA) |
| — | Instrument | AD3 Scope (CH1 = divider point, CH2 = V+). Python 3 and the WaveForms SDK on a PC |

## Values to check

Calculated.

| Temperature | NTC resistance | CH1 | What it shows |
| --- | --- | --- | --- |
| 0 °C | 28.7 kΩ | 1.292 V | within the 5 V range even in a cold room |
| 15 °C | 14.9 kΩ | 2.007 V | |
| 25 °C | 10.0 kΩ | 2.500 V | the sensitivity is highest where it equals R1 |
| 30 °C | 8.27 kΩ | 2.737 V | 47 mV per 1 °C between 25 and 30 °C |
| 40 °C | 5.76 kΩ | 3.173 V | |

- The smallest step of the 50 V range (14 bits) is about 3 mV, or 0.06 °C in temperature. The mean of 1000 points reads more finely
- Self-heating of the NTC: at 25 °C, 2.5 V × 0.25 mA = 0.63 mW. With a dissipation constant of 2 mW/°C (assumption. Check it in the part's data), it reads 0.3 °C high. If that matters, use 47 kΩ parts for R1 and the NTC
- The shape of a day is low in the morning and high at midday (it changes with heating, cooling and sunlight). Draw the graph the way 11-4 does, with the time of day on the horizontal axis
- The CSV is about 40 characters per line and 8640 lines, about 0.35 MB. About 2.5 MB for a week
- If the PC goes to sleep, the recording stops. For a long recording, turn off sleep in the PC's power settings

## Verification with LTspice

`sim/07-logger-ntc.cir` makes the NTC a resistor following the B-constant equation, changes the temperature to 0, 15, 25, 30 and 40 °C, and reads CH1 at the operating point.

<details><summary>Results table</summary>

| Temperature | CH1 in the text | LTspice | Value returned by the temperature equation | Result |
| --- | --- | --- | --- | --- |
| 0 °C | 1.292 V | 1.2918 V | 0.00 °C | Match |
| 15 °C | 2.007 V | 2.0068 V | 15.00 °C | Match |
| 25 °C | 2.500 V | 2.5000 V (0.250 mA) | 25.00 °C | Match |
| 30 °C | 2.737 V | 2.7368 V | 30.00 °C | Match |
| 40 °C | 3.173 V | 3.1728 V | 40.00 °C | Match |

</details>

## Sources

Original work. The SDK functions and call order follow [Getting Started with WaveForms SDK](https://digilent.com/reference/test-and-measurement/guides/waveforms-sdk-getting-started) and
the official Python samples ([Digilent/WaveForms-SDK-Getting-Started-PY](https://github.com/Digilent/WaveForms-SDK-Getting-Started-PY)).
The WaveForms Data Logger is described in Digilent's [Using the Data Logger](https://digilent.com/reference/test-and-measurement/guides/waveforms-data-logger).
See also: [Thermistor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/サーミスタ)
