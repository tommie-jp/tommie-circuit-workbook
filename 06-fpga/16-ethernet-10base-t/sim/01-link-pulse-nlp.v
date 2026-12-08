// 60 MHz を 3 つに割って 20 MHz のシンボルの刻みを作り、16 ms ごとにリンクパルス (NLP) を出す。
// シンボルは 2 ビット: 00 = アイドル (差動 0 V)、01 = LOW (TX- が H)、10 = HIGH (TX+ が H)。番外 5-2 と同じ決め
module nlp_tx #(
    parameter INTERVAL_SYM = 320000   // リンクパルスの間隔。320,000 シンボル × 50 ns = 16 ms
) (
    input      clk,      // PLL の 60 MHz
    input      rst,      // 1 のあいだ止める
    output reg tx_p,     // TX+
    output reg tx_m,     // TX-
    output reg beat      // リンクパルスを 32 発出すごとに反転する (LED で約 1 Hz)
);
    reg [1:0]  phase;    // 0, 1, 2。2 のときが 1 シンボルの終わり
    reg [18:0] sym;      // 0 から INTERVAL_SYM - 1 まで
    reg [4:0]  count;    // リンクパルスを数える

    wire       sym_en = (phase == 2'd2);
    wire       last   = (sym == INTERVAL_SYM - 1);
    wire [1:0] symbol = (sym < 19'd2) ? 2'b10 : 2'b00;   // 先頭の 2 シンボル (100 ns) だけ HIGH

    always @(posedge clk)
        if (rst) begin
            phase <= 2'd0;
            sym   <= 19'd0;
            count <= 5'd0;
            beat  <= 1'b0;
            tx_p  <= 1'b0;
            tx_m  <= 1'b0;
        end else begin
            phase <= sym_en ? 2'd0 : phase + 2'd1;
            if (sym_en) begin
                {tx_p, tx_m} <= symbol;
                sym <= last ? 19'd0 : sym + 19'd1;
                if (last) begin
                    count <= count + 5'd1;
                    if (count == 5'd31) beat <= ~beat;
                end
            end
        end
endmodule
