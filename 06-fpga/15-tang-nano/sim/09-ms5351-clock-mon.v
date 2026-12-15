// MS5351 の 3 本の出力を、それぞれ 64 分周してヘッダのピンへ出す。AD3 のオシロで周波数を読むための回路
module top_mon (
    input  clk0,                       // 10 番ピン。MS5351 の CLK0
    input  clk1,                       // 11 番ピン。MS5351 の CLK1
    input  clk2,                       // 13 番ピン。MS5351 の CLK2
    output mon0,                       // 73 番ピン (ヘッダの 1 番)。CLK0 ÷ 64
    output mon1,                       // 74 番ピン (ヘッダの 2 番)。CLK1 ÷ 64
    output mon2                        // 75 番ピン (ヘッダの 3 番)。CLK2 ÷ 64
);
    div64 u0 (.clk(clk0), .q(mon0));
    div64 u1 (.clk(clk1), .q(mon1));
    div64 u2 (.clk(clk2), .q(mon2));
endmodule

// 64 分周。6 ビットのカウンタの一番上のビットは、H も L も 32 クロックずつの方形波になる
module div64 (
    input  clk,
    output q
);
    reg [5:0] cnt;
    initial cnt = 6'd0;
    always @(posedge clk) cnt <= cnt + 6'd1;
    assign q = cnt[5];
endmodule
