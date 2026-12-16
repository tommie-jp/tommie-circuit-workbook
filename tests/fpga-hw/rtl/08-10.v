// 8-10 の最上位 (top_pll) の 2 MHz と、同じ設定の PLL の 108 MHz を、ボードの 27 MHz を物差しに 1 秒ずつ数えて送る。
// top_pll の中の 108 MHz は外に出ていないので、題の pll108 をもう 1 つ置いて数える (20K の PLL は 2 つ)
module hw_top (
    input  clk,        // 4 番ピン
    output out_2m,     // 73 番ピン。題と同じ所に出す
    output led_n,      // 15 番ピン。題と同じ (locked で点く)
    output txd         // 69 番ピン
);
    top_pll u_dut (.clk(clk), .out_2m(out_2m), .led_n(led_n));

    wire clk108, locked108;
    pll108 u_pll (.clock_in(clk), .clock_out(clk108), .locked(locked108));

    reg [3:0] por;
    initial por = 4'd0;
    wire rst = !por[3];
    always @(posedge clk) if (rst) por <= por + 4'd1;

    wire [31:0] hz_2m, hz_108m;
    fcount u_f2m   (.clk(clk), .rst(rst), .clk_x(out_2m), .value(hz_2m),   .valid());
    fcount u_f108m (.clk(clk), .rst(rst), .clk_x(clk108), .value(hz_108m), .valid());

    // locked が一度立ったあと、落ちた回数。2 つの PLL のどちらかが落ちれば数える
    reg [2:0]  lk;
    reg [31:0] drops;
    initial begin lk = 3'b000; drops = 32'd0; end
    always @(posedge clk) begin
        lk <= {lk[1:0], locked108 & ~led_n};
        if (lk[2] && !lk[1]) drops <= drops + 32'd1;
    end

    hw_report #(.ID_LEN(4), .ID("8-10"), .N(5), .NAMES({"   drops", "  locked", "   f108m", "     f2m", "   build"})) u_rep (
        .clk(clk), .values({drops, {31'd0, lk[2]}, hz_108m, hz_2m, `HW_BUILD}), .txd(txd), .busy());
endmodule
