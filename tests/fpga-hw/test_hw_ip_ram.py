"""ip-ram (分散 RAM と BSRAM のバイトごとの書き込み) の実機テストを、ボード無しで確かめる。python3 -I tests/fpga-hw/test_hw_ip_ram.py"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402
import run  # noqa: E402

CASE = run.load_cases()["ip-ram"]
SOURCES = [os.path.join(hw.ROOT, name) for name in (hw.RTL, *CASE.VERILOG)]


def sources(tmp, is_broken):
    """包みの Verilog。is_broken なら BREAK を当てた写しを使う"""
    name, old, new = CASE.BREAK
    if not is_broken:
        return SOURCES
    with open(os.path.join(hw.ROOT, name)) as f:
        text = f.read().replace(old, new)
    broken = os.path.join(tmp, "broken.v")
    with open(broken, "w") as f:
        f.write(text)
    return [broken if path == os.path.join(hw.ROOT, name) else path for path in SOURCES]


def simulate(is_broken):
    """6200 クロック回した後の {lpass, lerr, bpass, berr}"""
    with tempfile.TemporaryDirectory() as tmp:
        out = os.path.join(tmp, "tb")
        bench = os.path.join(hw.ROOT, "tests/fpga-hw/rtl/ip-ram-tb.v")
        subprocess.run(["iverilog", "-g2012", "-DHW_BUILD=32'h1", "-s", "tb_ip_ram", "-o", out, bench,
                        *sources(tmp, is_broken)], check=True)
        text = subprocess.run(["vvp", "-n", out], check=True, capture_output=True, text=True).stdout
    return {k: int(v) for k, v in re.findall(r"(\w+)=(\d+)", text.split("RESULT", 1)[1])}


@unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
class CircuitTest(unittest.TestCase):
    def test_both_rams_pass_with_the_expected_number_of_passes(self):
        self.assertEqual(simulate(False), {"lpass": 6200 // 33, "lerr": 0, "bpass": 6200 // 1025, "berr": 0})

    def test_shifted_byte_lane_fails_only_the_bram(self):
        got = simulate(True)
        self.assertEqual(got["lerr"], 0)
        self.assertGreater(got["berr"], 0)


@unittest.skipUnless(shutil.which("yosys"), "yosys が無い")
class SynthTest(unittest.TestCase):
    def test_rams_go_to_lutram_and_a_bram_with_byte_enables(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = os.path.join(tmp, "top.json")
            reads = " ".join(SOURCES)
            subprocess.run(["yosys", "-q", "-p", f"read_verilog -sv -DHW_BUILD=32'h1 {reads}; "
                            f"synth_gowin -family gw2a -top hw_top -json {out}"], check=True, capture_output=True)
            with open(out) as f:
                cells = list(json.load(f)["modules"]["hw_top"]["cells"].values())
        types = [c["type"] for c in cells]
        self.assertEqual(types.count("RAM16SDP4"), 2)
        self.assertEqual([t for t in types if t in hw.BRAMS], ["SDPX9B"])
        bram = next(c for c in cells if c["type"] == "SDPX9B")
        # 書く口の番地 ADA の下の 4 ビットがバイトの口。どれも回路の信号 (数の番号) につながり、0・1 に固まっていない
        self.assertTrue(all(isinstance(bit, int) for bit in bram["connections"]["ADA"][:4]), bram["connections"]["ADA"][:4])
        self.assertEqual(int(bram["parameters"]["BIT_WIDTH_0"], 2), 36)


if __name__ == "__main__":
    unittest.main()
