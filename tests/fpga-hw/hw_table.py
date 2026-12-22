"""波形の照合を、表の 1 件で 1 題足す。包みの Verilog と入力の列はここで作る。使い方は README.md の「表で足す題」"""
import os
import random
import types

import hw
import hw_wave as wave

GENERATED = "out/fpga-hw/gen"
JIG = ["tests/fpga-hw/rtl/hw-wave.v", "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/hw-wave.cst"]
# リセットの無い題のクロック ck。入力 go が 1 の間だけ、clk の 2 分の 1 の速さで進める。go の長さを題の 1 周の倍数にして、
# 再生が終わるたびに初めの状態へ戻す。立ち下がりで作るのは、入力が変わるのと重ねないため
GATED = "reg ck; initial ck = 0; always @(negedge clk) ck <= go & ~ck;\n"
# 大きい回路の ck。普通の配線で配ると、ck の届く時刻が FF ごとにずれて hold 違反になる (8-36〜8-39)。
# そこで ck を全体クロックの配線 (BUFG) に乗せ、clk の 4 分の 1 (2 クロック上がり、2 クロック下がる) で進める。
#   - 題への入力は latched() で、ck が上がる 1 クロック前に受けて 4 クロック止めておく
#   - 題の出力は retimed() で、ck が上がって 3 クロック後に受ける
# BUFG の遅れは nextpnr が確かめない (ck を clk と無関係のクロックと見る) が、これで遅れが 3 クロック (111 ns) より短い限り
# 実機と iverilog が同じになる。go が 0 になっても ck は 1 周を終えてから止まる。
# 実機では、書き込んだ後の BUFG の最初の立ち上がりが FF に届かない (2026-12-19。ck 1 周に 1 語の記録で、どの 1 回を落とした
# シミュレーションとも 4096 語が一致し、途中で 200 クロック止めても 2 回めは落ちなかった)。そこで実機だけ、go より前に
# 空の立ち上がりを 1 回出して落とさせる。実機が落とさなければ、題は立ち上がりを 1 回余分に受けて不合格になる (黙って通らない)。
# iverilog では BUFG を素通しにし、空の立ち上がりも出さない (Yosys は SYNTHESIS を定める)
GATED_BUF = """reg [1:0] ph; initial ph = 2'd0;
wire [1:0] ph_n = (go | (ph != 2'd0)) ? ph + 2'd1 : 2'd0;
always @(negedge clk) ph <= ph_n;
wire ck;
`ifdef SYNTHESIS
reg [2:0] boot = 3'd0; always @(negedge clk) if (boot != 3'd7) boot <= boot + 3'd1;
reg ck_src = 1'b0; always @(negedge clk) ck_src <= ph_n[1] | (boot == 3'd3);
BUFG u_ck (.I(ck_src), .O(ck));
`else
assign ck = ph[1];
`endif
"""


def latched(ins):
    """題への入力 (名前, ビット数) を、ck が上がる 1 クロック前 (ph が 0 の立ち下がり) に受ける。題は 名前_q につなぐ"""
    return "".join(f"reg [{b - 1}:0] {n}_q = {b}'d0; always @(negedge clk) if (ph == 2'd0) {n}_q <= {n};\n" for n, b in ins)


def retimed(outs):
    """題の出力 (名前, ビット数) を、ck が上がって 3 クロック後 (ph が 0 に戻った立ち下がり) に受けて記録に渡す。題は 名前_w につなぐ"""
    return "".join(f"wire [{b - 1}:0] {n}_w; reg [{b - 1}:0] {n}_r = {b}'d0; always @(negedge clk) if (ph == 2'd0) {n}_r <= {n}_w; "
                   f"assign {n} = {n}_r;\n" for n, b in outs)


WRAPPER = """// {id} の包み。hw_table.py が作った物なので、手で直さない
module wave_dut (input clk, rst, input [{sw}-1:0] stim, output [{pw}-1:0] probe);
{wires}
{body}
    assign probe = {{{probe}}};
endmodule

module hw_top (input clk, rxd, output txd);
    wire dut_rst, wave_txd;
    wire [{sw}-1:0] stim;
    wire [{pw}-1:0] probe;
    wave_dut u_dut (.clk(clk), .rst(dut_rst), .stim(stim), .probe(probe));
    hw_wave #(.SW({sw}), .PW({pw}), .AW({aw}), .EVERY({every})) u_wave (
        .clk(clk), .rxd(rxd), .txd(wave_txd), .dut_rst(dut_rst), .stim(stim), .probe(probe));
    hw_handover #(.ID_LEN({id_len}), .ID("{id}"), .BUILD(`HW_BUILD), .LIMIT(17'h10000)) u_id (
        .clk(clk), .rxd(rxd), .dut_txd(wave_txd), .txd(txd));
endmodule
"""


def up4(bits):
    return (bits + 3) // 4 * 4


def pack(row, ins):
    """{名前: 値} を stim の 1 語にする。書いていない名前は 0"""
    word, low = 0, 0
    for name, bits in ins:
        word |= (row.get(name, 0) & (1 << bits) - 1) << low
        low += bits
    return word


