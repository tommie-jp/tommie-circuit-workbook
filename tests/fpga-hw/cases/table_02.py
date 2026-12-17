"""第 2 章: クロックで動く回路。clr は、動いている途中のリセット"""
from hw_table import case

SIM = "06-fpga/02-sequential/sim/"
CLR = ("clr", 1)
RARE = {"clr": 0.02}
SHIFT_FB = "{r[2:0], din}"

CASES = [
    case("2-1", [SIM + "01-d-flip-flop.v"], [("d", 1)], [("q", 1)], "dff u (.clk(clk), .d(d), .q(q));", (0, "q <= d", "q <= ~d"),
         rates={"d": 0.5}),
    case("2-2", [SIM + "02-nonblocking.v"], [("d", 1)], [("nb", 2), ("bl", 2), ("rev", 2)],
         """shift_nb u0 (.clk(clk), .d(d), .q1(nb[0]), .q2(nb[1]));
            shift_bl u1 (.clk(clk), .d(d), .q1(bl[0]), .q2(bl[1]));
            shift_bl_rev u2 (.clk(clk), .d(d), .q1(rev[0]), .q2(rev[1]));""", (0, "q2 <= q1", "q2 <= d"), rates={"d": 0.5}),
    case("2-3", [SIM + "03-reset.v"], [("d", 1), CLR], [("q_sync", 1), ("q_async", 1)],
         # 治具の入力はブロック RAM の出力で、番地が変わる時に細いパルスが出る。非同期の入力へは FF で受けてから渡す
         """reg clr_q; always @(posedge clk) clr_q <= clr;
            ff_sync_rst  u0 (.clk(clk), .rst(clr_q), .d(d), .q(q_sync));
            ff_async_rst u1 (.clk(clk), .rst(clr_q), .d(d), .q(q_async));""",
         (0, "always @(posedge clk or posedge rst)", "always @(posedge clk)"), rates={"clr": 0.2}),
    case("2-4", [SIM + "04-binary-counter.v"], [CLR], [("count", 8)],
         "counter u (.clk(clk), .rst(rst | clr), .count(count));", (0, "r + 1'b1", "r + 2'd2"), rates={"clr": 0.002}),
    case("2-5", [SIM + "05-clock-enable.v"], [CLR], [("tick", 1), ("q", 4)],
         "clk_enable u (.clk(clk), .rst(rst | clr), .tick(tick), .q(q));", (0, "if (tick) r", "if (1'b1) r"), rates=RARE),
    case("2-6", [SIM + "06-shift-register.v"], [("din", 1), CLR], [("q", 4)],
         "shift4 u (.clk(clk), .rst(rst | clr), .din(din), .q(q));", (0, SHIFT_FB, "{din, r[3:1]}"), rates=RARE),
    case("2-8", [SIM + "08-updown-load.v"], [("load", 1), ("d", 4), ("up", 1), ("down", 1), CLR], [("count", 4)],
         "updown u (.clk(clk), .rst(rst | clr), .load(load), .d(d), .up(up), .down(down), .count(count));",
         (0, "else if (up)   r <= r + 1'b1;\n        else if (down) r <= r - 1'b1;",
          "else if (down) r <= r - 1'b1;\n        else if (up)   r <= r + 1'b1;"), rates={"clr": 0.02, "load": 0.1}),
    case("2-9", [SIM + "09-decimal-counter.v"], [("en", 1), CLR],
         [("ones", 4), ("tens", 4), ("carry", 1), ("seg_ones", 7), ("seg_tens", 7)],
         """bcd2 u (.clk(clk), .rst(rst | clr), .en(en), .ones(ones), .tens(tens), .carry(carry));
            stopwatch #(.CLK_HZ(3)) s (.clk(clk), .rst(rst | clr), .seg_ones(seg_ones), .seg_tens(seg_tens));""",
         (0, "carry = en && (q == 4'd9)", "carry = (q == 4'd9)"), rates={"en": 0.6, "clr": 0.001}),
    case("2-10", [SIM + "10-edge-detect.v"], [("line", 1), CLR], [("rise", 1), ("fall", 1)],
         "edge_detect u (.clk(clk), .rst(rst | clr), .in(line), .rise(rise), .fall(fall));", (0, "in & ~in_d", "in"), rates=RARE),
    case("2-11", [SIM + "11-pwm.v"], [("duty", 4), CLR], [("pwm_out", 1)],
         "pwm u (.clk(clk), .rst(rst | clr), .duty(duty), .out(pwm_out));", (0, "< duty", "<= duty"), rates=RARE),
    case("2-12", [SIM + "12-ring-johnson.v"], [("load", 1), ("d", 4), CLR], [("ring", 4), ("fix", 4), ("john", 4), ("s", 8)],
         """ring4     u0 (.clk(clk), .rst(rst | clr), .load(load), .d(d), .q(ring));
            ring4_fix u1 (.clk(clk), .rst(rst | clr), .load(load), .d(d), .q(fix));
            johnson4  u2 (.clk(clk), .rst(rst | clr), .load(load), .d(d), .q(john), .s(s));""",
         (0, "(r[2:0] == 3'b000)", "(r == 4'b0000)"), rates={"load": 0.1, "clr": 0.02}),
    case("2-13", [SIM + "13-lfsr.v"], [CLR], [("q", 8), ("bit_out", 1)],
         "lfsr u (.clk(clk), .rst(rst | clr), .q(q), .bit_out(bit_out));", (0, "8'b1011_1000", "8'b1011_0000"), rates={"clr": 0.001}),
    case("2-14", [SIM + "14-gray-counter.v"], [CLR], [("bin", 4), ("gray", 4), ("back", 4)],
         """gray_counter u (.clk(clk), .rst(rst | clr), .bin(bin), .gray(gray));
            gray2bin     v (.g(gray), .b(back));""", (0, "b[i + 1] ^ g[i]", "g[i + 1] ^ g[i]"), rates=RARE),
    case("2-15", [SIM + "15-dynamic-7seg.v"], [CLR], [("seg", 8), ("dig", 4), ("value", 16), ("bseg", 8), ("bdig", 4)],
         """dyn7seg #(.CLK_HZ(4))            u (.clk(clk), .rst(rst | clr), .seg(seg), .dig(dig), .value(value));
            dyn7seg #(.CLK_HZ(4), .BLANK(1)) v (.clk(clk), .rst(rst | clr), .seg(bseg), .dig(bdig), .value());""",
         (0, "2'd1:    shown = d2;", "2'd1:    shown = d1;"), rates={"clr": 0.0005}),
    case("2-17", [SIM + "17-divided-clock.v"], [CLR], [("cnt", 4), ("tick", 1), ("cap", 4)],
         "div_good u (.clk(clk), .rst(rst | clr), .cnt(cnt), .tick(tick), .cap(cap));",
         (0, "if (tick) cap <= cnt;", "cap <= cnt;"), rates=RARE),
    # 書き込んだ直後の 16 クロックを控えておき、あとから番地 at を読む。initial の値が FPGA にも入ったことを見る
    case("2-18", [SIM + "18-initial-reset.v"], [("at", 4), CLR], [("shot_init", 4), ("shot_por", 1), ("q_rst", 4)],
         """wire [3:0] q_init; wire por_rst;
            ctr_init u0 (.clk(clk), .q(q_init));
            por      u1 (.clk(clk), .rst(por_rst));
            ctr_rst  u2 (.clk(clk), .rst(rst | clr), .q(q_rst));
            reg [4:0] n; reg [79:0] shot;
            initial n = 5'd0;
            always @(posedge clk) if (!n[4]) begin n <= n + 5'd1; shot <= {por_rst, q_init, shot[79:5]}; end
            assign {shot_por, shot_init} = shot[5*at +: 5];""",
         (0, "initial r = 4'd5;", "initial r = 4'd6;"), rates=RARE, rows=[{}] * 16),
    case("2-19", [SIM + "19-pipeline.v"], [("in_valid", 1), ("a", 8), ("b", 8), ("c", 8), ("d", 8)],
         [("y1", 10), ("v1", 1), ("y2", 10), ("v2", 1)],
         """sum4_comb u (.clk(clk), .in_valid(in_valid), .a(a), .b(b), .c(c), .d(d), .out_valid(v1), .y(y1));
            sum4_pipe v (.clk(clk), .in_valid(in_valid), .a(a), .b(b), .c(c), .d(d), .out_valid(v2), .y(y2));""",
         (0, "out_valid <= v2;", "out_valid <= v1;")),
]
