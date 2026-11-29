// キーパッドのモデル: 押したキーの行が L なら、その列を L にする。
// (1) 16 個のキーを 1 つずつ、跳ね (押し始めと離し際の 5 ms、0.5 ms ごとにでたらめ) つきで 100 ms 押す
// (2) 押してから valid までの遅れを測る
module tb_keypad;
    reg clk = 1'b0, rst = 1'b1;
    reg [15:0] keys = 16'd0;           // 押しているキー (番号 = 行 x 4 + 列)
    wire [3:0] row_n, code;
    wire [3:0] col_n;
    wire pressed, valid;
    keypad_scan dut (.clk(clk), .rst(rst), .col_n(col_n), .row_n(row_n), .code(code), .pressed(pressed), .valid(valid));

    genvar gc;
    generate for (gc = 0; gc < 4; gc = gc + 1) begin : col
        assign col_n[gc] = !((!row_n[0] && keys[0 * 4 + gc]) || (!row_n[1] && keys[1 * 4 + gc]) ||
                             (!row_n[2] && keys[2 * 4 + gc]) || (!row_n[3] && keys[3 * 4 + gc]));
    end endgenerate

    always #500 clk = ~clk;            // 1 クロック = 1 ms (時間の単位は µs)

    integer k, t, n_valid, n_wrong, t_press, lat, lat_min, lat_max, n_multi, got;
    always @(posedge clk) #1
        if (valid) begin
            n_valid = n_valid + 1; got = got + 1;
            if (code != k) n_wrong = n_wrong + 1;
            lat = ($time - t_press) / 1000;
            if (lat < lat_min) lat_min = lat;
            if (lat > lat_max) lat_max = lat;
        end

    task bounce(input integer key, input integer final_on);   // 5 ms 跳ねてから落ち着く
        begin
            for (t = 0; t < 10; t = t + 1) begin
                keys[key] = $random;
                #500;
            end
            keys[key] = final_on;
        end
    endtask

    initial begin
        n_valid = 0; n_wrong = 0; lat_min = 9999; lat_max = 0; n_multi = 0;
        #2000 rst = 1'b0;
        for (k = 0; k < 16; k = k + 1) begin
            got = 0;
            #(37 + 1000 * k);           // 押す時刻を走査に対して少しずつずらす
            t_press = $time;
            bounce(k, 1);
            #100000;
            bounce(k, 0);
            #60000;
            if (got != 1) n_multi = n_multi + 1;
        end
        $display("16 keys with 5 ms bounce: valid %0d, wrong code %0d, keys not exactly once %0d", n_valid, n_wrong, n_multi);
        $display("press to valid: %0d..%0d ms", lat_min, lat_max);
        if (n_valid == 16 && n_wrong == 0 && n_multi == 0) $display("PASS"); else $display("FAIL");
        $finish;
    end
endmodule
