// フレームバッファの絵を 640 × 480 の走査に合わせて読み出し、TMDS にする。画素のクロックで動く部分。
// 走査 (video_timing) と符号器 (tmds_encoder) は 8-19 の原本をそのまま使う
module fb_core #(
    parameter INIT  = "04-framebuffer-image.hex",
    parameter ALIGN = 1              // 1: 同期を RAM の遅れに合わせて 1 クロック遅らせる。0: 遅らせない (ずれを見る試験用)
) (
    input        clk,                // 画素のクロック (25.2 MHz)
    input        rst,
    output [9:0] tmds0,              // 青 (と hsync・vsync)
    output [9:0] tmds1,              // 緑
    output [9:0] tmds2,              // 赤
    output       de_q,               // tmds と同じクロックにそろえた de・hsync・vsync (試験で見る)
    output       hsync_q,
    output       vsync_q
);
    wire [9:0] x, y;
    wire       de, hsync, vsync;
    video_timing tm (.clk(clk), .rst(rst), .x(x), .y(y), .de(de), .hsync(hsync), .vsync(vsync));

    // 画面の座標 → フレームバッファの座標。4 で割る = 下の 2 ビットを捨てる
    /* verilator lint_off UNUSEDSIGNAL */       // 見える所の外では上のビットを使わない
    wire [7:0] fx = x[9:2];          // 0〜159 (見える所で)
    wire [7:0] fy = y[9:2];          // 0〜119
    /* verilator lint_on UNUSEDSIGNAL */
    // 番地 = fy × 160 + fx。160 = 128 + 32 なので、掛け算はシフト 2 つの足し算になる
    wire [14:0] raddr = {fy[6:0], 7'd0} + {2'd0, fy[6:0], 5'd0} + {7'd0, fx};

    // 書き口: 毎フレーム 1 回、ペンが 1 画素を打つ
    wire        we;
    wire [14:0] waddr;
    wire [2:0]  wdata;
    fb_pen pen (.clk(clk), .rst(rst), .frame_end(x == 10'd0 && y == 10'd480),
                .we(we), .waddr(waddr), .wdata(wdata));

    wire [2:0] rgb;                  // {赤, 緑, 青}。raddr の 1 クロック後
    fb_ram #(.INIT(INIT)) ram (.clk(clk), .we(we), .waddr(waddr), .wdata(wdata), .raddr(raddr), .rdata(rgb));

    // RAM は 1 クロック遅れて色を出す。de・hsync・vsync も 1 クロック遅らせて、色と同じクロックにそろえる
    reg [2:0] sync_d;
    always @(posedge clk) sync_d <= {vsync, hsync, de};
    wire de_a, hsync_a, vsync_a;
    assign {vsync_a, hsync_a, de_a} = (ALIGN != 0) ? sync_d : {vsync, hsync, de};

    tmds_encoder e0 (.clk(clk), .rst(rst), .de(de_a), .ctrl({vsync_a, hsync_a}), .d({8{rgb[0]}}), .q(tmds0));
    tmds_encoder e1 (.clk(clk), .rst(rst), .de(de_a), .ctrl(2'b00),              .d({8{rgb[1]}}), .q(tmds1));
    tmds_encoder e2 (.clk(clk), .rst(rst), .de(de_a), .ctrl(2'b00),              .d({8{rgb[2]}}), .q(tmds2));

    // 符号器でもう 1 クロック遅れる。試験で比べる印も同じだけ遅らせる
    reg [2:0] sync_q;
    always @(posedge clk) sync_q <= {vsync_a, hsync_a, de_a};
    assign {vsync_q, hsync_q, de_q} = sync_q;
endmodule

// ペン: 画面を斜めに進み、縁で跳ね返る。1 フレームに 1 画素ずつ白を打つので、通った跡が線になって残る。
// 打つのは見える所が終わった直後 (frame_end) の 1 クロック。画面を読んでいる最中には書かない
module fb_pen (
    input             clk,
    input             rst,
    input             frame_end,     // 見える所が終わった最初のクロックだけ 1
    output            we,
    output     [14:0] waddr,
    output     [2:0]  wdata
);
    reg [7:0] px, py;                // ペンの位置 (0〜159、0〜119)
    reg       right, down;           // 進む向き

    assign we    = frame_end;
    assign waddr = {py[6:0], 7'd0} + {2'd0, py[6:0], 5'd0} + {7'd0, px};
    assign wdata = 3'b111;

    always @(posedge clk)
        if (rst) begin
            px    <= 8'd20;
            py    <= 8'd100;
            right <= 1'b1;
            down  <= 1'b1;
        end else if (frame_end) begin
            if (right) begin
                if (px == 8'd159) begin right <= 1'b0; px <= 8'd158; end
                else              px <= px + 8'd1;
            end else begin
                if (px == 8'd0)   begin right <= 1'b1; px <= 8'd1; end
                else              px <= px - 8'd1;
            end
            if (down) begin
                if (py == 8'd119) begin down <= 1'b0; py <= 8'd118; end
                else              py <= py + 8'd1;
            end else begin
                if (py == 8'd0)   begin down <= 1'b1; py <= 8'd1; end
                else              py <= py - 8'd1;
            end
        end
endmodule
