`timescale 1ns / 1ps
// 15-6-wr の包みに 1 字を送り、届いたバイトと JTAG の値を標準出力へ流す。判定は test_hw_flash_write.py。
// フラッシュのモデルは、ID (0x9F)・固有 ID (0x4B)・書き込み許可 (0x06)・状態 (0x05)・4 KB の消去 (0x20)・書き込み (0x02)・読み出し (0x03) を持つ。
// 消去と書き込みは、許可が無ければ無視し、終わるまで WIP を 1 にする。中身は最後のセクタだけ覚え、ほかに書くと BAD を出す
module flash_rw (input cs_n, sck, mosi, output reg miso);
    localparam [23:0] SECTOR = 24'h7FF000;
    reg [7:0]  mem [0:4095];
    integer    n, i;
    reg [7:0]  cmd, out;
    reg [23:0] id;
    reg [127:0] uid;
    reg [23:0] addr;
    reg        wel, wip;
    initial begin miso = 1'b1; wel = 1'b0; wip = 1'b0; for (i = 0; i < 4096; i = i + 1) mem[i] = 8'h5A; end
    function [7:0] peek(input [23:0] a); peek = (a[23:12] == SECTOR[23:12]) ? mem[a[11:0]] : 8'hFF; endfunction
    always @(negedge cs_n) begin n = 0; cmd = 8'h00; id = 24'h0B4017; uid = 128'h00112233_44556677_8899AABB_CCDDEEFF; end
    always @(posedge sck) if (!cs_n) begin
        if (n < 8)       cmd  = {cmd[6:0], mosi};
        else if (n < 32) addr = {addr[22:0], mosi};
        else if (cmd == 8'h02 && n % 8 == 7 && wel && !wip) begin
            if (addr[23:12] != SECTOR[23:12]) $display("BAD program %06x", addr);
            else mem[addr[11:0]] = mem[addr[11:0]] & {out[6:0], mosi};
            addr[7:0] = addr[7:0] + 8'd1;
        end
        if (cmd == 8'h02 && n >= 32) out = {out[6:0], mosi};
        n = n + 1;
    end
    always @(negedge sck) if (!cs_n) begin
        if (cmd == 8'h9F && n >= 8) begin miso = id[23]; id = {id[22:0], 1'b1}; end
        else if (cmd == 8'h4B && n >= 40) begin miso = uid[127]; uid = {uid[126:0], 1'b1}; end
        else if (cmd == 8'h03 && n >= 32) begin
            if (n % 8 == 0) begin out = peek(addr); addr = addr + 24'd1; end
            miso = out[7]; out = {out[6:0], 1'b1};
        end
    end
    // 状態のビットは上から出るので、bit 1 (WEL) は 7 番目、bit 0 (WIP) は 8 番目のビット
    always @(negedge sck) if (!cs_n && cmd == 8'h05 && n >= 8) miso = (n % 8 == 7) ? wip : (n % 8 == 6) ? wel : 1'b0;
    always @(posedge cs_n) begin
        if (cmd == 8'h06 && n == 8) wel = 1'b1;
        if (cmd == 8'h04 && n == 8) wel = 1'b0;
        if (cmd == 8'h20 && n == 32 && wel && !wip) begin
            if (addr[23:12] != SECTOR[23:12]) $display("BAD erase %06x", addr);
            wip = 1'b1; wel = 1'b0;
            #200_000 for (i = 0; i < 4096; i = i + 1) mem[i] = 8'hFF;
            wip = 1'b0;
        end
        if (cmd == 8'h02 && n >= 40 && wel && !wip) begin
            wip = 1'b1; wel = 1'b0;
            #20_000 wip = 1'b0;
        end
    end
endmodule

module tb_flash_write;
    reg  clk = 1'b0, rxd = 1'b1;
    wire txd, sck, cs_n, mosi, miso;
    always #18.5185 clk = ~clk;
    hw_top u (.clk(clk), .btn(1'b0), .rxd(rxd), .flash_miso(miso), .flash_clk(sck), .flash_cs_n(cs_n), .flash_mosi(mosi), .txd(txd), .fin_n());
    flash_rw f (.cs_n(cs_n), .sck(sck), .mosi(mosi), .miso(miso));
    localparam real BIT = 8680.6;
    task send(input [7:0] b); integer i; begin
        rxd = 1'b0; #BIT; for (i = 0; i < 8; i = i + 1) begin rxd = b[i]; #BIT; end rxd = 1'b1; #BIT; end endtask

    reg [7:0] rx;
    integer   i, count = 0;
    always @(negedge txd) begin
        #(BIT * 1.5); for (i = 0; i < 8; i = i + 1) begin rx[i] = txd; #BIT; end
        $write("%02x", rx);
        count = count + 1;
    end

    task dump; integer a; reg [39:0] got; begin
        for (a = 0; a < 20; a = a + 1) begin
            u.u_jtag.u_bus.u_jtag.scan(1'b1, 8, a, got);
            u.u_jtag.u_bus.u_jtag.scan(1'b0, 40, 40'd0, got);
            $display("REG %0d %08x %02x", a, got[31:0], got[39:32]);
        end end endtask
    initial begin
        #2000 dump;
        $write("GOT ");
        send(8'hA7);
        wait (count == 52);
        #(BIT * 3) $display("");
        dump;
        $finish(0);
    end
    initial begin #20_000_000 $display("\nTIMEOUT"); $finish(0); end
endmodule
