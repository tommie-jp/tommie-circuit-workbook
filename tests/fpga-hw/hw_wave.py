"""波形の照合: パターンを実機で再生した記録を、同じパターンの iverilog の結果と 1 クロックずつ比べる。使い方は README.md"""
import binascii
import os
import re
import shutil
import subprocess
import tempfile
import time

import hw

DEPTH = 1024          # 記録のクロック数。rtl/hw-wave.v の 2^AW。延ばす題は DEPTH を書き、包みの AW もそろえる (7-10)
MIN_KNOWN = 0.9       # 期待値のうち 0 か 1 に決まっているべき割合。x だらけだと何が来ても一致してしまう
ACK = re.compile(rb"L([0-9a-f]{4})([0-9a-f]{4})([0-9a-f]{4})\n")
TB = """`timescale 1ns / 1ps
module tb_golden;
    reg clk = 1'b0, rst = 1'b1;
    reg  [{sw}-1:0] pat [0:{n}-1];
    reg  [{sw}-1:0] stim;
    wire [{pw}-1:0] probe;
    integer i;
    wave_dut u (.clk(clk), .rst(rst), .stim(stim), .probe(probe));
    initial begin
        $readmemh("{path}", pat);
        stim = pat[0];
        // 実機と同じに、rst と stim は立ち上がりの直後に変える。立ち下がりと重ねると、立ち下がりで動く回路の期待値が決まらない
        repeat (8) begin #4 clk = 1'b0; #5 clk = 1'b1; #1; end
        rst = 1'b0;
        for (i = 0; i < {depth}; i = i + 1) begin
            stim = pat[i < {n} ? i : {n} - 1];
            repeat ({every} - 1) begin #4 clk = 1'b0; #5 clk = 1'b1; #1; end
            #4 clk = 1'b0;
            #5 $display("%b", probe);
            clk = 1'b1; #1;
        end
        $finish(0);
    end
endmodule
"""


def crc(text):
    """CRC-16/CCITT-FALSE"""
    return binascii.crc_hqx(text.encode() if isinstance(text, str) else text, 0xFFFF)


def width(signals):
    return sum(bits for _, bits in signals)


# --- 送る字と、返った行 ---
def load_text(stim, bits, depth=DEPTH):
    if bits % 4:
        raise hw.CannotMeasure(f"STIM_BITS は 4 の倍数にする: {bits}")
    if not 1 <= len(stim) <= depth:
        raise hw.CannotMeasure(f"パターンは 1〜{depth} 語: {len(stim)}")
    if any(not 0 <= w < 1 << bits for w in stim):
        raise hw.CannotMeasure(f"{bits} ビットに入らない語がある")
    return "L" + "".join(f"{w:0{bits // 4}x}" for w in stim) + "E"


def check_ack(line, text):
    """パターンが化けずに届いたか。FPGA が数えた CRC を PC の CRC と比べる"""
    match = ACK.fullmatch(line)
    if not match or crc(line[:-5]) != int(match[3], 16):
        raise hw.CannotMeasure(f"パターンの受け取りの行が壊れている: {line[:40]!r}")
    if int(match[2], 16) != crc(text[1:-1]):      # 字の CRC
        raise hw.CannotMeasure(f"パターンが化けて届いた (FPGA が受けたのは {int(match[1], 16)} 語)")


def parse_record(line, run_no, count, bits, depth=DEPTH):
    """記録の行を probe の列にする。壊れた行・前の回の記録・クロックの抜けは「測れない」"""
    digits = 2 + bits // 4
    if len(line) != 9 + depth * digits + 5 or not re.fullmatch(rb"D[0-9a-f]+\n", line):
        raise hw.CannotMeasure(f"記録の行の形が違う ({len(line)} 字、頭 {line[:20]!r})")
    if crc(line[:-5]) != int(line[-5:-1], 16):
        raise hw.CannotMeasure("記録の CRC が合わない。シリアルで化けた")
    if (int(line[1:5], 16), int(line[5:9], 16)) != (run_no, count):
        raise hw.CannotMeasure(f"別の回の記録が届いた: {line[1:9]!r} (待っていたのは {run_no} 回めで {count} 語)")
    words = [int(line[9 + n * digits:9 + (n + 1) * digits], 16) for n in range(depth)]
    for n, word in enumerate(words):
        if word >> bits != n & 0xFF:
            raise hw.CannotMeasure(f"記録のクロックの番号が続いていない ({n} 番が {word >> bits})。治具の不具合")
    return [w & (1 << bits) - 1 for w in words]


