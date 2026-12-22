`timescale 1ps / 1fs
// 8-35 のテストベンチ。標本ごとの値 (top の sample) と、ボタンを変えた標本の番号を 35-reverb-dump.txt に書く。
// 値が正しいかは 35-reverb-model.py (Python のモデル) が同じ計算をして 1 標本ずつ突き合わせる (残響と飽和も)。
// ここでは S1 の短押し・長押しと LED5 の効き方も見る。
// 出す前に 4 倍する (BOOST = 2)。実機の音量では桁があふれないので、飽和の働きを見るためにわざとあふれさせる。
// 長押しは 0.2 秒 (LONG = 20) に縮める (実機は 1 秒)
// ここで見るのは、I2S で受け手と同じ読み方で読んだ値が、内部の標本と同じ並びで出ていること (左右とも)。
// テンポは 10 倍速 (SCALE = 10。切れ目 141 標本・休み 4688 標本)。音の高さ・エンベロープ・ボタンを読む 10 ms は本物のまま。
// 筋書き: S1 を 0.3 秒 (残響を切る) → S1 を短く (曲 2) → S1 を 0.3 秒 (残響を入れる) → S2 を短く 2 回 (+12 dB) → S2 を 0.3 秒 (始めに戻る)
module tb_reverb;
    localparam integer SCALE = 10, GAP = 141, PAUSE = 4688, NMAX = 120000;
    reg clk = 1'b0;
    always #18518.519 clk = ~clk;             // 27 MHz
    reg s1 = 1'b0, s2 = 1'b0;
    wire pa_en, bclk, lrclk, din;
    wire [5:0] led_n;
    wire       rgb;
    top #(.SONGS("33-envelope-songs.hex"), .FTWS("33-envelope-ftw.hex"), .SCALE(SCALE), .GAP(GAP), .PAUSE(PAUSE), .BOOST(3'd2), .LONG(7'd20)) dut (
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
        fd = $fopen("35-reverb-dump.txt", "w");
        $fdisplay(fd, "P SCALE %0d", SCALE);
        $fdisplay(fd, "P GAP %0d", GAP);
        $fdisplay(fd, "P PAUSE %0d", PAUSE);
        $fdisplay(fd, "P BOOST 2");
        $fdisplay(fd, "P LONG 20");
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

    task press(input integer which, input integer n);   // which = 1 で S1、2 で S2 を n 標本押して離す
        begin
            set_buttons(which == 1, which == 2);
            wait_samples(n);
            set_buttons(1'b0, 1'b0);
            wait_samples(1000);
        end
    endtask

    integer k, off, nbad, best, best_off, nsat;
    initial begin
        wait_samples(3000);
        press(1, 14063);                          // S1 を 0.3 秒: 残響を切る
        $display("S1 を 0.3 秒: 曲 %0d・残響 %0d・LED5〜LED1 = %b", dut.song + 1, dut.rev, ~led_n[5:1]);
        press(1, 4688);                           // S1 を 0.1 秒: 次の曲
        $display("S1 を 0.1 秒: 曲 %0d・残響 %0d・LED5〜LED1 = %b", dut.song + 1, dut.rev, ~led_n[5:1]);
        wait_samples(5000);
        press(1, 14063);                          // S1 を 0.3 秒: 残響を入れる
        $display("S1 を 0.3 秒: 曲 %0d・残響 %0d・LED5〜LED1 = %b", dut.song + 1, dut.rev, ~led_n[5:1]);
        press(2, 4688);                           // S2 を 0.1 秒を 2 回: +6 dB → +12 dB (ここで桁があふれる)
        press(2, 4688);
        $display("S2 を 0.1 秒を 2 回: 音量の段 %0d・LED5〜LED1 = %b", dut.vol, ~led_n[5:1]);
        wait_samples(10000);
        press(2, 14063);                          // S2 を 0.3 秒: 始めに戻る
        $display("S2 を 0.3 秒: 曲 %0d・残響 %0d・音量の段 %0d・LED5〜LED1 = %b", dut.song + 1, dut.rev, dut.vol, ~led_n[5:1]);
        wait_samples(3000);
        $fclose(fd);
        best = NMAX; best_off = 0;
        for (off = 0; off <= 2; off = off + 1) begin
            nbad = 0;
            for (k = 10; k < nf - 2; k = k + 1) if (got[k] !== mem[k - off]) nbad = nbad + 1;
            if (nbad < best) begin best = nbad; best_off = off; end
        end
        nsat = 0;
        for (k = 0; k < nt; k = k + 1) if (mem[k] == 16'sh7FFF || mem[k] == -16'sh8000) nsat = nsat + 1;
        $display("端 (32767 か -32768) の標本 %0d", nsat);
        $display("標本 %0d。I2S で読んだフレーム %0d: 内部の標本と食い違い %0d (%0d フレーム遅れ)、左右の違い %0d、pa_en = %b",
                 nt, nf, best, best_off, nlr, pa_en);
        $display("RGB LED の色の標本 (消・緑・黄系・赤): %0d %0d %0d %0d、色の表の番号の最大 %0d、WS2812 へ送ったビットの 1 は %0d 回",
                 nband[0], nband[1], nband[2], nband[3], mmax, nrgb);
        $finish;
    end
endmodule
