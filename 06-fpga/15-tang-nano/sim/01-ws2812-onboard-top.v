// Tang Nano 20K の最上位。ボードの WS2812 (79 番ピン) の色を、赤 → 黄 → 緑 → 水色 → 青 → 紫 → 赤となめらかに回す。
// 送るのは 7-12 の ws2812_tx (変えていない)。色は 6 つの区間 (seg) と、区間の中の 31 段 (lvl) で決める
module top #(
    parameter STEP = 435_484           // 1 段のクロック数 (27 MHz で 16.129 ms。6 × 31 段で 3 秒)
) (
    input  clk,                        // 4 番ピン。ボードの 27 MHz
    input  rst,                        // 88 番ピン。ボタン S1 (押すと 1)
    input  hold,                       // 87 番ピン。ボタン S2 (押すと 1)。押している間は色を止める
    output din                         // 79 番ピン。ボードの WS2812 の DIN
);
    localparam integer W = $clog2(STEP);
    reg  [W-1:0] tcnt;
    reg  [2:0]   seg;                  // 0〜5。どの 2 色の間にいるか
    reg  [4:0]   lvl;                  // 0〜30。区間の中の位置
    reg          start;
    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin tcnt = {W{1'b0}}; seg = 3'd0; lvl = 5'd0; start = 1'b0; end
    wire         busy;

    // 上がる色は lvl、下がる色は 31 - lvl、止まっている色は 31 か 0 (明るさは 255 の約 1/8 まで)
    wire [7:0] up   = {3'b000, lvl};
    wire [7:0] down = {3'b000, 5'd31 - lvl};
    reg  [7:0] r, g, b;
    always @(*)
        case (seg)
            3'd0:    begin r = 8'd31; g = up;    b = 8'd0;  end   // 赤 → 黄
            3'd1:    begin r = down;  g = 8'd31; b = 8'd0;  end   // 黄 → 緑
            3'd2:    begin r = 8'd0;  g = 8'd31; b = up;    end   // 緑 → 水色
            3'd3:    begin r = 8'd0;  g = down;  b = 8'd31; end   // 水色 → 青
            3'd4:    begin r = up;    g = 8'd0;  b = 8'd31; end   // 青 → 紫
            default: begin r = 8'd31; g = 8'd0;  b = down;  end   // 紫 → 赤
        endcase

    /* verilator lint_off PINCONNECTEMPTY */
    ws2812_tx u_tx (.clk(clk), .rst(rst), .start(start), .grb({g, r, b}), .dout(din), .busy(busy), .done());
    /* verilator lint_on PINCONNECTEMPTY */

    always @(posedge clk)
        if (rst) begin
            tcnt <= {W{1'b0}}; seg <= 3'd0; lvl <= 5'd0; start <= 1'b0;
        end else begin
            start <= !busy && !start;              // 送り終えたら今の色を送り直す (約 331 µs ごと)
            if (hold)
                tcnt <= {W{1'b0}};
            else if (tcnt == STEP[W-1:0] - 1'b1) begin
                tcnt <= {W{1'b0}};
                if (lvl == 5'd30) begin            // 31 段めで次の区間へ (次の区間の 0 段めが、この区間の終わりの色)
                    lvl <= 5'd0;
                    seg <= (seg == 3'd5) ? 3'd0 : seg + 3'd1;
                end else
                    lvl <= lvl + 5'd1;
            end else
                tcnt <= tcnt + 1'b1;
        end
endmodule
