"""15-6 (SPI フラッシュ) の実機テストを、ボード無しで確かめる。python3 -I tests/fpga-hw/test_hw_flash.py"""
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
import hw_jtag  # noqa: E402
import run  # noqa: E402

CASE = run.load_cases()["15-6"]
JEDEC = bytes.fromhex("0b4017")
DETAIL = "Detail: \nJedec ID          : 0b\nmemory type       : 40\nmemory capacity   : 17\n"


def data(addr):
    """rtl/15-06-tb.v のフラッシュのモデルと同じ式"""
    return (addr & 0xFF) ^ ((addr >> 8 & 0x7F) << 1 | 1) ^ ((addr >> 15 & 0x7F) << 1 | addr >> 22 & 1)


def contents(addr, size):
    return bytes(data(addr + i) for i in range(size))


def simulate(is_broken):
    """包みをシミュレーションする。戻り値は (読んだ 7 回ぶんのバイト, 前の値, 後の値)"""
    with tempfile.TemporaryDirectory() as tmp:
        files = []
        for n, name in enumerate(CASE.VERILOG):
            with open(os.path.join(hw.ROOT, name)) as f:
                text = f.read()
            if is_broken and name == CASE.BREAK[0]:
                text = text.replace(*CASE.BREAK[1:])
            files = [*files, os.path.join(tmp, f"{n}.v")]
            with open(files[-1], "w") as f:
                f.write(text)
        bench = [os.path.join(hw.ROOT, "tests/fpga-hw/rtl", n) for n in ("hw-jtag-model.v", "15-06-tb.v")]
        out = os.path.join(tmp, "tb")
        subprocess.run(["iverilog", "-g2012", "-DHW_BUILD=32'hc0de2026", "-s", "tb_flash", "-o", out, *bench, *files], check=True)
        text = subprocess.run(["vvp", "-n", out], check=True, capture_output=True, text=True).stdout
    reads = [bytes.fromhex(line[4:]) for line in text.splitlines() if line.startswith("GOT ")]
    regs = [hw_jtag.parse(part, hw_jtag.HEAD + len(CASE.JTAG)) for part in (text.split("GOT ")[0], text.split("GOT ")[-1])]
    return reads, *(dict(zip(CASE.JTAG, r[hw_jtag.HEAD:])) for r in regs)


def judge(reads, before, after):
    board = hw_jtag.JtagBoard(None, CASE, 0)
    registers = iter([before, after])
    board.read = lambda: next(registers)
    board.exchange = lambda ch, size, timeout=1.0: reads[int(ch)]
    board.prepared = [(JEDEC, contents(*r)) for r in CASE.READS]
    CASE.check(board)
    return {r["name"] for r in board.results if not r["ok"]}


@unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
class CircuitTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.good, cls.broken = simulate(False), simulate(True)

    def test_book_circuit_passes(self):
        self.assertEqual(judge(*self.good), set())

    def test_swapped_address_byte_fails_without_new_commands(self):
        wrong = judge(*self.broken)
        self.assertIn("0x03c5a6 から 251 バイト", wrong)
        self.assertFalse([name for name in wrong if "バイト" not in name])     # 命令と SCK の数は変わらない

    def test_write_command_is_a_failure(self):
        reads, before, after = self.good
        self.assertEqual(judge(reads, before, {**after, "others": 1}), {"ほかの命令の数"})

    def test_lost_characters_are_not_measured(self):
        reads, before, after = self.good
        with self.assertRaisesRegex(hw.SerialSilent, "FPGA → PC"):
            judge([b""] * 7, before, after)
        with self.assertRaisesRegex(hw.SerialSilent, "PC → FPGA"):
            judge([b""] * 7, before, before)

    def test_circuit_that_never_starts_is_a_failure(self):
        _, before, after = self.good
        self.assertIn("SCK の数", judge([b""] * 7, before, {**before, "rxd_falls": after["rxd_falls"]}))


class PrepareTest(unittest.TestCase):
    def prepare(self, text=DETAIL, code=0, fill=contents):
        def fake_run(args, **_):
            self.assertNotIn("-f", args)
            self.assertIn("--dump-flash", args)
            with open(args[-1], "wb") as f:
                f.write(fill(int(args[args.index("-o") + 1]), int(args[args.index("--file-size") + 1])))
            return types.SimpleNamespace(stdout=text.encode(), returncode=code)
        with mock.patch.object(subprocess, "run", fake_run):
            return CASE.prepare()

    def test_reads_id_and_contents(self):
        self.assertEqual(self.prepare(), [(JEDEC, contents(*r)) for r in CASE.READS])

    def test_tool_failures_are_not_measured(self):
        for bad in ({"text": "unable to open ftdi device"}, {"code": 1}, {"fill": lambda addr, size: b""}):
            with self.assertRaises(hw.CannotMeasure):
                self.prepare(**bad)

    def test_flash_that_hides_the_upper_address_bits_is_not_measured(self):
        with self.assertRaisesRegex(hw.CannotMeasure, "同じ値"):      # 0x03C5A6 も、その上の 3 か所も 0xFF
            self.prepare(fill=lambda addr, size: b"\xff" * size if addr & 0xFFFFF == 0x3C5A6 else contents(addr, size))

    def test_id_that_changes_is_not_measured(self):
        texts = iter([DETAIL] * 6 + [DETAIL.replace("0b", "ef")])

        def fake_dump(addr, size, _):
            return bytes.fromhex(CASE.JEDEC.search(next(texts))[1] + "4017"), contents(addr, size)
        with mock.patch.object(CASE, "dump", fake_dump), self.assertRaisesRegex(hw.CannotMeasure, "ID"):
            CASE.prepare()

    def test_blank_flash_is_not_measured(self):
        with self.assertRaisesRegex(hw.CannotMeasure, "同じ値"):
            self.prepare(fill=lambda addr, size: b"\xff" * size)


if __name__ == "__main__":
    unittest.main()
