module dut(input clk, rst, output [31:0] obs);          // TD4 (11-4 の td4_xrom) + 16 番地の ROM
 reg rn=0; always @(posedge clk) rn<=!rst; wire [3:0] pc,o; reg [7:0] op, ro; reg [2:0] w=0; reg go=0;
 always @(posedge clk) if(rst) begin w<=0; go<=0; end else if(!(&w)) w<=w+1; else go<=1;
 always @* op = go ? ro : 8'hF0;       // リセット直後は JMP 0 だけ。リセットの遅れを結果に入れない

 always @* case(pc) 0:ro=8'h37;1:ro=8'h72;2:ro=8'h05;3:ro=8'hE6;4:ro=8'h53;5:ro=8'h40;6:ro=8'h90;7:ro=8'h5F;8:ro=8'hEA;9:ro=8'h10;
  10:ro=8'h20;11:ro=8'h9B;12:ro=8'hB6;13:ro=8'h4D;14:ro=8'h03;default:ro=8'hF2; endcase
 reg [3:0] in=0; always @(posedge clk) if(!go) in<=4'd9; else in<={in[2:0],in[3]^in[2]};   // IN A が読む、変わり続ける値
 td4_xrom c(.clock(clk),.reset_n(rn),.in_port(in),.op(op),.pc_out(pc),.out_port(o)); assign obs={20'd0,in,pc,o}; endmodule
