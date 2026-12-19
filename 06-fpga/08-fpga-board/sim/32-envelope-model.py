"""8-32 のモデル。32-envelope-top.v と標本の 1 つずつまで同じ値を出す。

  python3 -I 32-envelope-model.py check dump.txt     テストベンチの記録 (標本と、ボタンを変えた標本の番号) と突き合わせる
  python3 -I 32-envelope-model.py wav out.wav 3      曲 3 を実機の速さで鳴らし、WAV に書く (PC で聞くため)
  python3 -I 32-envelope-model.py wav out.wav all    15 曲を続けて

引数 (SCALE・GAP など) は top の名前と同じ。check はテストベンチの記録の頭の行 (P …) から読む。
曲の始めの番地と 16 分音符の長さは 32-envelope-top.v から読むので、曲を足してもモデルは直さなくてよい。
"""
import re
import sys
import wave
from pathlib import Path

HERE = Path(__file__).resolve().parent
FS = 46875
DEFAULTS = {"SCALE": 1, "GAP": 1406, "PAUSE": 46875, "DEB": 469, "ATK": 700, "DEC": 15, "SUS": 0, "REL": 8}


def read_hex(path: Path) -> list[int]:
    words = []
    for line in path.read_text(encoding="utf-8").splitlines():
        words += [int(w, 16) for w in line.split("//")[0].split()]
    return words


def read_cases(name: str) -> list[int]:
    """top.v の function name の case の値を、曲の番号の順に読む"""
    text = (HERE / "32-envelope-top.v").read_text(encoding="utf-8")
    body = text[text.index(f"function [") + 0:]
    body = body[body.index(f"{name}(input"):]
    body = body[:body.index("endfunction")]
    return [int(v) if base == "d" else int(v, 16)
            for _, base, v in re.findall(rf"4'd(\d+): {name} = \d+'([dh])(\w+)", body)]


class Envelope:
    """32-envelope-env.v と同じ。音量は 16 ビットの小数を足した 32 ビット (acc) で持ち、level は上 16 ビット"""
    RELEASE, ATTACK, DECAY = 0, 1, 2

    def __init__(self) -> None:
        self.st, self.acc = self.RELEASE, 0

    @property
    def level(self) -> int:
        return self.acc >> 16

    def step(self, trig: bool, gate: bool, atk: int, dec: int, sus: int, rel: int) -> None:
        lv = self.acc
        if trig:
            self.st = self.ATTACK
        elif self.st == self.ATTACK:
            if not gate:
                self.st = self.RELEASE
            elif lv + (atk << 16) > 0xFFFFFFFF:
                self.acc, self.st = 0xFFFF0000, self.DECAY
            else:
                self.acc = lv + (atk << 16)
        elif self.st == self.DECAY:
            if not gate:
                self.st = self.RELEASE
            else:
                s = sus << 16
                self.acc = lv - ((lv - s if lv > s else 0) >> dec)
        else:
            fall = lv >> rel
            self.acc = lv - fall if fall else 0


class Top:
    PLAY, WAIT = 0, 1

    def __init__(self, p: dict) -> None:
        self.p = p
        self.rom = read_hex(HERE / "32-envelope-songs.hex")
        self.rom += [0] * (1024 - len(self.rom))
        self.ftws = read_hex(HERE / "32-envelope-ftw.hex")
        self.start = read_cases("start_of")
        self.sixteenth = [v // p["SCALE"] for v in read_cases("sixteenth_of")]
        self.nsong = len(self.start)
        self.reset()

    def reset(self) -> None:
        self.dcnt = self.btn = self.press = self.song = 0
        self.state = self.PLAY
        self.addr = self.note = self.rem = self.trig = self.phase = self.sample = 0
        self.env = Envelope()

    def step(self, s1: int, s2: int) -> int:
        """1 標本進めて、その標本の値 (sample) を返す"""
        p = self.p
        if s2:
            self.reset()
            return self.sample
        word = self.rom[self.addr]
        ftw = self.ftws[self.note]
        gate = self.state == self.PLAY and self.note != 0 and self.rem >= p["GAP"]
        level = self.env.level
        self.env.step(bool(self.trig), gate, p["ATK"], p["DEC"], p["SUS"], p["REL"])

        press = self.press
        self.press = 0
        if self.dcnt == p["DEB"] - 1:
            self.dcnt = 0
            self.press = int(s1 and not self.btn)
            self.btn = s1
        else:
            self.dcnt += 1

        nxt = 0 if self.song == self.nsong - 1 else self.song + 1
        self.trig = 0
        if press:
            self.song, self.addr = nxt, self.start[nxt]
            self.note, self.rem, self.state = 0, 0, self.PLAY
        elif self.rem != 0:
            self.rem -= 1
        elif self.state == self.WAIT:
            self.song, self.addr, self.state = nxt, self.start[nxt], self.PLAY
        elif word == 0:
            self.note, self.rem, self.state = 0, p["PAUSE"] - 1, self.WAIT
        else:
            self.note = word >> 6
            self.rem = (word & 63) * self.sixteenth[self.song] - 1
            self.addr += 1
            self.trig = int(self.note != 0)

        wv = 2048 if self.phase >> 23 else -2048
        self.phase = (self.phase + ftw) & 0xFFFFFF
        self.sample = (wv * level) >> 16
        return self.sample


def check(dump: Path) -> None:
    p = dict(DEFAULTS)
    samples, events = [], {}
    for line in dump.read_text().splitlines():
        f = line.split()
        if f[0] == "P":
            p[f[1]] = int(f[2])
        elif f[0] == "B":
            events[int(f[1])] = (int(f[2]), int(f[3]))
        elif f[0] == "S":
            samples.append(int(f[1]))
    top = Top(p)
    s1 = s2 = 0
    nonzero = peak = 0
    for i, got in enumerate(samples):
        s1, s2 = events.get(i, (s1, s2))
        want = top.step(s1, s2)
        if got != want:
            print(f"モデルと違う: 標本 {i} で Verilog {got}、モデル {want}")
            sys.exit(1)
        nonzero += got != 0
        peak = max(peak, abs(got))
    print(f"モデルと突き合わせた標本 {len(samples)}、全部一致 (0 でない標本 {nonzero}、いちばん大きい値 {peak})")


def render(out: Path, which: str) -> None:
    top = Top(dict(DEFAULTS))
    songs = range(top.nsong) if which == "all" else [int(which) - 1]
    data = bytearray()
    for k in songs:
        top.reset()
        top.song, top.addr = k, top.start[k]
        while True:
            v = top.step(0, 0)
            data += (v * 8).to_bytes(2, "little", signed=True)   # 8 倍 (+18 dB) にして PC で聞きやすく
            if top.state == top.WAIT and top.rem < FS // 2:
                break
    with wave.open(str(out), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(FS)
        w.writeframes(bytes(data))
    print(f"{out}: {len(data) // 2 / FS:.1f} 秒")


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "check":
        check(Path(sys.argv[2]))
    elif len(sys.argv) >= 4 and sys.argv[1] == "wav":
        render(Path(sys.argv[2]), sys.argv[3])
    else:
        sys.exit(__doc__)
