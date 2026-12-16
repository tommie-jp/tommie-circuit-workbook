---
book: fpga
chapter: 16
id: 16-8
title: LiteEth on the 20K — isolation with a transformer RJ45, ping, Etherbone and TFTP boot
tier: 300
source: 受信回路は 16-3 (番外 5-3) を、トランス入りの RJ45 に合わせて直した。SoC は LiteX と LiteEth の LiteEthPHY10BASET で組んだ。台本は自作
board: PF
device: FPGA
ja: 23a6d606a997a57e2604a18bc6ee0e355a4198ba
---

# 16-8 LiteEth on the 20K — isolation with a transformer RJ45, ping, Etherbone and TFTP boot

> [!WARNING]
> **This exercise has not been built on hardware.** The tests of the 10BASE-T PHY that come with LiteEth (8 of them) were run locally and passed,
> and the SoC of this exercise was synthesized and placed and routed for the Tang Nano 20K with open tools (Yosys, nextpnr, apicula), up to the bitstream.
> Programming the board, linking with a router, and checking ping, Etherbone and TFTP were not done.
> The handling of the kit's center taps (TD-TCT, RD-TCT) and the transmit swing are estimates, not measured. The spacing between the kit's rows and the board position in Fig. 2 are rough guides taken from photos.

In 16-1 to 16-7, everything from the 10BASE-T PHY to ARP, ping and UDP was built one piece at a time in my own Verilog.
In this exercise the same work is handed to **LiteEth** (the Ethernet component of LiteX). LiteEth has a PHY, `LiteEthPHY10BASET`,
that drives 10BASE-T directly from FPGA pins, and what sits between the pins and the RJ45 is the same resistors and 74HC14 as in 16-1 and 16-3.
The board is the **Tang Nano 20K**, which has SDRAM. Main memory is needed to hold a program sent by TFTP; installing LiteX is in [8-27](../08-fpga-board/27-litex-soc.md).

One more thing changes. The RJ45 becomes **Akizuki's kit with a pulse transformer inside (109374)**. The RJ45 of 16-1 to 16-7 (105404) has no transformer, and
the FPGA pins were connected directly to the LAN cable. The SoC of this exercise is connected to PCs and switches as a network device, so isolation is added here.

## Aim

1. **Isolate with a transformer RJ45.** Keep the 48 V of PoE and potential differences between devices from reaching the FPGA pins
2. **Build a LiteEth SoC.** Build an SoC with a CPU (VexRiscv), SDRAM and LiteEth from one script (sim/08-liteeth-soc.py)
3. **Try three things.** ping answered by logic, Etherbone for reading and writing inside the SoC from the PC, and booting where the BIOS fetches a program by TFTP (netboot)

## What becomes possible once LiteEth runs

With LiteEth on board, the FPGA SoC becomes a network device. Here is what the SoC of this exercise can use.

