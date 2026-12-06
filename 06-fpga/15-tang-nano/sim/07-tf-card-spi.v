// TF カード (microSD) を SPI モードで初期化し、ブロック 0 の 512 バイトを読む。
// カードの答え (R1 など) と、ブロックの頭の 16 バイト・末尾の 2 バイトを UART で PC へ送る (全部で 32 バイト)。
// SCK は初期化の決まり (400 kHz 以下) に合わせて、最後まで 27 MHz / 68 = 397 kHz のままにする。
// 1 バイトの送受は 15-6 の spi_byte。UART が空くまで次の SCK を出さずに待つ
module sd_read #(
    parameter         CLK_HZ  = 27_000_000,
    parameter         BAUD    = 115_200,
    parameter         HALF    = 34,          // SCK = クロック / 68
    parameter integer WAIT_CK = 27_000,      // 電源が入ってから 1 ms 待つ
    parameter integer RETRY   = 4095,        // ACMD41 をくり返す上限
    parameter integer TOKEN   = 8191         // データの印 0xFE を待つバイト数の上限
) (
    input      clk,
    input      rst,
    input      miso,
    output     sck,
    output     mosi,
    output reg cs_n,
    output     txd,
    output reg fin,         // ブロックを読み終えて送り終えたら 1 のまま
    output reg err          // 途中でカードが期待と違う答えをしたら 1 のまま
);
    // 命令の番号 (step) と、その 6 バイト
    localparam [2:0] C_CMD0 = 3'd0, C_CMD8 = 3'd1, C_CMD55 = 3'd2, C_ACMD41 = 3'd3,
                     C_CMD58 = 3'd4, C_CMD17 = 3'd5;
    function [47:0] frame(input [2:0] s);
        case (s)
            C_CMD0:   frame = 48'h40_00000000_95;   // リセット。SPI モードに入れる
            C_CMD8:   frame = 48'h48_000001AA_87;   // 電圧 (2.7〜3.6 V) と合言葉 0xAA
            C_CMD55:  frame = 48'h77_00000000_65;   // 次は ACMD、の前置き
            C_ACMD41: frame = 48'h69_40000000_77;   // 初期化を始める。HCS = 1 (大容量を受ける)
            C_CMD58:  frame = 48'h7A_00000000_FD;   // OCR を読む
            default:  frame = 48'h51_00000000_55;   // CMD17: ブロック 0 を読む
        endcase
    endfunction
    // R1 のあとに続くバイト数 (CMD8 の R7 と CMD58 の R3 は 4 バイト)
    wire [2:0] extra = (step == C_CMD8 || step == C_CMD58) ? 3'd4 : 3'd0;

    localparam [2:0] M_DUMMY = 3'd0, M_CMD = 3'd1, M_RESP = 3'd2, M_EXTRA = 3'd3,
                     M_TOKEN = 3'd4, M_DATA = 3'd5, M_END = 3'd6;
    localparam [2:0] S_PWR = 3'd0, S_GO = 3'd1, S_BUSY = 3'd2, S_ACT = 3'd3, S_FIN = 3'd4, S_ERR = 3'd5;
    localparam integer WW = $clog2(WAIT_CK + 1);

    reg [2:0]    state;
    reg [2:0]    mode;        // いま何のバイトを送受しているか
    reg [2:0]    step;        // どの命令か
    reg [12:0]   cnt;         // mode の中の何バイト目か
    reg [11:0]   tries;       // ACMD41 をくり返した回数
    reg [7:0]    r1;          // 直前の命令の R1
    reg [WW-1:0] wcnt;

    wire [47:0] fr  = frame(step);
    wire [7:0]  txb = (mode == M_CMD) ? fr[47 - 8 * cnt[2:0] -: 8] : 8'hFF;

    reg        sp_start;
    wire       sp_busy, sp_done;
    wire [7:0] rx;
    spi_byte #(.HALF(HALF)) u_spi (
        .clk(clk), .rst(rst), .start(sp_start), .tx_data(txb), .miso(miso),
        .sck(sck), .mosi(mosi), .busy(sp_busy), .done(sp_done), .rx_data(rx));

    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    always @(posedge clk)
        if (rst) begin
            state <= S_PWR; mode <= M_DUMMY; step <= C_CMD0;
            cnt <= 13'd0; tries <= 12'd0; r1 <= 8'hFF; wcnt <= {WW{1'b0}};
            cs_n <= 1'b1; fin <= 1'b0; err <= 1'b0;
            sp_start <= 1'b0; tx_start <= 1'b0; tx_data <= 8'h00;
        end else begin
            sp_start <= 1'b0;
            tx_start <= 1'b0;
            case (state)
                S_PWR:                                    // 電源が落ち着くまで待つ
                    if (wcnt == WAIT_CK[WW-1:0]) state <= S_GO;
                    else                         wcnt  <= wcnt + 1'b1;
                S_GO:                                     // UART が空いていれば次の 1 バイト
                    if (!tx_busy && !tx_start) begin
                        sp_start <= 1'b1;
                        state    <= S_BUSY;
                    end
                S_BUSY:
                    if (sp_done) state <= S_ACT;
                S_ACT: begin                              // 送受した 1 バイトをどう扱うか
                    state <= S_GO;
                    cnt   <= cnt + 13'd1;
                    case (mode)
                        M_DUMMY:                          // CS = 1 のまま 0xFF を 10 バイト (80 クロック)
                            if (cnt == 13'd9) begin
                                cs_n <= 1'b0;
                                mode <= M_CMD;
                                cnt  <= 13'd0;
                            end
                        M_CMD:                            // 命令の 6 バイト
                            if (cnt == 13'd5) begin
                                mode <= M_RESP;
                                cnt  <= 13'd0;
                            end
                        M_RESP:                           // 最上位が 0 のバイトが R1。それまでは 0xFF
                            if (!rx[7]) begin
                                r1  <= rx;
                                cnt <= 13'd0;
                                // くり返しの途中 (CMD55 と、まだ 0x01 の ACMD41) は PC へ送らない
                                if (step != C_CMD55 && !(step == C_ACMD41 && rx != 8'h00)) begin
                                    tx_data  <= rx;
                                    tx_start <= 1'b1;
                                end
                                if (extra != 3'd0)                        mode <= M_EXTRA;
                                else if (step == C_CMD17 && rx == 8'h00)  mode <= M_TOKEN;
                                else begin
                                    cs_n <= 1'b1;
                                    mode <= M_END;
                                end
                            end else if (cnt == 13'd8) state <= S_ERR;    // 8 バイト待っても答えが無い
                        M_EXTRA: begin                    // R7・R3 の残りの 4 バイト
                            tx_data  <= rx;
                            tx_start <= 1'b1;
                            if (cnt == 13'd3) begin
                                cs_n <= 1'b1;
                                mode <= M_END;
                                cnt  <= 13'd0;
                            end
                        end
                        M_TOKEN:                          // データの印 0xFE を待つ
                            if (rx == 8'hFE) begin
                                tx_data  <= rx;
                                tx_start <= 1'b1;
                                mode     <= M_DATA;
                                cnt      <= 13'd0;
                            end else if (rx != 8'hFF || cnt == TOKEN[12:0]) state <= S_ERR;
                        M_DATA: begin                     // 512 バイトと CRC の 2 バイト
                            if (cnt < 13'd16 || cnt == 13'd510 || cnt == 13'd511) begin
                                tx_data  <= rx;
                                tx_start <= 1'b1;
                            end
                            if (cnt == 13'd513) begin
                                cs_n <= 1'b1;
                                mode <= M_END;
                                cnt  <= 13'd0;
                            end
                        end
                        default: begin                    // M_END: CS = 1 で 0xFF を 1 バイト送り終えた。次を決める
                            cs_n <= 1'b0;
                            mode <= M_CMD;
                            cnt  <= 13'd0;
                            case (step)
                                C_CMD0:   if (r1 == 8'h01) step <= C_CMD8;  else state <= S_ERR;
                                C_CMD8:   if (r1 == 8'h01) step <= C_CMD55; else state <= S_ERR;
                                C_CMD55:  step <= C_ACMD41;
                                C_ACMD41:
                                    if (r1 == 8'h00) step <= C_CMD58;
                                    else if (r1 == 8'h01 && tries != RETRY[11:0]) begin
                                        tries <= tries + 12'd1;
                                        step  <= C_CMD55;
                                    end else state <= S_ERR;
                                C_CMD58:  if (r1 == 8'h00) step <= C_CMD17; else state <= S_ERR;
                                default:  state <= (r1 == 8'h00) ? S_FIN : S_ERR;
                            endcase
                        end
                    endcase
                end
                S_FIN: begin
                    cs_n <= 1'b1;
                    if (!tx_busy && !tx_start) fin <= 1'b1;
                end
                default: begin                            // S_ERR
                    cs_n <= 1'b1;
                    err  <= 1'b1;
                end
            endcase
        end

    wire unused = sp_busy;
endmodule
