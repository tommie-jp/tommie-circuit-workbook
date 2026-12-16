"""7-10 の FIFO 付きエコーに 2000 字を続けて送り、16 字の FIFO があふれ始める字と、落とした字の数を本文の数と比べる。
7-2 の受信を本文の「27 MHz で 9600 bps」で動かした 256 字も、一緒に見る"""
ID = "7-10-long"
VERILOG = ["tests/fpga-hw/rtl/07-10-long.v", "06-fpga/07-serial/sim/10-fifo-echo.v",
           "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/hw-txd.cst"]
# わざと壊す: FIFO を 1 語だけ浅くする (15 字で満杯と言う)。落とし始める字が早くなる
BREAK = (VERILOG[1], "assign full  = (wptr[AW-1:0] == rptr[AW-1:0]) && (wptr[AW] != rptr[AW]);",
         "assign full  = count >= {1'b0, {AW{1'b1}}};")
NEVER = 0xFFFF
# 名前: (説明, 返った字, 落とした字, err が立った字, FIFO の最大)。数は題の本文の、シミュレーションの出力
WANT = {
    "even": ("ずれ 0、2000 字", 1991, 9, 1296, 16),
    "fast1": ("1 % 速い、2000 字", 1971, 29, 720, 16),
    "fast4": ("4 % 速い、2000 字", 1912, 88, 310, 16),
    "slow": ("4 % 遅い、2000 字", 2000, 0, NEVER, 1),
    "tiny": ("FIFO 2 字、256 字", 254, 2, 162, 2),
}


def check(hw):
    hw.skip_seconds(1)                  # 一番長いのは 9600 bps の 256 字で 0.27 秒
    (_, row), = hw.reports(1)
    for name, (words, *want) in WANT.items():
        counts, marks = row[f"c_{name}"], row[f"m_{name}"]
        got = [counts & 0xFFFF, counts >> 16, marks & 0xFFFF, marks >> 16]
        hw.equal(f"{words}: 返った字・落とした字・err が立った字・FIFO の最大", got, want)
    hw.equal("7-2 の受信 (27 MHz・9600 bps): 受けた字と、違った字", (row["rx"] & 0xFFFF, row["rx"] >> 16), (256, 0))
