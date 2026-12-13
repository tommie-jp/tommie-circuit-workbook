---
book: etc
chapter: 7
id: 7-1
title: Before transmitting — the rules on licenses, warranty and spurious emissions, and the promise to experiment into a dummy load
tier: 300
source: 自作
board: —
ja: a174c67e125ce47a83a5db2ba87f982dfc6e3c07
---

# 7-1 Before transmitting — the rules on licenses, warranty and spurious emissions, and the promise to experiment into a dummy load

Up to chapter 6 everything was receive-only, and no radio waves were sent. From this chapter on, a transmitter is built. For a transmitter, before the question of whether the circuit may be built,
the law sets **who may operate it, and under what conditions**. This exercise builds no circuit: it checks against the legal texts the rules that concern a 7 MHz CW (telegraphy) transmitter,
and sets the promises for the experiments in this chapter.

Rules change. What is written here is **what was checked by opening the legal texts and official pages on 2026-12-09**; always reread the originals before any procedure.
Points that could not be checked are marked "not verified". This exercise is not legal advice; where in doubt, the surest way is to ask the Regional Bureau of Telecommunications that has jurisdiction.

This exercise has no wiring diagram, Analog Discovery 3 or oscilloscope figure — it is an exercise in reading rules, with no circuit to build.

## What is needed for what

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/07-ham-transmitter/plantuml/01-rules.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Connect to an antenna and make contacts\n(chapter 8)" as QSO #FDECEA
rectangle "Run the transmitter into a dummy load\n(7-3 to 7-8)" as DL #FFF8E1
rectangle "Practice measuring\n(7-9)" as PR #E8F0FE
rectangle "Listen\n(chapter 6)" as RX #E8F0FE

rectangle "Third class or higher license\n+ station license (home-built: warranty)\n+ technical standards" as N2 #FFFFFF
rectangle "No official explanation found\n→ the promises of this chapter (section below)" as N1 #FFFFFF
rectangle "Nothing needed" as N0 #FFFFFF

