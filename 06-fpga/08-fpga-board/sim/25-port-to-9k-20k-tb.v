// 20K の top.v (8-25 の移す前) を 27 MHz のクロックで回し、led_n の変わり目の時刻を書く。途中でボタン (rst = 1) を 0.3 s 押す
// 20K の top.v を 27 MHz のクロックで回し、led_n の変わり目の時刻を書く。途中でボタン (rst = 1) を 0.3 s 押す
module tb_top;
    reg clk = 1'b0;
    reg rst = 1'b1;
    wire led_n;
    top dut (.clk(clk), .rst(rst), .led_n(led_n));
    always #18.5185 clk = ~clk;            // 27 MHz
    always @(led_n) $display("led_n = %b at %0.6f s (rst = %b)", led_n, $realtime / 1.0e9, rst);
    initial begin
        #200 rst = 1'b0;
        #1700000000.0 rst = 1'b1;          // 1.7 s でボタンを押す (LED は点いている最中)
        #300000000.0  rst = 1'b0;          // 2.0 s で離す
        #1200000000.0;
        $finish;
    end
endmodule
