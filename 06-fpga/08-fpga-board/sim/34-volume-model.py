"""8-34 のモデル。34-volume-top.v と標本の 1 つずつまで同じ値を出す。8-33 のモデル (33-envelope-model.py) に S2 と音量を足す。

  python3 -I 34-volume-model.py check dump.txt     テストベンチの記録と突き合わせる
  python3 -I 34-volume-model.py wav out.wav 3 4     曲 3 を音量の段 4 (+12 dB) で WAV に書く (段は 0〜4、既定 2 = 0 dB)
"""
import importlib.util
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("envelope_model", HERE / "33-envelope-model.py")
base = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(base)

DEFAULTS = dict(base.DEFAULTS, LONG=100, SHOW=46875)
VOL0 = 2                                         # 電源を入れた直後の段 (0 dB)


class Top(base.Top):
    def __init__(self, p: dict) -> None:
        self.btn2 = self.hold = 0
        super().__init__(p)                      # 曲の始めの番地と速さは 8-33 の top.v から読む (8-34 も同じ)

    def reset(self) -> None:
        super().reset()
        self.vol, self.gain, self.show = VOL0, 4096, 0

    def step(self, s1: int, s2: int) -> int:
        p = self.p
        deb = self.dcnt == p["DEB"] - 1
        if deb and s2 and self.hold == p["LONG"] - 1:        # 1 秒押した: 始めに戻る
            self.reset()
            self.btn2, self.hold = 1, p["LONG"]
            return self.sample
        bump = deb and not s2 and self.btn2 and self.hold != p["LONG"]   # 短く押して離した
        vol, gain = self.vol, self.gain
        if deb:
            self.btn2 = s2
            self.hold = (self.hold if self.hold == p["LONG"] else self.hold + 1) if s2 else 0
        if bump:
            self.vol, self.show = (0 if vol == 4 else vol + 1), p["SHOW"]
        elif self.show:
            self.show -= 1
        target = 1024 << vol
        step = (target - gain) >> 8
        self.gain = gain + step if step else gain + (target > gain)
        quiet = super().step(s1, 0)                           # 8-33 の値 (エンベロープまで)。S2 は 8-33 の意味では使わない
        self.sample = (quiet * gain) >> 12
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
    peak = 0
    for i, got in enumerate(samples):
        s1, s2 = events.get(i, (s1, s2))
        want = top.step(s1, s2)
        if got != want:
            print(f"モデルと違う: 標本 {i} で Verilog {got}、モデル {want}")
            sys.exit(1)
        peak = max(peak, abs(got))
    print(f"モデルと突き合わせた標本 {len(samples)}、全部一致 (いちばん大きい値 {peak})")


def render(out: Path, which: str, vol: int) -> None:
    import wave
    top = Top(dict(DEFAULTS))
    data = bytearray()
    k = int(which) - 1
    top.reset()
    top.vol, top.gain = vol, 1024 << vol
    top.song, top.addr = k, top.start[k]
    while True:
        v = top.step(0, 0)
        data += (v * 2).to_bytes(2, "little", signed=True)   # 2 倍 (+6 dB) にして PC で聞きやすく
        if top.state == top.WAIT and top.rem < base.FS // 2:
            break
    with wave.open(str(out), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(base.FS)
        w.writeframes(bytes(data))
    print(f"{out}: {len(data) // 2 / base.FS:.1f} 秒")


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "check":
        check(Path(sys.argv[2]))
    elif len(sys.argv) >= 4 and sys.argv[1] == "wav":
        render(Path(sys.argv[2]), sys.argv[3], int(sys.argv[4]) if len(sys.argv) >= 5 else VOL0)
    else:
        sys.exit(__doc__)
