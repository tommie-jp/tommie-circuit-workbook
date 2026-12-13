---
book: analog-discovery
chapter: 7
id: 7-14
title: 1-Wire (DS18B20)
tier: 200
source: 自作 (計器の操作は WaveForms のヘルプの Patterns と Logic の 1-Wire)
board: BB
ja: b90273826ad5e0c13407eff8a88475b5d9eba4ac
---

# 7-14 1-Wire (DS18B20)

**1-Wire** talks over one data line (DQ) and GND. The DS18B20 temperature sensor is the best-known example. As in I2C, the line is only ever pulled low,
and the H comes from a 4.7 kΩ (ohm) pull-up. There is no clock line, so the meaning is set by **how long the line is held L** (values from the Maxim datasheet).

| Action | What the master (AD3) does | What the DS18B20 does |
| --- | --- | --- |
| Reset | L for 480 µs (microseconds) or more | Waits 15–60 µs after release, then returns an L of 60–240 µs (presence pulse) |
| Write 1 | L for only 1–15 µs, then release (slot of 60 µs or more) | Reads the line between 15 and 60 µs |
| Write 0 | L for 60–120 µs | Same as above |
| Read | L for 1 µs or more, release, and read the line within 15 µs | Keeps the line L when it returns a 0 |

The Protocol tool of the AD3 has no 1-Wire master, but **a Pattern Custom output played with Output OD (open drain) can send the master's sequence as a fixed pattern**.
With only one DS18B20 on the line, Read ROM (0x33) is followed by nothing but 64 read slots, so there is no point where the master has to wait for an answer and branch.
The returned line is read with the **1-Wire decoder of Logic**, and the voltage of the presence pulse is viewed on Scope.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/14-onewire-ds18b20.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 DS18B20 DQ pulled up by 4.7 kΩ, driven by DIO0 (OD)
parts:
  AD:
    type: device
    at: 2,4
    label: Analog Discovery 3
    pins: [V+, DIO0, 1+, GND, 1-]
    turn: mirror
  U1:
    type: device
    at: 10,4
    label: DS18B20
    pins: [VDD, DQ, GND]
  R1: resistor 7,2 7,3 4.7k
  G1: ground 6,6
wires:
  - AD.V+ -| 6,2
  - 6,2 -- 7,2
  - 7,2 -- 8.5,2
  - U1.VDD -| 8.5,2
  - AD.DIO0 -- 6.5,3.75
  - 6.5,3.75 -- 6.5,4
  - AD.1+ -- 6.5,4
  - 6.5,4 -- 7,4
  - 7,3 -- 7,4
  - 7,4 -- U1.DQ
  - AD.GND -| 6,6
  - AD.1- -| 6,6
  - 6,6 -- 8.5,6
  - U1.GND -| 8.5,6
style:
  grid: on
```

</details>

- The DS18B20 is used with VDD connected to 3.3 V (external power). R1 (4.7 kΩ) pulls DQ up to 3.3 V. The supply range in the datasheet is 3.0–5.5 V
- DIO0 connects straight to DQ. With the Pattern Output set to OD, DIO0 outputs only L or Z (released) and never forces an H.
  Left at PP (push-pull), DIO0's H would fight the DS18B20 when it returns an L
- Scope 1+ watches the same DQ. Logic reads DIO0 itself (the line that Pattern drives can be read on the same DIO)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/14-onewire-ds18b20.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (DS18B20 flat face toward you)
board: half
parts:
  U1: ic3 f10 f11 f12 DS18B20
  R1: resistor h11 h15 4.7k
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [GND, 1-, 1+, DIO0, V+]
wires:
  - AD.GND -- -b5 black
  - AD.1- -- -b6 black
  - j10 -- -b10 black
  - AD.DIO0 -- i11 yellow
  - AD.1+ -- j11 blue
  - j12 -- +b12 red
  - j15 -- +b15 red
  - AD.V+ -- +b20 red
```

</details>

- Insert the DS18B20 (U1) in f10–f12 with the flat face toward you. From the left: pin 1 GND, pin 2 DQ, pin 3 VDD (the TO-92 drawing in the datasheet).
  Inserted the other way round, the supply is reversed and the part gets hot. Check the printed face before inserting it
