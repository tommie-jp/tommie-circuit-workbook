---
title: "Side note: Pong's place in history for 12-7 — before and after, in years and numbers"
ja: 38b32d89626ffb313d9e3c01eebd3e0c92089834
---

# Side note: Pong's place in history for 12-7 — before and after, in years and numbers

A side note to [12-7 Pong and the TV screen — the size of the 1972 circuit and NTSC scanning](../07-pong-tv-ntsc.md). It is not an exercise, so it does not appear in the contents or the progress table.

Pong (1972) stood at the entrance to video games becoming an industry. What came before and after it is lined up briefly, in years and numbers (the sources are at the end).

## Before Pong

| Year | What | How it was made | Place in history |
| --- | --- | --- | --- |
| 1958 | Tennis for Two (W. Higinbotham, Brookhaven National Laboratory) | analog computer and oscilloscope | an exhibit for visitors to the laboratory. No patent was taken, and it did not lead to an industry |
| 1962 | Spacewar! (MIT students, DEC PDP-1) | computer program | could be played only on the computers of universities and laboratories. Many students saw it, and it became a source for a later maker (N. Bushnell) |
| 1971 | Computer Space (Bushnell and Dabney) | TTL logic circuit (no CPU) | the first arcade video game. It did not do well commercially (Wikipedia) |
| 1972 | Magnavox Odyssey (designed by R. Baer) | diode and transistor logic (discrete parts) | the first home console. Bushnell played its table tennis game in May, and it became the origin of Pong |

## Pong (1972)

- Allan Alcorn of Atari made it as a training exercise given to him by Bushnell. **It has no CPU and no program, and was built only from 7400-series TTL** (Alcorn's own account)
- The prototype placed in a bar (Andy Capp's Tavern) was, within the first 2 weeks, bringing people in just to play it (also Alcorn)
- The arcade version was released in North America on November 29, 1972 (Wikipedia)

[![Photo 1 Atari Pong cabinet](../../../../06-fpga/12-projects/07-pong-history/03-pong-photo-cabinet-small.jpg)](../../../../06-fpga/12-projects/07-pong-history/03-pong-photo-cabinet.jpg)
[![Photo 2 Pong screen and control panel](../../../../06-fpga/12-projects/07-pong-history/03-pong-photo-screen-small.jpg)](../../../../06-fpga/12-projects/07-pong-history/03-pong-photo-screen.jpg)

(Click a photo to open it at its original size)

- Photo 1 (left): Atari Pong cabinet (Computerspielemuseum, Berlin). On the wood-grain cabinet are a yellow front, the screen of a black-and-white TV, 2 knobs that move the paddles, and a coin slot
- Photo 2 (right): Pong screen and control panel. The black-and-white TV shows the left score (15), the dotted line of the net and the right score (10). The only controls are one knob each for PLAYER 1 and PLAYER 2; turning it moves the paddle vertically

The origin and license of the photos are in the sources at the end.

**Videos** (external sites, so the links may break):

- [Atari Pong Video Arcade Game (1972) — Vimeo, 93 seconds](https://vimeo.com/427804665): footage of children playing on a yellow cabinet. The uploader describes it as Atari Pong from 1972. Whether the machine is an original or a restoration has not been checked
- [The Evolution of Video Games: Pong's 50-Year Legacy — YouTube (The Sydney Morning Herald and The Age, 2022)](https://www.youtube.com/watch?v=763CFRuxovo): a commentary on 50 years of Pong. The path from the arcade to the home
- [50 Years of Fun With Pong — article by the Computer History Museum](https://computerhistory.org/blog/50-years-of-fun-with-pong/): the museum holds the prototype (according to Alcorn's 2012 interview in [The Register](https://www.theregister.com/2012/03/05/pong_anniversary_al_alcorn/))

## After Pong

| Year | Event | Meaning |
| --- | --- | --- |
| 1973–74 | 2 500 units ordered by 1973, and over 8 000 units by the end of 1974 (Wikipedia) | arcade video games became a business. "Pong lookalikes" from Ramtek, Nutting and others appeared within a few months |
| 1974–76 | Magnavox sued Atari and others over patents. Atari settled in 1976 with a license for 1.5 million dollars (in 8 installments) (Wikipedia) | an era began in which the game circuit itself carried patents and royalties |
| 1975 | Home Pong for the home (Tele-Games of Sears, 98.95 dollars). About 150 000 units in that year's holiday season (Wikipedia) | the circuit was put into a single LSI (development cost about 50 000 dollars). Game consoles entered the home |
| 1975 | Gun Fight (Midway). The first arcade game to use a microprocessor (Intel 8080) | from the era of wiring logic circuits to the era of **a CPU and a program**. After this, arcade games made with a CPU and a program increased |
| 1976 | AY-3-8500 of General Instrument (an LSI with ball-and-paddle games in one chip). About 200 home consoles used it, such as the Coleco Telstar | "the Pong circuit" could now be bought as a part, and home consoles with the same game flooded the market |

The circuit of 12-3 remakes **the 1972 way** (only counters and comparators, with no CPU and no program) in Verilog inside an FPGA.
In other words, it follows as it was the way games were made from gates alone, just before the move to CPUs that came after Pong.

## Sources

Checked on 2026-10-16.

- Allan Alcorn's own account (about 75 ICs, the 7400 series, no microprocessor, cost, TV, the 16-scan-line paddle, the 4-bit adder, the prototype in the bar): [First-Hand: The Development of Pong](https://ethw.org/First-Hand:The_Development_of_Pong:_Early_Days_of_Atari_and_the_Video_Game_Industry) on the Engineering and Technology History Wiki
- Release date, units sold, Home Pong, patent lawsuit, clones: [Pong (Wikipedia)](https://en.wikipedia.org/wiki/Pong)
- That the Magnavox Odyssey is diode and transistor logic: [Magnavox Odyssey (Wikipedia)](https://en.wikipedia.org/wiki/Magnavox_Odyssey)
- That Gun Fight was the first arcade game to use a microprocessor: [Guinness World Records](https://www.guinnessworldrecords.com/world-records/98521-first-arcade-game-to-use-a-microprocessor), [Gun Fight (Wikipedia)](https://en.wikipedia.org/wiki/Gun_Fight)
- AY-3-8500 and Coleco Telstar: [Coleco Telstar series (Wikipedia)](https://en.wikipedia.org/wiki/Coleco_Telstar_series)
- Photos (Wikimedia Commons. The rights to each photo belong to its photographer and are separate from this workbook's CC BY 4.0):
  - Photo 1: taken by Hanno Böck, CC0 (equivalent to public domain). [Computerspielemuseum-pong.jpg](https://commons.wikimedia.org/wiki/File:Computerspielemuseum-pong.jpg). The cabinet was cropped out and reduced
  - Photo 2: "Atari Pong and Computer Space", taken by the [Digital Game Museum](https://commons.wikimedia.org/wiki/File:Atari_Pong_and_Computer_Space.jpg), [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/). The screen and the control panel were cropped out and reduced (the original photo shows the cabinet of Computer Space on the right)
- That the Computer Space circuit is TTL with no CPU, Tennis for Two, Spacewar!: the Wikipedia article on Pong above and [a description of Computer Space (pinrepair)](https://www.pinrepair.com/arcade/cspace.htm). **The number of ICs in Computer Space could not be checked**
