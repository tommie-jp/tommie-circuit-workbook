// 15-6 のフラッシュに書けるかを確かめる簡易の試験 (cases/15-06-write.py)。
// PC から 1 字 (seed) が届いたら、末尾の 1 セクタ (4 KB) だけを消して 16 バイト書き、読み返して PC へ送る。
// 消す・書く番地は ADDR の 1 か所に固めてある。先頭のビットストリーム (出荷時の LiteX) と、15-6 が読む 7 か所には触らない。
// 送る 52 バイト: 書き込み許可の後の状態レジスタ 1、消した後の 16、書いた後の 16、ID (0x9F) 3、固有 ID (0x4B) 16。
// 固有 ID は石ごとに違う番号で、ボードを見分けるのに使える (長さは石による。64 ビットの石では残りが意味を持たない)
module flash_write #(
    parameter [23:0] ADDR     = 24'h7FF000,       // 消して書くセクタの頭 (64 Mbit の最後の 4 KB)
    parameter integer N       = 16,               // 書いて読むバイト数 (1 ページ 256 の中)
    parameter integer HALF    = 2,                // SCK = 27 MHz / 4 = 6.75 MHz (15-6 と同じ)
    parameter integer WAKE    = 1024,             // 0xAB の後に待つクロック (38 µs。15-6 の 30 µs より長く)
    parameter [31:0]  POLL_MAX = 32'd4_000_000    // 状態を読む回数の上限。1 回 約 3 µs なので 約 12 s
) (
    input             clk, rst,
    input             start,                      // 1 クロック 1 で始める
    input      [7:0]  seed,                       // 書く値の種。書く値は seed + 17 × i
    input             miso,
    output            sck, mosi,
    output reg        cs_n,
    output reg        fin,                        // 終わったら 1 (次の start まで)
    input      [5:0]  ridx,                       // 結果を読む番号 (0〜2N+19)
    output     [7:0]  rdata,
    output reg [31:0] erase_polls, prog_polls,    // 消す・書く間に状態を読んだ回数
    output reg [31:0] erase_clks, prog_clks,      // 消す・書くのを待ったクロック数 (27 MHz。状態を読む 1 回 約 3 µs の幅で多めに出る)
    output reg        timeout                     // 終わりを待ちきれなかった
);
    localparam [3:0] S_WAKE = 4'd0, S_RDID = 4'd1, S_RUID = 4'd2, S_WREN1 = 4'd3, S_RDSR = 4'd4, S_ERASE = 4'd5,
                     S_POLL1 = 4'd6, S_READ1 = 4'd7, S_WREN2 = 4'd8, S_PROG = 4'd9, S_POLL2 = 4'd10, S_READ2 = 4'd11;
    localparam integer ID_AT = 2 * N + 1;         // mem の中の ID の 3 バイトの頭。固有 ID は ID_AT + 3 から 16 バイト
    localparam [2:0] P_IDLE = 3'd0, P_GO = 3'd1, P_BUSY = 3'd2, P_GAP = 3'd3, P_WAIT = 3'd4;

    reg  [3:0]  step;
    reg  [2:0]  ph;
    reg  [5:0]  idx;                              // 命令の中のバイトの番号
    reg  [10:0] cnt;                              // CS を上げている間と、0xAB の後の待ち
    reg         is_busy;                          // 状態レジスタの bit 0 (WIP)
    reg  [7:0]  mem [0:2*N+19];
    reg         go;
    wire [7:0]  rx;
    wire        byte_done;
    integer     k;
    initial for (k = 0; k <= 2 * N + 19; k = k + 1) mem[k] = 8'h00;
    assign rdata = mem[ridx];

    reg [7:0] op;
    always @*
        case (step)
            S_WAKE:  op = 8'hAB;
            S_RDID:  op = 8'h9F;
            S_RUID:  op = 8'h4B;
            S_WREN1: op = 8'h06;
            S_WREN2: op = 8'h06;                  // 書く前の書き込み許可
            S_ERASE: op = 8'h20;
            S_PROG:  op = 8'h02;
            S_READ1, S_READ2: op = 8'h03;
            default: op = 8'h05;                  // 状態を読む (S_RDSR・S_POLL1・S_POLL2)
        endcase
    wire       has_addr = (step == S_ERASE) || (step == S_PROG) || (step == S_READ1) || (step == S_READ2);
    wire [5:0] len      = (step == S_WAKE || step == S_WREN1 || step == S_WREN2) ? 6'd1 :
                          (step == S_ERASE || step == S_RDID) ? 6'd4 : (step == S_RUID) ? 6'd21 :
                          has_addr ? 6'd4 + N[5:0] : 6'd2;
    wire [7:0] data     = seed + 8'd17 * ({2'b00, idx} - 8'd4);
    wire [7:0] tx       = (idx == 6'd0) ? op : !has_addr ? 8'h00 :
                          (idx == 6'd1) ? ADDR[23:16] : (idx == 6'd2) ? ADDR[15:8] : (idx == 6'd3) ? ADDR[7:0] :
                          (step == S_PROG) ? data : 8'h00;

    spi_byte #(.HALF(HALF)) u_spi (
        .clk(clk), .rst(rst), .start(go), .tx_data(tx), .miso(miso),
        .sck(sck), .mosi(mosi), .busy(), .done(byte_done), .rx_data(rx));

    always @(posedge clk)
        if (rst) begin
            ph <= P_IDLE; step <= S_WAKE; idx <= 6'd0; cnt <= 11'd0; cs_n <= 1'b1; go <= 1'b0;
            fin <= 1'b0; is_busy <= 1'b0; erase_polls <= 32'd0; prog_polls <= 32'd0; timeout <= 1'b0;
            erase_clks <= 32'd0; prog_clks <= 32'd0;
        end else begin
            go <= 1'b0;
            if (ph != P_IDLE && step == S_POLL1) erase_clks <= erase_clks + 32'd1;
            if (ph != P_IDLE && step == S_POLL2) prog_clks  <= prog_clks + 32'd1;
            case (ph)
                P_IDLE:
                    if (start) begin
                        step <= S_WAKE; idx <= 6'd0; fin <= 1'b0; timeout <= 1'b0;
                        erase_polls <= 32'd0; prog_polls <= 32'd0; erase_clks <= 32'd0; prog_clks <= 32'd0; ph <= P_GO;
                    end
                P_GO: begin cs_n <= 1'b0; go <= 1'b1; ph <= P_BUSY; end
                P_BUSY:
                    if (byte_done) begin
                        if (step == S_RDSR && idx == 6'd1) mem[0] <= rx;
                        if (step == S_RDID && idx >= 6'd1) mem[ID_AT - 1 + idx] <= rx;
                        if (step == S_RUID && idx >= 6'd5) mem[ID_AT - 2 + idx] <= rx;   // 0x4B の後の 4 バイトは空送り
                        if ((step == S_POLL1 || step == S_POLL2) && idx == 6'd1) is_busy <= rx[0];
                        if (step == S_READ1 && idx >= 6'd4) mem[idx - 6'd3] <= rx;
                        if (step == S_READ2 && idx >= 6'd4) mem[idx - 6'd3 + N[5:0]] <= rx;
                        if (idx == len - 6'd1) begin ph <= P_GAP; cnt <= 11'd0; end
                        else begin idx <= idx + 6'd1; go <= 1'b1; end
                    end
                P_GAP: begin                      // CS を 16 クロック上げてから次の命令へ
                    cs_n <= 1'b1;
                    cnt  <= cnt + 11'd1;
                    if (cnt == 11'd15) begin
                        idx <= 6'd0; cnt <= 11'd0; ph <= P_GO;
                        case (step)
                            S_WAKE: ph <= P_WAIT;
                            S_POLL1, S_POLL2:
                                if (!is_busy) step <= step + 4'd1;
                                else if ((step == S_POLL1 ? erase_polls : prog_polls) >= POLL_MAX) begin
                                    timeout <= 1'b1; fin <= 1'b1; ph <= P_IDLE;
                                end
                            S_READ2: begin fin <= 1'b1; ph <= P_IDLE; end
                            default: step <= step + 4'd1;
                        endcase
                        if (step == S_POLL1) erase_polls <= erase_polls + 32'd1;
                        if (step == S_POLL2) prog_polls  <= prog_polls + 32'd1;
                    end
                end
                default: begin                    // P_WAIT: 0xAB の後、石が起きるのを待つ
                    cnt <= cnt + 11'd1;
                    if (cnt == WAKE[10:0] - 11'd1) begin cnt <= 11'd0; step <= S_RDID; ph <= P_GO; end
                end
            endcase
        end
endmodule

// ピンに出た命令を数える。消す (0x20)・書く (0x02) の番地が試験のセクタの外なら outside を数える
module spi_write_watch #(
    parameter [23:0] ADDR = 24'h7FF000
) (
    input             clk,
    input             cs_n, sck, mosi,
    output reg [31:0] wakes, ids, uids, wrens, rdsrs, erases, progs, reads, others, outside
);
    reg        sck_d;
    reg [30:0] sh;
    reg [5:0]  n;                                 // CS が下がってから受けたビット数。32 で止まる
    wire       rise = sck && !sck_d && !cs_n;
    wire [7:0] op   = sh[30:23];                  // n == 31 のときの命令
    initial begin
        sck_d = 1'b0; sh = 31'd0; n = 6'd0;
        wakes = 32'd0; ids = 32'd0; uids = 32'd0; wrens = 32'd0; rdsrs = 32'd0; erases = 32'd0;
        progs = 32'd0; reads = 32'd0; others = 32'd0; outside = 32'd0;
    end
    always @(posedge clk) begin
        sck_d <= sck;
        if (rise) begin
            sh <= {sh[29:0], mosi};
            if (n != 6'd32) n <= n + 6'd1;
            if (n == 6'd7)
                case ({sh[6:0], mosi})
                    8'hAB:   wakes  <= wakes + 32'd1;
                    8'h9F:   ids    <= ids + 32'd1;
                    8'h4B:   uids   <= uids + 32'd1;
                    8'h06:   wrens  <= wrens + 32'd1;
                    8'h05:   rdsrs  <= rdsrs + 32'd1;
                    8'h20:   erases <= erases + 32'd1;
                    8'h02:   progs  <= progs + 32'd1;
                    8'h03:   reads  <= reads + 32'd1;
                    default: others <= others + 32'd1;
                endcase
            if (n == 6'd31 && (op == 8'h20 || op == 8'h02) && sh[22:11] != ADDR[23:12])
                outside <= outside + 32'd1;
        end
        if (cs_n) n <= 6'd0;
    end
endmodule

module hw_top (
    input  clk, btn, rxd, flash_miso,
    output flash_clk, flash_cs_n, flash_mosi, txd, fin_n
);
    localparam integer   N    = 16;
    localparam [23:0]    ADDR = 24'h7FF000;
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 4'd1;
    wire rst = !por[3];

    wire [7:0] ch;
    wire       got;
    uart_rx #(.CLK_HZ(27_000_000), .BAUD(115_200)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd), .data(ch), .valid(got), .frame_err(), .sample());

    wire        fin, timeout;
    wire [7:0]  rdata;
    wire [31:0] erase_polls, prog_polls, erase_clks, prog_clks;
    reg  [5:0]  ridx;
    flash_write #(.ADDR(ADDR), .N(N)) u_fw (
        .clk(clk), .rst(rst), .start(got), .seed(ch), .miso(flash_miso),
        .sck(flash_clk), .mosi(flash_mosi), .cs_n(flash_cs_n), .fin(fin),
        .ridx(ridx), .rdata(rdata), .erase_polls(erase_polls), .prog_polls(prog_polls),
        .erase_clks(erase_clks), .prog_clks(prog_clks), .timeout(timeout));

    // 終わったら 2N + 20 バイトを順に送る。uart_tx の busy は start の次のクロックから 1 になるので、1 クロック待つ
    reg        fin_d, sending, hold, tx_go;
    wire       tx_busy, tx_pin;
    initial begin fin_d = 1'b0; sending = 1'b0; hold = 1'b0; tx_go = 1'b0; ridx = 6'd0; end
    always @(posedge clk) begin
        fin_d <= fin;
        tx_go <= 1'b0;
        hold  <= 1'b0;
        if (fin && !fin_d) begin sending <= 1'b1; ridx <= 6'd0; end
        else if (sending && !tx_busy && !tx_go && !hold) begin
            tx_go <= 1'b1; hold <= 1'b1;
        end else if (tx_go) begin
            if (ridx == 2 * N + 19) sending <= 1'b0;
            else ridx <= ridx + 6'd1;
        end
    end
    uart_tx #(.CLK_HZ(27_000_000), .BAUD(115_200)) u_tx (
        .clk(clk), .rst(rst), .data(rdata), .start(tx_go), .txd(tx_pin), .busy(tx_busy));

    wire        cut;
    wire [31:0] wakes, ids, uids, wrens, rdsrs, erases, progs, reads, others, outside, rxd_falls;
    hw_line #(.LIMIT(32'd20_000)) u_rxd (.clk(clk), .in(rxd), .out(), .falls(rxd_falls), .min_low(), .cut());
    hw_line #(.LIMIT(32'd20_000)) u_txl (.clk(clk), .in(tx_pin), .out(txd), .falls(), .min_low(), .cut(cut));
    spi_write_watch #(.ADDR(ADDR)) u_spi (
        .clk(clk), .cs_n(flash_cs_n), .sck(flash_clk), .mosi(flash_mosi),
        .wakes(wakes), .ids(ids), .uids(uids), .wrens(wrens), .rdsrs(rdsrs), .erases(erases), .progs(progs),
        .reads(reads), .others(others), .outside(outside));
    hw_jtag #(.N(17), .ID("15-6-wr"), .BUILD(`HW_BUILD)) u_jtag (
        .clk(clk), .values({rxd_falls, 31'd0, cut, 31'd0, timeout, prog_clks, erase_clks, prog_polls, erase_polls,
                            outside, others, reads, progs, erases, rdsrs, wrens, uids, ids, wakes}));
    assign fin_n = !fin;
    wire unused = btn;
endmodule
