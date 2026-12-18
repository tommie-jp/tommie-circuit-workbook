`timescale 1ps / 1fs
// top の I2S を受け手 (MAX98357A) と同じ読み方で読む: BCLK の立ち上がりで DIN を読み、LRCLK が変わった次のビットを最上位として 16 ビット。
// 左右が同じ値か、値が +AMP と -AMP の 2 つだけか、矩形波の周波数 (- から + へ変わる間隔の平均) を 50 ms ぶん数えて表示する
module tb_beep;
    reg clk = 1'b0;
    always #18518.519 clk = ~clk;             // 27 MHz
    wire pa_en, bclk, lrclk, din;
    top dut (.clk(clk), .pa_en(pa_en), .bclk(bclk), .lrclk(lrclk), .din(din));

    reg               lr_d = 1'b0;
    integer           nb = 99;
    reg        [15:0] w = 16'd0;
    reg signed [15:0] lv = 0, prev = 0;
    integer           nframe = 0, ndiff = 0, nodd = 0, nup = 0, npa = 0;
    realtime          t_first = 0, t_last = 0, t_lr = -1, lmin = 1e18, lmax = 0;
    integer           vmin = 99999, vmax = -99999;

    always @(posedge bclk) begin
        if (lrclk != lr_d) begin              // LRCLK が変わった。この立ち上がりは前の語の最下位ビット
            if (nb == 15) begin
                w = {w[14:0], din};
                if (!lr_d) lv = w;            // 左を読み終えた
                else begin                    // 右を読み終えた。1 フレーム
                    nframe = nframe + 1;
                    if (nframe > 1 && $signed(w) != lv) ndiff = ndiff + 1;   // 最初のフレームは左を途中から読むので数えない
                    if ($signed(w) != 2048 && $signed(w) != -2048) nodd = nodd + 1;
                    if (lv < vmin) vmin = lv;
                    if (lv > vmax) vmax = lv;
                    if (prev < 0 && lv > 0) begin
                        if (nup == 0) t_first = $realtime;
                        t_last = $realtime;
                        nup = nup + 1;
                    end
                    prev = lv;
                    if (!pa_en) npa = npa + 1;
                end
            end
            lr_d = lrclk;
            nb = 0;
        end else if (nb < 16) begin
            w = {w[14:0], din};
            nb = nb + 1;
        end
    end

    always @(negedge lrclk) begin             // 1 標本の周期
        if (t_lr >= 0) begin
            if ($realtime - t_lr < lmin) lmin = $realtime - t_lr;
            if ($realtime - t_lr > lmax) lmax = $realtime - t_lr;
        end
        t_lr = $realtime;
    end

    initial begin
        #50e9;                                // 50 ms
        $display("フレーム %0d、左右の違い %0d、+2048 と -2048 でない値 %0d、値 %0d〜%0d、pa_en = 0 のフレーム %0d",
                 nframe, ndiff, nodd, vmin, vmax, npa);
        $display("- から + へ変わった回数 %0d、矩形波の周波数 %0.2f Hz、標本の周期 %0.3f〜%0.3f us",
                 nup, (nup - 1) * 1.0e12 / (t_last - t_first), lmin / 1e6, lmax / 1e6);
        $finish;
    end
endmodule
