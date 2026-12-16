"""ボード無しで確かめる分。python3 -I tests/fpga-hw/test_hw.py (iverilog が無ければ回路の試験は飛ばす)"""
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402
import run  # noqa: E402


class FakePort:
    in_waiting = 0
    timeout = 0.01

    def __init__(self, data):
        self.data = data

    def read(self, size):
        got, self.data = self.data[:size], self.data[size:]
        return got

    def reset_input_buffer(self):
        pass


class HwTest(unittest.TestCase):
    def test_reads_report_after_garbage(self):
        board = hw.Board(FakePort(b"\x00=0x12\r\n@T id=2-7 build=0x0000002a period=0x00000010\r\n"), "2-7", 42)
        self.assertEqual(board.reports(1)[0][1], {"id": "2-7", "build": 42, "period": 16})

    def test_stale_build_is_not_measured(self):
        board = hw.Board(FakePort(b"@T id=2-7 build=0x00000001\r\n"), "2-7", 42)
        with self.assertRaises(hw.CannotMeasure):
            board.identify()

    def test_skips_lines_left_by_the_previous_circuit(self):
        class LinePort(FakePort):
            def read(self, size):           # 1 行ずつ届く
                line, _, self.data = self.data.partition(b"\n")
                return line + b"\n" if line else b""
        old, new = b"@T id=2-7 build=0x00000001\r\n", b"@T id=2-7 build=0x0000002a\r\n"
        hw.Board(LinePort(old + old + new), "2-7", 42).identify()

    def test_drains_lines_kept_while_the_port_was_closed(self):
        port = FakePort(b"@T id=8-10 build=0x00000001\r\n" * 54)
        self.assertEqual(hw.Board(port, "2-7", 42).drain(quiet=0.01), 54 * 29)
        self.assertEqual(port.data, b"")

    def test_judges_values(self):
        board = hw.Board(None, "2-7", 0)
        board.equal("a", 1, 2)
        board.near("b", 99, 100, 0.02)
        board.near("c", 90, 100, 0.02)
        self.assertEqual([r["ok"] for r in board.results], [False, True, False])

    def test_cases_point_to_real_files_and_break_once(self):
        for case in run.load_cases().values():
            for name in [*case.VERILOG, *case.CST]:
                self.assertTrue(os.path.exists(os.path.join(hw.ROOT, name)), name)
            name, old, _ = case.BREAK
            with open(os.path.join(hw.ROOT, name)) as f:
                self.assertEqual(f.read().count(old), 1, name)

    def test_la_selects_only_waveform_cases(self):
        cases = run.load_cases()
        self.assertEqual(run.select(cases, [], True), ["7-2", "7-10", "9-8", "10-2", "10-3", "10-4", "10-13"])
        self.assertEqual(run.select(cases, ["2-7", "10-3"], True), ["10-3"])
        self.assertEqual(run.select(cases, [], False), list(cases))

    @unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
    def test_report_circuit_sends_lines(self):
        files = [os.path.join(hw.ROOT, n) for n in
                 ["tests/fpga-hw/rtl/hw-report-tb.v", hw.RTL, "06-fpga/07-serial/sim/01-uart-tx.v"]]
        with tempfile.TemporaryDirectory() as tmp:
            out = os.path.join(tmp, "tb")
            subprocess.run(["iverilog", "-g2012", "-s", "tb_report", "-o", out, *files], check=True)
            text = subprocess.run(["vvp", "-n", out], check=True, capture_output=True, text=True).stdout
        self.assertIn("@T id=2-7 build=0x3fa91c20 period=0x019bfcc0 high=0x00cdfe60\n", text)
        self.assertIn("@T id=8-26 build=0xdeadbeef\n", text)
        self.assertIn("before 1\nafter 0\ncut 1\n", text)


class RouteTest(unittest.TestCase):
    def route(self, errors):
        """errors の順に nextpnr を失敗させる。None は成功。戻り値は呼ばれた引数の列"""
        calls, left = [], list(errors)

        def fake_sh(args, cwd, log):
            calls.append(args)
            error = left.pop(0)
            with open(os.path.join(cwd, log), "w") as f:
                f.write(error or "")
            if error:
                raise hw.CannotMeasure(log)

        original, hw.sh = hw.sh, fake_sh
        try:
            with tempfile.TemporaryDirectory() as out:
                hw.route(out, "27")
        except hw.CannotMeasure:
            calls.append("測れない")
        finally:
            hw.sh = original
        return calls

    def test_hold_violation_tries_next_seed(self):
        calls = self.route(["ERROR: Hold/min time violation for clock 'x':", None])
        self.assertEqual(len(calls), 2)
        self.assertNotIn("--seed", calls[0])
        self.assertEqual(calls[1][-2:], ["--seed", "1"])

    def test_hold_violation_on_every_seed_is_not_measured(self):
        calls = self.route(["ERROR: Hold/min time violation"] * len(hw.SEEDS))
        self.assertEqual((len(calls), calls[-1]), (len(hw.SEEDS) + 1, "測れない"))

    def test_other_errors_are_not_retried(self):
        self.assertEqual(len(self.route(["ERROR: Max frequency"])), 2)


if __name__ == "__main__":
    unittest.main()
