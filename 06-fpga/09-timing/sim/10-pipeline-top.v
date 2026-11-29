`timescale 1ns/1ps
// top_sum8.v  1 本のピンから 256 ビットを順に入れ、和を 1 本のピンに出す (合成で桁を消させないため)
module top_sum8 #(
    parameter PIPE = 0                 // 0 = sum8、1 = sum8_pipe
) (
    input  wire clk,                   // 52 番ピン。ボードの 27 MHz
    input  wire si,                    // 4 番ピン。256 ビットを 1 ビットずつ入れる
    output wire so                     // 38 番ピン。和の 32 ビットの XOR
);
    reg [255:0] x;
    wire [31:0] y;
    initial x = 256'd0;
    always @(posedge clk)
        x <= {x[254:0], si};

    generate
        if (PIPE) begin : g_pipe
            sum8_pipe u (.clk(clk), .x(x), .y(y));
        end else begin : g_flat
            sum8 u (.clk(clk), .x(x), .y(y));
        end
    endgenerate

    assign so = ^y;
endmodule