# --- 期待値と照合 ---
def simulate(verilog, stim, stim_bits, bits, depth=DEPTH, data=None, every=1):
    """同じ wave_dut を iverilog で回す。every は rtl/hw-wave.v の EVERY。戻り値は 1 クロック 1 行の 2 進の字 (決まらない所は x)"""
    with tempfile.TemporaryDirectory() as tmp:
        path, tb, out = (os.path.join(tmp, n) for n in ("pat.hex", "tb.v", "tb"))
        with open(path, "w") as f:
            f.write("\n".join(f"{w:x}" for w in stim))
        for name, source in (data or {}).items():
            shutil.copy(os.path.join(hw.ROOT, source), os.path.join(tmp, name))
        with open(tb, "w") as f:
            f.write(TB.format(sw=stim_bits, pw=bits, n=len(stim), depth=depth, path=path, every=every))
        try:
            subprocess.run(["iverilog", "-g2012", "-s", "tb_golden", "-DHW_BUILD=0", "-I", tmp, "-o", out, tb,   # -I: data の `include の .vh
                            *(os.path.join(hw.ROOT, n) for n in verilog)], check=True, capture_output=True, text=True)
            said = subprocess.run(["vvp", "-n", out], check=True, capture_output=True, text=True, timeout=120, cwd=tmp).stdout
            # メモリより短い .hex を読むときの知らせは、波形の行ではないので除く
            rows = [line for line in said.split("\n") if line and "Not enough words in the file" not in line]
        except FileNotFoundError:
            raise hw.CannotMeasure("iverilog が無い。OSS CAD Suite の bin を PATH に足す (8-3 の 2)") from None
        except subprocess.CalledProcessError as e:
            raise hw.CannotMeasure(f"期待値のシミュレーションが失敗した: {e.stderr[-300:]}") from None
        except subprocess.TimeoutExpired:
            raise hw.CannotMeasure("期待値のシミュレーションが 2 分で終わらない") from None
    if len(rows) != depth or any(not re.fullmatch(f"[01xz]{{{bits}}}", r) for r in rows):
        raise hw.CannotMeasure(f"期待値の形が違う ({len(rows)} 行)")
    return rows


def split(row, signals):
    """2 進の字 1 行を {信号の名前: 字} にする。signals は下のビットから。名前が空なら飛ばす"""
    fields, end = {}, len(row)
    for name, bits in signals:
        if name:
            fields[name] = row[end - bits:end]
        end -= bits
    return fields


def to_rows(probes, signals):
    return [f"{p:0{width(signals)}b}" for p in probes]


def first_diff(probes, golden, signals):
    """最初に食い違う (クロック, 信号, 実機, 期待)。期待が x のビットは比べない"""
    for n, (got, want) in enumerate(zip(to_rows(probes, signals), golden)):
        wants = split(want, signals)
        for name, g in split(got, signals).items():
            if any(w in "01" and w != b for b, w in zip(g, wants[name])):
                return n, name, g, wants[name]
    return None


def check_known(golden, signals=()):
    """期待値の決まっているビットの数。少な過ぎれば比べたことにならないので「測れない」。
    signals を渡すと信号ごとにも見る。入力の写しは必ず決まっているので、全体の割合だけでは、x だけの出力を見逃す"""
    known, total = sum(c in "01" for row in golden for c in row), sum(map(len, golden))
    if known < MIN_KNOWN * total:
        raise hw.CannotMeasure(f"期待値が x だらけ ({total} ビットのうち決まっているのは {known})。リセットの抜けを疑う")
    for name, _ in signals:
        bits = "".join(split(row, signals)[name] for row in golden) if name else ""
        if bits and sum(c in "01" for c in bits) < MIN_KNOWN * len(bits):
            raise hw.CannotMeasure(f"{name} の期待値が x だらけで、比べたことにならない")
    return known


def check_echo(probes, stim, signals, echo):
    """probe に写した stim が、入れたパターンのままか。違えば回路でなく治具の不具合"""
    widths = dict(signals)
    for n, row in enumerate(to_rows(probes, signals)):
        word = stim[min(n, len(stim) - 1)]
        for name, low in echo.items():
            want = word >> low & (1 << widths[name]) - 1
            got = int(split(row, signals)[name], 2)
            if got != want:
                raise hw.CannotMeasure(f"再生がパターンと違う (クロック {n} の {name} が {got}、入れたのは {want})。治具の不具合")


