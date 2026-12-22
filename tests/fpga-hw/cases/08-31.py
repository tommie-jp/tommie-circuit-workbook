"""8-31 モールス: 実際の速さ (15 WPM) で、PC から USB シリアルで打った字を鳴らす。
S2 (リセット) は JTAG から押し、鳴った音の長さ (I2S のフレームの数) も JTAG で読む (rtl/08-31.v)。
題の rxd・txd はボードの USB シリアルにつないだままなので、読者が端末から打つのと同じ道を通る"""
import hw_jtag
from morse_jtag import CLEAR, JTAG, S2, Board, Jtag, check_sounds, identify, listen  # noqa: F401 (JTAG・Board は run.py が見る)

ID = "8-31"
SIM = "06-fpga/08-fpga-board/sim/31-morse"
VERILOG = [f"{SIM}-top.v", "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v",
           "06-fpga/07-serial/sim/10-fifo-echo.v", "06-fpga/07-serial/sim/12-ws2812.v", "06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v",
           "tests/fpga-hw/rtl/hw-jtag.v", "tests/fpga-hw/rtl/08-31.v"]
CST = [f"{SIM}.cst"]
# わざと壊す: A を「.-」から「..」にする。PARIS の鳴る長さが変わる
BREAK = (VERILOG[0], "\"A\": morse = {3'd2, 5'b01000};", "\"A\": morse = {3'd2, 5'b00000};")


def check(board):
    """S2 で始めの状態に戻し、PC から PARIS# を打つ。P .--. A .- R .-. I .. S ... で 14 回、22 単位鳴る。
    字は 43 単位 (3.44 秒) で鳴り終わる。表に無い # は鳴らず、送り返されない"""
    with hw_jtag.Link(hw_jtag.openocd_args(hw_jtag.SERVE)) as link:
        identify(board, link, ID)
        jtag = Jtag(link)
        jtag.press(S2 | CLEAR)
        board.port.reset_input_buffer()
        board.port.write(b"PARIS#")
        heard = listen(board, 4.0)
        got = jtag.read()
        board.equal("打った字: 送り返した字 (# は読み飛ばす)", heard, "PARIS")
        check_sounds(board, got, "打った字 (PARIS)", 14, 22)
        board.equal("LED1 (鳴らす字が残っている) は消えた", (~got["led_n"] >> 1) & 1, 0)
        board.equal("txd を切っていない", got["flags"], 0)
