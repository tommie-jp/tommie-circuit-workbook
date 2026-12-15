// 7-10 の FIFO 付きエコーを波形の治具につなぐ。同じ線を 2 つの回路に入れる。
//   a: 題のままの 16 字の FIFO。受信も送信も 1 ビット 16 クロック
//   b: FIFO を 2 字にし、送信だけ 1 ビット 24 クロックにした物。2048 クロックに入る 12 字であふれさせるため。
//      受信の刻みは CLK_HZ / (BAUD × 16) の四捨五入なので、割る数が 23.99 だと受信は 16 クロック、送信は 24 クロックになる
// probe の並びは cases/07-10.py の SIGNALS (下のビットから) と同じ
module wave_dut (input clk, rst, input [3:0] stim, output [15:0] probe);
    wire       line = stim[0];
    wire       a_txd, a_smp, a_err, b_txd, b_err;
    wire [4:0] a_level;
    wire [1:0] b_level;
    echo_fifo_top #(.CLK_HZ(16), .BAUD(1), .AW(4)) a (
        .clk(clk), .rst(rst), .rxd(line), .txd(a_txd), .smp(a_smp), .err(a_err), .level(a_level));
    echo_fifo_top #(.CLK_HZ(2399), .BAUD(100), .AW(1)) b (
        .clk(clk), .rst(rst), .rxd(line), .txd(b_txd), .smp(), .err(b_err), .level(b_level));
    assign probe = {3'b000, line, b_level, b_err, b_txd, a_level, a_smp, a_err, a_txd};
endmodule

module hw_top (input clk, rxd, output txd);
    wire dut_rst, wave_txd;
    wire [4-1:0] stim;
    wire [16-1:0] probe;
    wave_dut u_dut (.clk(clk), .rst(dut_rst), .stim(stim), .probe(probe));
    hw_wave #(.SW(4), .PW(16), .AW(11)) u_wave (.clk(clk), .rxd(rxd), .txd(wave_txd), .dut_rst(dut_rst), .stim(stim), .probe(probe));
    // 線を切る回数の上限は外す (17 ビットの数には 16 ビットの数え上げが届かない)。送るのは治具だけで、量が決まっている
    hw_handover #(.ID_LEN(4), .ID("7-10"), .BUILD(`HW_BUILD), .LIMIT(17'h10000)) u_id (
        .clk(clk), .rxd(rxd), .dut_txd(wave_txd), .txd(txd));
endmodule
