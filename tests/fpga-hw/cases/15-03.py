"""15-3 SDRAM: 全 2 097 152 語を書いて読み戻す題の試験を、バンクの線を 1 回ごとに裏返しながら繰り返す"""
ID = "15-3"
SIM = "06-fpga/15-tang-nano/sim/03-sdram-20k"
VERILOG = [f"{SIM}-top.v", f"{SIM}-ctrl.v", f"{SIM}-test.v", "06-fpga/07-serial/sim/01-uart-tx.v",
           "06-fpga/07-serial/sim/02-uart-rx.v", "tests/fpga-hw/rtl/15-03.v"]
CST = [f"{SIM}.cst"]
# わざと壊す: 書き込みの命令を出さない。本文の「わざと壊す 1」(RD_LAT = 3) は、実機では全部の語が正しく読めたので使わない
BREAK = (VERILOG[1], "cmd <= C_WRITE;", "cmd <= C_NOP;")
ROUNDS = 4            # 裏返した回と、裏返さない回を 2 回ずつ
CLOCKS = 31_738_515   # rtl/15-03-tb.v を題の SDRAM のモデルにつないで回した値。1 語あたり 15.1 クロック
ROUND_SECONDS = 1.3   # 試験 1.18 秒に余裕を足す。字を送るのは 1 ms 足らず


def check(hw):
    hw.skip_seconds(ROUNDS * ROUND_SECONDS + 1)
    (_, row), = hw.reports(1)
    hw.equal("終わった回数が足りる", row["passes"] + row["fails"] >= ROUNDS, True)
    hw.equal("違う語のあった回数", row["fails"], 0)
    hw.equal("top が UART に出した字", row["text"].to_bytes(4, "big").decode("latin-1"), "PASS")
    hw.equal("最後の回の長さ (クロック)", row["clocks"], CLOCKS)
