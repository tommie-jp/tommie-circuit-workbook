// 3-11 X と Z を見る回路
`timescale 1ns/1ps

// counter_norst: リセットを付け忘れたカウンタ。始めの値が決まらない
module counter_norst (
    input  wire       clk,
    output reg  [3:0] q
);
    always @(posedge clk) q <= q + 4'd1;
endmodule

// bus2: 2 つの送り手が 1 本のバスを分け合う (3 ステート)
module bus2 (
    input  wire       oe_a,
    input  wire       oe_b,
    input  wire [3:0] da,
    input  wire [3:0] db,
    output wire [3:0] bus
);
    assign bus = oe_a ? da : 4'bzzzz;
    assign bus = oe_b ? db : 4'bzzzz;
endmodule

// mux_if / mux_q: 同じ 2 択を if と ? : で書く。sel が X のときに違いが出る
module mux_if (
    input  wire       sel,
    input  wire [3:0] a,
    input  wire [3:0] b,
    output reg  [3:0] y
);
    always @* begin
        if (sel) y = a;
        else     y = b;
    end
endmodule

module mux_q (
    input  wire       sel,
    input  wire [3:0] a,
    input  wire [3:0] b,
    output wire [3:0] y
);
    assign y = sel ? a : b;
endmodule
