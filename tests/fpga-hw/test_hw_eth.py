"""10BASE-T の線の波形を作る・読む部品 (hw_eth.py) をボード無しで確かめる。python3 -I tests/fpga-hw/test_hw_eth.py"""
import contextlib
import io
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402
import hw_eth as eth  # noqa: E402
import hw_wave as wave  # noqa: E402
import run  # noqa: E402

BODY = bytes(range(60))


def pins(level, start=0):
    """受信の線の波形から、送信のピン 2 本の波形を作る。フレームの外 (線が 0 で動かない所) は両方 0"""
    end = len(level) - level[::-1].index(1)
    return [(0, 0) if not start <= n < end else (v, 1 - v) for n, v in enumerate(level)]


class EthTest(unittest.TestCase):
    def test_first_bits_on_the_wire_are_preamble(self):
        # 0x55 は下の桁から 1・0・1・0。1 は L→H、0 は H→L で、半ビットは 3 クロック
        self.assertEqual(eth.frame_wave(BODY)[:12], [0] * 3 + [1] * 3 + [1] * 3 + [0] * 3)

    def test_wave_length(self):
        self.assertEqual(len(eth.frame_wave(BODY)), (8 + 60 + 4) * 48 + eth.TP_IDL)

    def test_round_trip(self):
        found, pulses = eth.read_tx(pins(eth.frame_wave(BODY) + [0] * 50))
        self.assertEqual([(f.raw, f.start, f.end) for f in found], [(eth.with_fcs(BODY), 0, 72 * 48 + eth.TP_IDL)])
        self.assertEqual(pulses, 0)

    def test_link_pulse_is_counted_apart(self):
        self.assertEqual(eth.read_tx([(1, 0)] * 6 + [(0, 0)] * 20), ([], 1))

    def test_link_pulse_of_wrong_width_is_not_a_link_pulse(self):
        for width in (2, 5, 7, 12):
            found, pulses = eth.read_tx([(1, 0)] * width + [(0, 0)] * 20)
            self.assertEqual(([f.raw for f in found], pulses), ([None], 0))

    def test_bad_wave_is_not_a_frame(self):
        good = pins(eth.frame_wave(BODY) + [0] * 50)
        for bad in ([*good[:700], (1, 1), *good[701:]],             # 両方 1
                    good[:700] + good[701:],                        # 半ビットが 1 クロック短い
                    good[:3000] + [(0, 0)] * 50):                   # 途中で切れた
            self.assertIsNone(eth.read_tx(bad)[0][0].raw)

    def test_fcs_can_be_damaged(self):
        good, bad = eth.with_fcs(BODY), eth.with_fcs(BODY, is_good=False)
        self.assertEqual((len(good), good[:-1]), (len(bad), bad[:-1]))
        self.assertNotEqual(good, bad)

    def test_speed_stretches_the_wave(self):
        self.assertAlmostEqual(len(eth.frame_wave(BODY, 1.01)), len(eth.frame_wave(BODY)) / 1.01, delta=1)


