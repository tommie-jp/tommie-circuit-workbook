// 10-2 の RAM を波形の治具につなぐ。probe の並びは cases/10-02.py の SIGNALS (下のビットから) と同じ
// 本文の「512 語」。ram16x8 の番地の幅と語の数だけを書き換えた物で、ブロック RAM (SPX9) になる
module ram512x8 (
    input  wire       clk, we,
    input  wire [8:0] addr,
    input  wire [7:0] wdata,
    output reg  [7:0] rdata
);
    reg [7:0] mem [0:511];
    always @(posedge clk) begin
        if (we)
            mem[addr] <= wdata;
        rdata <= mem[addr];
    end
endmodule

module wave_dut (input clk, rst, input [15:0] stim, output [31:0] probe);
    wire [7:0] wdata = stim[7:0];
    wire [3:0] addr  = stim[11:8];
    wire       we    = stim[12];
    wire [7:0] rdata;
    ram16x8 u (.clk(clk), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata));   // この RAM にリセットは無い
    // 同じ 16 個の番地を、512 語の中に 33 語おきに散らす
    wire [7:0] rdata512;
    ram512x8 u512 (.clk(clk), .we(we), .addr({addr, 1'b0, addr}), .wdata(wdata), .rdata(rdata512));
    assign probe = {rdata512, 3'b000, stim[12:0], rdata};
endmodule

module hw_top (input clk, rxd, output txd);
    wire dut_rst, wave_txd;
    wire [16-1:0] stim;
    wire [32-1:0] probe;
    wave_dut u_dut (.clk(clk), .rst(dut_rst), .stim(stim), .probe(probe));
    hw_wave #(.SW(16), .PW(32)) u_wave (.clk(clk), .rxd(rxd), .txd(wave_txd), .dut_rst(dut_rst), .stim(stim), .probe(probe));
    // 線を切る回数の上限は外す (17 ビットの数には 16 ビットの数え上げが届かない)。送るのは治具だけで、量が決まっている
    hw_handover #(.ID_LEN(4), .ID("10-2"), .BUILD(`HW_BUILD), .LIMIT(17'h10000)) u_id (
        .clk(clk), .rxd(rxd), .dut_txd(wave_txd), .txd(txd));
endmodule
