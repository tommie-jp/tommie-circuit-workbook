`timescale 1ns / 1ps
// 受光モジュールの出力 (光が来ている間 0) を NEC フォーマットで作り、ir_nec に読ませる。
// SCALE: リモコンの時間のずれ (1.0 が規格どおり)。WIDEN: 受光モジュールが 0 を延ばす時間 (ns。1 はその分縮む)
module tb_ir;
    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;                 // 13 us
    end
    reg  rst, ir_n;
    wire [7:0] addr, cmd;
    wire valid, rep, led;
    ir_nec dut (.clk(clk), .rst(rst), .ir_n(ir_n), .addr(addr), .cmd(cmd), .valid(valid), .rep(rep), .led(led));

    real scale = 1.0, widen = 0.0;
    task automatic mark (input real us); begin ir_n = 1'b0; #(us * 1000.0 * scale + widen); end endtask
    task automatic space(input real us); begin ir_n = 1'b1; #(us * 1000.0 * scale - widen); end endtask

    task automatic frame(input [7:0] a, input [7:0] c, input [7:0] cinv);
        reg [31:0] w;
        integer k;
        begin
            w = {cinv, c, ~a, a};
            mark(9000.0); space(4500.0);
            for (k = 0; k < 32; k = k + 1) begin
                mark(562.5);
                space(w[k] ? 1687.5 : 562.5);
            end
            mark(562.5);
            ir_n = 1'b1;
        end
    endtask
    task automatic repeat_code;
        begin mark(9000.0); space(2250.0); mark(562.5); ir_n = 1'b1; end
    endtask

    integer nvalid = 0, nrep = 0;
    always @(posedge clk) begin
        if (valid) begin nvalid = nvalid + 1; $display("    valid: addr 0x%02h cmd 0x%02h (%0.3f ms)", addr, cmd, $realtime / 1.0e6); end
        if (rep)   begin nrep = nrep + 1;     $display("    rep (%0.3f ms)", $realtime / 1.0e6); end
    end

    // 最初のフレームの変わり目 (リーダーの立ち下がりを 0 とする)
    reg rec = 1'b0;
    realtime t0;
    always @(ir_n or led) if (rec) $display("  edge %9.3f us ir_n=%b led=%b", ($realtime - t0) / 1000.0, ir_n, led);

    task automatic trial(input real sc, input real wd, input [7:0] c, input [7:0] cinv, input [8*28-1:0] what);
        integer v0, r0;
        begin
            scale = sc; widen = wd; v0 = nvalid; r0 = nrep;
            #30000000;
            frame(8'h00, c, cinv);
            #40000000;
            $display("%0s: valid %0d", what, nvalid - v0);
        end
    endtask

    initial begin
        ir_n = 1'b1; rst = 1'b1;
        #26000 rst = 1'b0;
        #10003300;
        t0 = $realtime + 30000000.0; rec = 1'b1;
        trial(1.0, 0.0, 8'h45, 8'hBA, "規格どおり");
        rec = 1'b0;
        // リピート 2 回 (フレームの頭から 110 ms ごと)
        #(110000000 - 67500000 - 40000000);
        repeat_code; #(110000000 - 11812500);
        repeat_code; #20000000;
        $display("リピート: rep %0d", nrep);
        trial(0.9,  0.0,    8'h46, 8'hB9, "10 % 速い");
        trial(1.1,  0.0,    8'h47, 8'hB8, "10 % 遅い");
        trial(1.0,  130000, 8'h44, 8'hBB, "0 が 130 us 長い");
        trial(1.0, -130000, 8'h40, 8'hBF, "0 が 130 us 短い");
        trial(1.0,  0.0,    8'h45, 8'hBB, "反転が合わない");
        trial(1.2,  0.0,    8'h45, 8'hBA, "20 % 遅い");
        trial(0.8,  0.0,    8'h45, 8'hBA, "20 % 速い");
        $finish;
    end
endmodule
