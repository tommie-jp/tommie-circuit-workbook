// tb_speed.v  Icarus Verilog で同じ回路を回す (3-16)。クロック数は +n=<数> で渡す
`timescale 1ns/1ps
module tb_speed;
    reg         clk = 1'b0;
    reg         rst_n = 1'b0;
    wire [31:0] out;
    integer     n, c;

    speed_top #(.N(`N)) dut (.clk(clk), .rst_n(rst_n), .out(out));

    initial begin
        if (!$value$plusargs("n=%d", n)) n = 1000000;
        for (c = 0; c < n; c = c + 1) begin
            if (c == 2) rst_n = 1'b1;
            #5 clk = 1'b1;
            #5 clk = 1'b0;
        end
        $display("%0d クロック、out=0x%08x", n, out);
        $finish;
    end
endmodule
