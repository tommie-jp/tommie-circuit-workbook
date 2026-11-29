`timescale 1us / 1ns
// "123456789" の 9 バイトを、1 ビットずつ (crc8_serial) と 1 バイトずつ (crc8_byte) で計算し、CRC-8/SMBUS の確かめの値 0xF4 と比べる。
// CRC を後ろに付けた 10 バイトをもう一度通すと 0 になるか。80 ビットのうち 1〜3 ビットを反転したとき、何通り見逃すか
module tb_crc8;
    reg clk = 1'b0;
    always #5 clk = ~clk;                         // 立ち上がりは 5, 15, 25, ... us
    reg clr = 1'b1, en = 1'b0, din = 1'b0;
    reg [7:0] d = 8'h00;
    reg ben = 1'b0;
    wire [7:0] crc_s, crc_b;
    crc8_serial us (.clk(clk), .clr(clr), .en(en), .din(din), .crc(crc_s));
    crc8_byte   ub (.clk(clk), .clr(clr), .en(ben), .d(d), .crc(crc_b));

    reg [7:0] msg [0:9];
    integer i, k, nclk = 0;

    // テストベンチの側の同じ計算 (誤りの数え上げに使う)
    function [7:0] crc_of(input [79:0] w, input integer nbits);
        integer j;
        reg [7:0] c;
        reg f;
        begin
            c = 8'h00;
            for (j = nbits - 1; j >= 0; j = j - 1) begin
                f = w[j] ^ c[7];
                c = {c[6:0], 1'b0} ^ (f ? 8'h07 : 8'h00);
            end
            crc_of = c;
        end
    endfunction

    // 最初の 1 バイト ('1' = 0x31) の 8 クロックの変わり目
    always @(posedge clk) if (en && nclk < 9) begin
        #1 $display("  edge t=%0t din=%b crc=0x%02h", $time, din, crc_s);
        nclk = nclk + 1;
    end

    reg [79:0] cw;
    integer a, b, c3, miss1 = 0, miss2 = 0, miss3 = 0, n3 = 0;
    initial begin
        msg[0] = "1"; msg[1] = "2"; msg[2] = "3"; msg[3] = "4"; msg[4] = "5";
        msg[5] = "6"; msg[6] = "7"; msg[7] = "8"; msg[8] = "9";
        #12 clr = 1'b0;
        // 1 ビットずつ (上位ビットから)。en と din は立ち上がりの 2 us 前に変える
        for (i = 0; i < 9; i = i + 1)
            for (k = 7; k >= 0; k = k - 1) begin
                @(negedge clk); #3; en = 1'b1; din = msg[i][k];
            end
        @(negedge clk); #3; en = 1'b0;
        // 1 バイトずつ
        for (i = 0; i < 9; i = i + 1) begin
            @(negedge clk); #3; ben = 1'b1; d = msg[i];
        end
        @(negedge clk); #3; ben = 1'b0;
        @(negedge clk);
        $display("\"123456789\": 1 ビットずつ 0x%02h (72 クロック)、1 バイトずつ 0x%02h (9 クロック)", crc_s, crc_b);
        msg[9] = crc_b;
        // CRC を付けた 10 バイトをもう一度
        @(negedge clk); #3; clr = 1'b1; @(negedge clk); #3; clr = 1'b0;
        for (i = 0; i < 10; i = i + 1) begin
            @(negedge clk); #3; ben = 1'b1; d = msg[i];
        end
        @(negedge clk); #3; ben = 1'b0;
        @(negedge clk);
        $display("CRC を付けた 10 バイトの CRC: 0x%02h", crc_b);
        // 誤りの数え上げ (10 バイト = 80 ビットの符号語)
        for (i = 0; i < 10; i = i + 1) cw[79 - 8 * i -: 8] = msg[i];
        for (a = 0; a < 80; a = a + 1) begin
            if (crc_of(cw ^ (80'd1 << a), 80) == 8'h00) miss1 = miss1 + 1;
            for (b = a + 1; b < 80; b = b + 1) begin
                if (crc_of(cw ^ (80'd1 << a) ^ (80'd1 << b), 80) == 8'h00) miss2 = miss2 + 1;
                for (c3 = b + 1; c3 < 80; c3 = c3 + 1) begin
                    n3 = n3 + 1;
                    if (crc_of(cw ^ (80'd1 << a) ^ (80'd1 << b) ^ (80'd1 << c3), 80) == 8'h00) miss3 = miss3 + 1;
                end
            end
        end
        $display("80 ビットの反転: 1 ビット 80 通り中 見逃し %0d、2 ビット 3160 通り中 %0d、3 ビット %0d 通り中 %0d", miss1, miss2, n3, miss3);
        $finish;
    end
endmodule
