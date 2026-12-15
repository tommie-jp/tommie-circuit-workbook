// 8-26 の 20K の最上位 (top20k) に名乗りを足した包み。端子は top20k と同じで、8-26 の制約ファイルをそのまま使う
module hw_top (
    input  clk, btn, rxd,
    output txd, err_n, rxd_mon, txd_mon
);
    wire dut_txd;
    top20k u_dut (.clk(clk), .btn(btn), .rxd(rxd), .txd(dut_txd), .err_n(err_n), .rxd_mon(rxd_mon), .txd_mon(txd_mon));
    hw_handover #(.ID_LEN(4), .ID("8-26"), .BUILD(`HW_BUILD)) u_id (.clk(clk), .rxd(rxd), .dut_txd(dut_txd), .txd(txd));
endmodule
