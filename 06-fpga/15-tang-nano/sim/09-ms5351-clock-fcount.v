// 周波数カウンタ。基準のクロック clk で GATE クロックぶんの窓 (ゲート) を作り、その間に測る側のクロック clk_x が
// 何回立ち上がったかを数える。2 つのクロックは無関係なので、またぐ信号は 1 ビットの「反転」だけにして 2 段で受ける (9-7)。
// 数えた値 (多ビット) は、変わってから十分あとで読む (9-8 のグレイコードを使わずに済む形)
module fcount #(
    parameter GATE = 27_000_000        // ゲートのクロック数 (27 MHz で 1 秒。数えた値がそのまま Hz)
) (
    input             clk,             // 基準。ボードの 27 MHz
    input             rst,
    input             clk_x,           // 測る側
    output reg [31:0] value,           // 直前のゲートで数えた数
    output reg        valid            // value を更新したクロックだけ 1 (ゲートごとに 1 回)
);
    localparam integer W = $clog2(GATE);

    // --- 基準の側: GATE クロックごとに gate_tgl を反転する ---
    reg [W-1:0] gcnt;
    reg         gate_tgl;
    wire        tick = (gcnt == GATE[W-1:0] - 1'b1);
    always @(posedge clk)
        if (rst) begin
            gcnt <= {W{1'b0}}; gate_tgl <= 1'b0;
        end else if (tick) begin
            gcnt <= {W{1'b0}}; gate_tgl <= ~gate_tgl;
        end else
            gcnt <= gcnt + 1'b1;

    // --- 測る側: gate_tgl を 2 段で受け、変わり目で数を控えて数え直す ---
    reg [2:0]  gx;                     // gx[1] が 2 段めの出力、gx[2] は 1 クロック前の値
    reg [31:0] xcnt, xlatch;
    reg        done_tgl;
    initial begin gx = 3'b000; xcnt = 32'd0; xlatch = 32'd0; done_tgl = 1'b0; end
    always @(posedge clk_x) begin
        gx <= {gx[1:0], gate_tgl};
        if (gx[2] != gx[1]) begin      // ゲートの境目
            xlatch   <= xcnt;
            xcnt     <= 32'd1;         // 境目のクロックを次のゲートの 1 回めに数える
            done_tgl <= ~done_tgl;
        end else
            xcnt <= xcnt + 32'd1;
    end

    // --- 基準の側へ戻す: done_tgl を 2 段で受ける。xlatch は次の境目 (1 ゲート後) まで動かない ---
    reg [2:0] dx;
    reg       fresh;                   // このゲートの間に測る側から答えが来た
    always @(posedge clk)
        if (rst) begin
            dx <= 3'b000; fresh <= 1'b0; value <= 32'd0; valid <= 1'b0;
        end else begin
            dx    <= {dx[1:0], done_tgl};
            valid <= 1'b0;
            if (dx[2] != dx[1]) begin
                value <= xlatch;
                fresh <= 1'b1;
            end
            // ゲートの真ん中で報告する。答えが来ていなければ clk_x は止まっているので 0 にする
            if (gcnt == GATE[W-1:0] / 2) begin
                if (!fresh) value <= 32'd0;
                valid <= 1'b1;
                fresh <= 1'b0;
            end
        end
endmodule
