`timescale 1ns / 1ps
// cdc_dut を 5 回再生し (控える・試験・読み出し・試験・読み出し)、行ごとの probe を出す。判定は test_hw_cdc.py。
// 10-13 にも使う。ビット数 SW・PW は題の STIM_BITS・PROBE_BITS を test_hw_cdc.py が渡す
module tb_cdc;
    real half_r, phase;                  // 読む側のクロックの半周期と、始まりのずれ (ns)
    reg  clk = 1'b0, rclk = 1'b0, rst = 1'b1;
    reg  [`SW-1:0] pat [0:1023];
    reg  [`SW-1:0] stim;
    wire [`PW-1:0] probe;
    reg  [8*256-1:0] name;
    integer i, k, n;
    cdc_dut u (.clk(clk), .rclk(rclk), .rst(rst), .stim(stim), .probe(probe));
    always #18.5185 clk = ~clk;
    initial begin
        n = $value$plusargs("half=%f", half_r); n = $value$plusargs("phase=%f", phase);
        #(phase); forever #(half_r) rclk = ~rclk;
    end
    initial begin
        n = $value$plusargs("pat=%s", name);
        $readmemh(name, pat);
        stim = pat[0];
        repeat (40) @(posedge clk);
        for (k = 0; k < 5; k = k + 1) begin
            #1 rst = 1'b1; repeat (8) @(posedge clk);
            for (i = 0; i < 1024; i = i + 1) begin
                #1 rst = 1'b0; stim = pat[i];
                @(negedge clk) $display("%b", probe);
                @(posedge clk);
            end
            #1 stim = pat[0]; repeat (4200) @(posedge clk);
        end
        $finish(0);
    end
endmodule
