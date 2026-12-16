"""9-8 の非同期 FIFO に数を流し続け、順番の食い違いを数える。グレイコードをやめて 2 進で渡した回路と並べる"""
ID = "9-8-long"
SLOW = True           # 約 80 秒。題を名指ししたときだけ回す
VERILOG = ["tests/fpga-hw/rtl/09-08-long.v", "06-fpga/09-timing/sim/08-async-fifo.v", "06-fpga/09-timing/sim/08-async-fifo-top.v",
           "06-fpga/07-serial/sim/01-uart-tx.v"]
CST = ["tests/fpga-hw/rtl/hw-txd.cst", "tests/fpga-hw/rtl/09-08-clk1.cst"]
# わざと壊す: グレイコードをやめる。2 進の位置をそのまま渡し、満杯の判定も 2 進に替わらないので食い違う
BREAK = (VERILOG[1], "wire [AW:0] wgray_next = (wbin_next >> 1) ^ wbin_next;", "wire [AW:0] wgray_next = wbin_next;")
CLK_HZ = 27_000_000
RCLK_KHZ = (10_125, 25_000, 33_000)     # 題の周波数、書く側に近い周波数、書く側より速い (ほとんど空の) 周波数
SECONDS = 20
PLL_HZ = 10_125_000


def check(hw):
    try:
        for khz in RCLK_KHZ:
            hw.bl616([f"pll_clk O1={khz}K"])
            hw.port.reset_input_buffer()
            hw.skip_seconds(3)          # クロックを替えた瞬間の乱れと、その前に控えた数を除く
            hw.port.reset_input_buffer()
            rows = [row for _, row in hw.reports(SECONDS + 1)]
            diff = {k: (rows[-1][k] - rows[0][k]) % 2**32 for k in rows[0] if k not in ("id", "build", "err")}
            words = min(khz * 1000, CLK_HZ) * SECONDS
            hw.near(f"{khz} kHz: 読んだ語の数 ({SECONDS} 秒)", diff["gwords"], words, 0.001)
            hw.equal(f"{khz} kHz: 順番の食い違い (本文の FIFO)", diff["gerrs"], 0)
            hw.equal(f"{khz} kHz: グレイで渡した数の飛び", diff["gjump"], 0)
            hw.equal(f"{khz} kHz: 2 進で渡した数は飛ぶ ({diff['bjump']:,} 回)", diff["bjump"] > 0, True)
            # 2 進の FIFO は、満杯と空を「等しいか」だけで決めるので順番は狂わなかった (2026-12-17)。数を残すだけで、合否にしない
            hw.note(f"{khz} kHz: 2 進の FIFO 8 個で、順番の食い違いと、中身の数が 8 を超えたクロック", (diff["berrs"], diff["blevel"]))
            hw.near(f"{khz} kHz: top_afifo の msb (256 語に 1 回)", diff["laps"], PLL_HZ * SECONDS / 256, 0.001)
        hw.equal("top_afifo の err", rows[-1]["err"], 0)
    finally:
        hw.bl616(["pll_clk O1"])
