// 11-17 の top を Tang Nano 20K に載せる包み。11-12 の 20K の図 (図2・図3) のブレッドボードのまま使う。
// 20K の S1 は押すと 1 なので反転して rst_n へ (8-25・15-8)
module top20k (
    input  clk,        // 4 番ピン。27 MHz
    input  btn,        // 88 番ピン。S1 (押すと 1)
    output uart_tx,    // ヘッダの 5 番ピン。FPGA の 77 番
    output pin0,       // ヘッダの 1 番ピン。FPGA の 73 番
    output dbg_trap    // ヘッダの 2 番ピン。FPGA の 74 番
);
    top u (.clk(clk), .rst_n(~btn), .uart_tx(uart_tx), .pin0(pin0), .dbg_trap(dbg_trap));
endmodule
