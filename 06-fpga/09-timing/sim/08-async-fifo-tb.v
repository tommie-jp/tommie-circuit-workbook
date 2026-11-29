// tb_afifo.v  27 MHz で書き、10.125 MHz で読む。40 個が順に欠けずに届くかを見る。
// 後半は、位置の各ビットが少しずつずれて届いたとき、受けた側が読みうる値を、2 進とグレイで数える
`timescale 1ns/1ps
module tb_afifo;
    localparam real HW = 18.5185;      // 書くクロックの半周期 (27 MHz)
    localparam real HR = 49.3827;      // 読むクロックの半周期 (10.125 MHz)
    localparam N = 40;

    reg wclk = 0, rclk = 0, winc = 0, rinc = 0;
    reg  [7:0] wdata = 0;
    wire [7:0] rdata;
    wire wfull, rempty;
    integer n_w = 0, n_r = 0, n_bad = 0, n_full = 0, n_empty = 0, max_occ = 0;

    async_fifo #(.DW(8), .AW(3)) u (
        .wclk(wclk), .winc(winc), .wdata(wdata), .wfull(wfull),
        .rclk(rclk), .rinc(rinc), .rdata(rdata), .rempty(rempty));

    always #(HW) wclk = ~wclk;
    initial begin
        #5.0;                          // 読むクロックの位相をずらす (仮に 5 ns)
        forever #(HR) rclk = ~rclk;
    end

    // 書く側: 満杯でなければ毎クロック書く。値は 0, 1, 2, …
    always @(posedge wclk) begin
        if (winc && !wfull) begin
            n_w = n_w + 1;
            if (n_w - n_r > max_occ) max_occ = n_w - n_r;   // 中にある数の最大
        end
        if (winc && wfull) n_full = n_full + 1;
        #1;
        winc  = (n_w < N);
        wdata = n_w;
    end

    // 読む側: 空でなければ毎クロック読み、値が順番どおりかを見る
    always @(posedge rclk) begin
        if (rinc && !rempty) begin
            if (rdata !== n_r[7:0]) n_bad = n_bad + 1;
            if (n_r < 3 || n_r >= N - 2)
                $display("%8.1f ns: %0d 個目を読んだ (値 %0d)", $realtime, n_r + 1, rdata);
            n_r = n_r + 1;
        end
        if (rempty) n_empty = n_empty + 1;
        #1;
        rinc = 1;
    end

    // 4 ビットの位置が k → k+1 と変わるとき、各ビットが別々の時刻に届くと、
    // 途中で読める値は「変わったビットのうち、届いた物と届いていない物の組み合わせ」になる
    function integer n_seen(input [3:0] a, input [3:0] b);
        integer m, cnt;
        reg [3:0] d;
        begin
            d = a ^ b;                 // 変わるビット
            cnt = 0;
            for (m = 0; m < 16; m = m + 1)
                if ((m & ~d) == 0) cnt = cnt + 1;
            n_seen = cnt;              // 読みうる値の数 = 2^(変わるビットの数)
        end
    endfunction

    integer k, worst_b, worst_g, nb, ng;
    initial begin
        $dumpfile("afifo.vcd");
        $dumpvars(0, tb_afifo);
        wait (n_r == N);
        #200;
        $display("書いた %0d 個、読んだ %0d 個、順番の違い %0d 個", n_w, n_r, n_bad);
        $display("中にあった数の最大 %0d 個 (深さ 8)", max_occ);
        $display("満杯で待った書くクロック %0d 回、空で待った読むクロック %0d 回", n_full, n_empty);
        worst_b = 0; worst_g = 0;
        for (k = 0; k < 16; k = k + 1) begin
            nb = n_seen(k, (k + 1) % 16);
            ng = n_seen((k >> 1) ^ k, (((k + 1) % 16) >> 1) ^ ((k + 1) % 16));
            if (nb > worst_b) worst_b = nb;
            if (ng > worst_g) worst_g = ng;
            if (k == 7 || k == 15)
                $display("位置 %0d → %0d: 2 進なら %0d 通り、グレイなら %0d 通りの値を読みうる",
                         k, (k + 1) % 16, nb, ng);
        end
        $display("16 回の進みで一番多いのは 2 進 %0d 通り、グレイ %0d 通り", worst_b, worst_g);
        $finish;
    end
endmodule