QSO --> N2
DL --> N1
PR --> N0
RX --> N0
@enduml
```

</details>

## Why a license is needed

Provisions of the [Radio Act (in Japanese)](https://laws.e-gov.go.jp/law/325AC0000000131).

| Article | Content |
| --- | --- |
| Article 2, Item 5 | A radio station is "the whole of radio equipment and the persons who operate the radio equipment", but it "does not include those intended only for reception" |
| Article 4 | A person who intends to establish a radio station must obtain a license from the Minister for Internal Affairs and Communications. Item 1 of the proviso excludes "radio stations whose emitted radio waves are extremely weak, as specified by Ordinance of the Ministry of Internal Affairs and Communications" |
| Article 39-13 | The radio equipment of an amateur station must not be operated by anyone other than a radio operator (with a proviso) |
| Article 110 | Establishing or operating without a license: imprisonment of up to 1 year or a fine of up to 1 million yen |

- A receiver needs no license because of Article 2, Item 5. This is why chapter 6 could proceed without a license
- The criterion for "extremely weak" is Article 6, Paragraph 1, Item 1 of the [Enforcement Regulations for the Radio Act (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000014):
  **a field strength at a distance of 3 m from the radio equipment of 500 µV/m or less, at 322 MHz or below**. Above 322 MHz up to 10 GHz it is 35 µV/m

## Dummy-load experiments and the license — the promises of this chapter

If a 50 Ω resistor (a dummy load; in legal terms a dummy antenna circuit) is connected in place of the antenna, the power becomes heat and almost no radio wave is emitted.
Then, may a person without a license run a home-built transmitter into a dummy load? **We searched, but found no official document that says either "yes" or "no".**

What can be said from the legal texts and official explanations:

- Article 57 of the Radio Act says "a radio station must use a dummy antenna circuit as far as possible in the following cases", and lists operation for testing and adjusting equipment.
  The subject is "a radio station": it is **a rule on the operation of a licensed station**. It neither permits nor forbids experiments by people without a license
- The weak-emission criterion (500 µV/m at 3 m) is set by the field strength from the radio equipment, and does not depend on whether there is an antenna
- The [FAQ of the Hokkaido Bureau of Telecommunications (in Japanese)](https://www.soumu.go.jp/soutsu/hokkaido/K/FAQ.htm) explains, about illegal radio stations, that
  "without a radio station license, if the equipment is in a state where it can emit radio waves, it violates Article 4 of the Radio Act whether or not radio waves are emitted" (it does not mention dummy loads)

What cannot be said:

- Whether an unlicensed transmitter connected to a dummy load counts as "establishing a radio station" or not
- Whether it can be called legal if the leakage measured at 3 m is 500 µV/m or less

So this chapter **does not say "a dummy load needs no license"**. The transmitter exercises (7-3 to 7-8) are written with the following promises.

1. **They are written on the assumption that the person running the transmitter holds an operator's license and a station license (the 2 sections below).** A person without a license goes only as far as reading and
   the practice of [7-9](09-spurious-practice.md) (no transmitter; the signal generator of an instrument connected by coaxial cable). Before going further, ask the Regional Bureau of Telecommunications
2. **Licensed people also do adjustments into a dummy load** (Article 57). Connect to an antenna only after measuring the unwanted emissions (the procedure of [7-9](09-spurious-practice.md))
   and completing the procedure to make that transmitter part of your station's equipment ("Station license and home-built equipment" below)
3. **Always connect a dummy load or an attenuator to the transmitter output.** An open terminal or a long clip lead becomes an antenna
4. **Check the leakage.** Measure the field strength 3 m away with the tinySA
   ([03-nanovna 11-14](../../03-nanovna/11-spectrum-analyzer/14-field-strength.md)). Use 500 µV/m as a limit you set yourself, not as a guarantee of legality
5. **If you interfere with a nearby receiver, stop at once.** This holds whether or not you are licensed

## Operator license — the classes that may transmit CW on 7 MHz

The table in Article 3, Paragraph 3 of the [Order for Enforcement of the Radio Act (in Japanese)](https://laws.e-gov.go.jp/law/413CO0000000245).

| License | Range of operation (summary of the text) | 7 MHz CW |
| --- | --- | --- |
| First Class Amateur Radio Operator | operation of the radio equipment of an amateur station | yes |
| Second Class | antenna power of 200 W or less | yes |
| **Third Class** | antenna power of 50 W or less, at frequencies of 18 MHz or above or 8 MHz or below | **yes** |
| Fourth Class | 10 W or less at 21–30 MHz or 8 MHz or below, 20 W or less above 30 MHz. **Excluding communication operation by Morse code** | no |

- The Fourth Class can handle 7 MHz up to 10 W, but communication operation by Morse code is excluded. **Making contacts in CW on 7 MHz needs the Third Class or higher**
- There is also a scheme in which an unlicensed person operates under the direction of a licensed person as an experience (Article 34-10 of the Enforcement Regulations), but
  it says "excluding the operation of radiotelegraphy that sends or receives Morse code", so it cannot be used for a CW transmitter

## Station license and home-built equipment — warranty

Besides the operator's license, a station license is needed. The license is examined for each piece of radio equipment, and a home-built transmitter is treated as "equipment that has not received technical conformity certification".

- **Home-built equipment gets a warranty.** A station with only radio equipment bearing the conformity mark (certified models) goes through a simplified procedure
  (Articles 15-4 and 15-5 of the [Radio Station License Procedure Regulations (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000015)), but other equipment
  is applied for after receiving a **warranty** from a warranty provider that it conforms to the technical standards. This is the same when opening the station and when adding a transmitter later (a change)
- The 2023 revision of the system (in force on 22 March and 25 September 2023, Reiwa 5) lightened to a notification only the replacement, addition and removal of radio equipment bearing the conformity mark.
  **The procedure for home-built equipment did not get lighter** ([overview by the Ministry of Internal Affairs and Communications (in Japanese)](https://www.soumu.go.jp/main_content/000860054.pdf))
- The warranty provider named on the pages of the Regional Bureaus of Telecommunications is **[JARD (Japan Amateur Radio Development Association) (in Japanese)](https://www.jard.or.jp/warranty/)**
  ([page of the Chugoku Bureau of Telecommunications (in Japanese)](https://www.soumu.go.jp/soutsu/chugoku/fieldinfo/denpa_ri_amateur_shinsei_setsubi_tss.html)).
  TSS Co., Ltd. also provided warranties in the past, but ended the service on 2024-03-31 ([article on hamlife.jp (in Japanese)](https://www.hamlife.jp/2024/01/05/tss-hosyo-syuryo-2/)). JARD is the only warranty provider now

### Example of the documents needed to apply for a warranty

When applying in writing for a home-built transmitter, a transmitter system diagram (a block diagram with the stages in boxes) is needed besides the JARD forms, and screens of spurious-emission measurements are often requested. The list of documents, the warranty fee and an example system diagram are split off into [side note: example of the documents needed to apply for a warranty in 7-1 (in Japanese)](../../../05-etc/07-ham-transmitter/01-warranty-documents/README.md) (researched in 2026-12; the forms and fees change).

## Technical standards the transmitter must meet

The values of the [Regulations for Radio Equipment (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000018) and the Enforcement Regulations for the Radio Act, applied to the transmitter of this chapter (7 MHz, A1A, a few tens of mW to 0.3 W).

| Item | Rule | For the transmitter of this chapter | Exercise that checks it |
| --- | --- | --- | --- |
| Frequency tolerance | 500 × 10<sup>−6</sup> for amateur stations above 4 MHz up to 29.7 MHz (Article 5, Appended Table No. 1) | ±3,515 Hz at 7.030 MHz (arithmetic). A crystal is inside by orders of magnitude | 7-3 |
| Frequency stability | the oscillation frequency must move as little as possible with changes in supply voltage, load and temperature (Article 15). A crystal unit must be one whose frequency was set by testing in its circuit (Article 16) | look at the frequency shift at the moment the key is pressed (chirp) | 7-3, 7-6 |
| Occupied bandwidth | set by public notice for amateur stations (Article 6, Appended Table No. 2, item 54). The JARD material gives 0.5 kHz for A1A | round the rise of the keying to limit the spread | 7-6 |
| Antenna power | A1A is expressed in peak envelope power (Article 4-4 of the Enforcement Regulations). The tolerance is 20 % at the top, with no lower limit (Article 14) | up to 0.36 W if applied for at 0.3 W | 7-2, 7-5 |
| Unwanted emissions | for amateur stations of 30 MHz or below at 1 W or less, 100 µW or less in the out-of-band domain and 50 µW or less in the spurious domain (Article 7, Appended Table No. 3, item 41) | −10 dBm and −13 dBm. At 0.3 W that is −34.8 dBc and −37.8 dBc | 7-4, 7-9, 7-10 |
| Communication speed | the transmitting equipment of an amateur station must work as stably as possible at the communication speed normally used (Article 17, Paragraph 3) | look at the waveform at 25 baud (30 WPM) | 7-6, 7-8 |
| Secrecy | the transmitting equipment of an amateur station must not have a function that gives secrecy to communications (Article 18, Paragraph 2) | CW meets this as it is | — |
| Frequency measuring equipment | needed only for some transmitting equipment. Antenna power of 10 W or less is excluded (Article 31 of the Radio Act, Article 11-3, Item 2 of the Enforcement Regulations) | not needed. Check the frequency with the tinySA or a receiver | — |
| Safety facilities for radio-wave strength | keep people out of places where the reference values are exceeded. Stations of 20 mW average power or less and mobile stations are excluded (Article 21-4 of the Enforcement Regulations) | applies when applied for as a non-mobile station at 0.3 W (even continuous dots average 0.15 W). See the pages of the Regional Bureau of Telecommunications for the documents of the check | chapter 8 |

- The 3 characters of **A1A** are: A = amplitude modulation, double sideband; 1 = a single channel of digital information without a subcarrier; A = telegraphy for aural reception (Article 4-2 of the Enforcement Regulations)
- The text of the public notice on occupied bandwidth (Ministry of Internal Affairs and Communications Notice No. 125 of 2009, Heisei 21) could not be opened, and 0.5 kHz was only seen in a table of the JARD material (not verified in the notice).
  That the general value for A1A is 0.5 kHz was checked in the first table of Appended Table No. 2
- A **spurious emission** is an emission outside the necessary bandwidth that can be reduced without affecting the transmission of information (harmonics, parasitic emissions and so on). An **out-of-band emission** is
  one produced by the modulation process right next to the necessary bandwidth. The two together are called **unwanted emissions** (Article 2, Paragraph 1, Items 63 to 63-3 of the Enforcement Regulations)
- The current limits (the new spurious standard) apply to a newly built transmitter. The deadline for using equipment of the old standard has been extended "for the time being", but
  opening, adding or replacing with equipment of the old standard has not been possible since 1 December 2017 (Heisei 29)
  ([page of the Hokkaido Bureau of Telecommunications (in Japanese)](https://www.soumu.go.jp/soutsu/hokkaido/E/Ama/kyusupu.html))

## Where in the 7 MHz band to transmit

- The allocation to the amateur service is **7,000–7,200 kHz** ([Frequency Assignment Plan (in Japanese)](https://www.soumu.go.jp/main_content/000982181.pdf), Ministry of Internal Affairs and Communications Notice No. 402 of 2024, Reiwa 6).
  7,100–7,200 kHz is shared with the fixed and mobile services. Above 7,200 kHz is broadcasting
- How the band is divided is set by the public notice "Types of emission and divisions of frequency use for radio waves used in the amateur service" (Notice No. 80 of 2023, Reiwa 5, last amended by Notice No. 259 of 2025, Reiwa 7)
  ([figure by the Ministry of Internal Affairs and Communications (in Japanese)](https://www.soumu.go.jp/main_content/001040318.pdf), [JARL band plan page (in Japanese)](https://www.jarl.org/Japanese/A_Shiryo/A-3_Band_Plan/))

| Range | Division |
| --- | --- |
| 7,000–7,030 kHz | CW (communication that keys a carrier on and off in Morse code) |
| 7,030–7,200 kHz | all narrowband emission types (communication with an occupied bandwidth of 3 kHz or less; CW included) |

- A1A may be sent anywhere in 7,000–7,200 kHz, and the CW-only division is 7,000–7,030 kHz. The receiver of chapter 6 uses a 7.030 MHz crystal, right on the boundary of the division.
  There is a rule that the emission, including its spread, must stay inside the band (Article 257 of the [Radio Station Operation Regulations (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000017)), so
  7-3 decides the crystal frequency and on which side of the boundary it is used
- The table in the text of the notice could not be opened; the divisions were checked in the figures of the Ministry and of JARL

## For the day you connect an antenna

Making contacts is covered in chapter 8. Here are listed only the rules for the first test with an antenna connected (Radio Station Operation Regulations).

| Article | Content |
| --- | --- |
| Article 19-2 | before emitting, listen on the frequency and make sure you will not interfere with other communications |
| Article 39 | for a test transmission, after listening, send "EX" 3 times, "DE" once and your own call sign 3 times, then listen for another minute before sending a series of "VVV" and your call sign. Listen often during the test too |
| Article 22 | if notified that you are causing interference, stop immediately (the same for test and adjustment emissions) |
| Article 10, Paragraph 3 and Article 30 | attach your station's identification signal. In a long transmission, send your call sign every 10 minutes as the standard |
| Article 258 | if there is a risk of disturbing the operation of other radio stations or the reception of broadcasting, stop promptly |

The antenna power must be the minimum needed for communication (Article 54 of the Radio Act). Keeping the transmitter of this chapter to 0.3 W suits this rule as well as making it easier to build.

## Values to check

Numbers to remember from this exercise (values of the texts, and arithmetic from them).

| Quantity | Value | Source |
| --- | --- | --- |
| Weak-emission limit (322 MHz or below) | 500 µV/m at 3 m | Article 6 of the Enforcement Regulations |
| Lowest license for CW contacts | Third Class (up to 50 W) | Article 3 of the Enforcement Order |
| Frequency tolerance | 500 × 10<sup>−6</sup>. ±3,515 Hz at 7.030 MHz, ±3,550 Hz at 7.100 MHz | Appended Table No. 1, arithmetic |
| Upper limit of antenna power | +20 % of the applied value. 0.36 W for 0.3 W | Article 14, arithmetic |
| Unwanted emissions (1 W or less) | out-of-band domain −10 dBm, spurious domain −13 dBm | Appended Table No. 3, item 41 |
| The same values as ratios | at 0.3 W (+24.8 dBm), −34.8 dBc and −37.8 dBc; at 50 mW (+17.0 dBm), −27.0 dBc and −30.0 dBc | arithmetic |
| CW-only division | 7,000–7,030 kHz | Notice No. 80 (checked in the figure) |

## Verification with LTspice (not applicable)

This is an exercise in reading rules, with no circuit to calculate. The arithmetic in the tables was checked with `sim/01-rules.py`
(conversion of 500 × 10<sup>−6</sup> to Hz, the +20 % power, conversion between dBm and dBc, that 25 baud corresponds to 30 WPM, and that the average power of continuous dots is 0.15 W).

## Sources

Original work. The legal texts are the [Radio Act (in Japanese)](https://laws.e-gov.go.jp/law/325AC0000000131),
[Enforcement Regulations for the Radio Act (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000014), [Order for Enforcement of the Radio Act (in Japanese)](https://laws.e-gov.go.jp/law/413CO0000000245),
[Regulations for Radio Equipment (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000018), [Radio Station Operation Regulations (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000017) and
[Radio Station License Procedure Regulations (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000015) on e-Gov Law Search.
The system revision is from the Ministry's [overview (in Japanese)](https://www.soumu.go.jp/main_content/000860054.pdf) and
the Ministry's explanation published by JARL ([part 1 (in Japanese)](https://www.jarl.org/Japanese/2_Joho/News2023/seidokaisei1.pdf)).
The warranty is from the [JARD warranty page (in Japanese)](https://www.jard.or.jp/warranty/), and the radio-wave strength check from the
[page of the Chugoku Bureau of Telecommunications (in Japanese)](https://www.soumu.go.jp/soutsu/chugoku/fieldinfo/denpa_ri_amateur_bougo.html) (all checked on 2026-12-09).
The Ministry's Radio Use website refuses automated access, so no link is given to it.
