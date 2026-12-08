// 10BASE-T の受信。RXD (受信回路が 0/3.3 V に戻した線) を 60 MHz で見て、マンチェスターを復号し、バイトにして出す。
// 1 ビット (100 ns) は 6 クロック。ビットの真ん中の変わり目だけを拾い、その向きがビットの値になる (上がれば 1、下がれば 0)。
// 変わり目を拾うたびに数え直すので、相手のクロックと自分のクロックがずれていても、ずれはビットをまたいで積もらない
module eth_rx #(
    parameter MID_MIN = 4'd5,    // 前に拾った変わり目からこのクロック数より近い変わり目は、ビットの境目として捨てる
    parameter IDLE_AT = 4'd12    // 変わり目がこのクロック数 (200 ns) 来なければ、フレームの終わり
) (
    input            clk,        // PLL の 60 MHz
    input            rst,
    input            rxd,        // クロックと関係なく変わる。中で FF 2 段を通す
    output reg       rx_active,  // SFD を見つけてからフレームの終わりまで 1
    output reg       rx_sof,     // フレームの始まり (SFD の次のクロックで 1 クロックだけ 1)
    output reg [7:0] rx_data,    // 受けたバイト
    output reg       rx_valid,   // rx_data が新しくなったクロックだけ 1
    output reg       rx_eof      // フレームの終わりで 1 クロックだけ 1
);
    reg [2:0] sync;              // rxd を FF 3 段で受ける。[1] が今、[2] が 1 クロック前
    reg [3:0] gap;               // 前に拾った変わり目からのクロック数 (15 で止まる)
    reg [6:0] shift;             // 直前の 7 ビット。新しいビットを上から入れる (先に来たビットが下の桁になる)
    reg [2:0] nbit;

    wire edge_seen = (sync[1] != sync[2]);
    wire mid_edge  = edge_seen && (gap >= MID_MIN);      // ビットの真ん中の変わり目
    wire [7:0] next_shift = {sync[1], shift};

    always @(posedge clk)
        if (rst) begin
            sync      <= 3'b000;
            gap       <= 4'd15;
            shift     <= 7'h00;
            nbit      <= 3'd0;
            rx_active <= 1'b0;
            rx_sof    <= 1'b0;
            rx_data   <= 8'h00;
            rx_valid  <= 1'b0;
            rx_eof    <= 1'b0;
        end else begin
            sync     <= {sync[1:0], rxd};
            rx_sof   <= 1'b0;
            rx_valid <= 1'b0;
            rx_eof   <= 1'b0;

            if (mid_edge)          gap <= 4'd1;
            else if (gap != 4'd15) gap <= gap + 4'd1;

            if (mid_edge) begin
                shift <= next_shift[7:1];
                if (!rx_active) begin
                    if (next_shift == 8'hD5) begin               // プリアンブルの終わりの印 (SFD)
                        rx_active <= 1'b1;
                        rx_sof    <= 1'b1;
                        nbit      <= 3'd0;
                    end
                end else begin
                    nbit <= nbit + 3'd1;
                    if (nbit == 3'd7) begin
                        rx_data  <= next_shift;
                        rx_valid <= 1'b1;
                    end
                end
            end else if (gap == IDLE_AT) begin                   // TP_IDL か、線が黙った
                shift <= 7'h00;                                  // 前のフレームの残りで SFD を見間違えないように消す
                if (rx_active) begin
                    rx_active <= 1'b0;
                    rx_eof    <= 1'b1;
                end
            end
        end
endmodule
