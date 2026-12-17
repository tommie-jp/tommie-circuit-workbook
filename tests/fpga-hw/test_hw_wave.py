"""波形の照合 (hw_wave.py と rtl/hw-wave.v) をボード無しで確かめる。python3 -I tests/fpga-hw/test_hw_wave.py"""
import os
import shutil
import subprocess
import sys
import tempfile
import types
import unittest

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402
import run  # noqa: E402
import hw_wave as wave  # noqa: E402

LONG_DEPTH = 4096
SIGNALS = [("a", 4), ("b", 1), ("", 3)]


def line(text):
    return f"{text}{wave.crc(text):04x}\n".encode()


def record(probes, run_no=1, count=1):
    return line(f"D{run_no:04x}{count:04x}" + "".join(f"{n & 255:02x}{p:02x}" for n, p in enumerate(probes)))


class WaveTest(unittest.TestCase):
    def test_crc_is_ccitt_false(self):
        self.assertEqual(wave.crc("123456789"), 0x29B1)

    def test_reads_record(self):
        probes = [n % 32 for n in range(wave.DEPTH)]
        self.assertEqual(wave.parse_record(record(probes), 1, 1, 8), probes)

    def test_damaged_line_is_not_measured(self):
        good = record([0] * wave.DEPTH)
        for bad in (good[:100] + b"7" + good[101:], good[:-9] + b"\n", b"", good[1:], b"\xff" + good):
            with self.assertRaises(hw.CannotMeasure):
                wave.parse_record(bad, 1, 1, 8)

    def test_old_run_or_skipped_clock_is_not_measured(self):
        with self.assertRaisesRegex(hw.CannotMeasure, "回"):
            wave.parse_record(record([0] * wave.DEPTH, run_no=1), 2, 1, 8)
        text = "D00010001" + "".join(f"{(n + (n > 9)) & 255:02x}00" for n in range(wave.DEPTH))
        with self.assertRaisesRegex(hw.CannotMeasure, "クロック"):
            wave.parse_record(line(text), 1, 1, 8)

    def test_diff_names_first_clock_and_signal_and_skips_unknown(self):
        golden = ["00000001", "000x0010", "00010011"]
        self.assertIsNone(wave.first_diff([0x01, 0x12, 0x13], golden, SIGNALS))
        self.assertEqual(wave.first_diff([0x01, 0x12, 0x03], golden, SIGNALS), (2, "b", "0", "1"))

    def test_mostly_unknown_golden_is_not_measured(self):
        with self.assertRaises(hw.CannotMeasure):
            wave.check_known(["xxxx0000"] * 4)
        self.assertEqual(wave.check_known(["00000000"] * 15 + ["xxxxxxxx"]), 120)
        with self.assertRaises(hw.CannotMeasure):               # 全体では 95 % 決まっていても、q は 1 度も比べられない
            wave.check_known(["0" * 19 + "x"] * 4, [("q", 1), ("d", 19)])

    def test_wrong_playback_is_not_measured(self):
        stim = [0b01, 0b10]                                   # 尽きたら最後の語のまま
        wave.check_echo([0x00, 0x10, 0x10], stim, SIGNALS, {"b": 1})
        with self.assertRaisesRegex(hw.CannotMeasure, "再生"):
            wave.check_echo([0x00, 0x00, 0x10], stim, SIGNALS, {"b": 1})

    def test_bad_pattern_is_not_measured(self):
        for stim, bits in (([16], 4), ([], 4), ([0] * (wave.DEPTH + 1), 4), ([1], 6)):
            with self.assertRaises(hw.CannotMeasure):
                wave.load_text(stim, bits)

    def test_unnamed_bits_are_not_compared(self):
        self.assertIsNone(wave.first_diff([0xE1], ["00000001"], SIGNALS))


@unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
class WaveCircuitTest(unittest.TestCase):
    """治具の回路を UART ごとシミュレーションで回し、PC 側と同じ関数で読む"""

    def talk(self, case, text, is_broken=False):
        files = {}
        for name in [hw.RTL, *case.VERILOG]:
            with open(os.path.join(hw.ROOT, name)) as f:
                files[name] = f.read()
        if is_broken:
            name, old, new = case.BREAK
            files[name] = files[name].replace(old, new)
        with tempfile.TemporaryDirectory() as tmp:
            paths = []
            for n, body in enumerate(files.values()):
                paths.append(os.path.join(tmp, f"{n}.v"))
                with open(paths[-1], "w") as f:
                    f.write(body)
            for name, source in getattr(case, "DATA", {}).items():
                shutil.copy(os.path.join(hw.ROOT, source), os.path.join(tmp, name))
            with open(os.path.join(tmp, "pc.hex"), "w") as f:
                f.write("\n".join(f"{b:02x}" for b in text.encode().ljust(32768, b"\0")))
            out = os.path.join(tmp, "tb")
            subprocess.run(["iverilog", "-g2012", "-s", "tb_wave", "-DHW_BUILD=0", f"-DSW={case.STIM_BITS}",
                            f"-DPW={wave.width(case.SIGNALS)}", f"-DAW={(self.depth(case) - 1).bit_length()}",
                            f"-DEVERY={getattr(case, 'EVERY', 1)}", "-o", out,
                            os.path.join(hw.ROOT, "tests/fpga-hw/rtl/hw-wave-tb.v"), *paths], check=True)
            done = subprocess.run(["vvp", "-n", out, f"+pc={tmp}/pc.hex"], check=True, capture_output=True, timeout=300, cwd=tmp)
        return [part + b"\n" for part in done.stdout.split(b"\n") if part]

    @staticmethod
    def depth(case):
        return getattr(case, "DEPTH", wave.DEPTH)

    def cases(self):
        """表で足した題 (hw_table.py) は治具が同じなので、小さい 1 題を 3 クロックおきの記録にして回すだけ。残りは test_hw_table.py"""
        loaded = run.load_cases()
        sparse = types.SimpleNamespace(**{**vars(loaded["7-16"]), "EVERY": 3})
        return [*(c for c in loaded.values() if hasattr(c, "SIGNALS") and not hasattr(c, "FROM_TABLE")), sparse]

    def test_circuit_matches_golden_twice_and_broken_does_not(self):
        self.assertTrue(self.cases())
        for case in self.cases():
            with self.subTest(case.ID):
                load = wave.load_text(case.STIM, case.STIM_BITS, self.depth(case))
                golden = wave.simulate(case.VERILOG, case.STIM, case.STIM_BITS, wave.width(case.SIGNALS), self.depth(case),
                                       getattr(case, "DATA", None), getattr(case, "EVERY", 1))
                # 記録の長い題は 1 回だけ。壊した回路は題ごとの試験で見る (16-5 は test_hw_eth.py)
                is_long = self.depth(case) > LONG_DEPTH
                ack, *records = self.talk(case, "\n" + load + ("G" if is_long else "GG"))
                wave.check_ack(ack, load)
                self.assertEqual(len(records), 1 if is_long else 2)
                for number, row in enumerate(records, 1):
                    probes = wave.parse_record(row, number, len(case.STIM), wave.width(case.SIGNALS), self.depth(case))
                    self.assertIsNone(wave.first_diff(probes, golden, case.SIGNALS))
                if is_long:
                    continue
                _, bad = self.talk(case, load + "G", is_broken=True)
                probes = wave.parse_record(bad, 1, len(case.STIM), wave.width(case.SIGNALS), self.depth(case))
                self.assertIsNotNone(wave.first_diff(probes, golden, case.SIGNALS))

    def test_lost_character_shows_in_ack(self):
        case = self.cases()[0]
        load = wave.load_text(case.STIM, case.STIM_BITS, self.depth(case))
        ack, = self.talk(case, load[:20] + load[21:])
        with self.assertRaises(hw.CannotMeasure):
            wave.check_ack(ack, load)


if __name__ == "__main__":
    unittest.main()
