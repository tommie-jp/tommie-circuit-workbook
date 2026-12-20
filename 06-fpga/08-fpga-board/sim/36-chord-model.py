"""8-36 のモデル。36-chord-top.v と標本の 1 つずつまで同じ値を出す。
エンベロープと表の読み方は 8-33 のモデル (33-envelope-model.py) を使う。ボタン・音量・残響・飽和は 8-35 と同じ計算。

  python3 -I 36-chord-model.py check dump.txt        テストベンチの記録と突き合わせる
  python3 -I 36-chord-model.py wav out.wav 3 [on|off] 曲 3 を残響あり (既定) か無しで WAV に書く
"""
import importlib.util
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("envelope_model", HERE / "33-envelope-model.py")
base = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(base)

NV = 4
DEFAULTS = dict(base.DEFAULTS, LONG=100, SHOW=46875, N1=1531, N2=1999, BOOST=0)


def s16(v: int) -> int:
    return (v + 0x8000) % 0x10000 - 0x8000


def read_starts() -> dict[tuple[int, int], int]:
    text = (HERE / "36-chord-starts.vh").read_text(encoding="utf-8")
    starts = {(int(s), int(v)): int(a, 16)
              for s, v, a in re.findall(r"\{4'd(\d+), 2'd(\d+)\}: start_of = 11'h(\w+)", text)}
    return starts


class Voice:
    def __init__(self, addr: int) -> None:
        self.addr, self.note, self.rem, self.trig, self.done, self.phase = addr, 0, 0, 0, 0, 0
        self.env = base.Envelope()


