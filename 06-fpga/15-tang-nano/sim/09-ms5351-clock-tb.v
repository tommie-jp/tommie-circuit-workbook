`timescale 1ps / 1fs
// top を、ゲートを 54 000 クロック (2 ms) に縮めて動かす。測る側のクロックは XPER_PS (周期、ps) で決める (0 なら止める)。
// txd を 115 200 bps で読み、1 行ごとに表示する。数は「2 ms の間の立ち上がりの数」なので、周波数 [Hz] = 数 × 500
module tb_fcount;
    parameter integer XPER_PS = 20000;        // 20 ns = 50 MHz
    parameter integer NLINE   = 5;
    localparam real BIT_PS = 1.0e12 / 115200.0;

    reg clk = 1'b0;
    always #18518.519 clk = ~clk;             // 27 MHz (37.037038 ns)
    reg clk_x = 1'b0;
    initial if (XPER_PS > 0) begin
        #7777;                                // 基準のクロックと無関係な位相から始める
        forever #(XPER_PS / 2.0) clk_x = ~clk_x;
    end
    reg  rst = 1'b1;
    wire txd, led_n;
    top #(.GATE(54000)) dut (.clk(clk), .rst(rst), .clk_x(clk_x), .txd(txd), .led_n(led_n));

    reg [7:0]   ch;
    reg [8*10-1:0] line = "          ";
    integer     b, nline = 0;
    initial begin
        #300000 rst = 1'b0;
        forever begin
            @(negedge txd);
            #(BIT_PS * 1.5);
            for (b = 0; b < 8; b = b + 1) begin
                ch[b] = txd;
                #(BIT_PS);
            end
            if (ch == 8'h0A) begin
                nline = nline + 1;
                $display("%0d 行め: %s (%0.3f ms、LED = %b)", nline, line, $realtime / 1.0e9, ~led_n);
                if (nline == NLINE) $finish;
            end else if (ch != 8'h0D)
                line = {line[8*9-1:0], ch};
        end
    end
endmodule
