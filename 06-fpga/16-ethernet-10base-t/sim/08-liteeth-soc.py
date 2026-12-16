#!/usr/bin/env python3
#
# 16-8: LiteX SoC on Tang Nano 20K with LiteEth's 10BASE-T PHY (LiteEthPHY10BASET).
#
# Adds to litex-boards' sipeed_tang_nano_20k target:
#   - sys clock at 60 MHz (the PHY needs a multiple of 20 MHz, >= 60 MHz; the PHY runs from "sys")
#   - the 10BASE-T PHY on header pins IO73 (td_p), IO74 (td_n), IO77 (rx, from a 74HC14)
#   - Etherbone (hardware UDP/IP, answers ARP and ping) at 192.168.1.50, sharing the PHY with
#     the CPU's Ethernet MAC (BIOS netboot over TFTP) at 192.168.1.51, TFTP server 192.168.1.100
#   - link_up on IO42 (the RJ45 kit's green LED)
#   IO75 (header position 3, not an FPGA pin number) is the BL616's boot strap, so it is left alone.
#
# Needs a LiteX/LiteEth newer than the 2026.08 release (liteeth/phy/serial/baset.py).
#
# Build (open toolchain):  python3 08-liteeth-soc.py --toolchain=apicula --build
# Load to SRAM:            python3 08-liteeth-soc.py --toolchain=apicula --load

from migen import *

from litex.build.generic_platform import Pins, IOStandard, Misc, Subsignal
from litex.build.parser import LiteXArgumentParser
from litex.soc.integration.builder import Builder

from litex_boards.platforms import sipeed_tang_nano_20k
from litex_boards.targets.sipeed_tang_nano_20k import BaseSoC

from liteeth.phy.serial.baset import LiteEthPHY10BASET

SYS_CLK_FREQ = 60e6  # 27 MHz x 20 / 9: exact. A multiple of 20 MHz for the PHY.

_baset_io = [
    ("baset", 0,
        Subsignal("td_p", Pins("73"), Misc("DRIVE=24")),  # -> 47 ohm -> kit TD+
        Subsignal("td_n", Pins("74"), Misc("DRIVE=24")),  # -> 47 ohm -> kit TD-
        Subsignal("rx",   Pins("77")),                    # <- 74HC14 output (inverted RD-)
        IOStandard("LVCMOS33"),
    ),
    ("link_led", 0, Pins("42"), IOStandard("LVCMOS33")),  # -> 330 ohm -> kit GREEN-A
]


class EthSoC(BaseSoC):
    def __init__(self, toolchain="apicula", **kwargs):
        BaseSoC.__init__(self, toolchain=toolchain, sys_clk_freq=SYS_CLK_FREQ, **kwargs)
        platform = self.platform
        platform.add_extension(_baset_io)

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

        # Link LED (active high, through the kit's green LED).
        self.comb += platform.request("link_led").eq(self.ethphy.link_up)


def main():
    parser = LiteXArgumentParser(platform=sipeed_tang_nano_20k.Platform,
        description="16-8: LiteX SoC with LiteEth 10BASE-T on Tang Nano 20K.")
    args = parser.parse_args()

    soc = EthSoC(toolchain=args.toolchain, **parser.soc_argdict)
    builder = Builder(soc, **parser.builder_argdict)
    if args.build:
        builder.build(**parser.toolchain_argdict)
    if args.load:
        prog = soc.platform.create_programmer(kit="openfpgaloader")
        prog.load_bitstream(builder.get_bitstream_filename(mode="sram"))


if __name__ == "__main__":
    main()
