// SPI フラッシュを読む。リセットが明けたら、
//   0. 0xAB (パワーダウンから起こす) を送る
//   1. 0x9F (JEDEC ID) を送って 3 バイト読む
//   2. 0x03 (読み出し) と番地 3 バイトを送って N バイト読む
// 読んだバイトは 1 つずつ UART で PC へ送る。UART が空くまで、次のバイトの SCK を出さずに待つ
module flash_read #(
    parameter         CLK_HZ  = 27_000_000,
    parameter         BAUD    = 115_200,
    parameter         HALF    = 2,            // SCK = クロック / 4
    parameter [23:0]  ADDR    = 24'h100000,   // 読み始める番地
    parameter integer N       = 16,           // 読むバイト数 (1〜251)
    parameter integer WAIT_CK = 27_000,       // リセットが明けてから最初の命令まで待つクロック数 (1 ms)
    parameter integer GAP_CK  = 2_700         // 命令と命令の間に CS を上げておくクロック数 (100 µs)
) (
    input  clk,
    input  rst,
    input  miso,
    output sck,
    output mosi,
    output reg cs_n,
    output txd,
    output reg fin          // 全部送り終えたら 1 のまま
);
    localparam [2:0] S_WAIT = 3'd0, S_CS = 3'd1, S_GO = 3'd2, S_BUSY = 3'd3,
                     S_SEND = 3'd4, S_GAP = 3'd5, S_FIN = 3'd6;
    localparam integer WW = $clog2(((WAIT_CK > GAP_CK) ? WAIT_CK : GAP_CK) + 1);

    reg [2:0]    state;
    reg [1:0]    phase;       // 0 = 起こす、1 = ID を読む、2 = 中身を読む
    reg [7:0]    idx;         // 命令の中の何バイト目か
    reg [WW-1:0] wcnt;

    // 命令ごとの長さと、送るバイト
    wire [7:0] len  = (phase == 2'd0) ? 8'd1 : (phase == 2'd1) ? 8'd4 : 8'd4 + N[7:0];
    wire [7:0] hdr  = (phase == 2'd2) ? 8'd4 : 8'd1;  // 先頭の何バイトが送る側か
    reg  [7:0] txb;
    always @(*)
        if (phase == 2'd0)      txb = 8'hAB;
        else if (phase == 2'd1) txb = (idx == 8'd0) ? 8'h9F : 8'h00;
        else case (idx)
            8'd0:    txb = 8'h03;
            8'd1:    txb = ADDR[23:16];
            8'd2:    txb = ADDR[15:8];
            8'd3:    txb = ADDR[7:0];
            default: txb = 8'h00;
        endcase

    reg        sp_start;
    wire       sp_busy, sp_done;
    wire [7:0] sp_rx;
    spi_byte #(.HALF(HALF)) u_spi (
        .clk(clk), .rst(rst), .start(sp_start), .tx_data(txb), .miso(miso),
        .sck(sck), .mosi(mosi), .busy(sp_busy), .done(sp_done), .rx_data(sp_rx));

    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    always @(posedge clk)
        if (rst) begin
            state    <= S_WAIT;
            phase    <= 2'd0;
            idx      <= 8'd0;
            wcnt     <= {WW{1'b0}};
            cs_n     <= 1'b1;
            fin      <= 1'b0;
            sp_start <= 1'b0;
            tx_start <= 1'b0;
            tx_data  <= 8'h00;
        end else begin
            sp_start <= 1'b0;
            tx_start <= 1'b0;
            case (state)
                S_WAIT:                                   // 電源が入ってからフラッシュが受け付けるまで待つ
                    if (wcnt == WAIT_CK[WW-1:0]) state <= S_CS;
                    else                         wcnt  <= wcnt + 1'b1;
                S_CS: begin                               // CS を下げて命令を始める
                    cs_n  <= 1'b0;
                    idx   <= 8'd0;
                    state <= S_GO;
                end
                S_GO:                                     // UART が空いていれば次の 1 バイト
                    if (!tx_busy && !tx_start) begin
                        sp_start <= 1'b1;
                        state    <= S_BUSY;
                    end
                S_BUSY:
                    if (sp_done) begin
                        if (idx >= hdr) begin             // 読んだバイトは PC へ
                            tx_data  <= sp_rx;
                            tx_start <= 1'b1;
                        end
                        state <= S_SEND;
                    end
                S_SEND:
                    if (idx == len - 8'd1) begin          // 命令の終わり。CS を上げる
                        cs_n  <= 1'b1;
                        wcnt  <= {WW{1'b0}};
                        state <= S_GAP;
                    end else begin
                        idx   <= idx + 8'd1;
                        state <= S_GO;
                    end
                S_GAP:                                    // CS を上げて待つ。0xAB のあとは起きるまでの時間でもある
                    if (wcnt == GAP_CK[WW-1:0]) begin
                        if (phase == 2'd2) state <= S_FIN;
                        else begin
                            phase <= phase + 2'd1;
                            state <= S_CS;
                        end
                    end else
                        wcnt <= wcnt + 1'b1;
                default:                                  // S_FIN
                    if (!tx_busy && !tx_start) fin <= 1'b1;
            endcase
        end

    wire unused = sp_busy;
endmodule