def random_rows(rnd, ins, count, rates):
    """でたらめな入力。rates は 1 ビットの入力が 1 になる割合"""
    return [{name: int(rnd.random() < rates[name]) if name in rates else rnd.getrandbits(bits) for name, bits in ins}
            for _ in range(count)]


def make_stim(case_id, ins, depth, rates, rows):
    """最初の語は全部 0 (再生を待つ間も入り続けるため)。rows があれば先に入れる。残りは全部の組か、でたらめ"""
    bits = sum(b for _, b in ins)
    first = [0] + [pack(r, ins) for r in rows]
    room = depth - len(first)
    if room < 0:
        raise ValueError(f"{case_id}: 入力が {-room} 語多い")
    every = [n for n in range(1 << bits)] if not rates and not rows and 1 << bits <= room else []
    rnd = random.Random(case_id)
    return first + every + [pack(r, ins) for r in random_rows(rnd, ins, room - len(every), rates)]


# --- 入力の列の部品。どれも {名前: 値} の列を返す
def hold(count, **values):
    """同じ値を count クロック続ける"""
    return [dict(values)] * count


def uart_rows(data, clocks, name="line", idle=40):
    """UART (8N1) で data を送る線。1 ビット clocks クロック (小数でもよい)、字の間は idle クロック空ける"""
    rows = hold(idle, **{name: 1})
    for byte in data:
        bits = [0, *(byte >> i & 1 for i in range(8)), 1]
        rows = rows + [{name: bits[int(n / clocks)]} for n in range(round(10 * clocks))] + hold(idle, **{name: 1})
    return rows


def wrapper(case_id, ins, outs, body, depth, every=1):
    stim_bits, out_bits = sum(b for _, b in ins), sum(b for _, b in outs)
    sw, pw = up4(stim_bits), up4(out_bits + stim_bits)
    lines, low = [], 0
    for name, bits in ins:
        lines = [*lines, f"    wire [{bits - 1}:0] {name} = stim[{low + bits - 1}:{low}];"]
        low += bits
    lines = lines + [f"    wire [{bits - 1}:0] {name};" for name, bits in outs]
    pad = pw - out_bits - stim_bits
    probe = ([f"{pad}'d0"] if pad else []) + [name for name, _ in reversed([*outs, *ins])]
    return WRAPPER.format(id=case_id, id_len=len(case_id), sw=sw, pw=pw, aw=depth.bit_length() - 1, every=every, wires="\n".join(lines),
                          body="\n".join("    " + line.strip() for line in body.strip().splitlines()), probe=", ".join(probe))


def write_generated(file, text):
    name = f"{GENERATED}/{file}"
    path = os.path.join(hw.ROOT, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if not os.path.exists(path) or open(path).read() != text:
        with open(f"{path}.{os.getpid()}", "w") as f:       # 別の端末で同時に回しても、書きかけを読ませない
            f.write(text)
        os.replace(f"{path}.{os.getpid()}", path)
    return name


def check_inputs(case_id, ins, depth, rates, rows):
    """綴りの違う名前は、黙って別の試験になる (期待値も同じに変わるので合格する)。ここで止める"""
    widths = dict(ins)
    unknown = {name for row in [rates, *rows] for name in row} - set(widths)
    wide = [name for name, rate in rates.items() if widths.get(name, 1) > 1 and rate]
    if unknown or wide or depth & depth - 1:
        raise ValueError(f"{case_id}: 無い入力 {sorted(unknown)}、rates を付けられない広い入力 {wide}、depth {depth} (2 の累乗にする)")


def case(case_id, files, ins, outs, body, break_at, *, rates=None, rows=(), depth=wave.DEPTH, freq=27, steady=(), data=None,
         every=1, runs=2):
    """1 題ぶん。files は題の Verilog (リポジトリの根から)。ins・outs は (名前, ビット数) の列。
    body は題の回路のつなぎ方で、clk・rst と ins・outs の名前が使える。break_at は (files の何番目, 前の字, 後の字)。
    runs は書き込んでから何回再生して比べるか。初めの状態へ戻せない題 (レベルメーターのある 8-29・8-30・8-33〜8-40・15-10) は 1"""
    check_inputs(case_id, ins, depth, rates or {}, rows)
    stim = make_stim(case_id, ins, depth, rates or {}, list(rows))
    stim_bits = up4(sum(b for _, b in ins))
    signals = [*outs, *ins]
    pad = up4(wave.width(signals)) - wave.width(signals)
    signals = signals + ([("", pad)] if pad else [])
    low, echo = 0, {}
    for name, bits in ins:
        echo, low = {**echo, name: low}, low + bits
    made = write_generated(f"{case_id}.v", wrapper(case_id, ins, outs, body, depth, every))
    verilog = [made, *files, *(f for f in JIG if f not in files)]

    def check(board):
        wave.check(board, verilog, stim, stim_bits, signals, echo, runs=runs, depth=depth, data=data, every=every)

    return types.SimpleNamespace(ID=case_id, VERILOG=verilog, CST=CST, FREQ=freq, check=check, FROM_TABLE=True,
                                 BREAK=(files[break_at[0]], break_at[1], break_at[2]),
                                 STIM=stim, STIM_BITS=stim_bits, SIGNALS=signals, DEPTH=depth, STEADY=steady, DATA=data or {}, EVERY=every)
