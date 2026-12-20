"""8-39 のモデル。39-fm-top.v と標本の 1 つずつまで同じ値を出す。
8-38 のモデル (38-ks-model.py) の声部の計算に、FM の音色を足す。

  python3 -I 39-fm-model.py check dump.txt        テストベンチの記録と突き合わせる
  python3 -I 39-fm-model.py wav out.wav 1 [on|off] 曲 1 を残響あり (既定) か無しで WAV に書く
"""
import importlib.util
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("ks_model", HERE / "38-ks-model.py")
ksm = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ksm)
wavem = ksm.wavem
chord, base, s16 = wavem.chord, wavem.base, wavem.s16
DEFAULTS = chord.DEFAULTS
TOP = HERE / "39-fm-top.v"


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
    fm = {int(t): (int(r), int(mi), int(d), int(h)) for t, r, mi, d, h in
          re.findall(r"4'd(\d+): fm_of = \{8'd(\d+), 16'd(\d+), +4'd(\d+), 1'b(\d)\};", text)}
    fm["default"] = tuple(int(x) for x in re.search(
        r"default: fm_of = \{8'd(\d+), 16'd(\d+), 4'd(\d+), 1'b(\d)\};", text).groups())
    return timbre, env, ks, gdamp, fm


class Top(wavem.Top):
    def __init__(self, p: dict) -> None:
        super().__init__(p)
        self.timbre, self.env, self.ks, self.gdamp, self.fm = read_functions()
        self.sines = [s16(w) for w in base.read_hex(HERE / "39-fm-sine.hex")]
        self.vpm = [0] * chord.NV
        self.vmi = [0] * chord.NV
        self.dly = base.read_hex(HERE / "38-ks-delay.hex")
        self.ksm = [0] * 2048
        self.kw = [0] * chord.NV
        self.kexc = [0] * chord.NV
        self.lfsr, self.kprev = 0xACE1, [0] * chord.NV

    def voices_step(self) -> None:
        p = self.p
        tmb = self.timbre.get(self.song, 0)
        ks = 6 <= tmb < 10
        fm = tmb >= 10
        r16, mi0, idec, half = self.fm.get(tmb, self.fm["default"])
        wtab = 0 if ks else tmb & 7               # Verilog は音色の番号の下 3 ビットで引く (FM では使わない値)
        atk, dec, sus, rel = self.env.get(tmb, self.env[0])
        g, soft = self.ks.get(tmb, self.ks["default"])
        acc = 0
        for v, vc in enumerate(self.voices):
            word = self.rom[vc.addr]
            ftw = self.ftws[vc.note]
            gate = self.state == self.PLAY and not vc.done and vc.note != 0 and vc.rem >= p["GAP"]
            # 波形の表 (8-37)
            idx = vc.phase >> 16
            wa = self.waves[wtab * 256 + idx]
            wd = self.waves[wtab * 256 + ((idx + 1) & 255)]
            frac = (vc.phase >> 8) & 255
            wave = s16(wa + (((wd - wa) * frac) >> 8))
            pw = (wave * vc.env.level) >> 16
            # 弦 (8-38)
            ln, a = self.dly[vc.note] >> 8, self.dly[vc.note] & 255
            xa = self.ksm[v * 512 + ((self.kw[v] - ln) & 511)]
            xb = self.ksm[v * 512 + ((self.kw[v] - ln - 1) & 511)]
            nz0 = s16(self.lfsr) >> 3
            burst = (nz0 + self.kprev[v]) >> 1 if soft else nz0
            kavg = s16((xa * (256 - a) + xb * a) >> 8)
            kfb = s16((kavg * (g if gate else self.gdamp)) >> 16)
            ky = burst if (vc.trig or self.kexc[v]) else kfb
            # FM (8-39)
            m = self.sines[self.vpm[v] >> 14]
            cph = (vc.phase + ((m * (self.vmi[v] >> 16)) >> 6)) & 0xFFFFFF
            c = self.sines[cph >> 14]
            fw = ((c * vc.env.level) >> 16) >> (4 if half else 3)
            vw = ky if ks else fw if fm else pw
            acc = s16(acc + (vw if v == 0 else vw >> 1))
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
                self.vmi[v] = mi0 << 16 if vc.trig else self.vmi[v] - (self.vmi[v] >> idec)   # 16.16
            # エンベロープと表の進み (8-36・8-37 と同じ)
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


chord.Top = Top

if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "check":
        chord.check(Path(sys.argv[2]))
    elif len(sys.argv) >= 4 and sys.argv[1] == "wav":
        chord.render(Path(sys.argv[2]), sys.argv[3], len(sys.argv) < 5 or sys.argv[4] != "off")
    else:
        sys.exit(__doc__)
