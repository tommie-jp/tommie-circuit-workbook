"""8-40 のモデル。40-grand-top.v と標本の 1 つずつまで同じ値を出す。
8-39 のモデル (39-fm-model.py) の声部を 8 つにし、曲 × 声部ごとの音栓 (オクターブと音量) を足す。

  python3 -I 40-grand-model.py check dump.txt        テストベンチの記録と突き合わせる
  python3 -I 40-grand-model.py wav out.wav 2 [on|off] 曲 2 を残響あり (既定) か無しで WAV に書く
  python3 -I 40-grand-model.py peak 2 [3 ...]        曲ごとに、音量の段ごとの一番大きい値と飽和した標本の数を出す
"""
import importlib.util
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("fm_model", HERE / "39-fm-model.py")
fmm = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(fmm)
chord, base, s16 = fmm.chord, fmm.base, fmm.s16
TOP = HERE / "40-grand-top.v"
fmm.TOP = TOP                              # 音色の関数は 39 の top.v から読む (中身は 8-39 と同じ)
NV = 8


def read_starts() -> dict[tuple[int, int], int]:
    text = (HERE / "40-grand-starts.vh").read_text(encoding="utf-8")
    starts = {(int(s), int(v)): int(a, 16)
              for s, v, a in re.findall(r"\{4'd(\d+), 3'd(\d+)\}: start_of = 12'h(\w+)", text)}
    m = re.search(r"default: start_of = 12'h(\w+);", text)
    if not starts or m is None:
        sys.exit("40-grand-starts.vh が読めない (40-grand-gen.py で書き直す)")
    empty = int(m.group(1), 16)
    return {(s, v): starts.get((s, v), empty) for s in range(15) for v in range(NV)}


def read_stops() -> dict[tuple[int, int], tuple[int, int]]:
    """40-grand-top.v の stop_of (曲 × 声部の例外) と stop_by_v (声部ごとの既定) を読む"""
    text = re.sub(r"//.*", "", TOP.read_text(encoding="utf-8"))   # コメントの中の同じ形の字に合わせない
    stops = {(int(s), int(v)): (int(o), int(sh)) for s, v, o, sh in
             re.findall(r"\{4'd(\d+), 3'd(\d+)\}: stop_of = \{2'd(\d), 2'd(\d)\};", text)}
    by_v = {int(v): (int(o), int(sh)) for v, o, sh in
            re.findall(r"3'd(\d): stop_by_v = \{2'd(\d), 2'd(\d)\};", text)}
    m = re.search(r"default: stop_by_v = \{2'd(\d), 2'd(\d)\};", text)
    if not stops or len(by_v) != NV - 1 or m is None or "default: stop_of = stop_by_v(v);" not in text:
        sys.exit("40-grand-top.v の stop_of・stop_by_v が読めない (書き方を変えたら read_stops も直す)")
    by_v[NV - 1] = (int(m.group(1)), int(m.group(2)))
    return {(s, v): stops.get((s, v), by_v[v]) for s in range(15) for v in range(NV)}


def shifted(ftw: int, octave: int) -> int:
    """音栓のオクターブで FTW をずらす (3 = 1 オクターブ下、ほかは 2^octave 倍。24 ビットで切る)"""
    return ftw >> 1 if octave == 3 else (ftw << octave) & 0xFFFFFF


