`timescale 1ns / 1ps
// 8-26 の 20K の包み (top20k) を、ボタン S1 を 1 度も押さずに動かす試験。書き込んだ直後の実機と同じ始まり方にする。
// 1 字 (0x41) を送り、同じ字が返れば PASS。Icarus Verilog で回す (リセットされない FF が x のまま残るので、抜けが見える)
module tb_uart20k;
    reg  clk = 1'b0;
    reg  rxd = 1'b1;
    wire txd, err_n, rxd_mon, txd_mon;
    top20k dut (.clk(clk), .btn(1'b0), .rxd(rxd), .txd(txd), .err_n(err_n),
                .rxd_mon(rxd_mon), .txd_mon(txd_mon));
    always #18.5185 clk = ~clk;            // 27 MHz

    localparam real BIT = 8680.6;          // 115 200 bps の 1 ビット (ns)
    reg [7:0] got = 8'h00;
    integer   i, k;

    initial begin                          // PC → FPGA
        #20000;
        if (txd !== 1'b1 || err_n !== 1'b1) begin
            $display("FAIL: idle txd=%b err_n=%b", txd, err_n);
            $finish;
        end
        rxd = 1'b0;
        for (i = 0; i < 8; i = i + 1) #BIT rxd = (8'h41 >> i) & 1'b1;
        #BIT rxd = 1'b1;
    end

    initial begin                          // FPGA → PC
        #21000;
        @(negedge txd);
        #(BIT * 1.5);
        for (k = 0; k < 8; k = k + 1) begin
            got[k] = txd;
            #BIT;
        end
        if (got === 8'h41 && txd === 1'b1 && err_n === 1'b1) $display("PASS: echo 0x%h", got);
        else                                                  $display("FAIL: echo 0x%h err_n=%b", got, err_n);
        $finish;
    end

    initial begin
        #400000 $display("FAIL: no echo");
        $finish;
    end
endmodule
