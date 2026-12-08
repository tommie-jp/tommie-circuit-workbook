// 60 MHz に当たるクロックで nlp_tx を動かし、リンクパルスの幅と間隔、beat の反転の間隔をクロックの数で数える
module tb_nlp;
    reg clk = 1'b0;
    reg rst = 1'b1;
    wire tx_p;
    wire tx_m;
    wire beat;
    integer n = 0;          // クロックの数
    integer rise = 0;       // 直前の立ち上がりの時刻
    integer flip = 0;       // beat が直前に反転した時刻
    integer pulses = 0;
    integer flips = 0;
    integer bad = 0;        // TX- が H だったクロックの数
    reg prev = 1'b0;
    reg prev_beat = 1'b0;

    nlp_tx dut (.clk(clk), .rst(rst), .tx_p(tx_p), .tx_m(tx_m), .beat(beat));

    always #1 clk = ~clk;   // 1 周期 = 2 時間単位

    always @(posedge clk) begin
        n <= n + 1;
        prev <= tx_p;
        prev_beat <= beat;
        if (tx_m) bad <= bad + 1;
        if (tx_p && !prev) begin
            if (pulses > 0 && pulses < 3) $display("立ち上がり: 前の立ち上がりから %0d クロック", n - rise);
            rise <= n;
            pulses <= pulses + 1;
        end
        if (!tx_p && prev && pulses < 4) $display("立ち下がり: 幅 %0d クロック", n - rise);
        if (beat != prev_beat) begin
            if (flips > 0) $display("beat の反転: 前の反転から %0d クロック (リンクパルス %0d 発め)", n - flip, pulses);
            flip <= n;
            flips <= flips + 1;
            if (flips == 2) begin
                $display("TX- が H だったクロックの数: %0d", bad);
                $finish;
            end
        end
    end

    initial #10 rst = 1'b0;
endmodule
