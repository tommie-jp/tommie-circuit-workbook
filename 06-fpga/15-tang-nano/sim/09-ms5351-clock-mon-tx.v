// 3 本の周波数を 1 行の文字にして、UART で "CLK0=0025000000 CLK1=0050000000 CLK2=0000000000\r\n" の形に送る。
// 1 本ずつ 10 進に直しては送る。直し方は dec_tx と同じ「3 を足して左へ送る」(32 クロック)。送信は 7-1 の uart_tx
module mon_tx #(
    parameter CLK_HZ = 27_000_000,
    parameter BAUD   = 115_200
) (
    input         clk,
    input         rst,
    input  [95:0] values,              // {CLK2, CLK1, CLK0}。32 ビットずつ
    input         start,               // 1 クロック 1 で 1 行を送り始める (送っている間の start は捨てる)
    output        txd
);
    localparam [1:0] S_IDLE = 2'd0, S_LOAD = 2'd1, S_CONV = 2'd2, S_SEND = 2'd3;
    reg [1:0]  state;
    reg [95:0] hold;                   // まだ送っていない数。下の 32 ビットから使う
    reg [31:0] bin;
    reg [39:0] bcd;                    // 10 桁 × 4 ビット
    reg [5:0]  n;
    reg [1:0]  ch;                     // 何本めか 0〜2
    reg [4:0]  pos;                    // 1 本の中の字の番号。"CLKn=" が 0〜4、数が 5〜14、区切りが 15 (と 16)
    reg        tx_start;
    reg [7:0]  tx_data;
    wire       tx_busy;

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    function [39:0] add3(input [39:0] d);
        integer k;
        begin
            add3 = d;
            for (k = 0; k < 10; k = k + 1)
                if (d[4*k +: 4] >= 4'd5) add3[4*k +: 4] = d[4*k +: 4] + 4'd3;
        end
    endfunction
    wire [39:0] adj = add3(bcd);
    wire        unused = adj[39];      // 10 桁めは 4 までなので、送り出す最上位ビットはいつも 0

    wire       last  = (ch == 2'd2);             // 3 本めは空白の代わりに CR と LF で終わる
    wire       digit = (pos >= 5'd5) && (pos <= 5'd14);
    reg  [7:0] c;
    always @(*)
        case (pos)
            5'd0:    c = "C";
            5'd1:    c = "L";
            5'd2:    c = "K";
            5'd3:    c = {6'b0011_00, ch};
            5'd4:    c = "=";
            5'd15:   c = last ? 8'h0D : " ";
            5'd16:   c = 8'h0A;
            default: c = {4'h3, bcd[39:36]};
        endcase

    always @(posedge clk)
        if (rst) begin
            state <= S_IDLE; hold <= 96'd0; bin <= 32'd0; bcd <= 40'd0; n <= 6'd0; ch <= 2'd0; pos <= 5'd0;
            tx_start <= 1'b0; tx_data <= 8'h00;
        end else begin
            tx_start <= 1'b0;
            case (state)
                S_IDLE:
                    if (start) begin
                        hold <= values; ch <= 2'd0; state <= S_LOAD;
                    end
                S_LOAD: begin
                    bin <= hold[31:0]; hold <= {32'd0, hold[95:32]};
                    bcd <= 40'd0; n <= 6'd32; state <= S_CONV;
                end
                S_CONV:
                    if (n == 6'd0) begin
                        pos <= 5'd0; state <= S_SEND;
                    end else begin
                        bcd <= {adj[38:0], bin[31]};
                        bin <= {bin[30:0], 1'b0};
                        n   <= n - 6'd1;
                    end
                default:               // S_SEND
                    if (!tx_busy && !tx_start) begin
                        if (!last && pos == 5'd16) begin
                            ch <= ch + 2'd1; state <= S_LOAD;
                        end else if (pos == 5'd17)
                            state <= S_IDLE;
                        else begin
                            tx_data  <= c;
                            tx_start <= 1'b1;
                            pos      <= pos + 5'd1;
                            if (digit) bcd <= {bcd[35:0], 4'd0};
                        end
                    end
            endcase
        end
endmodule