- R1 goes from column 11 of DQ (h11) to column 15. Red wires take column 15 and column 12 (VDD) to the lower + rail, and column 10 (GND) goes to the − rail
- The AD3 sits at the bottom. DIO0 (yellow) and 1+ (blue) go to column 11 of DQ (i11, j11), V+ to the + rail, and GND and 1− to the − rail
- The DS18B20 is not in the parts table, so it is drawn as a 3-pin TO-92 IC shape (`ic3`) with the part number written on it

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, turn on Master Enable |
| Pattern | DIO0 = Custom, **Output OD**, Idle Z, Frequency 200 kHz (one sample = 5 µs). Import the CSV below and run it once (Repeat 1) |
| Logic | DIO0. Rate 1 MS/s, Samples 8k (8 ms). Trigger on the falling edge of DIO0. Add → **1-Wire** (Data = DIO0, Protocol = ROM) |
| Scope CH1 (1+) | DQ. 1 V/div, 100 µs/div, trigger on the falling edge of CH1 at 1.65 V, Single |

The sequences are made with Python (below). `rom` is Read ROM, `convert` starts a temperature conversion, and `scratch` reads the result.
Read ROM is 1,148 samples. According to the help, the Pattern Custom buffer of the Analog Discovery is 1k or 16k bits depending on the configuration,
so **choose a configuration in Device Manager that gives Pattern the large buffer** (1-10).

```python
# Turn a 1-Wire sequence into a CSV for Pattern Custom. One row = 5 us (Frequency 200 kHz)
# 0 = pull L, 1 = release (with Output OD, 1 becomes Z and 4.7 kΩ brings the line back to H)
import sys

STEP_US = 5

def low_release(low_us, release_us):
    return [0] * (low_us // STEP_US) + [1] * (release_us // STEP_US)

def reset():
    return low_release(480, 480)            # 480 us of L, then 480 us waiting for the presence pulse

def write_byte(value):
    out = []
    for i in range(8):                      # send the least significant bit first
        out += low_release(5, 60) if (value >> i) & 1 else low_release(60, 5)
    return out

def read_slots(n):
    return low_release(5, 60) * n           # L for only 5 us, then release. For a 0 the DS18B20 keeps it L

SEQUENCES = {
    'rom':     reset() + write_byte(0x33) + read_slots(64),                    # Read ROM
    'convert': reset() + write_byte(0xCC) + write_byte(0x44),                  # Skip ROM, Convert T
    'scratch': reset() + write_byte(0xCC) + write_byte(0xBE) + read_slots(72), # Skip ROM, Read Scratchpad
}

name = sys.argv[1] if len(sys.argv) > 1 else 'rom'
samples = SEQUENCES[name] + [1] * 20         # released for 100 us at the end
with open(f'onewire_{name}.csv', 'w') as f:
    f.write('DIO0\n')
    f.writelines(f'{s}\n' for s in samples)
print(name, len(samples), 'samples,', len(samples) * STEP_US, 'us')
```

`python onewire_csv.py rom` writes `onewire_rom.csv` (1,148 samples, 5.74 ms). All three were made on a PC, and the start of `rom` was confirmed to be 96 samples of reset,
96 samples of release and the 8 slots of 0x33, in that order. **It has not been played on a real AD3**.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/14-onewire-ds18b20.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 After reset (480 µs L) the presence pulse
time: 100us/div
trigger: ch1 falling 1.65V at -4div
ch1: {wave: = 3.3V * (1 - step(t) * step(480us - t) - step(t - 510us) * step(630us - t)), range: 1V/div, position: -2div}
cursors: [495us, 570us]
measure: [vmax, vmin]
notes:
  - band 0 480us
  - band 510us 630us
```

</details>

Fig. 3 is an ideal screen made by calculation, not a measurement. The time the DS18B20 waits and the length of the presence pulse vary from part to part (datasheet ranges 15–60 µs and 60–240 µs);
the figure uses 30 µs and 120 µs. X1 (495 µs) is where the line has been released and is back at H; X2 (570 µs) is where the DS18B20 is pulling it. **The line goes L although the master is doing nothing**: that is the sign of presence.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/logic/14-onewire-ds18b20.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Eight read slots read 0x28 (family), LSB first
device: ad3
time: 60us/div
start: -20us
sample: 1MHz
signals:
  DQ: dio0 edges -20us=1 0s=0 30us=1 65us=0 95us=1 130us=0 160us=1 195us=0 200us=1 260us=0 290us=1 325us=0 330us=1 390us=0 420us=1 455us=0 485us=1
cursors: [15us, 210us]
trigger: DQ falling at 0s
```

