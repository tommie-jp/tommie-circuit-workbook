"""Tang Nano 20K の実機テスト。python3 -I tests/fpga-hw/run.py [題の id ...] [--la] [--broken] [--port PORT]

終了コード: 0 = 全部合格、1 = 不合格あり、2 = 測れない物あり
"""
import argparse
import datetime
import importlib.util
import json
import os
import sys
import time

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
            for case in getattr(module, "CASES", [module]):     # 表の file は 1 つで何題も持つ
                if case.ID in cases:
                    raise ValueError(f"題の ID が 2 つある: {case.ID}")
                cases[case.ID] = case
    return cases


def uses_la(case):
    """FPGA の中のロジックアナライザ (波形の治具) で記録して照合する題か"""
    return "tests/fpga-hw/rtl/hw-wave.v" in case.VERILOG


def select(cases, ids, la_only):
    """回す題の id。ids を省くと、長い物 (SLOW) を除いた全部"""
    quick = [i for i, case in cases.items() if not getattr(case, "SLOW", False)]
    return [i for i in ids or quick if not la_only or uses_la(cases[i])]


def make_board(case, port, mark):
    if hasattr(case, "Board"):
        return case.Board(port, case.ID, mark)
    return hw_jtag.JtagBoard(port, case, mark) if hasattr(case, "JTAG") else hw.Board(port, case.ID, mark)


def run_case(case, args):
    """1 題を測り、かかった秒数 (ビルド・書き込み・やり直しを含む) を seconds に残す"""
    start = time.monotonic()
    record = retry_silent(case, args)
    return {**record, "seconds": round(time.monotonic() - start, 1)}


def retry_silent(case, args):
    """1 字も届かなければ、BL616 を再起動して一度だけやり直す。再起動したことは usb_restarted に残す"""
    record = measure(case, args)
    if not record.pop("silent", False):
        return record
    first = record["message"]
    print(f"{case.ID}: ボードから字が来ない。USB シリアルのチップ (BL616) を再起動してやり直す", flush=True)
    try:
        hw.restart_usb(hw.find_port(args.port))
    except hw.CannotMeasure as e:
        return {**record, "message": f"{first}\n  自動の再起動もできなかった: {e}"}
    again = measure(case, args)
    again.pop("silent", None)
    return {**again, "usb_restarted": first}


def measure(case, args):
    """戻り値は記録する辞書。status は pass・fail・error (測れない)。1 字も届かなかったときは silent を付ける"""
    record = {"id": case.ID, "broken": args.broken, "time": datetime.datetime.now().astimezone().isoformat(timespec="seconds")}
    board, is_silent = None, False
    try:
        fs, mark = hw.build(case, args.broken)
        record["build"] = f"{mark:08x}"
        if args.build_only:
            return {**record, "status": "built"}
        import serial
        name = hw.find_port(args.port)
        record = {**record, "environment": hw.environment(name)}
        prepared = case.prepare() if hasattr(case, "prepare") else None
        hw.load(fs)
        try:
            with serial.Serial(name, hw.BAUD, timeout=0.2, exclusive=True) as port:
                board = make_board(case, port, mark)
                board.prepared = prepared
                board.drain()
                board.identify()
                case.check(board)
        except (serial.SerialException, OSError) as e:
            raise hw.CannotMeasure(f"シリアルポート {name}: {e}") from e
        status, message = "pass" if all(r["ok"] for r in board.results) else "fail", None
    except hw.CannotMeasure as e:
        status, message = "error", str(e)
        is_silent = isinstance(e, hw.SerialSilent)
    except AssertionError as e:
        status, message = "fail", str(e)
    return {**record, "status": status, "message": message, "results": board.results if board else [],
            **({"silent": True} if is_silent else {})}


