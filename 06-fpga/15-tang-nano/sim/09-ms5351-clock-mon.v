// MS5351 の 3 本の出力を確かめる回路。それぞれを、ボードの LED (2 の 25 乗で分周。目で数える) と
// ヘッダのピン (64 分周。AD3 のオシロで読む) へ出し、周波数を数えて 3 秒に 1 回ボードの USB シリアルへ送る。
// 4 個めの LED は、比べる相手にする 27 MHz の水晶
module top_mon #(
    parameter W     = 25,              // LED の分周のビット数 (25 なら 50 MHz で 0.67 秒に 1 回点く)
    parameter GATE  = 27_000_000,      // 数える窓のクロック数 (27 MHz で 1 秒。数えた値がそのまま Hz)
    parameter EVERY = 3                // 何回数えるごとに 1 行送るか (3 なら 3 秒に 1 回)
) (
    input        clk,                  // 4 番ピン。ボードの 27 MHz の水晶
    input        clk0,                 // 10 番ピン。MS5351 の CLK0
    input        clk1,                 // 11 番ピン。MS5351 の CLK1
    input        clk2,                 // 13 番ピン。MS5351 の CLK2
    output       mon0,                 // 73 番ピン (ヘッダの並び 01)。CLK0 ÷ 64
    output       mon1,                 // 74 番ピン (ヘッダの並び 02)。CLK1 ÷ 64
    output       mon2,                 // 75 番ピン (ヘッダの並び 03)。CLK2 ÷ 64
    output [3:0] led_n,                // 15〜18 番ピン。ボードの LED (0 で点く)。CLK0・CLK1・CLK2・27 MHz
    output       txd                   // 69 番ピン。FPGA → PC (ボードの USB シリアル)
);
    wire [3:0] led;
    wire       unused;                 // 27 MHz の 64 分周は使わない

    divmon #(.W(W)) u0 (.clk(clk0), .q64(mon0),   .slow(led[0]));
    divmon #(.W(W)) u1 (.clk(clk1), .q64(mon1),   .slow(led[1]));
    divmon #(.W(W)) u2 (.clk(clk2), .q64(mon2),   .slow(led[2]));
    divmon #(.W(W)) u3 (.clk(clk),  .q64(unused), .slow(led[3]));
    assign led_n = ~led;

    // 書き込んだ直後の 8 クロックだけリセットする
    reg [3:0] por;
    initial por = 4'd0;
    wire rst = ~por[3];
    always @(posedge clk) if (rst) por <= por + 1'b1;

    // 3 本を同じ窓で数える。valid は 3 本とも同じクロックで 1 になるので、CLK0 のものだけ使う
    wire [95:0] values;
    wire        valid, unused1, unused2;
    fcount #(.GATE(GATE)) f0 (.clk(clk), .rst(rst), .clk_x(clk0), .value(values[31:0]),  .valid(valid));
    fcount #(.GATE(GATE)) f1 (.clk(clk), .rst(rst), .clk_x(clk1), .value(values[63:32]), .valid(unused1));
    fcount #(.GATE(GATE)) f2 (.clk(clk), .rst(rst), .clk_x(clk2), .value(values[95:64]), .valid(unused2));

    reg [7:0] cnt;
    wire      hit = valid && (cnt == EVERY[7:0] - 8'd1);
    always @(posedge clk)
        if (rst)        cnt <= 8'd0;
        else if (valid) cnt <= hit ? 8'd0 : cnt + 8'd1;

    mon_tx u_tx (.clk(clk), .rst(rst), .values(values), .start(hit), .txd(txd));
endmodule

// W ビットのカウンタ。ビット 5 は 64 分周、一番上のビットは 2 の W 乗の分周で、どちらも H と L が同じ長さの方形波になる
module divmon #(
    parameter W = 25
) (
    input  clk,
    output q64,
    output slow
);
    reg [W-1:0] cnt;
    initial cnt = {W{1'b0}};
    always @(posedge clk) cnt <= cnt + 1'b1;
    assign q64  = cnt[5];
    assign slow = cnt[W-1];
endmodule
