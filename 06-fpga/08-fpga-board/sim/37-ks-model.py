"""8-37 のモデル。37-ks-top.v と標本の 1 つずつまで同じ値を出す。
8-36 のモデル (36-wave-model.py) の声部の計算に、弦 (Karplus-Strong) の音色を足す。

  python3 -I 37-ks-model.py check dump.txt        テストベンチの記録と突き合わせる
  python3 -I 37-ks-model.py wav out.wav 4 [on|off] 曲 4 を残響あり (既定) か無しで WAV に書く
  python3 -I 37-ks-model.py pitch                  弦の音色で 1 音ずつ鳴らし、出た音の高さのずれ (セント) を測る
"""
import importlib.util
import math
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("wave_model", HERE / "36-wave-model.py")
wavem = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(wavem)
chord, base, s16 = wavem.chord, wavem.base, wavem.s16
DEFAULTS = chord.DEFAULTS
TOP = HERE / "37-ks-top.v"


def read_functions():
    text = TOP.read_text(encoding="utf-8")
    timbre = {int(s): int(t) for s, t in re.findall(r"4'd(\d+): +timbre_of = 4'd(\d+);", text)}
    env = {int(t): tuple(int(x) for x in v)
           for t, *v in re.findall(r"4'd(\d+): env_of = \{16'd(\d+), +4'd(\d+), 16'd(\d+), 4'd(\d+)\};", text)}
    env[0] = tuple(int(x) for x in re.search(
        r"default: env_of = \{16'd(\d+), 4'd(\d+), 16'd(\d+), 4'd(\d+)\};", text).groups())
    ks = {int(t): (int(g), int(sf)) for t, g, sf in re.findall(r"4'd(\d+): ks_of = \{16'd(\d+), 1'b(\d)\};", text)}
    ks["default"] = tuple(int(x) for x in re.search(r"default: ks_of = \{16'd(\d+), 1'b(\d)\};", text).groups())
    gdamp = int(re.search(r"GDAMP = 16'd(\d+);", text).group(1))
    return timbre, env, ks, gdamp


class Top(wavem.Top):
    def __init__(self, p: dict) -> None:
        super().__init__(p)
        self.timbre, self.env, self.ks, self.gdamp = read_functions()
        self.dly = base.read_hex(HERE / "37-ks-delay.hex")
        self.ksm = [0] * 2048
        self.kw = [0] * chord.NV
        self.kexc = [0] * chord.NV
        self.lfsr, self.kprev = 0xACE1, [0] * chord.NV

    def voices_step(self) -> None:
        p = self.p
        tmb = self.timbre.get(self.song, 0)
        ks = tmb >= 6
        wtab = 0 if ks else tmb
        atk, dec, sus, rel = self.env.get(tmb, self.env[0])
        g, soft = self.ks.get(tmb, self.ks["default"])
        acc = 0
        for v, vc in enumerate(self.voices):
            word = self.rom[vc.addr]
            ftw = self.ftws[vc.note]
            gate = self.state == self.PLAY and not vc.done and vc.note != 0 and vc.rem >= p["GAP"]
            # 波形の表 (8-36)
            idx = vc.phase >> 16
            wa = self.waves[wtab * 256 + idx]
            wd = self.waves[wtab * 256 + ((idx + 1) & 255)]
            frac = (vc.phase >> 8) & 255
            wave = s16(wa + (((wd - wa) * frac) >> 8))
            pw = (wave * vc.env.level) >> 16
            # 弦 (8-37)
            ln, a = self.dly[vc.note] >> 8, self.dly[vc.note] & 255
            xa = self.ksm[v * 512 + ((self.kw[v] - ln) & 511)]
            xb = self.ksm[v * 512 + ((self.kw[v] - ln - 1) & 511)]
            nz0 = s16(self.lfsr) >> 3
            burst = (nz0 + self.kprev[v]) >> 1 if soft else nz0
            kavg = s16((xa * (256 - a) + xb * a) >> 8)
            kfb = s16((kavg * (g if gate else self.gdamp)) >> 16)
            ky = burst if (vc.trig or self.kexc[v]) else kfb
            vw = ky if ks else pw
            acc = s16(acc + (vw if v == 0 else vw >> 1))
            if ks:
                self.ksm[v * 512 + self.kw[v]] = ky
            self.kw[v] = (self.kw[v] + 1) & 511
            self.kexc[v] = 0 if self.vclr else (ln - 1) & 511 if vc.trig else max(self.kexc[v] - 1, 0)
            self.kprev[v] = nz0
            self.lfsr = (self.lfsr >> 1) ^ (0xB400 if self.lfsr & 1 else 0)
            # エンベロープと表の進み (8-35・8-36 と同じ)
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


def pitch() -> None:
    """弦の輪だけを取り出して 1 音ずつ鳴らし、スペクトルの山 (2^20 点の FFT。0.045 Hz 刻み) から音の高さを測る (g = ギター)"""
    import numpy as np
    top = Top(dict(DEFAULTS))
    g, soft = top.ks[6]
    worst = 0.0
    rows = []
    for note in range(1, 64):
        ln, a = top.dly[note] >> 8, top.dly[note] & 255
        ring = [0] * 512
        w, lfsr, prevn, out = 0, 0xACE1, 0, []
        for n in range(12000):
            nz0 = s16(lfsr) >> 3
            burst = (nz0 + prevn) >> 1
            xa, xb = ring[(w - ln) & 511], ring[(w - ln - 1) & 511]
            y = burst if n < ln else s16((s16((xa * (256 - a) + xb * a) >> 8) * g) >> 16)
            ring[w] = y
            out.append(y)
            w, prevn = (w + 1) & 511, nz0
            lfsr = (lfsr >> 1) ^ (0xB400 if lfsr & 1 else 0)
        x = np.array(out[2000:], float)
        x -= x.mean()
        spec = np.abs(np.fft.rfft(x * np.hanning(len(x)), 1 << 20))
        f_want = 440 * 2 ** ((note + 47 - 69) / 12)
        lo, hi = int(f_want * 0.9 * (1 << 20) / base.FS), int(f_want * 1.1 * (1 << 20) / base.FS)
        k = lo + int(np.argmax(spec[lo:hi]))
        f_got = k * base.FS / (1 << 20)
        cents = 1200 * math.log2(f_got / f_want)
        worst = max(worst, abs(cents))
        rows.append(f"  音の番号 {note:2d}: {f_want:8.2f} Hz → {f_got:8.2f} Hz ({cents:+5.1f} セント)")
    print("\n".join(rows[::6]))
    print(f"いちばん大きいずれ {worst:.1f} セント (音の番号 1〜63)")


chord.Top = Top

if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "check":
        chord.check(Path(sys.argv[2]))
    elif len(sys.argv) >= 4 and sys.argv[1] == "wav":
        chord.render(Path(sys.argv[2]), sys.argv[3], len(sys.argv) < 5 or sys.argv[4] != "off")
    elif len(sys.argv) >= 2 and sys.argv[1] == "pitch":
        pitch()
    else:
        sys.exit(__doc__)
