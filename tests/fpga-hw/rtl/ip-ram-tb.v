`timescale 1ns / 1ps
// ip-ram の包みを 6200 クロック回し、周の数と違った読みの数を出す。判定は test_hw_ip_ram.py
// (分散 RAM は 1 周 33 クロックで 187 周、BSRAM は 1 周 1025 クロックで 6 周。うち 3 周は 1 バイトだけ書く)
module tb_ip_ram;
    reg clk = 1'b0;
    always #18.5185 clk = ~clk;
    wire txd;
    hw_top u (.clk(clk), .txd(txd));
    initial begin
        #(37.037 * 6200);
        $display("RESULT lpass=%0d lerr=%0d bpass=%0d berr=%0d", u.lpass, u.lerr, u.bpass, u.berr);
        $finish(0);
    end
endmodule
