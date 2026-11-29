// tb_tristate.v  tri_bus の 8 段と、bidir を外の回路とつないだ 6 段を出す
`timescale 1ms / 1us
module tb_tristate;
    // 1. tri_bus。bus_f は何もつながない線、bus_p は外でプルアップした線
    reg  oe0, a0, oe1, a1;
    wire bus_f;
    wire bus_p;
    tri_bus u_f (.oe0(oe0), .a0(a0), .oe1(oe1), .a1(a1), .bus(bus_f));
    tri_bus u_p (.oe0(oe0), .a0(a0), .oe1(oe1), .a1(a1), .bus(bus_p));
    pullup (bus_p);

    reg [3:0] steps [0:7];   // {oe0, a0, oe1, a1}
    integer i;

    // 2. bidir と、同じ線につながる外の回路 (ext_oe が 1 なら ext_val を出す)。線はプルアップ
    reg  oe, dout, ext_oe, ext_val;
    wire pad;
    wire din;
    bidir u_b (.pad(pad), .oe(oe), .dout(dout), .din(din));
    assign pad = ext_oe ? ext_val : 1'bz;
    pullup (pad);
    reg [3:0] bsteps [0:5];  // {oe, dout, ext_oe, ext_val}

    initial begin
        steps[0] = 4'b0000; steps[1] = 4'b1000; steps[2] = 4'b1100; steps[3] = 4'b0010;
        steps[4] = 4'b0011; steps[5] = 4'b0010; steps[6] = 4'b0000; steps[7] = 4'b1011;
        bsteps[0] = 4'b1000; bsteps[1] = 4'b1100; bsteps[2] = 4'b0000; bsteps[3] = 4'b0010;
        bsteps[4] = 4'b0011; bsteps[5] = 4'b1011;
        $display("# t_ms oe0 a0 oe1 a1 bus_f bus_p");
        for (i = 0; i < 8; i = i + 1) begin
            {oe0, a0, oe1, a1} = steps[i];
            #0.5;
            $display("%0d %b %b %b %b %b %b", i, oe0, a0, oe1, a1, bus_f, bus_p);
            #0.5;
        end
        $display("# step oe dout ext_oe ext_val pad din");
        for (i = 0; i < 6; i = i + 1) begin
            {oe, dout, ext_oe, ext_val} = bsteps[i];
            #0.5;
            $display("%0d %b %b %b %b %b %b", i, oe, dout, ext_oe, ext_val, pad, din);
            #0.5;
        end
        $finish;
    end
endmodule
