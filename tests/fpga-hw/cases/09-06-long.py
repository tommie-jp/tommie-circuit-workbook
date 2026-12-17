"""9-6 を長く回す: 10 MHz の方形波を 10 分受け、594 MHz の側の食い違いを数える。回路は 9-6 と同じで、回路IDだけ違う。

594 MHz の側で 1 段目が待てる時間は 0.89 ns (nextpnr の SDF の遅いほう)。本文のモデルの仮の値 (窓 100 ps・τ 50 ps) なら
10 分で 14 回ほどの見込み。食い違いの数は 9-6 と同じく記録だけで、合否は 27 MHz の側の 0 回で決める
"""
import importlib.util
import os

ID = "9-6-long"
SLOW = True           # 約 10 分。題を名指ししたときだけ回す


def load_short():
    spec = importlib.util.spec_from_file_location("case_09_06", os.path.join(os.path.dirname(__file__), "09-06.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


short = load_short()
VERILOG = ["tests/fpga-hw/rtl/09-06-long.v", *short.VERILOG]
CST = short.CST
BREAK = short.BREAK
DATA_KHZ = (10_000,)
SECONDS = {10_000: 600}


def check(hw):
    short.check(hw, DATA_KHZ, SECONDS)
