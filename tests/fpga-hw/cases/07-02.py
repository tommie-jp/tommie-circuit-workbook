"""7-2 の UART 受信: 速さのずれた字と短い雑音を入れ、読んだ字と、線を読む位置をクロック単位で比べる"""
import hw_wave as wave

ID = "7-2"
VERILOG = ["tests/fpga-hw/rtl/07-02.v", "tests/fpga-hw/rtl/hw-wave.v",
           "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/hw-wave.cst"]
# わざと壊す: 線を 1 クロック遅らせる
BREAK = (VERILOG[0], "wire       line = stim[0];", "reg line; always @(posedge clk) line <= stim[0];")
STIM_BITS = 4
SIGNALS = [("data", 8), ("valid", 1), ("frame_err", 1), ("sample", 1), ("rxd", 1)]
ECHO = {"rxd": 0}           # probe に写した stim と、stim の中の一番下のビット。治具の故障を見分ける
# (字, 20 分の 1 クロック単位の 1 ビットの幅)。16 クロックちょうど、−4 %、+4 %
CHARS = [(0x55, 320), (0xA3, 307), (0x0F, 333), (0x00, 320)]
IDLE, GLITCH = 24, 4        # 字の間と、始まりと間違えてはいけない短い 0 (クロック)


def make_stim():
    line = [1] * IDLE + [0] * GLITCH + [1] * IDLE
    for char, width in CHARS:
        bits = [0, *(char >> i & 1 for i in range(8)), 1]
        total = round(10 * width / 20)
        line = line + [bits[min(9, n * 20 // width)] for n in range(total)] + [1] * IDLE
    return line + [0] * 160 + [1]       # 最後はストップビットの無い字


STIM = make_stim()


def check(hw):
    rows = wave.check(hw, VERILOG, STIM, STIM_BITS, SIGNALS, ECHO)
    hw.equal("読めた字", [f"{r['data']:02x}" for r in rows if r["valid"]], [f"{c:02x}" for c, _ in CHARS])
    hw.equal("ストップビットの無い字で frame_err", rows[-1]["frame_err"], 1)
