#!/usr/bin/env python3
"""02-simh-run.py : 14-2 の数を取る。同じディスクイメージを SIMH (pdp11) で起こし、端末の字と秒を出す。

  python3 02-simh-run.py <ディスクイメージ>

SIMH は `sudo apt install simh` で入る (pdp11 というコマンド)。ディスクイメージは写しを作って使う
(渡したファイルは書き換えない)。標準ライブラリの pty だけで動かす。
"""
import os
import pty
import select
import shutil
import sys
import tempfile
import time


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    tmp = tempfile.mkdtemp()
    disk = os.path.join(tmp, "run.dsk")
    shutil.copy(sys.argv[1], disk)

    pid, fd = pty.fork()
    if pid == 0:
        os.execvp("pdp11", ["pdp11"])

    screen = bytearray()
    start = time.time()

    def wait(text: str, timeout: float = 120.0) -> float:
        """text が出るまで読む。待ち始めてからの秒を返す。"""
        t0 = time.time()
        mark = len(screen)
        while text.encode() not in screen[mark:]:
            if time.time() - t0 > timeout:
                raise TimeoutError(f"{text!r} が出ない:\n{screen[-300:].decode(errors='replace')}")
            ready, _, _ = select.select([fd], [], [], 0.05)
            if ready:
                try:
                    screen.extend(os.read(fd, 4096))
                except OSError:
                    break
        return time.time() - t0

    def send(text: str) -> None:
        for ch in text:
            os.write(fd, ch.encode())
            time.sleep(0.02)

    def line(text: str, expect: str = "# ") -> float:
        """1 行を打ち、expect が出るまでの秒を返す (打つ時間を含む。1 字 0.02 秒)。"""
        t0 = time.time()
        send(text + "\r")
        wait(expect)
        return time.time() - t0

    wait("sim> ")
    for cmd in ("set cpu 11/40", f"attach rk0 {disk}", "boot rk0"):
        send(cmd + "\r")
        wait("@" if cmd.startswith("boot") else "sim> ")
    print(f"{time.time() - start:6.2f} 秒  ブートブロックの @")
    print(f"{line('rkunix', 'login: '):6.2f} 秒  rkunix を打ってから login: まで")
    print(f"{line('root'):6.2f} 秒  root を打ってから最初の #")
    for cmd in ("ls /", "date"):
        print(f"{line(cmd):6.2f} 秒  # {cmd}")
    send("ed\r")
    for text in ("a", "main()", "{", '\tprintf("Hello, World!\\n");', "}", ".", "w hello.c"):
        send(text + "\r")
    wait("39")
    line("q")
    print(f"{line('cc hello.c'):6.2f} 秒  # cc hello.c")
    print(f"{line('a.out'):6.2f} 秒  # a.out")
    print(f"{line('ls -l a.out'):6.2f} 秒  # ls -l a.out")
    print(f"{line('cat hello.c'):6.2f} 秒  # cat hello.c  (公開ページのディスクでは、cc の後で中身が化ける。14-12)")
    time.sleep(1.0)
    print(f"{line('date'):6.2f} 秒  # date")
    line("sync")
    os.write(fd, b"\x05")
    wait("sim> ")
    send("quit\r")
    time.sleep(0.3)
    print("---- 端末の字 ----")
    print(screen.decode(errors="replace").replace("\r", ""))
    shutil.rmtree(tmp)
    return 0


if __name__ == "__main__":
    sys.exit(main())
