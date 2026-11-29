// lfsr.v — 2-13 LFSR (フィボナッチ型)。TAPS の 1 のビットを XOR して最下位へ戻す
module lfsr #(
    parameter         W    = 8,
    parameter [W-1:0] TAPS = 8'b1011_1000,   // x^8 + x^6 + x^5 + x^4 + 1
    parameter [W-1:0] SEED = 1               // 0 以外で始める
) (
    input          clk,
    input          rst,
    output [W-1:0] q,
    output         bit_out                   // 1 ビットずつの乱数 (最上位)
);
    reg  [W-1:0] r;
    wire         fb = ^(r & TAPS);          // 選んだビットの XOR

    assign q       = r;
    assign bit_out = r[W-1];

    always @(posedge clk)
        if (rst) r <= SEED;
        else     r <= {r[W-2:0], fb};
endmodule
