"""JTAG の窓口を、ボード無しで確かめる。python3 -I tests/fpga-hw/test_hw_jtag.py"""
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402
import hw_jtag  # noqa: E402
import run  # noqa: E402

CASE = run.load_cases()["8-26"]
SENT = bytes(range(256))
FALLS = hw_jtag.uart_falls(SENT)


class FakeBoard(hw_jtag.JtagBoard):
    """線を通った数を、決めたとおりに返すボード"""

    def __init__(self, got, after):
        super().__init__(None, CASE, 0)
        self.got = got
        zero = {"rxd_falls": 1, "rxd_low": 234, "txd_falls": 0, "txd_low": 0xFFFFFFFF, "flags": 1}
        self.reads = [zero, {**zero, "rxd_falls": 1 + FALLS, "txd_falls": FALLS, "txd_low": 234, **after}]

    def read(self):
        return self.reads.pop(0)

    def exchange(self, data, size, timeout=1.0):
        return bytes(self.got[b] for b in data if b in self.got)


def judge(got, **after):
    board = FakeBoard(got, after)
    CASE.check(board)
    return all(r["ok"] for r in board.results)


ECHO = {b: b for b in SENT}


class JtagTest(unittest.TestCase):
    def test_counts_falling_edges_of_uart_characters(self):
        self.assertEqual([hw_jtag.uart_falls(bytes([b])) for b in (0x00, 0xFF, 0x55, 0x0F)], [1, 1, 5, 2])

    def test_passes_when_everything_matches(self):
        self.assertTrue(judge(ECHO))

    def test_silent_fpga_is_a_failure(self):
        self.assertFalse(judge({}, txd_falls=0, txd_low=0xFFFFFFFF))

    def test_wrong_bit_width_and_error_flag_are_failures(self):
        self.assertFalse(judge(ECHO, txd_low=468))
        self.assertFalse(judge(ECHO, flags=0))
        self.assertFalse(judge(ECHO, flags=3))

    def test_characters_lost_before_the_fpga_are_not_measured(self):
        with self.assertRaisesRegex(hw.CannotMeasure, "PC → FPGA"):
            judge({}, rxd_falls=1, txd_falls=0)

    def test_characters_lost_after_the_fpga_are_not_measured(self):
        with self.assertRaisesRegex(hw.CannotMeasure, "FPGA → PC"):
            judge({b: b for b in SENT[:-1]})

    def test_parses_openocd_output_and_checks_address(self):
        text = "Info : clock speed 1000 kHz\nREG 0 0000002a 00\nREG 1 00000000 01\n"
        self.assertEqual(hw_jtag.parse(text, 2), [42, 0])
        for bad in (text.replace("00000000 01", "00000000 00"), "Error: unable to open ftdi device\n"):
            with self.assertRaises(hw.CannotMeasure):
                hw_jtag.parse(bad, 2)

    def test_other_circuit_is_not_measured(self):
        board = hw_jtag.JtagBoard(None, CASE, 42)
        board.registers = lambda: [42, *hw_jtag.id_words("8-26"), 0, 0, 0, 0, 0]
        board.identify()
        board.registers = lambda: [41, *hw_jtag.id_words("8-26"), 0, 0, 0, 0, 0]
        with self.assertRaises(hw.CannotMeasure):
            board.identify()

    @unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
    def test_circuit_answers_over_jtag(self):
        files = [os.path.join(hw.ROOT, n) for n in ["tests/fpga-hw/rtl/hw-jtag-model.v", "tests/fpga-hw/rtl/hw-jtag-tb.v", *CASE.VERILOG]]
        with tempfile.TemporaryDirectory() as tmp:
            out = os.path.join(tmp, "tb")
            subprocess.run(["iverilog", "-g2012", "-DHW_BUILD=32'hc0de2026", "-s", "tb_jtag", "-o", out, *files], check=True)
            text = subprocess.run(["vvp", "-n", out], check=True, capture_output=True, text=True).stdout
        lines = text.splitlines()
        rows = hw_jtag.parse("\n".join("REG " + line for line in lines[:8]), 8)
        falls = hw_jtag.uart_falls(b"\x55\x0f")
        self.assertEqual(rows[:3], [0xC0DE2026, *hw_jtag.id_words("8-26")])
        self.assertEqual((rows[3], rows[5], rows[7]), (falls, falls, 1))
        self.assertAlmostEqual(rows[4], 234, delta=2)
        self.assertEqual(rows[6], 234)
        self.assertEqual(lines[8:], ["8 00000000 08", "cut 1"])


if __name__ == "__main__":
    unittest.main()
