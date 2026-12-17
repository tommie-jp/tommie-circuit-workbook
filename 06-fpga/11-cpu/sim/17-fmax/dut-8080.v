module dut(input clk, rst, output [31:0] obs);          // 8080 (11-9 の vm80a)。2 クロックで 1 T ステート。RAM 1 KB。リセット中は命令に NOP を読ませ、RAM に書かない
 wire [15:0] a; wire [7:0] o; wire wn,db,sy;
 reg [5:0] h=0; reg r2=1; always @(posedge clk) if(rst) begin h<=0; r2<=1; end else if(!h[5]) h<=h+1; else r2<=0;
 reg [7:0] ram[0:1023], q; initial $readmemh("8080.hex",ram); always @(posedge clk) begin if(!wn && !r2) ram[a[9:0]]<=o; q<=ram[a[9:0]]; end
 reg ph=0; always @(posedge clk) if(rst) ph<=0; else ph<=~ph;
 vm80a_core c(.pin_clk(clk),.pin_f1(ph),.pin_f2(~ph),.pin_reset(r2),.pin_a(a),.pin_dout(o),.pin_din(r2 ? 8'h00 : q),.pin_aena(),.pin_dena(),.pin_hold(1'b0),.pin_hlda(),
  .pin_ready(1'b1),.pin_wait(),.pin_int(1'b0),.pin_inte(),.pin_sync(sy),.pin_dbin(db),.pin_wr_n(wn));
 assign obs=r2?32'd0:{5'd0,sy,db,wn,wn?8'd0:o,(db||!wn)?a:16'd0}; endmodule
