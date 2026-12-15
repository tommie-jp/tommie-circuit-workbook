// 10-3 の FIFO を波形の治具につなぐ。probe の並びは cases/10-03.py の SIGNALS (下のビットから) と同じ
module wave_dut (input clk, rst, input [7:0] stim, output [15:0] probe);
    wire [3:0] din  = stim[3:0];
    wire       push = stim[4];
    wire       pop  = stim[5];
    wire       clr  = stim[6];
    wire [3:0] dout;
    wire       full, empty;
    wire [2:0] count;
    fifo4x4 u (.clk(clk), .rst(rst | clr), .push(push), .din(din), .pop(pop),
               .dout(dout), .full(full), .empty(empty), .count(count));
    assign probe = {stim[6:0], count, empty, full, dout};
endmodule

module hw_top (input clk, rxd, output txd);
    wire dut_rst, wave_txd;
    wire [8-1:0] stim;
    wire [16-1:0] probe;
    wave_dut u_dut (.clk(clk), .rst(dut_rst), .stim(stim), .probe(probe));
    hw_wave #(.SW(8), .PW(16)) u_wave (.clk(clk), .rxd(rxd), .txd(wave_txd), .dut_rst(dut_rst), .stim(stim), .probe(probe));
    // 線を切る回数の上限は外す (17 ビットの数には 16 ビットの数え上げが届かない)。送るのは治具だけで、量が決まっている
    hw_handover #(.ID_LEN(4), .ID("10-3"), .BUILD(`HW_BUILD), .LIMIT(17'h10000)) u_id (
        .clk(clk), .rxd(rxd), .dut_txd(wave_txd), .txd(txd));
endmodule
