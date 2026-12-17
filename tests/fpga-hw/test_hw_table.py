"""表で足した題を、ボード無しで確かめる。python3 -I tests/fpga-hw/test_hw_table.py [題の id ...]"""
import concurrent.futures
import os
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402
import hw_table  # noqa: E402
import hw_wave as wave  # noqa: E402
import run  # noqa: E402

ONLY = []
CASES = {i: c for i, c in run.load_cases().items() if hasattr(c, "FROM_TABLE")}


def golden(case, verilog):
    return wave.simulate(verilog, case.STIM, case.STIM_BITS, wave.width(case.SIGNALS), case.DEPTH, case.DATA, case.EVERY)


def problem(case):
    """表の 1 件の問題を字で返す。無ければ None"""
    try:
        good = golden(case, case.VERILOG)
        wave.check_known(good, case.SIGNALS)
        name, old, new = case.BREAK
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "broken.v")
            with open(os.path.join(hw.ROOT, name)) as src, open(path, "w") as dst:
                dst.write(src.read().replace(old, new))
            bad = golden(case, [path if n == name else n for n in case.VERILOG])
    except hw.CannotMeasure as e:
        return str(e)
    probes = [int(row.replace("x", "0").replace("z", "0"), 2) for row in bad]
    if wave.first_diff(probes, good, case.SIGNALS) is None:
        return "壊した回路の波形が、期待値と同じ"
    stuck = [name for name, _ in case.SIGNALS if name and len({wave.split(r, case.SIGNALS)[name] for r in good}) == 1]
    return f"動かない信号: {stuck}" if set(stuck) - {n for n, _ in case.SIGNALS if n.startswith("same") or n in case.STEADY} else None


class TableTest(unittest.TestCase):
    @unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
    def test_every_case_is_known_and_finds_its_broken_circuit(self):
        chosen = {i: c for i, c in CASES.items() if not ONLY or i in ONLY}
        with concurrent.futures.ThreadPoolExecutor() as pool:
            found = dict(zip(chosen, pool.map(problem, chosen.values())))
        self.assertEqual({i: p for i, p in found.items() if p}, {})

    def test_misspelled_input_and_bad_depth_are_refused(self):
        def make(**given):
            return hw_table.case("x", ["a.v"], [("go", 1), ("d", 4)], [("q", 1)], "", (0, "", ""), **given)
        for given in ({"rates": {"og": 1}}, {"rates": {"d": 0.5}}, {"rows": [{"og": 1}]}, {"depth": 3000}):
            with self.subTest(given), self.assertRaises(ValueError):
                make(**given)

    def test_small_inputs_are_tried_in_every_combination(self):
        stim = hw_table.make_stim("x", [("a", 4), ("b", 4)], 1024, {}, [])
        self.assertEqual((stim[0], set(stim), len(stim)), (0, set(range(256)), 1024))

    def test_rows_come_first_and_names_are_packed_from_the_low_bit(self):
        stim = hw_table.make_stim("x", [("a", 4), ("go", 1)], 16, {"go": 0}, [{"a": 3, "go": 1}, {"go": 1}])
        self.assertEqual(stim[:3], [0, 0x13, 0x10])
        self.assertTrue(all(w < 16 for w in stim[3:]))


if __name__ == "__main__":
    ONLY = [a for a in sys.argv[1:] if not a.startswith("-")]
    unittest.main(argv=sys.argv[:1])
