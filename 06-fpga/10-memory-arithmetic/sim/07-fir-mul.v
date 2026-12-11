// fir5 (07-fir-mul.v)  07-fir.v と同じ回路を、定数の * で書いた形。5 タップの FIR フィルタ。係数は 1 4 6 4 1 (合計 16)。8 ビット符号なしの入力を、ce が 1 のクロックごとに 1 標本
//   y = (x0 + 4 x1 + 6 x2 + 4 x3 + x4 + 8) / 16   (x0 が今の標本、x4 が 4 標本前。+8 は四捨五入)
module fir5 (
    input  wire       clk,
    input  wire       rst,
    input  wire       ce,       // 1 の立ち上がりで 1 標本を進める (毎クロックなら 1 に固定)
    input  wire [7:0] x,        // 入力の標本。ce が 1 の立ち上がりで取り込む
    output reg  [7:0] y         // 出力。取り込んだ標本を含む和を、次の ce の立ち上がりで出す
);
    reg  [7:0]  d0, d1, d2, d3, d4;          // 遅延の列 (d0 が今の標本)

    // 比べのため、係数の掛け算を定数の * で書いた形 (合成で乗算器が使われるかを見る)
    /* verilator lint_off UNUSEDSIGNAL */
    wire [11:0] sum = {4'd0, d0} + 12'd4 * d1 + 12'd6 * d2 + 12'd4 * d3 + {4'd0, d4} + 12'd8;
    /* verilator lint_on UNUSEDSIGNAL */

    always @(posedge clk) begin
        if (rst) begin
            {d0, d1, d2, d3, d4} <= 40'd0;
            y <= 8'd0;
        end else if (ce) begin
            {d0, d1, d2, d3, d4} <= {x, d0, d1, d2, d3};   // 1 つずつ奥へ送る
            y <= sum[11:4];                                // 16 で割る (+8 を足してあるので四捨五入)
        end
    end
endmodule
