#!/usr/bin/env python3
"""9-16: 配線の遅れつきのシミュレーション (16-ev-sim) で、答えが合う一番短い周期を探す。

使い方: python3 16-ev-search.py <配置配線の置き場 (pnr.json と pnr.sdf)> [typ|max]
  11-17 の cpu-build.sh の物は指紋 (sig) を、rv-build.sh の物 (def.v がある) は答え・クロック数・止まったかを比べる。
  周期 200 ns で回した値を正解とし、1 ps の刻みで二分探索する。16-ev-sim は初めに置き場へ作る
"""
import os
import pathlib
import re
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
SLOW = 200000          # 正解を取る周期 (ps)


def main():
    folder = pathlib.Path(sys.argv[1]).resolve()
    corner = sys.argv[2] if len(sys.argv) > 2 else "typ"
    sim = folder / "16-ev-sim"
    if not sim.exists():
        subprocess.run(["g++", "-O2", "-std=c++17", "-o", str(sim), str(HERE / "16-ev-sim.cpp")], check=True)
    env = dict(os.environ)
    cycles = "33000"
    rv = folder / "def.v"
    if rv.exists():         # rv-top.v: 答え (code)・クロック数 (cyc)・止まったか (halt)
        env.update(FASTRE="cyc_DFF", SIGRE=r"^(code|cyc|u\.halt)_DFF")
        cycles = str(int(re.search(r"`define CYC 20'd(\d+)", rv.read_text())[1]) + 300)
    net = folder / f"ev-{corner}.net"
    subprocess.run(["python3", str(HERE / "16-ev-net.py"), str(folder / "pnr.json"), str(folder / "pnr.sdf"), corner, str(net), "go=8"],
                   check=True, env=env)
    run = lambda p: subprocess.run([str(sim), str(net), str(p), cycles], capture_output=True, text=True, check=True).stdout.split()[1]
    want = run(SLOW)
    lo, hi = 1000, 40000            # lo は合わない、hi は合う
    if run(hi) != want or run(lo) == want:
        raise SystemExit("探す範囲の両端が思ったとおりにならない")
    while hi - lo > 1:
        mid = (lo + hi) // 2
        if run(mid) == want:
            hi = mid
        else:
            lo = mid
    print(f"{folder.parent.name}/{folder.name} {corner}: {hi} ps = {1e6 / hi:.1f} MHz")


if __name__ == "__main__":
    main()
