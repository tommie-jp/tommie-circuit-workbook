// top_cdc1.v  27 MHz (A) で 10 クロックごとにパルスを作り、PLL の 10.125 MHz (B) へ 2 通りで渡して数える
module top_cdc1 (
    input  wire clk,          // 52 番ピン。ボードの 27 MHz (クロック A)
    output wire tog_msb,      // 38 番ピン。トグル式で届いた数の最上位
    output wire naive_msb     // 37 番ピン。そのまま受けて届いた数の最上位
);
    wire clk_b, locked;
    pll10 pll (.clock_in(clk), .clock_out(clk_b), .locked(locked));

    // A の側: 10 クロックごとに 1 クロックのパルス
    reg [3:0] div;
    reg       pulse_a;
    initial begin
        div     = 4'd0;
        pulse_a = 1'b0;
    end
    always @(posedge clk) begin
        div     <= (div == 4'd9) ? 4'd0 : div + 4'd1;
        pulse_a <= (div == 4'd9);
    end

    // B の側: 届いたパルスを数える
    wire p_tog, p_naive;
    reg [7:0] n_tog, n_naive;
    initial begin
        n_tog   = 8'd0;
        n_naive = 8'd0;
    end

    pulse_sync u_tog   (.clk_a(clk), .pulse_a(pulse_a), .clk_b(clk_b), .pulse_b(p_tog));
    naive_sync u_naive (.pulse_a(pulse_a), .clk_b(clk_b), .pulse_b(p_naive));

    always @(posedge clk_b) begin
        if (p_tog)   n_tog   <= n_tog + 8'd1;
        if (p_naive) n_naive <= n_naive + 8'd1;
    end

    assign tog_msb   = n_tog[7];
    assign naive_msb = n_naive[7];
endmodule
