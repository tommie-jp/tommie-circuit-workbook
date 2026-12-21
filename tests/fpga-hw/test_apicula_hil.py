"""apicula_hil.py (Apicula の HIL をボードの BL616 で回す) を、ボード無しで確かめる。python3 -I tests/fpga-hw/test_apicula_hil.py"""
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import apicula_hil as hil  # noqa: E402


def stream(*blocks):
    """tick の行で区切った UART の流れ。blocks[0] は最初の tick の前の行"""
    return (hil.TICK + b"\n").join("".join(f"{line}\n" for line in b).encode() for b in blocks)


class BlockAfter(unittest.TestCase):
    def test_returns_lines_after_nth_tick(self):
        text = stream(["a 0 = 0x0"], ["a 0 = 0x1"], ["a 0 = 0x2"], [])
        self.assertEqual(hil.block_after(text, 2), ["a 0 = 0x2"])

    def test_waits_until_next_tick_closes_the_block(self):
        text = stream(["a 0 = 0x0"], ["a 0 = 0x1"], ["a 0 = 0x2 (途中)"])
        self.assertIsNone(hil.block_after(text, 2))

    def test_stale_tick_from_previous_design_shifts_count(self):
        """読み捨てずに前の回路の tick の行が残ると、1 tick 早い値を読む。Reader が読み続ける理由"""
        fresh = stream(["x"], ["v 0 = 0x1"], ["v 0 = 0x2"], [])
        stale = hil.TICK + b"\n" + fresh
        self.assertEqual(hil.block_after(fresh, 2), ["v 0 = 0x2"])
        self.assertEqual(hil.block_after(stale, 2), ["v 0 = 0x1"])


class Judge(unittest.TestCase):
    def test_batch_lines_pass_in_any_order(self):
        self.assertEqual(hil.judge(["b 0 = 0x2", "a 0 = 0x1"], ["a 0 = 0x1", "b 0 = 0x2"], True), ("PASS", [], []))

    def test_reports_missing_and_extra_lines(self):
        result = hil.judge(["iob-ireg 0 = 0x4"], ["iob-ireg 0 = 0x7"], True)
        self.assertEqual(result, ("FAIL", ["iob-ireg 0 = 0x7"], ["iob-ireg 0 = 0x4"]))

    def test_femto_checks_order(self):
        self.assertEqual(hil.judge(["2", "1"], ["1", "2"], False)[0], "FAIL")


class Build(unittest.TestCase):
    def test_batch_that_does_not_build_runs_as_single_tests(self):
        with tempfile.TemporaryDirectory() as ex:
            made = []

            def make(targets):
                made.append(targets)
                for t in targets:
                    if t != "hil-clk-a-tangnano20k.fs":     # 組だけ置けない
                        open(os.path.join(ex, t), "w").close()
            names = hil.build(ex, ["gw2a-a", "clk-a", hil.FEMTO], {}, os.devnull,
                              tests=lambda _ex, n: {"clk-a": ["osc", "dqce"]}.get(n, [n]), make=make)
        self.assertEqual(names, ["gw2a-a", "osc", "dqce", hil.FEMTO])
        self.assertEqual(made[1], ["hil-osc-tangnano20k.fs", "hil-dqce-tangnano20k.fs"])

    def test_single_test_that_does_not_build_stays(self):
        with tempfile.TemporaryDirectory() as ex:
            names = hil.build(ex, ["dqce"], {}, os.devnull, tests=lambda _ex, n: [n], make=lambda targets: None)
        self.assertEqual(names, ["dqce"])

    def test_override_is_not_built(self):
        made = []
        with tempfile.TemporaryDirectory() as ex:
            names = hil.build(ex, ["iob-ireg=/x.fs"], {}, os.devnull, tests=lambda _ex, n: [n], make=made.append)
        self.assertEqual((names, made), (["iob-ireg=/x.fs"], [[]]))


class Tools(unittest.TestCase):
    def test_follows_exec_wrapper(self):
        with tempfile.TemporaryDirectory() as tmp:
            real = os.path.join(tmp, "suite", "bin", "gowin_pack")
            os.makedirs(os.path.dirname(real))
            open(real, "w").close()
            wrapper = os.path.join(tmp, "bin", "gowin_pack")
            os.makedirs(os.path.dirname(wrapper))
            with open(wrapper, "w") as f:
                f.write(f'#!/bin/sh\nexec "{real}" "$@"\n')
            os.chmod(wrapper, 0o755)
            self.assertEqual(hil.real_tool("gowin_pack", {"PATH": os.path.dirname(wrapper)}), os.path.realpath(real))

    def test_apycula_version_from_dist_info(self):
        with tempfile.TemporaryDirectory() as tmp:
            tool = os.path.join(tmp, "bin", "gowin_pack")
            os.makedirs(os.path.dirname(tool))
            open(tool, "w").close()
            os.chmod(tool, 0o755)
            os.makedirs(os.path.join(tmp, "lib", "python3.11", "site-packages", "apycula-0.37.dev33+g81d10fd55.dist-info"))
            self.assertEqual(hil.apycula_version({"PATH": os.path.dirname(tool)}), "0.37.dev33+g81d10fd55")

    def test_label_and_path(self):
        self.assertEqual(hil.label_of("/home/u/tools/oss-cad-suite-20261220/"), "oss-cad-suite-20261220")
        self.assertEqual(hil.label_of(None), "path")
        self.assertTrue(hil.tool_env("/t")["PATH"].startswith("/t/bin" + os.pathsep))


class UsbipdBusid(unittest.TestCase):
    LISTING = ("Connected:\r\nBUSID  VID:PID    DEVICE    STATE\r\n"
               "1-8    2341:484d  USB 入力デバイス    Shared\r\n"
               "1-11   0403:6010  USB Serial Converter A, USB Serial Converter B    Shared\r\n")

    def test_finds_the_ft2232_line(self):
        self.assertEqual(hil.hw.usbipd_busid(self.LISTING), "1-11")

    def test_none_without_the_board(self):
        self.assertIsNone(hil.hw.usbipd_busid("Connected:\r\nBUSID  VID:PID\r\n"))


class ExitCode(unittest.TestCase):
    def test_codes_follow_run_py(self):
        r = lambda *results: [{"result": x} for x in results]   # noqa: E731
        self.assertEqual(hil.exit_code(r("PASS", "PASS")), 0)
        self.assertEqual(hil.exit_code(r("PASS", "FAIL")), 1)
        self.assertEqual(hil.exit_code(r("FAIL", "NOOUTPUT")), 2)


if __name__ == "__main__":
    unittest.main()