class Case16_5Test(unittest.TestCase):
    """判定 (judge) が、間違った返事を見逃さないか"""

    def setUp(self):
        self.case = run.load_cases()["16-5"]

    def judge(self, scenario, records):
        board = hw.Board(None, "16-5", 0)
        self.case.judge(board, scenario, records)
        return all(r["ok"] for r in board.results)

    def records(self, scenario, reply, gap=603):
        """本文どおりの返事が来たときの記録を、回路を使わずに作る"""
        wave = [(1, 0)] * 6 + [(0, 0)] * (scenario.ends[-1] + gap - 6)
        wave += pins(eth.frame_wave(reply))
        wave += [(0, 0)] * (self.case.DEPTH - len(wave))
        return [{"tx_p": p, "tx_m": m} for p, m in wave]

    def test_right_reply_passes_and_wrong_ones_fail(self):
        for scenario in self.case.SCENARIOS:
            with self.subTest(scenario.name):
                want = scenario.reply
                self.assertTrue(self.judge(scenario, self.records(scenario, want)))
                self.assertFalse(self.judge(scenario, self.records(scenario, want[:40] + b"\xee" + want[41:])))
                self.assertFalse(self.judge(scenario, self.records(scenario, want, gap=500)))
                silent = [{"tx_p": 0, "tx_m": 0}] * self.case.DEPTH
                self.assertFalse(self.judge(scenario, silent))

    def test_article_ping_needs_no_carry_but_ours_does(self):
        self.assertTrue(self.case.icmp_checksum(self.case.CARRY_PING) + 0x0800 > 0xFFFF)
        self.assertFalse(self.case.icmp_checksum(self.case.frames.FRAMES["ping"]) + 0x0800 > 0xFFFF)

    @unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
    def test_circuit_passes_and_broken_circuit_fails(self):
        case = self.case
        name, old, new = case.BREAK
        with tempfile.TemporaryDirectory() as tmp:
            bad = os.path.join(tmp, "bad.v")
            with open(os.path.join(hw.ROOT, name)) as f, open(bad, "w") as g:
                g.write(f.read().replace(old, new))
            broken = [bad if v == name else v for v in case.VERILOG]
            for verilog, expected in ((case.VERILOG, [True] * 5), (broken, [False, True, True, True, True])):
                got = []
                for scene in case.SCENARIOS:
                    rows = wave.simulate(verilog, scene.stim, case.STIM_BITS, wave.width(case.SIGNALS), case.DEPTH)
                    self.assertFalse(any("x" in r for r in rows[4:]))
                    got.append(self.judge(scene, wave.to_fields([int(r.replace("x", "0"), 2) for r in rows], case.SIGNALS)))
                self.assertEqual(got, expected)


