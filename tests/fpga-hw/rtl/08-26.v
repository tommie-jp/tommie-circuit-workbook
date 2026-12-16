// 8-26 の 20K の最上位 (top20k) をそのまま載せ、両方の線の見張りを JTAG で読む包み。
// 端子は top20k と同じで、8-26 の制約ファイルをそのまま使う。値の並びは cases/08-26.py の JTAG
module hw_top (
    input  clk, btn, rxd,
    output txd, err_n, rxd_mon, txd_mon
);
    wire dut_txd, cut;
    wire [31:0] rxd_falls, rxd_low, txd_falls, txd_low;
    top20k u_dut (.clk(clk), .btn(btn), .rxd(rxd), .txd(dut_txd), .err_n(err_n), .rxd_mon(rxd_mon), .txd_mon(txd_mon));
    hw_line u_rx (.clk(clk), .in(rxd), .out(), .falls(rxd_falls), .min_low(rxd_low), .cut());
    hw_line u_tx (.clk(clk), .in(dut_txd), .out(txd), .falls(txd_falls), .min_low(txd_low), .cut(cut));
    hw_jtag #(.N(5), .ID("8-26"), .BUILD(`HW_BUILD)) u_jtag (
        .clk(clk), .values({30'd0, cut, err_n, txd_low, txd_falls, rxd_low, rxd_falls}));
endmodule