</details>

Fig. 4 is the ideal screen of the first 8 slots after Read ROM (not a measurement). In every slot the master pulls L for only 5 µs. A slot that returns 1 goes back to H at once;
in a slot that returns 0 the DS18B20 keeps the line L for about 30 µs (the figure uses 30 µs). The values at 15 µs from the start of each slot, least significant first, are 0, 0, 0, 1, 0, 1, 0, 0 = **0x28**.
X1 is the 15 µs point of the first slot (0), X2 that of the fourth (1).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | 1-Wire temperature sensor | DS18B20 (TO-92, used at 3.3 V) |
| R1 | Resistor (1/4 W), pull-up | 4.7 kΩ |
| — | Power supply, signal source, instruments | Analog Discovery 3 (Supplies 3.3 V, Pattern, Logic, Scope) |

While the line is L, R1 carries 3.3 V ÷ 4.7 kΩ = 0.70 mA. That is well within the 4 mA the DS18B20 can sink (at 0.4 V, datasheet). The current during a conversion is 1.5 mA or less (same source).

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Presence pulse (Scope) | an L of 60–240 µs starting 15–60 µs after release, about 0.1 V while L | the DS18B20 is on the line and working |
| 1-Wire decoder of Logic (`rom`) | Reset → Presence → Read ROM [0x33] → Family: 0x28 → SN (48 bits) → CRC | the 64-bit ROM. Family code 0x28 identifies a DS18B20 |
| Length of L in the read slots | 5 µs for a 1, 15–60 µs for a 0 | the time the DS18B20 adds to the master's 5 µs is a 0 |
| Play `convert`, wait 1 s or more, then play `scratch` | the first 2 bytes are the temperature (low, high). 25.0625 °C gives 0x91 0x01 | 12 bits, 0.0625 °C steps (table in the datasheet) |
| `scratch` without `convert` | 0x50 0x05 (= 85 °C) | the value right after power-on. A sign that no conversion has started |
| `rom` with R1 removed | no presence pulse; the line stays L or floats | only the pull-up makes the H |

A conversion takes up to 750 ms at 12 bits (datasheet). Inside one Pattern sequence there would not be enough samples, so it is split into two runs, `convert` and `scratch`.
VDD is connected to the supply, so the line can be left H between the two runs.

## Verification with LTspice

`sim/14-onewire-ds18b20.cir` reads the time for DQ to return through 4.7 kΩ to the DS18B20's V<sub>IH</sub> of 2.2 V after a read slot (5 µs of L) is released.
The line capacitance is 50 pF (assumed), and 500 pF with a long wire added. DIO0 is an ideal switch (on-resistance 50 Ω, assumed). Not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Time to return to 2.2 V (50 pF) | 0.26 µs (calculated 1.1 · R · C) | 0.256 µs | agrees. Far earlier than the 15 µs read point |
| Time to return to 2.2 V (500 pF) | 2.6 µs | 2.56 µs | agrees. Still within 15 µs |
| Voltage while L (DIO0 pulling) | below 0.1 V | 35 mV | agrees |
| Pull-up current | 0.70 mA | 0.70 mA | agrees |

</details>

The sequences were checked by arithmetic and with the Python above. The 1,148 samples of Read ROM = 192 (reset) + 8 × 13 (0x33) + 64 × 13 (reads) + 20. Family code 0x28, least significant bit first, is 0, 0, 0, 1, 0, 1, 0, 0, which agrees with Fig. 4.

## Sources

Original work. Instrument names and operation from the WaveForms help (Patterns Custom and Output, Logic 1-Wire). 1-Wire timing and DS18B20 values from the
[Maxim DS18B20 datasheet](https://cdn-shop.adafruit.com/datasheets/DS18B20.pdf).

See also: [1-Wire (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/1-Wire)
