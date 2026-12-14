// Tang Nano 20K が届いたときの自己テスト。ボードの LED 6 個を 0.5 秒ごとに 1 個ずつ順に点け、ボタン 2 個で全点灯・全消灯にする
module top #(
    parameter STEP = 13_500_000        // 1 個を点けておくクロック数 (27 MHz で 0.5 s。6 個で 1 周 3 s)
) (
    input        clk,                  // 4 番ピン。ボードの 27 MHz
    input        s1,                   // 88 番ピン。ボタン S1 (押すと 1)。押している間は 6 個とも点く
    input        s2,                   // 87 番ピン。ボタン S2 (押すと 1)。押している間は 6 個とも消える
    output [5:0] led_n                 // 15〜20 番ピン。ボードの LED (0 で点く)
);
    localparam integer W = $clog2(STEP);
    reg [W-1:0] cnt;
    reg [2:0]   pos;                   // 0〜5。今どの LED を点けるか

    initial begin                      // リセットは置かない。書き込んだ直後の値をここで決める
        cnt = {W{1'b0}};
        pos = 3'd0;
    end

    always @(posedge clk)
        if (cnt == STEP[W-1:0] - 1'b1) begin
            cnt <= {W{1'b0}};
            pos <= (pos >= 3'd5) ? 3'd0 : pos + 3'd1;   // 6・7 から始まっても 0 に戻る
        end else
            cnt <= cnt + 1'b1;

    wire [5:0] walk = 6'b000001 << pos;                  // 1 個だけ 1
    wire [5:0] led  = s1 ? 6'b111111 : s2 ? 6'b000000 : walk;

    assign led_n = ~led;
endmodule
