// Sipeed の 20K の例 ws2812 を動かし、1 回に送るビットの数と、1 と 0 の時間をクロック数で出す
`timescale 1ns/1ps
module tb;
    reg clk = 0;
    always #18.5185 clk = ~clk;        // 27 MHz
    wire d;
    top u (.clk(clk), .WS2812(d));

    integer c = 0, n = 0, edge_c = 0, high = 0;
    reg p = 0;
    always @(posedge clk) begin
        c <= c + 1;
        p <= d;
        if (d && !p) begin
            if (n > 0) $display("ビット %0d: 1 が %0d、0 が %0d クロック", n - 1, high, c - edge_c);
            n <= n + 1;
            edge_c <= c;
        end
        if (!d && p) begin
            high <= c - edge_c;
            edge_c <= c;
        end
        if (c == 2_720_000) begin      // 最初の 0.1 秒の待ちと、1 回分の送信が済む所
            $display("送ったビット %0d", n);
            $finish;
        end
    end
endmodule
