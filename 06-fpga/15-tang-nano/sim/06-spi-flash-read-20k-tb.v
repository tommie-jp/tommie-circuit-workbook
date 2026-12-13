`timescale 1ns / 1ps
// 20K の top_20k にフラッシュのモデルをつなぎ、UART で届くバイトを PC の代わりに受けて期待と比べる
// モデルの ID は EF 40 17 (openFPGALoader の表で Winbond W25Q64 の値。20K の石の型番は未確認)
module tb_flash_read_20k;
    localparam [23:0]  ID   = 24'hEF4017;
    localparam [127:0] TEXT = "Hello, Tang 20K!";
    localparam real HALF_NS = 1.0e9 / 27.0e6 / 2.0;
    localparam real BIT_NS  = 1.0e9 / 115200.0;

    reg clk;
    initial begin
        clk = 1'b0;
        forever #(HALF_NS) clk = ~clk;
    end
    reg  btn;
    wire rst_n = ~btn;
    wire sck, cs_n, mosi, miso, txd, fin_n;
    top_20k dut (.clk(clk), .btn(btn), .flash_miso(miso), .flash_clk(sck), .flash_cs_n(cs_n),
                 .flash_mosi(mosi), .txd(txd), .fin_n(fin_n));
    flash_model #(.ID(ID), .TEXT(TEXT)) fm (.cs_n(cs_n), .sck(sck), .mosi(mosi), .miso(miso));

    // 期待する 19 バイト: ID の 3 バイト + TEXT の 16 字
    reg [7:0] want [0:18];
    integer   k;
    initial begin
        want[0] = ID[23:16]; want[1] = ID[15:8]; want[2] = ID[7:0];
        for (k = 0; k < 16; k = k + 1) want[3 + k] = TEXT[127 - 8 * k -: 8];
    end

    reg [7:0] rx;
    integer   b, ngot = 0, nbad = 0;
    initial begin
        #1000;
        forever begin
            @(negedge txd);
            #(BIT_NS * 1.5);
            for (b = 0; b < 8; b = b + 1) begin
                rx[b] = txd;
                #(BIT_NS);
            end
            if (ngot > 18 || rx !== want[ngot]) nbad = nbad + 1;
            $write("%02x ", rx);
            ngot = ngot + 1;
        end
    end

    // 見るべき値: 最初の命令の時刻、SCK の周期、CS が 0 の長さ
    realtime t_rel, t_ab, t_ab_up, t_cs0, t_cs0_up, t_cs1, t_cs1_up, t_sck1, t_sck2, t_fin;
    integer  ncs = 0, nsck = 0;
    always @(negedge cs_n) begin
        if (ncs == 0) t_ab  = $realtime;
        if (ncs == 1) t_cs0 = $realtime;
        if (ncs == 2) t_cs1 = $realtime;
    end
    always @(posedge cs_n) if (rst_n) begin
        if (ncs == 0) t_ab_up  = $realtime;
        if (ncs == 1) t_cs0_up = $realtime;
        if (ncs == 2) t_cs1_up = $realtime;
        ncs = ncs + 1;
    end
    always @(posedge sck) begin
        if (nsck == 0) t_sck1 = $realtime;
        if (nsck == 1) t_sck2 = $realtime;
        nsck = nsck + 1;
    end
    always @(negedge fin_n) t_fin = $realtime;

    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("06-spi-flash-read-20k.vcd");
            $dumpvars(0, cs_n, sck, mosi, miso, txd);
        end
        btn = 1'b1;
        #1000 btn = 1'b0;
        t_rel = $realtime;
        @(negedge fin_n);
        #(BIT_NS * 2);
        $display("");
        $display("届いた %0d バイト、違った %0d バイト", ngot, nbad);
        $display("フラッシュが受けた命令: 0xAB %0d 回、0x9F %0d 回、0x03 %0d 回、ほか %0d 回", fm.ncmdab, fm.ncmd9f, fm.ncmd03, fm.nother);
        $display("SCK の周期 %0.2f ns (%0.3f MHz)、立ち上がり %0d 回", t_sck2 - t_sck1, 1000.0 / (t_sck2 - t_sck1), nsck);
        $display("最初の命令まで %0.1f us、0xAB の CS = 0 は %0.2f us、0xAB のあと ID の命令まで %0.1f us",
                 (t_ab - t_rel) / 1000.0, (t_ab_up - t_ab) / 1000.0, (t_cs0 - t_ab_up) / 1000.0);
        $display("ID の命令の CS = 0 は %0.1f us、読み出しの CS = 0 は %0.2f ms",
                 (t_cs0_up - t_cs0) / 1000.0, (t_cs1_up - t_cs1) / 1.0e6);
        $display("送り終えるまで %0.2f ms", (t_fin - t_rel) / 1.0e6);
        $finish;
    end
endmodule
