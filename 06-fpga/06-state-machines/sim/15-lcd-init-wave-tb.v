// 図3 の表を作る: リセットを解いてから 160 クロック (160 ms) の RS・E・D を 1 ms ごとに書き出す
module tb_wave;
    reg clk = 1'b0, rst = 1'b1;
    wire rs, e, done;
    wire [3:0] d;
    lcd_init dut (.clk(clk), .rst(rst), .rs(rs), .e(e), .d(d), .done(done));
    integer ms;
    initial begin
        #1 clk = 1'b1; #1 clk = 1'b0; rst = 1'b0;
        for (ms = 0; ms < 160; ms = ms + 1) begin
            #1;
            $display("%0d rs=%b e=%b d=%h done=%b", ms, rs, e, d, done);
            clk = 1'b1; #1 clk = 1'b0;
        end
        $finish;
    end
endmodule
