// 16-5 の受信・返事・送信を、60 MHz で回る波形の治具につなぐ。外の相手 (PC とルータ) の役は、PC が作った RXD の波形。
// probe の並びは cases/16-05.py の SIGNALS (下のビットから) と同じ
module wave_dut (
    input clk, rst, input [3:0] stim, output [7:0] probe,
    inout pad_p, pad_m, pad_busy
);
    wire        rx_active, rx_sof, rx_valid, rx_eof, tx_start, tx_p, tx_m, tx_busy, replied;
    wire [7:0]  rx_data, rd_data;
    wire [10:0] tx_len, rd_idx;
    wire        rxd = stim[0];

    // ここから 3 つは 06-fpga/16-ethernet-10base-t/sim/05-arp-ping-20k.v と同じつなぎ方
    eth_rx u_rx (.clk(clk), .rst(rst), .rxd(rxd), .rx_active(rx_active), .rx_sof(rx_sof),
        .rx_data(rx_data), .rx_valid(rx_valid), .rx_eof(rx_eof));
    eth_reply u_reply (.clk(clk), .rst(rst), .rx_sof(rx_sof), .rx_data(rx_data), .rx_valid(rx_valid), .rx_eof(rx_eof),
        .tx_start(tx_start), .tx_len(tx_len), .rd_idx(rd_idx), .rd_data(rd_data), .tx_busy(tx_busy), .replied(replied));
    eth_tx u_tx (.clk(clk), .rst(rst), .start(tx_start), .len(tx_len),
        .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(tx_p), .tx_m(tx_m), .busy(tx_busy));

    wire pin_p, pin_m, pin_busy;
    hw_pin u_p (.clk(clk), .d(tx_p),    .pad(pad_p),    .q(pin_p));
    hw_pin u_m (.clk(clk), .d(tx_m),    .pad(pad_m),    .q(pin_m));
    hw_pin u_b (.clk(clk), .d(tx_busy), .pad(pad_busy), .q(pin_busy));
    assign probe = {rxd, replied, rx_active, pin_busy, pin_m, pin_p, tx_m, tx_p};
endmodule

module hw_top (
    input  clk, rxd,          // ボードの 27 MHz と、USB シリアル (PC → FPGA)。題の RXD のピン (IO41) は使わない
    output txd,
    inout  tx_p, tx_m, tx_busy
);
    wire clk60, dut_rst, wave_txd;
    wire [3:0] stim;
    wire [7:0] probe;
    pll60 u_pll (.clock_in(clk), .clock_out(clk60), .locked());
    wave_dut u_dut (.clk(clk60), .rst(dut_rst), .stim(stim), .probe(probe), .pad_p(tx_p), .pad_m(tx_m), .pad_busy(tx_busy));
    hw_wave #(.SW(4), .PW(8), .AW(14), .CLK_HZ(60_000_000)) u_wave (
        .clk(clk60), .rxd(rxd), .txd(wave_txd), .dut_rst(dut_rst), .stim(stim), .probe(probe));
    // 線を切る回数の上限は外す。送るのは治具だけで、量が決まっている (10-3 と同じ)
    hw_handover #(.ID_LEN(4), .ID("16-5"), .BUILD(`HW_BUILD), .LIMIT(17'h10000),
                  .CLK_HZ(60_000_000), .EVERY(60_000_000), .LOW_MAX(60_000)) u_id (
        .clk(clk60), .rxd(rxd), .dut_txd(wave_txd), .txd(txd));
endmodule
