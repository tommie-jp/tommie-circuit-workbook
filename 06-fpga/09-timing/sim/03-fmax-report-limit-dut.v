// 調べる回路。3 ずつ数える 8 桁のカウンタ。足した答えを LUT K 段に通して、わざと遅くできる
module slow_counter #(parameter K = 0) (input clk, ce, output reg [7:0] c);
    wire [7:0] s [0:K];
    assign s[0] = c + 8'd3;
    genvar i, b;
    generate for (i = 0; i < K; i = i + 1) begin : st
        for (b = 0; b < 8; b = b + 1) begin : bt
            (* keep *) LUT1 #(.INIT(2'b10)) u (.I0(s[i][b]), .F(s[i+1][b]));
        end
    end endgenerate
    initial c = 8'd0;
    always @(posedge clk) if (ce) c <= s[K];
endmodule