class Case16_5ClkTest(unittest.TestCase):
    """別の水晶の相手 (16-5-clk)。回路の中の期待値・数え方・判定をボード無しで見る"""
    SIM_HALF_NS = (8.333, 8.3322, 8.251, 8.418)          # 相手の半周期。同じ・100 ppm 速い・1 % 速い・1 % 遅い

    def setUp(self):
        cases = run.load_cases()
        self.case, self.base = cases["16-5-clk"], cases["16-5"]

    def test_words_in_the_circuit_are_the_frames_built_in_python(self):
        with open(os.path.join(hw.ROOT, self.case.VERILOG[0])) as f:
            words = dict(re.findall(r"assign (p\wng_\w) = 688'h([0-9a-f]+);", f.read()))
        base = self.base
        frames = {"ping_a": base.PING, "ping_b": base.CARRY_PING, "pong_a": base.PONG,
                  "pong_b": base.ping(0, base.frames.PING_DATA, base.CARRY_SEQ)}
        self.assertEqual({k: int(v, 16).to_bytes(86, "little") for k, v in words.items()},
                         {k: eth.PREAMBLE + eth.with_fcs(v) for k, v in frames.items()})

    def rows(self, **changes):
        """60 MHz より 5 ppm 遅い相手が 20 秒送り、全部が正しかったときの、最初と最後の行"""
        good = {"ok": 93750, "silent": 0, "ignored": 31250, "wrong": 0, "stamp": 1_200_006_000, "odd": 9}
        first = {**dict.fromkeys(good, 2**32 - 5), "gapmin": 600, "gapmax": 603}         # 数は 32 ビットで一周する
        last = {**first, **{k: (first[k] + v) % 2**32 for k, v in good.items()}}
        return [first, {**last, **{k: (last[k] + v if k in good else v) for k, v in changes.items()}}]

    def passes(self, rows, khz=60_000):
        board = hw.Board(None, "16-5-clk", 0)
        self.case.judge(board, khz, rows)
        return all(r["ok"] for r in board.results)

    def test_one_lost_or_wrong_reply_fails(self):
        self.assertTrue(self.passes(self.rows()))
        for changes in ({"ok": -1, "silent": 1}, {"ok": -1, "wrong": 1}, {"ignored": -2, "wrong": 2},
                        {"gapmin": 500}, {"gapmax": 700}, {"odd": -9}):
            with self.subTest(changes):
                self.assertFalse(self.passes(self.rows(**changes)))

    def test_stopped_or_wrong_peer_clock_is_not_measured(self):
        first, last = self.rows()
        with self.assertRaisesRegex(hw.CannotMeasure, "1 個も数えられていない"):
            self.passes([first, first])
        with self.assertRaisesRegex(hw.CannotMeasure, "60600 kHz でない"):
            self.passes([first, last], 60_600)

    def test_unset_frequency_or_still_phase_is_not_measured(self):
        for khz in (59_994, 60_006):                    # 100 ppm の設定が効かず、60 MHz のまま
            with self.assertRaisesRegex(hw.CannotMeasure, "でない"):
                self.passes(self.rows(), khz)
        with self.assertRaisesRegex(hw.CannotMeasure, "近過ぎ"):
            self.passes(self.rows(stamp=-6000))

    def test_failure_is_not_hidden_by_a_later_unmeasurable_clock(self):
        class FakeBoard(hw.Board):
            def bl616(self, commands):
                pass

            def skip_seconds(self, seconds):
                pass

            def reports(self, count):
                return [(0, row) for row in rows.pop(0)]
        bad, dead = self.rows(ok=-1, silent=1), self.rows()[:1] * 2
        for rows, is_raised in (([bad, dead], False), ([self.rows(), dead], True)):
            board = FakeBoard(mock.Mock(), "16-5-clk", 0)
            with contextlib.redirect_stderr(io.StringIO()):
                if is_raised:
                    self.assertRaises(hw.CannotMeasure, self.case.check, board)
                else:
                    self.case.check(board)
                    self.assertFalse(all(r["ok"] for r in board.results))

    def simulate(self, change=None):
        with tempfile.TemporaryDirectory() as tmp:
            paths = []
            for n, name in enumerate(["tests/fpga-hw/rtl/16-05-clk-tb.v", hw.RTL, *self.case.VERILOG]):
                if "pll60" in name:
                    continue                            # 試験台が 60 MHz を入れる
                with open(os.path.join(hw.ROOT, name)) as f:
                    body = f.read()
                if change and name == change[0]:
                    self.assertEqual(body.count(change[1]), 1)
                    body = body.replace(*change[1:])
                paths.append(os.path.join(tmp, f"{n}.v"))
                with open(paths[-1], "w") as f:
                    f.write(body)
            out = os.path.join(tmp, "tb")
            subprocess.run(["iverilog", "-g2012", "-s", "tb_clk", "-DHW_BUILD=32'h0", "-o", out, *paths], check=True)
            for half in self.SIM_HALF_NS:
                text = subprocess.run(["vvp", "-n", out, f"+half={half}", "+phase=3.1"],
                                      check=True, capture_output=True, text=True, timeout=120).stdout
                yield {k: int(v) for k, v in (pair.split("=") for pair in text.split())}

    @unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
    def test_simulation_finds_logic_faults_but_not_the_missing_synchronizer(self):
        rx = self.case.BREAK[0]
        for change, replies in ((None, [12, 12, 12, 12]),
                                (self.case.BREAK, [12, 12, 12, 12]),          # シミュレーションでは見つからない。実機でだけ落ちる
                                ((rx, "MID_MIN = 4'd5", "MID_MIN = 4'd4"), [12, 12, 12, 0]),
                                ((self.case.VERILOG[1], "fixed = cksum_new[7:0]", "fixed = 8'h00"), [0] * 4)):
            got = list(self.simulate(change))
            self.assertEqual([g["ok"] for g in got], replies, change)
            for g in got:
                self.assertEqual((g["ok"] + g["silent"] + g["wrong"], g["ignored"]), (12, 4))


if __name__ == "__main__":
    unittest.main()
