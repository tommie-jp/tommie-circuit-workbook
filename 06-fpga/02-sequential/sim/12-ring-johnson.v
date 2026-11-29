// ring_johnson.v — 2-12 リングカウンタとジョンソンカウンタ
// load と d は試験のための入口。電源投入やノイズで、使わない状態に入ったところを真似る。
/* verilator lint_off DECLFILENAME */

// リングカウンタ: 1 が 1 つだけ回る (4 個の FF で 4 状態)
module ring4 (
    input        clk,
    input        rst,
    input        load,
    input  [3:0] d,
    output [3:0] q
);
    reg [3:0] r;

    assign q = r;

    always @(posedge clk)
        if (rst)       r <= 4'b0001;            // 1 を 1 つだけ置いて始める
        else if (load) r <= d;
        else           r <= {r[2:0], r[3]};     // 最上位を最下位へ戻す
endmodule

// 自分で戻るリングカウンタ: 下の 3 ビットが全部 0 のときだけ 1 を入れる
module ring4_fix (
    input        clk,
    input        rst,
    input        load,
    input  [3:0] d,
    output [3:0] q
);
    reg [3:0] r;

    assign q = r;

    always @(posedge clk)
        if (rst)       r <= 4'b0001;
        else if (load) r <= d;
        else           r <= {r[2:0], (r[2:0] == 3'b000)};
endmodule

// ジョンソンカウンタ: 最上位を反転して戻す (4 個の FF で 8 状態)
module johnson4 (
    input        clk,
    input        rst,
    input        load,
    input  [3:0] d,
    output [3:0] q,
    output [7:0] s      // s[k] = 状態 k (2 入力の AND で読む)
);
    reg [3:0] r;

    assign q = r;

    always @(posedge clk)
        if (rst)       r <= 4'b0000;
        else if (load) r <= d;
        else           r <= {r[2:0], ~r[3]};

    assign s[0] = ~r[3] & ~r[0];   // 0000
    assign s[1] =  r[0] & ~r[1];   // 0001
    assign s[2] =  r[1] & ~r[2];   // 0011
    assign s[3] =  r[2] & ~r[3];   // 0111
    assign s[4] =  r[3] &  r[0];   // 1111
    assign s[5] =  r[1] & ~r[0];   // 1110
    assign s[6] =  r[2] & ~r[1];   // 1100
    assign s[7] =  r[3] & ~r[2];   // 1000
endmodule
