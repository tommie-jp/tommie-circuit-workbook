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

    // 2 MHz の H と L の幅を、もう 1 つの PLL の 108 MHz で数える。周波数は同じで位相だけ違うので、どちらも 27 クロックのはず
    reg [2:0]  s2m;
    reg [7:0]  width;
    // 書き込んだ直後は、locked が立つ前後の波の幅が乱れる (23〜28 クロックを見た。2026-12-17)。locked のあと 4096 個の変わり目 (約 1 ms) を捨てる
    reg [12:0] skip;
    reg [1:0]  lk_x;
    reg [7:0]  h_min, h_max, l_min, l_max;
    initial begin s2m = 0; width = 0; skip = 0; lk_x = 0; h_min = 8'hFF; h_max = 0; l_min = 8'hFF; l_max = 0; end
    always @(posedge clk108) begin
        s2m   <= {s2m[1:0], out_2m};
        lk_x  <= {lk_x[0], locked108 & ~led_n};
        width <= (s2m[2] != s2m[1]) ? 8'd1 : width + 8'd1;
        if (!lk_x[1]) skip <= 13'd0;
        else if (s2m[2] != s2m[1]) begin
            if (!skip[12]) skip <= skip + 13'd1;
            else if (s2m[2]) begin            // H が終わった
                if (width < h_min) h_min <= width;
                if (width > h_max) h_max <= width;
            end else begin
                if (width < l_min) l_min <= width;
                if (width > l_max) l_max <= width;
            end
        end
    end

    // locked が一度立ったあと、落ちた回数。2 つの PLL のどちらかが落ちれば数える
    reg [2:0]  lk;
    reg [31:0] drops;
    initial begin lk = 3'b000; drops = 32'd0; end
    always @(posedge clk) begin
        lk <= {lk[1:0], locked108 & ~led_n};
        if (lk[2] && !lk[1]) drops <= drops + 32'd1;
    end

    hw_report #(.ID_LEN(4), .ID("8-10"), .N(6), .NAMES({"  widths", "   drops", "  locked", "   f108m", "     f2m", "   build"})) u_rep (
        .clk(clk), .values({{l_max, l_min, h_max, h_min}, drops, {31'd0, lk[2]}, hz_108m, hz_2m, `HW_BUILD}), .txd(txd), .busy());
endmodule
