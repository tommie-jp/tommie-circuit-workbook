// 8-16 の 20K の最上位 (top_ila_20k) に名乗りを足した包み。端子は題と同じで、8-16 の制約ファイルをそのまま使う
module hw_top (
    input        clk, rst, rxd,
    output       out_3m, out_1m, out_100k, txd,
    output [1:0] led_n
);
    wire dut_txd;
    top_ila_20k u_dut (.clk(clk), .rst(rst), .out_3m(out_3m), .out_1m(out_1m), .out_100k(out_100k),
                       .rxd(rxd), .txd(dut_txd), .led_n(led_n));
    // 線を切る回数の上限は外す (17 ビットの数には 16 ビットの数え上げが届かない)。la が送るのは 1 回に 4,097 字までと決まっている
    hw_handover #(.ID_LEN(4), .ID("8-16"), .BUILD(`HW_BUILD), .LIMIT(17'h10000)) u_id (
        .clk(clk), .rxd(rxd), .dut_txd(dut_txd), .txd(txd));
endmodule
