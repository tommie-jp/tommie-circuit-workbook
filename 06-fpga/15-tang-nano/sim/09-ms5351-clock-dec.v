// 32 ビットの 2 進数を 10 桁の 10 進数にして、UART で "0050000000\r\n" の形に送る。
// 変換は「3 を足して左へ送る」のくり返し (32 クロック)。送信は 7-1 の uart_tx
module dec_tx #(
    parameter CLK_HZ = 27_000_000,
    parameter BAUD   = 115_200
) (
    input         clk,
    input         rst,
    input  [31:0] value,
    input         start,               // 1 クロック 1 で value を送り始める (送っている間の start は捨てる)
    output        txd,
    output        busy
);
    localparam [1:0] S_IDLE = 2'd0, S_CONV = 2'd1, S_SEND = 2'd2;
    reg [1:0]  state;
    reg [31:0] bin;
    reg [39:0] bcd;                    // 10 桁 × 4 ビット
    reg [5:0]  n;
    reg [3:0]  pos;                    // 送る字の番号 0〜11 (10 桁 + CR + LF)
    reg        tx_start;
    reg [7:0]  tx_data;
    wire       tx_busy;

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    assign busy = (state != S_IDLE);

    // 各桁が 5 以上なら 3 を足す (左へ送ると 10 以上になる桁を、先に繰り上がる形にしておく)
    function [39:0] add3(input [39:0] d);
        integer k;
        begin
            add3 = d;
            for (k = 0; k < 10; k = k + 1)
                if (d[4*k +: 4] >= 4'd5) add3[4*k +: 4] = d[4*k +: 4] + 4'd3;
        end
    endfunction
    wire [39:0] adj = add3(bcd);
    wire        unused = adj[39];   // 10 桁めは 4 までなので、送り出す最上位ビットはいつも 0

    always @(posedge clk)
        if (rst) begin
            state <= S_IDLE; bin <= 32'd0; bcd <= 40'd0; n <= 6'd0; pos <= 4'd0;
            tx_start <= 1'b0; tx_data <= 8'h00;
        end else begin
            tx_start <= 1'b0;
            case (state)
                S_IDLE:
                    if (start) begin
                        bin <= value; bcd <= 40'd0; n <= 6'd32; state <= S_CONV;
                    end
                S_CONV:
                    if (n == 6'd0) begin
                        pos <= 4'd0; state <= S_SEND;
                    end else begin
                        bcd <= {adj[38:0], bin[31]};
                        bin <= {bin[30:0], 1'b0};
                        n   <= n - 6'd1;
                    end
                default:               // S_SEND
                    if (!tx_busy && !tx_start) begin
                        if (pos == 4'd12)
                            state <= S_IDLE;
                        else begin
                            tx_data  <= (pos == 4'd10) ? 8'h0D :
                                        (pos == 4'd11) ? 8'h0A : {4'h3, bcd[39:36]};
                            if (pos < 4'd10) bcd <= {bcd[35:0], 4'd0};
                            tx_start <= 1'b1;
                            pos      <= pos + 4'd1;
                        end
                    end
            endcase
        end
endmodule
