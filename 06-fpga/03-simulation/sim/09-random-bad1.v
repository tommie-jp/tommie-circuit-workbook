// adder32.v の間違い 1: 下の 16 ビットの桁上げを上へつなぎ忘れた (3-9)
module adder32 (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire        cin,
    output wire [31:0] sum,
    output wire        cout
);
    wire c16;
    assign {c16, sum[15:0]}  = {1'b0, a[15:0]}  + {1'b0, b[15:0]} + {16'd0, cin};
    assign {cout, sum[31:16]} = {1'b0, a[31:16]} + {1'b0, b[31:16]};   // c16 を足し忘れた
endmodule
