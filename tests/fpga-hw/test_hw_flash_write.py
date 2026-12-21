"""15-6-wr (SPI フラッシュに書く簡易の試験) を、ボード無しで確かめる。python3 -I tests/fpga-hw/test_hw_flash_write.py"""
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

CASE = run.load_cases()["15-6-wr"]
SEED = 0xA7           # rtl/15-06-write-tb.v が送る字
JEDEC = bytes.fromhex("0b4017")
UID = bytes.fromhex("00112233445566778899aabbccddeeff")   # rtl/15-06-write-tb.v のモデルの固有 ID


def simulate(is_broken):
    """包みをシミュレーションする。戻り値は (届いたバイト, 前の値, 後の値, 標準出力)"""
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
        bench = [os.path.join(hw.ROOT, "tests/fpga-hw/rtl", n) for n in ("hw-jtag-model.v", "15-06-write-tb.v")]
        out = os.path.join(tmp, "tb")
        subprocess.run(["iverilog", "-g2012", "-DHW_BUILD=32'hc0de2026", "-s", "tb_flash_write", "-o", out, *bench, *files],
                       check=True)
        text = subprocess.run(["vvp", "-n", out], check=True, capture_output=True, text=True).stdout
    got = bytes.fromhex(text.split("GOT ")[1].split()[0])
    regs = [hw_jtag.parse(part, hw_jtag.HEAD + len(CASE.JTAG)) for part in (text.split("GOT ")[0], text.split("GOT ")[1])]
    return got, *(dict(zip(CASE.JTAG, r[hw_jtag.HEAD:])) for r in regs), text


def judge(got, before, after, prepared=JEDEC):
    board = hw_jtag.JtagBoard(None, CASE, 0)
    registers = iter([before, after])
    board.read = lambda: next(registers)
    board.exchange = lambda data, size, timeout=1.0: got
    board.prepared = prepared
    with mock.patch.object(CASE.random, "randrange", lambda _: SEED):
        CASE.check(board)
    return board


def failures(board):
    return {r["name"] for r in board.results if not r["ok"]}


@unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
class CircuitTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.good, cls.broken = simulate(False), simulate(True)

    def test_circuit_passes_and_writes_only_the_last_sector(self):
        got, before, after, text = self.good
        self.assertEqual(failures(judge(got, before, after)), set())
        self.assertNotIn("BAD", text)

    def test_flash_ids_are_recorded(self):
        notes = {r["name"]: r["got"] for r in judge(*self.good[:3]).results if r["want"] == "記録だけ"}
        self.assertEqual(notes["フラッシュの ID (0x9F)"], "メーカー XTX (0x0B)・種類 0x40・容量 64 Mbit (0x17)")
        self.assertEqual(notes["フラッシュの固有 ID (0x4B。ボードを見分ける番号)"], UID.hex())

    def test_capacity_is_marked_as_a_guess_for_other_makers(self):
        self.assertEqual(CASE.describe(bytes.fromhex("1f8601")), "メーカー Adesto (0x1F)・種類 0x86・容量 不明 (0x01)")
        self.assertEqual(CASE.describe(bytes.fromhex("aa4017")), "メーカー 不明 (0xAA)・種類 0x40・容量 64 Mbit (推定。0x17)")

    def test_write_disabled_before_program_fails(self):
        got, before, after, text = self.broken
        wrong = failures(judge(got, before, after))
        self.assertIn("書いた後の 16 バイト", wrong)
        self.assertNotIn("消した後の 16 バイト", wrong)
        self.assertNotIn("BAD", text)

    def test_command_outside_the_sector_fails(self):
        got, before, after, _ = self.good
        self.assertEqual(failures(judge(got, before, {**after, "outside": 1})), {"セクタの外を消す・書く命令の数"})

    def test_erase_longer_than_the_datasheet_fails(self):
        got, before, after, _ = self.good
        slow = {**after, "erase_clks": 2001 * 27_000}
        self.assertEqual(failures(judge(got, before, slow)), {"消去の時間 (4 KB のセクタ)"})
        # モデルの消去は 200 µs。回路は状態を読む 1 回 (約 3 µs) の幅で多めに数える
        self.assertTrue(200 * 27 <= after["erase_clks"] <= 210 * 27, after["erase_clks"])

    def test_other_flash_id_fails(self):
        got, before, after, _ = self.good
        self.assertIn("FPGA が読んだ ID と openFPGALoader が読んだ ID", failures(judge(got, before, after, bytes.fromhex("ef4017"))))

    def test_lost_characters_are_not_measured(self):
        _, before, after, _ = self.good
        with self.assertRaisesRegex(hw.SerialSilent, "FPGA → PC"):
            judge(b"", before, after)
        with self.assertRaisesRegex(hw.SerialSilent, "PC → FPGA"):
            judge(b"", before, before)


class PrepareTest(unittest.TestCase):
    def prepare(self, jedec=JEDEC, data=b"\xff" * CASE.SECTOR):
        fake = types.SimpleNamespace(dump=lambda addr, size, _: (jedec, data[:size]))
        with mock.patch.object(CASE, "read_case", lambda: fake):
            return CASE.prepare()

    def test_blank_sector_and_last_test_pattern_are_accepted(self):
        self.assertEqual(self.prepare(), JEDEC)
        self.assertEqual(self.prepare(data=CASE.pattern(5) + b"\xff" * (CASE.SECTOR - CASE.N)), JEDEC)

    def test_other_contents_stop_before_erasing(self):
        data = b"\xff" * 100 + b"\x00" + b"\xff" * (CASE.SECTOR - 101)
        with self.assertRaisesRegex(hw.CannotMeasure, "0x7ff064"):
            self.prepare(data=data)

    def test_other_capacity_stops_before_erasing(self):
        with self.assertRaisesRegex(hw.CannotMeasure, "64 Mbit"):
            self.prepare(jedec=bytes.fromhex("0b4016"))


if __name__ == "__main__":
    unittest.main()
