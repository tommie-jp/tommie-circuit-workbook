"""JTAG で TD4 を止め、進め、読み書きする (rtl/td4-debug.v の相手)。CLI は td4dbg.py"""
import importlib.util
import os
import sys
import time
from dataclasses import dataclass

import hw
import hw_jtag

ID = "td4dbg"
CLOCK = 27_000_000
MIN_HALF = 4
VERILOG = ["tests/fpga-hw/rtl/hw-jtag.v", "06-fpga/11-cpu/sim/01-td4-architecture.v", "tests/fpga-hw/rtl/td4-debug.v"]
# 番地 (rtl/td4-debug.v と同じ)
STATE, CYCLES, CTRL, STEP, INJECT, BREAK, HALF, INPUT, PROG = 3, 4, 5, 6, 7, 8, 9, 10, 16
HALT, RUN, RESET = 1, 2, 4
MOV_A, MOV_B, OUT_IMM, JMP = 0x30, 0x70, 0xB0, 0xF0
ADD_A, ADD_B, OUT_B = 0x00, 0x50, 0x90
REGISTERS = ("a", "b", "out", "pc", "c")


class DebugError(Exception):
    """使い方の誤り (止めていない、値が範囲の外など)"""


class Mismatch(AssertionError):
    """渡した命令を CPU が正しく実行しなかった。実機テストでは不合格になる"""


