// 8-32 の top を実際の速さで載せ、鳴った音の長さを数えて JTAG で読む包み。
// 端子は top と同じで、8-32 の制約ファイルをそのまま使う。題の rxd・txd はボードの USB シリアルにつないだまま。
// ボタンは JTAG からも押せる (番地 12 に書く。ビット 0 = S1、1 = S2、2 = 数を 0 に戻す)。値の並びは cases/08-32.py の JTAG
module hw_top (
    input        clk, s1, s2, rxd,
    output       txd, pa_en, bclk, lrclk, din, rgb,
    output [5:0] led_n
);
    localparam N = 10;
    wire [6:0]  addr;
    wire        we;
    wire [31:0] wdata;
    reg  [2:0]  btn;
    initial btn = 3'd0;
    always @(posedge clk) if (we && addr == N + 2) btn <= wdata[2:0];
    wire clear = btn[2];

    wire dut_txd, cut;
    wire [31:0] rxd_falls, rxd_low, txd_falls, txd_low;
    top u_dut (.clk(clk), .s1(s1 | btn[0]), .s2(s2 | btn[1]), .rxd(rxd), .txd(dut_txd), .pa_en(pa_en),
               .bclk(bclk), .lrclk(lrclk), .din(din), .rgb(rgb), .led_n(led_n));
    hw_line u_rx (.clk(clk), .in(rxd), .out(), .falls(rxd_falls), .min_low(rxd_low), .cut());
    hw_line u_tx (.clk(clk), .in(dut_txd), .out(txd), .falls(txd_falls), .min_low(txd_low), .cut(cut));

    // 音の見張り。I2S の 1 フレーム (lrclk の 1 周期) に din の 1 が 1 つでもあれば「鳴っている」フレーム。
    // 鳴っていない間の標本は 0 なので、din は 0 のまま
    reg        lr_d, any, on, seen;
    reg [31:0] on_frames, segs, run, off_run, min_on, max_on, min_off;
    initial begin
        lr_d = 1'b0; any = 1'b0; on = 1'b0; seen = 1'b0; run = 32'd0; off_run = 32'd0;
        on_frames = 32'd0; segs = 32'd0; min_on = 32'hffffffff; max_on = 32'd0; min_off = 32'hffffffff;
    end
    always @(posedge clk) begin
        lr_d <= lrclk;
        if (clear) begin
            any <= 1'b0; on <= 1'b0; seen <= 1'b0; run <= 32'd0; off_run <= 32'd0;
            on_frames <= 32'd0; segs <= 32'd0; min_on <= 32'hffffffff; max_on <= 32'd0; min_off <= 32'hffffffff;
        end else if (!lrclk && lr_d) begin              // フレームの頭: 前のフレームを数える
            on  <= any;
            any <= din;
            if (any) begin
                on_frames <= on_frames + 32'd1;
                run <= on ? run + 32'd1 : 32'd1;
                if (!on) begin
                    segs <= segs + 32'd1;
                    if (seen && off_run < min_off) min_off <= off_run;
                end
            end else begin
                off_run <= on ? 32'd1 : off_run + 32'd1;
                if (on) begin
                    seen <= 1'b1;
                    if (run < min_on) min_on <= run;
                    if (run > max_on) max_on <= run;
                end
            end
        end else if (din)
            any <= 1'b1;
    end

    // 値の並び (番地 3 から): rxd_falls, txd_falls, flags (1 = 送り過ぎで線を切った), on_frames, segs, min_on, max_on, min_off, led_n, btn
    localparam [63:0] ID = "8-32";
    wire [32*N-1:0] values = {29'd0, btn, 26'd0, led_n, min_off, max_on, min_on, segs, on_frames, 31'd0, cut, txd_falls, rxd_falls};
    wire [32*(N+3)-1:0] all = {values, ID[31:0], ID[63:32], `HW_BUILD};
    hw_jtag_bus u_bus (.clk(clk), .addr(addr), .we(we), .wdata(wdata),
                       .rdata((addr < N + 3) ? all[32*addr +: 32] : 32'd0));
endmodule
