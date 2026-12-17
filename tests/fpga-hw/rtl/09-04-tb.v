`timescale 1ns / 1ps
// 1 段 0.5 ns のモデルで ring_bank を一巡させ、数えた値を出す。読んで判定するのは test_hw.py
module LUT1 #(parameter [1:0] INIT = 2'b00) (input wire I0, output wire F);
    assign #0.5 F = INIT[I0];
endmodule
module LUT2 #(parameter [3:0] INIT = 4'b0000) (input wire I0, input wire I1, output wire F);
    // 添字に X が入ると全部 X になる。? : なら、en = 0 のとき 1 に決まる
    assign #0.5 F = I1 ? (I0 ? INIT[3] : INIT[2]) : (I0 ? INIT[1] : INIT[0]);
endmodule
module tb_ring_bank;
    reg clk = 1'b0;
    always #18.5 clk = ~clk;
    wire [32*13-1:0] counts;
    wire [31:0]      rounds;
    ring_bank #(.GATE(27_000), .SETTLE(1_000)) u (.clk(clk), .counts(counts), .rounds(rounds));
    integer i;
    initial begin
        wait (rounds == 1);
        for (i = 0; i < 13; i = i + 1) $display("%0d", counts[32*i +: 32]);
        $finish(0);
    end
endmodule
