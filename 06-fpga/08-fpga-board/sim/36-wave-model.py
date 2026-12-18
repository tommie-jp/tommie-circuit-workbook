"""8-36 のモデル。36-wave-top.v と標本の 1 つずつまで同じ値を出す。
8-35 のモデル (35-chord-model.py) の声部の計算を、波形の表の線形補間と、音色ごとのエンベロープに替える。

  python3 -I 36-wave-model.py check dump.txt        テストベンチの記録と突き合わせる
  python3 -I 36-wave-model.py wav out.wav 2 [on|off] 曲 2 を残響あり (既定) か無しで WAV に書く
"""
import importlib.util
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("chord_model", HERE / "35-chord-model.py")
chord = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(chord)
base = chord.base
DEFAULTS = chord.DEFAULTS


def read_functions() -> tuple[dict[int, int], dict[int, tuple[int, int, int, int]]]:
    """36-wave-top.v の timbre_of と env_of の表を読む"""
    text = (HERE / "36-wave-top.v").read_text(encoding="utf-8")
    timbre = {int(s): int(t) for s, t in re.findall(r"4'd(\d+): +timbre_of = 3'd(\d+);", text)}
    env = {int(t): tuple(int(x) for x in v)
           for t, *v in re.findall(r"3'd(\d+): env_of = \{16'd(\d+), +4'd(\d+), 16'd(\d+), 4'd(\d+)\};", text)}
    d = re.search(r"default: env_of = \{16'd(\d+), 4'd(\d+), 16'd(\d+), 4'd(\d+)\};", text)
    env[0] = tuple(int(x) for x in d.groups())
    return timbre, env


def s16(v: int) -> int:
    return (v + 0x8000) % 0x10000 - 0x8000


class Top(chord.Top):
    def __init__(self, p: dict) -> None:
        self.waves = [s16(w) for w in base.read_hex(HERE / "36-wave-tables.hex")]
        self.timbre, self.env = read_functions()
        super().__init__(p)

    def voices_step(self) -> None:
        p = self.p
        tmb = self.timbre.get(self.song, 0)
        atk, dec, sus, rel = self.env.get(tmb, self.env[0])
        acc = 0
        for v, vc in enumerate(self.voices):
            word = self.rom[vc.addr]
            ftw = self.ftws[vc.note]
            gate = self.state == self.PLAY and not vc.done and vc.note != 0 and vc.rem >= p["GAP"]
            idx = vc.phase >> 16
            wa = self.waves[tmb * 256 + idx]
            wd = self.waves[tmb * 256 + ((idx + 1) & 255)]
            frac = (vc.phase >> 8) & 255
            wave = s16(wa + (((wd - wa) * frac) >> 8))
            vs = (wave * vc.env.level) >> 16
            acc = s16(acc + (vs if v == 0 else vs >> 1))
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


chord.Top = Top                                  # check と render は 8-35 の物を、この Top で使う

if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "check":
        chord.check(Path(sys.argv[2]))
    elif len(sys.argv) >= 4 and sys.argv[1] == "wav":
        chord.render(Path(sys.argv[2]), sys.argv[3], len(sys.argv) < 5 or sys.argv[4] != "off")
    else:
        sys.exit(__doc__)
