"""ボード無しで確かめる分。python3 -I tests/fpga-hw/test_hw.py (iverilog が無ければ回路の試験は飛ばす)"""
import itertools
import os
import shutil
import subprocess
import sys
import tempfile
import types
import unittest
from unittest import mock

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
        by_hand = [i for i in run.select(cases, [], True) if not hasattr(cases[i], "FROM_TABLE")]
        self.assertEqual(by_hand, ["7-2", "7-10", "9-8", "10-2", "10-3", "10-4", "10-13", "16-5"])
        self.assertEqual(run.select(cases, ["2-7", "10-3"], True), ["10-3"])
        self.assertEqual(run.select(cases, [], False), [i for i in cases if i not in ("9-6-long", "9-8-long", "15-3-wait", "15-6-wr", "16-5-clk")])

    def test_slow_cases_run_only_when_named(self):
        cases = run.load_cases()
        self.assertNotIn("15-3-wait", run.select(cases, [], False))
        self.assertEqual(run.select(cases, ["15-3-wait"], False), ["15-3-wait"])

    def test_notes_do_not_decide_the_result(self):
        board = hw.Board(None, "2-7", 0)
        board.note("a", 123)
        self.assertEqual(board.results, [{"name": "a", "got": 123, "want": "記録だけ", "ok": True}])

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


@unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
class RingTest(unittest.TestCase):
    def test_bank_counts_one_ring_at_a_time(self):
        case = run.load_cases()["9-4"]
        files = [os.path.join(hw.ROOT, n) for n in
                 ["tests/fpga-hw/rtl/09-04-tb.v", *case.VERILOG, hw.RTL]]
        with tempfile.TemporaryDirectory() as tmp:
            out = os.path.join(tmp, "tb")
            subprocess.run(["iverilog", "-g2012", "-DHW_BUILD=0", "-s", "tb_ring_bank", "-o", out, *files], check=True)
            text = subprocess.run(["vvp", "-n", out], check=True, capture_output=True, text=True).stdout
        counts = [int(line) for line in text.split()]
        window_ns = 27_000 * 37  # 治具が数える長さ
        for i, count in enumerate(counts[:12]):
            period_ns = 2 * (3 + 2 * (i // 3)) * 0.5
            self.assertAlmostEqual(count, window_ns / period_ns / 1024, delta=1)
        self.assertEqual(counts[12], 0)


class GlitchTest(unittest.TestCase):
    """9-5 の判定。1 の割合から幅を出し、2 つの周波数の幅を比べる"""

    def rows(self, khz, widths, seconds=10, regs=0):
        """widths は {M: 幅 (ns)}。CLK1 の側は 1 秒の 9 割だけ数える"""
        rows = []
        for t in range(seconds + 1):
            samples = round(khz * 1000 * 0.9 * t)
            row = {"samples": samples & 0xFFFFFFFF}
            for m, w in widths.items():
                ones = round(samples * w * 1e-9 * 27_000_000 / 16)     # 片側のパルスは 1 秒に 27 MHz ÷ 16 個
                row = {**row, f"e{m:02d}": 3_375_000 * t, f"r{m:02d}": regs * t, f"p{m:02d}": ones, f"n{m:02d}": ones}
            rows.append(row)
        return rows

    def judge(self, khz, widths, **kw):
        board = hw.Board(None, "9-5", 0)
        found = run.load_cases()["9-5"].judge(board, khz, self.rows(khz, widths, **kw))
        return board, found

    def test_width_comes_from_fraction_of_ones(self):
        board, found = self.judge(47_317, {4: 2.5, 8: 4.8, 16: 9.6})
        self.assertTrue(all(r["ok"] for r in board.results), board.results)
        self.assertAlmostEqual(found[16][0], 9.6, places=2)

    def test_y_reg_pulses_and_shrinking_width_fail(self):
        board, _ = self.judge(31_123, {4: 2.5, 8: 9.0, 16: 4.0}, regs=1)
        failed = [r["name"] for r in board.results if not r["ok"]]
        self.assertTrue(any("y_reg" in n for n in failed), failed)
        self.assertTrue(any("伸びる" in n for n in failed), failed)

    def test_two_frequencies_must_agree(self):
        case = run.load_cases()["9-5"]
        board = hw.Board(None, "9-5", 0)
        same = {m: (w, w) for m, w in ((4, 2.5), (8, 4.8), (16, 9.6))}
        case.agree(board, same, {m: (w * 1.01, w) for m, (w, _) in same.items()})
        case.agree(board, same, {m: (w * 1.2, w) for m, (w, _) in same.items()})
        self.assertEqual([r["ok"] for r in board.results], [True, False])


class MetaTest(unittest.TestCase):
    """9-6 の判定。数は 32 ビットで 1 周し、行は読み落とすことがある"""

    def rows(self, steps, start=0xFFFF_FF00, eb=0, ea=0):
        """steps は行の間の秒数の列。10 MHz の方形波を、594 MHz の物差しで数えた形にする"""
        rows, t = [], 0
        for s in [0, *steps]:
            t += s
            n = {"na": 20_000_000 * t, "nb": 20_000_000 * t, "nf": 594_000_000 * t // 256,
                 "ea": ea * t, "eb": eb * t}
            rows.append({**{k: (start + v) & 0xFFFFFFFF for k, v in n.items()}, "lock": 1})
        return rows

    def judge(self, rows):
        board = hw.Board(None, "9-6", 0)
        run.load_cases()["9-6"].judge(board, 10_000, rows)
        return {r["name"].split(": ", 1)[1].split(" (")[0]: r for r in board.results}

    def test_counts_across_wrap_and_missed_row(self):
        got = self.judge(self.rows([1] * 200 + [2] + [1] * 30))  # 232 秒で 1 周を越え、1 行を読み落とした
        self.assertTrue(all(r["ok"] for r in got.values()), got)
        self.assertEqual(got["27 MHz の側の 2 段目の変わり目"]["got"], 20_000_000 * 232)

    def test_disagreement_on_slow_side_fails_and_fast_side_is_noted(self):
        got = self.judge(self.rows([1] * 5, ea=3, eb=7))
        self.assertFalse(got["27 MHz の側の食い違い"]["ok"])
        self.assertTrue(got["594 MHz の側の食い違い"]["ok"])
        self.assertEqual(got["594 MHz の側の食い違い"]["got"], 35)


class ExternalTest(unittest.TestCase):
    """11-12 のように、リポジトリに置かないファイル (外のコアや ROM の中身) を読む題"""
    def test_missing_soft_fpga_is_not_measured(self):
        case = run.load_cases()["11-12"]
        with mock.patch.dict(os.environ, {"SOFT_FPGA": ""}):
            with self.assertRaises(hw.CannotMeasure):
                case.external()

    @unittest.skipUnless(os.path.isdir(os.environ.get("SOFT_FPGA", "/nonexistent")), "SOFT_FPGA が無い")
    def test_rom_is_the_same_as_the_script_writes(self):
        case = run.load_cases()["11-12"]
        harness = os.path.join(os.environ["SOFT_FPGA"], case.HARNESS)
        with tempfile.TemporaryDirectory() as tmp:
            out = os.path.join(tmp, "rom.hex")
            subprocess.run([sys.executable, "-I", os.path.join(hw.ROOT, f"{case.SIM}-rom.py"), harness, out],
                           check=True, capture_output=True)
            with open(out) as f:
                self.assertEqual(case.external()["rom.hex"], f.read())

    def test_missing_picorv32_is_not_measured(self):
        case = run.load_cases()["11-17"]
        with mock.patch.dict(os.environ, {"PICORV32": "/nonexistent/picorv32.v"}):
            with self.assertRaises(hw.CannotMeasure):
                case.external()

    def test_text_comes_back_from_the_four_words(self):
        case = run.load_cases()["11-17"]
        row = {"txt0": 0x48656C6C, "txt1": 0x6F2C2052, "txt2": 0x4953432D, "txt3": 0x56210A00}
        self.assertEqual(case.text_of(row), b"Hello, RISC-V!\n")


class RomTest(unittest.TestCase):
    """8-24 の判定。yosys.log の最後の stat から部品の数を読み、rom.hex から 1 周めの期待を作る"""
    LOG = """5.20. Printing statistics.
      9 cells
        1   SPX9
5.50. Printing statistics.

=== hw_top ===
      562 cells
       31   LUT1
        1   SPX9
      678 submodules
      187   ALU
=== design hierarchy ===
      562 hw_top
        - memories
      562 cells
        2   SPX9
"""

    def test_reads_the_last_statistics_and_its_last_count(self):
        cells = run.load_cases()["8-24"].cell_counts(self.LOG)
        self.assertEqual((cells["SPX9"], cells["LUT1"], cells["ALU"]), (2, 31, 187))

    def test_first_words_come_from_the_hex_file(self):
        self.assertEqual(run.load_cases()["8-24"].expected_first(), 0x030A11FC)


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


class HideIdsTest(unittest.TestCase):
    PORT = "/dev/serial/by-id/usb-SIPEED_USB_Debugger_2025030317-if01-port0"

    def record(self):
        board = hw.Board(None, "15-6-wr", 0)
        board.note("固有 ID", "41503543393932ffffffff040048003c", is_secret=True)
        board.note("ID", "0b4017")
        return {"id": "15-6-wr", "status": "fail", "results": board.results, "message": f"シリアルポート {self.PORT}: 止まった",
                "environment": {"port": self.PORT, "device": "/dev/ttyUSB1", "os": "Linux"}}

    def test_unique_id_and_serial_number_are_hidden(self):
        hidden = hw.hide_ids(self.record())
        self.assertEqual([r["got"] for r in hidden["results"]], ["4150" + "*" * 28, "0b4017"])
        self.assertEqual(hidden["environment"]["port"], "/dev/serial/by-id/usb-SIPEED_USB_Debugger_**********-if01-port0")
        self.assertNotIn("2025030317", hidden["message"])
        self.assertEqual(hidden["environment"]["device"], "/dev/ttyUSB1")

    def test_text_log_is_the_screen_lines_with_time_and_tools(self):
        record = {**hw.hide_ids(self.record()), "time": "2026-12-22T01:41:08+09:00", "broken": False, "seconds": 2.7}
        record = {**record, "environment": {**record["environment"], "wsl": True, "python": "3.12.3", "tools": "Yosys 0.72+34\nopenFPGALoader v1.2.0"}}
        text = run.text_log(record, run.show(record))
        self.assertTrue(text.startswith("日時 2026-12-22T01:41:08+09:00\n15-6-wr: 不合格 (build -、2.7 秒)\n"))
        self.assertIn("  ok  固有 ID: 4150****", text)
        self.assertTrue(text.endswith("道具の版\n  Yosys 0.72+34\n  openFPGALoader v1.2.0\n"))
        self.assertNotIn("2025030317", text)

    def test_original_record_is_kept(self):
        record = self.record()
        hw.hide_ids(record)
        self.assertEqual(record["environment"]["port"], self.PORT)


class RestartTest(unittest.TestCase):
    CASE = types.SimpleNamespace(ID="2-7")
    ARGS = types.SimpleNamespace(port="/dev/null", broken=False)

    def run_case(self, records, restart_error=None):
        """measure が records を順に返すときの結果と、再起動した回数"""
        left, restarts = list(records), []

        def restart(name):
            restarts.append(name)
            if restart_error:
                raise hw.CannotMeasure(restart_error)

        with mock.patch.object(run, "measure", lambda case, args: left.pop(0)), \
                mock.patch.object(hw, "restart_usb", restart), mock.patch("builtins.print"):
            return run.run_case(self.CASE, self.ARGS), len(restarts)

    def silent(self):
        return {"status": "error", "message": "来ない", "silent": True}

    def test_silence_restarts_once_and_is_recorded(self):
        record, restarts = self.run_case([self.silent(), {"status": "pass", "message": None}])
        self.assertEqual((record["status"], record["usb_restarted"], restarts), ("pass", "来ない", 1))

    def test_second_silence_is_not_measured(self):
        record, restarts = self.run_case([self.silent(), self.silent()])
        self.assertEqual((record["status"], restarts), ("error", 1))
        self.assertNotIn("silent", record)

    def test_failures_are_not_retried(self):
        for status in ("fail", "error", "pass"):
            record, restarts = self.run_case([{"status": status, "message": None}])
            self.assertEqual((record["status"], restarts), (status, 0))

    def test_seconds_include_the_retry(self):
        with mock.patch.object(run.time, "monotonic", side_effect=[100.0, 112.34]):
            record, _ = self.run_case([self.silent(), {"status": "pass", "message": None}])
        self.assertEqual(record["seconds"], 12.3)

    def test_failed_restart_is_not_measured(self):
        record, _ = self.run_case([self.silent()], "端末が答えない")
        self.assertEqual(record["status"], "error")
        self.assertIn("端末が答えない", record["message"])

    def test_only_complete_silence_counts(self):
        for data, want in ((b"", hw.SerialSilent), (b"\x00\x00", hw.CannotMeasure)):
            with mock.patch.object(hw.time, "monotonic", side_effect=itertools.count()), \
                    self.assertRaises(hw.CannotMeasure) as caught:
                hw.Board(FakePort(data), "2-7", 42).identify()
            self.assertIs(type(caught.exception), want)

    def test_echo_case_tells_silence_from_garbage(self):
        """8-26 は 回路の ID を JTAG で読むので、自分で字の有無を見分ける。(届いた字, FPGA が見た立ち下がり, 出るはずの例外)"""
        case = run.load_cases()["8-26"]
        falls = case.hw_jtag.uart_falls(bytes(range(256)))
        for reply, rxd_falls, want in ((b"", 0, hw.SerialSilent), (b"", falls, hw.SerialSilent),
                                       (b"x", 0, hw.CannotMeasure), (b"", 5, hw.CannotMeasure)):
            rows = [{"rxd_falls": 0, "txd_falls": 0}, {"rxd_falls": rxd_falls, "txd_falls": falls, "txd_low": case.BIT, "flags": 1}]
            board = types.SimpleNamespace(read=lambda: rows.pop(0), exchange=lambda data, size: reply)
            with self.assertRaises(hw.CannotMeasure) as caught:
                case.check(board)
            self.assertIs(type(caught.exception), want)


if __name__ == "__main__":
    unittest.main()
