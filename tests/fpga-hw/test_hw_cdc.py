"""2 つのクロックの治具 (hw_cdc.py と rtl/hw-wave2.v) をボード無しで確かめる。python3 -I tests/fpga-hw/test_hw_cdc.py"""
import contextlib
import io
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402
import run  # noqa: E402
import hw_cdc as cdc  # noqa: E402
import hw_wave as wave  # noqa: E402

CASES = run.load_cases()
CASE = CASES["9-8"]
RAM = CASES["10-13"]


class CdcTest(unittest.TestCase):
    def test_gray_round_trip(self):
        self.assertEqual([cdc.from_gray(n ^ n >> 1) for n in range(4096)], list(range(4096)))

    def test_missing_read_clock_is_not_measured(self):
        with self.assertRaisesRegex(hw.CannotMeasure, "rclk"):
            cdc.read_side([{"rcyc": 0}] * 4)

    def test_readout_taken_for_a_test_is_not_measured(self):
        with self.assertRaisesRegex(hw.CannotMeasure, "組"):
            cdc.write_side([{"active": 1}, {"active": 0}])

    def test_failing_to_stop_the_clock_keeps_the_verdict(self):
        class DeadTerminal:
            def bl616(self, commands):
                raise hw.CannotMeasure("答えない")
        with contextlib.redirect_stderr(io.StringIO()) as err:
            CASE.stop_clock(DeadTerminal())
        self.assertIn("答えない", err.getvalue())

    def test_flag_allows_one_clock_of_doubt_only(self):
        rows = [{"f": int(n >= 5), "seen": n} for n in range(10)]
        for edge, bad in ((5, 0), (6, 0), (4, 0), (7, 1), (3, 1)):
            errors, decided = cdc.flag_errors(rows, "f", "seen", lambda _, seen: int(seen >= edge))
            self.assertEqual((len(errors), decided), (bad, 8), edge)


@unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
class CdcCircuitTest(unittest.TestCase):
    def play(self, khz, phase, change=None, case=CASE):
        """控える・試験・読み出し・試験・読み出し の 5 回。戻り値は試験 2 回の (書く側, 読む側)"""
        with tempfile.TemporaryDirectory() as tmp:
            paths = []
            for n, name in enumerate(["tests/fpga-hw/rtl/09-08-tb.v", hw.RTL, *case.VERILOG]):
                with open(os.path.join(hw.ROOT, name)) as f:
                    body = f.read()
                if change and name == change[0]:
                    self.assertEqual(body.count(change[1]), 1)
                    body = body.replace(*change[1:])
                paths.append(os.path.join(tmp, f"{n}.v"))
                with open(paths[-1], "w") as f:
                    f.write(body)
            pat, out = os.path.join(tmp, "pat.hex"), os.path.join(tmp, "tb")
            with open(pat, "w") as f:
                f.write("\n".join(f"{w:x}" for w in case.STIM))
            subprocess.run(["iverilog", "-g2012", "-s", "tb_cdc", "-DHW_BUILD=0", f"-DSW={case.STIM_BITS}",
                            f"-DPW={case.PROBE_BITS}", "-o", out, *paths], check=True)
            text = subprocess.run(["vvp", "-n", out, f"+half={5e5 / khz:.5f}", f"+phase={phase}", f"+pat={pat}"],
                                  check=True, capture_output=True, text=True, timeout=120).stdout
        rows = [int(r.replace("x", "0"), 2) for r in text.split()]      # 書く前のメモリの x は 0 にする
        runs = [rows[n:n + wave.DEPTH] for n in range(0, len(rows), wave.DEPTH)]
        self.assertEqual(len(runs), 5)
        for probes, signals in zip(runs[1:], [case.WRITE, case.READ] * 2):
            wave.check_echo(probes, case.STIM, signals, case.ECHO)
        return [(cdc.write_side(cdc.to_fields(w, case.WRITE)), cdc.read_side(cdc.to_fields(r, case.READ)))
                for w, r in (runs[1:3], runs[3:5])]

    def test_good_passes_at_any_phase_and_broken_does_not(self):
        for khz in CASE.RCLK_KHZ:
            for phase in (0.0, 5.0, 11.3, 18.5, 27.7):
                with self.subTest(khz=khz, phase=phase):
                    for write, read in self.play(khz, phase):
                        cdc.check_clocks(write, read, khz * 1000)
                        for name, got, want in CASE.judge(write, read):
                            self.assertEqual(got, want, name)
            for write, read in self.play(khz, 5.0, CASE.BREAK):
                self.assertFalse(all(got == want for _, got, want in CASE.judge(write, read)))

    def test_write_position_received_by_one_stage_is_found(self):
        one_stage = (CASE.BREAK[0], "{rq2_wgray, rq1_wgray} <= {rq1_wgray, wgray};",
                     "begin rq1_wgray <= wgray; rq2_wgray <= wgray; end")
        for khz in CASE.RCLK_KHZ:
            for write, read in self.play(khz, 5.0, one_stage):
                self.assertFalse(all(got == want for _, got, want in CASE.judge(write, read)))

    def test_two_clock_ram_passes_at_any_phase_and_lost_writes_do_not(self):
        lost = (RAM.VERILOG[3], "if (we) mem", "if (we && waddr != 5) mem")     # 1 つの番地だけ書けない RAM
        for khz in RAM.RCLK_KHZ:
            for phase in (0.0, 5.0, 11.3, 18.5, 27.7):
                with self.subTest(khz=khz, phase=phase):
                    for write, read in self.play(khz, phase, case=RAM):
                        cdc.check_clocks(write, read, khz * 1000)
                        for name, got, want in RAM.judge(write, read):
                            self.assertEqual(got, want, name)
            for write, read in self.play(khz, 5.0, lost, case=RAM):
                self.assertFalse(all(got == want for _, got, want in RAM.judge(write, read)))

    def test_same_clock_ram_shows_the_word_before_the_write(self):
        for change, is_good in ((None, True), (RAM.BREAK, False)):
            write, _ = self.play(25_000, 5.0, change, case=RAM)[0]
            for name, words in (("rdata16", 16), ("rdata256", 256)):
                errors, collisions = RAM.same_clock_errors(write, name, words)
                table = [f"{r[name]:02x}" for r in write[RAM.TABLE_READ:RAM.TABLE_READ + len(RAM.TABLE)]]
                self.assertEqual((not errors, table == RAM.TABLE_RDATA, collisions > 50), (is_good, is_good, True), name)

    def test_wrong_frequency_is_not_measured(self):
        (write, read), _ = self.play(10_125, 5.0)
        with self.assertRaises(hw.CannotMeasure):
            cdc.check_clocks(write, read, 25_000_000)


if __name__ == "__main__":
    unittest.main()
