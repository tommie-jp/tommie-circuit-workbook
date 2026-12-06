`timescale 1ns / 1ps
// 試験のためのフラッシュのモデル。0x9F (JEDEC ID) と 0x03 (読み出し) にだけ答える。
// 0xAB (パワーダウンから起こす) を受けるまでは、何にも答えない (MISO は 1 のまま)。
// 中身は 0x100000 番地から "Hello, Tang 9K!\n" の 16 字、ほかは消したままの 0xFF。
// SCK の立ち上がりで MOSI を読み、立ち下がりで MISO を変える (モード 0)
module flash_model #(
    parameter [23:0] ID = 24'h856016      // Sipeed の例のモデル P25Q32H.v と同じ値 (メーカー 0x85・種類 0x60・容量 0x16)
) (
    input      cs_n,
    input      sck,
    input      mosi,
    output reg miso
);
    reg [7:0]  text [0:15];
    initial begin
        text[0]  = "H"; text[1]  = "e"; text[2]  = "l"; text[3]  = "l";
        text[4]  = "o"; text[5]  = ","; text[6]  = " "; text[7]  = "T";
        text[8]  = "a"; text[9]  = "n"; text[10] = "g"; text[11] = " ";
        text[12] = "9"; text[13] = "K"; text[14] = "!"; text[15] = 8'h0A;
        miso = 1'b1;
    end

    function [7:0] mem(input [23:0] a);
        mem = (a >= 24'h100000 && a < 24'h100010) ? text[a[3:0]] : 8'hFF;
    endfunction

    integer    nbit;          // CS が下がってから受けたビット数
    reg [7:0]  cmd;
    reg [23:0] addr;
    reg [7:0]  in_sh;
    reg [7:0]  out_sh;
    integer    ncmdab = 0, ncmd9f = 0, ncmd03 = 0, nother = 0;
    reg        awake = 1'b0;

    always @(negedge cs_n) begin
        nbit = 0;
        cmd  = 8'h00;
    end
    always @(posedge cs_n) miso = 1'b1;

    always @(posedge sck) if (!cs_n) begin
        in_sh = {in_sh[6:0], mosi};
        nbit  = nbit + 1;
        if (nbit == 8) begin
            cmd = in_sh;
            if (cmd == 8'hAB) begin
                ncmdab = ncmdab + 1;
                awake  = 1'b1;
            end else if (!awake)   cmd = 8'h00;        // 寝ている間は読まない
            else if (cmd == 8'h9F) ncmd9f = ncmd9f + 1;
            else if (cmd == 8'h03) ncmd03 = ncmd03 + 1;
            else                   nother = nother + 1;
        end
        if (cmd == 8'h03 && (nbit == 16 || nbit == 24 || nbit == 32)) addr = {addr[15:0], in_sh};
    end

    // 次に出すバイトを、バイトの境目の立ち下がりで決める
    always @(negedge sck) if (!cs_n) begin
        if (nbit % 8 == 0) begin
            if (cmd == 8'h9F)
                case (nbit / 8)
                    1:       out_sh = ID[23:16];
                    2:       out_sh = ID[15:8];
                    3:       out_sh = ID[7:0];
                    default: out_sh = 8'hFF;
                endcase
            else if (cmd == 8'h03 && nbit >= 32) begin
                out_sh = mem(addr);
                addr   = addr + 24'd1;
            end else
                out_sh = 8'hFF;
        end
        miso   = out_sh[7];
        out_sh = {out_sh[6:0], 1'b1};
    end
endmodule
