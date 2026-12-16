"""15-9 MS5351: BL616 の端末から周波数を変え、FPGA が数えた値を読む"""
import re

ID = "15-9"
SIM = "06-fpga/15-tang-nano/sim/09-ms5351-clock"
VERILOG = [f"{SIM}-mon.v", f"{SIM}-mon-tx.v", f"{SIM}-fcount.v", "06-fpga/07-serial/sim/01-uart-tx.v",
           "tests/fpga-hw/rtl/15-09.v"]
CST = [f"{SIM}-mon.cst", "tests/fpga-hw/rtl/15-09-rxd.cst"]
# わざと壊す: 測る側を 2 つずつ数える
BREAK = (VERILOG[2], "xcnt <= xcnt + 32'd1;", "xcnt <= xcnt + 32'd2;")
FREQ = 133  # 全部のクロックに掛かる。MS5351 の上限 (pll_clk が受ける一番速い値)。200 だと 27 MHz の側が届かず、2026-12-15 の nextpnr は止まる
PPM = 100e-6  # 2 つの水晶のずれの見込み。実測は約 5 ppm (2026-12-15)
LINE = re.compile(rb"CLK0=(\d{10}) CLK1=(\d{10}) CLK2=(\d{10})\r\n")


def read(hw):
    # 命令の直後の 1 行は、変わる途中の窓を数えた数のことがあるので捨てる
    rows = hw.lines(LINE, 2, timeout=12)
    return [int(x) for x in rows[-1].groups()]


def check(hw):
    hw.handover(b"A")
    want = [25_000_000, 50_000_000, 100_000_000]
    try:
        hw.bl616([f"pll_clk O{n}={hz // 1_000_000}M" for n, hz in enumerate(want)])
        for n, (got, hz) in enumerate(zip(read(hw), want)):
            hw.near(f"CLK{n} (Hz)", got, hz, PPM)
    finally:
        hw.bl616(["pll_clk O0", "pll_clk O1", "pll_clk O2"])  # 保存 (-s) はしない。止めて終わる
    hw.equal("止めたあとの 3 本 (Hz)", read(hw), [0, 0, 0])
