`timescale 1ps / 1fs
// PC の役で "PARIS PARIS sos#" を 115 200 bps で送り、top が鳴らした音を I2S で読む。
// 音の出ている間と止まっている間の長さを単位 (80 ms) で数え、短点・長点・字の間・語の間に分けて符号を字に戻す。
// 送り返された字 (エコー) も読む。小文字は大文字として鳴り、表に無い # は読み飛ばされるはず
module tb_morse;
    reg clk = 1'b0;
    always #18518.519 clk = ~clk;             // 27 MHz
    reg  rxd = 1'b1, s2 = 1'b0;
    wire txd, pa_en, bclk, lrclk, din, rgb;
    wire [5:0] led_n;
    top dut (.clk(clk), .s2(s2), .rxd(rxd), .txd(txd), .pa_en(pa_en), .bclk(bclk), .lrclk(lrclk), .din(din), .rgb(rgb), .led_n(led_n));

    localparam real BIT_PS  = 1.0e12 / 115200.0;
    localparam real UNIT_PS = 3750.0 * 1.0e12 / 46875.0;   // 1 単位 = 80 ms

    task send(input [7:0] b);
        integer k;
        begin
            rxd = 1'b0; #(BIT_PS);
            for (k = 0; k < 8; k = k + 1) begin rxd = b[k]; #(BIT_PS); end
            rxd = 1'b1; #(BIT_PS);
        end
    endtask

    // 符号から字 (top の表の逆)。符号は 1 つめの要素を上の桁にした短点 0・長点 1 の並びと、その長さ
    function [7:0] letter(input [4:0] bits, input [2:0] n);
        integer c;
        reg [7:0] r;
        begin
            r = "?";
            for (c = 0; c < 36; c = c + 1)
                if (dut.morse(c < 26 ? "A" + c : "0" + c - 26) == {n, bits << (5 - n)})
                    r = (c < 26) ? "A" + c : "0" + c - 26;
            letter = r;
        end
    endfunction

    // 受け手: 1 フレームごとに、音が出ているか (0 でないか)
    reg               lr_d = 1'b0;
    integer           nb = 99;
    reg        [15:0] w = 16'd0;
    reg signed [15:0] lv = 0, prev = 0;
    reg               on = 1'b0, started = 1'b0;
    realtime          t_edge = 0, t_up0 = 0, t_up1 = 0, t_first = 0, t_p2 = 0;
    real              u, dmin = 1e9, dmax = 0, f;
    integer           nup = 0, nodd = 0, nletters = 0, nseg = 0;
    reg               rdone = 1'b0;
    reg        [4:0]  bits = 5'd0;
    reg        [2:0]  n = 3'd0;
    reg        [8*32-1:0] heard = 0;

    task put(input [7:0] ch);
        begin heard = {heard[8*31-1:0], ch}; nletters = nletters + 1; if (nletters == 6) t_p2 = $realtime; end   // 6 つめは語の間 = 2 つめの P の鳴り始め
    endtask

    always @(posedge bclk) begin
        if (lrclk != lr_d) begin
            if (nb == 15) begin
                w = {w[14:0], din};
                if (!lr_d) lv = w;
                else begin                    // 1 フレーム
                    // キークリックフィルタで大きさが滑らかに変わるので、振幅の半分 (1024) を境に音の入り切りを決める。
                    // 最初の音の立ち上がりで、0 と ±2048 の間にいた標本を数える (±2048 に届いたら数え終わる)
                    if (!rdone && lv != 0) begin
                        if (lv == 2048 || lv == -2048) rdone = 1'b1;
                        else nodd = nodd + 1;
                    end
                    if ((lv >= 1024 || lv <= -1024) != on) begin
                        u = ($realtime - t_edge) / UNIT_PS;          // 前の区間の長さ (単位)
                        if (on) begin                               // 音が止まった: 短点か長点
                            if (u > dmax) dmax = u;
                            if (u < dmin) dmin = u;
                            bits = {bits[3:0], (u > 2.0)};
                            n = n + 3'd1;
                        end else if (started) begin                 // 音が出た: 前の間の長さで区切る
                            if (u > 2.0) begin put(letter(bits, n)); bits = 0; n = 0; end
                            if (u > 5.0) put(" ");
                        end
                        if (!on && !started) begin started = 1'b1; t_first = $realtime; end
                        on = (lv >= 1024 || lv <= -1024);
                        if (on) nseg = nseg + 1;
                        t_edge = $realtime;
                    end
                    if (on && nseg == 1 && prev < 0 && lv > 0) begin   // 周波数は最初の 1 音の中だけで数える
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

    // エコー: txd を 115 200 bps で読む
    reg [8*32-1:0] echo = 0;
    integer        k2;
    reg [7:0]      b;
    always @(negedge txd) begin
        #(BIT_PS * 1.5);
        for (k2 = 0; k2 < 8; k2 = k2 + 1) begin b[k2] = txd; #(BIT_PS); end
        echo = {echo[8*31-1:0], b};
    end

    // LED2 は音と同じか
    integer nled2_bad = 0;
    always @(posedge clk) if (~led_n[2] != (dut.state == 2'd1)) nled2_bad = nled2_bad + 1;

    // RGB LED (送信ランプ): WS2812 への 24 ビット (G・R・B) を、1 の長さ (0.6 µs より長ければ 1) で読む。
    // 送っている間に音が変わることもあるので、読み始めと読み終わりの音のどちらかと合えばよい (8-32 と同じ読み方)
    integer  nbit = 0, nframe_rgb = 0, nred = 0, nrgb_bad = 0;
    reg [23:0] grb = 0;
    reg      tone0;
    realtime t_rise = 0;
    always @(posedge rgb) begin
        if (nbit == 0) tone0 = (dut.state == 2'd1);
        t_rise = $realtime;
    end
    always @(negedge rgb) begin
        grb  = {grb[22:0], ($realtime - t_rise) > 0.6e6};
        nbit = nbit + 1;
        if (nbit == 24) begin
            nbit = 0; nframe_rgb = nframe_rgb + 1;
            if (grb[15:8] != 0) nred = nred + 1;
            if (grb[23:16] != 0 || grb[7:0] != 0 ||
                (grb[15:8] != (tone0 ? 8'd31 : 8'd0) && grb[15:8] != ((dut.state == 2'd1) ? 8'd31 : 8'd0))) nrgb_bad = nrgb_bad + 1;
        end
    end

    initial begin
        #1e9;                                 // 1 µs 待ってから送る
        send("P"); send("A"); send("R"); send("I"); send("S"); send(" ");
        send("P"); send("A"); send("R"); send("I"); send("S"); send(" ");
        send("s"); send("o"); send("s"); send("#");
        #12000e9;                             // 12 秒: 全部 (約 127 単位 = 10.2 秒) 鳴り終わる
        if (n != 0) put(letter(bits, n));     // 最後の字
        f = (nup - 1) * 1.0e12 / (t_up1 - t_up0);
        $display("聞こえた字: \"%0s\"", heard);
        $display("エコー    : \"%0s\"", echo);
        $display("短点と長点の長さ: %0.3f〜%0.3f 単位、1 単位 %0.2f ms、音 %0.1f Hz",
                 dmin, dmax, UNIT_PS / 1e9, f);
        $display("キークリックフィルタ: 最初の音の立ち上がりで 0 と ±2048 の間にいた標本 %0d = %0.2f ms", nodd, nodd / 46.875);
        $display("PARIS 1 語 (語の間を含む): %0.4f 秒 = %0.1f 単位 → %0.2f WPM", (t_p2 - t_first) / 1e12,
                 (t_p2 - t_first) / UNIT_PS, 60.0e12 / (t_p2 - t_first));
        $display("LED2 が音と合わないクロック %0d、LED1 (鳴らす字が残っている) %b、pa_en = %b", nled2_bad, ~led_n[1], pa_en);
        $display("RGB LED: 読んだ色 %0d 回、赤 %0d 回、音と合わない色 %0d 回", nframe_rgb, nred, nrgb_bad);
        $finish;
    end
endmodule
