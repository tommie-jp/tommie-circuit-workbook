// 1 ms 刻みで回す。
// (1) 05-etc 2-4 の図1〜3 と同じ入力で、8 Hz の刻みごとの ST と TM を、2-4 の図の並びと比べる
// (2) 入る位相を 0〜120 ms で 5 ms ずつずらした 25 通りで、正時パルスがちょうど 1 つ出るか
module tb_time_signal;
    reg clk = 1'b0, rst = 1'b1, t440 = 1'b0, t880 = 1'b0;
    wire out;
    wire [1:0] st;
    wire [3:0] tm;
    time_signal dut (.clk(clk), .rst(rst), .t440(t440), .t880(t880), .out(out), .state(st), .timer(tm));

    // 2-4 の図1〜3 の並び (刻み 0.125 s ごとに 16 進 1 桁、左が 0 s)。
    // TM の最初の 2 刻みは、2-4 が 0 s に刻みを置いたのに対しこちらは 0.125 s が最初の刻みなので比べない
    localparam [33*4-1:0] ST1 = 132'h001111111122222222333333330000000;
    localparam [33*4-1:0] TM1 = 132'h12234567892345678923456789abcdef0;
    localparam [41*4-1:0] ST2 = 164'h00111111112222222233333333000000000000000;
    localparam [41*4-1:0] TM2 = 164'h1223456789234567892345678923456789abcdef0;
    localparam [37*4-1:0] ST3 = 148'h0011111111110011111111222222220000000;
    localparam [37*4-1:0] TM3 = 148'h1223456789abcd2345678923456789abcdef0;
    function integer nticks(input integer kind);
        nticks = (kind == 0) ? 33 : (kind == 1) ? 41 : 37;
    endfunction
    function [3:0] ref_digit(input integer kind, input integer is_tm, input integer i);
        case (kind)
            0: ref_digit = is_tm ? TM1[4*(32 - i) +: 4] : ST1[4*(32 - i) +: 4];
            1: ref_digit = is_tm ? TM2[4*(40 - i) +: 4] : ST2[4*(40 - i) +: 4];
            default: ref_digit = is_tm ? TM3[4*(36 - i) +: 4] : ST3[4*(36 - i) +: 4];
        endcase
    endfunction

    integer ms, n_out, k, ph, bad, out_ms, prev_out, i, n_tick, diff_st, diff_tm, dmin, dmax;
    reg [3:0] st_log [0:63];
    reg [3:0] tm_log [0:63];

    // 0: 正しい時報、1: 440 Hz が 4 回、2: 2 回目が 1.5 s に遅れる (2-4 の図1〜3)
    function in440(input integer kind, input integer t);
        case (kind)
            0: in440 = (t >= 40 && t < 240) || (t >= 1040 && t < 1240) || (t >= 2040 && t < 2240);
            1: in440 = (t >= 40 && t < 240) || (t >= 1040 && t < 1240) || (t >= 2040 && t < 2240) || (t >= 3040 && t < 3240);
            default: in440 = (t >= 40 && t < 240) || (t >= 1540 && t < 1740) || (t >= 2540 && t < 2740);
        endcase
    endfunction
    function in880(input integer kind, input integer t);
        case (kind)
            0: in880 = t >= 3040;
            1: in880 = t >= 4040;
            default: in880 = (t >= 3540 && t < 3740);
        endcase
    endfunction

    // リセットを解いた直後の立ち上がりを 0 ms とし、len ms 回す。ph は入力を遅らせる ms
    task run(input integer kind, input integer ph, input integer len);
        begin
            rst = 1'b1; t440 = 1'b0; t880 = 1'b0;
            @(negedge clk); @(negedge clk);
            rst = 1'b0;
            n_out = 0; out_ms = -1; prev_out = 0;
            st_log[0] = 4'd0; tm_log[0] = 4'd0; n_tick = 1;     // 0〜0.125 s の値
            for (ms = 0; ms < len; ms = ms + 1) begin
                t440 = (ms >= ph) && in440(kind, ms - ph);
                t880 = (ms >= ph) && in880(kind, ms - ph);
                @(posedge clk); #0.1;
                if (out && !prev_out) begin n_out = n_out + 1; out_ms = ms; end
                prev_out = out;
                if (ms > 0 && ms % 125 == 0 && n_tick < 64) begin  // 刻み (125 ms ごと) の直後の値
                    st_log[n_tick] = st; tm_log[n_tick] = tm; n_tick = n_tick + 1;
                end
            end
        end
    endtask

    always #0.5 clk = ~clk;              // 1 クロック = 1 ms

    initial begin
        for (k = 0; k < 3; k = k + 1) begin
            run(k, 0, nticks(k) * 125);
            diff_st = 0; diff_tm = 0;
            for (i = 0; i < nticks(k); i = i + 1) begin
                if (st_log[i] != ref_digit(k, 0, i)) diff_st = diff_st + 1;
                if (i >= 2 && tm_log[i] != ref_digit(k, 1, i)) diff_tm = diff_tm + 1;
            end
            $display("figure %0d of 2-4: %0d ticks, ST differs %0d, TM differs %0d, pulses %0d (first at %0d ms)",
                     k + 1, nticks(k), diff_st, diff_tm, n_out, out_ms);
        end
        bad = 0; dmin = 9999; dmax = 0;
        for (ph = 0; ph < 125; ph = ph + 5) begin
            run(0, ph, 4500);
            if (n_out != 1) bad = bad + 1;
            if (out_ms - (3040 + ph) < dmin) dmin = out_ms - (3040 + ph);   // 880 Hz の頭からパルスまで
            if (out_ms - (3040 + ph) > dmax) dmax = out_ms - (3040 + ph);
        end
        $display("phase 0..120 ms step 5 (25 runs): runs without exactly one pulse %0d", bad);
        $display("delay from 880 Hz onset to pulse: %0d..%0d ms", dmin, dmax);
        $finish;
    end
endmodule
