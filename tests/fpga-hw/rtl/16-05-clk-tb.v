`timescale 1ns / 1ps
// 16-5-clk の数をボード無しで出す。+half=<相手のクロックの半周期 ns> +phase=<始まりのずれ ns>。test_hw_eth.py が使う
module tb_clk;
    reg  clk = 1'b0, clk1 = 1'b0;
    real half, phase;
    always #8.333 clk = ~clk;
    initial begin
        if (!$value$plusargs("half=%f", half)) half = 8.333;
        if (!$value$plusargs("phase=%f", phase)) phase = 0.0;
        #(phase) forever #(half) clk1 = ~clk1;
    end
    hw_top dut (.clk(clk), .clk1(clk1), .txd());
    initial begin
        #2_800_000;                     // 相手の 17 回ぶん (1 回 160 us)。最初の 1 回は数えない
        $display("ok=%0d silent=%0d ignored=%0d wrong=%0d stamp=%0d odd=%0d gapmin=%0d gapmax=%0d",
            dut.ok, dut.silent, dut.ignored, dut.wrong, dut.stamp, dut.odd, dut.u_count.low, dut.u_count.high);
        $finish(0);
    end
endmodule
