// Tang Nano 20K で 16-2 のフレームを送る最上位。top_tx と違うのはピンの番号だけ
module top_tx_20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    output tx_p,       // IO71 (ヘッダの並び 23)。R2 (47 Ω) を通って RJ45 のピン 1
    output tx_m,       // IO72 (ヘッダの並び 24)。R1 (47 Ω) を通って RJ45 のピン 2
    output tx_busy,    // IO42 (ヘッダの並び 36)。フレームを送っている間 1。AD3 のトリガに使う
    output led_lock_n, // 15 番ピン。ボードの LED。PLL が locked したら点く
    output led_tx_n    // 16 番ピン。ボードの LED。フレームを送るたびに点いたり消えたりする
);
    localparam FRAME_LEN  = 11'd60;          // 宛先 MAC から UDP のデータまで
    localparam PERIOD_CLK = 26'd60_000_000;  // 1 秒

    wire        clk60;
    wire        locked;
    wire [10:0] rd_idx;
    reg  [7:0]  rd_data;
    reg  [1:0]  rst_sync = 2'b11;
    reg  [25:0] timer;
    reg         start;
    reg         led;
    reg  [7:0]  frame [0:63];

    initial $readmemh("frame.hex", frame);

    pll60 pll (.clock_in(clk), .clock_out(clk60), .locked(locked));

    always @(posedge clk60) begin
        rst_sync <= {rst_sync[0], ~locked};
        rd_data  <= frame[rd_idx[5:0]];
        if (rst_sync[1]) begin
            timer <= 26'd0;
            start <= 1'b0;
            led   <= 1'b0;
        end else begin
            start <= (timer == PERIOD_CLK - 26'd1);
            timer <= (timer == PERIOD_CLK - 26'd1) ? 26'd0 : timer + 26'd1;
            if (start) led <= ~led;
        end
    end

    eth_tx tx (.clk(clk60), .rst(rst_sync[1]), .start(start), .len(FRAME_LEN),
               .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(tx_p), .tx_m(tx_m), .busy(tx_busy));

    assign led_lock_n = ~locked;
    assign led_tx_n   = ~led;
endmodule
