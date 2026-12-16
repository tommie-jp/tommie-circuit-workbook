// 10-13 の RAM を 3 つ、同じパターンで動かす。probe の並びは cases/10-13.py の SIGNALS・WRITE・READ (下のビットから) と同じ。
//   wave_dut: 書き口も読み口も 27 MHz。16 語 (題の既定。LUT の RAM) と 256 語 (ブロック RAM)
//   cdc_dut:  wave_dut に、書き口が 27 MHz、読み口が MS5351 (別の水晶。15-9) の CLK1 の 256 語を足した物
module wave_dut (input clk, rst, input [27:0] stim, output [43:0] probe);
    wire [7:0] wdata = stim[7:0];
    wire [7:0] waddr = stim[15:8];
    wire [7:0] raddr = stim[23:16];
    wire       we    = stim[24];
    wire [7:0] rdata16, rdata256;
    sdpram #(.ABITS(4), .WIDTH(8)) u16  (.wclk(clk), .we(we), .waddr(waddr[3:0]), .wdata(wdata),
                                         .rclk(clk), .raddr(raddr[3:0]), .rdata(rdata16));
    sdpram #(.ABITS(8), .WIDTH(8)) u256 (.wclk(clk), .we(we), .waddr(waddr), .wdata(wdata),
                                         .rclk(clk), .raddr(raddr), .rdata(rdata256));
    assign probe = {3'b000, stim[24:0], rdata256, rdata16};
endmodule

module cdc_dut (input clk, rclk, rst, input [27:0] stim, output [79:0] probe);
    wire [43:0] same;
    wave_dut u_same (.clk(clk), .rst(rst), .stim(stim), .probe(same));

    wire        is_test, active, running;
    wire [10:0] rnow;
    wire [35:0] readout;
    wire [7:0]  raddr, rdata;
    sdpram #(.ABITS(8), .WIDTH(8)) u_two (.wclk(clk), .we(stim[24] && active), .waddr(stim[15:8]), .wdata(stim[7:0]),
                                          .rclk(rclk), .raddr(raddr), .rdata(rdata));
    hw_rclk_side #(.RS(8), .RP(16)) u_r (
        .clk(clk), .dut_rst(rst), .rpat_in(stim[23:16]), .is_test(is_test), .active(active), .rnow(rnow), .readout(readout),
        .rclk(rclk), .rstim(raddr), .running(running), .rprobe({raddr, rdata}));
    assign probe = {is_test ? {24'd0, active, rnow} : readout, same};
endmodule

module hw_top (input clk, clk1, rxd, output txd);
    wire dut_rst, wave_txd;
    wire [28-1:0] stim;
    wire [80-1:0] probe;
    cdc_dut u_dut (.clk(clk), .rclk(clk1), .rst(dut_rst), .stim(stim), .probe(probe));
    hw_wave #(.SW(28), .PW(80)) u_wave (.clk(clk), .rxd(rxd), .txd(wave_txd), .dut_rst(dut_rst), .stim(stim), .probe(probe));
    // 線を切る回数の上限は外す (17 ビットの数には 16 ビットの数え上げが届かない)。送るのは治具だけで、量が決まっている
    hw_handover #(.ID_LEN(5), .ID("10-13"), .BUILD(`HW_BUILD), .LIMIT(17'h10000)) u_id (
        .clk(clk), .rxd(rxd), .dut_txd(wave_txd), .txd(txd));
endmodule
