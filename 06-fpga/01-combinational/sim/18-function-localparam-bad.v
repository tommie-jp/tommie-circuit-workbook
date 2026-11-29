// bad_override.v  localparam は外から変えられない。#(.SA(...)) と書くとエラーになる
module bad_override (
    input  wire [7:0] v,
    output wire [6:0] seg_hi,
    output wire [6:0] seg_lo
);
    seg7x2 #(.SA(7'b1000000)) u (.v(v), .seg_hi(seg_hi), .seg_lo(seg_lo));
endmodule
