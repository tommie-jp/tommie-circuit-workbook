`timescale 1ps / 1fs
// top の I2S を受け手と同じ読み方で読む: BCLK の立ち上がりで DIN を読み、LRCLK が変わった次のビットを最上位として 16 ビット。
// BCLK と LRCLK の周期、左右が同じ値か、値の範囲、正弦波の周波数 (下から上へ 0 を横切る間隔の平均) を表示する。
// 0〜2 ms は離したまま、2〜32 ms は S2 (1 kHz)、34〜84 ms は S1 (440 Hz)
module tb_i2s;
    reg clk = 1'b0;
    always #18518.519 clk = ~clk;             // 27 MHz
    reg s1 = 1'b0, s2 = 1'b0;
    wire pa_en, bclk, lrclk, din;
    wire rgb;
    top dut (.clk(clk), .s1(s1), .s2(s2), .pa_en(pa_en), .bclk(bclk), .lrclk(lrclk), .din(din), .rgb(rgb));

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

    // BCLK と LRCLK の周期
    realtime tb_prev = -1, tl_prev = -1;
    real bmin = 1e18, bmax = 0, lmin = 1e18, lmax = 0, bhigh_min = 1e18, bhigh_max = 0;
    realtime tb_rise = 0;
    always @(posedge bclk) begin
        if (tb_prev >= 0) begin
            if ($realtime - tb_prev < bmin) bmin = $realtime - tb_prev;
            if ($realtime - tb_prev > bmax) bmax = $realtime - tb_prev;
        end
        tb_prev = $realtime; tb_rise = $realtime;
    end
    always @(negedge bclk) if (tb_rise > 0) begin
        if ($realtime - tb_rise < bhigh_min) bhigh_min = $realtime - tb_rise;
        if ($realtime - tb_rise > bhigh_max) bhigh_max = $realtime - tb_rise;
    end
    always @(negedge lrclk) begin
        if (tl_prev >= 0) begin
            if ($realtime - tl_prev < lmin) lmin = $realtime - tl_prev;
            if ($realtime - tl_prev > lmax) lmax = $realtime - tl_prev;
        end
        tl_prev = $realtime;
    end

    // 受け手: LRCLK が変わった次の立ち上がりから 16 ビット
    reg        lr_d = 1'b0;
    integer    nb = 99;
    reg [15:0] w = 16'd0;
    reg signed [15:0] lv = 0, rv = 0, prev = 0;
    integer    nframe = 0, ndiff = 0, vmin = 99999, vmax = -99999, ncross = 0, nprint = 0, nmute_bad = 0;
    realtime   t_first = 0, t_last = 0, t_cross;
    real       f;
    integer    seg = 0;                       // 0 = 離している、1 = S2、2 = S1

    task report(input [8*6-1:0] name);
        begin
            f = (ncross > 1) ? (ncross - 1) * 1.0e12 / (t_last - t_first) : 0.0;
            $display("%s: フレーム %0d、左右の違い %0d、値 %0d〜%0d、0 を上へ横切った回数 %0d、周波数 %0.2f Hz",
                     name, nframe, ndiff, vmin, vmax, ncross, f);
            nframe = 0; ndiff = 0; vmin = 99999; vmax = -99999; ncross = 0; nprint = 0;
        end
    endtask

    // 1 語を読み終えた。ch = 0 が左、1 が右。右を読み終えたら 1 フレーム
    task word_done(input ch);
        begin
            if (!ch) lv = w;
            else begin
                rv = w;
                nframe = nframe + 1;
                if (lv !== rv) ndiff = ndiff + 1;
                if (lv < vmin) vmin = lv;
                if (lv > vmax) vmax = lv;
                if (seg == 0 && (lv != 0 || pa_en)) nmute_bad = nmute_bad + 1;
                if (seg == 1 && nprint < 8 && lv != 0) begin
                    $display("  標本 %0d: %0d", nprint, lv); nprint = nprint + 1;
                end
                // 直線で間を埋めて、0 を上へ横切った時刻を求める
                if (prev < 0 && lv >= 0) begin
                    t_cross = $realtime - (1.0e12 / 46875.0) * lv / (lv - prev);
                    if (ncross == 0) t_first = t_cross;
                    t_last = t_cross;
                    ncross = ncross + 1;
                end
                prev = lv;
            end
        end
    endtask

    // 16 ビットめ (最下位) は、LRCLK が次のチャンネルに変わったあとの最初の立ち上がりで読む (1 ビット遅れの決まり)
    always @(posedge bclk) begin
        if (lrclk != lr_d) begin
            if (nb == 15) begin
                w = {w[14:0], din};
                word_done(lr_d);
            end
            nb = 0;
        end else if (nb < 15) begin
            w = {w[14:0], din};
            nb = nb + 1;
        end
        lr_d = lrclk;
    end

    initial begin
        #(64'd2000000000);  $display("離している間: 0 でない標本か pa_en = 1 のフレーム %0d", nmute_bad);
        nframe = 0; ndiff = 0; vmin = 99999; vmax = -99999; ncross = 0; prev = 0;
        seg = 1; s2 = 1'b1;
        #(64'd30000000000); report("S2 ");
        s2 = 1'b0; seg = 3;
        #(64'd2000000000);  prev = 0; nframe = 0; ndiff = 0; vmin = 99999; vmax = -99999; ncross = 0;
        seg = 2; s1 = 1'b1;
        #(64'd50000000000); report("S1 ");
        $display("BCLK の周期 %0.3f〜%0.3f ns、1 の幅 %0.3f〜%0.3f ns、LRCLK の周期 %0.3f〜%0.3f us",
                 bmin / 1000.0, bmax / 1000.0, bhigh_min / 1000.0, bhigh_max / 1000.0, lmin / 1.0e6, lmax / 1.0e6);
        $display("RGB LED の色の標本 (消・緑・黄系・赤): %0d %0d %0d %0d、色の表の番号の最大 %0d、WS2812 へ送ったビットの 1 は %0d 回",
                 nband[0], nband[1], nband[2], nband[3], mmax, nrgb);
        $finish;
    end
endmodule
