module dut(input clk, rst, output [31:0] obs);          // 65C02 (11-12 のコア) + RAM 1 KB + ROM 1 KB
 wire [15:0] ab; wire [7:0] dout; wire we,sync; reg [7:0] ram[0:1023], rom[0:1023], rq, oq; reg sr; initial $readmemh("6502.hex",rom);
 always @(posedge clk) begin if(we && ab[15:10]==0) ram[ab[9:0]]<=dout; rq<=ram[ab[9:0]]; oq<=rom[ab[9:0]]; sr<=ab[15]; end
 cpu_65c02 c(.clk(clk),.reset(rst),.AB(ab),.DI(sr?oq:rq),.DO(dout),.WE(we),.IRQ(1'b0),.NMI(1'b0),.RDY(1'b1),.SYNC(sync),.o_a(),.o_x(),.o_y(),.o_sp(),.o_pc(),.o_p(),.o_state());
 reg [3:0] h=0; always @(posedge clk) if(rst) h<=0; else if(!h[3]) h<=h+1;       // リセット直後の番地は決まらないので見ない
 assign obs=!h[3]?32'd0:{6'd0,sync,we,we?dout:8'd0,ab}; endmodule
