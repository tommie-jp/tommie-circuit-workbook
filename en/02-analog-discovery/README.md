---
title: The Analog Discovery book
ja: 1d376b4295a4e3e289046c624830e13d40ee0689
---

# The Analog Discovery book

> [!WARNING]
> This book was written by an AI (Claude) and has not been reviewed by a human expert. Circuits, numbers and procedures
> may be wrong. Check them yourself before you build.

This book measures DC to 10 MHz with the Analog Discovery 2 / 3 and its software, WaveForms.
Chapters 1–7 take the WaveForms instruments one by one (in the same order as Digilent's instrument guides), so you can keep the official
guide open beside the book. Chapter 8 measures the limits of a breadboard, and the applications start at Chapter 9
(amplifiers, power supplies, automation). Digital and mixed-signal exercises (the ADC of the Pico, a PWM DAC, jitter and so on) are in
the Intermediate part of Chapter 7, Logic and protocols (7-21 to 7-26).

- **Board marks**: BB = breadboard (the circuit works at 3 MHz or less, the same as
  [Usable range of each board](../01-circuits/rules.md#usable-range-of-each-board-limits-used-in-this-textbook) in the circuits book),
  PF = perfboard (up to 10 MHz), — = no board.
  When a measurement sweep goes above 3 MHz (for example up to 10 MHz with the network analyzer), the exercise says that the part above it is
  a rough guide that includes the stray capacitance of the board. Chapter 8 measures the limits of the breadboard itself, so its circuits may go up to 10 MHz
- **Device mark**: AD3 = an exercise that only the Analog Discovery 3 can do (CZT, impedance at 25 MHz
  and so on). The text gives a substitute method for the AD2. An exercise without the mark is the same on the AD2 and the AD3
- **Safety**: the inputs accept up to ±25 V. As a rough guide, take no more than 1 W in total from the two rails of Supplies on USB power (200 mA at 5 V)
  (for the AD3, as written in the [README (in Japanese)](../../README.md) of this textbook. The AD2 allows 250 mW per channel and 500 mW in total). Mains power is not used
- Above 10 MHz (up to several GHz), measure with [the NanoVNA and tinySA book](../03-nanovna/README.md)

<!-- toc:start -->

Essential, Introductory, Intermediate and Advanced are the numbers of planned exercises, counted as nested sets (Introductory
includes Essential, Intermediate includes Introductory, and Advanced is everything). Written is the number of finished exercises.
A finished exercise is a link.

| Chapter | Title | Essential | Introductory | Intermediate | Advanced | Written |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | Tools and safety | 4 | 6 | 10 | 10 | 10 |
| 1 | WaveForms basics | 6 | 10 | 16 | 16 | 16 |
| 2 | Oscilloscope | 8 | 16 | 28 | 28 | 28 |
| 3 | Waveform generator | 5 | 10 | 18 | 18 | 18 |
| 4 | FFT and spectrum | 5 | 10 | 20 | 20 | 20 |
| 5 | Network analyzer | 6 | 12 | 22 | 22 | 22 |
| 6 | Impedance measurement | 4 | 8 | 16 | 16 | 16 |
| 7 | Logic and protocols | 4 | 10 | 26 | 26 | 26 |
| 8 | The limits of a breadboard, and the perfboard | 4 | 8 | 14 | 14 | 14 |
| 9 | Amplifier characteristics | 2 | 6 | 16 | 16 | 16 |
| 10 | Power supplies and noise | 1 | 2 | 8 | 8 | 8 |
| 11 | Automation | 1 | 2 | 8 | 8 | 8 |
| **Total** | | **50** | **100** | **202** | **202** | **202** |

## Chapter 0 Tools and safety

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 0-1 | [Connections and polarity — wire colors, the 1+ / 1- differential input, a common GND](00-tools/01-connections.md) | Essential | BB | |
| 0-2 | [The ±25 V input range and the supply limits — a series resistor sets the current](00-tools/02-input-range-power-limits.md) | Essential | BB | |
| 0-3 | [Loopback — W1 straight to 1+ to check the generator and the oscilloscope](00-tools/03-loopback.md) | Essential | BB | |
| 0-4 | [Saving the workspace, exporting CSV and images](00-tools/04-workspace-save-export.md) | Essential | BB | |
| 0-5 | [The BNC adapter and the 10:1 probe — 9 MHz versus 30 MHz of bandwidth](00-tools/05-bnc-probe-bandwidth.md) | Introductory | — | |
| 0-6 | [The same 5 MHz square wave on the supplied wires and on coax](00-tools/06-wire-vs-coax-square-wave.md) | Introductory | BB | |
| 0-7 | [Using the Supplies tool up to 700 mA on external power](00-tools/07-external-power-700ma.md) | Intermediate | BB | |
| 0-8 | [Synchronizing two units with the trigger I/O (T1 / T2)](00-tools/08-trigger-io-dual.md) | Intermediate | — | |
| 0-9 | [The AD3 with and without the BNC adapter (straight from the header) — bandwidth and buffer length](00-tools/09-bnc-adapter-vs-header.md) | Intermediate | BB | |
| 0-10 | [Calibrating the device (WaveForms Calibration)](00-tools/10-calibration.md) | Intermediate | — | |

## Chapter 1 WaveForms basics

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 1-1 | [Supplies — put out +5 V and −5 V and read them with the voltmeter](01-waveforms/01-supplies.md) | Essential | BB | |
| 1-2 | [Put out a 1 kHz sine wave and view it on the oscilloscope (the first trace)](01-waveforms/02-first-sine.md) | Essential | BB | |
| 1-3 | [Voltmeter and Data Logger — record a voltage divider for 1 minute](01-waveforms/03-voltmeter-logger.md) | Essential | BB | |
| 1-4 | [Static I/O — an LED and a button on DIO](01-waveforms/04-static-io.md) | Essential | BB | |
| 1-5 | [The first lines of Script — put out a waveform, measure it, make a table](01-waveforms/05-script-basics.md) | Essential | BB | |
| 1-6 | [The screen layout — instrument windows, Run / Stop / Single, Help](01-waveforms/06-ui-layout.md) | Essential | BB | |
| 1-7 | [Synchronizing the two channels of the signal generator, and the phase difference](01-waveforms/07-wavegen-2ch-phase.md) | Introductory | BB | |
| 1-8 | [Setting the LED current with the supply voltage and a series resistor](01-waveforms/08-current-limit-led.md) | Introductory | BB | |
| 1-9 | [Temperature (LM35) for 10 minutes with Data Logger](01-waveforms/09-logger-lm35.md) | Introductory | BB | |
| 1-10 | [Device Manager — switching how buffer length is shared among the instruments](01-waveforms/10-device-manager-buffer.md) | Introductory | BB | AD3 |
| 1-11 | [Tracking of Supplies (± symmetric)](01-waveforms/11-supplies-tracking.md) | Intermediate | BB | AD3 |
| 1-12 | [AC / DC / True RMS of the voltmeter](01-waveforms/12-voltmeter-ac-dc-trms.md) | Intermediate | BB | |
| 1-13 | [Run the logger from Script and append to a CSV file](01-waveforms/13-logger-script-csv.md) | Intermediate | BB | |
| 1-14 | [Running instruments at the same time (Scope + Spectrum + Logger)](01-waveforms/14-simultaneous-instruments.md) | Intermediate | BB | |
| 1-15 | [Reusing settings with projects and presets](01-waveforms/15-project-presets.md) | Intermediate | — | |
| 1-16 | [Running WaveForms on a Raspberry Pi (Linux version)](01-waveforms/16-raspberry-pi-linux.md) | Intermediate | — | |

## Chapter 2 Oscilloscope

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 2-1 | [Trigger basics — edge, level and holdoff](02-oscilloscope/01-trigger-basics.md) | Essential | BB | |
| 2-2 | [Measurements — Vpp, RMS, frequency and duty cycle](02-oscilloscope/02-measurements.md) | Essential | BB | |
| 2-3 | [Reading the RC time constant with cursors](02-oscilloscope/03-cursors-rc.md) | Essential | BB | |
| 2-4 | [Measuring current with a differential input — across 1 Ω](02-oscilloscope/04-differential-current.md) | Essential | BB | |
| 2-5 | [XY display — Lissajous figures](02-oscilloscope/05-xy-lissajous.md) | Essential | BB | |
| 2-6 | [Math channel — difference, product (instantaneous power) and integral](02-oscilloscope/06-math-channel.md) | Essential | BB | |
| 2-7 | [Seeing noise and jitter with Persistence](02-oscilloscope/07-persistence.md) | Essential | BB | |
| 2-8 | [Digital channels side by side (MSO) — the 555 output and the 4017 divider](02-oscilloscope/08-mso-555-4017.md) | Essential | BB | |
| 2-9 | [Compensating a 10:1 probe and the effect of input capacitance](02-oscilloscope/09-probe-compensation.md) | Introductory | BB | |
| 2-10 | [Seeing the bandwidth difference in the rising edge of a square wave (9 / 30 MHz)](02-oscilloscope/10-bandwidth-rise-time.md) | Introductory | BB | |
| 2-11 | [Long captures in Record mode (to disk)](02-oscilloscope/11-record-mode.md) | Introductory | BB | |
| 2-12 | [Triggers — pulse width, runt and timeout](02-oscilloscope/12-pulse-runt-timeout-trigger.md) | Introductory | BB | |
| 2-13 | [Drawing the forward characteristic of a diode in XY (a step before Tracer)](02-oscilloscope/13-diode-xy-curve.md) | Introductory | BB | |
| 2-14 | [Averaging and 14-bit resolution](02-oscilloscope/14-averaging-resolution.md) | Introductory | BB | |
| 2-15 | [Comparing against a reference waveform](02-oscilloscope/15-reference-waveform.md) | Introductory | BB | |
| 2-16 | [Sampling and aliasing — viewing 1 MHz at 1.2 MS/s](02-oscilloscope/16-sampling-alias.md) | Introductory | BB | |
| 2-17 | [Schmitt trigger hysteresis in XY](02-oscilloscope/17-schmitt-xy.md) | Intermediate | BB | |
| 2-18 | [Inrush current at power-on (Single trigger)](02-oscilloscope/18-inrush-single.md) | Intermediate | BB | |
| 2-19 | [Relay contact bounce](02-oscilloscope/19-relay-bounce.md) | Intermediate | BB | |
| 2-20 | [Straightening the charge and discharge with log in Math](02-oscilloscope/20-rc-log-line.md) | Intermediate | BB | |
| 2-21 | [Removing noise with the FIR filter channel](02-oscilloscope/21-fir-filter.md) | Intermediate | BB | AD3 |
| 2-22 | [Pulling out a buried signal with the lock-in amplifier channel](02-oscilloscope/22-lockin.md) | Intermediate | BB | AD3 |
| 2-23 | [Triggering on digital channels (a bus value)](02-oscilloscope/23-digital-bus-trigger.md) | Intermediate | BB | |
| 2-24 | [Working back to bandwidth from rise time (tr = 0.35 / BW)](02-oscilloscope/24-rise-time-bandwidth.md) | Intermediate | — | |
| 2-25 | [Ringing from the probe ground lead](02-oscilloscope/25-probe-ground-ringing.md) | Intermediate | BB | |
| 2-26 | [Time difference between two channels — gate propagation delay](02-oscilloscope/26-gate-propagation-delay.md) | Intermediate | BB | |
| 2-27 | [Measurement histograms and statistics](02-oscilloscope/27-histogram-statistics.md) | Intermediate | BB | |
| 2-28 | [Viewing a 30 MHz sine over BNC (perfboard)](02-oscilloscope/28-30mhz-sine-bnc.md) | Intermediate | PF | |

## Chapter 3 Waveform generator

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 3-1 | [Sine, square, triangle, sawtooth, DC, amplitude and offset](03-wavegen/01-basic-waveforms.md) | Essential | BB | |
| 3-2 | [Following a frequency sweep (Sweep) on the oscilloscope](03-wavegen/02-sweep.md) | Essential | BB | |
| 3-3 | [AM / FM modulation](03-wavegen/03-am-fm.md) | Essential | BB | |
| 3-4 | [Custom waveforms (CSV) and Play](03-wavegen/04-custom-waveform.md) | Essential | BB | |
| 3-5 | [The drop with 50 Ω on the output — output impedance](03-wavegen/05-output-impedance.md) | Essential | BB | |
| 3-6 | [A single pulse with burst and trigger](03-wavegen/06-burst-pulse.md) | Introductory | BB | |
| 3-7 | [Noise waveform and an RC filter](03-wavegen/07-noise-rc-filter.md) | Introductory | BB | |
| 3-8 | [Differential signal with 2 channels](03-wavegen/08-differential-signal.md) | Introductory | BB | |
| 3-9 | [Making sound (audio output)](03-wavegen/09-audio-output.md) | Introductory | BB | |
| 3-10 | [A waveform from a formula (sin x + sin 3x) into the FFT](03-wavegen/10-formula-waveform.md) | Introductory | BB | |
| 3-11 | [A motor through a MOSFET with a PWM waveform](03-wavegen/11-pwm-mosfet-motor.md) | Intermediate | BB | |
| 3-12 | [Step response with an arbitrary waveform (RC, RLC)](03-wavegen/12-step-response-rc-rlc.md) | Intermediate | BB | |
| 3-13 | [Modulation depth and sidebands (paired with the FFT)](03-wavegen/13-am-depth-sidebands.md) | Intermediate | — | |
| 3-14 | [Phase modulation and PSK](03-wavegen/14-pm-psk.md) | Intermediate | — | |
| 3-15 | [Output bandwidth (12 MHz) — what a 10 MHz square wave looks like](03-wavegen/15-output-bandwidth-10mhz-square.md) | Intermediate | — | |
| 3-16 | [Moving the bias point with the DC offset (transistor operating point)](03-wavegen/16-dc-offset-bias-point.md) | Intermediate | BB | |
| 3-17 | [Using the signal generator as a serial signal source (instead of Patterns)](03-wavegen/17-wavegen-serial-source.md) | Intermediate | BB | |
| 3-18 | [Synchronizing with the external trigger (T1)](03-wavegen/18-external-trigger-t1.md) | Intermediate | — | |

## Chapter 4 FFT and spectrum

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 4-1 | [FFT of a Sine Wave — Fundamental and Harmonics](04-spectrum/01-sine-fft.md) | Essential | BB | |
| 4-2 | [Harmonics of a Square Wave (Odd Orders)](04-spectrum/02-square-harmonics.md) | Essential | BB | |
| 4-3 | [Differences Between Window Functions (Rectangular, Hann, Flat-top)](04-spectrum/03-windows.md) | Essential | BB | |
| 4-4 | [THD and SNR — Distortion of the Signal Generator Itself](04-spectrum/04-thd-snr.md) | Essential | BB | |
| 4-5 | [Noise Floor and Averaging](04-spectrum/05-noise-floor-averaging.md) | Essential | BB | |
| 4-6 | [Looking at a Narrow Band with CZT (Zoom)](04-spectrum/06-czt-zoom.md) | Introductory | BB | AD3 |
| 4-7 | [Spectrum of an AM Wave — Carrier and Sidebands](04-spectrum/07-am-spectrum.md) | Introductory | BB | |
| 4-8 | [Spectrum of an FM Wave](04-spectrum/08-fm-spectrum.md) | Introductory | BB | |
| 4-9 | [Output Spectrum of the 555](04-spectrum/09-555-spectrum.md) | Introductory | BB | |
| 4-10 | [Spectrum of Sound from a Microphone](04-spectrum/10-mic-spectrum.md) | Introductory | BB | |
| 4-11 | [Resolution Bandwidth and Number of Samples](04-spectrum/11-rbw-samples.md) | Intermediate | — | |
| 4-12 | [SFDR](04-spectrum/12-sfdr.md) | Intermediate | — | |
| 4-13 | [Thermal Noise of a Resistor and 1/f Noise (Amplified)](04-spectrum/13-thermal-noise.md) | Intermediate | BB | |
| 4-14 | [Two Tones, a First Look at Intermodulation (IMD)](04-spectrum/14-two-tone-imd.md) | Intermediate | BB | |
| 4-15 | [Spectrum of PWM and a Low-pass Filter](04-spectrum/15-pwm-lowpass.md) | Intermediate | BB | |
| 4-16 | [Noise Spectrum of a Switching Power Supply](04-spectrum/16-smps-noise-spectrum.md) | Intermediate | BB | |
| 4-17 | [Peak Hold and Waterfall](04-spectrum/17-peak-hold-waterfall.md) | Intermediate | — | |
| 4-18 | [Imitating Phase Noise (Spreading Skirts)](04-spectrum/18-phase-noise-mimic.md) | Intermediate | BB | |
| 4-19 | [Looking at the 455 kHz IF of an AM Radio](04-spectrum/19-am-radio-if-455k.md) | Intermediate | BB | |
| 4-20 | [Frequency Response of a Microphone (Pink Noise)](04-spectrum/20-mic-pink-noise.md) | Intermediate | BB | |

## Chapter 5 Network analyzer

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 5-1 | [Bode plot of an RC low-pass filter](05-network/01-rc-lowpass-bode.md) | Essential | BB | |
| 5-2 | [RC high-pass filter](05-network/02-rc-highpass.md) | Essential | BB | |
| 5-3 | [RL and LC resonance](05-network/03-rl-lc-resonance.md) | Essential | BB | |
| 5-4 | [Reading the phase and the −3 dB point](05-network/04-phase-and-3db.md) | Essential | BB | |
| 5-5 | [Sweep settings — start, stop, steps, amplitude, average](05-network/05-sweep-settings.md) | Essential | BB | |
| 5-6 | [Gain and bandwidth (GBW) of a non-inverting op amp amplifier](05-network/06-non-inverting-gbw.md) | Essential | BB | |
| 5-7 | [Nyquist and Nichols displays](05-network/07-nyquist-nichols.md) | Introductory | BB | |
| 5-8 | [The 9 MHz wall — measuring the NA itself with a through](05-network/08-9mhz-wall.md) | Introductory | BB | |
| 5-9 | [Two-stage RC and −40 dB/dec](05-network/09-two-stage-rc-40db.md) | Introductory | BB | |
| 5-10 | [Measuring the feedback path of a CR oscillator by breaking the loop](05-network/10-cr-oscillator-loop.md) | Introductory | BB | |
| 5-11 | [Twin-T notch](05-network/11-twin-t-notch.md) | Introductory | BB | |
| 5-12 | [External oscillator mode (without Wavegen)](05-network/12-external-oscillator-mode.md) | Introductory | BB | |
| 5-13 | [Input impedance of an inverting amplifier versus frequency](05-network/13-inverting-input-impedance.md) | Intermediate | BB | |
| 5-14 | [Capacitive load and peaking of a voltage follower](05-network/14-follower-capacitive-load.md) | Intermediate | BB | |
| 5-15 | [Q of a Sallen-Key low-pass filter](05-network/15-sallen-key-q.md) | Intermediate | BB | |
| 5-16 | [State-variable filter](05-network/16-state-variable-filter.md) | Intermediate | BB | |
| 5-17 | [Phase margin (breaking the loop)](05-network/17-phase-margin.md) | Intermediate | BB | |
| 5-18 | [Frequency response of a transformer](05-network/18-transformer-response.md) | Intermediate | BB | |
| 5-19 | [A 1 m cable up to 10 MHz](05-network/19-coax-1m.md) | Intermediate | — | |
| 5-20 | [The NA with a 10:1 probe](05-network/20-probe-10x-na.md) | Intermediate | BB | |
| 5-21 | [Tuning curve of a bar antenna and a variable capacitor](05-network/21-bar-antenna-tuning.md) | Intermediate | BB | |
| 5-22 | [Up to 25 MHz (BNC, perfboard)](05-network/22-25mhz-bnc-perfboard.md) | Intermediate | PF | |

## Chapter 6 Impedance measurement

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 6-1 | [\|Z\| and phase of a resistor — how a reference resistor measures](06-impedance/01-resistor-z-phase.md) | Essential | BB | |
| 6-2 | [C and ESR of a capacitor](06-impedance/02-capacitor-c-esr.md) | Essential | BB | |
| 6-3 | [L and Q of an inductor](06-impedance/03-inductor-l-q.md) | Essential | BB | |
| 6-4 | [Self-resonance (SRF) — where a 100 µH inductor becomes a capacitance](06-impedance/04-self-resonance.md) | Essential | BB | |
| 6-5 | [The Impedance Analyzer Adapter (automatic ranging)](06-impedance/05-impedance-adapter-autorange.md) | Introductory | — | |
| 6-6 | [Electrolytic and ceramic compared](06-impedance/06-electrolytic-vs-ceramic.md) | Introductory | BB | |
| 6-7 | [Open / Short compensation](06-impedance/07-open-short-compensation.md) | Introductory | BB | |
| 6-8 | [L and Q of a bar antenna](06-impedance/08-bar-antenna-l-q.md) | Introductory | BB | |
| 6-9 | [DC bias dependence of a ceramic capacitor (X7R)](06-impedance/09-ceramic-dc-bias.md) | Intermediate | BB | |
| 6-10 | [Up to 25 MHz — the SRF of a 0.1 µF capacitor](06-impedance/10-srf-25mhz.md) | Intermediate | PF | AD3 |
| 6-11 | [fs / fp of a crystal (10 MHz or less)](06-impedance/11-crystal-fs-fp.md) | Intermediate | BB | |
| 6-12 | [Ferrite bead (up to 10 MHz)](06-impedance/12-ferrite-bead.md) | Intermediate | BB | |
| 6-13 | [Impedance curve of a speaker](06-impedance/13-speaker-impedance.md) | Intermediate | — | |
| 6-14 | [Resonance of a piezo buzzer](06-impedance/14-piezo-resonance.md) | Intermediate | BB | |
| 6-15 | [Internal resistance of a battery (AC)](06-impedance/15-battery-ac-resistance.md) | Intermediate | — | |
| 6-16 | [Impedance of a thermistor and a CdS cell vs temperature and light](06-impedance/16-thermistor-cds.md) | Intermediate | BB | |

## Chapter 7 Logic and protocols

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 7-1 | [Watching a 555 and a 4017 with the logic analyzer](07-logic/01-logic-555-4017.md) | Essential | BB | |
| 7-2 | [Driving a counter from the pattern generator](07-logic/02-pattern-counter.md) | Essential | BB | |
| 7-3 | [Watching UART (Pico 2)](07-logic/03-uart-pico.md) | Essential | BB | |
| 7-4 | [Watching and driving I2C (temperature sensor)](07-logic/04-i2c-temperature.md) | Essential | BB | |
| 7-5 | [SPI](07-logic/05-spi.md) | Introductory | BB | |
| 7-6 | [Sending from the protocol analyzer](07-logic/06-uart-echo.md) | Introductory | BB | |
| 7-7 | [Triggering on a bus value](07-logic/07-bus-trigger.md) | Introductory | BB | |
| 7-8 | [Measuring setup and hold time](07-logic/08-setup-hold.md) | Introductory | BB | |
| 7-9 | [Catching contact bounce](07-logic/09-switch-bounce.md) | Introductory | BB | |
| 7-10 | [Measuring the duty cycle of PWM](07-logic/10-pwm-duty.md) | Introductory | BB | |
| 7-11 | [Driving a 74HC595 to light a 7-segment display](07-logic/11-shift-register-7seg.md) | Intermediate | BB | |
| 7-12 | [Gate propagation delay with Patterns + Scope](07-logic/12-gate-delay.md) | Intermediate | BB | |
| 7-13 | [I2C pull-ups and rise time (with the analog channels)](07-logic/13-i2c-pullup-rise.md) | Intermediate | BB | |
| 7-14 | [1-Wire (DS18B20)](07-logic/14-onewire-ds18b20.md) | Intermediate | BB | |
| 7-15 | [Logic thresholds (3.3 V / 5 V) and the verdict](07-logic/15-logic-threshold.md) | Intermediate | BB | |
| 7-16 | [A state machine from patterns (a ROM stand-in)](07-logic/16-rom-state-machine.md) | Intermediate | BB | |
| 7-17 | [Evaluating a debouncing circuit (Static I/O + Scope)](07-logic/17-debounce-evaluation.md) | Intermediate | BB | |
| 7-18 | [Recording a microcontroller boot log (UART) over a long time](07-logic/18-boot-log-record.md) | Intermediate | BB | |
| 7-19 | [Finding a truth table — Pattern sends every input, Logic checks the 74HC00 outputs](07-logic/19-nand-truth-table.md) | Intermediate | BB | |
| 7-20 | [Telling the families apart by quiescent current — measuring the supply current of a 74LS00 and a 74HC00 with a shunt](07-logic/20-quiescent-current-ls-hc.md) | Intermediate | BB | |
| 7-21 | [Characteristics of the Pico ADC (linearity and noise)](07-logic/21-pico-adc-linearity.md) | Intermediate | BB | |
| 7-22 | [A DAC from PWM and RC](07-logic/22-pwm-rc-dac.md) | Intermediate | BB | |
| 7-23 | [Clock overshoot and ringing](07-logic/23-clock-overshoot-ringing.md) | Intermediate | BB | |
| 7-24 | [Jitter](07-logic/24-jitter.md) | Intermediate | BB | |
| 7-25 | [Imitating an eye pattern](07-logic/25-eye-pattern.md) | Intermediate | BB | |
| 7-26 | [ADC sampling and aliasing on the Pico](07-logic/26-adc-sampling-alias.md) | Intermediate | BB | |

## Chapter 8 The limits of a breadboard, and the perfboard

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 8-1 | [S21 of a single-jumper thru from 100 kHz to 10 MHz](08-breadboard-limits/01-jumper-s21.md) | Essential | BB | |
| 8-2 | [Measuring the capacitance to the next row (a few pF)](08-breadboard-limits/02-row-capacitance.md) | Essential | BB | |
| 8-3 | [Inductance of a jumper wire](08-breadboard-limits/03-jumper-inductance.md) | Essential | BB | |
| 8-4 | [RC low-pass, theory against measurement (1 MHz and 10 MHz)](08-breadboard-limits/04-rc-lowpass-deviation.md) | Essential | BB | |
| 8-5 | [Crosstalk, what leaks into the next row](08-breadboard-limits/05-crosstalk.md) | Introductory | BB | |
| 8-6 | [GND impedance of the rail](08-breadboard-limits/06-rail-impedance.md) | Introductory | BB | |
| 8-7 | [Building the same circuit on perfboard to compare](08-breadboard-limits/07-perfboard-comparison.md) | Introductory | BB / PF | |
| 8-8 | [The same thru, to 25 MHz over BNC and 1–100 MHz on the LiteVNA64](08-breadboard-limits/08-bnc-vs-nanovna.md) | Introductory | PF | |
| 8-9 | [Where to put the decoupling capacitor (near / far)](08-breadboard-limits/09-decoupling-placement.md) | Intermediate | BB | |
| 8-10 | [Routing GND — single-point grounding and loops](08-breadboard-limits/10-ground-loop.md) | Intermediate | BB | |
| 8-11 | [The antenna effect of a long wire (broadcast pickup)](08-breadboard-limits/11-wire-antenna.md) | Intermediate | BB | |
| 8-12 | [Power rail noise (adding a switching power supply)](08-breadboard-limits/12-switching-rail-noise.md) | Intermediate | BB | |
| 8-13 | [The effect of a GND plane (copper tape) on perfboard](08-breadboard-limits/13-copper-tape-plane.md) | Intermediate | PF | |
| 8-14 | [How long a jumper can carry a 10 MHz square wave](08-breadboard-limits/14-jumper-length.md) | Intermediate | BB | |

## Chapter 9 Amplifier characteristics

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 9-1 | [Gain and bandwidth of a common-emitter amplifier (NA)](09-amplifiers/01-common-emitter-bandwidth.md) | Essential | BB | |
| 9-2 | [GBW and slew rate of an op amp](09-amplifiers/02-opamp-gbw-slew-rate.md) | Essential | BB | |
| 9-3 | [1 dB compression point](09-amplifiers/03-1db-compression.md) | Introductory | BB | |
| 9-4 | [Two-tone IMD (Wavegen 2 ch + FFT)](09-amplifiers/04-two-tone-imd.md) | Introductory | BB | |
| 9-5 | [THD vs output](09-amplifiers/05-thd-vs-output.md) | Introductory | BB | |
| 9-6 | [Ic–Vce curves of a transistor with the Tracer](09-amplifiers/06-tracer-ic-vce.md) | Introductory | BB | |
| 9-7 | [Measuring hFE](09-amplifiers/07-hfe.md) | Intermediate | BB | |
| 9-8 | [Id–Vgs of a MOSFET](09-amplifiers/08-mosfet-id-vgs.md) | Intermediate | BB | |
| 9-9 | [Phase margin (breaking the loop)](09-amplifiers/09-phase-margin.md) | Intermediate | BB | |
| 9-10 | [Input impedance (series resistor method)](09-amplifiers/10-input-impedance.md) | Intermediate | BB | |
| 9-11 | [Output impedance (load method)](09-amplifiers/11-output-impedance.md) | Intermediate | BB | |
| 9-12 | [PSRR](09-amplifiers/12-psrr.md) | Intermediate | BB | |
| 9-13 | [CMRR (differential)](09-amplifiers/13-cmrr.md) | Intermediate | BB | |
| 9-14 | [Frequency response and distortion of the LM386](09-amplifiers/14-lm386.md) | Intermediate | BB | |
| 9-15 | [Crossover distortion of a push-pull stage by FFT](09-amplifiers/15-crossover-fft.md) | Intermediate | BB | |
| 9-16 | [Input-referred noise](09-amplifiers/16-input-noise.md) | Intermediate | BB | |

## Chapter 10 Power supplies and noise

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 10-1 | [Ripple by FFT](10-power-noise/01-ripple-fft.md) | Essential | BB | |
| 10-2 | [Load transient response](10-power-noise/02-load-transient.md) | Introductory | BB | |
| 10-3 | [PSRR of a regulator](10-power-noise/03-psrr.md) | Intermediate | BB | |
| 10-4 | [Output impedance versus frequency](10-power-noise/04-output-impedance.md) | Intermediate | BB | |
| 10-5 | [The effect of decoupling](10-power-noise/05-decoupling.md) | Intermediate | BB | |
| 10-6 | [Switching noise](10-power-noise/06-switching-noise.md) | Intermediate | BB | |
| 10-7 | [LDO versus switching](10-power-noise/07-ldo-vs-switching.md) | Intermediate | BB | |
| 10-8 | [Ground loops](10-power-noise/08-ground-loop.md) | Intermediate | BB | |

## Chapter 11 Automation

| # | Exercise | Tier | Board | Device |
| --- | --- | --- | --- | --- |
| 11-1 | [Automating a sweep and measurement with Script (continuing 1-5)](11-automation/01-script-sweep.md) | Essential | BB | |
| 11-2 | [First steps with the WaveForms SDK (Python)](11-automation/02-sdk-first-steps.md) | Introductory | BB | |
| 11-3 | [Batch measurement of 10 parts](11-automation/03-batch-measurement.md) | Intermediate | BB | |
| 11-4 | [Turning a CSV into a graph (matplotlib)](11-automation/04-csv-matplotlib.md) | Intermediate | — | |
| 11-5 | [Capturing the scope with the SDK and writing your own FFT](11-automation/05-sdk-fft.md) | Intermediate | — | |
| 11-6 | [Pass/fail judgment with Script (a mock inspection)](11-automation/06-script-pass-fail.md) | Intermediate | BB | |
| 11-7 | [Long-term recording with a logger (1 day)](11-automation/07-long-logger.md) | Intermediate | BB | |
| 11-8 | [Putting measured values on a tommie-fence figure as annotations](11-automation/08-annotate-measured.md) | Intermediate | — | |

<!-- toc:end -->
