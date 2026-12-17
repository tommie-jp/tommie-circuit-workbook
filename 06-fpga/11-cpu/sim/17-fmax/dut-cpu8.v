module dut(input clk, rst, output [31:0] obs);          // CPU8 (11-11)。メモリは同じクロックで読める分散 RAM
 reg [7:0] mem[0:255]; initial $readmemh("cpu8.hex",mem); wire [7:0] a,w,o,pc; wire we,os,h; wire [1:0] st;
 always @(posedge clk) if(we && !rst) mem[a]<=w;
 cpu8 c(.clk(clk),.rst(rst),.addr(a),.rdata(mem[a]),.wdata(w),.we(we),.in_port(8'd0),.out_port(o),.out_stb(os),.halted(h),.pc_out(pc),.state_out(st));
 assign obs={5'd0,we,st,o,w,a}; endmodule
