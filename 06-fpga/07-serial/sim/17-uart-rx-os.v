// UART の受信 (8N1) を、1 ビットを OS クロックで刻んで読む (7-2 は OS = 16 で固定。ここでは 16・8・4 を選べる)。
// 毎クロックが 1 刻み。スタートビットの立ち下がりを見てから OS/2 刻み目 (スタートの真ん中)、そこから OS 刻みごとに読む。
// 1 ビット = OS × クロックの周期なので、ボーレート = 1 ÷ (OS × 周期)
module uart_rx_os #(
    parameter OS = 16
) (
    input            clk,
    input            rst,
    input            rxd,
    output reg [7:0] data,
    output reg       valid,
    output reg       frame_err
);
    localparam integer PW = $clog2(OS);
    localparam integer HALF_I = OS / 2 - 1;
    localparam integer LAST_I = OS - 1;
    localparam [PW-1:0] HALF = HALF_I[PW-1:0];
    localparam [PW-1:0] LAST = LAST_I[PW-1:0];
    localparam [1:0] S_IDLE = 2'd0, S_START = 2'd1, S_DATA = 2'd2, S_STOP = 2'd3;

    reg [1:0]    sync;
    wire         rx = sync[1];
    reg [1:0]    state;
    reg [PW-1:0] phase;
    reg [2:0]    nbit;
    reg [7:0]    shreg;

    always @(posedge clk)
        if (rst) begin
            sync <= 2'b11; state <= S_IDLE; phase <= {PW{1'b0}}; nbit <= 3'd0; shreg <= 8'h00;
            data <= 8'h00; valid <= 1'b0; frame_err <= 1'b0;
        end else begin
            sync  <= {sync[0], rxd};
            valid <= 1'b0;
            case (state)
                S_IDLE:
                    if (!rx) begin phase <= {PW{1'b0}}; state <= S_START; end
                S_START:
                    if (phase == HALF) begin
                        phase <= {PW{1'b0}}; nbit <= 3'd0;
                        state <= rx ? S_IDLE : S_DATA;
                    end else phase <= phase + 1'b1;
                S_DATA:
                    if (phase == LAST) begin
                        phase <= {PW{1'b0}};
                        shreg <= {rx, shreg[7:1]};
                        nbit  <= nbit + 3'd1;
                        if (nbit == 3'd7) state <= S_STOP;
                    end else phase <= phase + 1'b1;
                default:
                    if (phase == LAST) begin
                        phase <= {PW{1'b0}}; state <= S_IDLE;
                        if (rx) begin data <= shreg; valid <= 1'b1; frame_err <= 1'b0; end
                        else frame_err <= 1'b1;
                    end else phase <= phase + 1'b1;
            endcase
        end
endmodule
