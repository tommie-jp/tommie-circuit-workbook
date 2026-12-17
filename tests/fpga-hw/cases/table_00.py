"""第 0 章と第 3 章: 道具とシミュレーションの章のうち、回路そのものがある題"""
from hw_table import case

TOOLS, SIM = "06-fpga/00-tools/sim/", "06-fpga/03-simulation/sim/"
CLR = ("clr", 1)

CASES = [
    case("0-10", [TOOLS + "10-open-synthesis.v"], [("sw_n", 3)], [("led_n", 2)], "fa_top u (.sw_n(sw_n), .led_n(led_n));",
         (0, "cout = c1 | c2;", "cout = c1;")),
    case("0-11", [TOOLS + "11-ci-regression.v"], [("a", 4), ("b", 4), ("cin", 1)], [("sum", 4), ("cout", 1)],
         "adder4 u (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));", (0, "(a[i] & b[i]) |", "(a[i] & b[i]) &")),
    # 32 ビットは全部の組を試せないので、でたらめな値に、桁上げが端まで伝わる組を足す
    case("3-9", [SIM + "09-random.v"], [("a", 32), ("b", 32), ("cin", 1)], [("sum", 32), ("cout", 1)],
         "adder32 u (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));", (0, "{1'b0, a} + {1'b0, b}", "{1'b0, a} + {17'd0, b[15:0]}"),
         rows=[{"a": (1 << n) - 1, "b": 0, "cin": 1} for n in range(33)] + [{"a": 1 << n, "b": 1 << n} for n in range(32)], depth=2048),
    case("3-10", [SIM + "10-coverage.v"], [("op", 2), ("a", 4), ("b", 4)], [("y", 4), ("zero", 1)],
         "alu4 u (.op(op), .a(a), .b(b), .y(y), .zero(zero));", (0, "y = a - b;", "y = b - a;"), depth=2048),
    case("3-13", [SIM + "13-ref-model.v"], [("start", 1), ("a", 8), ("b", 8), CLR], [("busy", 1), ("done", 1), ("y", 8)],
         "gcd8 u (.clk(clk), .rst_n(~(rst | clr)), .start(start), .a_in(a), .b_in(b), .busy(busy), .done(done), .y(y));",
         (0, "a >= b", "a > b"), rates={"start": 0.1, "clr": 0.001}, depth=4096),
    case("3-15", [SIM + "15-formal.v"], [("en", 1), CLR], [("q", 4)], "dec_counter u (.clk(clk), .rst_n(~(rst | clr)), .en(en), .q(q));",
         (0, "q == 4'd9", "q == 4'd10"), rates={"en": 0.6, "clr": 0.01}),
]
