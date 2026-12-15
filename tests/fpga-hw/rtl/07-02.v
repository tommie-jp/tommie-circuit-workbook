// 7-2 の UART 受信を波形の治具につなぐ。1 ビット 16 クロックにして、線を読む位置をクロック単位で見る。
// probe の並びは cases/07-02.py の SIGNALS (下のビットから) と同じ
module wave_dut (input clk, rst, input [3:0] stim, output [11:0] probe);
    wire       line = stim[0];
    wire [7:0] data;
    wire       valid, frame_err, sample;
    uart_rx #(.CLK_HZ(16), .BAUD(1)) u (
        .clk(clk), .rst(rst), .rxd(line), .data(data), .valid(valid), .frame_err(frame_err), .sample(sample));
    assign probe = {stim[0], sample, frame_err, valid, data};
endmodule

module hw_top (input clk, rxd, output txd);
    wire dut_rst, wave_txd;
    wire [4-1:0] stim;
    wire [12-1:0] probe;
    wave_dut u_dut (.clk(clk), .rst(dut_rst), .stim(stim), .probe(probe));
    hw_wave #(.SW(4), .PW(12)) u_wave (.clk(clk), .rxd(rxd), .txd(wave_txd), .dut_rst(dut_rst), .stim(stim), .probe(probe));
    // 線を切る回数の上限は外す (17 ビットの数には 16 ビットの数え上げが届かない)。送るのは治具だけで、量が決まっている
    hw_handover #(.ID_LEN(3), .ID("7-2"), .BUILD(`HW_BUILD), .LIMIT(17'h10000)) u_id (
        .clk(clk), .rxd(rxd), .dut_txd(wave_txd), .txd(txd));
endmodule
