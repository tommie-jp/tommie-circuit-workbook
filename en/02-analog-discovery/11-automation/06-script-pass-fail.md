---
book: analog-discovery
chapter: 11
id: 11-6
title: Pass/fail judgment with Script (a mock inspection)
tier: 200
source: 自作 (計器の操作は Digilent の Using the Script Editor)
board: BB
ja: 465213fcfd07e8ec352e085342d6a908b4469df5
---

# 11-6 Pass/fail judgment with Script (a mock inspection)

A factory inspection measures an assembled board by a fixed procedure: it passes if the values fall within the **allowed range (window)** and fails if they fall outside.
Write a Script that inspects the RC low-pass of 11-1: it measures the gain at two frequencies and prints **PASS / FAIL**.
What matters is how the window is set. Calculate the worst case, combining the ends of the part tolerances, and add a margin for measurement error outside it.
A window that is too narrow rejects good boards. One that is too wide misses mixed-up parts.

This exercise **reuses the board of 11-1 as it is and adds only a Script**, so the schematic, wiring diagram and oscilloscope figures are not repeated: see Fig. 1 to Fig. 3 of 11-1
(R1 1 kΩ (kilohm) ±5 %, C1 100 nF ±10 %, W1 and 1+ on the input, 2+ on the output).

## Instrument settings

Start Wavegen with Sine at an amplitude of 1 V, set Scope CH1 and CH2 to the Amplitude measurement (as in 11-1), and then run the following in the Script Editor.

```javascript
// 11-6: pass/fail for the RC low-pass. The window is the tolerance worst case + a 0.1 dB margin
var tests = [
    {f: 1000,  lo: -1.95, hi: -1.00},
    {f: 10000, lo: -17.40, hi: -14.65}
];

Wavegen1.Channel1.Mode.text = "Simple";
Wavegen1.Channel1.Simple.Type.text = "Sine";
Wavegen1.Channel1.Simple.Offset.value = 0;
Wavegen1.Channel1.Simple.Amplitude.value = 1;
Wavegen1.run();
Scope1.run();

var allPass = true;
for (var i = 0; i < tests.length; i++) {
    var t = tests[i];
    Wavegen1.Channel1.Simple.Frequency.value = t.f;
    wait(0.3);
    var vin = Scope1.channel[0].measure("Amplitude");
    var vout = Scope1.channel[1].measure("Amplitude");
    var gainDb = 20 * Math.log(vout / vin) / Math.LN10;
    var pass = (gainDb >= t.lo) && (gainDb <= t.hi);
    if (!pass) allPass = false;
    print(t.f + " Hz  " + gainDb.toFixed(2) + " dB  window " + t.lo + " to " + t.hi + "  " + (pass ? "PASS" : "FAIL"));
}
Wavegen1.stop();
print(allPass ? "== passed (PASS) ==" : "== failed (FAIL) ==");
```

- The instrument operations (`Wavegen1.Channel1.Simple.*`, `Scope1.channel[].measure("Amplitude")`, `wait()`, `print()`) are only the ones used in 11-1
- Each window is written on one line of `tests`, with the frequency and the lower and upper limits together. Changing a window does not touch the procedure lines
- If even one test falls outside, the whole board fails (`allPass`). It also prints, one line each, at which frequency it fell outside

The Script in this section **has not been run on an AD3** (not verified on hardware). The window values were set from the LTspice values below.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/graph/06-script-pass-fail.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 1 Window, tolerance ends + 0.1 dB, 10 nF C fails
x: Frequency Hz log 100..100k
y: Gain dB -40..0
lines:
  Nominal dB: -10*log10(1+(x/1.5915k)^2)
  R −5 % C −10 % dB: -10*log10(1+(x/1.8615k)^2)
  R +5 % C +10 % dB: -10*log10(1+(x/1.378k)^2)
  C 10nF mix-up dB: -10*log10(1+(x/15.915k)^2)
notes:
  - mark 1k
  - mark 10k
```

</details>

## Parts

The same as 11-1 (R1 1 kΩ ±5 %, C1 100 nF ±10 %). To try the inspection Script, prepare one each of the mixed-up parts (a 10 nF capacitor and a 10 kΩ resistor).

## Values to check

Calculated (the LTspice values below). The window is the gain of the two tolerance-end combinations (R and C both small / both large) plus a 0.1 dB margin.

| Combination | 1 kHz | 10 kHz | Judgment |
| --- | --- | --- | --- |
| nominal (1 kΩ, 100 nF, f<sub>c</sub> 1.59 kHz) | −1.45 dB | −16.07 dB | PASS |
| R −5 %, C −10 % (f<sub>c</sub> 1.86 kHz) | −1.10 dB | −14.75 dB | PASS (upper end of the window) |
| R +5 %, C +10 % (f<sub>c</sub> 1.38 kHz) | −1.84 dB | −17.30 dB | PASS (lower end of the window) |
| C mixed up with 10 nF | −0.02 dB | −1.45 dB | FAIL (both) |
| R mixed up with 10 kΩ (brown-black-orange for brown-black-red) | −16.07 dB | −35.96 dB | FAIL (both) |
| window | −1.95 to −1.00 dB | −17.40 to −14.65 dB | — |

- The 5 rows of the table confirm that **the tolerance-end combinations pass as good boards and the mix-ups are rejected**. Real parts at the tolerance ends are not available, so this is checked with the LTspice values
- The 0.1 dB margin of the window is a rough guide to the amplitude difference between the two AD3 channels and the noise (rough guide. Set it again from the spread of 10 readings of the same point on your own AD3)
- 1 kHz is below f<sub>c</sub>, so the gain moves little when the parts change (±0.4 dB). At 10 kHz, above f<sub>c</sub>, it moves more (±1.3 dB) and mix-ups are easier to tell
- A real inspection also writes the result to a file, with the unit number and the date and time (the same idea as the CSV of 11-3)

## Verification with LTspice

`sim/06-pass-fail.cir` runs an AC analysis of the RC low-pass in 5 combinations and reads the gain at 1 kHz and 10 kHz.

<details><summary>Results table</summary>

| Combination | Text (1 kHz, 10 kHz) | LTspice | Result |
| --- | --- | --- | --- |
| nominal | −1.45, −16.07 dB | −1.445, −16.072 dB | Match |
| R −5 %, C −10 % | −1.10, −14.75 dB | −1.101, −14.751 dB | Match |
| R +5 %, C +10 % | −1.84, −17.30 dB | −1.837, −17.297 dB | Match |
| C 10 nF | −0.02, −1.45 dB | −0.017, −1.445 dB | Match |
| R 10 kΩ | −16.07, −35.96 dB | −16.072, −35.965 dB | Match |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Script Editor](https://digilent.com/reference/test-and-measurement/guides/waveforms-script-editor).
