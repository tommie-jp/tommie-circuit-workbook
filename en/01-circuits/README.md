---
title: The circuits book
ja: 5577f6a412bd763159f3a4ec87aa7676d155bd7a
---

# The circuits book

> [!WARNING]
> This book was written by an AI (Claude) and has not been reviewed by a human expert. Circuits, numbers and procedures
> may be wrong. Check them yourself before you build.

From the basics of DC to practical circuits: Chapters 0–12, the tools in Chapter 13, and a sequel to the radio chapter in Chapter 14. Each exercise
puts a breadboard wiring diagram (` ```breadboard `) and the waveform seen on the Analog Discovery 3 (` ```scope `) next to the schematic (` ```circuit `),
so that you can build the circuit you have read and check it. Chapter 12, whose circuits become finished projects, also has a perfboard wiring diagram.

- **Era**: Classic = an old circuit worth knowing, Current = today's standard. Next to a classic stands its modern equivalent
  (for example, a self-flashing LED next to the LM3909)
- **Not covered**: vacuum tubes, and circuits connected directly to mains power (100 V AC).
  The transformer experiments use an AC adapter of about 12 V or the output of a signal generator
- **The supply is 5 V by default**. The transformer experiments use an AC adapter of about 12 V, the input of a regulator is 9–12 V,
  and relays and motors use the rating of the part. Any other exercise that does not use 5 V gives the reason
- The chapters are in reading order. 0 is the tools, 1–5 are the trunk (after these you can read a circuit), 6–7 handle power,
  8–9 are inputs and radio waves, 10–11 are digital, and 12 finishes the book
- **Chapter 13 is about a tool** (the bench power supply — using constant voltage and constant current). You may read it before Chapter 1.
  The bench power supply itself is the subject, so the exercises of Chapter 13 are outside the rule "5 V by default" and each one sets its own voltage.
  0-6 (bench power supply and function generator) is the entrance to Chapter 13, and 13-1 to 13-3 continue with how to use the supply
- **Chapter 14 continues Chapter 9** (I/Q and direct conversion). It builds circuits that receive with two signals 90° apart (I and Q), step by step from
  the 90° of an RC-CR network (14-1) to an IQ medium-wave radio (14-7). Read 9-10 (superheterodyne) and 9-12 (balanced mixer) first

## How to read this book

- **First read only the Essential exercises, in chapter order**. The 50 Essential exercises teach the whole sequence of reading a schematic, building it on a breadboard
  and checking it with an instrument. When you are used to it, go on to the Introductory exercises of the same chapters
- **Tier** in the contents is the level of difficulty. The tiers are nested: Essential ⊂ Introductory ⊂ Intermediate ⊂ Advanced. The Intermediate tier is still being written.
  Advanced exercises need a program on the Pico 2 (9-16, 9-17, 14-6 to 14-8, 14-10)
- **Board** in the contents is the board you build on. BB = breadboard, PF = perfboard,
  CB = copper-clad board (a board fully covered with copper), blank = an exercise with a schematic only
- The order inside an exercise is overview → schematic → wiring diagram → instrument settings → values to check.
  After building, compare with "Values to check". If they agree, the experiment is a success
- The rules that the exercises of this book follow (the usable range of each board, the standard instruments and the standard parts) are in [rules.md](rules.md).
  They are also a rough guide when you collect parts and instruments

<!-- toc:start -->

Essential, Introductory, Intermediate and Advanced are the numbers of planned exercises, counted as nested sets (Introductory
includes Essential, Intermediate includes Introductory, and Advanced is everything). Written is the number of finished exercises.
A finished exercise is a link.

| Chapter | Title | Essential | Introductory | Intermediate | Advanced | Written |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | Measurement and tools | 3 | 6 | 10 | 10 | 10 |
| 1 | Basics — DC and passive parts | 5 | 10 | 17 | 17 | 17 |
| 2 | Transistors — BJT and FET | 6 | 12 | 21 | 21 | 21 |
| 3 | Oscillators and timers | 5 | 9 | 16 | 16 | 16 |
| 4 | Op-amps | 5 | 11 | 20 | 20 | 20 |
| 5 | Power supplies | 5 | 10 | 18 | 18 | 18 |
| 6 | Transformers and coils | 2 | 5 | 10 | 10 | 10 |
| 7 | Power | 3 | 7 | 14 | 14 | 14 |
| 8 | Sensors | 5 | 10 | 20 | 20 | 20 |
| 9 | RF — radio and transmission | 4 | 14 | 25 | 27 | 27 |
| 10 | Logic | 4 | 8 | 20 | 20 | 15 |
| 11 | Microcontrollers and modern standards | 2 | 6 | 13 | 13 | 13 |
| 12 | Practical circuits — finished projects | 1 | 3 | 10 | 10 | 10 |
| 13 | Bench power supply — using constant voltage and constant current | 0 | 3 | 8 | 8 | 8 |
| 14 | I/Q and direct conversion — receiving with two signals 90° apart | 0 | 1 | 6 | 10 | 10 |
| **Total** | | **50** | **115** | **228** | **234** | **229** |

## Chapter 0 Measurement and tools

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 0-1 | [Measuring Voltage, Current and Resistance with a Multimeter — Using a Voltage Divider](00-measure/01-multimeter.md) | Essential | | BB |
| 0-2 | [Breadboard Continuity and Reading a Schematic — Columns, Rails and Nets](00-measure/02-continuity.md) | Essential | | BB |
| 0-3 | [Viewing Waveforms on an Oscilloscope — The 555 Output on a PC Oscilloscope or the AD3](00-measure/03-oscilloscope.md) | Essential | Current | BB |
| 0-4 | [A Homemade Meter — Shunts and Multipliers](00-measure/04-shunt-multiplier.md) | Introductory | Classic | BB |
| 0-5 | [hFE Checker](00-measure/05-hfe-checker.md) | Introductory | Classic | BB |
| 0-6 | [Bench Power Supply and Function Generator — Experimenting with a Current Limit](00-measure/06-bench-supply-limiting.md) | Introductory | Current | BB |
| 0-7 | [Measuring and Confirming a Thévenin Equivalent](00-measure/07-thevenin.md) | Intermediate | | BB |
| 0-8 | [Capacitance Meter — Measuring with a Bridge](00-measure/08-capacitance-bridge.md) | Intermediate | Classic | BB |
| 0-9 | [Frequency Counter (CMOS)](00-measure/09-frequency-counter.md) | Intermediate | | BB |
| 0-10 | [Logic Probe and Audible Detector](00-measure/10-logic-probe.md) | Intermediate | Classic | BB |

## Chapter 1 Basics — DC and passive parts

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 1-1 | [Lighting an LED — a resistor sets the current](01-basics/01-led.md) | Essential | | BB |
| 1-2 | [Series, Parallel and Voltage Dividers](01-basics/02-series-parallel.md) | Essential | | BB |
| 1-3 | [Charging and Discharging a Capacitor — Seeing the RC Time Constant with an LED](01-basics/03-rc-charge.md) | Essential | | BB |
| 1-4 | [Diode Direction and Forward Voltage — Comparing LED Colors](01-basics/04-diode-direction.md) | Essential | | BB |
| 1-5 | [RC Low-Pass and High-Pass](01-basics/05-rc-filter.md) | Essential | | BB |
| 1-6 | [A Voltage Divider with a Potentiometer](01-basics/06-potentiometer-divider.md) | Introductory | | BB |
| 1-7 | [Wheatstone Bridge](01-basics/07-wheatstone-bridge.md) | Introductory | Classic | BB |
| 1-8 | [Capacitors in Series and Parallel, Comparing Time Constants](01-basics/08-cap-series-parallel.md) | Introductory | | BB |
| 1-9 | [Diode Clipper and Clamper](01-basics/09-diode-clipper-clamper.md) | Introductory | | BB |
| 1-10 | [Voltage Multiplier — With Diodes and Capacitors (Cockcroft–Walton)](01-basics/10-cockcroft-walton.md) | Intermediate | Classic | BB |
| 1-11 | [LC Resonance — Series and Parallel](01-basics/11-lc-resonance.md) | Intermediate | | BB |
| 1-12 | [Protection Devices — Fuse, PTC and Varistor](01-basics/12-protection-devices.md) | Intermediate | | BB |
| 1-13 | [A Reference Voltage from a Zener](01-basics/13-zener-reference.md) | Intermediate | | BB |
| 1-14 | [Potato Battery and Lemon Battery](01-basics/14-lemon-battery.md) | Intermediate | Classic | BB |
| 1-15 | [Thermocouple — A Voltage from Two Metals](01-basics/15-thermocouple.md) | Intermediate | Classic | BB |
| 1-16 | [The Nonlinear Lamp — Temperature Coefficient of Resistance](01-basics/16-lamp-nonlinear.md) | Intermediate | | BB |
| 1-17 | [Viewing the RC Filter with the Spectrum and a VNA — Choosing an Instrument](01-basics/17-rc-filter-spectrum-vna.md) | Introductory | | BB |

## Chapter 2 Transistors — BJT and FET

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 2-1 | [Transistor Switch (LED)](02-transistors/01-transistor-switch.md) | Essential | | BB |
| 2-2 | [Emitter Follower](02-transistors/02-emitter-follower.md) | Essential | | BB |
| 2-3 | [Common-Emitter Amplifier (Self-Bias)](02-transistors/03-common-emitter.md) | Essential | | BB |
| 2-4 | [Darlington Pair, Lit by a Finger Touch](02-transistors/04-darlington-touch.md) | Essential | | BB |
| 2-5 | [MOSFET Switch (2N7000, Logic Level)](02-transistors/05-mosfet-switch.md) | Essential | Current | BB |
| 2-6 | [Differential Amplifier](02-transistors/06-differential-amp.md) | Essential | | BB |
| 2-7 | [Current Mirror](02-transistors/07-current-mirror.md) | Introductory | | BB |
| 2-8 | [Comparing Collector-Feedback Bias and Voltage-Divider Bias](02-transistors/08-bias-comparison.md) | Introductory | | BB |
| 2-9 | [JFET Constant Current](02-transistors/09-jfet-current-source.md) | Introductory | | BB |
| 2-10 | [Push-Pull (Class B) and Crossover Distortion](02-transistors/10-push-pull.md) | Introductory | | BB |
| 2-11 | [PNP High-Side Switch](02-transistors/11-pnp-high-side.md) | Introductory | | BB |
| 2-12 | [Cascode](02-transistors/12-cascode.md) | Intermediate | | |
| 2-13 | [Schmitt Trigger (2 Transistors)](02-transistors/13-schmitt-2tr.md) | Intermediate | Classic | |
| 2-14 | [Constant Current Source — Transistor + Zener / 2 Transistors](02-transistors/14-constant-current.md) | Intermediate | | |
| 2-15 | [Two-Stage Amplifier with Negative Feedback](02-transistors/15-two-stage-feedback.md) | Intermediate | | |
| 2-16 | [Class A Power Amplifier (Driving a Speaker)](02-transistors/16-class-a-amp.md) | Intermediate | | |
| 2-17 | [MOSFET Gate Drive — Gate Resistor, Pull-Down and Miller Capacitance](02-transistors/17-mosfet-gate-drive.md) | Intermediate | Current | |
| 2-18 | [IGBT Switch](02-transistors/18-igbt-switch.md) | Intermediate | Current | |
| 2-19 | [Isolation with a Photocoupler](02-transistors/19-photocoupler.md) | Intermediate | Current | |
| 2-20 | [Triggering a Thyristor and a Triac (Low-Voltage AC)](02-transistors/20-thyristor-triac-trigger.md) | Intermediate | Classic | |
| 2-21 | [Splitting the Emitter Resistor — Setting Bias and Gain Separately](02-transistors/21-split-emitter.md) | Introductory | | BB |

## Chapter 3 Oscillators and timers

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 3-1 | [Astable Multivibrator, LEDs Blinking Alternately](03-oscillators/01-astable-multivibrator.md) | Essential | Classic | BB |
| 3-2 | [555 Astable, Blinking an LED](03-oscillators/02-555-astable.md) | Essential | | BB |
| 3-3 | [555 monostable — a timer](03-oscillators/03-555-monostable.md) | Essential | | BB |
| 3-4 | [Relaxation oscillation — a buzzer with two transistors](03-oscillators/04-relaxation-oscillator-buzzer.md) | Essential | Classic | BB |
| 3-5 | [Crystal oscillation — CMOS inverter plus crystal](03-oscillators/05-crystal-oscillator.md) | Essential | | BB |
| 3-6 | [555 PWM — dimming an LED with a potentiometer](03-oscillators/06-555-pwm.md) | Introductory | | BB |
| 3-7 | [Wien bridge — a sine wave from an op amp](03-oscillators/07-wien-bridge.md) | Introductory | Classic | BB |
| 3-8 | [RC oscillation with a Schmitt CMOS inverter (40106)](03-oscillators/08-schmitt-rc-oscillator.md) | Introductory | | BB |
| 3-9 | [Monostable (two transistors)](03-oscillators/09-transistor-monostable.md) | Intermediate | Classic | |
| 3-10 | [Colpitts](03-oscillators/10-colpitts.md) | Intermediate | Classic | |
| 3-11 | [Phase-shift oscillation (3 RC stages)](03-oscillators/11-phase-shift.md) | Intermediate | Classic | |
| 3-12 | [Two 555 stages — a siren](03-oscillators/12-555-siren.md) | Intermediate | | |
| 3-13 | [VCO — pin 5 of the 555](03-oscillators/13-555-vco.md) | Intermediate | | |
| 3-14 | [LM3909 (classic) and a self-flashing LED (modern) side by side](03-oscillators/14-lm3909-flasher.md) | Intermediate | Classic/Current | |
| 3-15 | [Ring oscillator (3 inverter stages)](03-oscillators/15-ring-oscillator.md) | Intermediate | | |
| 3-16 | [Examining the output of the Schmitt oscillator — square-wave harmonics and LED current](03-oscillators/16-schmitt-square-spectrum.md) | Introductory | | BB |

## Chapter 4 Op-amps

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 4-1 | [Voltage follower](04-opamps/01-voltage-follower.md) | Essential | | BB |
| 4-2 | [Non-inverting amplifier](04-opamps/02-non-inverting-amp.md) | Essential | | BB |
| 4-3 | [Inverting amplifier](04-opamps/03-inverting-amp.md) | Essential | | BB |
| 4-4 | [Comparator — a CdS cell sets the threshold](04-opamps/04-comparator-cds.md) | Essential | | BB |
| 4-5 | [Summing amplifier (mixer)](04-opamps/05-summing-amp.md) | Essential | | BB |
| 4-6 | [Integrator](04-opamps/06-integrator.md) | Introductory | | BB |
| 4-7 | [Differential amplifier](04-opamps/07-differential-amp.md) | Introductory | | BB |
| 4-8 | [Schmitt trigger (hysteresis)](04-opamps/08-schmitt-trigger.md) | Introductory | | BB |
| 4-9 | [Differentiator](04-opamps/09-differentiator.md) | Introductory | | BB |
| 4-10 | [Active low-pass filter (Sallen-Key)](04-opamps/10-sallen-key-lowpass.md) | Introductory | | BB |
| 4-11 | [Using a single supply — virtual GND, rail-to-rail](04-opamps/11-single-supply.md) | Introductory | Current | BB |
| 4-12 | [Precision rectifier and peak hold](04-opamps/12-precision-rectifier.md) | Intermediate | | |
| 4-13 | [Instrumentation amplifier (three op amps)](04-opamps/13-instrumentation-amp.md) | Intermediate | | |
| 4-14 | [Current to voltage (transimpedance, photodiode)](04-opamps/14-transimpedance.md) | Intermediate | | |
| 4-15 | [Voltage to current (constant-current LED driver)](04-opamps/15-led-current-driver.md) | Intermediate | | |
| 4-16 | [High-pass and band-pass](04-opamps/16-highpass-bandpass.md) | Intermediate | | |
| 4-17 | [Comparator IC (LM393, open collector)](04-opamps/17-lm393-open-collector.md) | Intermediate | Current | |
| 4-18 | [Window comparator](04-opamps/18-window-comparator.md) | Intermediate | | |
| 4-19 | [Triangle and square wave generator (integrator + Schmitt)](04-opamps/19-triangle-square-generator.md) | Intermediate | | |
| 4-20 | [Feedback stability — capacitive load and phase compensation](04-opamps/20-capacitive-load.md) | Intermediate | | |

## Chapter 5 Power supplies

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 5-1 | [Half-wave, full-wave and bridge rectification with smoothing (low-voltage AC)](05-power-supplies/01-rectifier-filter.md) | Essential | | BB |
| 5-2 | [Series regulator with a zener diode and a transistor](05-power-supplies/02-zener-series-regulator.md) | Essential | Classic | BB |
| 5-3 | [Three-terminal regulator (7805)](05-power-supplies/03-three-terminal-regulator.md) | Essential | | BB / PF |
| 5-4 | [LDO — USB 5 V → 3.3 V](05-power-supplies/04-ldo-usb.md) | Essential | Current | BB / PF |
| 5-5 | [Boost converter — Joule thief](05-power-supplies/05-joule-thief.md) | Essential | Classic | BB |
| 5-6 | [Step-down switching (MC34063 or a module)](05-power-supplies/06-buck-converter.md) | Introductory | Current | BB |
| 5-7 | [Charge pump — negative voltage with a 555](05-power-supplies/07-charge-pump-negative.md) | Introductory | | BB |
| 5-8 | [Li-ion charging (TP4056 module) and protection](05-power-supplies/08-liion-charging.md) | Introductory | Current | BB |
| 5-9 | [Reverse polarity protection — diode / P-MOSFET](05-power-supplies/09-reverse-polarity-protection.md) | Introductory | Current | BB |
| 5-10 | [Constant current (LM317)](05-power-supplies/10-lm317-constant-current.md) | Intermediate | | |
| 5-11 | [Boost switching (MT3608)](05-power-supplies/11-mt3608-boost.md) | Intermediate | Current | |
| 5-12 | [Battery level checker](05-power-supplies/12-battery-checker.md) | Intermediate | | |
| 5-13 | [Solar cell + supercapacitor](05-power-supplies/13-solar-supercap.md) | Intermediate | Current | |
| 5-14 | [Measuring ripple and decoupling](05-power-supplies/14-ripple-decoupling.md) | Intermediate | | |
| 5-15 | [Power supply protection — fuse, PTC, TVS](05-power-supplies/15-ptc-tvs-protection.md) | Intermediate | | |
| 5-16 | [Negative supply (ICL7660)](05-power-supplies/16-icl7660-negative.md) | Intermediate | | |
| 5-17 | [Current limit (foldback)](05-power-supplies/17-foldback-current-limit.md) | Intermediate | | |
| 5-18 | [Keeping a power bank from switching off — dummy load and intermittent pulses](05-power-supplies/18-powerbank-keepalive.md) | Introductory | Current | BB |

## Chapter 6 Transformers and coils

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 6-1 | [Transformer basics — step-up, step-down and isolation with low-voltage AC](06-transformers/01-transformer-basics.md) | Essential | | BB |
| 6-2 | [Back EMF of a coil — an LED lights the moment you switch off, the flyback diode](06-transformers/02-back-emf.md) | Essential | | BB |
| 6-3 | [Homemade transformer — measuring the turns ratio](06-transformers/03-diy-transformer.md) | Introductory | Classic | BB |
| 6-4 | [Center tap and full-wave rectification](06-transformers/04-center-tap-rectifier.md) | Introductory | | BB |
| 6-5 | [Listening to a magnetic field — coil and sound](06-transformers/05-listen-to-magnetic-field.md) | Introductory | Classic | BB |
| 6-6 | [Flyback converter (small)](06-transformers/06-flyback.md) | Intermediate | Current | |
| 6-7 | [Saturation of an inductor](06-transformers/07-inductor-saturation.md) | Intermediate | | |
| 6-8 | [Mutual induction and polarity (dots)](06-transformers/08-mutual-dot.md) | Intermediate | | |
| 6-9 | [Current transformer](06-transformers/09-current-transformer.md) | Intermediate | | |
| 6-10 | [Wireless power — an LED through resonant coils](06-transformers/10-wireless-power.md) | Intermediate | Current | |

## Chapter 7 Power

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 7-1 | [Relay driver — transistor and flyback diode](07-power/01-relay-driver.md) | Essential | | BB |
| 7-2 | [PWM control of a DC motor (MOSFET)](07-power/02-motor-pwm.md) | Essential | Current | BB |
| 7-3 | [H-bridge — forward and reverse](07-power/03-h-bridge.md) | Essential | | BB |
| 7-4 | [Stepper motor (ULN2003)](07-power/04-stepper-motor.md) | Introductory | | BB |
| 7-5 | [Servo — angle set by pulse width](07-power/05-servo-pulse-angle.md) | Introductory | Current | BB |
| 7-6 | [Constant current for a power LED](07-power/06-power-led-constant-current.md) | Introductory | Current | PF |
| 7-7 | [High side and low side](07-power/07-high-side-low-side.md) | Introductory | | BB |
| 7-8 | [Gate driver IC](07-power/08-gate-driver.md) | Intermediate | Current | BB |
| 7-9 | [Brushless motor principle (three-phase, simplified)](07-power/09-bldc-3phase.md) | Intermediate | Current | |
| 7-10 | [Solenoid](07-power/10-solenoid.md) | Intermediate | | |
| 7-11 | [Electronic load](07-power/11-electronic-load.md) | Intermediate | | |
| 7-12 | [Thermal design — heat sinking and measuring temperature](07-power/12-thermal.md) | Intermediate | | |
| 7-13 | [Triac phase control (low-voltage AC)](07-power/13-triac-phase.md) | Intermediate | Classic | |
| 7-14 | [Solid-state relay (phototriac)](07-power/14-ssr.md) | Intermediate | Current | |

## Chapter 8 Sensors

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 8-1 | [A CdS cell lights an LED when it gets dark](08-sensors/01-cds.md) | Essential | | BB |
| 8-2 | [A temperature alarm with a thermistor](08-sensors/02-thermistor-alarm.md) | Essential | | BB |
| 8-3 | [Touch switch (human body)](08-sensors/03-touch-switch.md) | Essential | Classic | BB |
| 8-4 | [Responding to Sound with a Microphone](08-sensors/04-mic.md) | Essential | | BB |
| 8-5 | [Infrared LED and Phototransistor — Detecting Interrupted Light](08-sensors/05-photointerrupter.md) | Essential | | BB |
| 8-6 | [Motion Sensing (PIR Module)](08-sensors/06-pir.md) | Introductory | Current | BB |
| 8-7 | [Ultrasonic (HC-SR04)](08-sensors/07-ultrasonic.md) | Introductory | Current | BB |
| 8-8 | [Hall Sensor (Magnet)](08-sensors/08-hall-sensor.md) | Introductory | | BB |
| 8-9 | [Water Level and Soil Moisture (Electrodes)](08-sensors/09-water-level-electrodes.md) | Introductory | Classic | BB |
| 8-10 | [Temperature Sensor IC (LM35 / TMP36)](08-sensors/10-temperature-ic.md) | Introductory | Current | BB |
| 8-11 | [Reed Switch](08-sensors/11-reed-switch.md) | Intermediate | | BB |
| 8-12 | [Piezo (Knock)](08-sensors/12-piezo-knock.md) | Intermediate | | BB |
| 8-13 | [Acceleration (Module)](08-sensors/13-accelerometer.md) | Intermediate | Current | BB |
| 8-14 | [Capacitive Touch — Change of Oscillation Frequency](08-sensors/14-capacitive-touch.md) | Intermediate | Current | BB |
| 8-15 | [Rotary Encoder](08-sensors/15-rotary-encoder.md) | Intermediate | | BB |
| 8-16 | [Humidity (DHT)](08-sensors/16-dht11.md) | Intermediate | Current | BB |
| 8-17 | [Air Pressure (I2C)](08-sensors/17-bmp280-i2c.md) | Intermediate | Current | BB |
| 8-18 | [A Solar Cell as a Light Sensor](08-sensors/18-solar-cell-sensor.md) | Intermediate | | BB |
| 8-19 | [Short-Circuit Current of a Photodiode](08-sensors/19-photodiode.md) | Intermediate | | BB |
| 8-20 | [An LED as a Light Receiver](08-sensors/20-led-light-sensor.md) | Intermediate | Classic | BB |

## Chapter 9 RF — radio and transmission

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 9-1 | [LC Tuning — Seeing Resonance with an LED](09-rf/01-lc-resonance.md) | Essential | | BB |
| 9-2 | [Germanium Radio](09-rf/02-crystal-radio.md) | Essential | Classic | BB |
| 9-3 | [One-Transistor Radio — RF Amplification and Diode Detection](09-rf/03-one-transistor-radio.md) | Essential | Classic | BB |
| 9-4 | [FM Transmitter (1 Transistor)](09-rf/04-fm-transmitter.md) | Introductory | Classic | CB |
| 9-5 | [One-Transistor Reflex Radio](09-rf/05-reflex-radio.md) | Introductory | Classic | BB |
| 9-6 | [Superregenerative FM Radio](09-rf/06-superregen-fm.md) | Introductory | Classic | CB |
| 9-7 | [AM Modulation — Swinging a 555 Carrier with Audio](09-rf/07-am-modulation.md) | Essential | | BB |
| 9-8 | [Radio IC (LMF501T / TA7642)](09-rf/08-radio-ic.md) | Introductory | | BB |
| 9-9 | [Two-Transistor Radio — RF Amplification + AF Amplification](09-rf/09-two-transistor-radio.md) | Intermediate | Classic | BB |
| 9-10 | [Superheterodyne (6 Transistors, IF 455 kHz)](09-rf/10-superheterodyne.md) | Intermediate | Classic | BB |
| 9-11 | [Comparing Diode Detection and Transistor Detection](09-rf/11-detector-comparison.md) | Intermediate | | BB |
| 9-12 | [Balanced Mixer](09-rf/12-balanced-mixer.md) | Intermediate | | BB |
| 9-13 | [FM Demodulation — Slope Detection](09-rf/13-fm-slope-detector.md) | Intermediate | Classic | BB |
| 9-14 | [27 MHz Transmitter (Toy Radio Control)](09-rf/14-27mhz-rc-toy.md) | Intermediate | Classic | CB / PF |
| 9-15 | [Antennas — Dipole and Loop, SWR](09-rf/15-antenna-dipole-loop.md) | Intermediate | | CB |
| 9-16 | [DDS Module — Output 7 MHz from a Pico 2 and View It on a tinySA](09-rf/16-dds-sdr-module.md) | Advanced | Current | BB |
| 9-17 | [2.4 GHz Module (nRF24) and Pico 2](09-rf/17-nrf24-pico.md) | Advanced | Current | BB |
| 9-18 | [Modulating the FM Transmitter with the AD Signal Generator — 1 kHz in Place of the Microphone](09-rf/18-fm-transmitter-wavegen.md) | Introductory | Classic | CB |
| 9-25 | [AGC — Lower the Gain Automatically So the Volume Does Not Jump on a Strong Station](09-rf/25-agc.md) | Intermediate | | BB |
| 9-26 | [Parallel Transmitter Final — Equalize the Current with Emitter Ballast Resistors (2N3866)](09-rf/26-parallel-final-ballast.md) | Intermediate | | PF |
| 9-27 | [Transistor and Board of the FM Transmitter — Why the 2SC3355 and a Copper-Clad Board, and an Estimate of Why the Oscillation Frequency Drops](09-rf/27-fm-transmitter-parts-and-board.md) | Introductory | Classic | CB |
| 9-28 | [Seeing the Carrier and Harmonics of the FM Transmitter with a tinySA](09-rf/28-fm-transmitter-tinysa.md) | Introductory | Classic | CB |
| 9-29 | [Measuring AM Modulation — the Audio Path and the Sidebands on a Spectrum Analyzer](09-rf/29-am-modulation-measure.md) | Introductory | | BB |
| 9-30 | [Seeing the Oscillation of the Super-Regenerative FM Radio with a tinySA — Quench Sidebands and Tuning Range](09-rf/30-superregen-fm-tinysa.md) | Introductory | Classic | CB |
| 9-31 | [27 MHz Receiver (Toy RC) — Light an LED with Tuning, Detection and a Comparator](09-rf/31-27mhz-rc-toy-receiver.md) | Intermediate | Classic | CB / PF |
| 9-32 | [Current Waveform of LC Resonance — Phase on Either Side of Resonance, Output Resistance of the Generator, and Why the LED Stays out of the Loop](09-rf/32-lc-resonance-phase.md) | Introductory | | BB |
| 9-33 | [Microwave Oven Detector — Detect 2.45 GHz with a Diode, Amplify the 50/60 Hz Keying and Light an LED](09-rf/33-microwave-oven-detector.md) | Intermediate | Current | CB / PF |

## Chapter 10 Logic

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 10-1 | [Basic Gates — AND / OR / NOT with Switches and LEDs](10-logic/01-basic-gates.md) | Essential | | BB |
| 10-2 | [RS Latch (NAND)](10-logic/02-rs-latch.md) | Essential | | BB |
| 10-3 | [Half Adder and Full Adder (XOR + AND)](10-logic/03-adders.md) | Essential | | BB |
| 10-4 | [Binary Counter (4 bits, 4040)](10-logic/04-binary-counter.md) | Essential | | BB |
| 10-5 | [D Flip-Flop (4013) and T Flip-Flop](10-logic/05-d-flip-flop.md) | Introductory | | BB |
| 10-6 | [Shift Register (74HC595)](10-logic/06-shift-register.md) | Introductory | Current | BB |
| 10-7 | [Seven-Segment Display and Decoder (4511)](10-logic/07-seven-segment.md) | Introductory | | PF |
| 10-8 | [4-Bit Adder (74HC283)](10-logic/08-four-bit-adder.md) | Introductory | | |
| 10-9 | [Debouncing — RC + Schmitt Trigger](10-logic/09-debounce.md) | Intermediate | | |
| 10-10 | [Johnson Counter (4017) — LED Chaser](10-logic/10-johnson-counter.md) | Intermediate | | |
| 10-11 | 4-bit ALU-like circuit — addition and subtraction with two's complement (moved to 1-2 of 05-etc) | Intermediate | | |
| 10-12 | CPU-like circuit — registers, adder and clock (moved to 1-4 of 05-etc) | Intermediate | | |
| 10-13 | Memory — 4 bits of flip-flops (moved to 1-3 of 05-etc) | Intermediate | | |
| 10-14 | Program counter (covered by 1-1 of 05-etc) | Intermediate | | |
| 10-15 | [Gates Made from Transistors (RTL / DTL)](10-logic/15-rtl-dtl.md) | Intermediate | Classic | |
| 10-16 | [Open Drain, Wired AND and Pull-ups](10-logic/16-open-drain.md) | Intermediate | | |
| 10-17 | [Level Shifting (3.3 V ↔ 5 V)](10-logic/17-level-shift.md) | Intermediate | Current | |
| 10-18 | [Electrical Side of the I2C Bus — Pull-ups and Capacitance](10-logic/18-i2c-pullup.md) | Intermediate | Current | |
| 10-19 | [Electronic Dice (4017 + 555)](10-logic/19-dice.md) | Intermediate | Classic | |
| 10-20 | Something like a 4-bit CPU — counter, memory and instructions (moved to 1-1 of 05-etc) | Intermediate | | BB |

## Chapter 11 Microcontrollers and modern standards

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 11-1 | [Blinking an LED on the Pico 2](11-microcontrollers/01-pico-blink.md) | Essential | Current | BB |
| 11-2 | [Button Input and a Pull-Up](11-microcontrollers/02-button-pullup.md) | Essential | Current | BB |
| 11-3 | [Reading a CdS Cell with the ADC](11-microcontrollers/03-adc-cds.md) | Introductory | Current | BB |
| 11-4 | [LED Dimming and a Servo with PWM](11-microcontrollers/04-pwm-led-servo.md) | Introductory | Current | BB |
| 11-5 | [I2C Sensor (Temperature)](11-microcontrollers/05-i2c-temperature.md) | Introductory | Current | BB |
| 11-6 | [SPI (Shift Register and Display)](11-microcontrollers/06-spi-shift-register.md) | Intermediate | Current | |
| 11-7 | [UART — Communication Between Two Pico 2 Boards](11-microcontrollers/07-uart-two-picos.md) | Intermediate | Current | |
| 11-8 | [Interrupts and a Rotary Encoder](11-microcontrollers/08-rotary-encoder-irq.md) | Intermediate | Current | |
| 11-9 | [Motor Driver (DRV8833)](11-microcontrollers/09-drv8833-motor.md) | Intermediate | Current | |
| 11-10 | [Threshold Notification with the Pico 2 W](11-microcontrollers/10-pico2w-threshold-notify.md) | Intermediate | Current | |
| 11-11 | [USB Power and Power Supply Design (VSYS / VBUS)](11-microcontrollers/11-usb-vsys-power.md) | Intermediate | Current | |
| 11-12 | [Decoupling and Ground](11-microcontrollers/12-decoupling-ground.md) | Intermediate | Current | |
| 11-13 | [Setting the Servo Angle by the PWM Pulse Width](11-microcontrollers/13-pwm-servo.md) | Introductory | Current | BB |

## Chapter 12 Practical circuits — finished projects

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 12-1 | [Goodnight Timer — 555 Monostable + MOSFET](12-projects/01-goodnight-timer.md) | Essential | | BB / PF |
| 12-2 | [Motion-Sensing Light — PIR + CdS + MOSFET](12-projects/02-motion-light.md) | Introductory | Current | PF |
| 12-3 | [Water Leak and Water Level Alarm](12-projects/03-water-alarm.md) | Introductory | | PF |
| 12-4 | [Electronic Firefly — Fade In and Out](12-projects/04-electronic-firefly.md) | Intermediate | | PF |
| 12-5 | [Door Chime / Melody IC](12-projects/05-door-chime-melody.md) | Intermediate | Classic | PF |
| 12-6 | [Intercom (LM386)](12-projects/06-intercom-lm386.md) | Intermediate | | PF |
| 12-7 | [Battery Checker](12-projects/07-battery-checker.md) | Intermediate | | PF |
| 12-8 | [Plant Watering Alarm](12-projects/08-plant-watering-alarm.md) | Intermediate | Classic | PF |
| 12-9 | [LED illumination (4017)](12-projects/09-led-illumination-4017.md) | Intermediate | | PF |
| 12-10 | [Solar Garden Light](12-projects/10-solar-garden-light.md) | Intermediate | Current | PF |

## Chapter 13 Bench power supply — using constant voltage and constant current

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 13-1 | [Using constant voltage (CV) — set the voltage and add a current limit](13-bench-supply/01-cv-mode.md) | Introductory | | BB |
| 13-2 | [Using constant current (CC) — light an LED without a resistor](13-bench-supply/02-cc-mode.md) | Introductory | | BB |
| 13-3 | [Watching the CV-to-CC crossover with a load](13-bench-supply/03-cv-cc-crossover.md) | Introductory | | BB |
| 13-4 | [Making a ± supply — two channels in series and where to put GND](13-bench-supply/04-dual-supply-series.md) | Intermediate | | |
| 13-5 | [Adding current and voltage in parallel and in series](13-bench-supply/05-parallel-series.md) | Intermediate | | |
| 13-6 | [Output resistance and load regulation](13-bench-supply/06-output-resistance.md) | Intermediate | | |
| 13-7 | [Protecting a circuit with the current limit — short, reverse polarity and inrush current](13-bench-supply/07-inrush-short-reverse.md) | Intermediate | | |
| 13-8 | [Charging with constant current — NiMH, and why not Li-ion](13-bench-supply/08-nimh-cc-charge.md) | Intermediate | | |

## Chapter 14 I/Q and direct conversion — receiving with two signals 90° apart

| # | Exercise | Tier | Era | Board |
| --- | --- | --- | --- | --- |
| 14-1 | [Making 90° with RC-CR — I and Q from One Sine Wave](14-iq/01-rc-cr-quadrature.md) | Introductory | | BB |
| 14-2 | [I/Q Mixer — Telling Whether RF Is Above or Below the LO](14-iq/02-iq-mixer.md) | Intermediate | | BB |
| 14-3 | [Image Rejection — the Phasing Method (Hartley)](14-iq/03-image-reject-hartley.md) | Intermediate | Classic | BB |
| 14-4 | [Making SSB — the Transmit Side of the Phasing Method](14-iq/04-ssb-phasing.md) | Intermediate | Classic | BB |
| 14-5 | [Tayloe Detector — Turning I/Q into Audio with a 74HC4052 (Direct Conversion)](14-iq/05-tayloe-detector.md) | Intermediate | Current | BB |
| 14-6 | [Reading I/Q with a Microcontroller — Computing Phase and Magnitude with the Pico 2 ADC](14-iq/06-iq-pico2-adc.md) | Advanced | Current | BB |
| 14-7 | [I/Q MW Radio — Listening to NHK with a Bar Antenna, a 74HC4052 and a Pico 2](14-iq/07-iq-mw-radio.md) | Advanced | Current | BB |
| 14-8 | [Program for the I/Q MW Radio — Demodulating AM with a PIO LO and a DMA ADC](14-iq/08-iq-mw-radio-program.md) | Advanced | Current | BB |
| 14-9 | [Depth of Image Rejection — Reading the Suppression on Spectrum and Trimming with VR1](14-iq/09-image-reject-depth.md) | Intermediate | Classic | BB |
| 14-10 | [Selectivity of the I/Q MW Radio — Seeing the Adjacent Station with the Front Tuning and the I Spectrum](14-iq/10-iq-mw-radio-selectivity.md) | Advanced | Current | BB |

<!-- toc:end -->