| What it can do | What it does | What answers | In this exercise |
| --- | --- | --- | --- |
| ARP, ping | holds an IP address and answers `ping` | logic (LiteEth's ICMP). The CPU is not used | tried |
| Etherbone | reads and writes the SoC bus from the PC over UDP. Both registers (CSR) and memory can be read | logic. Works even if the CPU is stopped | tried |
| TFTP boot (netboot) | the BIOS fetches a program from the PC's TFTP server, places it in main memory and runs it | CPU (BIOS) | tried |
| LiteScope | pulls the waveforms of a logic analyzer placed inside the FPGA up to the PC over Etherbone | logic | named only |
| UDP from your own program | sends and receives UDP from C using LiteEth's MAC | CPU | named only |
| booting Linux by TFTP | fetches OpenSBI, the kernel and the DTB together with `boot.json` (the SoC of Chapter 13) | CPU (BIOS) | named only |

### Etherbone — looking inside the SoC from the PC

Etherbone puts the SoC's internal bus (Wishbone) on UDP. When the PC asks by packet "read this address" or "write that",
logic inside the FPGA drives the bus and answers. **It does not go through the soft CPU**, so it works even when the CPU is not running, and even in an SoC without a CPU.
It is a different path from the `serialboot` terminal used in 8-27: the LAN instead of USB serial.

- Read and write CSRs (the control and status registers of the SoC's components: LEDs, timers, PHY status and so on) by name. You can try things without writing firmware
- Read and write the contents of SDRAM or SRAM directly from the PC
- There is also `uartbone`, which does the same over USB serial. Etherbone is its Ethernet version

### TFTP boot — the LiteEth version of serialboot

`serialboot` of 8-27 sent a program built on the PC into main memory over USB serial and ran it. `netboot` does the same over the LAN.
The BIOS becomes a TFTP client, fetches `boot.bin` from the PC's TFTP server, places it at the start of main memory (`0x40000000`) and jumps to it.

- The bitstream itself cannot be sent. Programming the FPGA is done over USB as before (`openFPGALoader`)
- At power-on the BIOS tries serialboot → flash → ROM → SD card → **net** in that order. Even if you do nothing, it tries TFTP last
- With a `boot.json`, several files can be placed at different addresses (three for Linux). Without one, it looks for `boot.bin`
- Speed estimate: serialboot at 115 200 bps moves about 10 KB per second (8-27). TFTP sends 1,024 bytes at a time with an acknowledgment,
  and on a 10 Mb/s line one round is about 0.94 ms (a 1,082-byte data frame, a 72-byte acknowledgment frame, and the gaps between frames).
  The upper limit is about 1.1 MB/s, lowered by the BIOS's processing time (calculated, not measured)

## How it differs from 16-1 to 16-7

| What to look at | 16-1 to 16-7 | 16-8 |
| --- | --- | --- |
| PHY | my own Verilog (Manchester, link pulses, receive) | LiteEth's `LiteEthPHY10BASET` |
| ARP, ping, UDP | my own state machines (16-5, 16-6) | LiteEth's UDP/IP logic |
| board | Tang Nano 9K | Tang Nano 20K (8 MB SDRAM as main memory) |
| clock | 60 MHz | 60 MHz (the whole SoC runs at 60 MHz, and the PHY with it) |
| RJ45 | 105404 (no transformer) | 109374 (with transformer) |
| receive bias | midpoint of the termination (51 Ω × 2) | the transformer center tap RD-TCT. Termination is a single 100 Ω |

`LiteEthPHY10BASET` is built on almost the same ideas as 16-1 to 16-3. Transmit is a differential pair on 2 pins plus link pulses (NLP);
receive samples at 60 MHz or more and picks up the mid-bit transitions. The differences are that it corrects reversed receive polarity by itself and that `link_up` (whether link pulses or frames are arriving) can be read as a CSR.
The clock must be a multiple of 20 MHz and at least 60 MHz, and 60 MHz can be made exactly from the 27 MHz of the 20K (the table of 16-1; the PLL is `IDIV_SEL=8`, `FBDIV_SEL=19`, `ODIV_SEL=16`).

## The transformer RJ45 kit (109374)

The RJ45 inside the kit is a TAIMAG RJLD-260YC1 (for 10/100BASE-TX). The datasheet values are as follows.

| What to look at | Value |
| --- | --- |
| isolation | 2,250 V DC between the chip side and the RJ45 side, 2,000 V DC between the RJ45 side and GND |
| internal termination | the center taps on the RJ45 side go to chassis through resistors and a high-voltage capacitor (including the 2 unused pairs) |
| primary inductance | 350 µH or more (100 kHz) |
| insertion loss | 1.2 dB or less (1–100 MHz) |
| LEDs | two, green and yellow |
| terminals | CN1: RD+, RD−, TD+, TD−, GREEN-A, GREEN-C. CN2: RD-TCT, TD-TCT, GND, GND, YELLOW-A, YELLOW-C |

The terminal names are seen from the chip side: TD transmits and RD receives (MDI: RJ45 pins 1 and 2 transmit, 3 and 6 receive). This is the same orientation as 16-1 to 16-3, so the transmit and receive circuits can be used in the same direction.

The transformer changes three things.

1. **The transmit center tap TD-TCT goes to GND through 100 nF.** The FPGA pins drive the line by voltage, so the center tap needs no DC; only AC is returned to GND.
   It is treated the same as for a voltage-mode PHY IC (an estimate; the waveform with this combination has not been measured)
2. **The receive bias goes into the transformer center tap RD-TCT.** The transformer secondary floats in DC, so setting the center tap to 1.65 V makes RD+ and RD− swing around 1.65 V,
   crossing the 74HC14 thresholds (about 1.2 V and 1.9 V). The concern noted in 16-3, "the receive voltage goes outside the supply", disappears with the transformer
3. **No DC passes, so long H levels are a weakness.** With 47 Ω × 2 and the partner's 100 Ω termination, the time constant of the 350 µH primary is 350 µH ÷ 194 Ω ≈ 1.8 µs.
   A link pulse (100 ns) and the TP_IDL at the end of a frame (about 300 ns) are well shorter than this. Manchester code has no DC component, so it suits a transformer well

The transmit swing, assuming a 1:1 turns ratio, is the same 1.45–1.70 V as in 16-1, lowered slightly by the insertion loss (the datasheet gives no turns ratio, only "matched turns ratio"; an estimate).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/circuit/08-liteeth.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Transformer RJ45 kit 109374 between 20K and the line
parts:
  J1:
    type: device
    at: 2,4
    label: 109374 CN1
    pins: [GREEN-A, GREEN-C, TD+, TD-, RD+, RD-]
    turn: mirror
  J2:
    type: device
    at: 2,8.5
    label: 109374 CN2
    pins: [RD-TCT, TD-TCT, GND]
    turn: mirror
  U1: tang-nano-20k 18,6
  R6: resistor 6,1.5 8,1.5 330
  G1: ground 5,2.25
  R1: resistor 6,3 8,3 47
  R2: resistor 9,4.25 11,4.25 47
  R3: resistor 6.5,4.5 6.5,6 100
  U2D: not 12,6 74HC14
  V1: vcc 7,6.75 3.3V
  R4: resistor 7,6.75 7,8.25 1k
  R5: resistor 7,8.25 7,9.75 1k
  G2: ground 7,9.75
  C1: capacitor 5.5,8.5 5.5,9.75 100n
  G3: ground 5.5,9.75
  G4: ground 3.75,9.75
  G5: ground 16.5,9.25
wires:
  - J1.GREEN-A -- 3.25,3.5
  - 3.25,3.5 -- 3.25,1.5
  - 3.25,1.5 -- 6,1.5
  - 8,1.5 -- 19.5,1.5
  - U1.IO42 -| 19.5,1.5
  - J1.GREEN-C -- 3.75,3.75
  - 3.75,3.75 -- 3.75,2.25
  - 3.75,2.25 -- 5,2.25
  - J1.TD+ -- 4.25,4
  - 4.25,4 -- 4.25,3
  - 4.25,3 -- 6,3
  - 8,3 -- 16.25,3
  - U1.IO73 -| 16.25,3
  - J1.TD- -- 9,4.25
  - 11,4.25 -- 15.75,4.25
  - U1.IO74 -| 15.75,4.25
  - J1.RD+ -- 6.5,4.5
  - J1.RD- -- 5.5,4.75
  - 5.5,4.75 -- 5.5,6
  - 5.5,6 -- 6.5,6
  - 6.5,6 -- U2D.in
  - U2D.out -- 16.75,6
  - U1.IO77 -| 16.75,6
  - J2.RD-TCT -- 7,8.25
  - J2.TD-TCT -- 5.5,8.5
  - J2.GND -- 3.75,8.75
  - 3.75,8.75 -- 3.75,9.75
  - U1.GND20 -| 16.5,9.25
notes:
  - text 7.3,8.05 small left: Midpoint 1.65 V
  - text 9,1.25 small: Link LED (green on the kit)
  - text 9,2.75 small: Transmit (U1 via R1, R2 to J1)
  - text 8.5,5.75 small: Receive
  - text 1,10.75 small left: +3.3V from U1 3V3 (position 19)
  - text 1,11.25 small left: U2 pin 14 to 3.3 V, pin 7 to GND, C2 100 nF nearby (Fig. 2)
  - text 1,11.75 small left: Unused inputs 1A, 2A, 3A to GND, 5A, 6A to 3.3 V
  - text 1,12.25 small left: J1, J2 are two sides of one kit, J2 GND (shield) to GND
```

</details>

| Part | Value | Notes |
| --- | --- | --- |
| U1 | Tang Nano 20K | IO73 = `td_p`, IO74 = `td_n` (`DRIVE=24`), IO77 = `rx`, IO42 = `link_up`. All 4 are 3.3 V pins (8-25). IO75 (position 03) is the BL616's boot select, so it is not used (8-2) |
| J1, J2 | Akizuki pulse-transformer modular jack DIP kit ([109374](https://akizukidenshi.com/catalog/g/g109374/)) | contains an RJLD-260YC1. J1 is CN1, J2 is CN2 (terminals on the two sides of the same board) |
| R1, R2 | 47 Ω | transmit series resistors. Same as 16-1 |
| R3 | 100 Ω | receive termination. The midpoint is taken from the transformer's RD-TCT, so the 51 Ω × 2 of 16-3 became one resistor |
| R4, R5 | 1 kΩ | divide 3.3 V in two to make 1.65 V, fed into RD-TCT |
| C1 | 100 nF (ceramic) | TD-TCT to GND for AC only |
| U2 | 74HC14 (3.3 V) | the 4th gate (pin 9 → pin 8) inverts RD−. The PHY corrects reversed polarity. It was changed from the 3rd gate of 16-3 so that in Fig. 2 the pin 8 output can drop straight down from above IO77 |
| C2 | 100 nF (ceramic) | bypass capacitor for U2's supply. Not drawn in Fig. 1; placed in Fig. 2 |
| R6 | 330 Ω | the kit's green LED. (3.3 V − about 2 V) ÷ 330 Ω ≈ 4 mA (the LED forward voltage is not in the kit's documents; an estimate) |
| power supply | USB-C 5 V → 3.3 V of the 20K | the circuit runs at 3.3 V. Powered from the PC's USB |

- There are 9 new parts (6 resistors, 2 capacitors, 1 IC) plus the kit. It is 16-3 with R3a and R3b replaced by a single R3, and the RJ45 replaced by the kit
- **Even when connected to a PoE switch, the 48 V stops on the far side of the transformer.** Still, while building it, test with a router that is not in use, so that it does no harm if broken frames keep going out

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/perfboard/08-liteeth.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2 20K and RJ45 kit (9x7 cm landscape, part side)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
parts:
  U1: tang-nano-20k v3 r180
  W1:
    type: usb-cable
    from: U1.USB
    size: small
  J1: sip6 o24 r90 109374-CN1 blue
  J2: sip6 g24 r90 109374-CN2 blue
  R6: resistor s23 v23 330
  R2: resistor p22 s22 47
  R1: resistor v21 v17 47
  R3: resistor p19 s19 100
  U2: dip14 k16 74HC14
  C2: capacitor/ceramic h14 h12 100n
  R4: resistor c15 c18 1k
  R5: resistor c19 c22 1k
  C1: capacitor/ceramic e20 e22 100n
wires:
  # Link LED: GREEN-A -> R6 -> IO42 (r3), down column x and left along row 1. GREEN-C goes from row 25 down the right edge to GND39 (u3)
  - o23 -- s23 green
  - v23 -- x23 green
  - x23 -- x1 green
  - x1 -- r1 green
  - r1 -- r3 green
  - o24 -- p24 black
  - p24 -- p25 black
  - p25 -- y25 black
  - y25 -- y2 black
  - y2 -- u2 black
  - u2 -- u3 black
  # Transmit: TD- -> R2 -> IO74, TD+ -> R1 -> IO73 (TD+ crosses the TD- wire on row 21; R1 stands in column v)
  - o22 -- p22 white
  - s22 -- u22 white
  - u22 -- u11 white
  - o21 -- v21 orange
  - v17 -- v11 orange
  # Receive: R3 between RD+ and RD-. RD- goes along row 18 to 4A (pin 9) of U2
  - o19 -- p19 yellow
  - o20 -- s20 blue
  - s20 -- s19 blue
  - s19 -- s18 blue
  - s18 -- p18 blue
  - p18 -- p16 blue
  # 4Y (pin 8) -> IO77
  - q16 -- q17 purple
  - q17 -- r17 purple
  - r17 -- r11 purple
  # GND: tie pin 7 of U2 and the unused 1A, 2A, 3A on row 12, cross the 3.3 V wire to column b. GND20 (c11) also to column b
  - q12 -- q13 black
  - o12 -- o13 black
  - m12 -- m13 black
  - k12 -- k13 black
  - q12 -- o12 black
  - o12 -- m12 black
  - m12 -- k12 black
  - k12 -- h12 black
  - h12 -- e12 black
  - e12 -- e13 black
  - e13 -- b13 black
  - c11 -- c12 black
  - c12 -- b12 black
  - b12 -- b13 black
  - b13 -- b22 black
  # 3.3 V: from 3V3 (position 19, d11) along row 14 to pin 14 of U2 and the unused 5A, 6A. From d15 to R4
  - d11 -- d14 red
  - d14 -- h14 red
  - h14 -- h16 red
  - h16 -- k16 red
  - k16 -- k17 red
  - k17 -- l17 red
  - l17 -- n17 red
  - l17 -- l16 red
  - n17 -- n16 red
  - d14 -- d15 red
  - d15 -- c15 red
  # Kit center taps: R4 (from 3.3 V) and R5 (to GND) on RD-TCT, C1 on TD-TCT
  - c18 -- c19 brown
  - c19 -- g19 brown
  - g20 -- e20 gray
  - g22 -- e22 black
  - e22 -- c22 black
  - c22 -- b22 black
notes:
  - mark p21 orange
  - mark p22 white
  - mark r14 purple
  - mark x15 green
  - mark f12 black
  - text l-1 black: Orange dot (P21) scope 1+ (TD+), white (P22) 1- (TD-), J1 side of R1, R2
  - text l-2 black: Purple dot (R14) logic DIO0 (IO77), green (X15) DIO1 (IO42), black (F12) GND
unused: [J2.YELLOW-C, J2.YELLOW-A, J2.GND2, U2.1Y, U2.2Y, U2.3Y, U2.5Y, U2.6Y]
```

</details>

- **Power comes from the PC's USB.** Plug the USB cable on the right of the figure into U1's port; 3.3 V is taken from U1's 3V3 (position 19, d11) by the red wire, and GND from GND20 (c11) by the black wire.
  Only the cathode of the kit's green LED (GREEN-C) goes down the right edge to U1's GND39 (u3)
- **Insert the kit (J1, J2) with its socket facing the top edge of the board.** CN1 (J1) goes in column o and CN2 (J2) in column g, 8 holes to the left, both with pin 1 at the top.
  The kit's board (22.1 × 22.1 mm, 1.3 mm thick, DIP12; values of Akizuki's [109375](https://akizukidenshi.com/catalog/g/g109375/)) overhangs from CN1 toward CN2, and the jack's socket is at the pin 1 end.
  **The spacing between the rows (8 holes, about 20.3 mm) and the offset of the board center (about 2.5 mm) are rough guides from photos**; they are not given in Akizuki's documents or the jack's datasheet. Before inserting, hold the kit against the board and check that the CN2 row falls on column g
- The black wire along the right edge (from GREEN-C to GND39, column y) and the green wire (from R6 to IO42, column x) are partly hidden under the USB cable in the figure. The cable floats above the board, so this does not get in the way of building.
  The green LED is at the top edge of the kit, and the only way to the pins of U1's lower row (GND39, IO42) is around the side of U1's USB port (more straightforward than crossing another wire).
  IO42 is position 36 in U1's lower row; the green wire goes left along row 1 and enters r3
- Wires cross in 3 places (the TD+ wire crosses the TD− wire on row 21, the GND wire crosses the 3.3 V wire on row 13, and the green wire crosses the black wire on row 2). All are bridged with insulated wire
- The unused inputs of the 74HC14 (1A, 2A, 3A) are tied to GND on row 12, and (5A, 6A) to 3.3 V on row 17. Left floating, an input wobbles at an intermediate voltage and the current rises
- The signal is 10 MHz, so it is built on a perfboard rather than a breadboard (the same reason as 16-1). The wires from R1 and R2 to J1 are short, and the two are kept matched

## Building the SoC

LiteEth's 10BASE-T PHY is **not in** LiteX Release 2026.08 (it arrived in the development version of 2026-12).
The installation of 8-27 (`--tag=2026.08`) is not enough, so install without pinning the version.

```bash
# bash on WSL2
. ~/litex/bin/activate
cd ~/litex-src
python3 litex_setup.py --update
python3 -c "from liteeth.phy.serial.baset import LiteEthPHY10BASET; print('ok')"
```

The script sim/08-liteeth-soc.py is litex-boards' 20K definition (`sipeed_tang_nano_20k`) with the following added.

```python
SYS_CLK_FREQ = 60e6  # 27 MHz x 20 / 9: exact. A multiple of 20 MHz for the PHY.

        # 10BASE-T PHY, clocked from sys (60 MHz).
        self.ethphy = LiteEthPHY10BASET(
            pads      = platform.request("baset"),
            clk_freq  = SYS_CLK_FREQ,
            refclk_cd = "sys",
        )

        # Etherbone (hardware) + the CPU's MAC (BIOS netboot) on the same PHY.
        self.add_etherbone(
            phy              = self.ethphy,
            ip_address       = "192.168.1.50",
            with_ethmac      = True,
            ethmac_local_ip  = "192.168.1.51",
            ethmac_remote_ip = "192.168.1.100",
        )
```

- The whole SoC runs at 60 MHz, and the PHY with it (`refclk_cd="sys"`). One PLL is enough. The litex-boards default is 48 MHz
- With `with_ethmac=True`, one PHY is shared by Etherbone (logic, 192.168.1.50) and the CPU's MAC (BIOS, 192.168.1.51). The TFTP server is fixed at 192.168.1.100
- The 2 transmit pins are `DRIVE=24` (the same reason as 16-1). `link_up` goes from IO42 to the kit's green LED

```bash
# bash on WSL2 (in the folder holding the script, 06-fpga/16-ethernet-10base-t/sim)
python3 08-liteeth-soc.py --toolchain=apicula --build
python3 08-liteeth-soc.py --toolchain=apicula --load
```

On the local PC the build took 5 minutes 6 seconds. The results are in the table below (with the combination of tools in step 2 of 8-3).

| What to look at | Result |
| --- | --- |
| resources used (nextpnr) | LUT4 13,610 / 20,736 (65 %), DFF 8,347 / 15,552 (53 %), BSRAM 37 / 46 (80 %), rPLL 1 / 2, IOB 36 / 66 |
| maximum frequency estimate for 60 MHz | 69.78 MHz (PASS at 60.00 MHz) |
| BIOS | 35.88 KiB (28 % of the ROM) |

- **The margin over 60 MHz is only 10 to 30 %.** Placing the same synthesis result again with `--seed` 1 to 8 gave 67.36 to 78.18 MHz (all 8 PASS). Just rebuilding also moves the LUT4 count and the frequency slightly.
  LiteX passes `--timing-allow-fail` to nextpnr, so **the build does not stop even when 60 MHz is not reached.** Check for yourself that the last `Max frequency` in the build output says PASS
- **No record has yet been found of a whole SoC built with open tools running on the 20K.** There is a report that "the UART did not appear" ([litex-boards#618](https://github.com/litex-hub/litex-boards/issues/618)).
  If the BIOS terminal does not appear, drop `--toolchain=apicula` and build with Gowin EDA (8-27)
- `--load` writes to SRAM, so replugging USB returns the board to the factory LiteX
- The 80 % of BSRAM is used by the BIOS ROM (128 KiB), the SRAM, LiteEth's transmit and receive buffers (2 KB × 4), and the L2 cache in front of the SDRAM

## Run it

Connect the PC to the router **by cable** and set the PC's IP address to 192.168.1.100. WSL2 does not reach the LAN directly with its default NAT, so type ping and TFTP on a Linux PC with a LAN port (Etherbone too).
Keep the BIOS terminal open with `litex_term /dev/ttyUSB1`, as in 8-27.

### 1. Link and ping

When the cable is plugged in, the LED of the router's port and the kit's green LED (`link_up`) light.

```bash
# bash on a Linux PC (WSL2 does not reach the LAN directly with its default NAT)
ping -c 4 192.168.1.50
```

What answers is LiteEth's logic; the CPU is not involved.

### 2. Reading and writing CSRs with Etherbone

Start `litex_server` on the PC and connect it to the Etherbone port (UDP 1234). `litex_cli` uses the SoC's address table `csr.csv`, so type it in the build folder.

```bash
# bash on a Linux PC (in the build folder build/sipeed_tang_nano_20k; terminal 1)
litex_server --udp --udp-ip=192.168.1.50
```

```bash
# bash on a Linux PC (in the same folder; terminal 2)
litex_cli --ident
litex_cli --regs --filter ethphy
litex_cli --write ctrl_scratch 0x12345678
litex_cli --read ctrl_scratch
```

- `--ident` reads the SoC's name (`LiteX SoC on Tang Nano 20K` and the build date) from a ROM inside the SoC
- In `ethphy_status`, bit 0 is `link_up` and bit 1 is the inversion of the receive polarity (the 74HC14 inverts once, so it can be 0 or 1 depending on how things are connected)
- `ctrl_scratch` is a register that can only be read and written. If the written value reads back, the path from the PC to the SoC bus works

### 3. Booting your own C by TFTP

Rebuild the `main.c` of 8-27 (counts primes and prints the time) for this SoC. The addresses in `csr.h` differ per SoC, so a rebuild is needed.

```bash
# bash on WSL2 (in the sim folder)
sh ../../08-fpga-board/27-litex/build-myapp.sh build/sipeed_tang_nano_20k
```

Locally this produced `myapp/myapp.bin` (3,808 bytes). In TFTP that is 4 blocks of 1,024 bytes.

Install a TFTP server on the PC and place the resulting `myapp/myapp.bin` under the name `boot.bin`.

```bash
# bash on a Linux PC (WSL2 does not reach the LAN directly with its default NAT)
sudo apt install tftpd-hpa
sudo cp myapp.bin /srv/tftp/boot.bin
```

In the BIOS terminal, type `reboot` or `netboot`.

```text
litex> netboot
Booting from network...
Local IP: 192.168.1.51
Remote IP: 192.168.1.100
Booting from boot.json...
Booting from boot.bin...
```

No `boot.json` has been placed, so it is not found, and the BIOS goes on to fetch `boot.bin`. If it arrives, `Liftoff!` and `Hello from my C on LiteX (sys_clk 60000000 Hz)` should appear
(the lines above are the sequence of `printf` calls in the BIOS source, not output from hardware).

## Instrument settings

The instrument is the Analog Discovery 3.

| What is looked at | Instrument | Where to probe |
| --- | --- | --- |
| the restored receive line | Logic DIO0 (3.3 V) | IO77 of U1 (pin 8 of U2; the purple dot in Fig. 2) |
| link | Logic DIO1 | IO42 of U1 (`link_up`; the green dot in Fig. 2) |
| transmit differential | Scope 1+, 1− | the J1 side of R1 and R2 (the orange and white dots in Fig. 2; the chip side. The cable side cannot be reached inside the kit) |

**No oscilloscope or logic analyzer screen figures are included.** The shapes on the line, both link pulses and frames, are the same as in 16-1 and 16-3, and
how the waveform changes with and without a transformer is left to 05-etc 5-6 (planned). What this exercise looks at is the text in the PC's terminal.

## Values to check

Calculated values and values from the tools. Not measured on hardware.

| What | Value | Basis |
| --- | --- | --- |
| PHY clock | 60.000 MHz (27 MHz × 20 ÷ 9) | the PLL settings in synthesis |
| place-and-route margin | PASS at 60 MHz with an estimate of 69.78 MHz | nextpnr |
| circuit size | LUT4 65 %, BSRAM 80 % | nextpnr |
| IP that answers ping | 192.168.1.50 (logic). 192.168.1.51 (BIOS) only while the BIOS is handling the network | the script and the BIOS source |
| Etherbone port | UDP 1234 | LiteX default |
| `link_up` | 1 at the first link pulse (every 16 ± 8 ms), 0 after 150 ms without them | the PHY source (`LiteEthPHY10BASETLinkMonitor`) |
| upper limit of TFTP speed | about 1.1 MB/s (about 100 times serialboot at 115 200 bps) | calculation with 1,024 bytes at a time |
| transmit differential swing | 1.45–1.70 V (assuming a 1:1 turns ratio) | the calculation of 16-1 |
| receive midpoint | 1.65 V | R4, R5 |

## When it does not work

Check one block at a time.

1. **Does the BIOS terminal appear?** — If not, the problem is before the network. See 8-27 and litex-boards#618 (the open-tools issue)
2. **Does the green LED (`link_up`) light?** — If not, it is the receive side. Check with Logic that the H of a link pulse (about 100 ns) arrives every 16 ms at the 74HC14 output (IO77). If not, check R3–R5 and the RD-TCT wiring
3. **Does the LED of the router's port light?** — If not, it is the transmit side. IO73, IO74 and R1, R2, and C1 on TD-TCT
4. **Does ping come back?** — If not, the IP settings. Is the PC on 192.168.1.0/24?
5. **Does netboot fetch `boot.bin`?** — If not, the PC's IP (192.168.1.100), the TFTP server, and the PC's firewall (UDP 69)

## Verification by simulation (including items out of scope)

Run with development versions of LiteX and LiteEth (litex 9c11392, liteeth 2530a2e, litex-boards 1a13586e, as of 2026-12-11),
Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29), and Python 3 (the SoC build was run again on 2026-12-17).

The PHY tests that come with LiteEth (`test/test_10baset.py`) were run with `python3 -m unittest`, and all 8 passed (43 seconds).

<details><summary>Results table</summary>

| Item | What the test checks | Run result | Verdict |
| --- | --- | --- | --- |
| transmit frame | Manchester shape and TP_IDL length (250–400 ns) | ok | Agrees |
| transmit link pulses | width 100 ns, period | ok | Agrees |
| transmit data underrun | when the data from the MAC is interrupted | ok | Agrees |
| receive clock | sampling at 60, 100 and 125 MHz returns every frame | ok | Agrees |
| receive frequency offset | ±500 ppm (5 times the ±100 ppm of the standard) | ok | Agrees |
| receive jitter | ±5 ns at 60 MHz, ±10 ns at 100 MHz | ok | Agrees |
| receive polarity inversion | RD+ and RD− swapped | ok | Agrees |
| loopback through the MAC | transmit looped back to receive, through the MAC | ok | Agrees |
| place-and-route of this exercise's SoC | meets 60 MHz | 69.78 MHz (PASS at 60.00 MHz); 67.36 to 78.18 MHz with `--seed` 1 to 8 | Agrees |
| resources used | fits in the 20K | LUT4 65 %, BSRAM 80 % | Agrees |
| constraints file | the 2 transmit pins are `DRIVE=24` | `IO_PORT "baset_td_p" IO_TYPE=LVCMOS33 DRIVE=24;` and so on | Agrees |
| rebuilding `main.c` of 8-27 | builds with this SoC's `csr.h` | `myapp.bin` 3,808 bytes | Agrees |
| BIOS IP constants | 192.168.1.51 and 192.168.1.100 | `LOCALIP` and `REMOTEIP` in `soc.h` | Agrees |

</details>

Numbers not checked: the link with a router, ping, Etherbone and TFTP working, the TFTP speed, the transmit swing, the current of the kit's LED, and whether an SoC built with open tools runs on real hardware (hardware is needed).

## Sources

The transmit and receive circuits are from 16-1 and 16-3 (05-etc 5-2 and 5-3). The SoC was built with [LiteX](https://github.com/enjoy-digital/litex) and [LiteEth](https://github.com/enjoy-digital/liteeth).
LiteEth's 10BASE-T PHY (`liteeth/phy/serial/baset.py`) follows the method of [10BASE-T on fpga4fun](https://www.fpga4fun.com/10BASE-T.html).
The kit is [Akizuki 109374](https://akizukidenshi.com/catalog/g/g109374/) and its datasheet (RJLD-260YC1). The script is original work.

See also: [litex-boards#618](https://github.com/litex-hub/litex-boards/issues/618) (a report on the 20K with open tools),
[RFC 1350 (TFTP)](https://www.rfc-editor.org/rfc/rfc1350)
