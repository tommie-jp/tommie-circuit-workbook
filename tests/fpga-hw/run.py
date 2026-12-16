"""Tang Nano 20K の実機テスト。python3 -I tests/fpga-hw/run.py [題の id ...] [--la] [--broken] [--port PORT]

終了コード: 0 = 全部合格、1 = 不合格あり、2 = 測れない物あり
"""
import argparse
import datetime
import fcntl
import importlib.util
import json
import os
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402
import hw_jtag  # noqa: E402

HERE = os.path.dirname(os.path.realpath(__file__))
WORDS = {"pass": "合格", "fail": "不合格", "error": "測れない", "built": "ビルドだけ"}


def load_cases():
    cases = {}
    for name in sorted(os.listdir(os.path.join(HERE, "cases"))):
        if name.endswith(".py"):
            spec = importlib.util.spec_from_file_location("case_" + name[:-3].replace("-", "_"),
                                                          os.path.join(HERE, "cases", name))
            module = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(module)
            cases[module.ID] = module
    return cases


def uses_la(case):
    """FPGA の中のロジックアナライザ (波形の治具) で記録して照合する題か"""
    return "tests/fpga-hw/rtl/hw-wave.v" in case.VERILOG


def select(cases, ids, la_only):
    """回す題の id。ids を省くと全部"""
    return [i for i in ids or cases if not la_only or uses_la(cases[i])]


def run_case(case, args):
    """戻り値は記録する辞書。status は pass・fail・error (測れない)"""
    record = {"id": case.ID, "broken": args.broken, "time": datetime.datetime.now().astimezone().isoformat(timespec="seconds")}
    board = None
    try:
        fs, mark = hw.build(case, args.broken)
        record["build"] = f"{mark:08x}"
        if args.build_only:
            return {**record, "status": "built"}
        import serial
        name = hw.find_port(args.port)
        hw.load(fs)
        try:
            with serial.Serial(name, hw.BAUD, timeout=0.2, exclusive=True) as port:
                board = hw_jtag.JtagBoard(port, case, mark) if hasattr(case, "JTAG") else hw.Board(port, case.ID, mark)
                board.drain()
                board.identify()
                case.check(board)
        except (serial.SerialException, OSError) as e:
            raise hw.CannotMeasure(f"シリアルポート {name}: {e}") from e
        status, message = "pass" if all(r["ok"] for r in board.results) else "fail", None
    except hw.CannotMeasure as e:
        status, message = "error", str(e)
    except AssertionError as e:
        status, message = "fail", str(e)
    return {**record, "status": status, "message": message, "results": board.results if board else []}


def show(record):
    word = WORDS[record["status"]]
    print(f"{record['id']}: {word} (build {record.get('build', '-')}{'、わざと壊した回路' if record['broken'] else ''})")
    for r in record.get("results", []):
        print(f"  {'ok' if r['ok'] else 'NG'}  {r['name']}: {str(r['got'])[:80]} (期待 {str(r['want'])[:80]})")
    if record.get("message"):
        print(f"  {record['message']}")


def main():
    cases = load_cases()
    parser = argparse.ArgumentParser(description="Tang Nano 20K の実機テスト")
    parser.add_argument("ids", nargs="*", help=f"題の id。省くと全部 ({' '.join(cases)})")
    parser.add_argument("--la", action="store_true", help="中のロジックアナライザで波形を照合する題だけ")
    parser.add_argument("--broken", action="store_true", help="わざと壊した回路を書く (不合格になるのが正しい)")
    parser.add_argument("--build-only", action="store_true", help="ビットストリームを作るだけで、書き込まない")
    parser.add_argument("--port", help="UART のポート。省くと by-id から探す")
    args = parser.parse_args()
    unknown = [i for i in args.ids if i not in cases]
    if unknown:
        parser.error(f"試験の無い題: {' '.join(unknown)}")
    ids = select(cases, args.ids, args.la)
    if not ids:
        parser.error("--la に合う題が無い")

    out = os.path.join(hw.ROOT, "out", "fpga-hw")
    os.makedirs(out, exist_ok=True)
    # ボードは 1 枚。別の作業ツリーから同時に動かさない
    with open(os.path.join(tempfile.gettempdir(), "tommie-fpga-hw.lock"), "w") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            print("別の実機テストが動いている", file=sys.stderr)
            return 2
        records = []
        for i in ids:
            record = run_case(cases[i], args)
            show(record)
            records.append(record)
            with open(os.path.join(out, f"{i}{'-broken' if args.broken else ''}.json"), "w") as f:
                json.dump(record, f, ensure_ascii=False, indent=2)
    print("まとめ: " + "、".join(f"{word} {' '.join(hit)}" for status, word in WORDS.items()
                               if (hit := [r["id"] for r in records if r["status"] == status])))
    statuses = {r["status"] for r in records}
    return 2 if "error" in statuses else 1 if "fail" in statuses else 0


if __name__ == "__main__":
    sys.exit(main())
