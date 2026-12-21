"""Apicula の HIL 試験 (examples/hil.v) を、Tang Nano 20K のボードの BL616 で回す。使い方は README.md の「Apicula の HIL」

    python3 -I tests/fpga-hw/apicula_hil.py --all                       # 20K の組を全部。道具は PATH のまま
    python3 -I tests/fpga-hw/apicula_hil.py --all --tools ~/tools/oss-cad-suite-20261220
    python3 -I tests/fpga-hw/apicula_hil.py --broken                    # 既知の不具合の組 (落ちるのが正しい)
    python3 -I tests/fpga-hw/apicula_hil.py gw2a-c osc                  # 組か試験を選ぶ
    python3 -I tests/fpga-hw/apicula_hil.py iob-ireg=/path/to/other.fs  # 別に作った物を、iob-ireg の正解で照合する

終了コード: 0 = 全部合格、1 = 不合格あり、2 = 測れない物あり (ビルド・書き込み・USB の失敗)
"""
import argparse
import glob
import json
import os
import re
import shutil
import subprocess
import sys
import threading
import time

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import hw  # noqa: E402

APICULA = os.path.expanduser(os.environ.get("APICULA", "~/tools/apicula"))   # git clone https://github.com/YosysHQ/apicula
WORKTREES = APICULA + "-hil"          # 道具ごとの作業ツリーを置く所
OUT = os.path.join(hw.ROOT, "out", "fpga-hw", "apicula")
SETTLE = 10        # 10 個目の tick の後の行を比べる (上流の Makefile と同じ)
TIMEOUT = 120      # その行がそろうまで待つ秒数
PORT_WAIT = 90     # ポートが見えるまで待つ秒数 (WSL2 なら、待つ間 usbipd attach を試す)
TICK = b"--- tick ---"
FEMTO = "femto"    # femto-riscv-18-test。tick を 1 個だけ待ち、行の順も比べる
WORDS = {"PASS": "合格", "FAIL": "不合格", "NOBUILD": "測れない (ビルドできない)",
         "NOLOAD": "測れない (書き込めない)", "NOOUTPUT": "測れない (字が来ない)"}


# ---- 道具 ----

def tool_env(tools):
    """tools (OSS CAD Suite の置き場) の bin を PATH の頭に置いた環境。None なら PATH のまま"""
    env = dict(os.environ)
    if tools:
        env["PATH"] = os.path.join(tools, "bin") + os.pathsep + env["PATH"]
    return env


def first_line(cmd, env):
    try:
        done = subprocess.run(cmd, capture_output=True, text=True, timeout=60, env=env)
    except (FileNotFoundError, subprocess.TimeoutExpired) as e:
        return f"動かない ({e})"
    lines = [line for line in (done.stdout + done.stderr).splitlines() if line.strip() and "Warning" not in line]
    return lines[0].strip() if lines else ""


def real_tool(name, env):
    """PATH の name の正体。~/tools の 1 行の包み (exec "...") はたどる"""
    path = shutil.which(name, path=env["PATH"])
    if path and os.path.getsize(path) < 1024:
        with open(path, errors="replace") as f:
            found = re.search(r'exec\s+"([^"]+)"', f.read())
        if found:
            path = os.path.expandvars(found.group(1))
    return os.path.realpath(path) if path else None


def apycula_version(env):
    """gowin_pack の版。gowin_pack 自身は版を言わないので、同じ OSS CAD Suite の apycula の dist-info から読む"""
    tool = real_tool("gowin_pack", env)
    if not tool:
        return "無い"
    root = os.path.dirname(os.path.dirname(tool))
    infos = glob.glob(os.path.join(root, "lib", "python3*", "site-packages", "apycula-*.dist-info"))
    return os.path.basename(infos[0])[len("apycula-"):-len(".dist-info")] if infos else f"分からない ({tool})"


def versions(env):
    return {
        "yosys": first_line(["yosys", "-V"], env),
        "nextpnr": first_line(["nextpnr-himbaechel", "--version"], env),
        "apycula": apycula_version(env),
        "openFPGALoader": first_line(["openFPGALoader", "--Version"], env),
        "gowin_pack": real_tool("gowin_pack", env),
    }


def label_of(tools):
    return os.path.basename(os.path.normpath(tools)) if tools else "path"


def worktree_for(tools):
    """ビルドする examples。道具ごとに Apicula の作業ツリーを分け、版の違う .fs を混ぜない"""
    if not os.path.isdir(os.path.join(APICULA, ".git")):
        raise hw.CannotMeasure(f"{APICULA} に Apicula が無い。git clone https://github.com/YosysHQ/apicula {APICULA}")
    tree = os.path.join(WORKTREES, label_of(tools))
    if not os.path.isdir(tree):
        os.makedirs(WORKTREES, exist_ok=True)
        subprocess.run(["git", "-C", APICULA, "worktree", "add", "-q", "--detach", tree], check=True)
    return os.path.join(tree, "examples")


# ---- 何を回すか ----

