"""11-17 の top (PicoRV32 と blink.hex) を 20K に載せ、題のままの 27 MHz で回す (rtl/11-17.v)。
CPU の UART の字は FPGA の中で受けて控え、pin0 の反転の間隔はクロックで数える。
試験台 (sim/17-rv-top-tb.v) の値と同じかを見る: 字は "Hello, RISC-V!\\n"、間隔は 15,019 クロック。

PicoRV32 (picorv32.v) はこのリポジトリに置かない。fpga:sim と同じく、環境変数 PICORV32 に置き場を入れる。
無ければ npm run fpga:deps が取る out/fpga-deps/picorv32/picorv32.v を使う
"""
import os

import hw

ID = "11-17"
SIM = "06-fpga/11-cpu/sim"
VERILOG = ["tests/fpga-hw/rtl/11-17.v", f"{SIM}/17-rv-top.v", f"{SIM}/13-rv-frame.v", f"{SIM}/13-rv-cpu-picorv32.v",
           f"{SIM}/12-apple1-fpga-uart-rx.v", "06-fpga/07-serial/sim/01-uart-tx.v"]
CST = ["tests/fpga-hw/rtl/hw-txd.cst"]
# hello.hex は rv_frame の HEX の既定の値。yosys は top が blink.hex に替える前の rv_frame も読むので、無いと止まる
DATA = {"blink.hex": f"{SIM}/16-blink.hex", "hello.hex": f"{SIM}/13-hello.hex"}
# わざと壊す: 枠が UART の「送っている間は待て」を守らない。CPU は待たずに次の字を書き、uart_tx は送っている間の字を受け取らない。届くのは H だけ
BREAK = (VERILOG[2], "                if (!tx_busy) begin", "                if (1'b1) begin")
TEXT = b"Hello, RISC-V!\n"
GAP = 15_019                # 反転から反転まで (11-16・11-17 の試験台)
CLK_HZ = 27_000_000
SECONDS = 10


def external():
    """PicoRV32 の本体 (YosysHQ、ISC ライセンス)"""
    path = os.environ.get("PICORV32") or os.path.join(hw.ROOT, "out", "fpga-deps", "picorv32", "picorv32.v")
    if not os.path.isfile(path):
        raise hw.CannotMeasure("環境変数 PICORV32 に picorv32.v の置き場を入れる (npm run fpga:deps でも取れる)")
    with open(path) as f:
        return {"picorv32.v": f.read()}


def text_of(row):
    """txt0〜txt3 を字の並びに戻す。0 の所 (受けていない) は落とす"""
    raw = b"".join(row[f"txt{n}"].to_bytes(4, "big") for n in range(4))
    return raw.rstrip(b"\0")


def check(board):
    rows = [row for _, row in board.reports(SECONDS + 1)]
    first, last = rows[0], rows[-1]
    board.equal("UART の字 (FPGA の中で受けた最初の 16 字)", repr(text_of(last)), repr(TEXT))
    board.equal("受けた字の数 (Hello の 1 行だけ)", last["nchar"], len(TEXT))
    board.equal("ストップビットが 0 だった字", last["ferr"], 0)
    board.equal("pin0 の反転の間隔の最小 (クロック)", last["ivmin"], GAP)
    board.equal("pin0 の反転の間隔の最大 (クロック)", last["ivmax"], GAP)
    flips = (last["flips"] - first["flips"]) & 0xFFFFFFFF
    board.near(f"{SECONDS} 秒の反転の数", flips, CLK_HZ * SECONDS / GAP, 1e-3)
    board.equal("trap (CPU が止まった)", last["trap"], 0)
