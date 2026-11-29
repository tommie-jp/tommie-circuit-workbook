// divided_clock.v — 2-17 分周した信号をクロックに使わない理由
// 同じ働き (2 クロックに 1 回、cnt の値を cap に取る) を 2 通りに書く
/* verilator lint_off DECLFILENAME */
`timescale 1us/1ns

// 悪い書き方: clk を 2 分周した clk_div を、cap のクロックにする
module div_bad (
    input            clk,
    input            rst,
    output reg [3:0] cnt,
    output reg       clk_div,
    output reg [3:0] cap
);
    always @(posedge clk)
        if (rst) begin
            cnt     <= 4'd0;
            clk_div <= 1'b0;
        end else begin
            cnt     <= cnt + 4'd1;
            clk_div <= ~clk_div;
        end

    always @(posedge clk_div)        // 2 本目のクロック
        cap <= cnt;
endmodule

// よい書き方: クロックは clk の 1 本だけ。tick (2 クロックに 1 回) をイネーブルにする (2-5)
module div_good (
    input            clk,
    input            rst,
    output reg [3:0] cnt,
    output reg       tick,
    output reg [3:0] cap
);
    always @(posedge clk)
        if (rst) begin
            cnt  <= 4'd0;
            tick <= 1'b0;
            cap  <= 4'd0;
        end else begin
            cnt  <= cnt + 4'd1;
            tick <= ~tick;
            if (tick) cap <= cnt;      // 同じクロック。tick が 1 のときだけ取る
        end
endmodule

// 悪い書き方に、実物の遅れを入れたモデル (シミュレーションだけ。合成しない)
// D_Q: cnt のフリップフロップの出力の遅れ、D_DIV: clk_div が cap に届くまでの遅れ (単位は us)
module div_bad_delay #(
    parameter real D_Q   = 0.002,
    parameter real D_DIV = 0.001
) (
    input            clk,
    input            rst,
    output reg [3:0] cnt,
    output reg       clk_div,
    output reg [3:0] cap
);
    always @(posedge clk)
        if (rst) begin
            cnt     <= #(D_Q)   4'd0;
            clk_div <= #(D_DIV) 1'b0;
        end else begin
            cnt     <= #(D_Q)   cnt + 4'd1;
            clk_div <= #(D_DIV) ~clk_div;
        end

    always @(posedge clk_div)
        cap <= cnt;
endmodule
