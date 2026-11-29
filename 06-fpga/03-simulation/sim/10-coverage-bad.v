// alu4.v の間違い: OR を XOR と書いた (3-10)
module alu4 (
    input  wire [1:0] op,      // 0: 足す 1: 引く 2: AND 3: OR
    input  wire [3:0] a,
    input  wire [3:0] b,
    output reg  [3:0] y,
    output reg        zero
);
    always @* begin
        case (op)
            2'd0:    y = a + b;
            2'd1:    y = a - b;
            2'd2:    y = a & b;
            default: y = a ^ b;   // OR のつもりが XOR
        endcase
        zero = (y == 4'd0);
    end
endmodule
