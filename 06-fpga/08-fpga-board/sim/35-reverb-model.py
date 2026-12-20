"""8-35 のモデル。35-reverb-top.v と標本の 1 つずつまで同じ値を出す。8-34 のモデル (34-volume-model.py) に、
S1 の長押し・残響の輪 2 本・飽和を足す。

  python3 -I 35-reverb-model.py check dump.txt        テストベンチの記録と突き合わせる
  python3 -I 35-reverb-model.py wav out.wav 3 [on|off] 曲 3 を残響あり (既定) か無しで WAV に書く
"""
import importlib.util
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("volume_model", HERE / "34-volume-model.py")
vol = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(vol)
base = vol.base

DEFAULTS = dict(vol.DEFAULTS, N1=1531, N2=1999, BOOST=0)


def wrap16(v: int) -> int:
    return (v + 0x8000) % 0x10000 - 0x8000


class Top(vol.Top):
    def __init__(self, p: dict) -> None:
        self.c1, self.c2 = [0] * 2048, [0] * 2048
        self.p1 = self.p2 = 0
        self.nsat = 0
        super().__init__(p)

    def reset(self) -> None:
        super().reset()
        self.hold1, self.rev, self.dry = 0, 1, 0

    def comb(self) -> int:
        """残響の輪を 1 標本進め、飽和させた出力を返す (Verilog では tick ごとに必ず動く)"""
        p = self.p
        r1, r2 = self.c1[self.p1], self.c2[self.p2]
        y1 = wrap16((self.dry >> 2) + ((r1 * 5) >> 3))
        y2 = wrap16((self.dry >> 2) + ((r2 * 5) >> 3))
        wet = (r1 + r2) >> 1
        mix = (self.dry + (wet if self.rev else 0)) << p["BOOST"]
        out = max(-32768, min(32767, mix))
        self.nsat += out != mix
        self.c1[self.p1], self.c2[self.p2] = y1, y2
        self.p1 = 0 if self.p1 == p["N1"] - 1 else self.p1 + 1
        self.p2 = 0 if self.p2 == p["N2"] - 1 else self.p2 + 1
        return out

    def step(self, s1: int, s2: int) -> int:
        p = self.p
        deb = self.dcnt == p["DEB"] - 1
        out = self.comb()
        if deb and s2 and self.hold == p["LONG"] - 1:        # S2 を 1 秒: 8-34 と同じく始めに戻る
            super().step(0, s2)
            self.sample = 0
            return self.sample
        short1 = deb and not s1 and self.btn and self.hold1 != p["LONG"]
        long1 = deb and s1 and self.hold1 == p["LONG"] - 1
        btn, hold1 = self.btn, self.hold1
        self.dry = super().step(0, s2)                        # 8-34 の値。S1 は 8-34 の意味では使わない
        self.press = int(short1)
        self.btn = s1 if deb else btn
        if deb:
            self.hold1 = (hold1 if hold1 == p["LONG"] else hold1 + 1) if s1 else 0
        if long1:
            self.rev ^= 1
        self.sample = out
        return out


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
    print(f"モデルと突き合わせた標本 {len(samples)}、全部一致 (いちばん大きい値 {peak}、飽和させた標本 {top.nsat})")


def render(out: Path, which: str, rev: bool) -> None:
    import wave
    top = Top(dict(DEFAULTS))
    data = bytearray()
    k = int(which) - 1
    top.rev = int(rev)
    top.song, top.addr = k, top.start[k]
    tail = 0
    while tail < base.FS:                                     # 曲の終わりから 1 秒 (残響の尾) まで
        v = top.step(0, 0)
        data += (v * 4).to_bytes(2, "little", signed=True)   # 4 倍 (+12 dB) にして PC で聞きやすく
        if top.state == top.WAIT:
            tail += 1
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
        render(Path(sys.argv[2]), sys.argv[3], len(sys.argv) < 5 or sys.argv[4] != "off")
    else:
        sys.exit(__doc__)
