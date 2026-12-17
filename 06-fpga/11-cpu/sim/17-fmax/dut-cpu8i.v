module dut(input clk, rst, output [31:0] obs);          // CPU8i (11-10)。64 クロックごとに割り込む
 reg [7:0] mem[0:255]; initial $readmemh("cpu8i.hex",mem); wire [7:0] a,w,o,pc; wire we,os,h,ack,ie; wire [1:0] st;
 reg [5:0] n=0; reg irq=0; always @(posedge clk) if(rst) begin n<=0; irq<=0; end else begin n<=n+1; if(&n) irq<=1; else if(ack) irq<=0; end
 always @(posedge clk) if(we && !rst) mem[a]<=w;
 cpu8i c(.clk(clk),.rst(rst),.addr(a),.rdata(mem[a]),.wdata(w),.we(we),.in_port(8'd0),.out_port(o),.out_stb(os),.halted(h),.pc_out(pc),.state_out(st),.irq(irq),.iack(ack),.ie_out(ie));
 assign obs={3'd0,ack,ie,we,st,o,w,a}; endmodule
