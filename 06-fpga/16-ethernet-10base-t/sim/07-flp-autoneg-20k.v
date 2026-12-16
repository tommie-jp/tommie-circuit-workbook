// Tang Nano 20K で 16-7 を動かす最上位。top_an と違うのはピンの番号だけ
module top_an_20k (
    input  clk,         // 4 番ピン。ボードの 27 MHz
    input  rxd,         // IO41 (ヘッダの並び 35)。74HC14 の出力 (RXD)
    output tx_p,        // IO71 (ヘッダの並び 23)
    output tx_m,        // IO72 (ヘッダの並び 24)
    output tx_busy,     // IO42 (ヘッダの並び 36)。返事を送っている間 1
    output uart_txd,    // 69 番ピン。ボードの USB シリアル。受けたフレームのヘッダ (16-4)
    output led_lock_n,  // 15 番ピン。ボードの LED。PLL が locked したら点く
    output led_reply_n, // 16 番ピン。ボードの LED。返事を 1 個送るたびに点いたり消えたりする
    output led_done_n,  // 17 番ピン。ボードの LED。ネゴシエーションが終わったら点く
    output led_fd_n     // 18 番ピン。ボードの LED。全二重で合意したら点く
);
    wire        clk60;
    wire        locked;
    reg  [1:0]  rst_sync = 2'b11;
    reg         led;
    wire        an_p;
    wire        an_done;
    wire        an_fd;
    wire        eth_p;
    wire        eth_m;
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
    wire [15:0] partner;
    /* verilator lint_on UNUSEDSIGNAL */

    wire rst     = rst_sync[1];
    wire rst_eth = rst | ~an_done;      // ネゴシエーションが終わるまで、フレームの回路は止めておく

    pll60 pll (.clock_in(clk), .clock_out(clk60), .locked(locked));

    always @(posedge clk60) begin
        rst_sync <= {rst_sync[0], ~locked};
        if (rst)          led <= 1'b0;
        else if (replied) led <= ~led;
    end

    flp_an an (.clk(clk60), .rst(rst), .rxd(rxd), .tx_p(an_p),
               .done(an_done), .full_duplex(an_fd), .partner(partner));

    eth_rx rx (.clk(clk60), .rst(rst_eth), .rxd(rxd), .rx_active(rx_active), .rx_sof(rx_sof),
               .rx_data(rx_data), .rx_valid(rx_valid), .rx_eof(rx_eof));

    eth_hdr hdr (.clk(clk60), .rst(rst_eth), .rx_sof(rx_sof), .rx_data(rx_data), .rx_valid(rx_valid),
                 .rx_eof(rx_eof), .txd(uart_txd), .good(good));

    eth_reply reply (.clk(clk60), .rst(rst_eth), .rx_sof(rx_sof), .rx_data(rx_data), .rx_valid(rx_valid),
                     .rx_eof(rx_eof), .tx_start(tx_start), .tx_len(tx_len), .rd_idx(rd_idx), .rd_data(rd_data),
                     .tx_busy(tx_busy), .replied(replied));

    eth_tx tx (.clk(clk60), .rst(rst_eth), .start(tx_start), .len(tx_len),
               .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(eth_p), .tx_m(eth_m), .busy(tx_busy));

    // 終わるまでは FLP、終わったらリンクパルスとフレーム
    assign tx_p = an_done ? eth_p : an_p;
    assign tx_m = an_done ? eth_m : 1'b0;

    assign led_lock_n  = ~locked;
    assign led_reply_n = ~led;
    assign led_done_n  = ~an_done;
    assign led_fd_n    = ~an_fd;
endmodule
