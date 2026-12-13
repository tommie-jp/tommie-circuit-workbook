---
book: analog-discovery
chapter: 11
id: 11-5
title: Capturing the scope with the SDK and writing your own FFT
tier: 200
source: 自作 (SDK の関数は Digilent の WaveForms SDK と公式の Python サンプル)
board: —
ja: c64feba4296d731cdd93d8ef0604f463b5a1be22
---

# 11-5 Capturing the scope with the SDK and writing your own FFT

**Spectrum** in Chapter 4 splits the same samples as Scope into components by frequency with an FFT (fast Fourier transform) and plots them. In this exercise you write what is inside it yourself.
Capture 8192 points of the W1 square wave with the SDK of 11-2, write a **radix-2 FFT** (Cooley-Tukey) in about 20 lines of Python, and print the height of each harmonic in dBm.
If the same numbers come out as in WaveForms Spectrum (Fig. 3), you have understood the FFT and the unit conversion yourself.

The FFT splits the N points in half (even and odd indices) and builds the whole from the FFT of each half. If N = 2<sup>m</sup>, it finishes in m stages,
and the DFT by hand (N² multiplications) becomes N log₂N (about 1/600 for 8192 points).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/circuit/05-sdk-fft.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 connected straight to 1+ (no board)
parts:
  AD:
    type: device
    at: 2,3
    label: Analog Discovery 3
    pins: [W1, 1+, 1-, GND]
    turn: mirror
  G1: ground 8,5
wires:
  - AD.W1 -| 6,2.75
  - AD.1+ -| 6,2.75
  - AD.1- -| 8,5
  - AD.GND -| 8,5
```

</details>

- Connect W1 to 1+ and 1− to GND directly with the AD3 wires. There is no wiring diagram (no board is used. Just plug 2 wires between the AD3 headers)
- W1 is a square wave with an amplitude of 1 V (−1 to +1 V). It fits the Scope input (±25 V) and the 5 V range (±2.5 V)

## Instrument settings

Close WaveForms and type `python fft_scope.py` with `fft_scope.py` in the same folder as `dwfconstants.py`.

| Item | Value | Why |
| --- | --- | --- |
| Sampling | 125 kHz (1/1000 of 125 MHz) | The AD3 Scope chooses 125 MHz divided by an integer. Use a value that divides exactly |
| Number of points N | 8192 (2<sup>13</sup>) | A radix-2 FFT needs a power of 2 points |
| W1 | Square wave, 976.5625 Hz, amplitude 1 V | Exactly 64 periods fit in N points (64 × 125 kHz ÷ 8192). Even without a window, the lines do not leak into their neighbors |
| Window | none (rect) | Not needed, because a whole number of periods fits. When it does not, apply Hann (Chapter 4) |

```python
import cmath
import ctypes
import math
import time
from sys import platform

N = 8192                  # points (a power of 2, as the FFT requires)
FS = 125e3                # sampling [Hz] (1/1000 of 125 MHz)
BIN = 64                  # FFT index where the fundamental is placed
F0 = BIN * FS / N         # 976.5625 Hz. Exactly 64 periods fit in N points


