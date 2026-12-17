// 9-5 のグリッチ。題の top_glitch を、遅れる経路の LUT の数 M = 4・8・16 で 3 つ置く (16 が本文の値で、ピンにも出す)。
//   数 1: y の立ち上がりで反転する FF。グリッチ 1 発で 1 回動く (本文の「害になる」使い方を、わざとする)。27 MHz で受けて数える
//   数 2: y_reg が 1 だったクロックの数。FF で受け直せば 0 のはず
//   幅: MS5351 の CLK1 (ボードと別の水晶) で y を取り続け、1 だった割合を数える。位相が少しずつずれるので、
//       割合 = パルスの幅 × 1 秒のパルスの数 になる。a が 1 のとき (a の立ち上がりの後) と 0 のときを分けて数える
// CLK1 の側は 1 秒のうち 0.9 秒だけ数え、止めている間に 27 MHz の側へ写す (止まった数を読むので、受け渡しで化けない)
module glitch_probe #(parameter M = 16) (
    input  clk,
    input  clk1,
    input  run1,                  // CLK1 の側で受け直した「数える」
    output wire a_out, y_raw, y_reg,
    output reg [31:0] edges,      // 数 1 (27 MHz の側)
    output reg [31:0] regs,       // 数 2
    output reg [31:0] ones1,      // CLK1 で取った y が 1、a が 1 だった数
    output reg [31:0] ones0       // 同じく a が 0
);
    top_glitch #(.M(M)) u (.clk(clk), .a_out(a_out), .y_raw(y_raw), .y_reg(y_reg));

    reg t = 1'b0;
    always @(posedge y_raw) t <= ~t;
    reg [2:0] st = 0;
    initial begin edges = 0; regs = 0; ones1 = 0; ones0 = 0; end
    always @(posedge clk) begin
        st <= {st[1:0], t};
        if (st[2] != st[1]) edges <= edges + 32'd1;
        if (y_reg)          regs  <= regs + 32'd1;
    end

    reg ys = 1'b0, as = 1'b0;
    always @(posedge clk1) begin
        ys <= y_raw;
        as <= a_out;
        if (run1 && ys &&  as) ones1 <= ones1 + 32'd1;
        if (run1 && ys && !as) ones0 <= ones0 + 32'd1;
    end
endmodule

module hw_top (
    input  clk,        // 4 番ピン
    input  clk1,       // 11 番ピン。MS5351 の CLK1
    output txd,        // 69 番ピン
    output a_out,      // 73 番ピン (本文の M = 16)
    output y_raw,      // 74 番ピン
    output y_reg       // 77 番ピン
);
    localparam SECOND = 27_000_000, RUN = 24_300_000, COPY = 26_000_000;
    reg [24:0] timer = 0;
    reg run = 1'b0;
    always @(posedge clk) begin
        timer <= (timer == SECOND - 1) ? 25'd0 : timer + 25'd1;
        run   <= (timer < RUN);
    end
    reg [1:0] rs = 0;
    always @(posedge clk1) rs <= {rs[0], run};
    reg [31:0] samples = 0;
    always @(posedge clk1) if (rs[1]) samples <= samples + 32'd1;

    wire [31:0] e4, e8, e16, r4, r8, r16, p4, p8, p16, n4, n8, n16;
    wire unused_a4, unused_y4, unused_r4, unused_a8, unused_y8, unused_r8;
    glitch_probe #(.M(4))  g4  (.clk(clk), .clk1(clk1), .run1(rs[1]), .a_out(unused_a4), .y_raw(unused_y4), .y_reg(unused_r4),
                                .edges(e4), .regs(r4), .ones1(p4), .ones0(n4));
    glitch_probe #(.M(8))  g8  (.clk(clk), .clk1(clk1), .run1(rs[1]), .a_out(unused_a8), .y_raw(unused_y8), .y_reg(unused_r8),
                                .edges(e8), .regs(r8), .ones1(p8), .ones0(n8));
    glitch_probe #(.M(16)) g16 (.clk(clk), .clk1(clk1), .run1(rs[1]), .a_out(a_out), .y_raw(y_raw), .y_reg(y_reg),
                                .edges(e16), .regs(r16), .ones1(p16), .ones0(n16));

    // 止まっている間に写す。CLK1 の側の数は run が落ちてから 2 クロックで止まる
    reg [32*7-1:0] snap = 0;
    always @(posedge clk) if (timer == COPY) snap <= {samples, p16, n16, p8, n8, p4, n4};

    hw_report #(.ID_LEN(3), .ID("9-5"), .N(14), .NAMES({
        " samples", "     p16", "     n16", "     p08", "     n08", "     p04", "     n04",
        "     r16", "     r08", "     r04", "     e16", "     e08", "     e04", "   build"})) u_rep (
        .clk(clk), .values({snap, r16, r8, r4, e16, e8, e4, `HW_BUILD}), .txd(txd), .busy());
endmodule
