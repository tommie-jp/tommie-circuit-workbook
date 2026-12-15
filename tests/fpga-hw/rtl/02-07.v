// 2-7 の blink の led の周期と、1 の長さを、27 MHz のクロックで数えて送る。
// blink の rst は 0 のまま (書き込んだ直後の、ボタンを押していないボードと同じ)
module hw_top (
    input  clk,        // 4 番ピン
    output txd,        // 69 番ピン
    output led_n       // 15 番ピン。目でも見えるように残す
);
    wire led;
    blink u_dut (.clk(clk), .rst(1'b0), .led(led));
    assign led_n = ~led;

    reg        prev, seen;
    reg [31:0] cnt, period, high;
    initial begin prev = 1'b0; seen = 1'b0; cnt = 32'd0; period = 32'd0; high = 32'd0; end
    always @(posedge clk) begin
        prev <= led;
        cnt  <= cnt + 32'd1;
        if (led && !prev) begin                // 立ち上がりから次の立ち上がりまで
            cnt  <= 32'd1;
            seen <= 1'b1;
            if (seen) period <= cnt;
        end
        if (!led && prev && seen) high <= cnt;
    end

    hw_report #(.ID_LEN(3), .ID("2-7"), .N(3), .NAMES({"    high", "  period", "   build"})) u_rep (
        .clk(clk), .values({high, period, `HW_BUILD}), .txd(txd), .busy());
endmodule
