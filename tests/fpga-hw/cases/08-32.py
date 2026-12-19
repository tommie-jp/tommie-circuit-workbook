"""8-32 モールス: 実際の速さ (15 WPM) で、例の再生と USB シリアルから打った字を鳴らす。
ボタンは JTAG から押し、鳴った音の長さ (I2S のフレームの数) も JTAG で読む (rtl/08-32.v)。
題の rxd・txd はボードの USB シリアルにつないだままなので、読者が端末から打つのと同じ道を通る"""
import time

import hw_jtag
from morse_jtag import CLEAR, JTAG, S1, S2, Board, Jtag, check_sounds, example_number, identify, listen  # noqa: F401 (JTAG・Board は run.py が見る)

ID = "8-32"
SIM = "06-fpga/08-fpga-board/sim/32-morse-examples"
VERILOG = [f"{SIM}-top.v", "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v",
           "06-fpga/07-serial/sim/10-fifo-echo.v", "06-fpga/07-serial/sim/12-ws2812.v",
           "06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v", "tests/fpga-hw/rtl/hw-jtag.v", "tests/fpga-hw/rtl/08-32.v"]
CST = [f"{SIM}.cst"]
DATA = {"examples.hex": f"{SIM}.hex"}
# わざと壊す: O を「---」から「--.」にする。例の 1 番 (SOS) の鳴る長さが変わる
BREAK = (VERILOG[0], "\"O\": morse = {3'd3, 7'b1110000};", "\"O\": morse = {3'd3, 7'b1100000};")

def check_examples(board, jtag):
    """S1 で戻すと、例の 1 番 (SOS) を鳴らし、1 秒休んで 2 番へ進む。
    SOS は 27 単位 (2.16 秒) で、字の間 3 単位を置いて例の終わりの改行を送り返し、1 秒休む。2 番は約 3.4 秒から"""
    board.port.reset_input_buffer()
    jtag.press(S1 | CLEAR)
    heard = listen(board, 2.9)
    got = jtag.read()
    board.equal("例 1 番: 送り返した字", heard, "SOS\\n")
    board.equal("例 1 番: LED1〜LED5 の番号", example_number(got["led_n"]), 1)
    check_sounds(board, got, "例 1 番 (SOS)", 9, 15)
    heard += listen(board, 1.0)
    board.equal("例 2 番に進んだ: LED1〜LED5 の番号", example_number(jtag.read()["led_n"]), 2)
    board.equal("例 2 番に進んだ: 送り返した字", heard, "SOS\\nW")


def check_typed(board, jtag):
    """S2 で例を止め、PC から PARIS を打つ。P .--. A .- R .-. I .. S ... で 14 回、22 単位鳴る。
    字は 43 単位 (3.44 秒) で鳴り終わる"""
    jtag.press(S2)
    time.sleep(0.5)
    board.equal("S2 で止めた: LED1〜LED5 は消える", example_number(jtag.read()["led_n"]), 0)
    jtag.press(CLEAR)
    board.port.reset_input_buffer()
    board.port.write(b"PARIS")
    heard = listen(board, 4.0)
    got = jtag.read()
    board.equal("打った字: 送り返した字", heard, "PARIS")
    check_sounds(board, got, "打った字 (PARIS)", 14, 22)
    board.equal("txd を切っていない", got["flags"], 0)
    jtag.press(S2)
    time.sleep(0.5)
    board.equal("もう一度 S2: 例の 1 番から鳴らし直す", example_number(jtag.read()["led_n"]), 1)


def check(board):
    with hw_jtag.Link(hw_jtag.openocd_args(hw_jtag.SERVE)) as link:
        identify(board, link, ID)
        jtag = Jtag(link)
        check_examples(board, jtag)
        check_typed(board, jtag)
        jtag.press(S1)                       # 始めの状態に戻す
