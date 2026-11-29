// adder32.v の間違い 2: b が 0 のときの近道で cin を落とした (3-9)
module adder32 (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire        cin,
    output wire [31:0] sum,
    output wire        cout
);
    assign {cout, sum} = (b == 32'd0) ? {1'b0, a}
                                      : {1'b0, a} + {1'b0, b} + {32'd0, cin};
endmodule
