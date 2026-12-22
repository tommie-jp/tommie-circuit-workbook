// 8-29: ボードの RGB LED (WS2812) を、出す音の大きさのレベルメーターにする (デジタルのピークメーター)。
// 1 個の LED なので、色と明るさで大きさを見せる。緑の範囲では明るさ、-18 dBFS あたりから黄、-6 dBFS より上は赤。
// 8-29 からあとの音の出る題 (8-30・8-33〜8-40・15-10) が、I2S へ出す標本 (sample) と標本の合図 (tick) をつなぐ。
//   - ピークは、上がるときはすぐ追い、下がるときは PPM と同じく 20 dB を約 1.5 秒で落とす
//     (1 標本ごとに 1/32768 ずつ減らす。時定数 0.70 秒 = 12.4 dB/秒。振幅を一定の割合で減らすと、dB では一定の速さで下がる)
//   - ピークを、2 進の桁 (4 ビット) とその下の 3 ビットで約 0.75 dB 刻みの番号 (0〜127) にし、色の表 (29-level-meter.py が書く) を引く
//   - 送るのは 7-12 の ws2812_tx (変えていない)。送り終えたら今の色を送り直す (約 331 µs ごと)
module level_meter #(
    parameter TABLE = "29-level-meter.hex"     // 色の表 (128 語。1 語 = {赤, 緑})
) (
    input               clk,
    input               tick,                  // 標本の合図 (i2s_tx の tick)
    input signed [15:0] sample,                // I2S へ出す標本
    output              rgb                    // ボードの WS2812 の DIN (79 番ピン)
);
    wire [15:0] mag = sample[15] ? 16'(-sample) : sample;   // |標本| (-32768 は 32768)
    reg  [31:0] lvl;                       // ピーク × 65536 (下の 16 ビットで、小さい値でもゆっくり減らす)
    initial lvl = 32'd0;
    always @(posedge clk) if (tick) lvl <= ({mag, 16'd0} > lvl) ? {mag, 16'd0} : lvl - (lvl >> 15);
    wire [15:0] lv = lvl[31:16];
    function [6:0] meter_idx(input [15:0] x);   // {一番上の 1 の位置, その下の 3 ビット}。0 は 0
        integer b;
        /* verilator lint_off UNUSEDSIGNAL */   // 使うのは 14〜12 ビットめだけ
        reg [15:0] y;
        /* verilator lint_on UNUSEDSIGNAL */
        begin
            meter_idx = 7'd0;
            for (b = 1; b < 16; b = b + 1)
                if (x[b]) begin
                    y = x << (15 - b);         // 一番上の 1 を 15 ビットめに寄せる
                    meter_idx = {4'(b), y[14:12]};
                end
        end
    endfunction
    reg [15:0] meter [0:127];              // {赤, 緑}
    initial $readmemh(TABLE, meter);
    wire [6:0] midx = meter_idx(lv);
    wire [7:0] red   = meter[midx][15:8];
    wire [7:0] green = meter[midx][7:0];
    wire       rbusy;
    reg        rstart;
    initial rstart = 1'b0;
    always @(posedge clk) rstart <= !rbusy && !rstart;
    /* verilator lint_off PINCONNECTEMPTY */
    ws2812_tx u_rgb (.clk(clk), .rst(1'b0), .start(rstart), .grb({green, red, 8'd0}), .dout(rgb), .busy(rbusy), .done());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