def show(record):
    """画面に出す行。記録のテキスト (<題>.txt) も、この行から作る"""
    word = WORDS[record["status"]]
    seconds = f"、{record['seconds']:g} 秒" if "seconds" in record else ""
    lines = [f"{record['id']}: {word} (build {record.get('build', '-')}{'、わざと壊した回路' if record['broken'] else ''}{seconds})"]
    env = record.get("environment")
    if env:
        lines += [f"  ポート {env['port']} ({env['device']})・{env['os']}{'・WSL2' if env['wsl'] else ''}・Python {env['python']}"]
    lines += [f"  {'ok' if r['ok'] else 'NG'}  {r['name']}: {str(r['got'])[:80]} (期待 {str(r['want'])[:80]})"
              for r in record.get("results", [])]
    if record.get("usb_restarted"):
        lines += ["  USB シリアルのチップを再起動して、やり直した結果"]
    if record.get("message"):
        lines += [f"  {record['message']}"]
    return lines


def text_log(record, lines):
    """人が読む記録。画面の行の前に日時、後に道具の版を足す。数を機械で集めるときは同じ名前の .json を読む"""
    env = record.get("environment") or {}
    tools = [f"  {line}" for line in env.get("tools", "").splitlines()]
    return "\n".join([f"日時 {record['time']}", *lines, *(["道具の版", *tools] if tools else [])]) + "\n"


def main():
    cases = load_cases()
    parser = argparse.ArgumentParser(description="Tang Nano 20K の実機テスト")
    parser.add_argument("ids", nargs="*", help=f"題の id。省くと、長い物 (-long・-wait・16-5-clk) を除いた全部 ({' '.join(cases)})")
    parser.add_argument("--la", action="store_true", help="中のロジックアナライザで波形を照合する題だけ")
    parser.add_argument("--broken", action="store_true", help="わざと壊した回路を書く (不合格になるのが正しい)")
    parser.add_argument("--build-only", action="store_true", help="ビットストリームを作るだけで、書き込まない")
    parser.add_argument("--port", help="UART のポート。省くと by-id から探す")
    parser.add_argument("--show-ids", action="store_true",
                        help="フラッシュの固有 ID とポート名の製造番号を伏せずに出す (画面と記録の両方)。省くと頭だけ残して伏せる")
    args = parser.parse_args()
    unknown = [i for i in args.ids if i not in cases]
    if unknown:
        parser.error(f"試験の無い題: {' '.join(unknown)}")
    ids = select(cases, args.ids, args.la)
    if not ids:
        parser.error("--la に合う題が無い")

    out = os.path.join(hw.ROOT, "out", "fpga-hw")
    os.makedirs(out, exist_ok=True)
    try:
        lock = hw.lock_board()
    except hw.CannotMeasure as e:
        print(e, file=sys.stderr)
        return 2
    start = time.monotonic()
    with lock:
        records, logs = [], []
        for i in ids:
            record = run_case(cases[i], args)
            record = record if args.show_ids else hw.hide_ids(record)
            lines = show(record)
            print("\n".join(lines))
            records.append(record)
            name = os.path.join(out, f"{i}{'-broken' if args.broken else ''}")
            with open(f"{name}.json", "w") as f:
                json.dump(record, f, ensure_ascii=False, indent=2)
            with open(f"{name}.txt", "w") as f:
                f.write(text_log(record, lines))
            logs.append(os.path.relpath(f"{name}.txt", os.getcwd()))
    print("まとめ: " + "、".join(f"{word} {' '.join(hit)}" for status, word in WORDS.items()
                               if (hit := [r["id"] for r in records if r["status"] == status])))
    print(f"かかった時間: 合計 {time.monotonic() - start:.1f} 秒 ({len(records)} 題)")
    print("記録 (テキスト): " + " ".join(logs))
    restarted = [r["id"] for r in records if r.get("usb_restarted")]
    if restarted:
        print(f"USB シリアルのチップを再起動した題: {' '.join(restarted)}")
    statuses = {r["status"] for r in records}
    return 2 if "error" in statuses else 1 if "fail" in statuses else 0


if __name__ == "__main__":
    sys.exit(main())
