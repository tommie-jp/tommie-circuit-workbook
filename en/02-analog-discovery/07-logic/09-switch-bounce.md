---
book: analog-discovery
chapter: 7
id: 7-9
title: Catching contact bounce
tier: 100
source: 自作 (計器の操作は Digilent の Using the Logic Analyzer)
board: BB
ja: ebdb743eb24de1b3405a7d5099b2878ee9ec1d31
---

# 7-9 Catching contact bounce

The contacts of a mechanical switch physically bounce at the moment it is pressed or released. This is called
**contact bounce**. An ideal switch gives one clean H⇄L edge, but a real one goes back and forth between H and L
many times within a few ms. Capture it with Logic at a sample rate much faster than the switch, and see it for yourself.

What we look at is 0 or 1 and the order, so the figure is a logic analyzer screen rather than an oscilloscope screen.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/09-switch-bounce.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Watching the bounce of a tactile switch with Logic
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, DIO0, V+]
  R1: resistor 3,4 5,4 10k
  SW1: button 5,4 7,4
  G1: ground 7,4
wires:
  - AD.V+ -| 3,4
  - AD.DIO0 -| 5,4
  - AD.GND -| 7,4
```

</details>

- R1 (10 kΩ) is a **pull-up**. While the switch is open, R1 holds DIO0 at
  H (3.3 V)
- Pressing SW1 pulls the DIO0 node (`5,4`) down to GND (`7,4`), and it goes L. **At that moment the contacts
  bounce many times, and the line goes back and forth between L and H many times in a short time** (contact bounce)
- The current is small, 3.3 V / 10 kΩ = 0.33 mA (only while pressed), and puts no strain on the switch
  or on the AD

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/09-switch-bounce.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  SW1: button @ e5
  R1: resistor h5 h9 10k
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [DIO0, GND, V+]
wires:
  - -t5 -- a5 black
  - -t20 -- -b20 black
  - AD.GND -- -b6 black
  - AD.V+ -- +b21 red
  - j9 -- +b9 red
  - AD.DIO0 -- i5 yellow
```

</details>

- `button @ e5` is a tactile switch across the gap and takes the four holes e5, e7, f5 and f7.
  **e5 and e7 (upper block side) are connected inside and act as one pin, and so do f5 and f7
  (lower block side)** (a connection you cannot see on the real part)
- The upper block side (e5) goes to the top GND rail with `-t5 -- a5`. The lower block side
  (f5) is the node DIO0 is pulled up at. **Putting a pin of R1 on f5 would make two parts fight over
  the same hole, so take another hole of the same net (h5)**. Row g is left free because it is under the SW1 label
- R1 (h5 to h9) is the pull-up. Its column 9 end goes to the V+ rail with `j9 -- +b9`.
  The switch node (same column as f5, same lower-block net) is brought out to DIO0 from `i5`
- The top and bottom rails are bridged at column 20 (GND). V+ needs only the bottom rail
- The AD pins are ordered DIO0, GND, V+ from the left by where they go (an order in which no wires cross; it differs from the real order)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, turn Master Enable on |
| Logic | Enable DIO0. Rate **1 MS/s** (a 1 µs resolution shows each bounce, and the AD3 buffer of 32,768 samples per channel records 32 ms). Trigger on the falling edge of DIO0, placed so that the time before and after the press is recorded |

The instruments are Supplies (3.3 V) and Logic of the Analog Discovery 3. The DIO pins of the AD3 use 3.3 V signals and are 5 V tolerant.
At 10 MS/s, 32,768 samples cover only 3.3 ms, not the whole bounce that lasts 5–10 ms, so 1 MS/s is used.

Recording the moment of the press with Logic gives a shape like Fig. 3. The falling edge at t = 0 is the first contact; the line then goes between H and L three times and settles at L at 2.4 ms.
These times are **placeholder values** to show a typical shape, and change with how you press and with the switch.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/logic/09-switch-bounce.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 At the press, DIO0 bounces between H and L
device: ad3
time: 500us/div
start: -500us
sample: 1MHz
signals:
  DIO0: dio0 edges -500us=1 0s=0 150us=1 300us=0 900us=1 1ms=0 2.3ms=1 2.4ms=0
cursors: [225us, 2.35ms]
trigger: DIO0 falling at 0s
```

</details>

The cursors are at the middle of the first H bounce (225 µs) and the middle of the last H bounce (2.35 ms). Both read DIO0 = 1.
ΔX (Δ is delta) = 2.125 ms is a rough guide to how long the bounce lasted in this example (from the first H to the last H).

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| DIO0 while idle | H (3.3 V) | the pull-up works |
| The press (with an ideal switch) | one H→L edge | an ideal contact would settle at once |
| The press (measured) | H and L repeat many times within a few ms | the contacts physically bounce: the reason a software fix (debouncing) is needed |
| How long the bounce lasts | rough guide 5–10 ms or less (datasheet value of common tactile switches such as the OMRON B3F) | a measured value that changes with the switch and how it is pressed, not a calculated value |
| The release | bounce appears as with the press | the contacts bounce on press and on release for the same reason |

**How to suppress this bounce in software or hardware is covered in 7-17 (evaluating debounce circuits).**
Here the aim is first to see with your own eyes, as a waveform, that the contacts really do bounce many times.

## Verification with LTspice (not applicable)

Contact bounce is the physics of the contacts and does not appear in SPICE with ideal elements. The arithmetic: pull-up current 3.3 V / 10 kΩ = 0.33 mA, 1 MS/s × 32768 samples = 32.8 ms, and 3.3 ms at 10 MS/s. The 2.125 ms difference between the cursors of Fig. 3 (225 µs and 2.35 ms) also agrees.

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer).
The rough guide to the bounce time of tactile switches is from the datasheet values of a common tactile switch (the OMRON B3F series).
