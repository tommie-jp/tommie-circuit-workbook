// CRC-8 (生成多項式 x^8 + x^2 + x + 1 = 0x07、初期値 0、上位ビットから。CRC-8/SMBUS と同じ)。
// 1 クロックに 1 ビット: フリップフロップ 8 個と XOR 3 個のシフトレジスタ (LFSR)
module crc8_serial (
    input            clk,
    input            clr,        // 1 のとき crc を 0 にする
    input            en,         // 1 のとき din を 1 ビット取り込む
    input            din,
    output reg [7:0] crc
);
    wire fb = din ^ crc[7];                          // 入ってきたビットと、はみ出すビット
    always @(posedge clk)
        if (clr)     crc <= 8'h00;
        else if (en) crc <= {crc[6:1], crc[0] ^ fb, fb} ^ {5'b0, fb, 2'b0};
endmodule

// 1 クロックに 1 バイト: 上の 1 ビットの式を 8 回並べた組み合わせ回路
module crc8_byte (
    input            clk,
    input            clr,
    input            en,
    input      [7:0] d,
    output reg [7:0] crc
);
    function [7:0] step(input [7:0] c, input b);
        reg f;
        begin
            f    = b ^ c[7];
            step = {c[6:0], 1'b0} ^ (f ? 8'h07 : 8'h00);
        end
    endfunction
    function [7:0] next(input [7:0] c, input [7:0] x);
        integer k;
        begin
            next = c;
            for (k = 7; k >= 0; k = k - 1) next = step(next, x[k]);   // 上位ビットから
        end
    endfunction
    always @(posedge clk)
        if (clr)     crc <= 8'h00;
        else if (en) crc <= next(crc, d);
endmodule