class Top(fmm.Top):
    def __init__(self, p: dict) -> None:
        super().__init__(p)
        self.rom = base.read_hex(HERE / "40-grand-songs.hex")
        if len(self.rom) > 4096:
            sys.exit(f"40-grand-songs.hex が 4096 語 (番地 12 ビット) を超えた ({len(self.rom)})")
        self.rom += [0] * (4096 - len(self.rom))
        self.starts = read_starts()
        self.stops = read_stops()
        self.voices = [chord.Voice(self.starts[(0, v)]) for v in range(NV)]
        self.vpm, self.vmi = [0] * NV, [0] * NV
        self.ksm = [0] * 4096
        self.kw, self.kexc, self.kprev = [0] * NV, [0] * NV, [0] * NV

    def reset(self) -> None:
        """8-36 と同じ。ただし音量は -12 dB (段 0) から始める (8 声部は大きいので)"""
        super().reset()
        self.vol, self.gain = 0, 1024

    def tick(self, s1: int, s2: int) -> None:
        """8-36 と同じ。ただし dry は 16 ビットに切り詰めず飽和させる (8 声部の和は +12 dB で 16 ビットを超える)"""
        mix, gain = self.mix, self.gain
        super().tick(s1, s2)
        if not self.vclr:                                      # S2 の長押しでは 8-36 のとおり dry = 0
            self.dry = max(-32768, min(32767, (mix * gain) >> 12))

    def voices_step(self) -> None:
        """8-39 の voices_step と同じ。違うのは、FTW を音栓のオクターブでずらし、声部の値を音栓の音量で割る所だけ"""
        p = self.p
        tmb = self.timbre.get(self.song, 0)
        ks = 6 <= tmb < 10
        fm = tmb >= 10
        r16, mi0, idec, half = self.fm.get(tmb, self.fm["default"])
        wtab = 0 if ks else tmb & 7
        atk, dec, sus, rel = self.env.get(tmb, self.env[0])
        g, soft = self.ks.get(tmb, self.ks["default"])
        acc = 0
        for v, vc in enumerate(self.voices):
            octave, sh = self.stops[(self.song, v)]
            word = self.rom[vc.addr]
            ftw = shifted(self.ftws[vc.note], octave)
            gate = self.state == self.PLAY and not vc.done and vc.note != 0 and vc.rem >= p["GAP"]
            idx = vc.phase >> 16
            wa = self.waves[wtab * 256 + idx]
            wd = self.waves[wtab * 256 + ((idx + 1) & 255)]
            frac = (vc.phase >> 8) & 255
            wave = s16(wa + (((wd - wa) * frac) >> 8))
            pw = (wave * vc.env.level) >> 16
            knote = min(vc.note + (12 if octave == 1 else 24 if octave == 2 else 0), 63)   # 弦は輪の長さの表を引く番号をずらす
            ln, a = self.dly[knote] >> 8, self.dly[knote] & 255
            xa = self.ksm[v * 512 + ((self.kw[v] - ln) & 511)]
            xb = self.ksm[v * 512 + ((self.kw[v] - ln - 1) & 511)]
            nz0 = s16(self.lfsr) >> 3
            burst = (nz0 + self.kprev[v]) >> 1 if soft else nz0
            kavg = s16((xa * (256 - a) + xb * a) >> 8)
            kfb = s16((kavg * (g if gate else self.gdamp)) >> 16)
            ky = burst if (vc.trig or self.kexc[v]) else kfb
            m = self.sines[self.vpm[v] >> 14]
            cph = (vc.phase + ((m * (self.vmi[v] >> 16)) >> 6)) & 0xFFFFFF
            c = self.sines[cph >> 14]
            fw = ((c * vc.env.level) >> 16) >> (4 if half else 3)
            vw = ky if ks else fw if fm else pw
            acc = s16(acc + (vw >> sh))
            if ks:
                self.ksm[v * 512 + self.kw[v]] = ky
            self.kw[v] = (self.kw[v] + 1) & 511
            self.kexc[v] = 0 if self.vclr else (ln - 1) & 511 if vc.trig else max(self.kexc[v] - 1, 0)
            self.kprev[v] = nz0
            self.lfsr = (self.lfsr >> 1) ^ (0xB400 if self.lfsr & 1 else 0)
            if self.vclr:
                self.vpm[v], self.vmi[v] = 0, 0
            else:
                self.vpm[v] = (self.vpm[v] + (((ftw * r16) >> 4) & 0xFFFFFF)) & 0xFFFFFF
                self.vmi[v] = mi0 << 16 if vc.trig else self.vmi[v] - (self.vmi[v] >> idec)
            if self.vclr:
                vc.phase, vc.env = 0, base.Envelope()
            else:
                vc.phase = (vc.phase + ftw) & 0xFFFFFF
                vc.env.step(bool(vc.trig), gate, atk, dec, sus, rel)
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


def peak(songs: list[int]) -> None:
    """曲ごとに、音量の段 (0〜4 = -12〜+12 dB) で一番大きい値と飽和した標本の数を出す (残響あり)"""
    for k in (s - 1 for s in songs):
        row = []
        for vol in range(5):
            top = Top(dict(chord.DEFAULTS))
            top.song, top.vol, top.gain = k, vol, 1024 << vol
            for v, vc in enumerate(top.voices):
                vc.addr = top.starts[(k, v)]
            big = 0
            while top.state != top.WAIT:
                big = max(big, abs(top.step(0, 0)))
            row.append(f"{big:6d} ({top.nsat})")
        print(f"曲 {k + 1:2d}: " + "  ".join(row))


chord.Top = Top

if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "check":
        chord.check(Path(sys.argv[2]))
    elif len(sys.argv) >= 4 and sys.argv[1] == "wav":
        chord.render(Path(sys.argv[2]), sys.argv[3], len(sys.argv) < 5 or sys.argv[4] != "off")
    elif len(sys.argv) >= 3 and sys.argv[1] == "peak":
        peak([int(s) for s in sys.argv[2:]])
    else:
        sys.exit(__doc__)
