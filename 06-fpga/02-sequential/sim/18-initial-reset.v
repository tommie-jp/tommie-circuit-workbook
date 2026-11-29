// initial_reset.v — 2-18 初期値: initial とリセットの違い
// 3 つのカウンタは、どれも 1 クロックに 1 つ数える。違うのは最初の値の決め方だけ
/* verilator lint_off DECLFILENAME */

// 何も決めない
module ctr_none (
    input        clk,
    output [3:0] q
);
    reg [3:0] r;
    assign q = r;
    always @(posedge clk)
        r <= r + 4'd1;
endmodule

// 初期値だけ (FPGA に書き込んだ直後の値)
module ctr_init (
    input        clk,
    output [3:0] q
);
    reg [3:0] r;
    initial r = 4'd5;            // FPGA では書き込んだ直後の値になる
    assign q = r;
    always @(posedge clk)
        r <= r + 4'd1;
endmodule

// 同期リセット (2-3)。rst が 1 の立ち上がりで、いつでも 5 に戻る
module ctr_rst (
    input        clk,
    input        rst,
    output [3:0] q
);
    reg [3:0] r;
    assign q = r;
    always @(posedge clk)
        if (rst) r <= 4'd5;
        else     r <= r + 4'd1;
endmodule

// 初期値で作るパワーオンリセット: 書き込んだ直後から 8 クロックのあいだ rst を 1 にする
module por (
    input  clk,
    output rst
);
    reg [3:0] n;
    initial n = 4'd0;
    assign rst = ~n[3];
    always @(posedge clk)
        if (!n[3]) n <= n + 4'd1;
endmodule
