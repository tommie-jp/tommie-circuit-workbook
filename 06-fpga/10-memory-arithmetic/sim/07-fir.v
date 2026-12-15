// fir5.v  5 タップの FIR フィルタ。係数は 1 4 6 4 1 (合計 16)。8 ビット符号なしの入力を、ce が 1 のクロックごとに 1 標本
//   y = (x0 + 4 x1 + 6 x2 + 4 x3 + x4 + 8) / 16   (x0 が今の標本、x4 が 4 標本前。+8 は四捨五入)
module fir5 (
    input  wire       clk,
    input  wire       rst,
    input  wire       ce,       // 1 の立ち上がりで 1 標本を進める (毎クロックなら 1 に固定)
    input  wire [7:0] x,        // 入力の標本。ce が 1 の立ち上がりで取り込む
    output reg  [7:0] y         // 出力。取り込んだ標本を含む和を、次の ce の立ち上がりで出す
);
    reg  [7:0]  d0, d1, d2, d3, d4;          // 遅延の列 (d0 が今の標本)

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin {d0, d1, d2, d3, d4} = 40'd0; y = 8'd0; end

    // 係数の掛け算は、ずらしと足し算で書く: 4x = x << 2、6x = (x << 2) + (x << 1)
    wire [11:0] e0 = {4'd0, d0};
    wire [11:0] e1 = {2'd0, d1, 2'd0};
    wire [11:0] e2 = {2'd0, d2, 2'd0} + {3'd0, d2, 1'd0};
    wire [11:0] e3 = {2'd0, d3, 2'd0};
    wire [11:0] e4 = {4'd0, d4};
    /* verilator lint_off UNUSEDSIGNAL */
    wire [11:0] sum = e0 + e1 + e2 + e3 + e4 + 12'd8;   // 最大 255 × 16 + 8 = 4088。下の 4 ビットは 16 で割って捨てる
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
