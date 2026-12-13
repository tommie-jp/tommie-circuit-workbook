---
book: nanovna
chapter: 11
id: 11-1
title: Kinds of spectrum analyzer — swept, FFT and SDR, and how not to break one
tier: 100
source: 自作
board: —
device: SA
ja: d0cd69f9146deab7a7439f5aae79b17f3418abe0
---

# 11-1 Kinds of spectrum analyzer — swept, FFT and SDR, and how not to break one

**A spectrum analyzer is an instrument that only receives.** The NanoVNA (VNA)
sends out a signal of its own and measures the reflection (S11) and the transmission (S21) as complex numbers
(amplitude and phase), but a spectrum analyzer looks **only at the amplitude (power) of a signal coming from outside**,
frequency by frequency. It cannot see the phase. In the same way as the choice between the H4 and the V2 in 0-1,
spectrum analyzers come in several designs, and each has its own strong range and weak points.

## Instruments of the same kind

The ranges are the values checked on the makers' specification pages as of 2026-09-27 (for the tinySA, the official wiki).
For kinds with many models, the values are a rough guide.

| Kind | Example | Range (rough guide) | What differs |
| --- | --- | --- | --- |
| Swept handheld | **tinySA Basic** | LOW input 100 kHz–350 MHz, HIGH input 240–960 MHz. RBW 3–600 kHz (manual. Automatic selection goes finer) | Cheap. The input is split into two connectors, LOW and HIGH. Also works as a signal generator |
| (same) | **tinySA Ultra (ZS-405, the model in this chapter's examples)** | Normal mode 100 kHz–800 MHz (Ultra+ 900 MHz), up to 6 GHz in Ultra mode (ZS407 7.3 GHz). RBW 0.2–850 kHz (9 steps) | A wide range on one input connector. Above 800 MHz it is in Ultra mode (harmonic mixing), and images and spurs need care (11-10) |
| (same) | RF Explorer | Depending on the model, 15 MHz–3.3 GHz, 50 kHz–6.1 GHz and so on. Some models can be extended to 7.5 GHz by a license | A handheld of the same kind. The range is chosen by the model and the license |
| SDR + software | RTL-SDR (R820T2 type) | Rough guide 24 MHz–1.7 GHz (a direct-sampling modification extends the bottom too) | Sweeps a receiver to make it look like a spectrum analyzer. **The accuracy of absolute values (dBm) is low**. The dynamic range is set by the number of bits of the ADC |
| (same) | HackRF One + `hackrf_sweep` | 1 MHz–6 GHz | The sweep software scans the whole band. The weak point common to SDRs (weak calibration of absolute values) remains |
| Benchtop | Siglent SSA3000X series | Depending on the model, 9 kHz–2.1 / 3.2 GHz and so on | Absolute values are calibrated. RBW goes as fine as the 1 Hz range, and the noise floor is low. Some models have a tracking generator |
| (same) | Rigol DSA800 series (DSA815 / DSA832) | DSA815: 9 kHz–1.5 GHz, DSA832: 9 kHz–3.2 GHz | As above. A benchtop instrument can be trusted for absolute values, but it cannot be carried around |
| FFT | **Spectrum** of the Analog Discovery | 0 Hz to about 10 MHz (depends on the sample rate setting) | **Does not sweep.** It applies an FFT to the whole captured time waveform. Strong at low frequencies (the kHz range) (Chapter 4 of the Analog Discovery book) |
| (same) | FFT function of an oscilloscope | Depends on the bandwidth of the oscilloscope (differs by model, rough guide) | Same idea as Spectrum. An extra function of a general oscilloscope, not a dedicated instrument |

What it shows:

- **A swept analyzer changes the frequency one point at a time and measures the received level** (it takes time but
  covers a wide range). **An FFT analyzer converts the captured time waveform to frequency in one go**
  (fast, but the range only reaches half the sample rate). In an SDR the hardware is a receiver, and the software chooses
  between sweeping and FFT (`hackrf_sweep` sweeps)
- A benchtop analyzer is calibrated at the factory so that its absolute values (dBm) can be trusted. Handhelds and
  SDRs vary from unit to unit, so **measuring the same signal on two units and comparing the difference in dB**
  is fine, but **matching absolute dBm values strictly against other measurements** is not what they are for
- When measuring parts or filters with a spectrum analyzer, use, with the same idea as 3-1 of the NanoVNA book,
  **a small fixture that keeps the 50 Ω environment as far as possible** (11-8 uses one together with a signal generator)

## How not to break one — the input limit and attenuators

**The input circuit of a spectrum analyzer (LNA, mixer) has a limit beyond which it breaks, just like CH1 of the NanoVNA (0-3).**
A rough guide for the models in the table (at 0 dB attenuation):

| Model | Rough guide to the input limit |
| --- | --- |
| tinySA Basic | +10 dBm (both LOW and HIGH) |
| tinySA Ultra | Recommended +0 dBm or less (with the internal attenuation on automatic). **The absolute maximum is +6 dBm** (internal attenuation 0 dB), and above this it breaks. Short peaks up to +20 dBm with 30 dB of internal attenuation. DC up to ±5 V (specification on the tinySA wiki) |
| Benchtop (Siglent, Rigol and so on) | Stated in the model's manual (often around +20 to +30 dBm. **Always check the value for your own model**) |

**The same rule as 0-3**: do not feed the output of a transmitter or an amplifier in directly. Calculate **the attenuation needed
[dB] = the level of the signal you want to feed [dBm] − the input limit [dBm]**, and put an attenuator of at least that much
in first. The tinySA has `ATTENUATE` (0–31 dB, also automatic) in the `LEVEL` menu, but
**this is internal attenuation, and it does not protect the circuit from a strong outside signal**.
When the outside signal is large, bring it down first with an external attenuator and then feed it in.

When connecting an antenna directly (11-12), discharge static electricity first, as in 0-4.

This exercise has no wiring diagram — it explains the kinds of spectrum analyzer and how not to break one, and there is no circuit to build. It does not use the AD3 or the oscilloscope either (an exercise that explains kinds of instrument).

## Verification with LTspice (not applicable)

This exercise lists the kinds of spectrum analyzer and their input limits, and there is no circuit to calculate (the ranges and limits are the makers' specification values). The attenuation needed = signal level [dBm] − input limit [dBm] is a subtraction:
for example, to keep a +20 dBm signal within a 0 dBm limit, a 20 dB pad is needed (in 0-3, `sim/03-output-level.cir` confirmed the attenuation of a 20 dB pad as −19.76 dB).

## Sources

Original work. Ranges and input limits are from each maker's specification page (checked on 2026-09-27):
[tinySA Ultra specification](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification),
[tinySA Basic specification](https://tinysa.org/wiki/pmwiki.php?n=Main.Specification),
[RF Explorer model list](https://rfexplorer.com/models/),
[Siglent SSA3000X](https://siglentna.com/spectrum-analyzers/ssa3000x-series-spectrum-analyzers/),
[Rigol DSA800](https://www.rigol.com/intl/products/spectrum-analyzer/DSA800.html),
[RTL-SDR (R820T2) reception range](https://www.rtl-sdr.com/tag/r820t2/),
[HackRF One specification](https://hackrf.readthedocs.io/en/latest/hackrf_one.html).
