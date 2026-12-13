---
book: analog-discovery
chapter: 1
id: 1-16
title: Running WaveForms on a Raspberry Pi (Linux version)
tier: 200
source: 自作 (入れ方は Digilent の Analog Discovery 3 Getting Started Guide)
board: —
ja: 931d459f322397c30ff41dea4433ef84979efa20
---

# 1-16 Running WaveForms on a Raspberry Pi (Linux version)

Besides Windows and macOS, WaveForms has a Linux version, and it runs on a Raspberry Pi too. Without tying up the desk PC,
the Raspberry Pi can be kept as a dedicated measuring instrument for the Analog Discovery 3 (AD3) (left running a long logger (1-13), or
the automation of Chapter 11 that uses the SDK, for example).

In this exercise, install WaveForms on a Raspberry Pi and put out and view the first trace with the loopback of 0-3.
The procedure is the same as the general Linux one (install the `.deb` of Adept Runtime, then that of WaveForms).
What differs on a Raspberry Pi is two things: **the CPU type of the packages** and **the USB power**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/16-raspberry-pi-linux.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback wiring (as in 0-3)
parts:
  W1: sine 1,2 1,4 1
  M1: voltmeter 3,2 3,4 l=$\mathrm{CH1}$
  G1: ground 1,4
wires:
  - 1,2 -- 3,2
  - 1,4 -- 3,4
```

</details>

No wiring diagram is given. This is the same loopback as 0-3: the supplied wires of W1 and 1+ are simply plugged into each other (no board is used).
The GPIO of the Raspberry Pi is not used (the AD3 is connected by USB only).

## Installing

1. **Check the CPU type of the OS**. Type `dpkg --print-architecture` in a terminal. A 64-bit Raspberry Pi OS gives `arm64`,
   a 32-bit one `armhf`. Choose the packages that follow with the same name as the output (mixed ones do not install)
2. From the Digilent download page, get the `.deb` of **Adept Runtime** and of **WaveForms** for the same CPU type.
   The Getting Started Guide says to match the version of Adept Runtime to WaveForms
3. Install **Adept Runtime first** and WaveForms after it. The last line installs any missing pieces

```bash
# bash on the Raspberry Pi
dpkg --print-architecture                  # arm64 or armhf
sudo dpkg -i <Adept Runtime .deb>
sudo dpkg -i <WaveForms .deb>
sudo apt-get install -f                    # install missing dependencies
```

Installing WaveForms installs the instrument screens (the main WaveForms program), the SDK library (what Chapter 11 calls from Python)
and the SDK examples together (the Linux section of the Getting Started Guide).

## USB power

The AD3 draws up to 700 mA (about 3.5 W) from USB even with no instrument running. Without an auxiliary supply, the Specifications require
the USB port it connects to to deliver **USB 3.2 power** (900 mA per port in the standard).

| Connection | What happens |
| --- | --- |
| Straight into a USB 3.0 port (blue) of the Raspberry Pi | Works if the port can deliver 900 mA (a rough guide; it depends on the capacity of the Raspberry Pi's own supply and the current of other devices plugged in) |
| A USB 2.0 port (black) or an unpowered USB hub | May not be enough. WaveForms loses the device, Supplies cannot be used, and so on (a rough guide) |
| A 5 V auxiliary supply into the DC jack of the AD3 (0-7) | Does not depend on USB power. Recommended for leaving it running on a Raspberry Pi |

For exercises where Supplies delivers power to an external circuit (0-7, 1-11 and others) on a Raspberry Pi, use the auxiliary supply.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Device Manager | Opening WaveForms shows the AD3. If it does not, suspect the USB power and Adept Runtime |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V |
| Scope (CH1) | DC, 200 µs/div (microseconds), trigger on the rising edge of CH1 at 0 V. Vpp and Frequency in Measurements |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/scope/16-raspberry-pi-linux.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 Same screen on a Raspberry Pi — 2.00 Vpp, 1.000 kHz
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

## Values to check

| What to check | Expected value | What it shows |
| --- | --- | --- |
| `dpkg --print-architecture` | `arm64` (a 64-bit OS) | The type of package to choose |
| Device Manager | One line shows Analog Discovery 3 | Adept Runtime found the device |
| Scope (CH1) | 2.00 Vpp, 1.000 kHz (Fig. 2) | It measures the same as WaveForms on a PC |
| Open the project saved in 0-4 | The same screen comes back (if the version is the same) | Settings files can be used across operating systems (a rough guide; a different version may not read them) |

The measuring speed itself (sampling, buffer length) is decided inside the AD3, so it is the same on a Raspberry Pi. What differs is
how fast the screen is redrawn and how fast the Record mode (2-11) can stream to disk (the Specifications say "depends on the host performance").

## Verification with LTspice (not applicable)

This exercise installs software, and the circuit is the loopback of 0-3. Checked by arithmetic. The idle power of the AD3 is 5 V × 700 mA = 3.5 W;
the 900 mA of a USB 3.2 port is 4.5 W, leaving only about 1 W of difference. A sine wave of amplitude 1 V is 2.00 Vpp, and one 1 ms period of 1 kHz is
5 divisions at 200 µs/div. This agrees with the values in the text.

## Sources

Original work. How to install on Linux (Adept Runtime first, `dpkg -i` and `apt-get install -f`, matching versions, what gets installed) is from Digilent's
[Analog Discovery 3 Getting Started Guide](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Getting-Started-Guide_1123.pdf)
(the Installing WaveForms: Linux section, which also says there is a detailed guide for the Raspberry Pi). The USB power (up to 700 mA idle, USB 3.2 power required) and
the Record mode speed are from the
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the Power Supplies section) and
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Connectivity and Horizontal System sections).
