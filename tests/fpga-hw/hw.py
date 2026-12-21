"""実機テストの部品: ビルド・書き込み・シリアルの読み取り・判定。使い方は README.md"""
import fcntl
import glob
import hashlib
import os
import platform
import re
import subprocess
import tempfile
import time

ROOT = os.path.realpath(os.path.join(os.path.dirname(__file__), "..", ".."))
RTL = "tests/fpga-hw/rtl/hw-report.v"
PORT_GLOB = "/dev/serial/by-id/usb-SIPEED_*-if01-port0"
BAUD = 115_200
STALE_LINES = 3
RESTART_TIMEOUT = 90  # BL616 を再起動してから、ポートがまた見えるまで待つ秒数。WSL2 で約 30 秒 (2026-12-16)
SETTLE = 2  # ポートが見えてから開くまで待つ秒数
USB_ID = "0403:6010"  # 書き込み器 (BL616) は FT2232 として見える。doUSB-attach-Tang-Nano.sh と同じ
ATTACH_EVERY = 5  # WSL2 で、ポートが戻るまで usbipd attach を試す間隔 (秒)
SEEDS = (None, *range(1, 12))  # 配置の乱数の種。None は nextpnr の既定。以前の 8-31 の表の題は種 5 で初めて hold 違反が消えた (2026-12-19。今の 8-31 は JTAG の題)
REPORT = re.compile(rb"@T id=(\S+) ((?:\w+=0x[0-9a-f]{8} ?)+)\r\n")


class CannotMeasure(Exception):
    """回路の良し悪し以前の失敗 (道具・配線・USB)。不合格とは分ける"""


class SerialSilent(CannotMeasure):
    """書き込みは済んだのに、ボードから 1 字も届かない。BL616 の UART が止まったときの形なので、run.py が一度だけ再起動してやり直す"""


def parse_report(match):
    values = dict(p.split("=") for p in match[2].decode().split())
    return {"id": match[1].decode(), **{k: int(v, 16) for k, v in values.items()}}


