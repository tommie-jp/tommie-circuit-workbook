`timescale 1ns/1ps
// sum8.v  32 ビットの数 8 個の和。パイプラインなし (1 クロックで全部足す)
module sum8 (
    input  wire         clk,
    input  wire [255:0] x,         // 8 個を並べた物。x[31:0] が 1 個目
    output reg  [31:0]  y          // 和 (あふれた桁は捨てる)
);
    initial y = 32'd0;
    always @(posedge clk)
        y <= x[31:0]    + x[63:32]   + x[95:64]   + x[127:96]
           + x[159:128] + x[191:160] + x[223:192] + x[255:224];
endmodule

// sum8_pipe.v  同じ和を 3 段に分ける。2 個ずつ足して、段ごとに FF で切る
module sum8_pipe (
    input  wire         clk,
    input  wire [255:0] x,
    output reg  [31:0]  y          // sum8 より 2 クロック遅れて同じ値
);
    reg [31:0] s1 [0:3];           // 1 段目: 2 個ずつの和 4 つ
    reg [31:0] s2 [0:1];           // 2 段目: 4 個ずつの和 2 つ
    integer i;

    initial begin
        for (i = 0; i < 4; i = i + 1) s1[i] = 32'd0;
        s2[0] = 32'd0;
        s2[1] = 32'd0;
        y     = 32'd0;
    end

    always @(posedge clk) begin
        for (i = 0; i < 4; i = i + 1)
            s1[i] <= x[64*i +: 32] + x[64*i + 32 +: 32];
        s2[0] <= s1[0] + s1[1];
        s2[1] <= s1[2] + s1[3];
        y     <= s2[0] + s2[1];
    end
endmodule
