// tb_io.v  0xA5 と 0x3C を続けて送り、74HC595 のモデルに入った値と、QH' から読み戻した値を見る。
// FPGA のピンから 74HC595 までの遅れを、線ごとに 2 ns か 3 ns と置く (仮の値)。
//   正しい側 (EARLY = 1): SER 3 ns・SRCLK 2 ns
//   悪い側 A (EARLY = 0): SER 3 ns・SRCLK 2 ns (SER が 1 ns 遅れて着く)
//   悪い側 B (EARLY = 0): SER 2 ns・SRCLK 3 ns (SER が 1 ns 早く着く)
`timescale 1ns/1ps
module tb_io;
    reg clk = 0, start = 0;
    reg [7:0] data = 0;
    wire ser1, sck1, rck1, ser0, sck0, rck0, busy1, busy0;
    wire qh1, qha, qhb;
    wire [7:0] rx1, rx0, q1, qa, qb;

    hc595_tx #(.EARLY(1)) t1 (.clk(clk), .start(start), .data(data), .qh(qh1),
        .ser(ser1), .srclk(sck1), .rclk(rck1), .rx(rx1), .busy(busy1));
    hc595_tx #(.EARLY(0)) t0 (.clk(clk), .start(start), .data(data), .qh(qha),
        .ser(ser0), .srclk(sck0), .rclk(rck0), .rx(rx0), .busy(busy0));

    // ピンと配線の遅れ
    wire p1_ser, p1_sck, p1_rck, pa_ser, pa_sck, pa_rck, pb_ser, pb_sck, pb_rck;
    assign #3 p1_ser = ser1;  assign #2 p1_sck = sck1;  assign #2 p1_rck = rck1;
    assign #3 pa_ser = ser0;  assign #2 pa_sck = sck0;  assign #2 pa_rck = rck0;
    assign #2 pb_ser = ser0;  assign #3 pb_sck = sck0;  assign #3 pb_rck = rck0;

    hc595_model m1 (.ser(p1_ser), .srclk(p1_sck), .rclk(p1_rck), .qh_n(qh1), .q(q1));
    hc595_model ma (.ser(pa_ser), .srclk(pa_sck), .rclk(pa_rck), .qh_n(qha), .q(qa));
    hc595_model mb (.ser(pb_ser), .srclk(pb_sck), .rclk(pb_rck), .qh_n(qhb), .q(qb));

    always #18.5185 clk = ~clk;        // 27 MHz

    // 74HC595 の入口で、SER が変わってから SRCLK が立ち上がるまでの最小 (正しい側)
    real t_s = 0.0, min_su = 1.0e9;
    always @(p1_ser) t_s = $realtime;
    always @(posedge p1_sck) if ($realtime - t_s < min_su) min_su = $realtime - t_s;

    task send(input [7:0] v);
        begin
            @(negedge clk) begin data = v; start = 1; end
            @(negedge clk) start = 0;
            wait (!busy1);
            @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("io.vcd");
        $dumpvars(0, tb_io);
        send(8'hA5);
        send(8'h3C);
        $display("正しい側: Q = %h、読み戻し %h、窓を破った %0d 回", q1, rx1, m1.n_viol);
        $display("悪い側 A: Q = %h、読み戻し %h、窓を破った %0d 回", qa, rx0, ma.n_viol);
        $display("悪い側 B: Q = %b、窓を破った %0d 回", qb, mb.n_viol);
        $display("正しい側の、SER から SRCLK の立ち上がりまでの最小 %0.1f ns", min_su);
        $finish;
    end
endmodule
