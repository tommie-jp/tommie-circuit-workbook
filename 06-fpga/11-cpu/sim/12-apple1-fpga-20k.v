// 11-12 の top を Tang Nano 20K に載せる包み。20K の S1 は押すと 1 なので反転して rst_n へ (8-25・15-8)
module top20k (
    input  clk,        // 4 番ピン。27 MHz
    input  btn,        // 88 番ピン。S1 (押すと 1)
    input  uart_rx,    // ヘッダの 4 番ピン。FPGA の 85 番
    output uart_tx,    // ヘッダの 3 番ピン。FPGA の 75 番
    output dbg_kbd,    // ヘッダの 1 番ピン。FPGA の 73 番
    output dbg_dsp     // ヘッダの 2 番ピン。FPGA の 74 番
);
    top u (.clk(clk), .rst_n(~btn), .uart_rx(uart_rx), .uart_tx(uart_tx),
           .dbg_kbd(dbg_kbd), .dbg_dsp(dbg_dsp));
endmodule
