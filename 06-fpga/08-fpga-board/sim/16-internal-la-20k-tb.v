// top_ila_20k (Tang Nano 20K。rst は 1 でリセット) を 27 MHz で回し、PC の代わりに設定を送って、返ってきた 4097 バイトから中の信号を読む。
// 1. 27 MS/s (div 1)・out_100k (ch2) の立ち上がりでトリガ・前に 16 個
// 2. 1 MS/s (div 27)・同じトリガ。3 MHz の out_3m は 27 クロックおきに同じ所を読むので、動かないように見える
module tb_ila_20k;
    reg        clk = 0;
    reg        rst = 1;
    reg        rxd = 1;
    wire       txd, out_3m, out_1m, out_100k;
    wire [1:0] led_n;
    integer    errors = 0;

    top_ila_20k dut (.clk(clk), .rst(rst), .out_3m(out_3m), .out_1m(out_1m), .out_100k(out_100k),
                     .rxd(rxd), .txd(txd), .led_n(led_n));

    always #1 clk = ~clk;

    localparam integer BIT = 234;             // 27 MHz ÷ 115 200 bps (12-6 の uart_tx と同じ)
    localparam integer N   = 4096;

    task clocks(input integer n);
        repeat (n) @(posedge clk);
    endtask

    task pc_send(input [7:0] c);
        integer i;
        begin
            rxd = 0; clocks(BIT);
            for (i = 0; i < 8; i = i + 1) begin rxd = c[i]; clocks(BIT); end
            rxd = 1; clocks(BIT);
        end
    endtask

    task arm(input [15:0] div, input [7:0] edge_cfg, input [15:0] pre);
        begin
            pc_send("A");
            pc_send(div[15:8]); pc_send(div[7:0]);
            pc_send(8'h00);     pc_send(8'h00);     pc_send(edge_cfg);   // パターンは使わない
            pc_send(pre[15:8]); pc_send(pre[7:0]);
        end
    endtask

    reg [7:0] got [0:N];
    integer   ngot = 0;
    always begin : rx_pc
        integer b;
        reg [7:0] c;
        @(negedge txd);
        clocks(BIT / 2);
        if (!txd) begin
            for (b = 0; b < 8; b = b + 1) begin clocks(BIT); c[b] = txd; end
            clocks(BIT);
            if (ngot <= N) got[ngot] = c;
            ngot = ngot + 1;
        end
    end

    task wait_dump;
        begin
            while (ngot < N + 1) clocks(1000);
            clocks(BIT * 2);
        end
    endtask

    task check(input cond, input [8*56-1:0] what);
        if (!cond) begin $display("NG %0s", what); errors = errors + 1; end
        else             $display("ok %0s", what);
    endtask

    // 並び (got[1..N]) の中で、ch の立ち上がりの間隔と H の長さを数える
    integer i, rises, first, last, gap_bad, hsum, tick_bad, p3n, p3_bad, d0;
    task scan(input integer ch, input integer period);
        begin
            rises = 0; first = -1; last = -1; gap_bad = 0; hsum = 0;
            for (i = 1; i < N; i = i + 1) begin
                if (!got[i][ch] && got[1 + i][ch]) begin
                    if (last >= 0 && i - last != period) gap_bad = gap_bad + 1;
                    if (first < 0) first = i;
                    last = i; rises = rises + 1;
                end
                if (got[i][ch]) hsum = hsum + 1;
            end
        end
    endtask

    initial begin
        clocks(20);
        rst = 0;
        clocks(20);

        // ---- 1. 27 MS/s
        ngot = 0; arm(16'd1, 8'h82, 16'd16);            // edge: bit7 = 有効、ch2
        wait_dump;
        check(ngot == N + 1 && got[0] == "D", "1: 'D' + 4096 bytes");
        check(!got[1 + 15][2] && got[1 + 16][2], "1: ch2 (out_100k) rises at sample[16]");
        check(got[1 + 16][0] && got[1 + 16][1], "1: out_3m and out_1m rise together with out_100k");
        tick_bad = 0;
        for (i = 1; i < N; i = i + 1)
            if (got[1 + i][7:4] !== got[i][7:4] + 4'd1) tick_bad = tick_bad + 1;
        check(tick_bad == 0, "1: tick +1 per sample (27 MS/s = every clock)");
        scan(0, 9);
        $display("   out_3m  : rises %0d, every 9 samples bad %0d", rises, gap_bad);
        check(gap_bad == 0, "1: out_3m period 9 samples");
        scan(1, 27);
        $display("   out_1m  : rises %0d, every 27 samples bad %0d", rises, gap_bad);
        check(gap_bad == 0, "1: out_1m period 27 samples");
        scan(2, 270);
        $display("   out_100k: rises %0d, every 270 samples bad %0d", rises, gap_bad);
        check(gap_bad == 0, "1: out_100k period 270 samples");
        p3n = 0; p3_bad = 0;
        for (i = 1; i <= N; i = i + 1)
            if (got[i][3]) begin
                p3n = p3n + 1;
                if (i == 1 || got[i - 1][3] || !got[i][0] || (i > 1 && got[i - 1][0])) p3_bad = p3_bad + 1;
            end
        $display("   p3      : %0d pulses, each 1 sample wide right at out_3m rise (bad %0d)", p3n, p3_bad);
        check(p3_bad == 0, "1: p3 = 1 sample after each out_3m rise");
        $display("   sample[14..20] (hex) = %h %h %h %h %h %h %h", got[15], got[16], got[17], got[18], got[19], got[20], got[21]);

        // ---- 2. 1 MS/s で同じ所を見る
        ngot = 0; arm(16'd27, 8'h82, 16'd16);
        wait_dump;
        d0 = 0;
        for (i = 1; i < N; i = i + 1) if (got[i][0] != got[1 + i][0]) d0 = d0 + 1;
        $display("   1 MS/s: out_3m changes %0d times in 4096 samples", d0);
        check(d0 == 0, "2: out_3m looks constant at 1 MS/s");
        scan(2, 10);
        $display("   1 MS/s: out_100k rises %0d, every 10 samples bad %0d", rises, gap_bad);
        check(gap_bad == 0, "2: out_100k period 10 samples");

        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d", errors);
        $finish;
    end
endmodule
