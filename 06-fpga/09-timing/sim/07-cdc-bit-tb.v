// tb_cdc1.v  27 MHz の A から 10.125 MHz の B へ、1 クロックのパルスを渡す。送った数と届いた数を比べる
`timescale 1ns/1ps
module tb_cdc1;
    localparam real HA = 18.5185;             // A の半周期 (27 MHz)
    localparam real HB = 49.3827;             // B の半周期 (10.125 MHz、周期 98.765 ns)

    reg clk_a = 0, clk_b = 0, pulse_a = 0;
    wire p_tog, p_naive;
    integer n_sent = 0, n_tog = 0, n_naive = 0;
    integer i;

    pulse_sync u_tog   (.clk_a(clk_a), .pulse_a(pulse_a), .clk_b(clk_b), .pulse_b(p_tog));
    naive_sync u_naive (.pulse_a(pulse_a), .clk_b(clk_b), .pulse_b(p_naive));

    always #(HA) clk_a = ~clk_a;
    initial begin
        #5.0;                                 // B の位相を A からずらす (仮に 5 ns)
        forever #(HB) clk_b = ~clk_b;
    end

    always @(posedge clk_b) begin
        if (p_tog)   n_tog   = n_tog + 1;
        if (p_naive) n_naive = n_naive + 1;
    end

    // A の every クロックごとに、1 クロックだけ 1 のパルスを n 個出す
    task send(input integer n, input integer every);
        integer k, g;
        begin
            for (k = 0; k < n; k = k + 1) begin
                @(posedge clk_a) #1 pulse_a = 1;
                n_sent = n_sent + 1;
                @(posedge clk_a) #1 pulse_a = 0;
                for (g = 2; g < every; g = g + 1) @(posedge clk_a);
            end
        end
    endtask

    initial begin
        $dumpfile("cdc1.vcd");
        $dumpvars(0, tb_cdc1);
        send(20, 10);                         // 10 クロックごと (370 ns。B の 3.75 周期)
        repeat (20) @(posedge clk_a);
        $display("10 クロックごとに 20 個: トグル式 %0d 個、そのまま %0d 個", n_tog, n_naive);
        n_sent = 0; n_tog = 0; n_naive = 0;
        send(20, 6);                          // 6 クロックごと (222 ns。B の 2.25 周期)
        repeat (20) @(posedge clk_a);
        $display(" 6 クロックごとに 20 個: トグル式 %0d 個、そのまま %0d 個", n_tog, n_naive);
        n_sent = 0; n_tog = 0; n_naive = 0;
        send(20, 2);                          // 2 クロックごと (74 ns。B の 1 周期より短い)
        repeat (20) @(posedge clk_a);
        $display(" 2 クロックごとに 20 個: トグル式 %0d 個、そのまま %0d 個", n_tog, n_naive);
        $finish;
    end
endmodule
