module dut(input clk, rst, output [31:0] obs);          // PDP-11 (14 章の pdp11.v)。MMU は付けず、RAM 2 K 語
 wire [15:0] a,o,pc,psw; wire rd,wr,by; reg [15:0] ram[0:2047], q; initial $readmemh("pdp11.hex",ram); reg ack=0;
 always @(posedge clk) begin q<=ram[a[11:1]]; if(wr && !ack && !rst) ram[a[11:1]]<=o; ack<=!rst && (rd||wr) && !ack; end
 pdp11 c(.clk(clk),.reset(rst),.initial_pc(16'o1000),.halted(),.waited(),.trapped(),.soft_reset(),.bus_addr(a),.bus_data_out(o),.bus_data_in(q),
  .bus_rd(rd),.bus_wr(wr),.bus_byte_op(by),.bus_arbitrate(),.bus_ack(ack),.bus_error(1'b0),.bus_i_access(),.bus_d_access(),.bus_cpu_cm(),
  .mmu_fetch_va(),.mmu_valid_incdec(),.mmu_trap_odd(),.mmu_abort(1'b0),.mmu_trap(1'b0),.mmu_wr_inhibit(),.mmu_incdec(),
  .bus_int(1'b0),.bus_int_ipl(8'd0),.bus_int_vector(8'd0),.interrupt_ack_ipl(),.pc(pc),.psw(psw),.psw_io_wr(1'b0));
 assign obs=(rd||wr)?{wr?o:{14'd0,rd,ack},a}:32'd0; endmodule
