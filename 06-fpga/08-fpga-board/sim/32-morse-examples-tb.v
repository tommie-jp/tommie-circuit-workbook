`timescale 1ps / 1fs
// 動き出すと top は例 1 (SOS)・休み・例 2 を鳴らす。その間に PC の役で "PARIS sos?#" を 115 200 bps で送っておく (FIFO にたまる)。
// 6.4 秒で S2 を押して例を止めると、ためた字が鳴る。15 秒でもう一度 S2 を押すと、例 1 から鳴らし直す。
// top が鳴らした音を I2S で読む。音の出ている間と止まっている間の長さを単位 (80 ms) で数え、短点・長点・字の間・語の間に分けて符号を字に戻す。
// 送り返された字 (エコー) も読む。小文字は大文字として鳴り、表に無い # は読み飛ばされるはず。
// LED1〜LED5 (例の番号) と RGB LED (WS2812 へ送る 24 ビットを読んで赤の値) を、鳴った音と突き合わせる
module tb_morse;
    reg clk = 1'b0;
    always #18518.519 clk = ~clk;             // 27 MHz
    reg  rxd = 1'b1, s1 = 1'b0, s2 = 1'b0;
    wire txd, pa_en, bclk, lrclk, din, rgb;
    wire [5:0] led_n;
    top #(.EXAMPLES("32-morse-examples.hex")) dut (.clk(clk), .s1(s1), .s2(s2), .rxd(rxd), .txd(txd), .pa_en(pa_en),
        .bclk(bclk), .lrclk(lrclk), .din(din), .rgb(rgb), .led_n(led_n));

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
    localparam [8*41-1:0] CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789?-/[]";
    function [7:0] letter(input [6:0] bits, input [2:0] n);
        integer c;
        reg [7:0] r, ch;
        begin
            r = "*";                          // 表に無い符号
            for (c = 0; c < 41; c = c + 1) begin
                ch = CHARS[8 * (40 - c) +: 8];
                if (dut.morse(ch) == {n, bits << (7 - n)}) r = ch;
            end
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
    reg        [6:0]  bits = 7'd0;
    reg        [2:0]  n = 3'd0;
    reg        [8*32-1:0] heard = 0;
    integer           nel = 0, since = 0, phase = 0, nled_bad = 0;   // 鳴った要素の数、筋書きの区切りからの要素の数・区切り
    realtime          t_pa = 0;
    reg        [4:0]  want_led;

    task put(input [7:0] ch);
        begin
            heard = {heard[8*31-1:0], ch}; nletters = nletters + 1;
            if (nletters == 8)  t_pa = $realtime;   // 字は次の字の鳴り始めで決まる。S O S 空白 W H A T の T = PARIS の P の鳴り始め
            if (nletters == 13) t_p2 = $realtime;   // PARIS の最後の S = 次の語の s の鳴り始め
        end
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
                            bits = {bits[5:0], (u > 2.0)};
                            n = n + 3'd1;
                        end else if (started) begin                 // 音が出た: 前の間の長さで区切る
                            if (u > 2.0) begin put(letter(bits, n)); bits = 0; n = 0; end
                            if (u > 5.0) put(" ");
                        end
                        if (!on && !started) begin started = 1'b1; t_first = $realtime; end
                        on = (lv >= 1024 || lv <= -1024);
                        if (on) begin                                // 要素の鳴り始め: LED1〜LED5 は例の番号か
                            nseg = nseg + 1;
                            want_led = (phase == 1) ? 5'd0 : (since < 9) ? 5'd1 : 5'd2;   // 例 1 の SOS は 9 要素
                            if (~led_n[5:1] != want_led) nled_bad = nled_bad + 1;
                            nel = nel + 1; since = since + 1;
                        end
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
    reg [8*32-1:0] echo = 0;    // 改行 (0A) は | にして入れる
    integer        k2;
    reg [7:0]      b;
    always @(negedge txd) begin
        #(BIT_PS * 1.5);
        for (k2 = 0; k2 < 8; k2 = k2 + 1) begin b[k2] = txd; #(BIT_PS); end
        echo = {echo[8*31-1:0], (b == 8'h0A) ? "|" : b};
    end

    // RGB LED: WS2812 への 24 ビット (G・R・B) を、1 の長さ (0.6 µs より長ければ 1) で読む。
    // 送っている間に音が変わることもあるので、読み始めと読み終わりの音のどちらかと合えばよい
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
        #1e9;                                 // 1 µs 待ってから送る (例を鳴らしている間は FIFO にたまる)
        send("P"); send("A"); send("R"); send("I"); send("S"); send(" ");
        send("s"); send("o"); send("s"); send("?"); send("#");
        #6400e9;                              // 例 1 の SOS (2.4 秒)・休み 1 秒・例 2 の WHAT (2.6 秒) の後の語の間
        s2 = 1'b1; phase = 1; since = 0; #30e9 s2 = 1'b0;   // S2: 例を止める。ためた字が鳴る (約 95 単位 = 7.6 秒)
        #8600e9;                              // 15 秒 (ためた字は 14 秒ごろ鳴り終わる)
        s2 = 1'b1; phase = 2; since = 0; #30e9 s2 = 1'b0;   // S2: 例 1 から鳴らし直す
        #2900e9;                              // 例 1 の SOS が鳴り終わり、休みの中
        if (n != 0) put(letter(bits, n));     // 最後の字
        f = (nup - 1) * 1.0e12 / (t_up1 - t_up0);
        $display("聞こえた字: \"%0s\"", heard);
        $display("エコー    : \"%0s\"", echo);
        $display("短点と長点の長さ: %0.3f〜%0.3f 単位、1 単位 %0.2f ms、音 %0.1f Hz",
                 dmin, dmax, UNIT_PS / 1e9, f);
        $display("キークリックフィルタ: 最初の音の立ち上がりで 0 と ±2048 の間にいた標本 %0d = %0.2f ms", nodd, nodd / 46.875);
        $display("PARIS 1 語 (語の間を含む): %0.4f 秒 = %0.1f 単位 → %0.2f WPM", (t_p2 - t_pa) / 1e12,
                 (t_p2 - t_pa) / UNIT_PS, 60.0e12 / (t_p2 - t_pa));
        $display("LED1〜LED5 (例の番号) が合わない要素 %0d / %0d、終わりの LED1〜LED5 = %0d", nled_bad, nel, ~led_n[5:1]);
        $display("RGB LED: 読んだ色 %0d 回、赤 %0d 回、音と合わない色 %0d 回、pa_en = %b", nframe_rgb, nred, nrgb_bad, pa_en);
        $finish;
    end
endmodule
