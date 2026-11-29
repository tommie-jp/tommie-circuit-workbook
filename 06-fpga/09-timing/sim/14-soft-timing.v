// soft_timing.v  Soft-FPGA で「窓」「グリッチ」「出力のずれ」が起きるかを見る回路
//   y: 9-5 の glitch (a ^ 遅れた a)。実物の FPGA ではひげが出る
//   b・c: どちらも ~a (同じ値を 2 本のピンに出す)
//   q: a を FF で受けた物 (9-2 の 1 段目と同じ形)
module soft_timing #(
    parameter M = 16
) (
    input  wire clk,
    input  wire a,
    output wire y,
    output wire b,
    output wire c,
    output reg  q
);
    initial q = 1'b0;

    glitch #(.M(M)) g (.a(a), .y(y));

    assign b = ~a;
    assign c = ~a;

    always @(posedge clk)
        q <= a;
endmodule
