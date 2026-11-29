// 時報の状態遷移 (05-etc 2-4 の設計を Verilog に移した物)。
// 1 kHz のクロックを 125 で割った 8 Hz の刻み (tick) で、2-4 の 8 Hz クロックの回路と同じに動く
module time_signal #(
    parameter DIV = 125                // 1 kHz ÷ 125 = 8 Hz
) (
    input        clk,                  // 1 kHz (5-7 で固定)
    input        rst,
    input        t440,                 // 440 Hz を聞いている間 1 (外から。クロックと関係なく変わる)
    input        t880,                 // 880 Hz を聞いている間 1
    output       out,                  // 正時パルス (0.125 s)
    output [1:0] state,                // ST (S0〜S3)
    output [3:0] timer                 // 間隔タイマ TM
);
    reg [6:0] div;
    wire      tick = (div == DIV - 1);
    always @(posedge clk)
        if (rst || tick) div <= 7'd0;
        else             div <= div + 7'd1;

    // 同期とエッジ検出: 8 Hz で標本化し、もう 1 段遅らせて立ち上がりだけを 1 刻みのパルスにする
    reg a1, a2, b1, b2;
    always @(posedge clk)
        if (rst)       {a1, a2, b1, b2} <= 4'b0000;
        else if (tick) {a1, a2, b1, b2} <= {t440, a1, t880, b1};
    wire e440 = a1 & ~a2;
    wire e880 = b1 & ~b2;

    // 間隔タイマ: E440 で 2 を読み込み、そうでなければ数える (4 ビットで回る)
    reg  [3:0] tm;
    wire       w  = (tm >= 4'd8) && (tm <= 4'd10);   // 窓: 前の E440 から 7〜9 刻み
    wire       to = (tm == 4'd11);                   // 時間切れ: 10 刻み以上
    always @(posedge clk)
        if (rst)       tm <= 4'd0;
        else if (tick) tm <= e440 ? 4'd2 : tm + 4'd1;

    // 状態 ST: 予報音を何回聞いたか
    localparam [1:0] S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;
    reg [1:0] st, next;
    always @(*) begin
        next = st;
        if (e440)
            case (st)
                S1, S2:  next = w ? st + 2'd1 : S1;   // 窓のうちなら進む、窓の外なら数え直す
                S3:      next = S0;                   // 4 回目の 440 Hz は順番に無い
                default: next = S1;                   // S0
            endcase
        else if (e880 || to)
            next = S0;                                // 正時 (S3 で窓のうち) でも、そうでなくても待機へ
    end
    always @(posedge clk)
        if (rst)       st <= S0;
        else if (tick) st <= next;

    assign out   = (st == S3) && e880 && w;
    assign state = st;
    assign timer = tm;
endmodule
