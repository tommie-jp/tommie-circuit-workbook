"""11-1 TD4: JTAG でプログラムを入れて 1 命令ずつ進め、Python のモデルと毎回のレジスタを突き合わせる"""
import random

import hw
import hw_jtag
import td4
import td4dbg

ID = "11-1"
VERILOG, CST = td4.VERILOG, td4dbg.Circuit.CST
# わざと壊す: PC が 2 ずつ進む
BREAK = ("06-fpga/11-cpu/sim/01-td4-architecture.v", "q <= q + 4'd1;", "q <= q + 4'd2;")
PROGRAMS, STEPS = 8, 40
CORNERS = [dict(a=3, b=12, out=5, pc=9, c=0), dict(a=15, b=15, out=15, pc=15, c=0), dict(a=14, b=2, out=7, pc=0, c=1),
           dict(a=15, b=4, out=1, pc=6, c=1), dict(a=15, b=15, out=0, pc=11, c=1),
           dict(a=15, b=15, out=15, pc=3, c=1)]     # 命令を流し込む形では作れなかった状態


def model(state, op, inp):
    """TD4 の 1 命令。state と戻り値は a・b・out・pc・c の辞書。命令表 (5-8) から書き、Verilog は写していない"""
    code, im = op >> 4, op & 15
    to_pc = code >= 12
    source = 0 if to_pc else (state["a"], state["b"], inp, 0)[code & 3]
    total = source + im
    after = {**state, "pc": (state["pc"] + 1) % 16, "c": total >> 4}
    if not to_pc:
        return {**after, ("a", "b", "out")[code >> 2]: total & 15}
    is_taken = code & 1 or not state["c"]       # JMP か、桁上げ無しの JNC
    return {**after, "pc": im} if is_taken else after


class Board(hw.Board):
    """回路IDとビルドIDも測定も JTAG なので、シリアルポートは使わない。回路IDとビルドIDは check の頭で確かめる"""

    def identify(self):
        pass


def check_registers(board, dbg):
    for want in CORNERS:
        board.equal(f"レジスタに書く {want}", dbg.set_registers(**want).registers(), want)


def check_steps(board, dbg):
    rand = random.Random(11)
    for n in range(PROGRAMS):
        program, inp = [rand.randrange(256) for _ in range(16)], rand.randrange(16)
        dbg.set_program(program)
        dbg.set_input(inp)
        state = dbg.reset().registers()
        want = [state]
        got = [state]
        for _ in range(STEPS):
            want.append(model(want[-1], program[want[-1]["pc"]], inp))
            got.append(dbg.step().registers())
        bad = next((i for i, pair in enumerate(zip(got, want)) if pair[0] != pair[1]), None)
        board.equal(f"でたらめなプログラム {n + 1} の {STEPS} 命令 (最初に違った所)",
                    "全部同じ" if bad is None else f"{bad} 命令目 {got[bad]} (期待 {want[bad]})", "全部同じ")


def check_run(board, dbg):
    """5 回足して 6 番地で止まる。数えたクロックまで合うか"""
    dbg.set_program(td4.assemble("MOV A, 11\nloop: ADD A, 1\nMOV B, A\nOUT B\nADD A, 0\nJNC loop\nJMP 6"))
    dbg.reset()
    dbg.set_breaks([3])
    dbg.run()
    hits = []
    for _ in range(3):
        hits.append(dbg.wait().a)
        dbg.run()
    board.equal("ブレークポイントで止まるたびの A", hits, [12, 13, 14])
    dbg.wait()
    dbg.set_breaks([])
    dbg.reset()
    dbg.step(1 + 3 * 5 + 2)
    board.equal("まとめて進めたときのクロック", dbg.cycles(), 18)
    dbg.run()
    board.equal("走っている間は書けない", dbg.state().is_halted, False)
    dbg.halt()


def check_debugger(board, dbg):
    dbg.set_speed(1e6)
    dbg.halt()
    check_registers(board, dbg)
    check_steps(board, dbg)
    check_run(board, dbg)


def check(board):
    with hw_jtag.Link(hw_jtag.openocd_args(hw_jtag.SERVE)) as link:
        dbg = td4.Debugger(link)
        dbg.identify(board.build_mark)
        try:
            check_debugger(board, dbg)
        except td4.DebugError as e:             # 止まらない・止まっているはずなのに走っている
            raise AssertionError(str(e)) from e
