// 受けたフレームの宛先 MAC と CRC を調べ、自分宛てかブロードキャストなら、ヘッダを 1 行の字にして UART で送る。
// 例: D=ffffffffffff S=020000000002 T=0800 L=040 OK  (宛先・送り元・EtherType・FCS を含む長さ (16 進)・CRC の合否)
module eth_hdr #(
    parameter [47:0] MY_MAC = 48'h02_00_00_00_00_02,
    parameter CLK_HZ = 60_000_000,
    parameter BAUD   = 115_200
) (
    input        clk,
    input        rst,
    input        rx_sof,
    input  [7:0] rx_data,
    input        rx_valid,
    input        rx_eof,
    output       txd,       // PC へ (ボードの USB シリアル)
    output reg   good       // 自分宛て (かブロードキャスト) で CRC の合ったフレームを受けたら、1 クロックだけ 1
);
    localparam [31:0] CRC_RESIDUE = 32'hDEBB20E3;   // FCS まで通して計算すると、正しいフレームは必ずこの値で終わる
    localparam [5:0]  LAST_POS    = 6'd46;

    // 1 バイト分 (8 ビット) の CRC-32 を 1 クロックで進める。16-2 の 1 ビットの式を 8 回重ねた物
    function [31:0] crc_byte(input [31:0] c, input [7:0] d);
        integer i;
        reg [31:0] r;
        begin
            r = c;
            for (i = 0; i < 8; i = i + 1)
                r = {1'b0, r[31:1]} ^ ((r[0] ^ d[i]) ? 32'hEDB88320 : 32'h0);
            crc_byte = r;
        end
    endfunction

    function [7:0] hex(input [3:0] n);
        hex = (n < 4'd10) ? (8'h30 + {4'd0, n}) : (8'h57 + {4'd0, n});   // 0-9 と a-f
    endfunction

    reg [10:0]  count;       // 受けたバイトの数 (2047 で止まる)
    reg [111:0] head;        // 先頭の 14 バイト。宛先 6・送り元 6・EtherType 2
    reg [31:0]  crc;
    reg [123:0] digits;      // 送る 31 桁 (宛先 12・送り元 12・EtherType 4・長さ 3)
    reg         crc_ok;
    reg         printing;
    reg [5:0]   pos;         // 行の中の何字めか
    reg [7:0]   ch;
    reg         start;
    wire        busy;

    wire [47:0] dst    = head[111:64];
    wire        for_me = (dst == MY_MAC) || (dst == 48'hFFFF_FFFF_FFFF);
    wire        fcs_ok = (crc == CRC_RESIDUE) && (count >= 11'd64);

    // 行の pos 字めが 16 進の桁なら 1。桁でない所 (名札・空白・合否・改行) を並べて、残りを桁とする
    function is_digit(input [5:0] p);
        case (p)
            6'd0, 6'd1, 6'd14, 6'd15, 6'd16, 6'd29, 6'd30, 6'd31, 6'd36, 6'd37, 6'd38,
            6'd42, 6'd43, 6'd44, 6'd45, 6'd46: is_digit = 1'b0;
            default:                           is_digit = 1'b1;
        endcase
    endfunction

    // 桁でない所の字
    function [7:0] fixed(input [5:0] p, input ok);
        case (p)
            6'd0:    fixed = "D";
            6'd15:   fixed = "S";
            6'd30:   fixed = "T";
            6'd37:   fixed = "L";
            6'd1, 6'd16, 6'd31, 6'd38: fixed = "=";
            6'd43:   fixed = ok ? "O" : "N";
            6'd44:   fixed = ok ? "K" : "G";
            6'd45:   fixed = 8'h0D;
            6'd46:   fixed = 8'h0A;
            default: fixed = " ";
        endcase
    endfunction

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) uart (.clk(clk), .rst(rst), .data(ch), .start(start), .txd(txd), .busy(busy));

    always @(posedge clk)
        if (rst) begin
            count    <= 11'd0;
            head     <= 112'd0;
            crc      <= 32'hFFFFFFFF;
            digits   <= 124'd0;
            crc_ok   <= 1'b0;
            printing <= 1'b0;
            pos      <= 6'd0;
            ch       <= 8'h00;
            start    <= 1'b0;
            good     <= 1'b0;
        end else begin
            good <= 1'b0;

            // 受ける側: バイトが来るたびに数え、CRC を進め、先頭の 14 バイトを覚える
            if (rx_sof) begin
                count <= 11'd0;
                crc   <= 32'hFFFFFFFF;
            end else if (rx_valid) begin
                crc <= crc_byte(crc, rx_data);
                if (count != 11'd2047) count <= count + 11'd1;
                if (count < 11'd14)    head  <= {head[103:0], rx_data};
            end

            // フレームの終わり: 宛先が合えば、1 行にして送り始める (前の行を送っている最中なら、この 1 個は出さない)
            if (rx_eof && for_me) begin
                good <= fcs_ok;
                if (!printing) begin
                    digits   <= {head, 1'b0, count};
                    crc_ok   <= fcs_ok;
                    printing <= 1'b1;
                    pos      <= 6'd0;
                end
            end

            // 送る側: UART が空いたら次の 1 字を渡す
            if (printing && !busy && !start) begin
                ch    <= is_digit(pos) ? hex(digits[123:120]) : fixed(pos, crc_ok);
                if (is_digit(pos)) digits <= {digits[119:0], 4'd0};   // 桁を 1 つ送るたびに、次の桁を一番上へ
                start <= 1'b1;
                pos   <= pos + 6'd1;
                if (pos == LAST_POS) printing <= 1'b0;
            end else begin
                start <= 1'b0;
            end
        end
endmodule
