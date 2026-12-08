// 10BASE-T の送信。start でフレームを 1 個送り、何も送らない間は 16 ms ごとにリンクパルス (NLP) を出す。
// 送る順: プリアンブル 7 バイト (0x55)・SFD (0xD5)・データ len バイト・FCS 4 バイト (CRC-32)・TP_IDL (HIGH を 300 ns)。
// シンボルは 2 ビット: 00 = アイドル、01 = LOW (TX- が H)、10 = HIGH (TX+ が H)。16-1 と同じ決め
module eth_tx #(
    parameter INTERVAL_SYM = 320000   // リンクパルスの間隔。320,000 シンボル × 50 ns = 16 ms
) (
    input             clk,      // PLL の 60 MHz
    input             rst,
    input             start,    // 1 クロックの間 1 にすると、フレームを 1 個送る
    input      [10:0] len,      // データのバイト数 (宛先 MAC から FCS の手前まで。60 以上)
    output reg [10:0] rd_idx,   // 次に要るデータのバイトの番号。rd_data は 1 バイト分の時間のうちに用意すればよい
    input      [7:0]  rd_data,
    output reg        tx_p,     // TX+
    output reg        tx_m,     // TX-
    output            busy      // フレームを送っている間 1
);
    localparam S_IDLE = 3'd0, S_PRE = 3'd1, S_DATA = 3'd2, S_FCS = 3'd3, S_TPIDL = 3'd4;
    localparam IDLE = 2'b00, LOW = 2'b01, HIGH = 2'b10;
    localparam GAP_SYM = 19'd194;      // リンクパルスの 2 シンボル + フレームの間の 9.6 µs (192 シンボル)

    reg [1:0]  phase;                  // 60 MHz を 3 つに割る
    reg [2:0]  state;
    reg        pending;                // start を受けて、送り始めるのを待っている
    reg [18:0] idle_sym;               // アイドルに入ってからのシンボルの数
    reg [7:0]  cur;                    // いま送っているバイト
    reg [2:0]  bitcnt;                 // バイトの中の何ビットめか (LSB から送る)
    reg        half;                   // ビットの前半 (0) か後半 (1) か
    reg [10:0] nbyte;                  // その区間で送り終えたバイトの数
    reg [31:0] crc;

    wire sym_en = (phase == 2'd2);
    wire tx_bit = (state == S_FCS) ? ~crc[0] : cur[bitcnt];
    // マンチェスター: 1 は LOW → HIGH、0 は HIGH → LOW (ビットの真ん中で必ず変わる)
    wire [1:0] manchester = (tx_bit ^ half) ? LOW : HIGH;
    wire [31:0] crc_next = {1'b0, crc[31:1]} ^ ((crc[0] ^ tx_bit) ? 32'hEDB88320 : 32'h0);
    wire byte_end = half && (bitcnt == 3'd7);

    assign busy = (state != S_IDLE);

    always @(posedge clk)
        if (rst) begin
            phase    <= 2'd0;
            state    <= S_IDLE;
            pending  <= 1'b0;
            idle_sym <= 19'd0;
            cur      <= 8'h55;
            bitcnt   <= 3'd0;
            half     <= 1'b0;
            nbyte    <= 11'd0;
            crc      <= 32'hFFFFFFFF;
            rd_idx   <= 11'd0;
            tx_p     <= 1'b0;
            tx_m     <= 1'b0;
        end else begin
            phase <= sym_en ? 2'd0 : phase + 2'd1;
            if (start) pending <= 1'b1;
            if (sym_en) begin
                case (state)
                    S_IDLE: begin
                        {tx_p, tx_m} <= (idle_sym < 19'd2) ? HIGH : IDLE;       // 先頭の 2 シンボルがリンクパルス
                        idle_sym <= (idle_sym == INTERVAL_SYM - 1) ? 19'd0 : idle_sym + 19'd1;
                        if (pending && idle_sym >= GAP_SYM) begin
                            state   <= S_PRE;
                            pending <= 1'b0;
                            cur     <= 8'h55;
                            bitcnt  <= 3'd0;
                            half    <= 1'b0;
                            nbyte   <= 11'd0;
                            crc     <= 32'hFFFFFFFF;
                            rd_idx  <= 11'd0;
                        end
                    end
                    S_TPIDL: begin
                        {tx_p, tx_m} <= HIGH;                                   // フレームの終わりの印。HIGH を 6 シンボル
                        nbyte <= nbyte + 11'd1;
                        if (nbyte == 11'd5) begin
                            state    <= S_IDLE;
                            idle_sym <= 19'd2;                                  // 次のリンクパルスは 16 ms 後
                        end
                    end
                    default: begin                                              // S_PRE・S_DATA・S_FCS
                        {tx_p, tx_m} <= manchester;
                        half <= ~half;
                        if (half) begin
                            bitcnt <= bitcnt + 3'd1;
                            if (state == S_DATA) crc <= crc_next;
                            if (state == S_FCS)  crc <= {1'b0, crc[31:1]};
                        end
                        if (byte_end) begin
                            nbyte <= nbyte + 11'd1;
                            case (state)
                                S_PRE:
                                    if (nbyte == 11'd7) begin                   // SFD まで送った
                                        state  <= S_DATA;
                                        nbyte  <= 11'd0;
                                        cur    <= rd_data;
                                        rd_idx <= 11'd1;
                                    end else begin
                                        cur <= (nbyte == 11'd6) ? 8'hD5 : 8'h55;
                                    end
                                S_DATA:
                                    if (nbyte == len - 11'd1) begin
                                        state <= S_FCS;
                                        nbyte <= 11'd0;
                                    end else begin
                                        cur    <= rd_data;
                                        rd_idx <= rd_idx + 11'd1;
                                    end
                                default:                                        // S_FCS
                                    if (nbyte == 11'd3) begin
                                        state <= S_TPIDL;
                                        nbyte <= 11'd0;
                                    end
                            endcase
                        end
                    end
                endcase
            end
        end
endmodule
