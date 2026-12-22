`timescale 1ps / 1fs
// top の I2S を受け手 (MAX98357A) と同じ読み方で読み、音の出ている区間 (0 でない値が続く間) を 1 行ずつ表示する。
// 0〜0.7 秒は何も押さない (起動のピピピ)、0.8〜1.0 秒は S1、1.1 秒から 10 ms だけ S2 (ピピピのやり直し)
module tb_button;
    reg clk = 1'b0;
    always #18518.519 clk = ~clk;             // 27 MHz
    reg s1 = 1'b0, s2 = 1'b0;
    wire pa_en, bclk, lrclk, din;
    wire [5:0] led_n;
    wire       rgb;
    top dut (.clk(clk), .s1(s1), .s2(s2), .pa_en(pa_en), .bclk(bclk), .lrclk(lrclk), .din(din), .led_n(led_n), .rgb(rgb));

    // RGB LED (8-29 のレベルメーター): 色ごとの標本の数 (消・緑・黄系・赤)、色の表の番号の最大、WS2812 へ送ったビットの 1 の数
    integer    nrgb = 0;
    always @(posedge rgb) nrgb = nrgb + 1;
    integer    nband [0:3];
    integer    mmax = 0;
    initial for (int i = 0; i < 4; i = i + 1) nband[i] = 0;
    wire [1:0] band = (dut.u_meter.red == 8'd0) ? ((dut.u_meter.green == 8'd0) ? 2'd0 : 2'd1)
                                                 : ((dut.u_meter.green == 8'd0) ? 2'd3 : 2'd2);
    always @(posedge clk) if (dut.tick) begin
        nband[band] = nband[band] + 1;
        if (dut.u_meter.midx > mmax) mmax = dut.u_meter.midx;
    end

    // 受け手: LRCLK が変わった次の立ち上がりから 16 ビット
    reg               lr_d = 1'b0;
    integer           nb = 99;
    reg        [15:0] w = 16'd0;
    reg signed [15:0] lv = 0, prev = 0;
    integer           nframe = 0, ndiff = 0, nodd = 0, nup = 0, nseg = 0;
    realtime          t_on = 0, t_up0 = 0, t_up1 = 0;
    reg               on = 1'b0;

    always @(posedge bclk) begin
        if (lrclk != lr_d) begin
            if (nb == 15) begin
                w = {w[14:0], din};
                if (!lr_d) lv = w;
                else begin                    // 右を読み終えた。1 フレーム
                    nframe = nframe + 1;
                    if (nframe > 1 && $signed(w) != lv) ndiff = ndiff + 1;
                    if (lv != 0 && lv != 2048 && lv != -2048) nodd = nodd + 1;
                    if (!on && lv != 0) begin        // 鳴り始め
                        on = 1'b1; t_on = $realtime; nup = 0;
                    end else if (on && lv == 0) begin // 鳴り終わり
                        on = 1'b0; nseg = nseg + 1;
                        $display("鳴った区間 %0d: %8.4f〜%8.4f 秒 (長さ %6.4f 秒)、周波数 %7.1f Hz",
                                 nseg, t_on / 1e12, $realtime / 1e12, ($realtime - t_on) / 1e12,
                                 (nup > 1) ? (nup - 1) * 1.0e12 / (t_up1 - t_up0) : 0.0);
                    end
                    if (prev < 0 && lv > 0) begin
                        if (nup == 0) t_up0 = $realtime;
                        t_up1 = $realtime;
                        nup = nup + 1;
                    end
                    prev = lv;
                end
            end
            lr_d = lrclk;
            nb = 0;
        end else if (nb < 16) begin
            w = {w[14:0], din};
            nb = nb + 1;
        end
    end

    // LED: LED0 (点滅) と LED2 が点いた・消えた時刻、ほかの LED が点いていないか
    integer  nled_other = 0;
    reg      led2_d = 1'b1, led0_d = 1'b0;
    always @(posedge clk) begin
        if (led_n[0] != led0_d) begin
            if (led_n[0]) $display("  LED0 が消えた %8.4f 秒", $realtime / 1e12);
            else          $display("  LED0 が点いた %8.4f 秒", $realtime / 1e12);
            led0_d = led_n[0];
        end
        if (led_n[1] == 1'b0 || led_n[5:3] != 3'b111) nled_other = nled_other + 1;
        if (led_n[2] != led2_d) begin
            if (led_n[2]) $display("  LED2 が消えた %8.4f 秒", $realtime / 1e12);
            else          $display("  LED2 が点いた %8.4f 秒", $realtime / 1e12);
            led2_d = led_n[2];
        end
    end

    initial begin
        #800e9  s1 = 1'b1;                    // 0.8 秒
        #200e9  s1 = 1'b0;                    // 1.0 秒
        #100e9  s2 = 1'b1;                    // 1.1 秒
        #10e9   s2 = 1'b0;                    // 1.11 秒
        #690e9;                               // 1.8 秒
        $display("フレーム %0d、左右の違い %0d、±2048 と 0 でない値 %0d、ほかの LED が点いたクロック %0d、pa_en = %b",
                 nframe, ndiff, nodd, nled_other, pa_en);
        $display("RGB LED の色の標本 (消・緑・黄系・赤): %0d %0d %0d %0d、色の表の番号の最大 %0d、WS2812 へ送ったビットの 1 は %0d 回",
                 nband[0], nband[1], nband[2], nband[3], mmax, nrgb);
        $finish;
    end
endmodule
