"""8-31 モールス: 実際の速さ (15 WPM) で、例の再生と USB シリアルから打った字を鳴らす。
ボタンは JTAG から押し、鳴った音の長さ (I2S のフレームの数) も JTAG で読む (rtl/08-31.v)。
題の rxd・txd はボードの USB シリアルにつないだままなので、読者が端末から打つのと同じ道を通る"""
import time

import hw
import hw_jtag

ID = "8-31"
SIM = "06-fpga/08-fpga-board/sim/31-morse"
VERILOG = [f"{SIM}-top.v", "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v",
           "06-fpga/07-serial/sim/10-fifo-echo.v", "06-fpga/07-serial/sim/12-ws2812.v",
           "06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v", "tests/fpga-hw/rtl/hw-jtag.v", "tests/fpga-hw/rtl/08-31.v"]
CST = [f"{SIM}.cst"]
DATA = {"examples.hex": f"{SIM}-examples.hex"}
JTAG = ["rxd_falls", "txd_falls", "flags", "on_frames", "segs", "min_on", "max_on", "min_off", "led_n", "btn"]
# わざと壊す: O を「---」から「--.」にする。例の 1 番 (SOS) の鳴る長さが変わる
BREAK = (VERILOG[0], "\"O\": morse = {3'd3, 7'b1110000};", "\"O\": morse = {3'd3, 7'b1100000};")

UNIT = 3750                 # 1 単位のフレームの数 (46 875 Hz で 80 ms = 15 WPM)
S1, S2, CLEAR = 1, 2, 4     # 番地 BTN のビット
BTN = hw_jtag.HEAD + JTAG.index("btn")
PRESS = 0.05                # ボタンを押す長さ (秒)。回路は 10 ms で受ける


class Board(hw.Board):
    """回路IDとビルドIDも、鳴った音の数も JTAG で読む。シリアルポートは題の字のやり取りだけ。回路IDとビルドIDは check の頭で確かめる"""

    def identify(self):
        pass


class Jtag:
    def __init__(self, link):
        self.link = link

    def read(self):
        got = self.link.transact([(hw_jtag.HEAD + i, None) for i in range(len(JTAG))])
        return dict(zip(JTAG, got))

    def press(self, bits):
        """ボタンを押して離す。CLEAR も一緒に押すと、離したときから数え直す"""
        self.link.transact([(BTN, bits)])
        time.sleep(PRESS)
        self.link.transact([(BTN, 0)])


def units(n):
    return round(n / UNIT, 2)


def example_number(led_n):
    return (~led_n >> 1) & 31


def listen(board, seconds):
    """seconds 秒のあいだに PC に届いた字。改行は表示が崩れないよう \\n と書く"""
    end, got = time.monotonic() + seconds, b""
    while time.monotonic() < end:
        got += board.port.read(max(1, board.port.in_waiting))
    return got.decode(errors="replace").replace("\n", "\\n")


def check_sounds(board, got, name, segs, on_units):
    """din に 1 がある間を「鳴っている」と数えるので、キークリックフィルタの包絡線のぶん、どの音も D フレーム長く、
    音の間は D フレーム短く見える (包絡線は 256 標本で、大きさが 0 の端の標本を除くと D は 250 前後)。
    D を短点から求め、長点・音の間・合計が同じ D で合うかを見る"""
    shift = got["min_on"] - UNIT
    board.equal(f"{name}: 鳴った回数 (短点と長点の数)", got["segs"], segs)
    board.equal(f"{name}: 包絡線で延びた長さ D (フレーム) が 200〜300 か", 200 <= shift <= 300, True)
    board.note(f"{name}: D (フレーム)", shift)
    board.equal(f"{name}: 鳴った長さの合計 (単位、D を引いて)", units(got["on_frames"] - segs * shift), on_units)
    board.equal(f"{name}: 一番長い音 (単位、D を引いて。長点)", units(got["max_on"] - shift), 3)
    board.equal(f"{name}: 一番短い音の間 (単位、D を足して。字の中の間)", units(got["min_off"] + shift), 1)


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
        got = link.transact([(0, None), (1, None), (2, None)])
        if got != [board.build_mark, *hw_jtag.id_words(ID)]:
            raise hw.CannotMeasure(f"別の回路が動いている: build={got[0]:08x} (書いたのは {board.build_mark:08x})")
        jtag = Jtag(link)
        check_examples(board, jtag)
        check_typed(board, jtag)
        jtag.press(S1)                       # 始めの状態に戻す
