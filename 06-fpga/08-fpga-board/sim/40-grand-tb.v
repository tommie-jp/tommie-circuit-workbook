`timescale 1ps / 1fs
// 8-40 のテストベンチ。標本ごとの値 (top の sample) と、ボタンを変えた標本の番号を 40-grand-dump.txt に書く。
// 値が正しいかは 40-grand-model.py (Python のモデル) が同じ計算をして 1 標本ずつ突き合わせる (8 声部・音栓・FM・弦の輪・波形の表も)。
// ここでは、15 曲とも 8 声部がそろって鳴ること、曲ごとに音色が替わることも見る。
// 出す前に 2 倍する (BOOST = 1)。和音と残響を +12 dB で足して、桁があふれるようにする。
// 長押しは 0.2 秒 (LONG = 20) に縮める (実機は 1 秒)
// ここで見るのは、I2S で受け手と同じ読み方で読んだ値が、内部の標本と同じ並びで出ていること (左右とも)。
// テンポは 50 倍速 (SCALE = 50。切れ目 20 標本・休み 2000 標本)。
// 筋書き: 曲 1 を終わりまで → 休んで曲 2 (パイプオルガン)。曲 4〜6・11 が弦、曲 1・3・7・9・13・14 が FM の音色 → S2 を短く 2 回 (+12 dB) → S1 を短く 14 回 (曲 3〜15、曲 1 へ一回り) → S2 を 0.3 秒 (始めに戻る)
module tb_grand;
    localparam integer SCALE = 50, GAP = 20, PAUSE = 2000, NMAX = 120000;
    reg clk = 1'b0;
    always #18518.519 clk = ~clk;             // 27 MHz
    reg s1 = 1'b0, s2 = 1'b0;
    wire pa_en, bclk, lrclk, din;
    wire [5:0] led_n;
    wire       rgb;
    integer    nrgb = 0;                       // RGB LED の DIN が 1 になった回数 (WS2812 へ送っているか)
    always @(posedge rgb) nrgb = nrgb + 1;
    integer    nband [0:3];                    // レベルメーターの色ごとの標本の数 (消・緑・黄系・赤)
    integer    mmin = 127, mmax = 0;           // 音を出している間の、色の表の番号の小さい方と大きい方
    initial for (int i = 0; i < 4; i = i + 1) nband[i] = 0;
    wire [1:0] band = (dut.u_meter.red == 8'd0) ? ((dut.u_meter.green == 8'd0) ? 2'd0 : 2'd1) : ((dut.u_meter.green == 8'd0) ? 2'd3 : 2'd2);
    always @(posedge clk) if (dut.tick) begin
        nband[band] = nband[band] + 1;
        if (band != 2'd0 && dut.u_meter.midx < mmin) mmin = dut.u_meter.midx;
        if (dut.u_meter.midx > mmax) mmax = dut.u_meter.midx;
    end
    top #(.SCALE(SCALE), .GAP(GAP), .PAUSE(PAUSE), .BOOST(3'd1), .LONG(7'd20)) dut (
        .clk(clk), .s1(s1), .s2(s2), .pa_en(pa_en), .bclk(bclk), .lrclk(lrclk), .din(din), .led_n(led_n), .rgb(rgb));

    integer fd;
    initial begin
        fd = $fopen("40-grand-dump.txt", "w");
        $fdisplay(fd, "P SCALE %0d", SCALE);
        $fdisplay(fd, "P GAP %0d", GAP);
        $fdisplay(fd, "P PAUSE %0d", PAUSE);
        $fdisplay(fd, "P BOOST 1");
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

    // 伴奏が鳴っている標本 (声部 1 が音を持っている) と、8 声部がそろって音を持っている標本を数える
    integer nbass = 0, nall = 0;
    always @(posedge clk) if (dut.tick) begin
        if (dut.vnote[1] != 6'd0) nbass = nbass + 1;
        if (dut.vnote[0] != 6'd0 && dut.vnote[1] != 6'd0 && dut.vnote[2] != 6'd0 && dut.vnote[3] != 6'd0 &&
            dut.vnote[4] != 6'd0 && dut.vnote[5] != 6'd0 && dut.vnote[6] != 6'd0 && dut.vnote[7] != 6'd0) nall = nall + 1;
    end

    integer k, off, nbad, best, best_off, n;
    reg [3:0] seen [0:14];
    initial begin
        wait (dut.song == 4'd1);                  // 曲 1 の旋律が終わり、休んで曲 2 へ
        wait_samples(4000);
        seen[1] = dut.tmb;
        press(2, 1406);                           // S2 を短く 4 回: -12 dB から +12 dB へ
        press(2, 1406);
        press(2, 1406);
        press(2, 1406);
        for (n = 2; n < 15; n = n + 1) begin      // S1 を短く押して曲 3〜15 へ
            press(1, 1406);
            wait_samples(1500);
            seen[n] = dut.tmb;
        end
        press(1, 1406);                           // 曲 15 の次は曲 1
        seen[0] = dut.tmb;
        $display("曲ごとの音色 (曲 1〜15): %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d、音量の段 %0d",
                 seen[0], seen[1], seen[2], seen[3], seen[4], seen[5], seen[6], seen[7], seen[8], seen[9], seen[10],
                 seen[11], seen[12], seen[13], seen[14], dut.vol);
        press(2, 14063);                          // S2 を 0.3 秒: 始めに戻る
        $display("S2 を 0.3 秒: 曲 %0d・残響 %0d・音量の段 %0d", dut.song + 1, dut.rev, dut.vol);
        $display("レベルメーターの色の標本 (消・緑・黄系・赤): %0d %0d %0d %0d、色の表の番号 %0d〜%0d、RGB LED へ送ったビットの 1 は %0d 回",
                 nband[0], nband[1], nband[2], nband[3], mmin, mmax, nrgb);
        wait_samples(3000);
        $fclose(fd);
        best = NMAX; best_off = 0;
        for (off = 0; off <= 2; off = off + 1) begin
            nbad = 0;
            for (k = 10; k < nf - 2; k = k + 1) if (got[k] !== mem[k - off]) nbad = nbad + 1;
            if (nbad < best) begin best = nbad; best_off = off; end
        end
        $display("伴奏 (声部 1) が音を持っていた標本 %0d、8 声部がそろって音を持っていた標本 %0d", nbass, nall);
        $display("標本 %0d。I2S で読んだフレーム %0d: 内部の標本と食い違い %0d (%0d フレーム遅れ)、左右の違い %0d、pa_en = %b",
                 nt, nf, best, best_off, nlr, pa_en);
        $finish;
    end
endmodule
