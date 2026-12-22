"""第 8 章: FPGA に載せる"""
import random

from hw_table import GATED, GATED_BUF, case, hold, latched, retimed, uart_rows

SIM = "06-fpga/08-fpga-board/sim/"
CLR = ("clr", 1)
RARE = {"clr": 0.005}
COMB = "06-fpga/01-combinational/sim/"
WRITE_ALL = [{"we": 1, "addr": n, "din": 13 * n + 5 & 255} for n in range(16)]      # 先に全部の番地へ書いておく


def button_rows(count):
    rnd = random.Random("8-3")
    return [{"go": 1, "s1": int(rnd.random() < 0.05), "s2": int(rnd.random() < 0.05)} for _ in range(count)]


def tone_rows(*steps):
    """8-34〜8-39 の筋書き。steps は (ボタン, 記録の語の数)。ボタンは "" (離す)・"s1"・"s2"。go はずっと 1"""
    rows = []
    for button, count in steps:
        rows = rows + hold(count, go=1, **({button: 1} if button else {}))
    return rows


# 8-33〜8-39 の音色の題。ck が clk の 4 分の 1 なので 256 クロックに 1 語 (1 標本 = 9 語、8-30 と同じ) を記録し、テンポを 2000 倍にする。
# ボタンを読む間隔は 2 標本、長押しは 3 回読んだ時 (6 標本)。短押しは 4 標本 (36 語)、長押しは 10 標本 (90 語)
TONE = "SCALE(2000), .GAP(20'd1), .PAUSE(20'd30), .DEB(9'd2), .BLINK(15'd50)"
TONE_LONG = TONE + ", .LONG(7'd3), .SHOW(16'd40)"
TONE_REV = TONE_LONG + ", .N1(11'd23), .N2(11'd37)"
TONE_PORTS = """u (.clk(ck), .s1(s1_q), .s2(s2_q), .pa_en(pa_en_w), .bclk(bclk_w), .lrclk(lrclk_w), .din(din_w), .led_n(led_n_w), .rgb(rgb_w));"""
TONE_IO = ([("go", 1), ("s1", 1), ("s2", 1)], [("pa_en", 1), ("bclk", 1), ("lrclk", 1), ("din", 1), ("led_n", 6), ("rgb", 1)])
# ck は BUFG に乗せ、clk の 4 分の 1 で進める。入力と出力は ck の 1 周の決まった時に受ける (hw_table.py の GATED_BUF)。
# GATED (普通の配線の ck) では、8-36〜8-39 の hold 違反が 99 の種でも消えず、消えた配置でも実機が食い違った (2026-12-19)。7 題とも同じ包みにそろえる
TONE_GATED = GATED_BUF + latched([("s1", 1), ("s2", 1)]) + retimed(TONE_IO[1])
I2S = "06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v"
# RGB LED のレベルメーター (8-29) とその送り手 (7-12)。8-29 からあとの音の出る題がつなぐ
METER = SIM + "29-level-meter.v"
WS2812 = "06-fpga/07-serial/sim/12-ws2812.v"
METER_HEX = {"29-level-meter.hex": SIM + "29-level-meter.hex"}
ENV = SIM + "33-envelope-env.v"
SONGS32 = {"33-envelope-songs.hex": SIM + "33-envelope-songs.hex", "33-envelope-ftw.hex": SIM + "33-envelope-ftw.hex"}
SONGS35 = {"36-chord-songs.hex": SIM + "36-chord-songs.hex", "36-chord-starts.vh": SIM + "36-chord-starts.vh", "33-envelope-ftw.hex": SIM + "33-envelope-ftw.hex"}
SONGS36 = {**SONGS35, "37-wave-tables.hex": SIM + "37-wave-tables.hex"}
SONGS37 = {**SONGS36, "38-ks-delay.hex": SIM + "38-ks-delay.hex"}
SONGS38 = {**SONGS37, "39-fm-sine.hex": SIM + "39-fm-sine.hex"}
SONGS39 = {**{k: v for k, v in SONGS38.items() if not k.startswith("36-chord")},
           "40-grand-songs.hex": SIM + "40-grand-songs.hex", "40-grand-starts.vh": SIM + "40-grand-starts.vh",
           **METER_HEX}
