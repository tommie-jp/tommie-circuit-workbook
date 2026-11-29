// pipeline.v — 2-19 パイプライン: 長い組み合わせをレジスタで切る
// 4 つの 8 ビットの数の和 y = a + b + c + d (10 ビット) を 2 通りに作る
/* verilator lint_off DECLFILENAME */

// パイプラインなし: 入力のレジスタから出力のレジスタまで、加算器 2 段がつながる
module sum4_comb (
    input            clk,
    input            in_valid,
    input      [7:0] a, b, c, d,
    output reg       out_valid,
    output reg [9:0] y
);
    reg [7:0] ra, rb, rc, rd;
    reg       v1;

    always @(posedge clk) begin
        ra <= a; rb <= b; rc <= c; rd <= d;          // 段 1: 入力を受ける
        v1 <= in_valid;
        y  <= ({2'b00, ra} + {2'b00, rb})
            + ({2'b00, rc} + {2'b00, rd});           // 段 2: 加算器 2 段
        out_valid <= v1;
    end
endmodule

// パイプライン: 加算器の 1 段目の後ろにレジスタを置き、経路を 2 つに切る
module sum4_pipe (
    input            clk,
    input            in_valid,
    input      [7:0] a, b, c, d,
    output reg       out_valid,
    output reg [9:0] y
);
    reg [7:0] ra, rb, rc, rd;
    reg [8:0] s0, s1;
    reg       v1, v2;

    always @(posedge clk) begin
        ra <= a; rb <= b; rc <= c; rd <= d;          // 段 1: 入力を受ける
        v1 <= in_valid;
        s0 <= {1'b0, ra} + {1'b0, rb};               // 段 2: 加算器 1 段
        s1 <= {1'b0, rc} + {1'b0, rd};
        v2 <= v1;
        y  <= {1'b0, s0} + {1'b0, s1};               // 段 3: 加算器 1 段
        out_valid <= v2;
    end
endmodule
