// Sipeed の 20K の例 uart を動かし、最初の 1 回に送る字を 16 進で出す
`timescale 1ns/1ps
module tb;
    reg clk = 0, rst = 1;
    always #18.5185 clk = ~clk;        // 27 MHz
    wire txd;
    uart_test u (.clk(clk), .rst(rst), .uart_rx(1'b1), .uart_tx(txd));

    integer i, n = 0;
    reg [7:0] b;
    initial begin
        repeat (20) @(posedge clk);
        rst = 0;
        #30_000_000;                   // 30 ms。1 秒の待ちに入るまで
        $display("");
        $display("送った字 %0d バイト", n);
        $finish;
    end
    always @(negedge txd) if (!rst) begin
        repeat (117) @(posedge clk);   // スタートビットの真ん中
        for (i = 0; i < 8; i = i + 1) begin
            repeat (234) @(posedge clk);
            b[i] = txd;
        end
        repeat (234) @(posedge clk);   // ストップビット
        $write("%02x ", b);
        n = n + 1;
    end
endmodule
