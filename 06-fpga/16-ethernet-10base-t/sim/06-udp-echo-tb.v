// PC の役の送信 (pc) が 5 個のフレームを送り、回路 (eth_rx + eth_reply + eth_tx) の返事を dump.txt に書き出す。
//   1 個め: 自分の IP (192.168.1.251) を尋ねる ARP → ARP の応答
//   2 個め: ping (エコー要求 74 バイト)          → エコー応答
//   3 個め: ポート 9999 宛ての UDP               → 答えない
//   4 個め: ポート 1234 宛ての UDP (69 バイト)   → 同じデータの UDP
//   5 個め: データ 1,472 バイトの UDP (1,514 バイト。1 フレームの最大) → 同じデータの UDP
// 読み下しは 05-arp-ping-frames.py check dump.txt arp ping udp udpbig
`timescale 1ps / 1ps
module tb_reply;
    localparam integer HALF = 8333;

    reg clk = 1'b0;
    reg rst = 1'b1;
    integer n = 0;
    integer fd;

    // PC の役
    reg         pc_start = 1'b0;
    reg  [10:0] pc_len = 11'd60;
    wire [10:0] pc_idx;
    reg  [7:0]  pc_data;
    reg  [7:0]  pc_mem [0:2047];
    wire        pc_p;
    wire        pc_m;
    wire        pc_busy;
    reg         pc_busy_q = 1'b0;
    integer     pc_end = 0;

    // 回路
    reg         rxd = 1'b0;
    wire        rx_active;
    wire        rx_sof;
    wire [7:0]  rx_data;
    wire        rx_valid;
    wire        rx_eof;
    wire        tx_start;
    wire [10:0] tx_len;
    wire [10:0] rd_idx;
    wire [7:0]  rd_data;
    wire        tx_p;
    wire        tx_m;
    wire        tx_busy;
    reg         tx_busy_q = 1'b0;
    wire        replied;
    integer     replies = 0;

    eth_tx #(.INTERVAL_SYM(8000)) pc (.clk(clk), .rst(rst), .start(pc_start), .len(pc_len),
        .rd_idx(pc_idx), .rd_data(pc_data), .tx_p(pc_p), .tx_m(pc_m), .busy(pc_busy));

    eth_rx rx (.clk(clk), .rst(rst), .rxd(rxd), .rx_active(rx_active), .rx_sof(rx_sof),
        .rx_data(rx_data), .rx_valid(rx_valid), .rx_eof(rx_eof));
    eth_reply reply (.clk(clk), .rst(rst), .rx_sof(rx_sof), .rx_data(rx_data), .rx_valid(rx_valid), .rx_eof(rx_eof),
        .tx_start(tx_start), .tx_len(tx_len), .rd_idx(rd_idx), .rd_data(rd_data), .tx_busy(tx_busy), .replied(replied));
    eth_tx #(.INTERVAL_SYM(320000)) tx (.clk(clk), .rst(rst), .start(tx_start), .len(tx_len),
        .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(tx_p), .tx_m(tx_m), .busy(tx_busy));

    always #(HALF) clk = ~clk;

    always @(posedge clk) begin
        n <= n + 1;
        pc_data <= pc_mem[pc_idx];
        if (pc_p)      rxd <= 1'b1;
        else if (pc_m) rxd <= 1'b0;
        if (n >= 100) $fwrite(fd, "%b%b\n", tx_p, tx_m);

        pc_start <= 1'b0;
        if (n == 1000)  begin $readmemh("arp.hex",     pc_mem); pc_len <= 11'd60; pc_start <= 1'b1; end
        if (n == 12000) begin $readmemh("ping.hex",    pc_mem); pc_len <= 11'd74; pc_start <= 1'b1; end
        if (n == 24000) begin $readmemh("udp9999.hex", pc_mem); pc_len <= 11'd69; pc_start <= 1'b1; end
        if (n == 36000) begin $readmemh("udp.hex",     pc_mem); pc_len <= 11'd69; pc_start <= 1'b1; end
        if (n == 48000) begin $readmemh("udpbig.hex",  pc_mem); pc_len <= 11'd1514; pc_start <= 1'b1; end

        pc_busy_q <= pc_busy;
        tx_busy_q <= tx_busy;
        if (!pc_busy && pc_busy_q) pc_end <= n;
        if (tx_busy && !tx_busy_q)
            $display("返事を送り始めた: PC のフレームの終わりから %0d クロック、長さ %0d バイト", n - pc_end, tx_len);
        if (!tx_busy && tx_busy_q) $display("返事を送り終えた: %0d クロックめ", n);
        if (replied) replies <= replies + 1;
        if (n == 210000) begin
            $display("返事の数: %0d", replies);
            $fclose(fd);
            $finish;
        end
    end

    initial begin
        fd = $fopen("dump.txt", "w");
        #100000 rst = 1'b0;
    end
endmodule
