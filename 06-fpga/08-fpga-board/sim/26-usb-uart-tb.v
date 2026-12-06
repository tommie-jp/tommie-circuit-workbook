`timescale 1ns / 1ps
// PC の代わりに 0x00〜0xFF を間をあけずに送り、top が返す字を受けて数える。
// 送り手と受け手の 1 ビットは BAUD_PC (既定 115 200 bps) の長さ。クロックは 27 MHz。
// GAP_BITS: 字と字の間にあける時間 (PC の側のビット数)
module tb_usb_uart;
    parameter real    BAUD_PC  = 115200.0;
    parameter integer GAP_BITS = 0;
    localparam real BIT_NS = 1.0e9 / BAUD_PC;
    localparam real HALF   = 1.0e9 / 27.0e6 / 2.0;

    reg clk;
    initial begin
        clk = 1'b0;
        forever #(HALF) clk = ~clk;
    end
    reg  rst_n;
    reg  line;
    wire txd, err_n, rxd_mon, txd_mon;
    top dut (.clk(clk), .rst_n(rst_n), .rxd(line), .txd(txd), .err_n(err_n),
             .rxd_mon(rxd_mon), .txd_mon(txd_mon));

    task automatic send(input [7:0] b);
        integer k;
        begin
            line = 1'b0; #(BIT_NS);
            for (k = 0; k < 8; k = k + 1) begin
                line = b[k]; #(BIT_NS);
            end
            line = 1'b1; #(BIT_NS);
            if (GAP_BITS > 0) #(GAP_BITS * BIT_NS);
        end
    endtask

    // 返ってきた字を PC の側の 1 ビットの長さで読む。送った字と同じなら正しい
    reg [7:0] rx;
    integer   b, nback = 0, nbad = 0, expect_c = 0;
    initial begin
        #1000;
        forever begin
            @(negedge txd);
            #(BIT_NS * 1.5);
            for (b = 0; b < 8; b = b + 1) begin
                rx[b] = txd;
                #(BIT_NS);
            end
            if ({24'd0, rx} == expect_c) nback = nback + 1;
            else                         nbad  = nbad + 1;
            expect_c = expect_c + 1;
        end
    end

    // 返りの 1 ビットの長さ: 最初の字 (0x00) のスタートビットの頭から、ストップビットの立ち上がりまでが 9 ビット
    realtime t_in, t_out, t_rise;
    reg      seen_in = 1'b0, seen_out = 1'b0, seen_rise = 1'b0;
    always @(negedge line) if (!seen_in && rst_n) begin t_in = $realtime; seen_in = 1'b1; end
    always @(negedge txd)  if (!seen_out && rst_n) begin t_out = $realtime; seen_out = 1'b1; end
    always @(posedge txd)  if (seen_out && !seen_rise) begin t_rise = $realtime; seen_rise = 1'b1; end

    integer i;
    initial begin
        line = 1'b1; rst_n = 1'b0;
        #1000 rst_n = 1'b1;
        #(5 * BIT_NS);
        for (i = 0; i < 256; i = i + 1) send(i[7:0]);
        #(30 * BIT_NS);
        $display("PC %0.0f bps・間 %0d ビット: 送った 256 字、正しく返った %0d 字、違った %0d 字、err (LED) = %b",
                 BAUD_PC, GAP_BITS, nback, nbad, ~err_n);
        $display("返りの 1 ビット %0.3f us (%0.0f bps)、字の頭から返りの頭まで %0.2f us",
                 (t_rise - t_out) / 9000.0, 9.0e9 / (t_rise - t_out), (t_out - t_in) / 1000.0);
        $finish;
    end
endmodule
