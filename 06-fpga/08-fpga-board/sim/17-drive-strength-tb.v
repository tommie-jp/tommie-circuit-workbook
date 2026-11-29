// 27 MHz の代わりに 1 クロック = 2 時間単位で回し、2 本の出力の H と L のクロック数を 5400 クロック (10 周期) 数える
module tb_drive;
    reg clk = 1'b0;
    reg rst_n = 1'b0;
    wire a, b;
    integer n = 0, ha = 0, la = 0, diff = 0;

    top_drive dut (.clk(clk), .rst_n(rst_n), .sq_4ma(a), .sq_24ma(b));

    always #1 clk = ~clk;

    always @(posedge clk) if (rst_n) begin
        if (a) ha = ha + 1; else la = la + 1;
        if (a !== b) diff = diff + 1;
        n = n + 1;
    end

    initial begin
        #10 rst_n = 1'b1;
        wait (n == 5400);
        $display("sq_4ma : H %0d クロック・L %0d クロック (5400 クロック = 10 周期)", ha, la);
        $display("sq_4ma と sq_24ma が違ったクロック: %0d", diff);
        $finish;
    end
endmodule
