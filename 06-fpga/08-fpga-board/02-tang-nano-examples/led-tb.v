// Sipeed の 20K の例 led/blink_led を動かし、LED が変わる間隔をクロック数で出す
`timescale 1ns/1ps
module tb;
    reg clk = 0;
    always #18.5185 clk = ~clk;        // 27 MHz
    wire led;
    top u (.clk(clk), .led(led));

    integer c = 0, last = 0, n = 0;
    always @(posedge clk) c <= c + 1;
    always @(led) begin
        if (n > 1) $display("LED の間隔 %0d クロック", c - last);
        last = c;
        n = n + 1;
        if (n == 4) $finish;
    end
endmodule
