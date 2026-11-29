// 図2 の表を作る: go を押し続け、4 クロック目の後に cycle5 へ 6 を、cycle5_syn へ 00101 (S0 と S2 の 2 つ) を押し込む
module tb_wave;
    reg clk = 1'b0, rst = 1'b1, go = 1'b1;
    wire r0, y0, g0, r2, y2, g2;
    cycle5     d0 (.clk(clk), .rst(rst), .go(go), .red(r0), .yellow(y0), .green(g0));
    cycle5_syn d2 (.clk(clk), .rst(rst), .go(go), .red(r2), .yellow(y2), .green(g2));
    integer i;
    initial begin
        #1 clk = 1'b1; #1 clk = 1'b0; rst = 1'b0;
        for (i = 0; i < 20; i = i + 1) begin
            if (i == 4) begin d0.st = 3'd6; d2.st = 5'b00101; end   // 4 クロック目の頭で押し込む
            #1;
            $display("%0d rtl st=%0d R=%b Y=%b G=%b | syn st=%b R=%b Y=%b G=%b", i, d0.st, r0, y0, g0, d2.st, r2, y2, g2);
            clk = 1'b1; #1 clk = 1'b0;
        end
        $finish;
    end
endmodule
