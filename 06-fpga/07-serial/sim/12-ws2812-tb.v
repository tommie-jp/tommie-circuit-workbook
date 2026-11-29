`timescale 1ps / 1ps
// 27 MHz (1 クロック 37.037 ns) で top_ws2812 を動かし、din の 1 の幅とビットの周期を測って 24 ビットに読み戻す。
// 0.6 µs より長い 1 を 1、短い 1 を 0 と読む (WS2812B の受け手と同じ考え)。50 µs より長い 0 をリセットと見る。
// 0.5 秒を HALF_S = 20000 クロックに縮めて、赤・緑・青の 3 色を通す
module tb_ws2812;
    reg clk = 1'b0;
    always #18519 clk = ~clk;                 // 37.037 ns
    reg rst_n = 1'b0;
    wire din;
    top_ws2812 #(.HALF_S(20000)) dut (.clk(clk), .rst_n(rst_n), .din(din));

    realtime t_rise = 0, t_fall = 0, t_prev_rise = -1;
    real     h, per, hmin0 = 1e9, hmax0 = 0, hmin1 = 1e9, hmax1 = 0, pmin = 1e9, pmax = 0, gapmin = 1e12;
    reg [23:0] word = 0;
    integer  nb = 0, nframe = 0;
    integer  printed = 0;

    always @(posedge din) begin
        t_rise = $realtime;
        if (t_prev_rise >= 0) begin
            per = (t_rise - t_prev_rise) / 1000.0;          // ns
            if (t_rise - t_fall > 50.0e6) begin              // 50 µs より長い 0: リセットの後の最初のビット
                if ((t_rise - t_fall) / 1000.0 < gapmin) gapmin = (t_rise - t_fall) / 1000.0;
            end else begin
                if (per < pmin) pmin = per;
                if (per > pmax) pmax = per;
            end
        end
        t_prev_rise = t_rise;
    end
    always @(negedge din) begin
        t_fall = $realtime;
        h = (t_fall - t_rise) / 1000.0;                       // ns
        if (h > 600.0) begin word = {word[22:0], 1'b1}; if (h < hmin1) hmin1 = h; if (h > hmax1) hmax1 = h; end
        else           begin word = {word[22:0], 1'b0}; if (h < hmin0) hmin0 = h; if (h > hmax0) hmax0 = h; end
        nb = nb + 1;
        if (nb == 24) begin
            nb = 0;
            nframe = nframe + 1;
            if (nframe == 1 || nframe == 3 || nframe == 5)
                $display("フレーム %0d: GRB = 0x%06h (%0.3f ms)", nframe, word, $realtime / 1.0e9);
        end
    end

    // 最初のフレームの変わり目 (最初の立ち上がりを 0 とする)
    realtime t0 = -1;
    always @(din) if (rst_n) begin
        if (t0 < 0) t0 = $realtime;
        if (printed < 50) begin $display("  edge %9.3f us din=%b", ($realtime - t0) / 1.0e6, din); printed = printed + 1; end
    end

    initial begin
        #200000 rst_n = 1'b1;
        #(64'd2300000000);                                     // 2.3 ms
        $display("0 の 1 の幅 %0.1f〜%0.1f ns、1 の 1 の幅 %0.1f〜%0.1f ns、ビットの周期 %0.1f〜%0.1f ns、リセットの 0 は最短 %0.2f us",
                 hmin0, hmax0, hmin1, hmax1, pmin, pmax, gapmin / 1000.0);
        $display("フレームの数 %0d", nframe);
        $finish;
    end
endmodule
