// tb_xz.v  同じテストベンチを Icarus Verilog (4 値) と Verilator (2 値) で動かす (3-11)
`timescale 1ns/1ps
module tb_xz;
    reg        clk;
    wire [3:0] q;
    reg        oe_a, oe_b;
    reg  [3:0] da, db;
    wire [3:0] bus;
    reg        sel;
    wire [3:0] y_if, y_q;

    counter_norst u_cnt (.clk(clk), .q(q));
    bus2   u_bus (.oe_a(oe_a), .oe_b(oe_b), .da(da), .db(db), .bus(bus));
    mux_if u_if  (.sel(sel), .a(4'h5), .b(4'h3), .y(y_if));
    mux_q  u_q   (.sel(sel), .a(4'h5), .b(4'h3), .y(y_q));

    initial if ($test$plusargs("vcd")) begin   // +vcd を付けたときだけ波形を書く
        $dumpfile("xz.vcd");
        $dumpvars(0, tb_xz);
    end

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // 立ち下がりで q を表示する
    integer n = 0;
    always @(negedge clk) begin
        $display("%0d ns  q=%b (%0d)", $time, q, q);
        n = n + 1;
        if (n == 4) $finish;
    end

    initial begin
        // バスの 4 通り
        da = 4'h5; db = 4'h3;
        oe_a = 1'b0; oe_b = 1'b0; #1 $display("oe_a=0 oe_b=0  bus=%b", bus);
        oe_a = 1'b1; oe_b = 1'b0; #1 $display("oe_a=1 oe_b=0  bus=%b", bus);
        oe_a = 1'b0; oe_b = 1'b1; #1 $display("oe_a=0 oe_b=1  bus=%b", bus);
        oe_a = 1'b1; oe_b = 1'b1; #1 $display("oe_a=1 oe_b=1  bus=%b", bus);
        oe_a = 1'b0; oe_b = 1'b0;
        // sel を決めないまま (X) の 2 択
        #1 $display("sel=%b  y_if=%b  y_q=%b", sel, y_if, y_q);
    end
endmodule