def lock_board():
    """ボードは 1 枚。別の作業ツリーから同時に動かさない。戻り値を閉じるまで握る"""
    lock = open(os.path.join(tempfile.gettempdir(), "tommie-fpga-hw.lock"), "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        lock.close()
        raise CannotMeasure("別の実機テストかデバッガが、ボードを使っている") from None
    return lock


def find_port(given=None):
    """UART のポートを探す。WSL2 でボードがまだつながっていなければ、RESTART_TIMEOUT 秒まで usbipd でつなぎにいく"""
    if given:
        return given
    end = time.monotonic() + RESTART_TIMEOUT
    while not glob.glob(PORT_GLOB) and time.monotonic() < end and attach_wsl():
        wait_for(lambda: glob.glob(PORT_GLOB), ATTACH_EVERY)
    ports = glob.glob(PORT_GLOB)
    if len(ports) != 1:
        raise CannotMeasure(f"Tang Nano の UART が 1 つに決まらない ({len(ports)} 個)。--port で指す")
    return ports[0]


def wait_for(condition, timeout):
    end = time.monotonic() + timeout
    while not condition():
        if time.monotonic() > end:
            return False
        time.sleep(0.2)
    return True


def restart_usb(name):
    """BL616 (USB シリアルのチップ) だけを、端末の reboot で再起動する。FPGA も PC も再起動しない"""
    import serial
    try:
        with serial.Serial(name, BAUD, timeout=0.2, exclusive=True) as port:
            board = Board(port, None, 0)
            board.enter_terminal()
            port.write(b"reboot\r\n")
            port.flush()
            is_gone = wait_for(lambda: not os.path.exists(name), 10)
    except (serial.SerialException, OSError) as e:
        raise CannotMeasure(f"BL616 を再起動できない。{name}: {e}") from e
    if not is_gone:
        raise CannotMeasure("BL616 に reboot を送ったが、USB が切れない。USB を挿し直す")
    if not wait_port(name, RESTART_TIMEOUT):
        raise CannotMeasure(f"BL616 を再起動したが、{RESTART_TIMEOUT} 秒待っても {name} が戻らない。USB を挿し直す")
    time.sleep(SETTLE)


def usbipd_busid(listing):
    """usbipd list の出力から、書き込み器の BUSID を探す。無ければ None"""
    for line in listing.replace("\r", "").splitlines():
        words = line.split()
        if len(words) > 1 and words[1] == USB_ID:
            return words[0]
    return None


def attach_wsl():
    """WSL2 なら、書き込み器を usbipd で 1 回つなぐ。WSL2 でなければ何もしない。
    --auto-attach (doUSB-attach-Tang-Nano.sh) は、BL616 の再起動の後に WSL の側の usbip attach で止まったまま戻らず、
    usbipd.exe を止めてもその処理が残った。1 回ずつのつなぎは 1 回目に失敗しても、数秒あけてやり直すとつながる (2026-12-21)。
    つなぎにいったら True、WSL2 でないか書き込み器が見えなければ False"""
    try:
        listing = subprocess.run(["usbipd.exe", "list"], capture_output=True, text=True, timeout=30).stdout
    except (FileNotFoundError, subprocess.TimeoutExpired):
        return False
    busid = usbipd_busid(listing)
    if not busid:
        return False
    try:
        subprocess.run(["usbipd.exe", "attach", "--wsl", "--busid", busid], capture_output=True, timeout=60)
    except subprocess.TimeoutExpired:
        pass      # 戻ったかどうかは、呼んだ側がポートで見る
    return True


def wait_port(name, timeout):
    """ポートが見えるまで待つ。WSL2 なら、待つ間 usbipd attach を ATTACH_EVERY 秒おきに試す"""
    end = time.monotonic() + timeout
    while not os.path.exists(name):
        if time.monotonic() > end:
            return False
        attach_wsl()
        wait_for(lambda: os.path.exists(name), ATTACH_EVERY)
    return True


def sh(args, cwd, log):
    with open(os.path.join(cwd, log), "w") as out:
        try:
            code = subprocess.run(args, cwd=cwd, stdout=out, stderr=subprocess.STDOUT, timeout=600).returncode
        except FileNotFoundError:
            raise CannotMeasure(f"{args[0]} が無い。OSS CAD Suite の bin を PATH に足す (8-3 の 2)") from None
        except subprocess.TimeoutExpired:
            raise CannotMeasure(f"{args[0]} が 10 分で終わらない") from None
    if code:
        raise CannotMeasure(f"{args[0]} が失敗した (終了コード {code})。{os.path.join(cwd, log)} を見る")


def tool_versions():
    """合成と配置配線の版。同じ回路でも版で結果が変わり、古い版では実機で誤動作した回路がある (README の「道具の版」)"""
    texts = []
    for tool in ("yosys", "nextpnr-himbaechel"):
        try:
            done = subprocess.run([tool, "--version"], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired):
            raise CannotMeasure(f"{tool} が動かない。OSS CAD Suite の bin を PATH に足す (8-3 の 2)") from None
        texts = [*texts, (done.stdout + done.stderr).strip()]
    return "\n".join(texts)


SERIAL = re.compile(r"_([^_/]+)(-if\d+)")  # /dev/serial/by-id の名前の、製造番号の所 (usb-<メーカー>_<品名>_<番号>-if01-port0)
KEEP = 4      # 伏せるとき、頭に残す字数


def hide(text):
    """番号を伏せる。頭の KEEP 字だけ残す"""
    return text[:KEEP] + "*" * max(0, len(text) - KEEP)


def hide_serial(text):
    """by-id のポート名の中の製造番号を伏せる"""
    return SERIAL.sub(lambda m: "_" + "*" * len(m[1]) + m[2], text or "")


def hide_ids(record):
    """記録の中の、ボードを見分けられる番号 (固有 ID・製造番号) を伏せた写しを返す"""
    results = [{**r, "got": hide(str(r["got"]))} if r.get("secret") else r for r in record.get("results", [])]
    env = record.get("environment")
    return {**record, "results": results, "message": hide_serial(record.get("message")) or None,
            **({"environment": {**env, "port": hide_serial(env["port"])}} if env else {}),
            "ids_hidden": True}


def environment(port):
    """記録に残す環境。同じ回路でも、OS・道具の版・ボードで結果が変わることがある"""
    try:
        with open("/proc/version") as f:
            kernel = f.read().strip()
    except OSError:
        kernel = ""
    try:
        done = subprocess.run(["openFPGALoader", "--Version"], capture_output=True, text=True, timeout=30)
        loader = (done.stdout + done.stderr).strip()
    except (FileNotFoundError, subprocess.TimeoutExpired):
        loader = "openFPGALoader が動かない"
    return {"port": port, "device": os.path.realpath(port), "os": platform.platform(),
            "wsl": "microsoft" in kernel.lower(), "python": platform.python_version(),
            "tools": f"{tool_versions()}\n{loader}"}


def route(out, freq, options=()):
    """配置配線。hold 違反で止まったときだけ、配置の種を変えてやり直す。時間を満たさない回路は使わない。
    2026-12-15 の nextpnr は、既定の種だと 8-10 で hold 違反になる。分周で作ったクロックの中の道が 0.1 ns ほど足りない (2026-12-16)"""
    for seed in SEEDS:
        log = "nextpnr.log" if seed is None else f"nextpnr-seed{seed}.log"
        try:
            sh(["nextpnr-himbaechel", "--json", "top.json", "--write", "pnr.json", "--device", "GW2AR-LV18QN88C8/I7",
                "--vopt", "family=GW2A-18C", "--vopt", "cst=top.cst", "--freq", freq, *options,
                *([] if seed is None else ["--seed", str(seed)])], out, log)
            return
        except CannotMeasure:
            with open(os.path.join(out, log)) as f:
                is_hold = "ERROR: Hold/min time violation" in f.read()
            if not is_hold or seed == SEEDS[-1]:
                raise


# ブロック RAM の形 (yosys の share/yosys/gowin/brams.txt と cells_sim.v)
BRAMS = ("SP", "SPX9", "DP", "DPX9", "DPB", "DPX9B", "SDP", "SDPX9", "SDPB", "SDPX9B", "pROM", "pROMX9")


def cell_counts(log_text):
    """yosys.log の最後の stat から、部品の名前 → 数 (最後に出た数。下の「下の階層を含めた数」が残る)"""
    last = log_text.rsplit("Printing statistics", 1)[-1]
    found = {}
    for line in last.splitlines():
        match = re.fullmatch(r"\s*(\d+)\s+([A-Za-z][A-Za-z0-9_]*)\s*", line)
        if match:
            found = {**found, match[2]: int(match[1])}
    return found


def build(case, is_broken, root=ROOT):
    """ビットストリームを作る。中身と道具の版が同じなら前の物を使う。戻り値は (.fs の場所, 印)"""
    data = getattr(case, "DATA", {})  # $readmemh の名前 → リポジトリのファイル
    files = {name: open(os.path.join(root, name)).read() for name in [RTL, *case.VERILOG, *case.CST, *data.values()]}
    # リポジトリに置かないファイル (外のコアや ROM の中身)。名前 → 中身。.v は Verilog として読み、ほかはビルドの所に置く
    external = case.external() if hasattr(case, "external") else {}
    files = {**files, **{f"external:{name}": text for name, text in external.items()}}
    if is_broken:
        name, old, new = case.BREAK
        if files[name].count(old) != 1:
            raise CannotMeasure(f"壊す所が {name} に 1 つだけ見つからない: {old}")
        files = {**files, name: files[name].replace(old, new)}
    freq = str(getattr(case, "FREQ", 27))
    pack = getattr(case, "PACK", [])  # gowin_pack に足す指定
    options = getattr(case, "NEXTPNR", [])  # nextpnr に足す指定
    digest = hashlib.sha256("\0".join([tool_versions(), freq, *pack, *options, *(f"{n}\0{t}" for n, t in files.items())]).encode()).hexdigest()[:8]
    out = os.path.join(ROOT, "out", "fpga-hw", "build", f"{case.ID}-{digest}")
    fs = os.path.join(out, "top.fs")
    if os.path.exists(fs):
        return fs, int(digest, 16)
    os.makedirs(out, exist_ok=True)
    sources = [RTL, *case.VERILOG, *(f"external:{name}" for name in external if name.endswith(".v"))]
    for n, name in enumerate(sources):
        with open(os.path.join(out, f"{n}.v"), "w") as f:
            f.write(files[name])
    for name, source in data.items():
        with open(os.path.join(out, name), "w") as f:
            f.write(files[source])
    for name, text in external.items():
        if not name.endswith(".v"):
            with open(os.path.join(out, name), "w") as f:
                f.write(text)
    with open(os.path.join(out, "top.cst"), "w") as f:
        f.write("\n".join(files[name] for name in case.CST))
    reads = " ".join(f"{n}.v" for n in range(len(sources)))
    sh(["yosys", "-p", f"read_verilog -sv -DHW_BUILD=32'h{digest} {reads}; "
        "synth_gowin -family gw2a -top hw_top -json top.json"], out, "yosys.log")
    route(out, freq, options)
    sh(["gowin_pack", "-d", "GW2A-18C", *pack, "-o", "top.tmp.fs", "pnr.json"], out, "pack.log")
    os.replace(os.path.join(out, "top.tmp.fs"), fs)
    return fs, int(digest, 16)


def load(fs):
    """SRAM に書く。フラッシュには書かない (-f を付けない)"""
    sh(["openFPGALoader", "-b", "tangnano20k", fs], os.path.dirname(fs), "load.log")


class Board:
    """開いたシリアルポートと、集めた判定"""

    def __init__(self, port, case_id, build_mark):
        self.port, self.case_id, self.build_mark = port, case_id, build_mark
        self.buffer = b""
        self.results = []
        self.prepared = None  # 題の prepare() の戻り値 (書き込みの前に調べた期待値)

    # --- 読み書き ---
    def drain(self, quiet=0.4, limit=10.0):
        """ポートを閉じていた間の行を捨てる。戻り値は捨てた字の数。
        閉じている間に送られた行は USB シリアルの側にたまり、開くとまとめて届く (60 秒で 54 行。2026-12-16 に実機で確認)。
        回路IDとビルドIDの行は 1 秒に 1 行なので、quiet 秒黙ったら、たまっていた分は終わっている"""
        dropped, now = 0, time.monotonic()
        last, end = now, now + limit
        while now - last < quiet and now < end:
            got = self.port.read(max(1, self.port.in_waiting))
            now = time.monotonic()
            if got:
                dropped, last = dropped + len(got), now
        return dropped

    def lines(self, pattern, count, timeout):
        """pattern に合う物を count 個集める。足りなければ不合格にするため AssertionError"""
        found, end = [], time.monotonic() + timeout
        self.buffer = b""
        self.port.reset_input_buffer()
        while len(found) < count:
            if time.monotonic() > end:
                raise AssertionError(f"{timeout} 秒待っても行がそろわない ({len(found)}/{count})。"
                                     f"届いた {len(self.buffer)} 字の終わり: {self.buffer[-60:]!r}")
            self.buffer += self.port.read(max(1, self.port.in_waiting))
            match = pattern.search(self.buffer)
            if match:
                found.append(match)
                self.buffer = self.buffer[match.end():]
        return found

    def reports(self, count):
        """@T の行を count 個。戻り値は (PC の時刻, 数の辞書) の列"""
        rows = []
        for _ in range(count):
            row = parse_report(self.lines(REPORT, 1, timeout=4)[0])
            rows.append((time.monotonic(), row))
        return rows

    def identify(self):
        """書いたばかりの回路が話しているかを確かめる。
        先に drain で、前の回路の行を捨てておく。それでも残った、印の違う行は STALE_LINES 行まで読み飛ばす。印は回路の中身から作るので、合う行が来れば取り違えは無い"""
        row = None
        for _ in range(STALE_LINES + 1):
            try:
                (_, row), = self.reports(1)
            except AssertionError as e:
                if row:
                    break
                kind = CannotMeasure if self.buffer else SerialSilent
                raise kind(f"回路IDとビルドIDの行が来ない。BL616 の UART が止まっていれば、README の「回路IDとビルドIDの行が来ない」ときの手順で戻す。{e}") from None
            if (row["id"], row["build"]) == (self.case_id, self.build_mark):
                return
        raise CannotMeasure(f"別の回路が動いている: {row['id']} build={row['build']:08x} (書いたのは {self.build_mark:08x})")

    def skip_seconds(self, seconds):
        time.sleep(seconds)

    def exchange(self, data, size, timeout=1.0):
        self.port.reset_input_buffer()
        self.port.write(data)
        self.port.timeout, old = timeout, self.port.timeout
        got = self.port.read(size)
        self.port.timeout = old
        return got

    def handover(self, byte):
        """回路IDとビルドIDの行を止めさせ、試験する回路の txd につなぐ。行と行の間で送る"""
        self.reports(1)
        return self.exchange(byte, 1)

    def bl616(self, commands):
        """BL616 の端末に入って命令を打ち、FPGA の UART へ戻る (15-9)"""
        try:
            self.enter_terminal()
            for command in commands:
                self.port.write(command.encode() + b"\r\n")
                self._prompt()
        finally:
            self.port.write(b"choose uart\r\n")
            time.sleep(0.5)

    def enter_terminal(self):
        for byte in (b"\x18", b"\x03", b"\x03"):  # まとめて送ると入れない (2026-12-16 に実機で確認)
            self.port.write(byte)
            time.sleep(0.1)
        self._prompt()

    def _prompt(self):
        got, end = b"", time.monotonic() + 3
        while b"TangNano20K />" not in got:
            if time.monotonic() > end:
                raise CannotMeasure(f"BL616 の端末が答えない: {got[-60:]!r}")
            got += self.port.read(max(1, self.port.in_waiting))
        time.sleep(0.2)
        self.port.reset_input_buffer()

    # --- 判定 ---
    def _add(self, name, got, want, is_ok):
        self.results.append({"name": name, "got": got, "want": want, "ok": is_ok})

    def note(self, name, got, is_secret=False):
        """記録に残すだけの数。個体や温度で変わる物に使い、合否には入れない。
        is_secret は、ボードを見分けられる番号 (フラッシュの固有 ID など)。run.py が --show-ids の無いとき伏せる"""
        self._add(name, got, "記録だけ", True)
        if is_secret:
            self.results[-1] = {**self.results[-1], "secret": True}

    def equal(self, name, got, want):
        self._add(name, got, want, got == want)

    def within(self, name, got, limits, unit, source):
        """測った値が limits (下, 上) の間に入るか。範囲の出どころ (データシートなど) も記録に残す"""
        low, high = limits
        self._add(name, f"{got:.3g} {unit}", f"{low:g}〜{high:g} {unit} ({source})", low <= got <= high)

    def near(self, name, got, want, ratio):
        self._add(name, got, f"{want} ±{ratio:g} 倍", abs(got - want) <= want * ratio)