def write_vcd(path, probes, golden, signals, clk_hz=27_000_000):
    """実機 (hw) と期待 (sim) を並べた VCD。波形ビューアで食い違いを見る"""
    tracks = [(scope, name, rows, bits) for scope, rows in (("hw", to_rows(probes, signals)), ("sim", golden))
              for name, bits in signals if name]
    with open(path, "w") as f:
        f.write("$timescale 1ps $end\n")
        for i, (scope, name, _, bits) in enumerate(tracks):
            f.write(f"$scope module {scope} $end\n$var wire {bits} {chr(33 + i)} {name} $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        last = {}
        for n in range(len(probes)):
            f.write(f"#{round(n * 1e12 / clk_hz)}\n")
            for i, (_, name, rows, _) in enumerate(tracks):
                value = split(rows[n], signals)[name]
                if last.get(i) != value:
                    f.write(f"b{value} {chr(33 + i)}\n")
                last = {**last, i: value}


# --- 実機 ---
def read_line(port, timeout):
    got, end = b"", time.monotonic() + timeout
    while not got.endswith(b"\n"):
        if time.monotonic() > end:
            raise hw.CannotMeasure(f"治具の行が {timeout} 秒で届かない ({len(got)} 字、終わり {got[-20:]!r})")
        got += port.read(max(1, port.in_waiting))
    return got


def load(board, text):
    """パターンを入れ、化けずに届いたかを見る。回路IDとビルドIDの行から治具へつなぎ替えたあとで呼ぶ"""
    time.sleep(0.05)
    board.port.reset_input_buffer()
    board.port.write(text.encode())
    check_ack(read_line(board.port, 5 + len(text) * 10 / hw.BAUD), text)


def play(board, run_no, count, bits, depth=DEPTH):
    """1 回再生して probe の列を返す。run_no は書き込んでから何回めの再生か"""
    board.port.write(b"G")
    timeout = 5 + depth * (2 + bits // 4) * 10 / hw.BAUD        # 1 字は 10 ビット
    return parse_record(read_line(board.port, timeout), run_no, count, bits, depth)


def switch(board):
    """回路IDとビルドIDの行が終わった所で、改行 1 字で治具につなぎ替える"""
    try:
        board.reports(1)
    except AssertionError as e:
        raise hw.CannotMeasure(f"治具につなぎ替える前に回路IDとビルドIDの行が止まった。{e}") from None
    board.port.write(b"\n")


def capture(board, stim, stim_bits, bits, runs, depth=DEPTH):
    """パターンを入れて runs 回再生する。戻り値は probe の列の列"""
    text = load_text(stim, stim_bits, depth)
    switch(board)
    load(board, text)
    return [play(board, n, len(stim), bits, depth) for n in range(1, runs + 1)]


def check(board, verilog, stim, stim_bits, signals, echo, runs=3, depth=DEPTH, data=None, every=1):
    """実機の記録を期待値と比べて判定に足し、信号ごとの値の列 (実機の最後の回) を返す"""
    bits = width(signals)
    if bits % 4:
        raise hw.CannotMeasure(f"SIGNALS の合計は 4 の倍数にする: {bits}")
    golden = simulate(verilog, stim, stim_bits, bits, depth, data, every)
    known = check_known(golden, signals)
    records = capture(board, stim, stim_bits, bits, runs, depth)
    for n, probes in enumerate(records, 1):
        compare(board, f"{n} 回め、{depth} クロック {known} ビット", n, probes, golden, stim, signals, echo)
    return to_fields(records[-1], signals)


def to_fields(probes, signals):
    return [{k: int(v, 2) for k, v in split(row, signals).items()} for row in to_rows(probes, signals)]


def compare(board, name, run_no, probes, golden, stim, signals, echo, clk_hz=27_000_000):
    """1 回ぶんの記録を期待値と比べて判定に足し、VCD を残す"""
    check_echo(probes, stim, signals, echo)
    diff = first_diff(probes, golden, signals)
    path = os.path.join(hw.ROOT, "out", "fpga-hw", f"{board.case_id}-run{run_no}.vcd")
    try:
        write_vcd(path, probes, golden, signals, clk_hz)
    except OSError as e:
        raise hw.CannotMeasure(f"波形の記録を書けない: {e}") from e
    got = "一致" if diff is None else f"クロック {diff[0]} の {diff[1]} が {diff[2]} (期待 {diff[3]})"
    board.equal(name, got, "一致")
