"""8-31・8-32 (モールス) の実機テストの共通の部分。包み (rtl/08-31.v・08-32.v) は同じ並びで値を出す:
番地 3 から rxd_falls, txd_falls, flags, on_frames, segs, min_on, max_on, min_off, led_n, btn。btn に書くとボタンを押す"""
import time

import hw
import hw_jtag

JTAG = ["rxd_falls", "txd_falls", "flags", "on_frames", "segs", "min_on", "max_on", "min_off", "led_n", "btn"]
UNIT = 3750                 # 1 単位のフレームの数 (46 875 Hz で 80 ms = 15 WPM)
S1, S2, CLEAR = 1, 2, 4     # 番地 BTN のビット (8-31 は S2 だけ)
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




def identify(board, link, case_id):
    got = link.transact([(0, None), (1, None), (2, None)])
    if got != [board.build_mark, *hw_jtag.id_words(case_id)]:
        raise hw.CannotMeasure(f"別の回路が動いている: build={got[0]:08x} (書いたのは {board.build_mark:08x})")
