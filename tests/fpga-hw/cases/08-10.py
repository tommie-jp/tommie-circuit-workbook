"""8-10 PLL: 27 MHz の水晶を物差しに、PLL の 108 MHz と、それを 54 分周した 2 MHz を数える"""
ID = "8-10"
SIM = "06-fpga/08-fpga-board/sim/10-pll"
VERILOG = [f"{SIM}-pll108-20k.v", f"{SIM}-div2m.v", f"{SIM}.v", "06-fpga/15-tang-nano/sim/09-ms5351-clock-fcount.v",
           "06-fpga/07-serial/sim/01-uart-tx.v", "tests/fpga-hw/rtl/08-10.v"]
CST = [f"{SIM}-20k.cst", "tests/fpga-hw/rtl/08-10-txd.cst"]
# わざと壊す: 4 倍を 3 倍にする (81 MHz。VCO は 648 MHz で範囲の内)
BREAK = (VERILOG[0], ".FBDIV_SEL(3)", ".FBDIV_SEL(2)")
FREQ = 108
ROWS = 3


def check(hw):
    hw.skip_seconds(3)  # 1 秒の窓が 1 回済むまでの行は 0
    rows = [row for _, row in hw.reports(ROWS)]
    for row in rows:
        # PLL は水晶の整数倍なので、比にずれは無い。窓の境目の 1 クロックだけ許す
        hw.near("PLL の出力 (Hz、水晶を 27 MHz ちょうどとして)", row["f108m"], 108_000_000, 1.5 / 108_000_000)
        hw.near("54 分周の出力 (Hz)", row["f2m"], 2_000_000, 1.5 / 2_000_000)
    # 変わり目が 108 MHz の立ち上がりと重なると、受けた側で 1 クロック揺れる
    widths = [rows[-1]["widths"] >> shift & 0xFF for shift in (0, 8, 16, 24)]
    hw.equal(f"2 MHz の H と L の幅 (108 MHz のクロック数。H の最小・最大、L の最小・最大は {widths})",
             all(26 <= width <= 28 for width in widths), True)
    hw.equal("2 つの PLL の locked", rows[-1]["locked"], 1)
    hw.equal("locked が落ちた回数", rows[-1]["drops"], 0)
