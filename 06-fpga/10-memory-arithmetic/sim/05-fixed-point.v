// qmul.v  符号付きの固定小数点の掛け算。W ビットのうち下の F ビットが小数 (Q(W-F).F)
//   ROUND = 1: 四捨五入 (半分は大きい側へ)。ROUND = 0: 切り捨て (小さい側へ)
//   収まらない積は、表せる最大か最小に張り付ける (sat が 1)
module qmul #(
    parameter W     = 8,
    parameter F     = 4,
    parameter ROUND = 1
) (
    input  wire signed [W-1:0] a,
    input  wire signed [W-1:0] b,
    output wire signed [W-1:0] p,
    output wire                sat
);
    localparam signed [2*W-1:0] ONE  = 1;
    localparam signed [2*W-1:0] HALF = ROUND ? (ONE <<< (F - 1)) : 0;   // 0.5 LSB (積の小数は 2F ビット)
    localparam signed [2*W-1:0] MAXV = (ONE <<< (W - 1)) - ONE;          // W ビットの最大
    localparam signed [2*W-1:0] MINV = -(ONE <<< (W - 1));               // W ビットの最小

    wire signed [2*W-1:0] full = a * b;                // 積は 2W ビット。小数は 2F ビット
    wire signed [2*W-1:0] r    = (full + HALF) >>> F;  // 小数を F ビットに戻す

    assign sat = (r > MAXV) || (r < MINV);
    assign p   = (r > MAXV) ? MAXV[W-1:0] :
                 (r < MINV) ? MINV[W-1:0] : r[W-1:0];
endmodule