def make_var(ex, expr):
    """Apicula の Makefile の変数を読む。組の中身は Makefile が決める"""
    script = f"p:\n\t@echo {expr}\n"
    done = subprocess.run(["make", "-s", "-C", ex, "-f", "Makefile", "-f", "-", "p"],
                          input=script, capture_output=True, text=True, check=True)
    return done.stdout.split()


def tests_of(ex, name):
    return make_var(ex, f"$(or $(HIL_BATCH_{name}),{name})")


def bitstream(ex, name):
    return os.path.join(ex, "femto-riscv-18-test-tangnano20k.fs" if name == FEMTO else f"hil-{name}-tangnano20k.fs")


def build(ex, names, env, log, tests=tests_of, make=None):
    """全部をビルドする。組がビルドできなければ、中の試験を 1 つずつ作り、組の代わりに回す。
    2026-12-15 の nextpnr は、DQCE を 24 個の所に 26 個置こうとして組 gw2a-clk-a を作れなかった"""
    def run_make(targets):
        with open(log, "a") as f:
            subprocess.run(["make", "-C", ex, "-k", f"-j{os.cpu_count() or 4}", *targets],
                           stdout=f, stderr=subprocess.STDOUT, env=env)
    make = make or run_make
    make([os.path.basename(bitstream(ex, n)) for n in names if "=" not in n])
    result = []
    for name in names:
        singles = [] if "=" in name or name == FEMTO or os.path.exists(bitstream(ex, name)) else tests(ex, name)
        if not singles or singles == [name]:
            result = [*result, name]          # 1 つの試験がビルドできなければ「測れない」で出る
            continue
        print(f"{name}: 組ではビルドできない。1 つずつ回す: {' '.join(singles)}", flush=True)
        make([os.path.basename(bitstream(ex, t)) for t in singles])
        result = [*result, *singles]
    return result


# ---- ボード ----

class Reader:
    """UART を開いてから閉じるまで、ずっと読む。BL616 は PC が読まない間の字をため、あとで渡す。
    前の回路の tick の行が残ると数がずれ、DSP の累算を 1 tick 早く読む"""

    def __init__(self, port):
        import serial    # CI (ボード無しの試験) には pyserial が無い
        self.port = serial.Serial(port, hw.BAUD, timeout=0.1)
        self.error = serial.SerialException
        self.data = bytearray()
        self.lock = threading.Lock()
        self.alive = True
        self.thread = threading.Thread(target=self.run, daemon=True)
        self.thread.start()

    def run(self):
        while self.alive:
            try:
                chunk = self.port.read(4096)
            except self.error:
                return
            if chunk:
                with self.lock:
                    self.data += chunk

    def mark(self):
        with self.lock:
            return len(self.data)

    def since(self, start):
        with self.lock:
            return bytes(self.data[start:])

    def close(self):
        self.alive = False
        self.thread.join()
        self.port.close()


def find_port(given):
    """hw.find_port の前に、WSL2 でボードがまだつながっていなければ usbipd でつなぐ"""
    end = time.monotonic() + PORT_WAIT
    while not given and not glob.glob(hw.PORT_GLOB) and time.monotonic() < end:
        hw.attach_wsl()
        hw.wait_for(lambda: glob.glob(hw.PORT_GLOB), hw.ATTACH_EVERY)
    return hw.find_port(given)


class Board:
    """読み手と、止まった BL616 の再起動 (hw.restart_usb) をまとめる"""

    def __init__(self, port):
        self.name = port
        if not hw.wait_port(port, PORT_WAIT):
            raise hw.CannotMeasure(f"{PORT_WAIT} 秒待っても {port} が見えない。ボードをつなぐ")
        time.sleep(hw.SETTLE)
        self.reader = Reader(port)
        self.restarts = 0

    def restart(self):
        self.reader.close()
        hw.restart_usb(self.name)     # WSL2 ならつなぎ直しまでする。端末が答えなければ hw.CannotMeasure
        self.reader = Reader(self.name)
        self.restarts += 1

    def close(self):
        self.reader.close()


# ---- 1 つを測る ----

def block_after(text, n):
    """n 個目の tick の行の後の行。n+1 個目がまだなら None"""
    parts = text.split(TICK + b"\n")
    return parts[n].decode(errors="replace").splitlines() if len(parts) >= n + 2 else None


def judge(got, expected, is_sorted):
    """戻り値は (合否, 足りない行, 余分な行)。組の行は順を問わない (上流の Makefile は sort してから diff する)"""
    got, want = (sorted(got), sorted(expected)) if is_sorted else (got, expected)
    if got == want:
        return "PASS", [], []
    return "FAIL", [line for line in want if line not in got], [line for line in got if line not in want]


def capture(reader, fs, env, log, settle):
    with open(log, "w") as f:
        if subprocess.run(["openFPGALoader", "-b", "tangnano20k", fs], stdout=f, stderr=subprocess.STDOUT, env=env).returncode:
            return None, None
    start = reader.mark()
    end = time.monotonic() + TIMEOUT
    block = None
    while block is None and time.monotonic() < end:
        time.sleep(0.2)
        block = block_after(reader.since(start), settle)
    return block, reader.since(start)


