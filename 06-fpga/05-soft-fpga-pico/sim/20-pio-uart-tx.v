// 0.5 s ごとに "Hi\r\n" の 4 字を、1 字ずつ PIO に渡す (7-1 の hello_top から uart_tx を外した物)
module hello_pio #(
    parameter CLK_HZ = 1000        // Soft-FPGA のクロック (5-7 のタイマで 1 kHz)
) (
    input            clk,
    input            rst,
    input            full,         // PIO の送りの箱が満杯
    output reg [7:0] data,         // 渡す字
    output reg       start         // 1 のクロックで data を渡す
);
    localparam integer HALF = CLK_HZ / 2;                 // 0.5 s のクロック数
    localparam integer W    = $clog2(HALF);

    reg [W-1:0] tcnt;    // 0.5 s を数える
    reg [2:0]   idx;     // 次に渡す字の番号。4 で渡し終わり

    function [7:0] msg(input [2:0] i);
        case (i)
            3'd0:    msg = "H";
            3'd1:    msg = "i";
            3'd2:    msg = 8'h0D;    // \r
            default: msg = 8'h0A;    // \n
        endcase
    endfunction

    always @(posedge clk)
        if (rst) begin
            tcnt  <= {W{1'b0}};
            idx   <= 3'd4;           // 渡さない
            start <= 1'b0;
            data  <= 8'h00;
        end else begin
            start <= 1'b0;
            if (tcnt == HALF[W-1:0] - 1'b1) begin
                tcnt <= {W{1'b0}};
                idx  <= 3'd0;        // 0.5 s ごとに 1 行を渡し始める
            end else
                tcnt <= tcnt + 1'b1;

            if (idx != 3'd4 && !full && !start) begin
                data  <= msg(idx);
                start <= 1'b1;
                idx   <= idx + 3'd1;
            end
        end
endmodule
