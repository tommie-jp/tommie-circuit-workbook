`timescale 1ps / 1fs
// top の I2S を受け手と同じ読み方で読み、鳴った音 (0 でない値が続く間) を 1 つずつ曲の表と突き合わせる。
// テンポだけ 10 倍速 (SCALE = 10。切れ目 141 標本・休み 4 688 標本)。音の高さと、ボタンを読む 10 ms は本物のまま。
// 筋書き: 最後の曲のほかは頭の 6 音を聞いて S1 → 最後の曲 (曲 15) は終わりまで → 休んで曲 1 へ進み 3 音 → S1 で曲 2 へ 3 音 → S2 → 曲 1 の頭 3 音
// 音の高さは表の音の番号から平均律で計算し、半周期を整数にした分のずれ (±10 セント以内) だけを許す
module tb_melody;
    localparam integer SCALE = 10, GAP = 141, PAUSE = 4688, HEAD = 6;
    reg clk = 1'b0;
    always #18518.519 clk = ~clk;             // 27 MHz
    reg s1 = 1'b0, s2 = 1'b0;
    wire pa_en, bclk, lrclk, din;
    wire [5:0] led_n;
    wire       rgb;
    top #(.SONGS("30-melody-songs.hex"), .SCALE(SCALE), .GAP(GAP), .PAUSE(PAUSE)) dut (
        .clk(clk), .s1(s1), .s2(s2), .pa_en(pa_en), .bclk(bclk), .lrclk(lrclk), .din(din), .led_n(led_n), .rgb(rgb));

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

    reg [11:0] rom [0:1023];
    initial $readmemh("30-melody-songs.hex", rom, 0, dut.WORDS - 1);

    // 受け手
    reg               lr_d = 1'b0;
    integer           nb = 99;
    reg        [15:0] w = 16'd0;
    reg signed [15:0] lv = 0, prev = 0;
    integer           nframe = 0, ndiff = 0, nodd = 0;
    // 鳴った音の区間と、期待する音 (曲の表の番地)
    reg               on = 1'b0, cut = 1'b0;
    integer           len = 0, nup = 0, nnote = 0, nbad = 0, nled_bad = 0, ncut = 0, in_song = 0;
    integer           exp_addr = 0, exp_song = 0, nloop = 0, ea;
    realtime          t_up0 = 0, t_up1 = 0;
    real              f, fw, cents, worst = 0;
    integer           lw, code;
    reg        [4:0]  led_at_start;           // 音の鳴り始めの LED5〜LED1 (1 で点いている)
    reg        [11:0] word;

    // 曲が替わった (曲の終わり・S1・S2): 鳴りかけの音は数えず、期待を新しい曲の頭へ
    always @(dut.song or dut.b2[1]) begin
        if (on) cut = 1'b1;
        for (ea = exp_addr; rom[ea][11:6] == 6'd0 && rom[ea] != 12'h000; ea = ea + 1) ;   // 終わりの休みを飛ばす
        if (rom[ea] == 12'h000) nloop = nloop + 1;          // 曲を終わりまで鳴らしてから替わった
        exp_song = dut.song;
        exp_addr = dut.start_of(dut.song);
        in_song  = 0;
    end

    task note_done;
        begin
            while (rom[exp_addr][11:6] == 6'd0 && rom[exp_addr] != 12'h000) exp_addr = exp_addr + 1;   // 休みは鳴らないので飛ばす
            word = rom[exp_addr];             // 曲の終わり (000) の後に音が鳴れば、下で合わない音に数える
            f     = (nup > 1) ? (nup - 1) * 1.0e12 / (t_up1 - t_up0) : 0.0;
            code  = word[11:6];
            fw    = 440.0 * 2.0 ** ((code - 22) / 12.0);   // 音の番号 22 が A4 (MIDI の番号 - 47)
            cents = 1200.0 * $ln(f / fw) / $ln(2.0);
            lw    = word[5:0] * dut.sixteenth_of(exp_song) - GAP;
            if (in_song < 2)
                $display("  曲 %0d の音 %0d: 表 %h、%7.2f Hz (平均律 %7.2f Hz、%+5.1f セント)、長さ %0d 標本 (表から %0d)、LED1〜4 = %0d",
                         exp_song + 1, in_song, word, f, fw, cents, len, lw, led_at_start[3:0]);
            if (cents > worst) worst = cents;
            if (-cents > worst) worst = -cents;
            if (cents > 10.0 || cents < -10.0 || len - lw > 1 || lw - len > 1) nbad = nbad + 1;
            if (led_at_start != {1'b0, exp_song[3:0] + 4'd1}) nled_bad = nled_bad + 1;   // LED1〜4 は曲の番号、LED5 は消えている
            exp_addr = exp_addr + 1;
            in_song  = in_song + 1;
            nnote    = nnote + 1;
        end
    endtask

    always @(posedge bclk) begin
        if (lrclk != lr_d) begin
            if (nb == 15) begin
                w = {w[14:0], din};
                if (!lr_d) lv = w;
                else begin                    // 1 フレーム
                    nframe = nframe + 1;
                    if (nframe > 1 && $signed(w) != lv) ndiff = ndiff + 1;
                    if (lv != 0 && lv != 2048 && lv != -2048) nodd = nodd + 1;
                    if (!on && lv != 0) begin on = 1'b1; cut = 1'b0; len = 0; nup = 0; led_at_start = ~led_n[5:1]; end
                    if (on && lv == 0) begin on = 1'b0; if (cut) ncut = ncut + 1; else note_done; end
                    if (on) len = len + 1;
                    if (on && prev < 0 && lv > 0) begin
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

    // LED0 の点滅: 変わった回数と、変わる間隔の最小と最大 (S2 を押すまで)
    integer  nblink = 0;
    reg      led0_d = 1'b0, s2_done = 1'b0;
    realtime t_b = -1, bmin = 1e18, bmax = 0;
    always @(posedge clk) if (led_n[0] != led0_d && !s2 && !s2_done) begin
        if (t_b >= 0) begin
            if ($realtime - t_b < bmin) bmin = $realtime - t_b;
            if ($realtime - t_b > bmax) bmax = $realtime - t_b;
        end
        t_b = $realtime; led0_d = led_n[0]; nblink = nblink + 1;
    end

    task press_s1;
        begin s1 = 1'b1; #30e9 s1 = 1'b0; #30e9; end
    endtask

    integer n, n2, nsongs_heard = 0;
    initial begin
        #1e9;
        for (n = 0; n < dut.NSONG - 1; n = n + 1) begin   // 最後の曲のほか: 頭の HEAD 音を聞いて次へ
            wait (in_song >= HEAD);
            nsongs_heard = nsongs_heard + 1;
            press_s1;
        end
        wait (in_song >= HEAD);                            // 最後の曲: 終わりまで鳴らし、繰り返しの頭 3 音まで
        nsongs_heard = nsongs_heard + 1;
        wait (nloop == 1 && in_song >= 3);                 // 終わると休んで次の曲 (曲 1) へ
        n2 = exp_song;
        press_s1;                                          // S1 で曲 2 へ
        wait (in_song >= 3);
        n = exp_song;
        s2 = 1'b1; s2_done = 1'b1; #10e9 s2 = 1'b0;        // S2: 曲 1 の頭に戻る
        wait (in_song >= 3);
        $display("聞いた曲 %0d / %0d、終わりまで鳴らした曲 %0d、曲 %0d が終わると曲 %0d、S1 で曲 %0d、S2 の後は曲 %0d",
                 nsongs_heard, dut.NSONG, nloop, dut.NSONG, n2 + 1, n + 1, exp_song + 1);
        $display("突き合わせた音 %0d、合わない音 %0d、LED1〜LED5 が合わない音 %0d、ボタンで切れた音 (数えない) %0d、いちばん大きいずれ %0.1f セント",
                 nnote, nbad, nled_bad, ncut, worst);
        $display("フレーム %0d、左右の違い %0d、±2048 と 0 でない値 %0d、pa_en = %b", nframe, ndiff, nodd, pa_en);
        $display("LED0 の点滅: S2 までに %0d 回変わり、間隔 %0.4f〜%0.4f 秒", nblink, bmin / 1e12, bmax / 1e12);
        $display("RGB LED の色の標本 (消・緑・黄系・赤): %0d %0d %0d %0d、色の表の番号の最大 %0d、WS2812 へ送ったビットの 1 は %0d 回",
                 nband[0], nband[1], nband[2], nband[3], mmax, nrgb);
        $finish;
    end
endmodule
