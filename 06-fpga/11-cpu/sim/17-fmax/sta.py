#!/usr/bin/env python3
"""11-17 のおまけ: cpu-build.sh の配置配線から、速いクロックの一番遅い経路を求める。

使い方: python3 sta.py <cpu-build.sh の OUT>   (結果は OUT/est.json。hw.py が読む)
nextpnr の Max frequency は、非同期リセットの線を通る経路も数える。この測定ではリセットの遅れは結果に入らないので、
非同期リセットを通る TD4・TD4X・6502 だけ、それを除いた自前の値を使う。ほかの CPU は nextpnr の値を使い、自前の値と並べて確かめる。
"""
import functools
import json
import pathlib
import re
import sys

ASYNC_RESET = ("td4", "td4x", "6502")
RAM_READ = 569        # 分散 RAM の番地 → 読み出し (ps)。SDF に無いので nextpnr の報告の値を使う
CLK_TO_Q, SETUP = 231, 35
NONE = (-1e9, "")
sys.setrecursionlimit(20000)


def largest(text):
    return int(text.split(":")[-1])


def load(folder):
    cells = next(iter(json.loads((folder / "pnr.json").read_text())["modules"].values()))["cells"]
    sdf = (folder / "pnr.sdf").read_text()
    plain = functools.partial(re.sub, r"\\(.)", r"\1")
    wire = {(plain(a), plain(b)): largest(d) for a, b, d in re.findall(r"\(INTERCONNECT (\S+) (\S+) \(([\d:]+)\)", sdf)}
    arcs = {}
    for block in sdf.split("(INSTANCE ")[1:]:
        name = plain(block[:re.search(r"(?<!\\)\)", block).start()].strip())
        for a, b, d in re.findall(r"\(IOPATH (\S+) (\S+) \(([\d:]+)\)", block):
            arcs.setdefault((name, b), []).append((a, largest(d)))
    driver, pins = {}, {}
    for name, cell in cells.items():
        for port, bits in cell["connections"].items():
            for i, bit in enumerate(bits):
                pin = port if len(bits) == 1 else f"{port}[{i}]"
                pins[name, pin] = bit
                if cell["port_directions"][port] == "output":
                    driver[bit] = (name, pin)
        if cell["type"].startswith("RAM16SDP"):
            for i in range(4):
                arcs[name, f"DO[{i}]"] = [(f"RAD[{k}]", RAM_READ) for k in range(4)]
    return cells, wire, arcs, driver, pins


def slowest(folder):
    """(MHz, 出発の FF, 到着の FF)"""
    cells, wire, arcs, driver, pins = load(folder)
    fast = next(pins[n, "CLK"] for n, c in cells.items() if n.startswith("sig_DFF") and "DFF" in c["type"])

    def through(name, pin):
        bit = pins.get((name, pin))
        if bit not in driver:
            return NONE
        delay, start = arrive(bit)
        return delay + wire.get(("/".join(driver[bit]), f"{name}/{pin}"), 0), start

    @functools.lru_cache(None)
    def arrive(bit):
        name, pin = driver[bit]
        if "DFF" in cells[name]["type"]:
            reset = name.startswith("d.rn_")          # TD4 のリセット
            return NONE if pins[name, "CLK"] != fast or reset else (CLK_TO_Q, name)
        best = NONE
        for source, delay in arcs.get((name, pin), []):
            if "CLK" in source:
                best = max(best, (delay, name)) if pins.get((name, source)) == fast else best
            else:
                before, start = through(name, source)
                best = max(best, (before + delay, start))
        return best

    ends = [(*through(n, p), n) for n, c in cells.items() if "DFF" in c["type"] and pins[n, "CLK"] == fast
            for p in ("D", "CE", "RESET", "SET")]
    delay, start, end = max(ends)
    return 1e6 / (delay + SETUP), start, end


def main():
    out, estimates = pathlib.Path(sys.argv[1]), {}
    for report in sorted(out.glob("*/s?/r.json")):
        folder = report.parent
        name = f"{folder.parent.name}/{folder.name}"
        theirs = next(v["achieved"] for k, v in json.loads(report.read_text())["fmax"].items() if "jtag" not in k)
        ours, start, end = slowest(folder)
        estimates[name] = ours if folder.parent.name in ASYNC_RESET else theirs
        print(f"{name:10} nextpnr {theirs:6.1f} 自前 {ours:6.1f} MHz  {start} -> {end}")
    (out / "est.json").write_text(json.dumps(estimates, indent=1))


if __name__ == "__main__":
    main()
