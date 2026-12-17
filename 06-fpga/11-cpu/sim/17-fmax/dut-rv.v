module dut(input clk, rst, output [31:0] obs);          // 11-13 の枠に差す RV32I。枠と CPU の間の番地とデータを見る
 wire [31:0] ma,mw; wire mv; rv_frame #(.MEM_WORDS(1024),.HEX(`HEX),.CLK_HZ(27000000),.BAUD(2700000)) f(.clk(clk),.rst(rst),.txd(),.pin(),.halt(),.exit_code(),.trap(),.bad_addr(),.m_addr(ma),.m_wdata(mw),.m_ok(mv));
 reg [31:0] x=0; always @(posedge clk) x <= mv ? (ma ^ {mw[15:0],mw[31:16]}) : 32'd0; assign obs=x; endmodule