def fft(x):
    """Radix-2 FFT (Cooley-Tukey). The length of x is a power of 2."""
    n = len(x)
    if n == 1:
        return [complex(x[0])]
    even = fft(x[0::2])
    odd = fft(x[1::2])
    out = [0j] * n
    for k in range(n // 2):
        t = cmath.exp(-2j * math.pi * k / n) * odd[k]
        out[k] = even[k] + t
        out[k + n // 2] = even[k] - t
    return out


def to_dbm(x):
    """One-sided amplitude spectrum -> power into 50 Ω [dBm]. A sine of amplitude a is a²/2/50 W."""
    spec = fft(x)
    rows = []
    for k in range(1, len(x) // 2):
        amp = 2 * abs(spec[k]) / len(x)
        p_mw = (amp ** 2 / 2) / 50 * 1000
        rows.append((k * FS / len(x), 10 * math.log10(p_mw) if p_mw > 0 else -200))
    return rows


def capture():
    if platform.startswith("win"):
        dwf = ctypes.cdll.dwf
    elif platform.startswith("darwin"):
        dwf = ctypes.cdll.LoadLibrary("/Library/Frameworks/dwf.framework/dwf")
    else:
        dwf = ctypes.cdll.LoadLibrary("libdwf.so")
    import dwfconstants as constants  # constants file bundled with the WaveForms SDK

    hdwf = ctypes.c_int()
    dwf.FDwfDeviceOpen(ctypes.c_int(-1), ctypes.byref(hdwf))
    if hdwf.value == 0:
        raise SystemExit("cannot open the AD3 (close WaveForms, or check the USB)")
    ch, node = ctypes.c_int(0), constants.AnalogOutNodeCarrier
    dwf.FDwfAnalogOutNodeEnableSet(hdwf, ch, node, ctypes.c_bool(True))
    dwf.FDwfAnalogOutNodeFunctionSet(hdwf, ch, node, constants.funcSquare)
    dwf.FDwfAnalogOutNodeFrequencySet(hdwf, ch, node, ctypes.c_double(F0))
    dwf.FDwfAnalogOutNodeAmplitudeSet(hdwf, ch, node, ctypes.c_double(1.0))
    dwf.FDwfAnalogOutConfigure(hdwf, ch, ctypes.c_bool(True))
    dwf.FDwfAnalogInChannelEnableSet(hdwf, ctypes.c_int(0), ctypes.c_bool(True))
    dwf.FDwfAnalogInChannelRangeSet(hdwf, ctypes.c_int(0), ctypes.c_double(5.0))
    dwf.FDwfAnalogInBufferSizeSet(hdwf, ctypes.c_int(N))
    dwf.FDwfAnalogInFrequencySet(hdwf, ctypes.c_double(FS))
    time.sleep(0.5)
    dwf.FDwfAnalogInConfigure(hdwf, ctypes.c_bool(False), ctypes.c_bool(True))
    status = ctypes.c_byte()
    while True:
        dwf.FDwfAnalogInStatus(hdwf, ctypes.c_bool(True), ctypes.byref(status))
        if status.value == constants.DwfStateDone.value:
            break
    buf = (ctypes.c_double * N)()
    dwf.FDwfAnalogInStatusData(hdwf, ctypes.c_int(0), buf, ctypes.c_int(N))
    real = ctypes.c_double()
    dwf.FDwfAnalogInFrequencyGet(hdwf, ctypes.byref(real))   # the sampling actually chosen
    dwf.FDwfDeviceClose(hdwf)
    if abs(real.value - FS) > 1:
        print(f"sampling became {real.value:.1f} Hz. Change FS")
    return list(buf)


if __name__ == "__main__":
    rows = to_dbm(capture())
    for n in (1, 3, 5, 7, 9):
        f, dbm = rows[n * BIN - 1]
        print(f"harmonic {n}  {f:9.2f} Hz  {dbm:7.2f} dBm")
```

- `fft()` calls itself twice (even and odd indices). When the length reaches 1, it returns that value. The final step, multiplying by e<sup>−j2πk/N</sup> (π is pi) and adding and subtracting, is the calculation called the "butterfly"
- `to_dbm()` converts the FFT values to amplitude (2 × |X| / N), divides the power into 50 Ω (ohms) (amplitude² ÷ 2 ÷ 50 Ω) by 1 mW, and expresses it in dBm. This is the same unit, dBm, as WaveForms Spectrum (the same convention as 10-1)
- `capture()` uses the same call order as 11-2. `FDwfAnalogInFrequencyGet` reads back the sampling actually chosen (if it is not 125 kHz, the line positions shift)

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/scope/05-sdk-fft.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 The square wave captured — 976.5625 Hz, ±1 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: square 976.5625Hz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/spectrum/05-sdk-fft.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 The same wave in Spectrum — odd harmonics at 1/n
device: ad3
sweep: 0-48.828125kHz
samples: 8192
window: rect
unit: dBm
ref: 20dBm
signal: square 976.5625Hz 1V
markers: [976.5625Hz, 2929.6875Hz, 4882.8125Hz, 6835.9375Hz]
```

</details>

The code in this section **has not been run on an AD3** (not verified on hardware). `fft()` and `to_dbm()` were run on a PC with a generated ±1 V square wave (8192 points) in place of the AD3,
and it was confirmed that the difference from numpy's FFT is at most 3 × 10<sup>−12</sup> and that the height of each harmonic agrees with the table below.

## Values to check

Calculated. Harmonic n (odd) of a square wave with an amplitude of 1 V has an amplitude of 4/(nπ) V.

| Harmonic | Frequency | Amplitude | Power (50 Ω) | Your own FFT (generated square wave) |
| --- | --- | --- | --- | --- |
| 1 | 976.6 Hz | 1.273 V | **12.10 dBm** | 12.10 dBm |
| 3 | 2.930 kHz | 0.424 V | 2.56 dBm (9.54 dB below the fundamental) | 2.55 dBm |
| 5 | 4.883 kHz | 0.255 V | −1.88 dBm (13.98 dB below) | −1.89 dBm |
| 7 | 6.836 kHz | 0.182 V | −4.80 dBm | −4.83 dBm |
| even harmonics | 1.953 kHz and so on | 0 | no line appears | (−200 dBm, the limit of the calculation) |

- Your own FFT reads 0.01–0.03 dB low because of aliasing of the sampled square wave (harmonics above 62.5 kHz fold back down and overlap). Measured with the AD3, it comes out in the same direction
- If W1 is set to exactly 1 kHz, only 65.536 periods fit in N points, the line leaks into the neighboring indices, and the fundamental reads about 3 dB low. In that case apply a Hann window
  and correct by adding the window's share (Hann halves the amplitude, +6.02 dB) (rough guide)
- The real W1 square wave has a finite rise time, so the higher the harmonic, the further it falls below the equation (Chapter 4)

## Verification with LTspice (not applicable)

This is a program exercise that adds no circuit, so it is outside the scope of SPICE. The numbers were checked by arithmetic and on a PC: power of the fundamental = (4/π)² ÷ 2 ÷ 50 Ω = 16.2 mW = 12.10 dBm,
and harmonic n is lower by 20 log₁₀ n (harmonic 3 by 9.54 dB, harmonic 5 by 13.98 dB). They also agree with the readings of the spectrum fence in Fig. 3 (12.10, 2.56, −1.88, −4.80 dBm).

## Sources

Original work. The SDK functions and call order follow [Getting Started with WaveForms SDK](https://digilent.com/reference/test-and-measurement/guides/waveforms-sdk-getting-started) and
the official Python samples ([Digilent/WaveForms-SDK-Getting-Started-PY](https://github.com/Digilent/WaveForms-SDK-Getting-Started-PY)).
See also: [Fast Fourier transform (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/高速フーリエ変換)
