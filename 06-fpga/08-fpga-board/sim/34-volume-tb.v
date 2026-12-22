`timescale 1ps / 1fs
// 8-34 のテストベンチ。標本ごとの値 (top の sample) と、ボタンを変えた標本の番号を 34-volume-dump.txt に書く。
// 値が正しいかは 34-volume-model.py (Python のモデル) が同じ計算をして 1 標本ずつ突き合わせる。
// ここでは LED の棒グラフと、S2 の短押し・長押しの効き方も見る。
// ここで見るのは、I2S で受け手と同じ読み方で読んだ値が、内部の標本と同じ並びで出ていること (左右とも)。
// テンポは 10 倍速 (SCALE = 10。切れ目 141 標本・休み 4688 標本)。音の高さ・エンベロープ・ボタンを読む 10 ms は本物のまま。
// 筋書き: 曲 1 の途中で S2 を短く 3 回 (0 → +6 → +12 → -12 dB) → S1 で曲 2 → S2 を 1.2 秒 (曲 1 の頭・0 dB に戻る)
module tb_volume;
    localparam integer SCALE = 10, GAP = 141, PAUSE = 4688, NMAX = 140000;
    reg clk = 1'b0;
    always #18518.519 clk = ~clk;             // 27 MHz
    reg s1 = 1'b0, s2 = 1'b0;
    wire pa_en, bclk, lrclk, din;
    wire [5:0] led_n;
    wire       rgb;
    top #(.SONGS("33-envelope-songs.hex"), .FTWS("33-envelope-ftw.hex"), .SCALE(SCALE), .GAP(GAP), .PAUSE(PAUSE)) dut (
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

    integer fd;
    initial begin
        fd = $fopen("34-volume-dump.txt", "w");
        $fdisplay(fd, "P SCALE %0d", SCALE);
        $fdisplay(fd, "P GAP %0d", GAP);
        $fdisplay(fd, "P PAUSE %0d", PAUSE);
    end

    // 内部の標本: tick のクロックで書き換わった後の sample
    reg signed [15:0] mem [0:NMAX-1];
    integer nt = 0;
    always @(posedge clk) if (dut.tick) begin
        #1;
        mem[nt] = dut.sample;
        $fdisplay(fd, "S %0d", dut.sample);
        nt = nt + 1;
    end

    // 受け手: 左と右を読み、フレームごとに並べる
    reg signed [15:0] got [0:NMAX-1];
    reg               lr_d = 1'b0;
    integer           nb = 99, nf = 0, nlr = 0;
    reg        [15:0] w = 16'd0;
    reg signed [15:0] lv = 0;
    always @(posedge bclk) begin
        if (lrclk != lr_d) begin
            if (nb == 15) begin
                w = {w[14:0], din};
                if (!lr_d) lv = w;
                else begin
                    if ($signed(w) != lv) nlr = nlr + 1;
                    got[nf] = lv;
                    nf = nf + 1;
                end
            end
            lr_d = lrclk;
            nb = 0;
        end else if (nb < 16) begin
            w = {w[14:0], din};
            nb = nb + 1;
        end
    end

    // ボタンは tick の直後に変える (次の tick まで 575 クロックあり、2 段の受けを通り抜ける)
    task set_buttons(input v1, input v2);
        begin
            @(posedge clk); while (!dut.tick) @(posedge clk);
            #100000;
            s1 = v1; s2 = v2;
            $fdisplay(fd, "B %0d %0d %0d", nt, v1, v2);
        end
    endtask
    task wait_samples(input integer n);
        integer t0;
        begin t0 = nt; wait (nt >= t0 + n); end
    endtask

    // S2 を短く押す (0.1 秒押して離す)。離してから 2 回読む (20 ms) までに LED が棒グラフになったかを見る
    integer nbar_bad = 0;
    task tap_s2(input [4:0] want_bar, input [2:0] want_vol);
        begin
            set_buttons(1'b0, 1'b1);
            wait_samples(4688);
            set_buttons(1'b0, 1'b0);
            wait_samples(1000);
            if (~led_n[5:1] !== want_bar || dut.vol !== want_vol) nbar_bad = nbar_bad + 1;
            $display("S2 を短く押した: 音量の段 %0d、LED5〜LED1 = %b", dut.vol, ~led_n[5:1]);
        end
    endtask

    integer k, off, nbad, best, best_off, song_s1, vol_s1;
    reg [4:0] led_s1, led_after;
    initial begin
        wait_samples(3000);
        tap_s2(5'b01111, 3'd3);                   // +6 dB
        tap_s2(5'b11111, 3'd4);                   // +12 dB
        tap_s2(5'b00001, 3'd0);                   // -12 dB (一回り)
        wait_samples(46875);                      // 1 秒で棒グラフが消え、曲の番号に戻る
        led_after = ~led_n[5:1];
        set_buttons(1'b1, 1'b0);                  // S1 を 30 ms 押す: 曲 2 へ (音量は替えない)
        wait_samples(1406);
        set_buttons(1'b0, 1'b0);
        wait_samples(2000);
        song_s1 = dut.song; vol_s1 = dut.vol; led_s1 = ~led_n[5:1];
        set_buttons(1'b0, 1'b1);                  // S2 を 1.2 秒押し続ける: 1 秒で始めに戻る
        wait_samples(56250);
        set_buttons(1'b0, 1'b0);
        wait_samples(3000);
        $fclose(fd);
        // I2S で読んだ並びと内部の並びを、ずらしながら比べる
        best = NMAX; best_off = 0;
        for (off = 0; off <= 2; off = off + 1) begin
            nbad = 0;
            for (k = 10; k < nf - 2; k = k + 1) if (got[k] !== mem[k - off]) nbad = nbad + 1;
            if (nbad < best) begin best = nbad; best_off = off; end
        end
        $display("棒グラフが合わない回 %0d、1 秒後の LED5〜LED1 = %b (曲 1)", nbar_bad, led_after);
        $display("S1 の後: 曲 %0d・音量の段 %0d・LED5〜LED1 = %b", song_s1 + 1, vol_s1, led_s1);
        $display("S2 を 1.2 秒押した後: 曲 %0d・音量の段 %0d・LED5〜LED1 = %b", dut.song + 1, dut.vol, ~led_n[5:1]);
        $display("標本 %0d。I2S で読んだフレーム %0d: 内部の標本と食い違い %0d (%0d フレーム遅れ)、左右の違い %0d、pa_en = %b",
                 nt, nf, best, best_off, nlr, pa_en);
        $display("RGB LED の色の標本 (消・緑・黄系・赤): %0d %0d %0d %0d、色の表の番号の最大 %0d、WS2812 へ送ったビットの 1 は %0d 回",
                 nband[0], nband[1], nband[2], nband[3], mmax, nrgb);
        $finish;
    end
endmodule