def load_assembler():
    """11-6 のアセンブラ。命令表もここから借りる"""
    path = os.path.join(hw.ROOT, "06-fpga/11-cpu/sim/06-asm.py")
    spec = importlib.util.spec_from_file_location("td4_asm", path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module             # dataclass が型の名前を引くのに要る
    spec.loader.exec_module(module)
    return module


asm = load_assembler()
MNEMONICS = {code: (name, ops) for name, ops, code in asm.ISAS["td4"].table}


def disassemble(op):
    code, im = op >> 4, op & 15
    if code not in MNEMONICS:
        return f".db 0x{op:02X}"
    name, ops = MNEMONICS[code]
    text = f"{name} " + ", ".join(str(im) if o == asm.IMM else o for o in ops)
    # 引数に即値の無い命令でも、TD4 は下 4 ビットを足す
    return text if asm.IMM in ops or im == 0 else f"{text} + {im}"


def assemble(source):
    """アセンブリの字から 16 語"""
    isa = asm.ISAS["td4"]
    try:
        return asm.to_image(asm.assemble(source, isa)[0], isa)
    except asm.AsmError as e:
        raise DebugError(f"アセンブリの {e.line_no} 行目: {e.message}") from None


@dataclass(frozen=True)
class State:
    pc: int
    a: int
    b: int
    out: int
    c: int
    inp: int
    op: int
    is_halted: bool
    at_break: bool

    @classmethod
    def parse(cls, word):
        return cls(pc=word >> 12 & 15, a=word >> 8 & 15, b=word >> 4 & 15, out=word & 15, c=word >> 16 & 1,
                   inp=word >> 20 & 15, op=word >> 24 & 255,
                   is_halted=bool(word >> 17 & 1), at_break=bool(word >> 18 & 1))

    def registers(self):
        return {name: getattr(self, name) for name in REGISTERS}


def inject_ops(a, b, out, pc, c):
    """この状態にするために、ROM の代わりに渡す命令の列。
    命令は PC を 1 進めて桁上げも書き直すので、値を入れたあと、最後に PC と桁上げを合わせる"""
    if not c:
        return [MOV_A | a, MOV_B | b, OUT_IMM | out, JMP | pc]
    # 桁上げを立てる命令は、15 に足して 16 + 値 にする加算だけ。1 つ前の番地に飛んでから、その 1 命令で PC も合わせる
    back = JMP | (pc - 1) % 16
    if a < 15:
        return [MOV_B | b, OUT_IMM | out, MOV_A | 15, back, ADD_A | a + 1]
    if b < 15:
        return [MOV_A | a, OUT_IMM | out, MOV_B | 15, back, ADD_B | b + 1]
    if out < 15:
        return [MOV_A | a, MOV_B | b, back, OUT_B | out + 1]
    raise DebugError("A・B・OUT が全部 15 で桁上げが 1 の状態は、TD4 では作れない (桁上げの出る和は 14 まで)")


def check_range(name, value, top):
    if not 0 <= value <= top:
        raise DebugError(f"{name} は 0〜{top}: {value}")


class Debugger:
    def __init__(self, link):
        self.link = link

    def read(self, addr):
        return self.link.transact([(addr, None)])[0]

    def write(self, addr, value):
        return self.link.transact([(addr, value)])[0]

    def identify(self, mark=None):
        """TD4 のデバッグ回路が動いているかを確かめる。mark を渡すと、書いた回路そのものかも見る"""
        build, *words = self.link.transact([(0, None), (1, None), (2, None)])
        if words != hw_jtag.id_words(ID):
            raise hw.CannotMeasure("TD4 のデバッグ回路が動いていない。--load を付けて書き込む")
        if mark is not None and build != mark:
            raise hw.CannotMeasure(f"別の回路が動いている: build={build:08x} (書いたのは {mark:08x})")

    # --- 読む ---
    def state(self):
        return State.parse(self.read(STATE))

    def cycles(self):
        return self.read(CYCLES)

    def program(self):
        return self.link.transact([(PROG + n, None) for n in range(16)])

    def breaks(self):
        mask = self.read(BREAK)
        return [n for n in range(16) if mask >> n & 1]

    def speed(self):
        return CLOCK / (2 * self.read(HALF))

    # --- 実行 ---
    def wait(self, timeout=5.0):
        """止まるまで待つ"""
        end = time.monotonic() + timeout
        while not (state := self.state()).is_halted:
            if time.monotonic() > end:
                raise DebugError(f"{timeout:g} 秒待っても止まらない")
        return state

    def halt(self):
        self.write(CTRL, HALT)
        return self.wait()

    def reset(self):
        self.write(CTRL, RESET)
        return self.wait()

    def require_halted(self):
        if not (state := self.state()).is_halted:
            raise DebugError("走っている。先に halt で止める")
        return state

    def run(self):
        self.require_halted()
        self.write(CTRL, RUN)

    def step(self, count=1):
        check_range("命令の数", count, 65_535)
        self.require_halted()
        self.write(STEP, count)
        return self.wait()

    # --- 書く ---
    def set_registers(self, **changes):
        """レジスタを書く。言わなかったレジスタは元の値のまま"""
        for name, value in changes.items():
            check_range(name, value, 1 if name == "c" else 15)
        want = {**self.require_halted().registers(), **changes}
        for op in inject_ops(**want):
            self.write(INJECT, op)
        got = self.wait()
        if got.registers() != want:
            raise Mismatch(f"書いた値と違う: {got.registers()} (書いたのは {want})")
        return got

    def set_program(self, words, start=0):
        for word in words:
            check_range("語", word, 255)
        check_range("番地", start + len(words) - 1, 15)
        self.require_halted()
        got = self.link.transact([(PROG + start + n, word) for n, word in enumerate(words)])
        if got != list(words):
            raise hw.CannotMeasure(f"書いたプログラムと違う: {got}")

    def set_breaks(self, addrs):
        for addr in addrs:
            check_range("番地", addr, 15)
        self.write(BREAK, sum(1 << addr for addr in set(addrs)))

    def set_input(self, value):
        """IN の値。None ならピン (DIP スイッチ) に戻す"""
        if value is not None:
            check_range("IN", value, 15)
        self.write(INPUT, 0 if value is None else 16 | value)

    def set_speed(self, hz):
        if not 0.01 <= hz <= CLOCK / (2 * MIN_HALF):
            raise DebugError(f"速さは 0.01〜{CLOCK / (2 * MIN_HALF):g} Hz: {hz:g}")
        self.write(HALF, round(CLOCK / (2 * hz)))
        return self.speed()