# 曲 1 → S1 で曲 2 → S1 で曲 3 → S1 で曲 4 → S2 を短く (音量) → S1 を長く (8-35 から残響を切る) → S2 を長く (始めに戻る)。
# 8-34〜8-39 は書き込んだ直後の 1 回だけを比べる (runs=1)。8-35 からは残響と弦の輪のメモリと輪の位置が始めに戻らないため (8-34 も同じ筋書きにそろえた)。全部で 910 標本 (8190 語)
TONE_STEPS = tone_rows(("", 1350), ("s1", 36), ("", 1314), ("s1", 36), ("", 864), ("s1", 36), ("", 1800), ("s2", 36), ("", 864),
                       ("s1", 90), ("", 810), ("s2", 90), ("", 864))


CASES = [
    case("8-1", [SIM + "01-lut-ff-routing-count2.v", SIM + "01-lut-ff-routing-maj3.v"], [("a", 1), ("b", 1), ("c", 1), CLR],
         [("q", 2), ("y", 1)],
         "count2 u (.clk(clk), .rst(rst | clr), .q(q)); maj3 v (.a(a), .b(b), .c(c), .y(y));",
         (1, "| (a & c)", "| (a ^ c)"), rates={"clr": 0.05}),
    # 1 周は 9 × 6 = 54 クロック。ck は 2 分の 1 なので、go は 108 の倍数
    case("8-3", [SIM + "03-tang-nano-20k-first-test-top.v"], [("go", 1), ("s1", 1), ("s2", 1)], [("led_n", 6)],
         GATED + "top #(.STEP(9)) u (.clk(ck), .s1(s1), .s2(s2), .led_n(led_n));",
         (0, "6'b000001 << pos", "6'b000010 << pos"), rows=button_rows(108 * 9), rates={"go": 0}),
    case("8-4", [SIM + "04-blink-flow-blink.v"], [CLR], [("led", 1), ("odd", 1)],
         """blink #(.CLK_HZ(20), .BLINK_HZ(1)) u (.clk(clk), .rst(rst | clr), .led(led));
            blink #(.CLK_HZ(27), .BLINK_HZ(1)) v (.clk(clk), .rst(rst | clr), .led(odd));""",
         (0, "HALF[W-1:0] - 1'b1", "HALF[W-1:0]"), rates=RARE),
    case("8-6", [SIM + "06-same-verilog-on-fpga-td4.v", SIM + "04-blink-flow-blink.v", "06-fpga/05-soft-fpga-pico/sim/08-td4.v",
                 SIM + "06-same-verilog-on-fpga-gates.v", COMB + "01-assign-gates.v"], [("sw_n", 4)],
         [("led_n", 4), ("out", 4), ("slow", 1), ("g", 4), ("g_n", 4)],
         """reg hold_n; always @(posedge clk) hold_n <= ~rst;      // TD4 のリセットは非同期なので、縁を作る
            top_td4 #(.CLK_HZ(50)) u (.clk(clk), .rst_n(hold_n), .sw_n(sw_n), .led_n(led_n), .out(out), .td4_clk(slow));
            top_gates v (.sw_n(sw_n[3:2]), .led_n(g_n), .out(g));""",
         (0, "~out_port;", "out_port;")),
    case("8-7", [SIM + "07-speed-soft-vs-fpga.v", "06-fpga/00-tools/sim/05-first-counter-web.v"], [CLR], [("q3", 1), ("q4", 1)],
         """reg hold_n; always @(posedge clk) hold_n <= ~(rst | clr);       // counter のリセットは非同期なので、FF で受けてから渡す
            top_count u (.clk(clk), .rst_n(hold_n), .q3(q3), .q4(q4));""",
         (0, "count[4]", "count[5]"), rates=RARE),
    # メモリの中身は再生の間も残るので、頭で全部の番地に書いてから、でたらめに読み書きする
    case("8-11", [SIM + "11-block-ram.v", SIM + "11-block-ram-async.v", SIM + "11-block-ram-rom.v"],
         [("we", 1), ("addr", 4), ("din", 8)], [("sync", 8), ("async", 8), ("rom", 8)],
         """ram      #(.ABITS(4), .WIDTH(8)) u (.clk(clk), .we(we), .addr(addr), .din(din), .dout(sync));
            ramasync #(.ABITS(4), .WIDTH(8)) v (.clk(clk), .we(we), .addr(addr), .din(din), .dout(async));
            rom256 w (.clk(clk), .addr({din[3:0], addr}), .dout(rom));""",
         (2, "dout <= mem[addr];", "dout <= mem[addr ^ 8'd1];"), rows=WRITE_ALL, rates={"we": 0.3},
         data={"rom.hex": SIM + "11-block-ram-rom.hex"}),
    case("8-13", [SIM + "13-divide-for-breadboard-clkdiv.v"], [CLR], [("by9", 1), ("by27", 1), ("by270", 1)],
         """clkdiv #(.N(9))   u (.clk(clk), .rst(rst | clr), .out(by9));
            clkdiv #(.N(27))  v (.clk(clk), .rst(rst | clr), .out(by27));
            clkdiv #(.N(270)) w (.clk(clk), .rst(rst | clr), .out(by270));""",
         (0, "N[W-1:0] / 2;", "N[W-1:0] / 2 + 1'b1;"), rates={"clr": 0.001}, depth=2048),
    case("8-14", [SIM + "14-lut4-function.v"], [("n", 8)], [("parity", 1), ("p4", 1), ("p5", 1), ("p6", 1), ("p7", 1), ("p8", 1), ("eq", 1)],
         """parity4 u0 (.d(n[3:0]), .y(parity));
            prime4 u1 (.n(n[3:0]), .y(p4)); prime5 u2 (.n(n[4:0]), .y(p5)); prime6 u3 (.n(n[5:0]), .y(p6));
            prime7 u4 (.n(n[6:0]), .y(p7)); prime8 u5 (.n(n), .y(p8));
            eq4 u6 (.a(n[7:4]), .b(n[3:0]), .y(eq));""",
         (0, "d[0] ^ d[1] ^ d[2] ^ d[3]", "d[0] ^ d[1] ^ d[2] | d[3]")),
    case("8-15", [SIM + "15-carry-chain-add8.v"], [("a", 8), ("b", 8)], [("s", 9)], "add8 u (.a(a), .b(b), .s(s));",
         (0, "s = a + b;", "s = a + {b[7:1], 1'b0};"), depth=4096),
    # 画面の 5 行ぶん。縦の同期は 480 行より先なので、記録には入らない。符号化の回路だけは、でたらめな色でも試す
    case("8-19", [SIM + "19-hdmi-tmds.v", SIM + "19-hdmi-timing.v", SIM + "19-hdmi-video.v"], [("de", 1), ("ctrl", 2), ("d", 8)],
         [("q", 10), ("blue", 10), ("green", 10), ("red", 10), ("de_q", 1), ("hs", 1), ("vs", 1)],
         """tmds_encoder u (.clk(clk), .rst(rst), .de(de), .ctrl(ctrl), .d(d), .q(q));
            video_core v (.clk(clk), .rst(rst), .tmds0(blue), .tmds1(green), .tmds2(red), .de_q(de_q), .hsync_q(hs), .vsync_q(vs));""",
         (0, "cnt + (qm[8] ? 6'sd2 : 6'sd0)", "cnt + (qm[8] ? 6'sd1 : 6'sd0)"), rates={"de": 0.95}, depth=4096, steady=("vs",)),
    # 1 フレームは 576 クロック = 記録の 230.4 語。HALF を 3 に縮め、矩形波の 1 周期は 6 フレーム。
    # リセットが無いので、2 回めも同じ状態から始まるよう、30 フレーム (6912 語。矩形波 5 周期) でちょうど元の状態に戻す
    case("8-28", [SIM + "28-beep-top.v"], [("go", 1)], [("pa_en", 1), ("bclk", 1), ("lrclk", 1), ("din", 1)],
         GATED + "top #(.HALF(6'd3)) u (.clk(ck), .pa_en(pa_en), .bclk(bclk), .lrclk(lrclk), .din(din));",
         (0, "~(nslot[3:0] - 4'd1)", "~nslot[3:0]"),
         rows=hold(6912, go=1), rates={"go": 0}, depth=8192, every=5, steady=("pa_en",)),
    # 1 フレームは 576 クロック = 記録の 230.4 語。区切りを 3 標本・半周期を 2 と 3 標本に縮める。
    # リセットが無いので、S2 (やり直し) を押したまま終わり、次の回は動き出した直後 (b2 の初期値が 11) と同じ状態から始める。
    # 35 フレーム (8064 語) で i2s_tx の位相も元に戻る。S2 → ピピピ (18 フレーム) → 黙る → S1 を 8 フレーム → 離す → S2
    case("8-29", [SIM + "29-beep-button-top.v", METER, "06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v", WS2812],
         [("go", 1), ("s1", 1), ("s2", 1)],
         [("pa_en", 1), ("bclk", 1), ("lrclk", 1), ("din", 1), ("led_n", 6), ("rgb", 1)],
         GATED + """top #(.HALF_PI(6'd2), .HALF_SW(6'd3), .STEP(13'd3), .BLINK(15'd50)) u (.clk(ck), .s1(s1), .s2(s2),
                .pa_en(pa_en), .bclk(bclk), .lrclk(lrclk), .din(din), .led_n(led_n), .rgb(rgb));""",
         (0, "if (part == 3'd5) state <= IDLE;", "if (part == 3'd3) state <= IDLE;"),
         rows=hold(231, go=1, s2=1) + hold(4840, go=1) + hold(1843, go=1, s1=1) + hold(919, go=1) + hold(231, go=1, s2=1),
         rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=5, steady=("pa_en",), data=METER_HEX),
    # 記録は 128 クロックに 1 語で、1 フレーム (1 標本) = 9 語。900 標本 (8100 語) を見る。半周期の表 (40〜120 標本) は本物のまま、
    # テンポを 2000 倍にする (16 分音符 2〜5 標本)。S2 → 曲 1 (きらきら星) から順に → S1 で次の曲へ → S2。
    # 900 標本は 5 の倍数なので、最後の S2 で i2s_tx の位相も含めて元の状態に戻る (8-29 と同じ)
    case("8-30", [SIM + "30-melody-top.v", METER, "06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v", WS2812], [("go", 1), ("s1", 1), ("s2", 1)],
         [("pa_en", 1), ("bclk", 1), ("lrclk", 1), ("din", 1), ("led_n", 6), ("rgb", 1)],
         GATED + """top #(.SCALE(2000), .GAP(20'd1), .PAUSE(20'd30), .DEB(9'd2), .BLINK(15'd50)) u (.clk(ck), .s1(s1), .s2(s2),
                .pa_en(pa_en), .bclk(bclk), .lrclk(lrclk), .din(din), .led_n(led_n), .rgb(rgb));""",
         (0, "rem  <= word[5:0] * sixteenth_of(song) - 20'd1;", "rem  <= word[5:0] * sixteenth_of(song);"),
         rows=hold(9, go=1, s2=1) + hold(5400, go=1) + hold(90, go=1, s1=1) + hold(2592, go=1) + hold(9, go=1, s2=1),
         rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=128, steady=("pa_en",), data={"songs.hex": SIM + "30-melody-songs.hex", **METER_HEX}),
    # 8-30 と同じ筋書き。S2 はやり直しなので、S2 を押したまま終わり、2 回めも同じ状態から始まる
    case("8-33", [SIM + "33-envelope-top.v", ENV, I2S, METER, WS2812], *TONE_IO,
         TONE_GATED + "top #(." + TONE + ") " + TONE_PORTS,
         (1, "else level_n = level - (above >> dec);", "else level_n = level - (above >> (dec - 4'd1));"),
         rows=hold(9, go=1, s2=1) + hold(5400, go=1) + hold(90, go=1, s1=1) + hold(2592, go=1) + hold(9, go=1, s2=1),
         rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=256, steady=("pa_en",), data={**SONGS32, **METER_HEX}),
    case("8-34", [SIM + "34-volume-top.v", ENV, I2S, METER, WS2812], *TONE_IO,
         TONE_GATED + "top #(." + TONE_LONG + ") " + TONE_PORTS,
         (0, "target = 15'd1024 << vol;", "target = 15'd1024 << (vol + 3'd1);"),
         rows=TONE_STEPS, rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=256, steady=("pa_en",), data={**SONGS32, **METER_HEX}, runs=1),
    case("8-35", [SIM + "35-reverb-top.v", ENV, I2S, METER, WS2812], *TONE_IO,
         TONE_GATED + "top #(." + TONE_REV + ") " + TONE_PORTS,
         (0, "y2  = (dry >>> 2)", "y2  = (dry >>> 3)"),
         rows=TONE_STEPS, rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=256, steady=("pa_en",), data={**SONGS32, **METER_HEX}, runs=1),
    case("8-36", [SIM + "36-chord-top.v", ENV, I2S, METER, WS2812], *TONE_IO,
         TONE_GATED + "top #(." + TONE_REV + ") " + TONE_PORTS,
         (0, "($signed(prod[31:16]) >>> 1);   // 伴奏は半分", "($signed(prod[31:16]) >>> 2);   // 伴奏は半分"),
         rows=TONE_STEPS, rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=256, steady=("pa_en",), data={**SONGS35, **METER_HEX}, runs=1),
    case("8-37", [SIM + "37-wave-top.v", ENV, I2S, METER, WS2812], *TONE_IO,
         TONE_GATED + "top #(." + TONE_REV + ") " + TONE_PORTS,
         (0, "frac = vphase[v][15:8];", "frac = vphase[v][14:7];"),
         rows=TONE_STEPS, rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=256, steady=("pa_en",), data={**SONGS36, **METER_HEX}, runs=1),
    case("8-38", [SIM + "38-ks-top.v", ENV, I2S, METER, WS2812], *TONE_IO,
         TONE_GATED + "top #(." + TONE_REV + ") " + TONE_PORTS,
         (0, "nz0   = $signed(lfsr) >>> 3;", "nz0   = $signed(lfsr) >>> 1;"),
         rows=TONE_STEPS, rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=256, steady=("pa_en",), data={**SONGS37, **METER_HEX}, runs=1),
    case("8-39", [SIM + "39-fm-top.v", ENV, I2S, METER, WS2812], *TONE_IO,
         TONE_GATED + "top #(." + TONE_REV + ") " + TONE_PORTS,
         (0, "wire [23:0] cph  = vphase[v] + moff[29:6];", "wire [23:0] cph  = vphase[v] + moff[28:5];"),
         rows=TONE_STEPS, rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=256, steady=("pa_en",), data={**SONGS38, **METER_HEX}, runs=1),
    # 筋書きの曲 1〜4 のどれも 8 声部と音栓で鳴る (曲 4 は弦なので、輪の長さの表を引く番号を音栓でずらす所も通る)
    case("8-40", [SIM + "40-grand-top.v", ENV, I2S, METER, WS2812], *TONE_IO,
         TONE_GATED + "top #(." + TONE_REV + ") " + TONE_PORTS,
         (0, "(ftw << sp[3:2]);", "ftw;"),
         rows=TONE_STEPS, rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=256, steady=("pa_en",), data=SONGS39, runs=1),
]
