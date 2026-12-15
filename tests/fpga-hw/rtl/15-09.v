// 15-9 の確認用の最上位 (top_mon) に名乗りを足した包み。rxd は、名乗りから top_mon の行へ切り替える合図だけに使う
module hw_top (
    input        clk, clk0, clk1, clk2, rxd,
    output       mon0, mon1, mon2, txd,
    output [3:0] led_n
);
    wire dut_txd;
    top_mon u_dut (.clk(clk), .clk0(clk0), .clk1(clk1), .clk2(clk2),
                   .mon0(mon0), .mon1(mon1), .mon2(mon2), .led_n(led_n), .txd(dut_txd));
    hw_handover #(.ID_LEN(4), .ID("15-9"), .BUILD(`HW_BUILD)) u_id (.clk(clk), .rxd(rxd), .dut_txd(dut_txd), .txd(txd));
endmodule
