// top_mon の試験台。27 MHz の水晶、CLK0 = 25 MHz、CLK1 = 50 MHz、CLK2 = 止めたまま。出力の周期と H の幅を測る。
// LED の分周は W = 10 (1024 分周) に縮める。実機の W = 25 の周期は、測った周期の 2 の 15 乗倍。
// 数える窓は 54 000 クロック (2 ms) に縮める。シリアルの数 × 500 が周波数 [Hz]
`timescale 1ns / 1fs
module tb_mon;
    localparam W = 10;
    localparam real SCALE = 2.0 ** (25 - W);

    reg clk = 1'b0, clk0 = 1'b0, clk1 = 1'b0, clk2 = 1'b0;
    wire mon0, mon1, mon2;
    wire [3:0] led_n;
    wire txd;
    top_mon #(.W(W), .GATE(54000)) dut (.clk(clk), .clk0(clk0), .clk1(clk1), .clk2(clk2),
                          .mon0(mon0), .mon1(mon1), .mon2(mon2), .led_n(led_n), .txd(txd));

    always #18.518519 clk = ~clk;      // 周期 37.037 ns
    always #20 clk0 = ~clk0;           // 周期 40 ns
    always #10 clk1 = ~clk1;           // 周期 20 ns

    integer edges2 = 0, ledges2 = 0;
    always @(mon2)     if ($time > 0) edges2  = edges2 + 1;
    always @(led_n[2]) if ($time > 0) ledges2 = ledges2 + 1;

    realtime r0, f0, r1, f1;
    initial begin
        @(posedge mon0) r0 = $realtime; @(negedge mon0) f0 = $realtime; @(posedge mon0);
        $display("mon0: 周期 %0.0f ns (%0.3f kHz)、H %0.0f ns", $realtime - r0, 1.0e6 / ($realtime - r0), f0 - r0);
    end
    initial begin
        @(posedge mon1) r1 = $realtime; @(negedge mon1) f1 = $realtime; @(posedge mon1);
        $display("mon1: 周期 %0.0f ns (%0.3f kHz)、H %0.0f ns", $realtime - r1, 1.0e6 / ($realtime - r1), f1 - r1);
    end

    // LED は 0 で点く。点いてから消えるまでと、次に点くまでを測る
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_led
            realtime on, off;
            initial begin
                @(negedge led_n[i]) on = $realtime; @(posedge led_n[i]) off = $realtime; @(negedge led_n[i]);
                $display("led%0d: 周期 %0.3f us、点灯 %0.3f us → W = 25 なら周期 %0.3f s、10 回で %0.1f s", i,
                         ($realtime - on) / 1.0e3, (off - on) / 1.0e3,
                         ($realtime - on) * SCALE / 1.0e9, ($realtime - on) * SCALE / 1.0e8);
            end
        end
    endgenerate

    // txd を 115 200 bps で読み、1 行ごとに表示する
    localparam real BIT_NS = 1.0e9 / 115200.0;
    reg [7:0]      ch;
    reg [8*47-1:0] line = {47{" "}};
    integer        b, nline = 0;
    initial forever begin
        @(negedge txd);
        #(BIT_NS * 1.5);
        for (b = 0; b < 8; b = b + 1) begin
            ch[b] = txd;
            #(BIT_NS);
        end
        if (ch == 8'h0A) begin
            nline = nline + 1;
            $display("%0d 行め: %s (%0.1f ms)", nline, line, $realtime / 1.0e6);
            if (nline == 3) $finish;
        end else if (ch != 8'h0D)
            line = {line[8*46-1:0], ch};
    end

    initial begin
        #100000;
        $display("CLK2 は止めたまま: mon2 の変わり目 %0d 回、led2 の変わり目 %0d 回 (led_n[2] = %b)", edges2, ledges2, led_n[2]);
    end
endmodule
