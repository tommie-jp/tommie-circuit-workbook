`timescale 1ns / 1ps
// 20K の top_20k にカードのモデルをつなぎ、UART で届くバイトを PC の代わりに受けて期待の 32 バイトと比べる。
// +v1 を付けると、CMD8 を知らない古いカードのモデルにして、err が立つことを見る
module tb_tf_card_20k;
    localparam real HALF_NS = 1.0e9 / 27.0e6 / 2.0;
    localparam real BIT_NS  = 1.0e9 / 115200.0;
    parameter integer V1 = 0;

    reg clk;
    initial begin
        clk = 1'b0;
        forever #(HALF_NS) clk = ~clk;
    end
    reg  btn;
    wire rst_n = ~btn;
    wire sck, cs_n, mosi, miso, txd, fin_n, err_n;
    top_20k dut (.clk(clk), .btn(btn), .tf_miso(miso), .tf_sclk(sck), .tf_cs_n(cs_n),
                 .tf_mosi(mosi), .txd(txd), .fin_n(fin_n), .err_n(err_n));
    sd_model #(.V1(V1)) card (.cs_n(cs_n), .sck(sck), .mosi(mosi), .miso(miso));

    // 期待する 32 バイト
    reg [7:0] want [0:31];
    reg [127:0] text = "TF card block 0!";
    integer k;
    initial begin
        want[0] = 8'h01;                                                  // CMD0 の R1
        want[1] = 8'h01; want[2] = 8'h00; want[3] = 8'h00; want[4] = 8'h01; want[5] = 8'hAA;   // CMD8 の R7
        want[6] = 8'h00;                                                  // ACMD41 の最後の R1
        want[7] = 8'h00; want[8] = 8'hC0; want[9] = 8'hFF; want[10] = 8'h80; want[11] = 8'h00; // CMD58 の R3
        want[12] = 8'h00;                                                 // CMD17 の R1
        want[13] = 8'hFE;                                                 // データの印
        for (k = 0; k < 16; k = k + 1) want[14 + k] = text[127 - 8 * k -: 8];
        want[30] = 8'h55; want[31] = 8'hAA;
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
            if (ngot > 31 || rx !== want[ngot]) nbad = nbad + 1;
            $write("%02x ", rx);
            ngot = ngot + 1;
        end
    end

    // 見るべき値
    realtime t_rel, t_sck1, t_sck2, t_cs0, t_cs0_up, t_r1, t_end;
    integer  nsck = 0, ncs = 0, nsck_before = 0;
    always @(posedge sck) begin
        if (nsck == 0) t_sck1 = $realtime;
        if (nsck == 1) t_sck2 = $realtime;
        nsck = nsck + 1;
        if (ncs == 0 && cs_n) nsck_before = nsck_before + 1;
    end
    always @(negedge cs_n) begin
        if (ncs == 0) t_cs0 = $realtime;
        ncs = ncs + 1;
    end
    always @(posedge cs_n) if (ncs == 1) t_cs0_up = $realtime;
    always @(negedge miso) if (ncs == 1 && t_r1 == 0) t_r1 = $realtime;

    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("07-tf-card-spi-20k.vcd");
            $dumpvars(0, cs_n, sck, mosi, miso);
        end
        t_r1 = 0;
        btn = 1'b1;
        #1000 btn = 1'b0;
        t_rel = $realtime;
        @(negedge fin_n or negedge err_n);
        t_end = $realtime;
        #(BIT_NS * 12);
        $display("");
        $display("届いた %0d バイト、違った %0d バイト、fin = %b、err = %b", ngot, nbad, ~fin_n, ~err_n);
        $display("カードが受けた命令 %0d 個 (ACMD41 は %0d 回)、CRC7 の違い %0d 個", card.ncmd, card.n41, card.ncrc_err);
        $display("SCK の周期 %0.2f ns (%0.2f kHz)、最初の CS = 0 までの SCK %0d 個", t_sck2 - t_sck1, 1.0e6 / (t_sck2 - t_sck1), nsck_before);
        $display("CMD0: CS = 0 から R1 の最初の 0 まで %0.2f us、CS = 0 の長さ %0.2f us", (t_r1 - t_cs0) / 1000.0, (t_cs0_up - t_cs0) / 1000.0);
        $display("リセットから終わりまで %0.2f ms、SCK の立ち上がり %0d 回", (t_end - t_rel) / 1.0e6, nsck);
        $finish;
    end
endmodule
