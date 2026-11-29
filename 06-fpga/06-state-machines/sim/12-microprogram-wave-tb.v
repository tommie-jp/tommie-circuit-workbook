// 図2 の表を作る: mul_uctl と mul_dp で 5 x 3 を 1 回掛け、クロックごとに書き出す
module tb_wave;
    reg clk = 1'b0, rst = 1'b1, go = 1'b0;
    wire [15:0] p;
    wire ld, add, done, zero;
    mul_uctl        uc (.clk(clk), .rst(rst), .start(go), .zero(zero), .ld(ld), .add(add), .done(done));
    mul_dp #(.W(8)) dp (.clk(clk), .rst(rst), .ld(ld), .add(add), .a(8'd5), .b(8'd3), .p(p), .zero(zero));
    integer i;
    initial begin
        #1 clk = 1'b1; #1 clk = 1'b0; rst = 1'b0;
        for (i = 0; i < 14; i = i + 1) begin
            go = (i == 1);                       // 1 クロック目に start
            #1;
            $display("%0d start=%b upc=%0d ld=%b add=%b done=%b zero=%b p=%0d", i, go, uc.upc, ld, add, done, zero, p);
            clk = 1'b1; #1 clk = 1'b0;
        end
        $finish;
    end
endmodule
