// 11-17 の top (rv_frame と PicoRV32、blink.hex) を、題のままの 27 MHz で回す。ボタンはつながず、リセットは top の中の 15 クロックだけ。
// top の uart_tx は外へ出さず、FPGA の中の uart_rx で受けて最初の 16 字を控える。pin0 は反転と反転の間のクロックを数える。
//   txt0〜txt3: 受けた最初の 16 字 (txt0 の上の桁が 1 字め。足りない所は 0)。nchar: 受けた字の数。ferr: ストップビットが 0 だった字の数
//   flips: pin0 の反転の数。ivmin・ivmax: 2 回めからの反転の間隔の最小と最大 (クロック)。trap: CPU が止まったら 1
module hw_top (
    input  clk,        // 4 番ピン
    output txd         // 69 番ピン
);
    wire rv_txd, pin0, trap;
    top u_top (.clk(clk), .rst_n(1'b1), .uart_tx(rv_txd), .pin0(pin0), .dbg_trap(trap));

    reg [3:0] por = 4'd0;
    wire      rst = (por != 4'hf);
    always @(posedge clk) if (rst) por <= por + 4'd1;

    // UART の字を受ける (11-12 の uart_rx)
    wire [7:0] rx_data;
    wire       rx_valid, rx_ferr;
    uart_rx #(.CLK_HZ(27_000_000), .BAUD(115_200)) u_rx (
        .clk(clk), .rst(rst), .rxd(rv_txd), .data(rx_data), .valid(rx_valid), .frame_err(rx_ferr), .sample());

    reg [127:0] text  = 128'd0;
    reg [31:0]  nchar = 32'd0, ferr = 32'd0;
    always @(posedge clk) if (rx_valid) begin
        if (nchar < 32'd16) text[127 - 8*nchar[3:0] -: 8] <= rx_data;
        nchar <= nchar + 32'd1;
        if (rx_ferr) ferr <= ferr + 32'd1;
    end

    // pin0 の反転の間隔
    reg        prev  = 1'b0;
    reg [31:0] gap   = 32'd0, flips = 32'd0;
    reg [31:0] ivmin = 32'hFFFF_FFFF, ivmax = 32'd0;
    always @(posedge clk) begin
        prev <= pin0;
        if (prev != pin0) begin
            flips <= flips + 32'd1;
            gap   <= 32'd1;
            if (flips != 32'd0) begin
                if (gap < ivmin) ivmin <= gap;
                if (gap > ivmax) ivmax <= gap;
            end
        end else
            gap <= gap + 32'd1;
    end

    hw_report #(.ID_LEN(5), .ID("11-17"), .N(11), .NAMES({
        "    txt0", "    txt1", "    txt2", "    txt3", "   nchar", "    ferr",
        "   flips", "   ivmin", "   ivmax", "    trap", "   build"})) u_rep (
        .clk(clk), .values({text, nchar, ferr, flips, ivmin, ivmax, {31'd0, trap}, `HW_BUILD}), .txd(txd), .busy());
endmodule
