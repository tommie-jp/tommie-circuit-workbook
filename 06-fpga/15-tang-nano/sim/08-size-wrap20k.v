// 9K の最上位を Verilog を変えずに 20K に載せるための包み。20K のボタンは押すと 1 なので、反転して rst_n に渡す (8-25)。
// 使う物だけを `define で選ぶ (yosys の read_verilog -D)
`ifdef WRAP_ECHO
// 8-26 のエコー。AD3 へ出す写し (rxd_mon・txd_mon) は 20K ではつながない
module top20k (
    input  clk,        // 4 番ピン。27 MHz
    input  btn,        // 88 番ピン。S1 (押すと 1)
    input  rxd,        // 70 番ピン。PC → FPGA
    output txd,        // 69 番ピン。FPGA → PC
    output err_n       // 15 番ピン。LED (0 で点く)
);
    /* verilator lint_off PINCONNECTEMPTY */
    top u (.clk(clk), .rst_n(~btn), .rxd(rxd), .txd(txd), .err_n(err_n), .rxd_mon(), .txd_mon());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
`endif
`ifdef WRAP_HDMI
// 8-19 の HDMI のカラーバー
module top20k (
    input        clk,
    input        btn,
    output       tmds_clk_p,   // 33・34 番ピン
    output       tmds_clk_n,
    output [2:0] tmds_d_p,     // 35・36 / 37・38 / 39・40 番ピン
    output [2:0] tmds_d_n
);
    top_hdmi u (.clk(clk), .rst_n(~btn), .tmds_clk_p(tmds_clk_p), .tmds_clk_n(tmds_clk_n),
                .tmds_d_p(tmds_d_p), .tmds_d_n(tmds_d_n));
endmodule
`endif
`ifdef WRAP_RV
// 11-17 の PicoRV32
module top20k (
    input  clk,
    input  btn,
    output uart_tx,    // 69 番ピン
    output pin0,       // 15 番ピン。LED
    output dbg_trap    // 16 番ピン。LED
);
    top u (.clk(clk), .rst_n(~btn), .uart_tx(uart_tx), .pin0(pin0), .dbg_trap(dbg_trap));
endmodule
`endif
