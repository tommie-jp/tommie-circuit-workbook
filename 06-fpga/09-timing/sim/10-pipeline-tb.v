// tb_sum8.v  同じ x を 2 つの回路に入れ、和と、出てくるまでのクロック数を比べる
`timescale 1ns/1ps
module tb_sum8;
    reg clk = 0;
    reg [255:0] x = 0;
    wire [31:0] y0, y1;
    integer k, n_ok = 0, n_ng = 0;
    reg [31:0] want [0:15];

    sum8      u0 (.clk(clk), .x(x), .y(y0));
    sum8_pipe u1 (.clk(clk), .x(x), .y(y1));

    always #18.5185 clk = ~clk;        // 27 MHz

    function [31:0] ref_sum(input [255:0] v);
        integer j;
        begin
            ref_sum = 0;
            for (j = 0; j < 8; j = j + 1) ref_sum = ref_sum + v[32*j +: 32];
        end
    endfunction

    initial begin
        for (k = 0; k < 12; k = k + 1) begin
            @(negedge clk);
            x = {$random, $random, $random, $random, $random, $random, $random, $random};
            if (k == 0) x = {8{32'd1}};                   // 1 回目は 1 を 8 個 (和 8)
            if (k == 1) x = {8{32'hFFFF_FFFF}};           // 2 回目はあふれる (和 0xFFFFFFF8)
            want[k] = ref_sum(x);
        end
        @(negedge clk);
        x = 0;
        repeat (4) @(negedge clk);
        $display("合っていた回数 %0d、違っていた回数 %0d", n_ok, n_ng);
        $finish;
    end

    // k 番目の x は、sum8 なら 1 クロック後、sum8_pipe なら 3 クロック後に出る
    integer t = 0;
    always @(posedge clk) begin
        #1;
        t = t + 1;
        if (t >= 2 && t <= 13) begin
            if (y0 === want[t - 2]) n_ok = n_ok + 1; else n_ng = n_ng + 1;
            if (t <= 3) $display("クロック %0d: sum8 = 0x%08h", t, y0);
        end
        if (t >= 4 && t <= 15) begin
            if (y1 === want[t - 4]) n_ok = n_ok + 1; else n_ng = n_ng + 1;
            if (t <= 5) $display("クロック %0d: sum8_pipe = 0x%08h", t, y1);
        end
    end
endmodule
