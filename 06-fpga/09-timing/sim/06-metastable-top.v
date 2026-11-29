// top_meta.v  Tang Nano 9K に載せる最上位。食い違いを数え、AD3 が読める長さに伸ばして出す
module top_meta (
    input  wire clk,        // 52 番ピン。ボードの 27 MHz
    input  wire async_in,   // 36 番ピン。AD3 の DIO2 (Patterns) から来る、クロックと無関係な信号
    output wire sync_out,   // 37 番ピン。2 段目の出力 (AD3 の DIO1 で読む)
    output wire err_out,    // 38 番ピン。食い違いを 2^16 クロック (2.43 ms) に伸ばした印 (AD3 の DIO0 で読む)
    output wire led_n       // 10 番ピン。一度でも食い違えば点いたまま (0 で点く)
);
    wire err;
    reg [15:0] hold;        // 食い違いの後、数え終わるまで err_out を 1 に保つ
    reg seen;               // 一度でも食い違ったか

    initial begin
        hold = 16'd0;
        seen = 1'b0;
    end

    meta_detect u (.clk(clk), .d_async(async_in), .q(sync_out), .err(err));

    always @(posedge clk) begin
        if (err) begin
            hold <= 16'hFFFF;
            seen <= 1'b1;
        end else if (hold != 16'd0) begin
            hold <= hold - 16'd1;
        end
    end

    assign err_out = (hold != 16'd0);
    assign led_n   = ~seen;
endmodule
