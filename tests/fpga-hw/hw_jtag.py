"""JTAG の窓口 (rtl/hw-jtag.v) を OpenOCD で読む。題の UART に触らずに、名前と数を取り出せる。使い方は README.md"""
import re
import subprocess
import threading

import hw

HEAD = 3              # 番地 0 は build、1・2 は id (8 字)
REG = re.compile(r"^REG (\d+) ([0-9a-f]{8}) ([0-9a-f]{2})\s*$", re.M)
# 書き込みの石 (BL616) の JTAG 側だけを使う。UART 側 (channel 1) はシリアルポートのまま残る
SETUP = ["adapter driver ftdi", "ftdi vid_pid 0x0403 0x6010", 'ftdi device_desc "USB Debugger"', "ftdi channel 0",
         "ftdi layout_init 0x0008 0x000b", "adapter speed 1000", "transport select jtag",
         "jtag newtap gw tap -irlen 8 -expected-id 0x0000081b",
         "gdb_port disabled", "tcl_port disabled", "telnet_port disabled"]
READ = ("init; for {{set a 0}} {{$a < {count}}} {{incr a}} {{irscan gw.tap 0x43; drscan gw.tap 8 $a; irscan gw.tap 0x42; "
        "lassign [drscan gw.tap 32 0 8 0] value addr; echo \"REG $a $value $addr\"}}; shutdown")

# 標準入力の 1 行 (16 進 10 桁の {番地, 値}) ごとに、書いて読み返す。rtl/td4-debug-tb.v と同じ約束
SERVE = ("init; while {[gets stdin line] >= 0} {irscan gw.tap 0x43; "
         "drscan gw.tap 32 0x[string range $line 2 9] 8 0x[string range $line 0 1]; irscan gw.tap 0x42; "
         "lassign [drscan gw.tap 32 0 8 0] value addr; puts \"REG $addr$value\"; flush stdout}; shutdown")
WRITE = 0x80          # 番地の一番上のビット


def openocd_args(script):
    return ["openocd"] + [a for c in [*SETUP, script] for a in ("-c", c)]


class Link:
    """番地つきの読み書き。相手は OpenOCD (実機) か、同じ約束で話すシミュレーション。with で使う"""

    def __init__(self, args, timeout=20):
        self.args, self.timeout = args, timeout

    def __enter__(self):
        try:
            self.process = subprocess.Popen(self.args, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                            stderr=subprocess.STDOUT, text=True, errors="replace")
        except FileNotFoundError:
            raise hw.CannotMeasure(f"{self.args[0]} が無い。OSS CAD Suite の bin を PATH に足す (8-3 の 2)") from None
        return self

    def __exit__(self, *_):
        try:
            self.process.stdin.close()
            self.process.wait(timeout=5)
        except (OSError, subprocess.TimeoutExpired):
            self.process.kill()
            self.process.wait()
        self.process.stdout.close()

    def transact(self, asks):
        """asks は (番地, 書く値か None) の列。戻り値は、その番地の値の列 (書いたときは書いた後の値)"""
        words = [(addr | (WRITE if value is not None else 0), value or 0) for addr, value in asks]
        timer = threading.Timer(self.timeout, self.process.kill)
        timer.start()
        try:
            self.process.stdin.write("".join(f"{addr:02x}{value:08x}\n" for addr, value in words))
            self.process.stdin.flush()
            return [self._answer(addr) for addr, _ in words]
        except OSError:
            raise hw.CannotMeasure(f"{self.args[0]} が途中で終わった: {self.process.stdout.read()[-300:]}") from None
        finally:
            timer.cancel()

    def _answer(self, addr):
        seen = []
        for line in self.process.stdout:
            match = re.fullmatch(r"REG ([0-9a-fA-F]{2})([0-9a-fA-F]{8})\s*", line)
            if match and int(match[1], 16) == addr:
                return int(match[2], 16)
            seen.append(line)
            if match:
                break
        raise hw.CannotMeasure(f"JTAG で番地 {addr & ~WRITE} を読めない: {''.join(seen).strip()[-300:]}")


def id_words(case_id):
    data = case_id.encode().rjust(8, b"\0")
    return [int.from_bytes(data[:4], "big"), int.from_bytes(data[4:], "big")]


def uart_falls(data):
    """data を UART (8N1) で送るときの、線の立ち下がりの回数"""
    levels = [1] + [bit for byte in data for bit in (0, *(byte >> i & 1 for i in range(8)), 1)]
    return sum(a > b for a, b in zip(levels, levels[1:]))


def parse(text, count):
    rows = [(int(a), int(value, 16), int(addr, 16)) for a, value, addr in REG.findall(text)]
    if [r[0] for r in rows] != list(range(count)) or any(a != addr for a, _, addr in rows):
        raise hw.CannotMeasure(f"JTAG で {count} 個の値を読めない: {text.strip()[-300:]}")
    return [value for _, value, _ in rows]


class JtagBoard(hw.Board):
    """回路の確かめと測った数は JTAG、題とのやり取りはシリアルポート。case.JTAG に値の名前を番地の順に書く"""

    def __init__(self, port, case, build_mark):
        super().__init__(port, case.ID, build_mark)
        self.names = case.JTAG

    def registers(self):
        count = HEAD + len(self.names)
        args = openocd_args(READ.format(count=count))
        try:
            done = subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=20)
        except FileNotFoundError:
            raise hw.CannotMeasure("openocd が無い。OSS CAD Suite の bin を PATH に足す (8-3 の 2)") from None
        except subprocess.TimeoutExpired:
            raise hw.CannotMeasure("openocd が 20 秒で終わらない") from None
        return parse(done.stdout.decode(errors="replace"), count)

    def read(self):
        return dict(zip(self.names, self.registers()[HEAD:]))

    def identify(self):
        got = self.registers()[:HEAD]
        if got != [self.build_mark, *id_words(self.case_id)]:
            raise hw.CannotMeasure(f"別の回路が動いている: build={got[0]:08x} (書いたのは {self.build_mark:08x})")
