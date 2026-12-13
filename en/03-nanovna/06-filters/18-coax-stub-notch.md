---
book: nanovna
chapter: 6
id: 6-18
title: Coaxial Stub Notch (144 / 430 MHz)
tier: 200
source: 自作
board: —
device: H4
ja: 45bd11de0123ef344df5eda6379c85012833d771
---

# 6-18 Coaxial Stub Notch (144 / 430 MHz)

In 5-7 we saw a coaxial cable with an open end (a stub) drop the signal at the frequency where its length is λ (lambda)/4 and at odd multiples of it.
Here we use it on two amateur radio bands, **the 144 MHz band (144–146 MHz) and the 430 MHz band (430–440 MHz)**.
When two rigs are used close together, the transmission of one jumps into the receiver of the other. We want a stub that drops only the other band.
But three times 145 MHz is **435 MHz**, right in the middle of the 430 MHz band. Check with the NanoVNA what this coincidence does,
and avoid it with **a short stub with a capacitor at its end**.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## Equations checked in this experiment

The input Z of an open-ended stub is −jZ0 cot βl (β (beta) is the phase constant). It becomes 0 at βl = 90°, 270°, … (odd multiples of λ/4),
shorting the main line to GND so that S21 drops. The cable is 50 Ω with a velocity factor vf of 0.66, as in 5-7,
and the length is l = vf × c / (4f):

| Stub | Aim | Length (electrical) | Where it drops |
| --- | --- | --- | --- |
| A | drop 435 MHz | 113.7 mm | 435 MHz, 1305 MHz, … |
| B | drop 145 MHz | 341.1 mm | 145 MHz, **435 MHz**, 725 MHz, … |

B is 3λ/4 at 435 MHz, three times 145 MHz, and drops there too. **One stub cannot drop 145 MHz and pass 435 MHz**.

With **a stub with a capacitor C at its end** (length l, electrical angle x at 145 MHz), where it drops and where it passes can be set separately.
The conditions for the input Z to be 0 at 145 MHz and ∞ (pass) at 435 MHz are

- 0 at 145 MHz: tan x = 1 / (ωC Z0) (ω (omega) = 2π (pi) f)
- ∞ at 435 MHz: tan 3x = −3ωC Z0

Together they give a quartic in tan x, t⁴ + 6t² − 3 = 0, so t = 0.681, **x = 34.3°, C = 32.2 pF**.
Taking the E12 value **33 pF** and retuning at 145 MHz gives x = 33.6°, **a length of 127.5 mm** (calculated values).
The ∞ that was at 435 MHz shifts slightly to 441 MHz, but S21 over 430–440 MHz stays 0.00 dB (LTspice below).

## Schematic

Connect CH0 and CH1 directly with an SMA T adapter and plug the stub into the third port of the T (as in 5-7).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/18-coax-stub-notch-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Open-ended coaxial stub on a T
points:
  open: 5,5
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  TL1: tline 5,2 open 50 l=$\mathrm{TL}_1$
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 5,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,5.4 center: open
```

</details>

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/18-coax-stub-notch-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Short stub ending in 33 pF (drops only 145 MHz)
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  TL1: tline 5,2 5,5 50 l=$\mathrm{TL}_1$
  C1: capacitor 5,5 5,7 33p
  G1: ground 2,3
  G2: ground 8,3
  G3: ground 5,7
wires:
  - J1.1 -- 5,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
```

</details>

- The end of TL1 in Fig. 1 is left open on purpose (that is why check says it is "not connected to anything").
  Its length is that of stub A or B in the table
- C1 in Fig. 2 is a **33 pF chip (1608, C0G)** soldered directly between the center conductor and the shield at the cut end of the cable.
  A leaded capacitor puts a series resonance near 435 MHz with the few nH of its leads, and the result does not follow the calculation

This exercise has no wiring diagram: it is built only from coaxial cable and a T adapter, and there is no circuit to build on a board (as in 5-7).

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure.

| Item | Value |
| --- | --- |
| Range | 100–500 MHz (both bands on one screen) |
| Points | 401 (every 1 MHz) |
| Calibration | SOLT, at the ends of the two cables. Insert the T after that |
| Display | S21 Log Mag |

**The length is the electrical length including the inside of the T and the SMA plug**. Cut the cable long and shorten the end while watching the notch
(the notch frequency is inversely proportional to the length: shortening by 1 % raises it by 1 %). The markers are at both edges of the two bands.
The **expected screen** for stub A.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/18-coax-stub-notch-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100M-500M 401
title: Fig. 4 λ/4 open stub at 435 MHz — drops 430, passes 144
dut:
  - shunt line 50 113.7mm vf 0.66 open
