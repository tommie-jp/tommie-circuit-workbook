"""8-9 ボタンと 7 セグ: 跳ねる押しを FPGA の中で 16 回作り、数字が 1 回の押しで 1 つだけ、20 ms 待ってから進むか"""
ID = "8-9"
SIM = "06-fpga/08-fpga-board/sim/09-button-seg7"
VERILOG = [f"{SIM}.v", f"{SIM}-20k.v", "06-fpga/06-state-machines/sim/03-debounce.v",
           "06-fpga/01-combinational/sim/08-seg7-decoder.v", "06-fpga/07-serial/sim/01-uart-tx.v", "tests/fpga-hw/rtl/08-09.v"]
CST = [f"{SIM}-20k.cst", "tests/fpga-hw/rtl/08-09-txd.cst"]
# わざと壊す: 待つ時間を 20 ms から 10 ms にする。19 ms だけの押しも数えてしまう
BREAK = (VERILOG[0], "CLK_HZ / 50", "CLK_HZ / 100")
PRESSES = 16
# 1-8 の表。{g, f, e, d, c, b, a}
SEG = [0b0111111, 0b0000110, 0b1011011, 0b1001111, 0b1100110, 0b1101101, 0b1111101, 0b0000111,
       0b1111111, 0b1101111, 0b1110111, 0b1111100, 0b0111001, 0b1011110, 0b1111001, 0b1110001]
WAIT = 27_000_000 // 50     # 20 ms
DELAY = 4                   # 入力の 2 段・clean_n・数字の FF を通る分 (本文の Verilog から)


def check(hw):
    hw.skip_seconds(3)      # 16 回の押しは約 2.8 秒
    for _ in range(4):
        (_, row), = hw.reports(1)
        if row["presses"] == PRESSES:
            break
    hw.equal("入れた押しの回数", row["presses"], PRESSES)
    hw.equal("押す前の 7 セグ (0)", f"{row['first']:07b}", f"{SEG[0]:07b}")
    log = [row[f"log{n // 4}"] >> 8 * (n % 4) & 0xFF for n in range(PRESSES)]
    digits = "".join(f"{SEG.index(s):X}" if s in SEG else "?" for s in log)
    hw.equal("押すたびの数字", digits, "123456789ABCDEF0")
    hw.equal("数字が変わった回数 (跳ねと 19 ms の押しでは変わらない)", row["changes"], PRESSES)
    hw.equal("押したままにしてから変わるまで (クロック、最小と最大)", [row["latmin"], row["latmax"]], [WAIT + DELAY] * 2)
