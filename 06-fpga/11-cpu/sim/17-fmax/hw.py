#!/usr/bin/env python3
"""11-17 のおまけ: Tang Nano 20K で CPU の最高クロックを探す。

使い方: python3 hw.py <rv-build.sh か cpu-build.sh の OUT> sum0 mix0 ...   (cpu-build.sh の物は td4/s0 のように書く)
配置配線の済んだ pnr.json の PLL の設定値だけを書き換えて、SRAM に書く。配置は変わらない。
"""
import json
import pathlib
import subprocess
import sys
import time

ROOT = pathlib.Path(__file__).resolve().parents[4]
sys.path.insert(0, str(ROOT / "tests/fpga-hw"))
import hw_jtag  # noqa: E402
from hw_jtag import hw  # noqa: E402

CRYSTAL = 27
IDIVS, FBDIVS = range(1, 10), range(1, 65)
ODIVS = (2, 4, 8, 16, 32, 48, 64, 80, 96, 112, 128)
HEADER = 3                                                          # ビルドの番号と回路の名前
LAYOUTS = {"rv": (0x0F0F0003, "rvfm", 7, lambda v: v[1] + v[2] + v[3]),     # 答え違い・時間切れ・クロック違い
           "cpu": (0x0F0F0004, "cpuf", 4, lambda v: v[1])}                  # 指紋の違い (時間切れを含む)


def pll_setting(target):
    """(出力, IDIV, FBDIV, ODIV)。VCO は 500〜1250 MHz (8-10)"""
    found = [(abs(CRYSTAL * f / i - target), i, o, f) for i in IDIVS for f in FBDIVS for o in ODIVS
             if 500 <= CRYSTAL * f / i * o <= 1250]
    _, i, o, f = min(found)
    return CRYSTAL * f / i, i, f, o


def bitstream(folder, target):
    out, i, f, o = pll_setting(target)
    path = folder / f"{out:.3f}.fs"
    if not path.exists() or path.stat().st_mtime < (folder / "pnr.json").stat().st_mtime:     # 配置を作り直したら作り直す
        design = json.loads((folder / "pnr.json").read_text())
        pll = next(iter(design["modules"].values()))["cells"]["pll"]
        pll["parameters"].update(IDIV_SEL=f"{i - 1:032b}", FBDIV_SEL=f"{f - 1:032b}", ODIV_SEL=f"{o:032b}")
        (folder / "pll.json").write_text(json.dumps(design))
        subprocess.run(["gowin_pack", "-d", "GW2A-18C", "-o", str(path), str(folder / "pll.json")],
                       check=True, capture_output=True)
    return out, path


def read(layout):
    build, name, count, _ = layout
    run = subprocess.run(hw_jtag.openocd_args(hw_jtag.READ.format(count=HEADER + count)),
                         capture_output=True, text=True, timeout=20)
    values = hw_jtag.parse(run.stdout + run.stderr, HEADER + count)
    if values[:HEADER] != [build, *hw_jtag.id_words(name)]:
        raise hw.CannotMeasure(f"別の回路が動いている: {values[:HEADER]}")
    return values[HEADER:]


def fails(folder, layout, target, seconds):
    out, path = bitstream(folder, target)
    hw.load(str(path))
    time.sleep(0.2 + seconds)
    values = read(layout)
    failed = layout[3](values)
    print(f"{folder.parent.name}/{folder.name} {out:8.3f} MHz 回数 {values[0]:6} 失敗 {failed:6}", flush=True)
    return failed > 0 or values[0] == 0


def search(out, name):
    folder = out / name
    layout = LAYOUTS["cpu" if "/" in name else "rv"]
    if fails(folder, layout, CRYSTAL, 1.5):
        raise SystemExit(f"{name}: 27 MHz で失敗した。測る側を疑う")
    if layout is LAYOUTS["cpu"]:
        estimate = json.loads((out / "est.json").read_text())[name]
    else:
        estimate = json.loads((folder / "r.json").read_text())["fmax"]["fast"]["achieved"]
    grid = sorted({round(CRYSTAL * f / i, 6) for i in IDIVS for f in FBDIVS
                   if estimate * 0.85 <= CRYSTAL * f / i <= min(estimate * 3, 600)})
    good, broken = -1, len(grid)
    while broken - good > 1:
        middle = (good + broken) // 2
        if fails(folder, layout, grid[middle], 1.5):
            broken = middle
        else:
            good = middle
    # 境目の前後を長めに測り直す。まれな失敗は、短い測定では見逃す
    again = [k for k in range(max(0, good - 2), min(len(grid), broken + 3)) if fails(folder, layout, grid[k], 5)]
    broken = min([broken, *again])
    print(f"== {name} 見積り {estimate:.1f} 失敗 0 の最高 {grid[broken - 1] if broken else 0:.2f} "
          f"失敗の最低 {grid[broken] if broken < len(grid) else 0:.2f} MHz", flush=True)


def main():
    out = pathlib.Path(sys.argv[1])
    with hw.lock_board():
        try:
            for name in sys.argv[2:]:
                search(out, name)
        finally:          # 使用権を持っている間に、フラッシュの回路へ戻す
            subprocess.run(["openFPGALoader", "-b", "tangnano20k", "-r"], capture_output=True, check=False)


if __name__ == "__main__":
    main()
