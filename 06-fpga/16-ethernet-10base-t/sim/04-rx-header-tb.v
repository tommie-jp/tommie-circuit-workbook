// 送信 (eth_tx) で 4 個のフレームを作って受信 (eth_rx + eth_hdr) に入れ、UART に出た行を読んで表示する。
//   1 個め: ブロードキャスト (16-2 のフレーム)      → 行が出て OK
//   2 個め: よその MAC (02:00:00:00:00:99) 宛て       → 行が出ない
//   3 個め: 自分の MAC (02:00:00:00:00:02) 宛て       → 行が出て OK
//   4 個め: ブロードキャスト。線の上で 1 ビットを反転  → 行が出て NG
`timescale 1ps / 1ps
module tb_hdr;
    localparam integer HALF = 8333;
    localparam integer BIT_CLK = 521;          // 60 MHz ÷ 115,200 bps を四捨五入

    reg clk = 1'b0;
    reg rst = 1'b1;
    reg start = 1'b0;
    wire tx_p;
    wire tx_m;
    wire busy;
    wire [10:0] rd_idx;
    reg  [7:0]  rd_data;
    reg  [7:0]  frame [0:63];
    reg  [47:0] dst;
    reg         rxd = 1'b0;
    integer     n = 0;
    integer     sent = 0;
    integer     t0 = 0;
    wire        rx_active;
    wire        rx_sof;
    wire [7:0]  rx_data;
    wire        rx_valid;
    wire        rx_eof;
    wire        txd;
    wire        good;
    integer     goods = 0;

    eth_tx #(.INTERVAL_SYM(8000)) tx (.clk(clk), .rst(rst), .start(start), .len(11'd60),
        .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(tx_p), .tx_m(tx_m), .busy(busy));
    eth_rx rx (.clk(clk), .rst(rst), .rxd(rxd), .rx_active(rx_active), .rx_sof(rx_sof),
        .rx_data(rx_data), .rx_valid(rx_valid), .rx_eof(rx_eof));
    eth_hdr hdr (.clk(clk), .rst(rst), .rx_sof(rx_sof), .rx_data(rx_data), .rx_valid(rx_valid),
        .rx_eof(rx_eof), .txd(txd), .good(good));

    always #(HALF) clk = ~clk;

    // 4 個のフレームを 5 ms (300,000 クロック) おきに送る。行を送るのに 4.1 ms かかるので、それより長くあける
    always @(posedge clk) begin
        n <= n + 1;
        start <= 1'b0;
        if (n % 300000 == 2000 && sent < 4) begin
            start <= 1'b1;
            sent  <= sent + 1;
            t0    <= n;
            dst   <= (sent == 1) ? 48'h0200_0000_0099 : (sent == 2) ? 48'h0200_0000_0002 : 48'hFFFF_FFFF_FFFF;
        end
        rd_data <= (rd_idx < 11'd6) ? dst[8 * (5 - rd_idx[2:0]) +: 8] : frame[rd_idx[5:0]];
        // 受信回路のモデル。4 個めだけ、データの途中の 1 ビット (2 シンボル = 6 クロック) をひっくり返す
        if (tx_p)      rxd <= !(sent == 4 && n - t0 >= 1800 && n - t0 < 1806);
        else if (tx_m) rxd <=  (sent == 4 && n - t0 >= 1800 && n - t0 < 1806);
        if (good) goods <= goods + 1;
        if (n == 1500000) begin
            $display("good が 1 になった回数: %0d", goods);
            $finish;
        end
    end

    // UART を読む: スタートビットの立ち下がりから 1.5 ビット後を最初の標本にして、8 ビット取る
    reg [8*64-1:0] line = 0;
    integer        phase = -1;
    integer        nbit = 0;
    reg [7:0]      got = 8'h00;
    reg            txd_prev = 1'b1;
    always @(posedge clk) begin
        txd_prev <= txd;
        if (phase < 0) begin
            if (!rst && txd_prev && !txd) begin
                phase <= BIT_CLK + BIT_CLK / 2 - 1;
                nbit  <= 0;
            end
        end else if (phase == 0) begin
            if (nbit == 8) begin
                phase <= -1;
                if (got == 8'h0A) begin
                    $display("UART: %0s", line);
                    line <= 0;
                end else if (got != 8'h0D) line <= {line[8*63-1:0], got};
            end else begin
                got   <= {txd, got[7:1]};
                nbit  <= nbit + 1;
                phase <= BIT_CLK - 1;
            end
        end else phase <= phase - 1;
    end

    initial begin
        $readmemh("frame.hex", frame);
        #100000 rst = 1'b0;
    end
endmodule
