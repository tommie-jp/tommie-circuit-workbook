"""第 10 章: メモリと計算"""
from hw_table import case

SIM = "06-fpga/10-memory-arithmetic/sim/"
CLR = ("clr", 1)
RARE = {"clr": 0.005}
SINE = {"sine256.hex": SIM + "09-delta-sigma-sine.hex"}
FIR = "fir5 u (.clk(clk), .rst(rst | clr), .ce(ce), .x(x), .y(y));"

CASES = [
    case("10-1", [SIM + "01-rom-readmemh.v"], [("addr", 4)], [("data", 8)],
         'rom16x8 #(.INIT("prog.hex")) u (.addr(addr), .data(data));',
         (0, "data = mem[addr]", "data = mem[addr ^ 4'd1]"), data={"prog.hex": SIM + "01-rom-readmemh.hex"}),
    case("10-5", [SIM + "05-fixed-point.v"], [("a", 8), ("b", 8)], [("p", 8), ("sat", 1), ("pf", 8), ("satf", 1)],
         """qmul #(.ROUND(1)) u (.a(a), .b(b), .p(p), .sat(sat));
            qmul #(.ROUND(0)) v (.a(a), .b(b), .p(pf), .sat(satf));""",
         (0, "(r > MAXV) ? MAXV[W-1:0] :", "(r > MAXV) ? r[W-1:0] :"), depth=4096),
    case("10-6", [SIM + "06-divider-op.v", SIM + "06-divider-seq.v"], [("start", 1), ("a", 8), ("b", 8)],
         [("q0", 8), ("r0", 8), ("q", 8), ("r", 8), ("busy", 1), ("done", 1), ("dz", 1)],
         """div8_op  u (.a(a), .b(b == 0 ? 8'd1 : b), .q(q0), .r(r0));   // 0 で割った結果は言語の決まりが無い
            div8_seq v (.clk(clk), .rst(rst), .start(start), .a(a), .b(b), .q(q), .r(r), .busy(busy), .done(done), .dz(dz));""",
         (1, "r <= ge ? d[7:0] : t[7:0];", "r <= d[7:0];"), rates={"start": 0.3}, depth=2048,
         rows=[{"start": 1, "a": 200, "b": 0}, {}, {"start": 1, "a": 255, "b": 1}] + [{}] * 10 + [{"start": 1, "a": 7, "b": 9}]),
    case("10-7", [SIM + "07-fir.v"], [("ce", 1), ("x", 8), CLR], [("y", 8)], FIR,
         (0, "{2'd0, d3, 2'd0}", "{3'd0, d3, 1'd0}"), rates=RARE),
    case("10-7-mul", [SIM + "07-fir-mul.v"], [("ce", 1), ("x", 8), CLR], [("y", 8)], FIR,
         (0, "12'd6 * d2", "12'd4 * d2"), rates=RARE),
    case("10-8", [SIM + "08-dds.v"], [CLR], [("dac", 8), ("sync", 1)],
         "dds16 #(.FTW(24'd83886)) u (.clk(clk), .rst_n(~(rst | clr)), .dac(dac), .sync(sync));",
         (0, "4'd4:  sine16 = 8'd255;", "4'd4:  sine16 = 8'd254;"), rates={"clr": 0.001}),
    # 正弦の 1 周を 100 回か 200 回の刻みにして、記録に何周か入れる
    case("10-9", [SIM + "09-delta-sigma.v"], [CLR], [("out_rc", 1), ("out_la", 1), ("sync", 1)],
         "dsdac #(.FTW(24'd83886)) u (.clk(clk), .rst_n(~(rst | clr)), .out_rc(out_rc), .out_la(out_la), .sync(sync));",
         (0, "acc    <= sum[7:0];", "acc    <= {sum[7:1], 1'b0};"), rates={"clr": 0.0002}, depth=8192, data=SINE),
    case("10-10", [SIM + "10-pwm-dac.v"], [CLR], [("out_rc", 1), ("out_la", 1), ("sync", 1)],
         "pwmdac #(.BITS(4), .FTW(24'd41943)) u (.clk(clk), .rst_n(~(rst | clr)), .out_rc(out_rc), .out_la(out_la), .sync(sync));",
         (0, "out_la <= (cnt < duty);", "out_la <= (cnt <= duty);"), rates={"clr": 0.0002}, depth=8192, data=SINE),
    case("10-11", [SIM + "11-cordic.v"], [("start", 1), ("angle", 16)],
         [("cos", 16), ("sin", 16), ("busy", 1), ("done", 1), ("dir", 1), ("i", 4)],
         """cordic u (.clk(clk), .rst(rst), .start(start), .angle(angle), .cos_o(cos), .sin_o(sin),
                .busy(busy), .done(done), .dir(dir), .i(i));""",
         (0, "4'd3: atan_t = 17'sd2037;", "4'd3: atan_t = 17'sd2048;"), rates={"start": 0.2}, depth=2048),
    # 盤の 128 ビットは、1 クロックに 8 ビットずつ送り込む。同じマスに 2 つの石は置かない
    case("10-14", [SIM + "14-bitboard.v"], [("d", 8)], [("adj", 64), ("legal", 64), ("n_own", 7), ("n_opp", 7), ("n_legal", 7)],
         """reg [127:0] x; initial x = 0; always @(posedge clk) x <= {x[119:0], d};
            wire [63:0] own = x[63:0] & x[127:64], opp = x[63:0] & ~x[127:64];
            bitboard u (.own(own), .opp(opp), .empty(), .adj(adj), .legal(legal), .n_own(n_own), .n_opp(n_opp), .n_legal(n_legal));""",
         (0, "3'd5: shift = (b << 7) & NOT_H;", "3'd5: shift = (b << 7);")),
]
