"""8-26 USB シリアルのエコー: 256 字を 32 字ずつ送り、同じ字が返るか。線を通った数は JTAG で読む"""
import hw
import hw_jtag

ID = "8-26"
VERILOG = ["06-fpga/08-fpga-board/sim/26-usb-uart-top.v", "06-fpga/08-fpga-board/sim/26-usb-uart-20k.v",
           "06-fpga/07-serial/sim/07-echo.v", "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v",
           "tests/fpga-hw/rtl/hw-jtag.v", "tests/fpga-hw/rtl/08-26.v"]
CST = ["06-fpga/08-fpga-board/sim/26-usb-uart-20k.cst"]
JTAG = ["rxd_falls", "rxd_low", "txd_falls", "txd_low", "flags"]  # rtl/08-26.v の values の並び (下から)
# わざと壊す: ボーレートを半分にする
BREAK = (VERILOG[0], ".BAUD(115_200)", ".BAUD(57_600)")
CHUNK = 32  # BL616 は送りと受けが重なると字を落とす。1 回 64 字まで (8-26 のおまけ)
BIT = 27_000_000 // 115_200  # 1 ビットのクロック数


def check(board):
    before = board.read()
    sent = bytes(range(256))
    got = b"".join(board.exchange(sent[i:i + CHUNK], CHUNK) for i in range(0, 256, CHUNK))
    after = board.read()
    falls = hw_jtag.uart_falls(sent)
    rxd_falls, txd_falls = (after[k] - before[k] for k in ("rxd_falls", "txd_falls"))
    if rxd_falls != falls:
        kind = hw.CannotMeasure if got or rxd_falls else hw.SerialSilent  # 行きも帰りも 1 字も通らない
        raise kind(f"PC → FPGA の道で字が化けたか落ちた: 線の立ち下がりが {rxd_falls} 回 (期待 {falls})")
    if got != sent and (txd_falls, after["txd_low"]) == (falls, BIT):
        kind = hw.CannotMeasure if got else hw.SerialSilent
        raise kind(f"FPGA → PC の道で字が化けたか落ちた: FPGA は 256 字ぶん送り、PC に届いたのは {len(got)} 字")
    board.equal("256 字のエコー", got.hex(), sent.hex())
    board.equal("txd の立ち下がり", txd_falls, falls)
    board.equal("txd の 1 ビット (クロック)", after["txd_low"], BIT)
    board.equal("err_n (1 = 取りこぼし・フレームエラー無し)", after["flags"] & 1, 1)
    board.equal("送り過ぎで線を切ったか", after["flags"] >> 1, 0)
