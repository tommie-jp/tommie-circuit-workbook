`timescale 1ns / 1ps
// 試験のためのカードのモデル。SPI モードの SDHC として答える。
//   - CS = 1 のまま 74 クロック以上もらうまでは、何にも答えない
//   - 命令の 6 バイトの CRC7 を計算して比べ、違えば R1 = 0x09 (CRC エラー) を返す
//   - ACMD41 は BUSY_N 回めまで 0x01 (初期化の途中)、その次から 0x00
//   - CMD17 は R1 = 0x00、0xFF を 2 バイト、印 0xFE、512 バイト、CRC の 2 バイト (中身は見ない仮の値)
// ブロック 0 の中身は、頭の 16 バイトが "TF card block 0!"、末尾が 0x55 0xAA、ほかは 0x00
module sd_model #(
    parameter integer BUSY_N = 2,
    parameter integer V1     = 0        // 1 にすると CMD8 を知らない古いカードとして答える (R1 = 0x05)
) (
    input      cs_n,
    input      sck,
    input      mosi,
    output reg miso
);
    reg [7:0] head [0:15];
    initial begin
        head[0]  = "T"; head[1]  = "F"; head[2]  = " "; head[3]  = "c";
        head[4]  = "a"; head[5]  = "r"; head[6]  = "d"; head[7]  = " ";
        head[8]  = "b"; head[9]  = "l"; head[10] = "o"; head[11] = "c";
        head[12] = "k"; head[13] = " "; head[14] = "0"; head[15] = "!";
        miso = 1'b1;
    end
    function [7:0] blk(input integer i);
        blk = (i < 16) ? head[i] : (i == 510) ? 8'h55 : (i == 511) ? 8'hAA : 8'h00;
    endfunction

    function [7:0] crc7(input [39:0] d);       // 多項式 x^7 + x^3 + 1。最後に 1 を足して 8 ビットにする
        integer   i;
        reg [6:0] c;
        reg       fb;
        begin
            c = 7'd0;
            for (i = 39; i >= 0; i = i - 1) begin
                fb = c[6] ^ d[i];
                c  = {c[5:0], 1'b0};
                if (fb) c = c ^ 7'h09;
            end
            crc7 = {c, 1'b1};
        end
    endfunction

    integer    init_clk = 0;      // CS = 1 の間にもらったクロック
    reg        ready    = 1'b0;   // 74 クロック以上もらった
    reg        idle     = 1'b1;   // 初期化の途中 (R1 の最下位ビット)
    reg        acmd     = 1'b0;   // 直前が CMD55
    integer    n41      = 0;
    integer    ncmd     = 0, ncrc_err = 0, nclk_busy_max = 0;

    reg [7:0]  in_sh;
    integer    nbit = 0;
    reg [47:0] cmd;
    integer    ncb  = 0;          // 命令の何バイト目まで受けたか (0 = 命令の外)
    reg [7:0]  resp [0:527];      // 返すバイトの列
    integer    rlen = 0, rptr = 0;
    reg [7:0]  out_sh;
    integer    i;

    task automatic answer;
        reg [5:0] idx;
        reg [7:0] r1;
        begin
            idx  = cmd[45:40];
            ncmd = ncmd + 1;
            rptr = 0;
            resp[0] = 8'hFF;                      // 答えの前に 1 バイトあける
            r1 = {7'd0, idle};
            rlen = 2;
            if (crc7(cmd[47:8]) != cmd[7:0]) begin
                ncrc_err = ncrc_err + 1;
                r1 = 8'h09;
            end else if (idx == 6'd0) begin
                idle = 1'b1; n41 = 0; r1 = 8'h01;
            end else if (idx == 6'd8) begin
                if (V1 != 0) r1 = 8'h05;
                else begin
                    resp[2] = 8'h00; resp[3] = 8'h00; resp[4] = {4'h0, cmd[19:16]}; resp[5] = cmd[15:8];
                    rlen = 6;
                end
            end else if (idx == 6'd55) begin
                acmd = 1'b1;
            end else if (idx == 6'd41 && acmd) begin
                if (cmd[38]) begin                // HCS = 1 のときだけ初期化が進む
                    if (n41 >= BUSY_N) idle = 1'b0;
                    n41 = n41 + 1;
                end
                r1 = {7'd0, idle};
            end else if (idx == 6'd58) begin
                resp[2] = idle ? 8'h00 : 8'hC0;   // 初期化が済んだ・大容量 (CCS = 1)
                resp[3] = 8'hFF; resp[4] = 8'h80; resp[5] = 8'h00;
                rlen = 6;
            end else if (idx == 6'd17 && !idle) begin
                resp[2] = 8'hFF; resp[3] = 8'hFF; resp[4] = 8'hFE;
                for (i = 0; i < 512; i = i + 1) resp[5 + i] = blk(i);
                resp[517] = 8'h12; resp[518] = 8'h34;
                rlen = 519;
            end else
                r1 = {5'd0, 1'b1, 1'b0, idle};    // 知らない命令
            if (idx != 6'd55) acmd = 1'b0;
            resp[1] = r1;
        end
    endtask

    always @(posedge sck) begin
        if (cs_n) begin
            init_clk = init_clk + 1;
            if (init_clk >= 74) ready = 1'b1;
        end else begin
            in_sh = {in_sh[6:0], mosi};
            nbit  = nbit + 1;
            if (nbit == 8) begin
                nbit = 0;
                if (ncb == 0 && in_sh[7:6] == 2'b01 && rptr >= rlen) begin
                    cmd = {in_sh, 40'd0};
                    ncb = 1;
                end else if (ncb != 0) begin
                    cmd[47 - 8 * ncb -: 8] = in_sh;
                    ncb = ncb + 1;
                    if (ncb == 6) begin
                        ncb = 0;
                        if (ready) answer;
                    end
                end
            end
        end
    end
    always @(negedge cs_n) begin
        nbit   = 0;
        out_sh = 8'hFF;
    end
    always @(posedge cs_n) miso = 1'b1;

    // 次に出すバイトを、バイトの境目の立ち下がりで決める
    always @(negedge sck) if (!cs_n) begin
        if (nbit == 0) begin
            if (rptr < rlen && ncb == 0) begin
                out_sh = resp[rptr];
                rptr   = rptr + 1;
            end else
                out_sh = 8'hFF;
        end
        miso   = out_sh[7];
        out_sh = {out_sh[6:0], 1'b1};
    end
endmodule