def references(ex, refs):
    lines = []
    for ref in refs:
        with open(os.path.join(ex, "hil-references", f"{ref}.txt")) as f:
            lines = [*lines, *f.read().splitlines()]
    return lines


def run_one(board, ex, out, env, arg):
    """1 つの組か試験を測る。1 字も来なければ BL616 を再起動して一度だけやり直す"""
    name, _, override = arg.partition("=")
    refs, settle, is_sorted = (["femto-riscv-18-test"], 1, False) if name == FEMTO else (tests_of(ex, name), SETTLE, True)
    fs = override or bitstream(ex, name)
    label = f"{name}@{os.path.basename(override)}" if override else name
    if not os.path.exists(fs):
        return "NOBUILD", f"{out}/build.log を見る"
    log = os.path.join(out, f"{label}.load.log")
    restarted = False
    while True:
        block, raw = capture(board.reader, fs, env, log, settle)
        if raw is None:
            return "NOLOAD", f"{log} を見る"
        with open(os.path.join(out, f"{label}.raw"), "wb") as f:
            f.write(raw)
        if block is not None:
            break
        if restarted or raw:
            return "NOOUTPUT", f"{TIMEOUT} 秒で {len(raw)} 字"
        print(f"{label}: ボードから字が来ない。BL616 を再起動してやり直す", flush=True)
        board.restart()
        restarted = True
    result, missing, extra = judge(block, references(ex, refs), is_sorted)
    with open(os.path.join(out, f"{label}.out"), "w") as f:
        f.write("".join(line + "\n" for line in block))
    note = "BL616 を再起動した後" if restarted else ""
    if result == "FAIL":
        with open(os.path.join(out, f"{label}.diff"), "w") as f:
            f.write("".join(f"< {line}\n" for line in missing) + "".join(f"> {line}\n" for line in extra))
        note = f"正解の {len(missing)} 行が違う。{out}/{label}.diff を見る" + (f"、{note}" if note else "")
    return result, note


# ---- 入口 ----

def names_from(args, ex):
    names = list(args.names)
    if args.all:
        names = [*make_var(ex, "$(HIL_BATCHES_tangnano20k)"), FEMTO, *names]
    if args.broken:
        names = [*names, *make_var(ex, "$(HIL_BROKEN_tangnano20k)")]
    return names


def exit_code(results):
    if all(r["result"] == "PASS" for r in results):
        return 0
    return 1 if all(r["result"] in ("PASS", "FAIL") for r in results) else 2


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("names", nargs="*", help="組か試験の名前、femto、または 名前=ビットストリーム")
    ap.add_argument("--all", action="store_true", help="Makefile の HIL_BATCHES_tangnano20k の組を全部と femto")
    ap.add_argument("--broken", action="store_true", help="HIL_BROKEN_tangnano20k (既知の不具合。落ちるのが正しい)")
    ap.add_argument("--tools", help="PATH の頭に置く OSS CAD Suite の置き場。省くと PATH のまま")
    ap.add_argument("--no-build", action="store_true", help="ビルドせず、ある .fs をそのまま使う")
    ap.add_argument("--port", help="UART のポート。省くと by-id から探す")
    args = ap.parse_args()

    tools = os.path.expanduser(args.tools) if args.tools else None
    env = tool_env(tools)
    try:
        ex = worktree_for(tools)
    except hw.CannotMeasure as e:
        print(f"測れない: {e}")
        return 2
    names = names_from(args, ex)
    if not names:
        ap.error("組か試験を名指しするか、--all か --broken を付ける")
    out = os.path.join(OUT, label_of(tools))
    os.makedirs(out, exist_ok=True)

    tool_versions = versions(env)
    print("道具: " + "; ".join(f"{k} {v}" for k, v in tool_versions.items()), flush=True)
    no_make = (lambda targets: None) if args.no_build else None   # ビルドしなくても、組の .fs が無ければ 1 つずつにする
    names = build(ex, names, env, os.path.join(out, "build.log"), make=no_make)

    results, restarts = [], 0
    try:
        with hw.lock_board():
            board = Board(find_port(args.port))
            try:
                for name in names:
                    result, note = run_one(board, ex, out, env, name)
                    print(f"{name}: {WORDS[result]}" + (f" ({note})" if note else ""), flush=True)
                    results = [*results, {"name": name, "result": result, "note": note}]
            finally:
                restarts = board.restarts
                board.close()
    except hw.CannotMeasure as e:
        print(f"測れない: {e}")
        results = [*results, {"name": "(ボード)", "result": "NOOUTPUT", "note": str(e)}]
    passed = [r["name"] for r in results if r["result"] == "PASS"]
    print(f"まとめ: 合格 {len(passed)}/{len(results)}、BL616 の再起動 {restarts} 回", flush=True)
    with open(os.path.join(out, "summary.json"), "w") as f:
        json.dump({"date": time.strftime("%Y-%m-%dT%H:%M:%S"), "tools": tool_versions, "examples": ex,
                   "results": results, "bl616_restarts": restarts}, f, ensure_ascii=False, indent=2)
    return exit_code(results)


if __name__ == "__main__":
    sys.exit(main())
