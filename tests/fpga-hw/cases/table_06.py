"""第 6 章: 状態機械。待ち時間は、記録に入るように短くする"""
import random

from hw_table import case, hold

SIM = "06-fpga/06-state-machines/sim/"
CLR = ("clr", 1)
RARE = {"clr": 0.005}
SEG7 = SIM + "07-timer-99s-seg7dec.v"


def bouncing(seed, name, lengths):
    """押しボタンの線 (押すと 0)。変わり目ごとに、1〜3 クロックの跳ねを入れる"""
    rnd, level, rows = random.Random(seed), 1, []
    for length in lengths:
        for _ in range(rnd.randrange(4)):
            level ^= 1
            rows += hold(rnd.randrange(1, 4), **{name: level})
        level = rows[-1][name] if rows else 1
        rows += hold(length, **{name: level})
        level ^= 1
        rows += hold(1, **{name: level})
    return rows


def press(name, down, up):
    """ほかのボタンは離したまま、1 つを down クロック押して up クロック離す"""
    free = {"plus_n": 1, "ss_n": 1}
    return hold(down, **{**free, name: 0}) + hold(up, **free)


def time_signal_rows():
    """440 Hz を 3 回、880 Hz を 1 回 (時報の形)。間が短過ぎる列と、長過ぎる列も入れる"""
    rows = []
    for gaps in ((9, 9, 9), (9, 5, 9), (9, 12, 9), (9, 9, 9), (10, 8, 10)):
        for gap in gaps:
            rows += hold(8, t440=1) + hold(4 * gap - 8)
        rows += hold(8, t880=1) + hold(60)
    return rows


def keypad_rows():
    """16 個のキーを順に 40 クロックずつ押す。あいだは離し、ときどき、すぐ離す"""
    rows = []
    for key in range(16):
        rows += hold(40, key=key, down=1) + hold(36, key=key) + (hold(6, key=key ^ 5, down=1) + hold(14) if key % 3 == 0 else [])
    return rows


