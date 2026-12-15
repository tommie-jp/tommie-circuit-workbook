// 9-8 の非同期 FIFO を、2 つのクロックの治具につなぐ。書く側は 27 MHz の水晶、読む側は MS5351 (別の水晶。15-9) の CLK1。
// probe の並びは cases/09-08.py の WRITE と READ (下のビットから) と同じ。偶数回めが書く側、奇数回めが読む側
module cdc_dut (input clk, rclk, rst, input [11:0] stim, output [39:0] probe);
    wire        is_test, active, running, rstim, wfull, rempty;
    wire [10:0] rnow;
    wire [29:0] readout;
    wire [7:0]  rdata;
    wire        winc = stim[8] && active;
    wire        rinc = rstim && running;
    async_fifo #(.DW(8), .AW(3)) u (
        .wclk(clk), .winc(winc), .wdata(stim[7:0]), .wfull(wfull),
        .rclk(rclk), .rinc(rinc), .rdata(rdata), .rempty(rempty));
    hw_rclk_side #(.RS(1), .RP(10)) u_r (
        .clk(clk), .dut_rst(rst), .rpat_in(stim[9]), .is_test(is_test), .active(active), .rnow(rnow), .readout(readout),
        .rclk(rclk), .rstim(rstim), .running(running), .rprobe({rinc, rempty, rdata}));
    assign probe = {stim[9:0], is_test ? {17'd0, active, rnow, wfull} : readout};
endmodule

module hw_top (input clk, clk1, rxd, output txd);
    wire dut_rst, wave_txd;
    wire [12-1:0] stim;
    wire [40-1:0] probe;
    cdc_dut u_dut (.clk(clk), .rclk(clk1), .rst(dut_rst), .stim(stim), .probe(probe));
    hw_wave #(.SW(12), .PW(40)) u_wave (.clk(clk), .rxd(rxd), .txd(wave_txd), .dut_rst(dut_rst), .stim(stim), .probe(probe));
    // 線を切る回数の上限は外す (17 ビットの数には 16 ビットの数え上げが届かない)。送るのは治具だけで、量が決まっている
    hw_handover #(.ID_LEN(3), .ID("9-8"), .BUILD(`HW_BUILD), .LIMIT(17'h10000)) u_id (
        .clk(clk), .rxd(rxd), .dut_txd(wave_txd), .txd(txd));
endmodule
