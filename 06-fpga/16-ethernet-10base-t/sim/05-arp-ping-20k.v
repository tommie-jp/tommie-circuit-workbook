// Tang Nano 20K で 16-5 (と 16-6) を動かす最上位。top_reply と違うのはピンの番号だけ
module top_reply_20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rxd,        // IO41 (ヘッダの 35 番)。74HC14 の出力 (RXD)
    output tx_p,       // IO71 (ヘッダの 23 番)
    output tx_m,       // IO72 (ヘッダの 24 番)
    output tx_busy,    // IO42 (ヘッダの 36 番)。返事を送っている間 1。AD3 で応答までの時間を見る
    output uart_txd,   // 69 番ピン。ボードの USB シリアル。受けたフレームのヘッダ (16-4)
    output led_lock_n, // 15 番ピン。ボードの LED。PLL が locked したら点く
    output led_reply_n // 16 番ピン。ボードの LED。返事を 1 個送るたびに点いたり消えたりする
);
    wire        clk60;
    wire        locked;
    reg  [1:0]  rst_sync = 2'b11;
    reg         led;
    wire        rx_sof;
    wire [7:0]  rx_data;
    wire        rx_valid;
    wire        rx_eof;
    wire        tx_start;
    wire [10:0] tx_len;
    wire [10:0] rd_idx;
    wire [7:0]  rd_data;
    wire        replied;
    /* verilator lint_off UNUSEDSIGNAL */
    wire        rx_active;
    wire        good;
    /* verilator lint_on UNUSEDSIGNAL */

    pll60 pll (.clock_in(clk), .clock_out(clk60), .locked(locked));

    always @(posedge clk60) begin
        rst_sync <= {rst_sync[0], ~locked};
        if (rst_sync[1])  led <= 1'b0;
        else if (replied) led <= ~led;
    end

    eth_rx rx (.clk(clk60), .rst(rst_sync[1]), .rxd(rxd), .rx_active(rx_active), .rx_sof(rx_sof),
               .rx_data(rx_data), .rx_valid(rx_valid), .rx_eof(rx_eof));

    eth_hdr hdr (.clk(clk60), .rst(rst_sync[1]), .rx_sof(rx_sof), .rx_data(rx_data), .rx_valid(rx_valid),
                 .rx_eof(rx_eof), .txd(uart_txd), .good(good));

    eth_reply reply (.clk(clk60), .rst(rst_sync[1]), .rx_sof(rx_sof), .rx_data(rx_data), .rx_valid(rx_valid),
                     .rx_eof(rx_eof), .tx_start(tx_start), .tx_len(tx_len), .rd_idx(rd_idx), .rd_data(rd_data),
                     .tx_busy(tx_busy), .replied(replied));

    eth_tx tx (.clk(clk60), .rst(rst_sync[1]), .start(tx_start), .len(tx_len),
               .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(tx_p), .tx_m(tx_m), .busy(tx_busy));

    assign led_lock_n  = ~locked;
    assign led_reply_n = ~led;
endmodule
