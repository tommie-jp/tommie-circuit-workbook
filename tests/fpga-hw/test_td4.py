"""TD4 のデバッガを、ボード無しで確かめる。python3 -I tests/fpga-hw/test_td4.py"""
import itertools
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
import unittest.mock

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402
import hw_jtag  # noqa: E402
import run  # noqa: E402
import td4  # noqa: E402
import td4dbg  # noqa: E402

CASE = run.load_cases()["11-1"]


class SoftwareTest(unittest.TestCase):
    def test_injected_instructions_reach_every_writable_state(self):
        start = dict(a=6, b=9, out=3, pc=5, c=1)
        for a, b, out, pc, c in itertools.product(range(16), range(16), range(16), (0, 7, 15), (0, 1)):
            want = dict(a=a, b=b, out=out, pc=pc, c=c)
            if c and a == b == out == 15:
                with self.assertRaises(td4.DebugError):
                    td4.inject_ops(**want)
                continue
            state = start
            for op in td4.inject_ops(**want):
                state = CASE.model(state, op, 10)
            self.assertEqual(state, want)

    def test_state_that_cannot_be_written_is_never_reached(self):
        """桁上げが 1 で全部 15 の状態には、どの命令でも入れない"""
        for a, b, out, c, inp, op in itertools.product((14, 15), (14, 15), (14, 15), (0, 1), (14, 15), range(256)):
            after = CASE.model(dict(a=a, b=b, out=out, pc=0, c=c), op, inp)
            self.assertNotEqual((after["a"], after["b"], after["out"], after["c"]), (15, 15, 15, 1))

    def test_disassembled_program_assembles_back(self):
        ops = [op for op in range(256) if ".db" not in td4.disassemble(op) and "+" not in td4.disassemble(op)]
        self.assertEqual([td4.assemble(td4.disassemble(op))[0] for op in ops], ops)
        self.assertEqual(td4.disassemble(0x43), "MOV B, A + 3")

    def test_files_that_are_not_programs_are_refused(self):
        with tempfile.TemporaryDirectory() as tmp:
            for name, text in (("a.hex", "00 " * 17), ("b.hex", "xyz"), ("c.s", "FLY A"), ("d.hex", "1FF")):
                path = os.path.join(tmp, name)
                with open(path, "w") as f:
                    f.write(text)
                with self.assertRaises(td4.DebugError, msg=name):
                    td4.Debugger(None).set_program(td4dbg.read_program(path))
        with self.assertRaises(td4.DebugError):
            td4dbg.read_program("/no/such/file.s")

    def test_dead_link_is_not_measured(self):
        for command in (["true"], ["echo", "Error: unable to open ftdi device"], ["no-such-program"]):
            with self.assertRaises(hw.CannotMeasure), hw_jtag.Link(command) as link:
                link.transact([(0, None)])

    def test_silent_link_times_out(self):
        with self.assertRaises(hw.CannotMeasure), hw_jtag.Link(["sleep", "30"], timeout=0.2) as link:
            link.transact([(0, None)])


