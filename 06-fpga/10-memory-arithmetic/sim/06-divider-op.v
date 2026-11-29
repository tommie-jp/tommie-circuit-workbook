// div8_op.v  演算子 / と % で書く。8 ビット ÷ 8 ビット (符号なし)。0 で割ったときの値は決めない
module div8_op (
    input  wire [7:0] a,
    input  wire [7:0] b,
    output wire [7:0] q,
    output wire [7:0] r
);
    assign q = a / b;
    assign r = a % b;
endmodule
