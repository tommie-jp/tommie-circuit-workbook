`timescale 1ns / 1ps
// 15-6 の包みに "0"〜"6" を送り、届いたバイトと JTAG の値を標準出力へ流す。判定は test_hw_flash.py。
// フラッシュは、番地から決まる値 (data) を返す小さなモデル。GW_JTAG のモデルは hw-jtag-model.v
module flash_by_address (input cs_n, sck, mosi, output reg miso);
    function [7:0] data(input [23:0] a); data = a[7:0] ^ {a[14:8], 1'b1} ^ {a[21:15], a[22]}; endfunction
    integer    n;
    reg [7:0]  cmd, out;
    reg [23:0] addr;
    reg [23:0] id;
    initial miso = 1'b1;
    always @(negedge cs_n) begin n = 0; cmd = 8'h00; id = 24'h0B4017; end
    always @(posedge sck) if (!cs_n) begin
        if (n < 8)       cmd  = {cmd[6:0], mosi};
        else if (n < 32) addr = {addr[22:0], mosi};
        n = n + 1;
    end
    always @(negedge sck) if (!cs_n) begin
        if (cmd == 8'h9F && n >= 8) begin miso = id[23]; id = {id[22:0], 1'b1}; end
        else if (cmd == 8'h03 && n >= 32) begin
            if (n % 8 == 0) begin out = data(addr); addr = addr + 24'd1; end
            miso = out[7]; out = {out[6:0], 1'b1};
        end
    end
endmodule

module tb_flash;
    reg  clk = 1'b0, rxd = 1'b1;
    wire txd, sck, cs_n, mosi, miso;
    always #18.5185 clk = ~clk;
    hw_top u (.clk(clk), .btn(1'b0), .rxd(rxd), .flash_miso(miso), .flash_clk(sck), .flash_cs_n(cs_n), .flash_mosi(mosi), .txd(txd), .fin_n());
    flash_by_address f (.cs_n(cs_n), .sck(sck), .mosi(mosi), .miso(miso));
    localparam real BIT = 8680.6;
    task send(input [7:0] b); integer i; begin
        rxd = 1'b0; #BIT; for (i = 0; i < 8; i = i + 1) begin rxd = b[i]; #BIT; end rxd = 1'b1; #BIT; end endtask

    reg [7:0] rx;
    integer   i;
    always @(negedge txd) begin
        #(BIT * 1.5); for (i = 0; i < 8; i = i + 1) begin rx[i] = txd; #BIT; end
        $write("%02x", rx);
    end

    task dump; integer a; reg [39:0] got; begin
        for (a = 0; a < 11; a = a + 1) begin
            u.u_jtag.u_bus.u_jtag.scan(1'b1, 8, a, got);
            u.u_jtag.u_bus.u_jtag.scan(1'b0, 40, 40'd0, got);
            $display("REG %0d %08x %02x", a, got[31:0], got[39:32]);
        end end endtask
    integer k;
    initial begin
        #2000 dump;
        for (k = 0; k < 7; k = k + 1) begin
            $write("GOT ");
            send(8'h30 + k);
            wait (|u.fin);
            #(BIT * 3) $display("");
        end
        dump;
        $finish(0);
    end
endmodule