@unittest.skipUnless(shutil.which("iverilog"), "iverilog が無い")
class CircuitTest(unittest.TestCase):
    def setUp(self):
        self.link = self.enterContext(td4dbg.sim_link())
        self.dbg = td4.Debugger(self.link)

    def execute(self, *lines):
        return [td4dbg.execute(self.dbg, line) for line in lines]

    def test_same_checks_as_the_board_pass(self):
        board = hw.Board(None, CASE.ID, 1)
        self.dbg.identify(1)
        CASE.check_debugger(board, self.dbg)
        self.assertEqual([r for r in board.results if not r["ok"]], [])
        self.assertEqual(len(board.results), len(CASE.CORNERS) + CASE.PROGRAMS + 3)

    def test_starts_running_the_program_of_11_1(self):
        first = self.dbg.cycles()
        self.assertGreater(self.dbg.cycles(), first)
        self.assertEqual(self.dbg.program()[:4], [0x01, 0x40, 0x90, 0xF0])

    def test_running_cpu_refuses_writes(self):
        before = self.dbg.program()
        for line in ("set a 1", "poke 0 0xF0", "step", "run"):
            with self.assertRaisesRegex(td4.DebugError, "halt"):
                self.execute(line)
        self.link.transact([(td4.PROG, 0xFF), (td4.INJECT, 0x3F)])      # CLI を通さなくても、回路が断る
        self.assertEqual(self.dbg.program(), before)

    def test_set_keeps_the_other_registers(self):
        self.dbg.halt()
        self.dbg.set_registers(a=15, b=2, out=9, pc=7, c=1)
        self.assertEqual(self.dbg.set_registers(b=4).registers(), dict(a=15, b=4, out=9, pc=7, c=1))

    def test_cycles_count_instructions_but_not_injected_ones(self):
        self.execute("reset", "step 5", "set a 3")
        self.assertEqual(self.dbg.cycles(), 5)

    def test_run_leaves_a_breakpoint_and_step_stops_at_one(self):
        self.execute("halt", "reset", "break 0 2", "run")
        self.assertEqual(self.dbg.wait().pc, 2)
        stopped = self.dbg.step(10)
        self.assertEqual((stopped.pc, stopped.at_break), (0, True))
        self.assertIn("無し", self.execute("break clear")[0])

    def test_writing_a_register_ends_the_breakpoint_stop(self):
        self.execute("halt", "reset", "break 2", "run")
        self.assertTrue(self.dbg.wait().at_break)
        self.assertFalse(self.dbg.set_registers(a=3).at_break)
        self.assertIn("[停止]", self.execute("regs")[0])

    def test_input_comes_from_pins_or_jtag(self):
        self.execute("halt")
        self.assertEqual(self.dbg.state().inp, 5)                       # 試験台の DIP スイッチ
        self.assertIn("IN=9", self.execute("in 9")[0])
        self.assertIn("IN=5", self.execute("in pins")[0])

    def test_misuse_is_explained(self):
        self.execute("halt")
        for line in ("fly", "set", "set a", "set x 1", "set a 16", "set a 1 a 2", "poke 15 1 2", "poke 0", "break 16",
                     "in 16", "speed 0", "speed nan", "step -1", "step x", "halt 3"):
            with self.assertRaises(td4.DebugError, msg=line):
                self.execute(line)

    def test_broken_circuit_fails_the_checks(self):
        name, old, new = CASE.BREAK
        root = hw.ROOT
        with tempfile.TemporaryDirectory() as tmp:
            for path in (*td4.VERILOG, "tests/fpga-hw/rtl/hw-jtag-model.v", "tests/fpga-hw/rtl/td4-debug-tb.v"):
                os.makedirs(os.path.dirname(os.path.join(tmp, path)), exist_ok=True)
                with open(os.path.join(root, path)) as f:
                    text = f.read()
                if path == name:
                    self.assertEqual(text.count(old), 1)
                    text = text.replace(old, new)
                with open(os.path.join(tmp, path), "w") as f:
                    f.write(text)
            with unittest.mock.patch.object(hw, "ROOT", tmp), td4dbg.sim_link() as link:
                board = hw.Board(None, CASE.ID, 1)
                with self.assertRaises(td4.Mismatch):                   # 書いた PC にならないので、最初の set で止まる
                    CASE.check_debugger(board, td4.Debugger(link))


class CommandLineTest(unittest.TestCase):
    def test_exit_codes(self):
        cli = [sys.executable, "-I", os.path.join(os.path.dirname(os.path.realpath(__file__)), "td4dbg.py"), "--sim"]
        for line, code in (("halt; regs", 0), ("step", 1)):
            self.assertEqual(subprocess.run([*cli, line], capture_output=True).returncode, code)


if __name__ == "__main__":
    unittest.main()