CASES = [
    case("6-1", [SIM + "01-fsm-template.v"], [("btn", 1), CLR], [("red", 1), ("yellow", 1), ("green", 1), ("walk", 1), ("state", 2)],
         """traffic_fsm2 #(.W(4), .GREEN_TIME(7), .YELLOW_TIME(3), .RED_TIME(5), .WALK_TIME(9)) u (.clk(clk), .rst(rst | clr), .btn(btn),
                .red(red), .yellow(yellow), .green(green), .walk(walk), .state(state));""",
         (0, "next = btn_req ? S_WALK : S_RED", "next = S_RED"), rates={"btn": 0.03, **RARE}),
    case("6-2", [SIM + "02-traffic-light-pico.v", SIM + "01-fsm-template.v"], [("btn", 1), CLR],
         [("g", 1), ("y", 1), ("r", 1), ("w", 1), ("state", 2)],
         """traffic_top #(.CLK_HZ(4)) u (.clk(clk), .rst(rst | clr), .btn_n(~btn),
                .led_green(g), .led_yellow(y), .led_red(r), .led_walk(w), .o_state(state));""",
         (0, "(5 * CLK_HZ)", "(4 * CLK_HZ)"), rates={"btn": 0.01, "clr": 0.002}),
    case("6-3", [SIM + "03-debounce.v"], [("btn_n", 1)], [("clean_n", 1), ("press", 1)],
         "debounce #(.N(8)) u (.clk(clk), .rst(rst), .btn_n(btn_n), .clean_n(clean_n), .press(press));",
         (0, "clean_d & ~clean_n", "clean_d ^ clean_n"),
         rows=bouncing("6-3", "btn_n", [20, 30, 25, 6, 30, 12, 9, 40, 7, 30, 5, 30, 20, 30, 10, 30, 11, 30, 12, 30])),
    case("6-4", [SIM + "04-sequence-detector-mealy.v", SIM + "04-sequence-detector-moore.v"], [("din", 1), CLR],
         [("d_me", 1), ("s_me", 2), ("d_mo", 1), ("s_mo", 3)],
         """seq_mealy u (.clk(clk), .rst(rst | clr), .din(din), .detect(d_me), .state(s_me));
            seq_moore v (.clk(clk), .rst(rst | clr), .din(din), .detect(d_mo), .state(s_mo));""",
         (1, "S4:      next = din ? S1 : S2;", "S4:      next = din ? S1 : S0;"), rates={"din": 0.6, **RARE}),
    case("6-5", [SIM + "05-state-encoding.v", SIM + "05-state-encoding-onehot.v"], [("din", 1), CLR],
         [("det", 4), ("s_bin", 5), ("s_hot", 5), ("s_gray", 5), ("s_hand", 5)],
         """seq_enc #(.ENC(0)) u0 (.clk(clk), .rst(rst | clr), .din(din), .detect(det[0]), .state(s_bin));
            seq_enc #(.ENC(1)) u1 (.clk(clk), .rst(rst | clr), .din(din), .detect(det[1]), .state(s_hot));
            seq_enc #(.ENC(2)) u2 (.clk(clk), .rst(rst | clr), .din(din), .detect(det[2]), .state(s_gray));
            seq_onehot         u3 (.clk(clk), .rst(rst | clr), .din(din), .detect(det[3]), .state(s_hand));""",
         (1, "din & (st[0] | st[1] | st[4])", "din & (st[0] | st[1])"), rates={"din": 0.6, **RARE}),
    case("6-6", [SIM + "06-long-short-press.v", SIM + "06-long-short-press-stretch.v"], [("pressed", 1), CLR],
         [("short_p", 1), ("long_p", 1), ("repeat_p", 1), ("state", 2), ("shown", 1)],
         """press_fsm #(.CLK_HZ(1000), .LONG_MS(20), .REPEAT_MS(6)) u (.clk(clk), .rst(rst | clr), .pressed(pressed),
                .short_p(short_p), .long_p(long_p), .repeat_p(repeat_p), .state(state));
            pulse_stretch #(.N(5)) v (.clk(clk), .rst(rst | clr), .pulse(short_p | long_p), .out(shown));""",
         (0, "repeat_p = repeat_done && pressed", "repeat_p = repeat_done"), rates={"pressed": 0.5, **RARE},
         rows=[r for n in (5, 19, 20, 21, 40, 26, 27, 50, 1, 60) for r in hold(n, pressed=1) + hold(12)]),
    case("6-7", [SIM + "07-timer-99s.v", SIM + "07-timer-99s-key-repeat.v", SEG7, SIM + "03-debounce.v"],
         [("plus_n", 1), ("ss_n", 1)], [("tens", 7), ("ones", 7), ("buzzer", 1), ("sec", 1), ("state", 2), ("count", 8)],
         """timer99 #(.CLK_HZ(1000), .TONE_HZ(50), .RING_S(1), .DEB_MS(2), .LONG_MS(30), .REP_MS(6)) u (.clk(clk), .rst(rst),
                .btn_plus_n(plus_n), .btn_ss_n(ss_n), .seg_tens(tens), .seg_ones(ones), .buzzer(buzzer), .sec(sec),
                .o_state(state), .o_count(count));""",
         (0, "else if (down && is_one)  state <= RING;", "else if (down && is_one)  state <= SET;"), depth=8192, rates={"plus_n": 1, "ss_n": 1},
         # 2 回押して 2 秒に合わせ、始めて、止めて、また始める。2 秒たつと 1 秒だけ鳴る。最後に長押しで進める
         rows=press("plus_n", 10, 10) * 2 + press("ss_n", 10, 300) + press("ss_n", 10, 100) + press("ss_n", 10, 3400)
         + press("plus_n", 150, 20) + press("ss_n", 10, 1200)),
    case("6-8", [SIM + "08-datapath-multiplier-ctl.v", SIM + "08-datapath-multiplier-dp.v", SIM + "08-datapath-multiplier.v",
                 SIM + "08-datapath-multiplier-flat.v"], [("start", 1), ("a", 4), ("b", 4)],
         [("p", 8), ("done", 1), ("pf", 8), ("donef", 1)],
         """mul_top  #(.W(4)) u (.clk(clk), .rst(rst), .start(start), .a(a), .b(b), .p(p), .done(done));
            mul_flat #(.W(4)) v (.clk(clk), .rst(rst), .start(start), .a(a), .b(b), .p(pf), .done(donef));""",
         (0, "S_ADD:              next = S_TEST;", "S_ADD:              next = S_DONE;"),
         rates={"start": 0.3}, depth=4096),
    case("6-9", [SIM + "09-vending.v"], [("c10", 1), ("c50", 1), ("c100", 1), ("cancel", 1), CLR],
         [("accept", 1), ("vend", 1), ("out50", 1), ("out10", 1), ("amount", 5), ("state", 2)],
         """vending u (.clk(clk), .rst(rst | clr), .c10(c10), .c50(c50), .c100(c100), .cancel(cancel), .accept(accept), .vend(vend),
                .out50(out50), .out10(out10), .amount(amount), .state(state));""",
         (0, "amt >= 5'd5)      amt_next", "amt > 5'd5)      amt_next"),
         rates={"c10": 0.2, "c50": 0.15, "c100": 0.08, "cancel": 0.03, "clr": 0.002}),
    case("6-10", [SIM + "10-valid-ready.v"], [("iv", 1), ("ready", 1), ("d", 8), CLR],
         [("ir", 3), ("ov", 3), ("q0", 8), ("q1", 8), ("q2", 8)],
         """pipe_half u0 (.clk(clk), .rst(rst | clr), .in_valid(iv), .in_ready(ir[0]), .in_data(d), .out_valid(ov[0]), .out_ready(ready), .out_data(q0));
            pipe_full u1 (.clk(clk), .rst(rst | clr), .in_valid(iv), .in_ready(ir[1]), .in_data(d), .out_valid(ov[1]), .out_ready(ready), .out_data(q1));
            pipe_skid u2 (.clk(clk), .rst(rst | clr), .in_valid(iv), .in_ready(ir[2]), .in_data(d), .out_valid(ov[2]), .out_ready(ready), .out_data(q2));""",
         (0, "md <= sd;", "md <= in_data;"), rates={"iv": 0.6, "ready": 0.5, **RARE}),
    case("6-11", [SIM + "11-undefined-state.v"], [("go", 1), CLR], [("a", 3), ("b", 3), ("c", 3)],
         """cycle5      u0 (.clk(clk), .rst(rst | clr), .go(go), .red(a[0]), .yellow(a[1]), .green(a[2]));
            cycle5_stay u1 (.clk(clk), .rst(rst | clr), .go(go), .red(b[0]), .yellow(b[1]), .green(b[2]));
            cycle5_keep u2 (.clk(clk), .rst(rst | clr), .go(go), .red(c[0]), .yellow(c[1]), .green(c[2]));""",
         (0, "// 5・6・7 から戻る\n        endcase\n    end\n    assign red    = (st == S0) || (st == S4);",
             "\n        endcase\n    end\n    assign red    = (st == S0);"), rates={"go": 0.3, **RARE}),
    case("6-12", [SIM + "12-microprogram.v"], [("din", 1), ("start", 1), ("zero", 1), CLR],
         [("detect", 1), ("state", 3), ("ld", 1), ("add", 1), ("done", 1)],
         """seq_rom  u (.clk(clk), .rst(rst | clr), .din(din), .detect(detect), .state(state));
            mul_uctl v (.clk(clk), .rst(rst | clr), .start(start), .zero(zero), .ld(ld), .add(add), .done(done));""",
         (0, "rom[ 7] = 4'h9;", "rom[ 7] = 4'h8;"), rates={"din": 0.6, "start": 0.3, "zero": 0.3, **RARE}),
    case("6-13", [SIM + "13-time-signal.v"], [("t440", 1), ("t880", 1)], [("hit", 1), ("state", 2), ("timer", 4)],
         "time_signal #(.DIV(4)) u (.clk(clk), .rst(rst), .t440(t440), .t880(t880), .out(hit), .state(state), .timer(timer));",
         (0, "(tm <= 4'd10)", "(tm <= 4'd15)"), rows=time_signal_rows(), rates={"t440": 0.1, "t880": 0.05}),
    case("6-14", [SIM + "14-keypad-scan.v"], [("key", 4), ("down", 1)], [("row_n", 4), ("code", 4), ("pressed", 1), ("valid", 1)],
         """wire [3:0] col_n = (down && !row_n[key[3:2]]) ? ~(4'd1 << key[1:0]) : 4'b1111;
            keypad_scan u (.clk(clk), .rst(rst), .col_n(col_n), .row_n(row_n), .code(code), .pressed(pressed), .valid(valid));""",
         (0, "!col_n[2] ? 2'd2 : 2'd3", "2'd2"), rows=keypad_rows(), rates={"down": 0.0}, depth=2048),
    case("6-15", [SIM + "15-lcd-init.v"], [CLR], [("rs", 1), ("e", 1), ("d", 4), ("done", 1)],
         "lcd_init #(.POWER_MS(50)) u (.clk(clk), .rst(rst | clr), .rs(rs), .e(e), .d(d), .done(done));",
         (0, "rom[ 4] = {1'b0, 4'h2, 6'd1};", "rom[ 4] = {1'b0, 4'h3, 6'd1};"), rates={"clr": 0.0},
         rows=hold(400) + hold(1, clr=1)),
]
