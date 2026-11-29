// 3-12 同じ時刻の中の順番とレース
`timescale 1ns/1ps

// shift_blk: 2 段のシフトレジスタを = (ブロッキング) で書いた。always の順は q1 が先
module shift_blk (
    input  wire clk,
    input  wire d,
    output reg  q1,
    output reg  q2
);
    always @(posedge clk) q1 = d;
    always @(posedge clk) q2 = q1;
endmodule

// shift_blk_rev: 同じ 2 行を、順だけ入れ替えた
module shift_blk_rev (
    input  wire clk,
    input  wire d,
    output reg  q1,
    output reg  q2
);
    always @(posedge clk) q2 = q1;
    always @(posedge clk) q1 = d;
endmodule

// shift_nb: <= (ノンブロッキング) で書いた。順に関わらず 2 段になる
module shift_nb (
    input  wire clk,
    input  wire d,
    output reg  q1,
    output reg  q2
);
    always @(posedge clk) q1 <= d;
    always @(posedge clk) q2 <= q1;
endmodule
