// (1) seq_rom を 6-4 の seq_moore と 10 万ビットで比べる
// (2) mul_uctl を 6-8 の mul_ctl と、でたらめな start・zero の 10 万クロックで比べる
// (3) mul_uctl と 6-8 の mul_dp で 8 ビット x 8 ビットの全 65536 組を掛ける
module tb_micro;
    reg clk = 1'b0, rst = 1'b1;
    always #5 clk = ~clk;

    // (1)
    reg  din = 1'b0;
    wire det_rom, det_ref;
    wire [2:0] st_rom, st_ref;
    seq_rom   u_rom (.clk(clk), .rst(rst), .din(din), .detect(det_rom), .state(st_rom));
    seq_moore u_ref (.clk(clk), .rst(rst), .din(din), .detect(det_ref), .state(st_ref));

    // (2)
    reg  start = 1'b0, zero = 1'b0;
    wire ld_u, add_u, done_u, ld_c, add_c, done_c;
    mul_uctl u_uc (.clk(clk), .rst(rst), .start(start), .zero(zero), .ld(ld_u), .add(add_u), .done(done_u));
    mul_ctl  u_c  (.clk(clk), .rst(rst), .start(start), .zero(zero), .ld(ld_c), .add(add_c), .done(done_c));

    // (3)
    reg        go = 1'b0;
    reg  [7:0] a = 8'd0, b = 8'd0;
    wire [15:0] p;
    wire        ld3, add3, done3, zero3;
    mul_uctl         u3c (.clk(clk), .rst(rst), .start(go), .zero(zero3), .ld(ld3), .add(add3), .done(done3));
    mul_dp #(.W(8))  u3d (.clk(clk), .rst(rst), .ld(ld3), .add(add3), .a(a), .b(b), .p(p), .zero(zero3));

    integer k, i, j, n, bad1, bad2, bad3, late3, n_det;

    initial begin
        bad1 = 0; bad2 = 0; bad3 = 0; late3 = 0; n_det = 0;
        repeat (2) @(posedge clk);
        #1 rst = 1'b0;
        for (k = 0; k < 100000; k = k + 1) begin
            din   = $random;
            start = (($random & 7) == 0);
            zero  = $random;
            #2;
            if (det_rom !== det_ref || st_rom !== st_ref) bad1 = bad1 + 1;
            if ({ld_u, add_u, done_u} !== {ld_c, add_c, done_c}) bad2 = bad2 + 1;
            if (det_rom) n_det = n_det + 1;
            @(posedge clk); #1;
        end
        $display("seq_rom vs seq_moore: %0d bits, detections %0d, mismatches %0d", k, n_det, bad1);
        $display("mul_uctl vs mul_ctl: %0d clocks, mismatches %0d", k, bad2);

        for (i = 0; i < 256; i = i + 1)
            for (j = 0; j < 256; j = j + 1) begin
                a = i; b = j; go = 1'b1;
                @(posedge clk); #1 go = 1'b0;
                n = 0;
                while (!done3) begin @(posedge clk); #1 n = n + 1; end
                if (p !== i * j) bad3 = bad3 + 1;
                if (n != 2 * j + 2) late3 = late3 + 1;
                @(posedge clk); #1;
            end
        $display("mul_uctl + mul_dp: 65536 products, wrong %0d, clocks != 2b+2 %0d", bad3, late3);
        if (bad1 == 0 && bad2 == 0 && bad3 == 0 && late3 == 0) $display("PASS"); else $display("FAIL");
        $finish;
    end
endmodule
