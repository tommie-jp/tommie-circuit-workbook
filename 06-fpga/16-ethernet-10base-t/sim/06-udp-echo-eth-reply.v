// ARP の問い合わせ・ping (ICMP のエコー要求)・UDP に答える。受けたフレームをメモリに覚え、決まった所だけ書き換えて送り返す。
//   ARP  : 「192.168.1.251 は誰?」 → 「それは 02:00:00:00:00:02」 (60 バイト)
//   ping : エコー要求 (type 8) → エコー応答 (type 0)。宛先と送り元を入れ替え、検査和に 0x0800 を足す
//   UDP  : 自分の UDP_PORT 宛てのデータグラム → MAC・IP・ポートの宛先と送り元を入れ替えて、そのまま返す (16-6 で足した)
// 送信は 16-2 の eth_tx。eth_tx が出す rd_idx (次に要るバイトの番号) に、ここが rd_data で答える
module eth_reply #(
    parameter [47:0] MY_MAC = 48'h02_00_00_00_00_02,
    parameter [31:0] MY_IP  = {8'd192, 8'd168, 8'd1, 8'd251},
    parameter [15:0] UDP_PORT = 16'd1234,
    parameter [9:0]  GAP_CLK = 10'd600    // 受け終わってから送り始めるまで。10 µs (フレームの間は 9.6 µs 以上あける)
) (
    input             clk,
    input             rst,
    input             rx_sof,
    input      [7:0]  rx_data,
    input             rx_valid,
    input             rx_eof,
    output reg        tx_start,
    output reg [10:0] tx_len,
    input      [10:0] rd_idx,
    output     [7:0]  rd_data,
    input             tx_busy,
    output reg        replied     // 返事を送り始めたら 1 クロックだけ 1
);
    localparam [31:0] CRC_RESIDUE = 32'hDEBB20E3;       // 16-4
    localparam S_LISTEN = 2'd0, S_GAP = 2'd1, S_SEND = 2'd2;
    localparam K_ARP = 2'd0, K_PING = 2'd1, K_UDP = 2'd2;

    function [31:0] crc_byte(input [31:0] c, input [7:0] d);     // 16-4 と同じ
        integer i;
        reg [31:0] r;
        begin
            r = c;
            for (i = 0; i < 8; i = i + 1)
                r = {1'b0, r[31:1]} ^ ((r[0] ^ d[i]) ? 32'hEDB88320 : 32'h0);
            crc_byte = r;
        end
    endfunction

    function [7:0] mac_byte(input [2:0] i);       // MY_MAC の i バイトめ (0 が先頭)
        case (i)
            3'd0:    mac_byte = MY_MAC[47:40];
            3'd1:    mac_byte = MY_MAC[39:32];
            3'd2:    mac_byte = MY_MAC[31:24];
            3'd3:    mac_byte = MY_MAC[23:16];
            3'd4:    mac_byte = MY_MAC[15:8];
            default: mac_byte = MY_MAC[7:0];
        endcase
    endfunction

    function [7:0] ip_byte(input [1:0] i);        // MY_IP の i バイトめ
        case (i)
            2'd0:    ip_byte = MY_IP[31:24];
            2'd1:    ip_byte = MY_IP[23:16];
            2'd2:    ip_byte = MY_IP[15:8];
            default: ip_byte = MY_IP[7:0];
        endcase
    endfunction

    reg [7:0]  mem [0:2047];     // 受けたフレーム (宛先 MAC から FCS まで)
    reg [1:0]  state;
    reg [10:0] count;            // 受けたバイトの数
    reg [31:0] crc;
    reg        mine;             // ここまで、宛先 MAC が自分の MAC と同じ
    reg        bcast;            // ここまで、宛先 MAC が全部 1 (ブロードキャスト)
    reg        sending;          // eth_tx が送り始めたのを見た
    reg        arp_ok;           // ここまで、自分の IP を尋ねる ARP の問い合わせの形
    reg        ping_ok;          // ここまで、自分宛てのエコー要求の形
    reg        udp_ok;           // ここまで、自分の UDP_PORT 宛ての UDP の形
    reg [1:0]  kind;
    reg [15:0] cksum;            // ICMP の検査和 (受けた値)
    reg [9:0]  gap;

    wire [16:0] cksum_add = {1'b0, cksum} + 17'h0800;
    wire [15:0] cksum_new = cksum_add[15:0] + {15'd0, cksum_add[16]};    // あふれた 1 を下に足し戻す

    // 受ける側: バイトの番号ごとに、決まった値と比べる
    always @(posedge clk)
        if (rst) begin
            state    <= S_LISTEN;
            count    <= 11'd0;
            crc      <= 32'hFFFFFFFF;
            mine     <= 1'b0;
            bcast    <= 1'b0;
            sending  <= 1'b0;
            arp_ok   <= 1'b0;
            ping_ok  <= 1'b0;
            udp_ok   <= 1'b0;
            kind     <= K_ARP;
            cksum    <= 16'd0;
            gap      <= 10'd0;
            tx_start <= 1'b0;
            tx_len   <= 11'd60;
            replied  <= 1'b0;
        end else begin
            tx_start <= 1'b0;
            replied  <= 1'b0;
            case (state)
                S_LISTEN: begin
                    if (rx_sof) begin
                        count   <= 11'd0;
                        crc     <= 32'hFFFFFFFF;
                        mine    <= 1'b1;
                        bcast   <= 1'b1;
                        arp_ok  <= 1'b1;
                        ping_ok <= 1'b1;
                        udp_ok  <= 1'b1;
                    end else if (rx_valid) begin
                        mem[count] <= rx_data;
                        crc <= crc_byte(crc, rx_data);
                        if (count != 11'd2047) count <= count + 11'd1;
                        if (count < 11'd6) begin                                // 宛先 MAC
                            if (rx_data != mac_byte(count[2:0])) mine  <= 1'b0;
                            if (rx_data != 8'hFF)                bcast <= 1'b0;
                        end
                        case (count)
                            11'd12: if (rx_data != 8'h08) begin arp_ok <= 1'b0; ping_ok <= 1'b0; udp_ok <= 1'b0; end
                            11'd13: begin
                                if (rx_data != 8'h06) arp_ok <= 1'b0;
                                if (rx_data != 8'h00) begin ping_ok <= 1'b0; udp_ok <= 1'b0; end
                            end
                            11'd14: if (rx_data != 8'h45) begin ping_ok <= 1'b0; udp_ok <= 1'b0; end    // IPv4、ヘッダは 20 バイト
                            11'd20: if (rx_data != 8'h00) arp_ok  <= 1'b0;      // ARP の問い合わせ (0x0001)
                            11'd21: if (rx_data != 8'h01) arp_ok  <= 1'b0;
                            11'd23: begin
                                if (rx_data != 8'h01) ping_ok <= 1'b0;          // ICMP
                                if (rx_data != 8'h11) udp_ok  <= 1'b0;          // UDP
                            end
                            11'd30, 11'd31, 11'd32, 11'd33:                     // IP の宛先
                                if (rx_data != ip_byte(count[1:0] - 2'd2)) begin ping_ok <= 1'b0; udp_ok <= 1'b0; end
                            11'd34: if (rx_data != 8'h08) ping_ok <= 1'b0;      // エコー要求
                            11'd36: begin cksum[15:8] <= rx_data; if (rx_data != UDP_PORT[15:8]) udp_ok <= 1'b0; end
                            11'd37: begin cksum[7:0]  <= rx_data; if (rx_data != UDP_PORT[7:0])  udp_ok <= 1'b0; end
                            11'd38, 11'd39, 11'd40, 11'd41:                     // ARP が尋ねている IP
                                if (rx_data != ip_byte(count[1:0] - 2'd2)) arp_ok <= 1'b0;
                            default: ;
                        endcase
                    end else if (rx_eof) begin
                        if ((mine || bcast) && crc == CRC_RESIDUE && count >= 11'd64 && (arp_ok || ping_ok || udp_ok)) begin
                            kind   <= arp_ok ? K_ARP : ping_ok ? K_PING : K_UDP;
                            tx_len <= arp_ok ? 11'd60 : count - 11'd4;          // ping と UDP は来た長さのまま (FCS を除く)
                            gap    <= 10'd0;
                            state  <= S_GAP;
                        end
                    end
                end
                S_GAP: begin
                    gap <= gap + 10'd1;
                    if (gap == GAP_CLK) begin
                        tx_start <= 1'b1;
                        replied  <= 1'b1;
                        sending  <= 1'b0;
                        state    <= S_SEND;
                    end
                end
                default: begin                                                  // S_SEND: 送り終わるまで、次を受けない
                    if (tx_busy) sending <= 1'b1;
                    else if (sending) state <= S_LISTEN;
                end
            endcase
        end

    // 送る側: rd_idx のバイトを、メモリのどこから読むか (use_mem = 1)、決まった値にするか (use_mem = 0) を決める
    reg [10:0] addr;
    reg        use_mem;
    reg [7:0]  fixed;
    always @(*) begin
        addr    = rd_idx;
        use_mem = 1'b1;
        fixed   = 8'h00;
        if (rd_idx < 11'd6) begin
            addr = rd_idx + 11'd6;                                  // 宛先 MAC ← 相手の送り元 MAC
        end else if (rd_idx < 11'd12) begin
            use_mem = 1'b0;
            fixed   = mac_byte(rd_idx[2:0] - 3'd6);                 // 送り元 MAC ← 自分
        end else if (kind == K_ARP) begin
            if (rd_idx == 11'd21) begin
                use_mem = 1'b0; fixed = 8'h02;                      // 応答 (0x0002)
            end else if (rd_idx >= 11'd22 && rd_idx < 11'd28) begin
                use_mem = 1'b0; fixed = mac_byte(rd_idx[2:0] - 3'd6);   // 答えの MAC ← 自分
            end else if (rd_idx >= 11'd28 && rd_idx < 11'd32) begin
                use_mem = 1'b0; fixed = ip_byte(rd_idx[1:0]);       // 答えの IP ← 自分
            end else if (rd_idx >= 11'd32 && rd_idx < 11'd42) begin
                addr = rd_idx - 11'd10;                             // 尋ねた相手の MAC と IP
            end else if (rd_idx >= 11'd42) begin
                use_mem = 1'b0;                                     // 60 バイトまで 0 で埋める
            end
        end else begin
            if (rd_idx >= 11'd26 && rd_idx < 11'd30)      addr = rd_idx + 11'd4;    // IP の送り元 ← 来た宛先
            else if (rd_idx >= 11'd30 && rd_idx < 11'd34) addr = rd_idx - 11'd4;    // IP の宛先 ← 来た送り元
            else if (kind == K_PING) begin
                if (rd_idx == 11'd34)      begin use_mem = 1'b0; fixed = 8'h00; end             // エコー応答
                else if (rd_idx == 11'd36) begin use_mem = 1'b0; fixed = cksum_new[15:8]; end
                else if (rd_idx == 11'd37) begin use_mem = 1'b0; fixed = cksum_new[7:0]; end
            end else begin                                                              // K_UDP
                if (rd_idx == 11'd34 || rd_idx == 11'd35)      addr = rd_idx + 11'd2;   // 送り元のポート ← 来た宛先のポート
                else if (rd_idx == 11'd36 || rd_idx == 11'd37) addr = rd_idx - 11'd2;   // 宛先のポート ← 来た送り元のポート
            end
        end
    end

    // メモリは番地を出した次のクロックで読める (ブロック RAM)。決まった値も同じだけ遅らせる
    reg [7:0] mem_q;
    reg       use_mem_q;
    reg [7:0] fixed_q;
    always @(posedge clk) begin
        mem_q     <= mem[addr];
        use_mem_q <= use_mem;
        fixed_q   <= fixed;
    end
    assign rd_data = use_mem_q ? mem_q : fixed_q;
endmodule
