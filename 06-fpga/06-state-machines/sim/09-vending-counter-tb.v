// counter (自動販売機の差し替え) を 32 クロック回し、クロックごとの値を書き出す
module tb_counter;
    reg clk = 1'b0, rst = 1'b1;
    wire [7:0] c;
    counter d (.clk(clk), .rst(rst), .count(c));
    integer i;
    initial begin
        #1 clk = 1'b1; #1 clk = 1'b0; rst = 1'b0;   // リセットを 1 クロック
        for (i = 0; i < 100; i = i + 1) begin
            #1;
            if (i < 32)
                $display("%0d phase=%0d coin=%b%b%b cancel=%b st=%0d amount=%0d vend=%b out50=%b out10=%b count=%0d",
                         i, d.phase, d.c100, d.c50, d.c10, d.cancel, d.u_vm.state, c[7:3] * 10, c[0], c[1], c[2], c);
            clk = 1'b1; #1 clk = 1'b0;
        end
        #1 $display("last count=%0d", c);
        $finish;
    end
endmodule
