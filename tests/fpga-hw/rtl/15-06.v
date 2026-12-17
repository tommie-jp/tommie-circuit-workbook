// 15-6 の flash_read を、番地の違う 7 個ならべ、PC から届いた 1 字 ("0"〜"6") の物だけを動かす。
// 0 番は 20K の最上位 (top_20k) そのまま。番地は cases/15-06.py の READS と同じ順にする。
// ピンに出た命令を数えて JTAG で読む。フラッシュに書く命令が出ていないことも、この数で分かる。
module spi_watch (
    input             clk,
    input             cs_n, sck, mosi,              // FPGA がピンへ出す 3 本。どれも clk で変わる
    output reg [31:0] wakes, ids, reads, others,    // 0xAB・0x9F・0x03・ほかの命令の数
    output reg [31:0] bits,                         // SCK の立ち上がりの数
    output reg [31:0] period                        // SCK の周期の一番短い値 (クロック)
);
    reg        sck_d;
    reg [6:0]  sh;
    reg [3:0]  n;                                   // CS が下がってから受けたビット数。8 で止まる
    reg [31:0] gap;
    wire       rise = sck && !sck_d && !cs_n;
    initial begin
        sck_d = 1'b0; sh = 7'd0; n = 4'd0; gap = 32'hffffffff; period = 32'hffffffff;
        wakes = 32'd0; ids = 32'd0; reads = 32'd0; others = 32'd0; bits = 32'd0;
    end
    always @(posedge clk) begin
        sck_d <= sck;
        gap   <= rise ? 32'd1 : (&gap) ? gap : gap + 32'd1;
        if (rise) begin
            bits <= bits + 32'd1;
            sh   <= {sh[5:0], mosi};
            if (n != 4'd0 && gap < period) period <= gap;
            if (n != 4'd8) n <= n + 4'd1;
            if (n == 4'd7)
                case ({sh, mosi})
                    8'hAB:   wakes  <= wakes + 32'd1;
                    8'h9F:   ids    <= ids + 32'd1;
                    8'h03:   reads  <= reads + 32'd1;
                    default: others <= others + 32'd1;
                endcase
        end
        if (cs_n) n <= 4'd0;
    end
endmodule

module hw_top (
    input  clk, btn, rxd, flash_miso,
    output flash_clk, flash_cs_n, flash_mosi, txd, fin_n
);
    localparam integer K = 7;
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 4'd1;

    wire [7:0] ch;
    wire       got;
    uart_rx #(.CLK_HZ(27_000_000), .BAUD(115_200)) u_rx (
        .clk(clk), .rst(!por[3]), .rxd(rxd), .data(ch), .valid(got), .frame_err(), .sample());

    // 字が届いたら全部をリセットに戻し、32 クロック後に 1 つだけ放す。選んでいない物は CS を 1 のまま保つ
    reg [2:0] sel;
    reg [4:0] hold;
    initial begin sel = 3'd7; hold = 5'd0; end
    always @(posedge clk)
        if (got)               begin sel <= ch[2:0]; hold <= 5'd0; end
        else if (hold != 5'd31) hold <= hold + 5'd1;
    reg [K-1:0] rst;
    initial rst = {K{1'b1}};
    always @(posedge clk) rst <= (hold == 5'd31) ? ~(7'd1 << sel) : {K{1'b1}};

    wire [K-1:0] cs, sck, mosi, tx, fin;
    wire         fin0_n;
    assign fin[0] = !fin0_n;
    top_20k u_top (.clk(clk), .btn(rst[0]), .flash_miso(flash_miso), .flash_clk(sck[0]), .flash_cs_n(cs[0]),
                   .flash_mosi(mosi[0]), .txd(tx[0]), .fin_n(fin0_n));
    localparam [24*K-1:0] ADDRS = {24'h43C5A6, 24'h23C5A6, 24'h13C5A6, 24'h0C3A59, 24'h03C5A6, 24'h000000, 24'h100000};
    localparam [8*K-1:0]  SIZES = {8'd16, 8'd16, 8'd16, 8'd251, 8'd251, 8'd251, 8'd16};
    genvar g;
    generate
        for (g = 1; g < K; g = g + 1) begin : r
            flash_read #(.ADDR(ADDRS[24*g +: 24]), .N(SIZES[8*g +: 8])) u (
                .clk(clk), .rst(rst[g]), .miso(flash_miso), .sck(sck[g]), .mosi(mosi[g]),
                .cs_n(cs[g]), .txd(tx[g]), .fin(fin[g]));
        end
    endgenerate

    // 選んでいない物はリセットのままなので、cs・txd は 1、sck は 0 で止まっている
    assign flash_cs_n = &cs;
    assign flash_clk  = |sck;
    assign flash_mosi = &mosi;
    assign fin_n      = !(|fin);

    wire        cut;
    wire [31:0] wakes, ids, reads, others, bits, period, rxd_falls;
    hw_line #(.LIMIT(32'd20_000)) u_rxd (.clk(clk), .in(rxd), .out(), .falls(rxd_falls), .min_low(), .cut());
    hw_line #(.LIMIT(32'd20_000)) u_tx (.clk(clk), .in(&tx), .out(txd), .falls(), .min_low(), .cut(cut));
    spi_watch u_spi (.clk(clk), .cs_n(flash_cs_n), .sck(flash_clk), .mosi(flash_mosi),
                     .wakes(wakes), .ids(ids), .reads(reads), .others(others), .bits(bits), .period(period));
    hw_jtag #(.N(8), .ID("15-6"), .BUILD(`HW_BUILD)) u_jtag (
        .clk(clk), .values({rxd_falls, 31'd0, cut, period, bits, others, reads, ids, wakes}));
    wire unused = btn;
endmodule
