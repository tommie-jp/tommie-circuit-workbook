"""Tang Nano 20K の TD4 を JTAG で操作する CLI。python3 -I tests/fpga-hw/td4dbg.py [--load | --sim] [命令 ; 命令 ...]

命令を省くと、1 行ずつ打てる。終了コード: 0 = できた、1 = 使い方の誤り、2 = つながらない
"""
import argparse
import contextlib
import inspect
import os
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402
import hw_jtag  # noqa: E402
import td4  # noqa: E402

HELP = """\
  regs                レジスタと、次に実行する命令 (走っていても読める)
  halt / run          止める / 再開する
  step [数]           1 命令 (か、その数だけ) 進める
  trace [数]          1 命令ずつ進めて、毎回のレジスタを出す
  wait [秒]           ブレークポイントで止まるまで待つ (既定 5 秒)
  reset               リセットして止めておく
  set a 5             レジスタに書く。a b out pc c。「set a 5 b 3」のように並べてよい
  list                プログラム。> は次の命令、* はブレークポイント
  load ファイル       アセンブリ (.s) か 16 進 (.hex) を入れてリセットする
  poke 番地 値 ...    プログラムの語を書く
  break [番地 ...]    ブレークポイントを足す。番地を省くと一覧。break clear で全部消す
  in 値 / in pins     IN の値を決める / DIP スイッチに戻す
  speed [Hz]          走る速さ
  help / quit"""


def number(text):
    try:
        return int(text, 0)
    except ValueError:
        raise td4.DebugError(f"数ではない: {text}") from None


def decimal(text):
    try:
        return float(text)
    except ValueError:
        raise td4.DebugError(f"数ではない: {text}") from None


def show_state(state):
    mark = "ブレークポイントで停止" if state.at_break else "停止" if state.is_halted else "実行中"
    return (f"PC={state.pc:X} A={state.a:X} B={state.b:X} OUT={state.out:X} C={state.c} IN={state.inp:X}  "
            f"次: {td4.disassemble(state.op)}  [{mark}]")


def read_program(path):
    try:
        with open(path, encoding="utf-8") as f:
            text = f.read()
    except (OSError, UnicodeDecodeError) as e:
        raise td4.DebugError(f"{path} を読めない: {e}") from None
    if not path.endswith(".hex"):
        return td4.assemble(text)
    try:
        words = [int(w, 16) for line in text.splitlines() for w in line.split("//")[0].split()]
    except ValueError as e:
        raise td4.DebugError(f"{path} は 16 進の並びではない: {e}") from None
    if len(words) > 16:
        raise td4.DebugError(f"{path} は {len(words)} 語。TD4 は 16 語まで")
    return words + [0] * (16 - len(words))


def cmd_regs(dbg):
    state, cycles = dbg.state(), dbg.cycles()
    return f"{show_state(state)}  {cycles} クロック目"


def cmd_list(dbg):
    pc, breaks = dbg.state().pc, dbg.breaks()
    return "\n".join(f"{'>' if n == pc else ' '}{'*' if n in breaks else ' '} {n:X}: {op:02X}  {td4.disassemble(op)}"
                     for n, op in enumerate(dbg.program()))


def cmd_trace(dbg, count="16"):
    return "\n".join(show_state(dbg.step()) for _ in range(number(count)))


def cmd_set(dbg, *pairs):
    names = [name.lower() for name in pairs[::2]]
    if not pairs or len(pairs) % 2 or set(names) - set(td4.REGISTERS) or len(set(names)) != len(names):
        raise td4.DebugError("set レジスタ 値 ... と書く。レジスタは " + " ".join(td4.REGISTERS))
    return show_state(dbg.set_registers(**dict(zip(names, map(number, pairs[1::2])))))


def cmd_load(dbg, path):
    words = read_program(path)
    dbg.halt()
    dbg.set_program(words)
    dbg.reset()
    return cmd_list(dbg)


def cmd_break(dbg, *addrs):
    if addrs:
        dbg.set_breaks([] if addrs == ("clear",) else [*dbg.breaks(), *map(number, addrs)])
    return "ブレークポイント: " + (" ".join(f"{n:X}" for n in dbg.breaks()) or "無し")


def cmd_run(dbg):
    dbg.run()
    return f"再開 ({dbg.speed():g} Hz)"