traces:
  - S21 logmag
markers:
  - 144M
  - 146M
  - 430M
  - 440M
notes:
  - band 144M 146M
  - band 430M 440M
```

</details>

Stub B. The sweep and markers are the same as in Fig. 4.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/18-coax-stub-notch-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100M-500M 401
title: Fig. 5 λ/4 open stub at 145 MHz — also drops 435 MHz (3rd)
dut:
  - shunt line 50 341.1mm vf 0.66 open
traces:
  - S21 logmag
markers:
  - 144M
  - 146M
  - 430M
  - 440M
notes:
  - band 144M 146M
  - band 430M 440M
```

</details>

## Values to check

Calculated values (lossless cable model).

| Marker | Frequency | Stub A (Fig. 4) | Stub B (Fig. 5) | With 33 pF (127.5 mm) |
| --- | --- | --- | --- | --- |
| 1 | 144 MHz | −0.34 dB | −33.13 dB | −36.87 dB |
| 2 | 146 MHz | −0.35 dB | −33.45 dB | −36.73 dB |
| 3 | 430 MHz | −28.76 dB | −19.25 dB | 0.00 dB |
| 4 | 440 MHz | −28.95 dB | −19.44 dB | 0.00 dB |

- At the center of a band (435 MHz for A; 145 MHz and 435 MHz for B) the S21 of the model is infinitely deep. The real one stops at about
  −30 to −40 dB because of the loss of the cable (as in 5-2, a rough guide). Read **the notch frequency and the values at the band edges**
- The stub with 33 pF cannot be drawn with the model of the vna figure (`dut:`) (there is no form with a part at the end of a stub), so it was checked with LTspice
- If the 33 pF chip has an ESL of 0.5 nH (a rough guide), the 145 MHz notch drops to 144.1 MHz (calculated value).
  Shorten the cable a little to tune it

What it shows:

- **Dropping the 430 MHz band and passing the 144 MHz band** is straightforward: one stub A does it (the loss in the 144 MHz band is 0.35 dB)
- **Dropping the 144 MHz band and passing the 430 MHz band** cannot be done with one λ/4 stub. Because of the 3rd-harmonic relation,
  the 430 MHz band also drops by 19 dB. Put the other way, stub B **also drops the 3rd harmonic (435 MHz) of a 144 MHz transmitter**
- A capacitor at the end breaks the 1:3 spacing of the stub's resonances, so where it drops and where it passes can be chosen separately.
  It is the same idea as the LC trap (6-6), made with the length of a cable

## Verification with LTspice

`sim/18-coax-stub-notch.cir` runs the `dut:` models of Figs. 4 and 5 and the stub with 33 pF at its end through an LTspice AC analysis
(50 Ω source and 50 Ω termination; the cable is a lossless T element and the open end is 1 TΩ). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Value in the text (S21) | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| Fig. 4 (A) | 144 / 146 MHz | −0.34 / −0.35 dB | −0.34 / −0.35 dB | Agrees |
| Fig. 4 (A) | 430 / 440 MHz | −28.76 / −28.95 dB | −28.76 / −28.95 dB | Agrees |
| Fig. 5 (B) | 144 / 146 MHz | −33.13 / −33.45 dB | −33.13 / −33.45 dB | Agrees |
| Fig. 5 (B) | 430 / 440 MHz | −19.25 / −19.44 dB | −19.25 / −19.44 dB | Agrees |
| With 33 pF | 144 / 145 / 146 MHz | −36.87 dB / deep / −36.73 dB | −36.87 / −76.92 / −36.73 dB | Agrees |
| With 33 pF | 430 / 435 / 440 MHz | 0.00 dB | 0.00 / 0.00 / 0.00 dB | Agrees |
| 33 pF + ESL 0.5 nH | 145 / 435 MHz | notch shifts down / passes | −37.84 / 0.00 dB | Agrees |

</details>

t⁴ + 6t² − 3 = 0 → t = 0.681, x = 34.3°, C = 32.2 pF; x = 33.6° and 127.5 mm with 33 pF; and the ∞ at 441 MHz are arithmetic (recounted in Python).

## Sources

Original work. The input Z of the stub is from the standard transmission line equations.

See also: [Stub (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Stub_(electronics)), [Spurious emission (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B9%E3%83%97%E3%83%AA%E3%82%A2%E3%82%B9)
