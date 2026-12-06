`timescale 1ps / 1ps
// 27 MHz で top を動かし、din を WS2812 と同じ読み方 (0.6 µs より長い 1 を 1) で 24 ビットに読み戻す。
// 1 段を STEP = 10000 クロック (370 µs) に縮めて 1 周 (6 × 31 = 186 段) を通し、色が変わるたびに数える。
// 途中で hold を 1 にして、色が止まることも確かめる
module tb_ws2812_onboard;
    reg clk = 1'b0;
    always #18519 clk = ~clk;                 // 37.037 ns
    reg rst = 1'b1, hold = 1'b0;
    wire din;
    top #(.STEP(10000)) dut (.clk(clk), .rst(rst), .hold(hold), .din(din));

    realtime t_rise = 0, t_fall = 0, t_prev = -1;
    real     h, hmin0 = 1e9, hmax0 = 0, hmin1 = 1e9, hmax1 = 0, pmin = 1e9, pmax = 0, gapmin = 1e12;
    reg [23:0] word = 0, last = 24'hFFFFFF;
    integer  nb = 0, nframe = 0, ncolor = 0, nbadstep = 0, maxsum = 0, minsum = 999, nhold = 0;
    integer  dg, dr, db, sum;

    function integer absdiff(input [7:0] a, input [7:0] c);
        absdiff = (a > c) ? (a - c) : (c - a);
    endfunction

    always @(posedge din) begin
        t_rise = $realtime;
        if (t_prev >= 0) begin
            if (t_rise - t_fall > 50.0e6) begin
                if ((t_rise - t_fall) / 1000.0 < gapmin) gapmin = (t_rise - t_fall) / 1000.0;
            end else begin
                if ((t_rise - t_prev) / 1000.0 < pmin) pmin = (t_rise - t_prev) / 1000.0;
                if ((t_rise - t_prev) / 1000.0 > pmax) pmax = (t_rise - t_prev) / 1000.0;
            end
        end
        t_prev = t_rise;
    end
    always @(negedge din) if (!rst) begin
        t_fall = $realtime;
        h = (t_fall - t_rise) / 1000.0;
        if (h > 600.0) begin word = {word[22:0], 1'b1}; if (h < hmin1) hmin1 = h; if (h > hmax1) hmax1 = h; end
        else           begin word = {word[22:0], 1'b0}; if (h < hmin0) hmin0 = h; if (h > hmax0) hmax0 = h; end
        nb = nb + 1;
        if (nb == 24) begin
            nb = 0;
            nframe = nframe + 1;
            if (word !== last) begin
                // 前の色との差は、3 色のどれか 1 つが 1 だけ (区間の境目も同じ)
                if (last !== 24'hFFFFFF) begin
                    dg = absdiff(word[23:16], last[23:16]);
                    dr = absdiff(word[15:8],  last[15:8]);
                    db = absdiff(word[7:0],   last[7:0]);
                    if (dg + dr + db != 1) nbadstep = nbadstep + 1;
                    if (hold) nhold = nhold + 1;
                end
                sum = word[23:16] + word[15:8] + word[7:0];
                if (sum > maxsum) maxsum = sum;
                if (sum < minsum) minsum = sum;
                if (ncolor < 3 || ncolor == 31 || ncolor == 62 || ncolor == 93 || ncolor == 124 || ncolor == 155 || ncolor == 186)
                    $display("色 %3d 番目: G R B = %02h %02h %02h (%0.3f ms)", ncolor, word[23:16], word[15:8], word[7:0], $realtime / 1.0e9);
                ncolor = ncolor + 1;
                last = word;
            end
        end
    end

    initial begin
        #200000 rst = 1'b0;
        #(64'd20000000000);                   // 20 ms
        hold = 1'b1;
        #(64'd5000000000);                    // 5 ms 止める
        hold = 1'b0;
        #(64'd52000000000);                   // 52 ms。合わせて 72 ms 動かす (1 周は 186 × 370.37 µs = 68.9 ms)
        $display("0 の 1 の幅 %0.1f〜%0.1f ns、1 の 1 の幅 %0.1f〜%0.1f ns、ビットの周期 %0.1f〜%0.1f ns、リセットの 0 は最短 %0.2f us",
                 hmin0, hmax0, hmin1, hmax1, pmin, pmax, gapmin / 1000.0);
        $display("フレームの数 %0d、色の数 %0d、1 段が 1 でなかった回数 %0d、hold の間に変わった回数 %0d、3 色の和 %0d〜%0d",
                 nframe, ncolor, nbadstep, nhold, minsum, maxsum);
        $finish;
    end
endmodule