class Top:
    PLAY, WAIT = 0, 1

    def __init__(self, p: dict) -> None:
        self.p = p
        self.rom = base.read_hex(HERE / "36-chord-songs.hex")
        self.rom += [0] * (2048 - len(self.rom))
        self.ftws = base.read_hex(HERE / "33-envelope-ftw.hex")
        self.starts = read_starts()
        self.sixteenth = [v // p["SCALE"] for v in base.read_cases("sixteenth_of")]
        self.nsong = len(self.sixteenth)
        self.c1, self.c2 = [0] * 2048, [0] * 2048
        self.p1 = self.p2 = 0
        self.nsat = 0
        self.b_btn2 = self.hold = 0
        self.reset()
        self.voices = [Voice(self.starts[(0, v)]) for v in range(NV)]
        self.restart = self.vclr = 0

    def reset(self) -> None:
        self.dcnt = self.btn = self.press = self.hold1 = 0
        self.song, self.state, self.wcnt = 0, self.PLAY, 0
        self.vol, self.gain, self.show, self.rev = 2, 4096, 0, 1
        self.dry = self.sample = self.mix = 0

    # ---- 8-35 と同じ: 残響と飽和 (tick ごとに必ず動く) ----
    def comb(self) -> int:
        p = self.p
        r1, r2 = self.c1[self.p1], self.c2[self.p2]
        y1 = s16((self.dry >> 2) + ((r1 * 5) >> 3))
        y2 = s16((self.dry >> 2) + ((r2 * 5) >> 3))
        wet = (r1 + r2) >> 1
        mix = (self.dry + (wet if self.rev else 0)) << p["BOOST"]
        out = max(-32768, min(32767, mix))
        self.nsat += out != mix
        self.c1[self.p1], self.c2[self.p2] = y1, y2
        self.p1 = 0 if self.p1 == p["N1"] - 1 else self.p1 + 1
        self.p2 = 0 if self.p2 == p["N2"] - 1 else self.p2 + 1
        return out

    def tick(self, s1: int, s2: int) -> None:
        """tick のクロックの計算 (ボタン・音量・曲の切り替え・出力)"""
        p = self.p
        deb = self.dcnt == p["DEB"] - 1
        out = self.comb()
        if deb and s2 and self.hold == p["LONG"] - 1:        # S2 を 1 秒: 始めに戻る
            self.reset()
            self.restart, self.vclr = 1, 1
            self.b_btn2, self.hold = 1, p["LONG"]
            return
        short1 = deb and not s1 and self.btn and self.hold1 != p["LONG"]
        long1 = deb and s1 and self.hold1 == p["LONG"] - 1
        bump = deb and not s2 and self.b_btn2 and self.hold != p["LONG"]
        press, vol, gain = self.press, self.vol, self.gain
        self.press = int(short1)
        if long1:
            self.rev ^= 1
        if deb:
            self.dcnt = 0
            self.hold1 = (self.hold1 if self.hold1 == p["LONG"] else self.hold1 + 1) if s1 else 0
            self.btn = s1
            self.hold = (self.hold if self.hold == p["LONG"] else self.hold + 1) if s2 else 0
            self.b_btn2 = s2
        else:
            self.dcnt += 1
        if bump:
            self.vol, self.show = (0 if vol == 4 else vol + 1), p["SHOW"]
        elif self.show:
            self.show -= 1
        target = 1024 << vol
        step = (target - gain) >> 8
        self.gain = gain + step if step else gain + (target > gain)

        restart = self.restart
        self.vclr = self.restart = 0
        nxt = 0 if self.song == self.nsong - 1 else self.song + 1
        if press:
            self.song, self.state, self.restart = nxt, self.PLAY, 1
        elif self.state == self.WAIT:
            if self.wcnt:
                self.wcnt -= 1
            else:
                self.song, self.state, self.restart = nxt, self.PLAY, 1
        elif self.voices[0].done and not restart:
            self.state, self.wcnt = self.WAIT, p["PAUSE"] - 1

        self.dry = s16((self.mix * gain) >> 12)
        self.sample = out

    def voices_step(self) -> None:
        """tick の後の 8 クロックの計算 (4 声部を順に)"""
        p = self.p
        acc = 0
        for v, vc in enumerate(self.voices):
            word = self.rom[vc.addr]
            ftw = self.ftws[vc.note]
            gate = self.state == self.PLAY and not vc.done and vc.note != 0 and vc.rem >= p["GAP"]
            wv = 2048 if vc.phase >> 23 else -2048
            vs = (wv * vc.env.level) >> 16
            acc = s16(acc + (vs if v == 0 else vs >> 1))
            if self.vclr:
                vc.phase, vc.env = 0, base.Envelope()
            else:
                vc.phase = (vc.phase + ftw) & 0xFFFFFF
                vc.env.step(bool(vc.trig), gate, p["ATK"], p["DEC"], p["SUS"], p["REL"])
            vc.trig = 0
            if self.restart:
                vc.addr, vc.rem, vc.note, vc.done = self.starts[(self.song, v)], 0, 0, 0
            elif vc.done:
                pass
            elif vc.rem:
                vc.rem -= 1
            elif word == 0:
                vc.done, vc.note = 1, 0
            else:
                vc.note = word >> 6
                vc.rem = (word & 63) * self.sixteenth[self.song] - 1
                vc.addr += 1
                vc.trig = int(vc.note != 0)
        self.mix = acc

    def step(self, s1: int, s2: int) -> int:
        self.tick(s1, s2)
        self.voices_step()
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
    print(f"モデルと突き合わせた標本 {len(samples)}、全部一致 (いちばん大きい値 {peak}、飽和させた標本 {top.nsat})")


def render(out: Path, which: str, rev: bool) -> None:
    import wave
    top = Top(dict(DEFAULTS))
    k = int(which) - 1
    top.rev = int(rev)
    top.song = k
    for v, vc in enumerate(top.voices):
        vc.addr = top.starts[(k, v)]
    data = bytearray()
    tail = 0
    while tail < base.FS:                                     # 曲の終わりから 1 秒 (残響の尾) まで
        v = top.step(0, 0)
        data += max(-32768, min(32767, v * 4)).to_bytes(2, "little", signed=True)   # 4 倍 (+12 dB) にして PC で聞きやすく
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
