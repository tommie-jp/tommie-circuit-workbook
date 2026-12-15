"""8-26 USB シリアルのエコー: 256 字を 32 字ずつ送り、同じ字が返るか"""
ID = "8-26"
VERILOG = ["06-fpga/08-fpga-board/sim/26-usb-uart-top.v", "06-fpga/08-fpga-board/sim/26-usb-uart-20k.v",
           "06-fpga/07-serial/sim/07-echo.v", "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v",
           "tests/fpga-hw/rtl/08-26.v"]
CST = ["06-fpga/08-fpga-board/sim/26-usb-uart-20k.cst"]
# わざと壊す: ボーレートを半分にする
BREAK = (VERILOG[0], ".BAUD(115_200)", ".BAUD(57_600)")
CHUNK = 32  # BL616 は送りと受けが重なると字を落とす。1 回 64 字まで (8-26 のおまけ)


def check(hw):
    hw.equal("切り替えの 1 字の返り", hw.handover(b"A").hex(), b"A".hex())
    sent = bytes(range(256))
    got = b"".join(hw.exchange(sent[i:i + CHUNK], CHUNK) for i in range(0, 256, CHUNK))
    hw.equal("256 字のエコー", got.hex(), sent.hex())
