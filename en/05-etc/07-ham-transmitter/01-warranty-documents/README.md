---
title: "Side note: example of the documents needed to apply for a warranty in 7-1"
ja: 1e0805f65321d59d8d7900dddec134ce1fc2359b
---

# Side note: example of the documents needed to apply for a warranty in 7-1

A side note to [7-1 Before transmitting — the rules on licenses, warranty and spurious emissions, and the promise to experiment into a dummy load](../01-rules.md). It is not an exercise, so it does not appear in the contents or the progress table.

This is an example of applying in writing for one home-built transmitter, put together from JARD's
[guide to the procedure (in Japanese)](https://www.jard.or.jp/warranty/kihondata/guidance_01.pdf) (2025-09-30 edition) and
[document on the handling of transmitters not on the list (in Japanese)](https://www.jard.or.jp/warranty/kihondata/Handling%20of%20custom-built%20or%20non-listed%20transmitters.pdf). The forms and fees change, so check [JARD's basic warranty page (in Japanese)](https://www.jard.or.jp/warranty/kihon/index.html) before applying.

| Document | Content | Submitted to |
| --- | --- | --- |
| ① Warranty application | JARD form. Attach the proof of payment of the warranty fee in the place given | JARD |
| ② Application for a radio station license (or for a change) | the document for the Regional Bureau of Telecommunications. To open a station, attach revenue stamps for the application fee | sent on by JARD to the Regional Bureau of Telecommunications |
| ③ Statement of radio station particulars and construction design | as above. For each transmitter, write the type of emission, frequency, rated output and so on | as above |
| ④ Return envelope | write your address and name and attach a stamp (not needed for a change that does not alter what the license states) | JARD |
| ⑤ Transmitter system diagram | **needed for home-built equipment besides the set forms**. In the margin, write "designed and manufactured under the new spurious standard that came into force in December 2005 (Heisei 17)" in Japanese (copy the wording from item ⑤ of [this page (in Japanese)](../../../../05-etc/07-ham-transmitter/01-warranty-documents/README.md)) | JARD |
| ⑥ Material on the spurious measurement | may be requested when the system diagram raises doubts. The guide says that home-built equipment, kits and foreign equipment need a measurement in many cases, and that applicants are asked to submit **images of the screen during the measurement** | JARD |

- **Home-built equipment** is "a transmitter you designed and made yourself". Something assembled from parts that someone else designed falls into the **kit** category: the system diagram must be one issued by the manufacturer or seller,
  and screen images (the out-of-band domain and the spurious domain of one main frequency) are needed
- For the material of ⑥, the guide's example for manufacturer-made equipment of the old standard asks for photos of the screen for **one frequency each in the out-of-band domain and the spurious domain**, together with
  **the name of the instrument, the date of measurement and the name of the person who measured**. It says you need not state whether the instrument was calibrated within the past year.
  The screens of Fig. 2 (out-of-band domain) and Fig. 3 (spurious domain) in [7-9](../09-spurious-practice.md) and its record table correspond to this
- The warranty fee is a basic fee of 5,500 yen (tax included, covering 1 transmitter), plus 1,100 yen for each transmitter from the second on. **For applications from 2027-01-05 on, it is 11,000 yen and 2,200 yen**
  ([notice of the change (in Japanese)](https://www.jard.or.jp/warranty/kihondata/20261208_Increase_in_guarantee_fees.pdf), dated 2026-12-08).
  The application fee paid to the state and the spectrum user fee are also needed (do not pay them into JARD's account)
- Electronic application is also possible, but when checked on 2026-12-09 it was closed for maintenance, and only written applications were accepted
- A warranty can be given for a rated output of 200 W or less (in the 50 MHz band and below). The 0.3 W of this chapter is within the range

A transmitter system diagram is a block diagram that lines up the stages from the oscillator to the output as boxes, with the function, the transistor and the frequency written in each stage. For the two-transistor transmitter of 7-5 (planned), it looks like this
(the transistors and values are those of the plan and will be checked again when 7-5 is written. The supply voltage is written too).

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/07-ham-transmitter/01-warranty-documents/plantuml/README.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Crystal oscillator\n2SC1815\n7.030 MHz" as OSC #E8F0FE
rectangle "Power amplifier (final stage)\n2N3866\n7.030 MHz, 0.3 W" as PA #FDECEA
rectangle "Low-pass filter\n5 elements" as LPF #E6F4EA
rectangle "Antenna" as ANT #FFFFFF
rectangle "Telegraph key\n(A1A)" as KEY #FFF8E1

OSC --> PA
PA --> LPF
LPF --> ANT
KEY --> OSC
@enduml
```

</details>

Several people report on the web that they received the JARD warranty with screens measured on a tinySA Ultra
([video of measuring a QRP Labs QMX (in Japanese)](https://www.youtube.com/watch?v=uQbrSesYH48) (warranty given in 2024-05), [article on measuring a UV-K1 and going as far as the application for a change (in Japanese)](https://www.jh4vaj.com/archives/52738)).
These are personal reports, not a list of instruments that JARD has officially approved, so if in doubt, ask JARD before applying.

Applications that do not use the warranty (such as a station with only Giteki-certified models) are made with the electronic application and notification system for radio use of the Ministry of Internal Affairs and Communications. It was rebuilt on 2025-01-06, and the former "Lite" was merged into a single system
([press release of the Ministry of Internal Affairs and Communications (in Japanese)](https://www.soumu.go.jp/menu_news/s-news/01kiban11_02000067.html)).
