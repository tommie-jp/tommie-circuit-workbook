// Tang Nano 9K の 40 ピンの受け口の液晶 (4.3 インチ、480 × 272) に、RGB565 の試験の絵を出す最上位。
// 絵: 上から赤・緑・青・白の 4 本の帯 (1 本 68 行)。どの帯も左から右へ明るくなる。縁の 1 画素は白い枠
module top_lcd (
    input        clk,          // 52 番ピン。ボードの 27 MHz
    input        rst_n,        // 4 番ピン。ボードの押しボタン (押すと 0)
    output       lcd_clk,      // 35 番ピン。ドットクロック 9 MHz
    output       lcd_hsync,    // 40 番ピン
    output       lcd_vsync,    // 34 番ピン
    output       lcd_de,       // 33 番ピン。見える所で 1
    output [4:0] lcd_r,        // 75・74・73・72・71 番ピン ([0] から)
    output [5:0] lcd_g,        // 70・69・68・57・56・55 番ピン
    output [4:0] lcd_b         // 54・53・51・42・41 番ピン
);
    wire       tick, de, hsync, vsync;
    wire [9:0] x, y;
    lcd_timing tm (.clk(clk), .rst(~rst_n), .tick(tick), .lcd_clk(lcd_clk),
                   .x(x), .y(y), .de(de), .hsync(hsync), .vsync(vsync));

    wire [15:0] rgb;           // {赤 5 ビット, 緑 6 ビット, 青 5 ビット}
    lcd_pattern pat (.x(x), .y(y), .rgb(rgb));

    // 出力は tick のクロックで作り直す。lcd_clk は同じクロックで下がり、次のクロックで上がるので、
    // 色と de は lcd_clk の立ち上がりの 1 クロック (37 ns) 前に決まっている
    reg [15:0] rgb_q;
    reg [2:0]  sync_q;
    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin rgb_q = 16'd0; sync_q = 3'd0; end
    always @(posedge clk)
        if (!rst_n) begin
            rgb_q  <= 16'd0;
            sync_q <= 3'd0;
        end else if (tick) begin
            rgb_q  <= de ? rgb : 16'd0;
            sync_q <= {vsync, hsync, de};
        end

    assign {lcd_r, lcd_g, lcd_b}         = rgb_q;
    assign {lcd_vsync, lcd_hsync, lcd_de} = sync_q;
endmodule

// 試験の絵。x・y は lcd_timing の数え方 (見える所は x 30〜509、y 5〜276)
module lcd_pattern (
    input      [9:0]  x,
    input      [9:0]  y,
    output reg [15:0] rgb
);
    /* verilator lint_off UNUSEDSIGNAL */        // 引いた値の上のビットと下のビットは使わない
    wire [9:0] px = x - 10'd30;                  // 見える所の中の位置 (0〜479)
    wire [9:0] py = y - 10'd5;                   // 0〜271
    /* verilator lint_on UNUSEDSIGNAL */
    wire [4:0] ramp5 = px[8:4];                  // 16 画素ごとに 1 段 (0〜29)。赤と青は 5 ビット
    wire [5:0] ramp6 = px[8:3];                  // 8 画素ごとに 1 段 (0〜59)。緑は 6 ビット
    wire       edge_px = (px == 10'd0) || (px == 10'd479) || (py == 10'd0) || (py == 10'd271);

    always @*
        if (edge_px)           rgb = 16'hFFFF;                 // 白い枠
        else if (py < 10'd68)  rgb = {ramp5, 6'd0, 5'd0};      // 赤の帯
        else if (py < 10'd136) rgb = {5'd0, ramp6, 5'd0};      // 緑の帯 (段が赤の 2 倍細かい)
        else if (py < 10'd204) rgb = {5'd0, 6'd0, ramp5};      // 青の帯
        else                   rgb = {ramp5, ramp6, ramp5};    // 白の帯 (3 色を同じ明るさで)
endmodule
