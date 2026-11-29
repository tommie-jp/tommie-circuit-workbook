// 走査のタイミング・8 本のカラーバー・3 本の TMDS の符号器をまとめた、画素のクロックで動く部分。
// FPGA の部品 (PLL・OSER10・差動の出力) を含まないので、そのままシミュレーションできる
module video_core (
    input        clk,         // 画素のクロック (25.2 MHz)
    input        rst,
    output [9:0] tmds0,       // 青 (と hsync・vsync)
    output [9:0] tmds1,       // 緑
    output [9:0] tmds2,       // 赤
    output       de_q,        // tmds と同じクロックにそろえた de・hsync・vsync (試験で見る)
    output       hsync_q,
    output       vsync_q
);
    wire [9:0] x;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [9:0] y;             // 縦の位置は使わない (カラーバーは横だけで決まる)
    /* verilator lint_on UNUSEDSIGNAL */
    wire       de, hsync, vsync;
    video_timing tm (.clk(clk), .rst(rst), .x(x), .y(y), .de(de), .hsync(hsync), .vsync(vsync));

    // 80 画素ごとに色を変える。x[9:7] ではなく x ÷ 80 の番号で、白・黄・水色・緑・紫・赤・青・黒
    reg [2:0] bar;
    always @* begin
        if      (x < 10'd80)  bar = 3'd0;
        else if (x < 10'd160) bar = 3'd1;
        else if (x < 10'd240) bar = 3'd2;
        else if (x < 10'd320) bar = 3'd3;
        else if (x < 10'd400) bar = 3'd4;
        else if (x < 10'd480) bar = 3'd5;
        else if (x < 10'd560) bar = 3'd6;
        else                  bar = 3'd7;
    end
    //                      白   黄   水   緑   紫   赤   青   黒
    wire [7:0] r = {8{bar == 3'd0 || bar == 3'd1 || bar == 3'd4 || bar == 3'd5}};
    wire [7:0] g = {8{bar == 3'd0 || bar == 3'd1 || bar == 3'd2 || bar == 3'd3}};
    wire [7:0] b = {8{bar == 3'd0 || bar == 3'd2 || bar == 3'd4 || bar == 3'd6}};

    tmds_encoder e0 (.clk(clk), .rst(rst), .de(de), .ctrl({vsync, hsync}), .d(b), .q(tmds0));
    tmds_encoder e1 (.clk(clk), .rst(rst), .de(de), .ctrl(2'b00),          .d(g), .q(tmds1));
    tmds_encoder e2 (.clk(clk), .rst(rst), .de(de), .ctrl(2'b00),          .d(r), .q(tmds2));

    reg [2:0] sync_d;
    always @(posedge clk) sync_d <= {vsync, hsync, de};
    assign {vsync_q, hsync_q, de_q} = sync_d;
endmodule
