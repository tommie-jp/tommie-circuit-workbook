`timescale 1ns / 1ps
// 送り手 (AD3 の Protocol の代わり) から N 字 (0x00, 0x01, … を 256 で回す) を字の間をあけずに送り、
// echo_fifo_top が返す字を 4800 bps で受けて数える。
// SKEW: 送り手の 1 ビットの長さ / 受け手の 1 ビット (208 us)。AW: FIFO の番地のビット数 (2^AW 字)
module tb_fifo_echo;
    parameter real    SKEW = 1.0;
    parameter integer N    = 256;
    parameter integer AW   = 4;
    localparam real BIT_NS = 208000.0;

    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;              // 13 us
    end
    reg  rst, line;
    wire txd, smp, err;
    wire [AW:0] level;
    echo_fifo_top #(.AW(AW)) dut (.clk(clk), .rst(rst), .rxd(line), .txd(txd), .smp(smp), .err(err), .level(level));

    task automatic send(input [7:0] b);
        integer k;
        begin
            line = 1'b0; #(BIT_NS * SKEW);
            for (k = 0; k < 8; k = k + 1) begin
                line = b[k]; #(BIT_NS * SKEW);
            end
            line = 1'b1; #(BIT_NS * SKEW);
        end
    endtask

    // 返ってきた字を読み、送った順と突き合わせる。飛んだ字は落とした字として数える
    reg [7:0] rx;
    integer   b, nback = 0, ndrop = 0, expv = 0;
    initial begin
        #1000;
        forever begin
            @(negedge txd);
            #(BIT_NS * 1.5);
            for (b = 0; b < 8; b = b + 1) begin
                rx[b] = txd;
                #(BIT_NS);
            end
            nback = nback + 1;
            if (rx != expv[7:0]) ndrop = ndrop + (({24'd0, rx} - (expv & 255)) & 255);
            expv = {24'd0, rx} + 1;
        end
    end

    integer maxlev = 0, first_err = -1, nsent = 0;
    always @(posedge clk) if (!rst && {{(31 - AW){1'b0}}, level} > maxlev) maxlev = {{(31 - AW){1'b0}}, level};
    always @(posedge err) first_err = nsent;

    integer i;
    initial begin
        line = 1'b1; rst = 1'b1;
        #26000 rst = 1'b0;
        #(5 * BIT_NS);
        for (i = 0; i < N; i = i + 1) begin send(i[7:0]); nsent = nsent + 1; end
        #((20 + 10 * (1 << AW)) * BIT_NS);
        $display("SKEW %4.2f  FIFO %2d 字  送った %4d 字: 返った %4d 字、落とした %0d 字、FIFO の最大 %0d 字、err = %b (最初は %0d 字目)",
                 SKEW, 1 << AW, N, nback, ndrop, maxlev, err, first_err);
        $finish;
    end
endmodule
