// 送信 (16-2 の eth_tx) の出力を受信 (eth_rx) に戻し、受けたバイトを送ったフレームと突き合わせる。
// 送る側と受ける側のクロックは別々に作り、RX_HALF で受ける側の速さをずらす (8333 ps が同じ速さ)。
// IDLE_LOW = 1 のときは、線が黙って 300 ns たつと RXD が L に戻る (相手のトランスの振り戻しを真似る)
`timescale 1ps / 1ps
module tb_rx;
    parameter integer TX_HALF  = 8333;
    parameter integer RX_HALF  = 8333;
    parameter integer IDLE_LOW = 0;

    reg clk_tx = 1'b0;
    reg clk_rx = 1'b0;
    reg rst = 1'b1;
    reg start = 1'b0;
    wire tx_p;
    wire tx_m;
    wire busy;
    wire [10:0] rd_idx;
    reg  [7:0]  rd_data;
    reg  [7:0]  frame [0:63];
    reg  [7:0]  fcs [0:3];
    reg         rxd = 1'b0;
    integer     quiet = 0;       // 線が黙ってからの送る側のクロックの数
    integer     n = 0;
    wire        rx_active;
    wire        rx_sof;
    wire [7:0]  rx_data;
    wire        rx_valid;
    wire        rx_eof;
    integer     count = 0;
    integer     wrong = 0;
    integer     frames = 0;
    integer     nlp = 0;
    reg         prev_p = 1'b0;

    eth_tx #(.INTERVAL_SYM(8000)) tx (.clk(clk_tx), .rst(rst), .start(start), .len(11'd60),
        .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(tx_p), .tx_m(tx_m), .busy(busy));
    eth_rx rx (.clk(clk_rx), .rst(rst), .rxd(rxd), .rx_active(rx_active), .rx_sof(rx_sof),
        .rx_data(rx_data), .rx_valid(rx_valid), .rx_eof(rx_eof));

    always #(TX_HALF) clk_tx = ~clk_tx;
    always #(RX_HALF) clk_rx = ~clk_rx;

    // 受信回路のモデル: 差動が正なら H、負なら L、0 V (アイドル) なら前の値を保つ
    always @(posedge clk_tx) begin
        rd_data <= frame[rd_idx[5:0]];
        n <= n + 1;
        start <= (n == 2000) || (n == 40000);
        quiet <= (tx_p || tx_m) ? 0 : quiet + 1;
        if (tx_p)      rxd <= 1'b1;
        else if (tx_m) rxd <= 1'b0;
        else if (IDLE_LOW != 0 && quiet == 18) rxd <= 1'b0;
        prev_p <= tx_p;
        if (tx_p && !prev_p && !busy) nlp <= nlp + 1;
        if (n == 70000) begin
            $display("受けたフレーム %0d 個、違ったバイト %0d 個、その間のリンクパルス %0d 発", frames, wrong, nlp);
            $finish;
        end
    end

    always @(posedge clk_rx) begin
        if (rx_sof) count <= 0;
        if (rx_valid) begin
            count <= count + 1;
            if (count < 60 ? rx_data != frame[count[5:0]] : rx_data != fcs[count[1:0]]) wrong <= wrong + 1;
        end
        if (rx_eof) begin
            frames <= frames + 1;
            $display("フレームの終わり: %0d バイト", count);
        end
    end

    initial begin
        $readmemh("frame.hex", frame);
        fcs[0] = 8'h83; fcs[1] = 8'hfb; fcs[2] = 8'h66; fcs[3] = 8'h62;   // 16-2 で zlib.crc32 と突き合わせた FCS
        #100000 rst = 1'b0;
    end
endmodule