def cmd_poke(dbg, addr, *values):
    if not values:
        raise td4.DebugError("poke 番地 値 ... と書く")
    dbg.set_program([number(v) for v in values], number(addr))
    return cmd_list(dbg)


def cmd_in(dbg, value):
    dbg.set_input(None if value == "pins" else number(value))
    return show_state(dbg.state())


def cmd_speed(dbg, hz=None):
    return f"{dbg.speed() if hz is None else dbg.set_speed(decimal(hz)):g} Hz"


COMMANDS = {
    "regs": cmd_regs, "list": cmd_list, "trace": cmd_trace, "set": cmd_set, "load": cmd_load, "break": cmd_break,
    "run": cmd_run, "poke": cmd_poke, "in": cmd_in, "speed": cmd_speed,
    "halt": lambda dbg: show_state(dbg.halt()), "reset": lambda dbg: show_state(dbg.reset()),
    "step": lambda dbg, count="1": show_state(dbg.step(number(count))),
    "wait": lambda dbg, seconds="5": show_state(dbg.wait(decimal(seconds))),
    "help": lambda dbg: HELP,
}


def execute(dbg, line):
    """1 行を実行して、見せる字を返す"""
    name, *args = line.split()
    if name not in COMMANDS:
        raise td4.DebugError(f"知らない命令: {name} (help で一覧)")
    command = COMMANDS[name]
    try:
        inspect.signature(command).bind(dbg, *args)
    except TypeError:
        raise td4.DebugError(f"{name} の引数の数が違う (help で一覧)") from None
    return command(dbg, *args)


def interact(dbg):
    print("help で命令の一覧、quit で終わる")
    while True:
        try:
            line = input("td4> ").strip()
        except (EOFError, KeyboardInterrupt):
            print()
            return
        if line in ("quit", "exit"):
            return
        if line:
            try:
                print(execute(dbg, line))
            except (td4.DebugError, td4.Mismatch) as e:
                print(e)


@contextlib.contextmanager
def sim_link():
    """ボードの代わりに、同じ回路のシミュレーションとつなぐ"""
    names = ["tests/fpga-hw/rtl/hw-jtag-model.v", *td4.VERILOG, "tests/fpga-hw/rtl/td4-debug-tb.v"]
    with tempfile.TemporaryDirectory() as tmp:
        out = os.path.join(tmp, "tb")
        hw.sh(["iverilog", "-g2012", "-DHW_BUILD=32'h1", "-s", "tb_td4", "-o", out,
               *(os.path.join(hw.ROOT, n) for n in names)], tmp, "iverilog.log")
        with hw_jtag.Link(["vvp", "-n", out]) as link:
            yield link


@contextlib.contextmanager
def board_link():
    with hw.lock_board(), hw_jtag.Link(hw_jtag.openocd_args(hw_jtag.SERVE)) as link:
        yield link


class Circuit:
    """hw.build に渡す、書き込む回路"""
    ID, VERILOG, CST = td4.ID, td4.VERILOG, ["06-fpga/08-fpga-board/sim/22-td4-on-fpga-20k.cst"]


def main():
    parser = argparse.ArgumentParser(description="Tang Nano 20K の TD4 を JTAG で操作する", epilog="命令:\n" + HELP,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    where = parser.add_mutually_exclusive_group()
    where.add_argument("--load", action="store_true", help="先にデバッグ回路をビルドして SRAM に書き込む")
    where.add_argument("--sim", action="store_true", help="ボードの代わりにシミュレーションとつなぐ")
    parser.add_argument("command", nargs="*", help="命令。; で区切って並べられる (引用符で囲む)。省くと 1 行ずつ打つ")
    args = parser.parse_args()
    mark = None
    try:
        if args.load:
            fs, mark = hw.build(Circuit, False)
            with hw.lock_board():
                hw.load(fs)
        with sim_link() if args.sim else board_link() as link:
            dbg = td4.Debugger(link)
            dbg.identify(mark)
            if not args.command:
                interact(dbg)
            for line in filter(str.strip, " ".join(args.command).split(";")):
                print(execute(dbg, line))
    except (td4.DebugError, td4.Mismatch) as e:
        print(e, file=sys.stderr)
        return 1
    except hw.CannotMeasure as e:
        print(e, file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
